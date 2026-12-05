#!/usr/bin/env bash
#
# Blocks a commit that changes files its active plan.md doesn't name.
#
# A plan is active when its `- **Status:**` line says `implementing`.
# Every file the commit adds, modifies, deletes, or renames must be
# listed, as a full repo-relative path in backticks, in the "Files that
# change" section of the version of plan.md that the commit itself will
# contain. So a departure from the plan's file list can only be
# committed together with the plan.md change that records it.
#
# Two modes:
#   check-plan-sync.sh          Claude Code PreToolUse hook on Bash. Reads
#                               the hook JSON on stdin, only acts on
#                               `git commit`, blocks with exit code 2.
#   check-plan-sync.sh --git    Git pre-commit hook. Checks the index,
#                               blocks with exit code 1.
#
# This is a mechanical check. It catches unplanned files, not every
# kind of departure (a different approach inside a planned file, a
# skipped test). Those are recorded by the skill, not this script.

set -euo pipefail

mode=claude
[[ "${1:-}" == "--git" ]] && mode=git

block() {
  echo "plan.md is out of sync with this commit:" >&2
  printf '%s\n' "$@" >&2
  if [[ "$mode" == git ]]; then exit 1; else exit 2; fi
}

include_unstaged=false

if [[ "$mode" == claude ]]; then
  if ! command -v jq >/dev/null 2>&1; then
    echo "check-plan-sync: jq not found, plan sync not checked" >&2
    exit 0
  fi
  input=$(cat)
  command=$(jq -r '.tool_input.command // empty' <<<"$input")
  cwd=$(jq -r '.cwd // empty' <<<"$input")

  # Only `git commit` (with or without global options like -C) matters.
  if ! grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit([[:space:]]|$)' <<<"$command"; then
    exit 0
  fi

  # The hook runs before the command, so files staged by the same
  # command line (`git add x && git commit`) aren't in the index yet.
  if grep -Eq 'git[[:space:]]+(add|rm|mv)[[:space:]]' <<<"$command"; then
    block "- Stage files in a separate command before \`git commit\`, so the staged set can be checked."
  fi
  # `git commit -a` / `--all` also commits tracked, unstaged changes.
  if grep -Eq 'commit([[:space:]]+[^;&|]*)?[[:space:]](-[a-zA-Z]*a[a-zA-Z]*|--all)([[:space:]]|$)' <<<"$command"; then
    include_unstaged=true
  fi

  [[ -n "$cwd" ]] && cd "$cwd"
fi

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root"

# Active plans: committed or staged plan.md files marked as implementing.
active=()
while IFS= read -r plan; do
  [[ -z "$plan" ]] && continue
  if grep -Eq '^- \*\*Status:\*\*[[:space:]]*implementing' "$plan" 2>/dev/null; then
    active+=("$plan")
  fi
done < <(ls sdlc/*/plan.md 2>/dev/null || true)

[[ ${#active[@]} -eq 0 ]] && exit 0

if [[ ${#active[@]} -gt 1 ]]; then
  block "- More than one plan is marked \`implementing\`: ${active[*]}" \
        "  Set every plan you aren't working on to another status."
fi

plan=${active[0]}
plan_dir=$(dirname "$plan")

# The plan.md content the commit will contain.
if $include_unstaged; then
  plan_text=$(cat "$plan")
else
  plan_text=$(git show ":$plan" 2>/dev/null || cat "$plan")
fi

changed=$(git diff --cached --name-only --no-renames)
if $include_unstaged; then
  changed=$(printf '%s\n%s\n' "$changed" "$(git diff --name-only --no-renames)")
fi

# Only the "Files that change" section counts: a path mentioned in
# passing (risks, alternatives, the log) isn't a planned change.
files_section=$(awk '
  /^## / { in_section = ($0 ~ /^## Files that change[[:space:]]*$/) ; next }
  in_section
' <<<"$plan_text")

missing=()
while IFS= read -r file; do
  [[ -z "$file" ]] && continue
  # The sdlc folder of the plan itself is always allowed.
  [[ "$file" == "$plan_dir"/* ]] && continue
  if ! grep -Fq -- "\`$file\`" <<<"$files_section"; then
    missing+=("  - $file")
  fi
done < <(sort -u <<<"$changed")

[[ ${#missing[@]} -eq 0 ]] && exit 0

hint="stage the updated plan.md"
if [[ -z "$files_section" ]]; then
  missing+=("  ($plan has no \"## Files that change\" section, so nothing counts as planned)")
fi
if ! git diff --cached --quiet -- "$plan" 2>/dev/null; then
  hint="add them to the staged plan.md"
fi

block "- This commit changes files that the \"Files that change\" section of $plan doesn't list:" \
      "${missing[@]}" \
      "- This is a departure from the plan. Record it in plan.md (add each path in" \
      "  backticks to Files that change, update the step it belongs to, and add an" \
      "  Implementation log entry), $hint," \
      "  and commit both together."
