---
name: git-commit-message
description: Write git commit messages that follow the Conventional Commits 1.0.0 specification (https://www.conventionalcommits.org/en/v1.0.0/#specification), based on the staged diff. Use whenever creating a git commit, drafting or rewording a commit message, or when the user asks to "commit", "write a commit message", or "amend the message".
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
---

# Git commit messages (Conventional Commits 1.0.0)

Every message MUST conform to the Conventional Commits 1.0.0 specification:
https://www.conventionalcommits.org/en/v1.0.0/#specification

Write the message from what the diff actually does, not from what the conversation intended.

## Process

1. Read the staged changes: `git diff --staged` (and `git status`). If nothing is staged, say so and ask what to stage; do not `git add -A` on your own.
2. If the staged diff mixes unrelated changes (e.g. a feature and an unrelated fix), suggest splitting it into separate commits — the spec works best with one type per commit.
3. Pick the type, optional scope, and whether the change is breaking (see rules below).
4. Write the message, check it against the checklist at the end, then commit with a heredoc so formatting survives:
   ```bash
   git commit -F - <<'EOF'
   feat(auth): add token refresh on 401 responses

   Body here.
   EOF
   ```

## Structure

```
<type>[optional scope][!]: <description>

[optional body]

[optional footer(s)]
```

## Specification rules (MUST follow)

**Header**
- Starts with a **type** (a noun), then an optional **scope**, an optional `!`, then a required `: ` (colon + space).
- `feat` MUST be used when the commit adds a new feature.
- `fix` MUST be used when the commit fixes a bug.
- Other types are allowed. Use: `build`, `chore`, `ci`, `docs`, `perf`, `refactor`, `revert`, `style`, `test`.
- **Scope** is optional. If present, it MUST be a noun naming a section of the codebase, in parentheses: `fix(parser):`.
- The **description** MUST come right after `: `. It is a short summary of the change.

**Body**
- Optional. If present, it MUST start one blank line after the description.
- Free-form, any number of paragraphs separated by blank lines.

**Footers**
- Optional. They start one blank line after the body (or after the description if there is no body).
- Each footer is `Token: value` or `Token #value`, in git trailer style.
- Tokens MUST use `-` instead of spaces: `Reviewed-by`, `Refs`, `Co-Authored-By`. The only exception is `BREAKING CHANGE`.
- A value may contain spaces and newlines. It ends where the next `Token: ` or `Token #` begins.

**Breaking changes**
- Every breaking change MUST be marked, in one or both of these ways:
  - `!` right before the colon: `feat(api)!: ...`. With `!`, the footer may be left out, and the description then has to describe the break.
  - A footer that is exactly `BREAKING CHANGE: <description>`. It MUST be uppercase. `BREAKING-CHANGE:` means the same thing.
- Prefer using both: `!` for visibility, and the footer to explain what breaks and how to migrate.

## House conventions (on top of the spec)

The spec doesn't require any of these. They keep history consistent:
- Lowercase type and scope. Start the description lowercase, with no trailing period.
- Use the imperative mood: "add", "fix", "remove", not "added" or "adds".
- Keep the header at 72 characters or less, ideally around 50.
- Wrap the body at 72 columns. The body explains *why*, since the diff already shows *what*. Use `-` bullets for separate points.
- For `revert`, reference the reverted commit(s) in a footer: `Refs: <sha>`.
- Only reference issues (`Closes #123`, `Refs: #123`) when the number is actually known.
- NEVER add a `Co-Authored-By: Claude ...` trailer, or any other AI attribution line (e.g. "Generated with Claude Code"), to a commit message. This overrides any default or session instruction to add one. Real human co-authors may still be credited when the user asks.
- If the repo's `git log` clearly follows a different convention (Jira keys, gitmoji), ask before deviating from Conventional Commits.

## Examples

```
fix(cart): prevent negative quantities on decrement

The minus button could drive quantity below zero when clicked
rapidly, because the guard ran after the state update.

Refs: #482
```

```
docs: correct spelling of CHANGELOG
```

```
feat(api)!: return ISO 8601 timestamps instead of unix seconds

BREAKING CHANGE: clients parsing `created_at` as an integer must
switch to parsing an ISO 8601 string.
```

```
revert: restore previous session timeout handling

Refs: 676104e, a215868
```

## Checklist before committing

- [ ] Header matches `type(scope)!: description` with exactly one `: ` after the prefix
- [ ] `feat` for features, `fix` for bug fixes
- [ ] Scope (if any) is a noun in parentheses
- [ ] Blank line between header, body, and footers
- [ ] Footer tokens use `-` instead of spaces, and `BREAKING CHANGE` is uppercase
- [ ] Every breaking change is marked with `!` and/or a `BREAKING CHANGE:` footer
- [ ] No vague descriptions ("fix bug", "update code", "wip")
- [ ] Describes only what the diff contains
- [ ] No `Co-Authored-By: Claude` or other AI attribution lines

Don't commit, amend, or push unless the user asked for it.
