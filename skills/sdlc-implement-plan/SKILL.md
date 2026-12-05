---
name: sdlc-implement-plan
description: Implement an `sdlc/<timestamp>-<slug>/plan.md` (written by sdlc-build-plan) step by step with test-driven development, following Kent Beck's "Make it work, make it right, make it fast", committing each step with its tests, and updating plan.md in the same commit whenever the implementation departs from the plan. Use when the user asks to implement, build, or execute a plan, says "implement the plan", or wants the step that follows sdlc-build-plan.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: 'bash "${CLAUDE_SKILL_DIR:-$HOME/.claude/skills/sdlc-implement-plan}/scripts/check-plan-sync.sh"'
---

# SDLC Implement plan

This is the fourth step, after `sdlc-grill-me`, `sdlc-design`, and `sdlc-build-plan`. Take a `plan.md` and turn it into working, tested, committed code, one step at a time.

Two rules run through everything:

- **Test first.** No production code is written without a failing test that demands it.
- **The plan stays true.** `plan.md` always describes what was actually built. When the implementation departs from the plan, the plan is updated in the same commit as the code that departs from it. A reader of any commit sees code and plan that agree.

## Process

1. **Find the plan.**
   - If the user gave a path or slug, use it.
   - Otherwise list `sdlc/*/plan.md`. Prefer one whose status is `implementing` (resume it). Otherwise pick the newest with status `ready`. Confirm it with the user before going on.
   - If the status is `draft` or `blocked`, say so and stop unless the user decides to go ahead. Record that decision, and who made it, in the implementation log.
2. **Read the intent, the spec, and the plan fully.** The plan is the source of truth for *how* to build; the spec and intent explain *why*, which you need when a step turns out to be wrong.
3. **Prepare.**
   - The working tree must be clean. If it isn't, ask the user what to do with the changes. Don't stash or discard them yourself.
   - If you're on the default branch, propose a branch named after the plan's slug and create it once the user agrees.
   - Run the full test suite, lint, and type check with the commands in the plan's "Before you start". If anything fails before you've changed anything, stop and report it. Don't build on a red baseline.
   - Load any skills that cover the coding standards of the stack you're touching (for example, a PHP/Laravel guidelines skill for a Laravel app) and apply them in the "make it right" phase.
   - Set the plan's status to `implementing`, add an empty "Implementation log" section at the end if it's missing, and commit that on its own (`chore(sdlc): start implementing <slug>`). This also arms the sync hook (see below).
   - Tell the user how you'll commit: one commit per step (more for a large step), on this branch, never pushed unless they ask.
4. **Implement each step in order.** See "Per step" below. When resuming, start at the first step not marked done, and check that the steps marked done really are (their tests pass).
5. **Finish.** See "Finish" below.

The user can stop at any time. Leave the codebase green at the last completed step, leave the status as `implementing`, record where you stopped in the implementation log, and commit it so another session can resume.

## Per step

Work through the step's TDD loop following Kent Beck's **"Make it work, make it right, make it fast"**, in that order and never mixed:

1. **Red.** Write the tests the step's "Prove" names. Run them and confirm they fail, *for the reason you expect*: an assertion about the missing behaviour, not a syntax error, a missing import, or a broken fixture. If a new test passes before you've written any code, stop. Either the behaviour already exists or the test proves nothing. Find out which before going on.
2. **Make it work.** Write the simplest code that makes the failing tests pass. Don't generalise, optimise, or tidy yet. Run the step's tests until they're green, then the full suite to make sure nothing else broke.
3. **Make it right.** With every test green, refactor both the code and the tests: names, duplication, structure, and the project's conventions and coding standards. Run the tests after each refactoring move. Run lint and the type check. Never change behaviour in this phase. If you find behaviour that needs to change, go back to red with a new test.
4. **Make it fast.** Only when the plan, a spec requirement (usually an NFR), or a measurement calls for it. First write a test or benchmark that captures the performance target and confirm it fails. Then optimise until it passes, keeping every other test green. If nothing calls for speed, skip this phase and say so; don't optimise on a hunch.
5. **Check "done when".** Verify the step's "Done when" condition literally, with the command it names. If the step has manual checks you can't run, list them for the user.
6. **Sync the plan.** Mark the step done in `plan.md` (add `- **Status:** done` to the step), and record any departure (see below) in the same edit.
7. **Commit.** Stage the code, the tests, and `plan.md` in one command, then commit in a separate command, so the sync hook sees what's staged. Write the message with the `git-commit-message` skill if it's available, and reference the step ID (for example `feat(orders): retry failed payments with backoff (S3)`). Never use `--no-verify` and never amend a commit you didn't make in this session.

