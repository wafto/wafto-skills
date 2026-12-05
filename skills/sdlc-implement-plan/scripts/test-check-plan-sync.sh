#!/usr/bin/env bash
#
# Tests for check-plan-sync.sh. Run with any bash:
#   bash scripts/test-check-plan-sync.sh
# Builds throwaway repositories in a temp directory and exits non-zero
# if any case fails.

set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/check-plan-sync.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failures=0

git_quiet() { git -c user.name=test -c user.email=test@example.com "$@" >/dev/null; }

# A repository with an active plan that lists src/a.ts and src/b.ts.
make_repo() {
  local repo=$1
  mkdir -p "$repo/sdlc/x" "$repo/src"
  git -C "$repo" init -q
  cat > "$repo/sdlc/x/plan.md" <<'EOF'
- **Status:** implementing

## Files that change

| `src/a.tsx` | new |
| `src/b.ts` | new |

## Risks

Touches `src/c.ts` callers.
EOF
  for f in a.ts a.tsx b.ts c.ts; do echo 1 > "$repo/src/$f"; done
  git_quiet -C "$repo" add -A
  git_quiet -C "$repo" commit -m init
}

# expect <exit code> <description> <cwd> <command>
expect() {
  local want=$1 name=$2 cwd=$3 command=$4 got
  jq -n --arg c "$command" --arg d "$cwd" '{tool_input: {command: $c}, cwd: $d}' \
    | bash "$script" >/dev/null 2>&1
  got=$?
  if [[ $got == "$want" ]]; then
    echo "ok   $name"
  else
    echo "FAIL $name (exit $got, expected $want)"
    failures=$((failures + 1))
  fi
}

repo="$tmp/my repo"
make_repo "$repo"
elsewhere="$tmp/elsewhere"
mkdir -p "$elsewhere"
git -C "$elsewhere" init -q

stage() { echo 2 >> "$repo/$1"; git -C "$repo" add "$1"; }
reset() { git -C "$repo" reset -q --hard; }

# Which files count as planned.
stage src/b.ts;  expect 0 "planned file passes" "$repo" 'git commit -m x'; reset
stage src/a.ts;  expect 2 "a.ts doesn't match planned a.tsx" "$repo" 'git commit -m x'; reset
stage src/c.ts;  expect 2 "file only mentioned in Risks is blocked" "$repo" 'git commit -m x'; reset
echo log >> "$repo/sdlc/x/plan.md"; git -C "$repo" add sdlc
expect 0 "plan-only commit passes" "$repo" 'git commit -m x'; reset

# Commands the hook ignores or rejects.
stage src/c.ts
expect 0 "non-commit command is ignored" "$repo" 'ls'
expect 2 "add and commit in one command is blocked" "$repo" 'git add src/c.ts && git commit -m x'
reset
echo 2 >> "$elsewhere/file"
expect 0 "add and commit in one command is fine without an active plan" "$elsewhere" 'git add file && git commit -m x'

# Finding the repository when the session is somewhere else.
stage src/c.ts
expect 2 "cd with absolute quoted path" "$elsewhere" "cd \"$repo\" && git commit -m x"
expect 2 "cd with single-quoted path" "$elsewhere" "cd '$repo' && git commit -m x"
expect 2 "git -C with quoted path" "$elsewhere" "git -C \"$repo\" commit -m x"
expect 2 "relative cd from the session directory" "$tmp" "cd 'my repo' && git commit -m x"
expect 2 "cd, then git -C relative to it" "$tmp" "cd \"$tmp\" && git -C 'my repo' commit -m x"
expect 0 "cd after the commit doesn't count" "$elsewhere" "git commit -m x && cd \"$repo\""
expect 0 "session directory used without cd" "$elsewhere" 'git commit -m x'
expect 2 "multi-line command with heredoc message" "$elsewhere" "cd \"$repo\" && git commit -F - <<'MSG'
feat: x

body mentions commit and cd too
MSG"
reset

# git -a picks up unstaged tracked changes.
echo 2 >> "$repo/src/c.ts"
expect 2 "commit -a sees unstaged changes" "$repo" 'git commit -am x'
reset

# Git pre-commit mode.
stage src/c.ts
(cd "$repo" && bash "$script" --git >/dev/null 2>&1)
if [[ $? == 1 ]]; then echo "ok   --git mode blocks"; else echo "FAIL --git mode blocks"; failures=$((failures + 1)); fi
reset

if [[ $failures -gt 0 ]]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