Repeat the red, work, right loop as many times inside a step as the step's tests need. Each loop starts with exactly one failing test.

## Departures from the plan

A departure is anything that makes `plan.md` no longer describe what was built:

- a file changed, added, or removed that the plan doesn't name, or a named file that turned out not to need changing;
- a different approach, signature, schema, or order than the plan says;
- a test added, dropped, or changed from what "Prove" names;
- a step split, merged, added, skipped, or reordered;
- a risk that turned out to be real, or a new one found.

When you hit one:

- **Small and local** (the plan's intent for the step still holds, for example a helper file the plan missed, or a test split in two): update `plan.md` and carry on. Tell the user in your next message.
- **Changes the outcome** (it affects a spec requirement, the riskiest step, another step's assumptions, the rollout, or anything in the intent): stop and ask the user before writing more code. Give your recommendation.
- **The plan is wrong or impossible:** stop, explain what you found, and propose a revised plan. Don't improvise around it.

Updating the plan means editing every section the departure touches ("Files that change", the step itself, "Proof", "Risks"), so the plan reads correctly on its own, and adding an entry to the implementation log:

```markdown
### <YYYY-MM-DD> S<n>: <short title>

- **Planned:** <what the plan said>
- **Actual:** <what was done instead>
- **Why:** <the reason, with file references if useful>
- **Approved by:** <the user's name, or "in-scope adjustment" for small and local departures>
```

Never edit `intent.md` or `spec.md`. If the implementation shows that the spec is wrong, record it in the implementation log and under open questions, and tell the user.

## Sync hook

While this skill is active, a `PreToolUse` hook runs [`scripts/check-plan-sync.sh`](scripts/check-plan-sync.sh) before every Bash command. On `git commit`, it finds the plan whose status is `implementing` and blocks the commit if it changes any file that the plan doesn't name. The file has to appear in the version of `plan.md` that is being committed, so the only way through is to stage the plan update together with the code. Files inside the plan's own `sdlc/` folder are always allowed.

It also blocks `git add ... && git commit` in a single command, because a hook that runs before the command can't see what that command is about to stage.

When the hook blocks a commit, it's telling you about a departure. Treat it as one (see above). Don't work around the hook, don't rename files to dodge it, and don't add a path to the plan without updating the step and the implementation log too.

The hook is mechanical. It catches unplanned files, not a different approach inside a planned file, or a skipped test. Those are your responsibility.

The hook only runs in this Claude Code session. To enforce the same check on every commit in the repository, including the engineer's own, the script also works as a git pre-commit hook:

```sh
bash /absolute/path/to/sdlc-implement-plan/scripts/check-plan-sync.sh --git
```

Resolve the absolute path from `${CLAUDE_SKILL_DIR}` when installing it, because that variable isn't set outside Claude Code. Offer to install it, but only do it if the user agrees. Never overwrite an existing `.git/hooks/pre-commit`. If the project uses a hook manager (husky, lefthook, pre-commit, Captain Hook, GrumPHP), add it to that configuration instead, and keep in mind that committing that configuration affects the whole team.

## Finish

When every step is done:

1. Run the full test suite, lint, type check, and build.
2. Walk the plan's "Proof" table and check that every row has a passing test or a completed check. List the manual checks the user still has to do, with their exact steps.
3. Check the plan against the code once more: every file in "Files that change" was changed as described, and nothing changed that isn't listed.
4. Set the plan's status to `implemented` (or `implemented with open questions`), add a closing entry to the implementation log, and commit it.
5. Summarise for the user: the commits, each departure from the plan and who approved it, the manual checks left, and any open questions. Don't push or open a pull request unless they ask.
