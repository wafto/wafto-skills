---
name: sdlc-implement-plan
description: Implement an `sdlc/<timestamp>-<slug>/plan.md` (written by sdlc-build-plan) step by step with test-driven development, following Kent Beck's "Make it work, make it right, make it fast", committing each step with its tests, and updating plan.md in the same commit whenever the implementation departs from the plan. Use when the user asks to implement or execute a plan.md from sdlc-build-plan, says "implement the plan", or wants the step that follows sdlc-build-plan.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: 's="${CLAUDE_SKILL_DIR:-$HOME/.claude/skills/sdlc-implement-plan}/scripts/check-plan-sync.sh"; if bash -n "$s" 2>/dev/null; then bash "$s"; else echo "check-plan-sync.sh has a syntax error, so plan sync was not checked" >&2; fi'
---

# SDLC Implement plan

This is the fourth step, after `sdlc-grill-me`, `sdlc-design`, and `sdlc-build-plan`. Take a `plan.md` and turn it into working, tested, committed code, one step at a time.

Two rules run through everything:

- **Test first.** No production code is written without a failing test that demands it. Steps that have no behaviour to test (see "Steps without a test to write") are proven another way, never skipped.
- **The plan stays true.** `plan.md` always describes what was actually built. When the implementation departs from the plan, the plan is updated in the same commit as the code that departs from it. A reader of any commit sees code and plan that agree.

## Process

1. **Find the plan.**
   - If the user gave a path or slug, use it.
   - Otherwise list `sdlc/*/plan.md`. Prefer one whose status is `implementing` (resume it). Otherwise pick the newest with status `ready`. Confirm it with the user before going on.
   - If the status is `draft` or `blocked`, say so and stop unless the user decides to go ahead. Record that decision, and who made it, in the implementation log.
2. **Read the intent, the spec, and the plan fully.** The plan is the source of truth for *how* to build; the spec and intent explain *why*, which you need when a step turns out to be wrong.
3. **Prepare.**
   - The working tree must be clean, apart from the plan's own `sdlc/` folder. Uncommitted `intent.md`, `spec.md`, or `plan.md` there are expected: they go into the start commit. For any other change, ask the user what to do with it. Don't stash or discard it yourself.
   - If you're on the default branch, propose a branch named after the plan's slug and create it once the user agrees.
   - Run the full test suite, lint, and type check with the commands in the plan's "Before you start". If anything fails before you've changed anything, stop and report it. Don't build on a red baseline.
   - Find the engineer's own skills and decide which steps each one covers. See "Use the engineer's skills" below. Tell the user which skills you'll use for which steps.
   - Set the plan's status to `implementing`, add an empty "Implementation log" section at the end if it's missing (plans from older templates may lack it, along with the per-step status lines), and commit that, together with any uncommitted files in the plan's `sdlc/` folder, on its own (`chore(sdlc): start implementing <slug>`). This also arms the sync hook (see below).
   - Tell the user how you'll commit: one commit per step (more for a large step), on this branch, never pushed unless they ask.
4. **Implement each step in order.** Set the step's status to `in progress` when you start it. See "Per step" below. When resuming, start at the first step not marked done, and check that the steps marked done really are (their tests pass). If a step is `in progress`, read its status note and the last commit, and continue from there.
5. **Finish.** See "Finish" below.

The user can stop at any time:

- **Between steps:** leave the plan's status as `implementing` and commit nothing extra. The next session resumes at the first step not marked done.
- **In the middle of a step:** don't discard or stash the work. Set the step's status to `in progress: <what's done, what's next, which test is failing and why>`, and commit the work and the plan together, with a description that says what's done and marks the step as unfinished, for example `feat(orders): add retry loop, backoff still missing (S3, in progress)`. Don't write "wip": commit-message conventions such as `git-commit-message` reject it. This is the only commit allowed to have failing tests. The next session continues on top of it. Don't squash or rewrite it unless the user asks.

## Use the engineer's skills

The engineer's own skills encode how they want work done. Prefer them over your default way of doing the same task, and over generic or third-party skills that overlap with them.

- **Find them.** Look at the skills available in this session that live in `~/.claude/skills/` (user level) or the project's `.claude/skills/`. A skill is the engineer's own when its frontmatter `metadata.author` matches `git config user.name`. Project skills count as the team's own whatever the author. Skills installed and managed by other tools (vendor folders, synced skills) don't count, even when they sit in the same folders.
- **Match them to the work.** Start from the skills the plan lists in "Before you start" and on each step (`sdlc-build-plan` already planned with them), then check for any it missed. For each step, decide which skills cover what it does: committing, creating components, writing code in a given language or framework, writing tests, migrations, docs. Load each one with the Skill tool when the step needs it, and follow its instructions. Don't work from its description alone.
- **Examples,** when they're installed:
  - `git-commit-message`: every commit, including the start, work-in-progress, and finish commits. When it's installed, using it isn't optional. Without it, follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).
  - `ux-atomic-component`: every step that creates or reshapes a UI component.
  - A coding-standards skill for the stack (for example, `php-guidelines-from-spatie` for PHP or Laravel): every step that writes code in that stack, applied while writing and checked again in "make it right".
- **Missing skills.** If the engineer's instructions (for example, their `CLAUDE.md`) name a skill that isn't available in this session, tell the user once during "Prepare" and carry on without it. Don't try to load it, and don't stop for it.
- **Precedence.** This skill's rules come first: test first, one green commit per step, plan and code in sync. If another skill would skip a test or commit differently, keep the TDD loop and the commit rules, and follow the other skill for everything else.
- **Skill against plan.** If a skill would do something differently from the plan (for example, `ux-atomic-component` classifies a component as a molecule and places it somewhere other than the path the plan names), that's a departure. Handle it as one (see below) and recommend following the skill unless the plan says why not.
- When you mark a step done, list the skills that shaped it, for example `- **Status:** done (skills: ux-atomic-component, git-commit-message)`, so a reviewer knows which conventions to check against.

## Per step

Work through the step following Kent Beck's **"Make it work, make it right, make it fast"**, in that order and never mixed.

The step's "Prove" is the checklist of tests the step needs. Take them one at a time: each pass through red, work, and right adds exactly one test, and the loop ends when every test in "Prove" exists and passes.

1. **Red.** Write the next test from "Prove". Run it and confirm it fails, *for the reason you expect*: an assertion about the missing behaviour, not a syntax error, a missing import, or a broken fixture. For a new module or function, first add an empty stub (for example `export function splitShares() {}`) so the test fails on its assertion rather than on the import. If the new test passes before you've written any code for it, stop. Either the behaviour already exists or the test proves nothing. Find out which with a mutation: temporarily break the code the test is meant to guard (swap an operator, remove a guard, return early), check that the test now fails, and restore the code. If it still passes, fix the test. With a detailed plan, many tests pass the moment they're written because earlier code already implements them; that's expected, but each one still gets the mutation check.
2. **Make it work.** Write the simplest code that makes the failing test pass. Don't generalise, optimise, or tidy yet. Run the step's tests until they're green.
3. **Make it right.** With every test green, refactor both the code and the tests: names, duplication, structure, and the project's conventions and coding standards. Run the step's tests after each refactoring move. Never change behaviour in this phase. If you find behaviour that needs to change, go back to red with a new test.

Go back to red for the next test in "Prove" until there are none left. Then, once per step:

4. **Make it fast.** Only when the plan, a spec requirement (usually an NFR), or a measurement calls for it. First write a test or benchmark that captures the performance target and confirm it fails. Then optimise until it passes, keeping every other test green. If nothing calls for speed, skip this phase and say so; don't optimise on a hunch.
5. **Check the whole step.** Run the full test suite, lint, and the type check. If a test fails and looks flaky (it passes on a rerun with no change), rerun it once to confirm, note it in the implementation log, and tell the user. Don't mark a flaky test as skipped and don't retry until it happens to pass.
6. **Review the diff.** Read `git diff` for the step against its "Do". Revert anything the step didn't ask for, such as a reworded paragraph or an unrelated tidy-up in a planned file, or treat it as a departure. The hook can't see extra changes inside a planned file.
7. **Check "done when".** Verify the step's "Done when" condition literally, with the command it names. If the step has manual checks you can't run, list them for the user.
8. **Sync the plan.** Set the step's status in `plan.md` to `done` (with the skills that shaped it, see above), and record any departure (see below) in the same edit.
9. **Commit.** Stage the code, the tests, and `plan.md` in one command, then commit in a separate command, so the sync hook sees what's staged. Write the message with the `git-commit-message` skill (or Conventional Commits if it isn't installed), and reference the step ID (for example `feat(orders): retry failed payments with backoff (S3)`). Never use `--no-verify` and never amend a commit you didn't make in this session.

## Steps without a test to write

Some steps have no behaviour for a unit or integration test to pin down: migrations, configuration, CI changes, dependency upgrades, feature flags, documentation. Don't force a fake test, and don't skip proof. Prove the step with the check its "Done when" names, run before the change (to see it fail or show the old state) and after (to see it pass):

- **Migrations:** run up, then down, then up again against a disposable database, and check the schema. If the project tests migrations, add one.
- **Configuration and CI:** run the build, lint, or pipeline step the change affects, and show the output.
- **Dependency upgrades:** the full suite and the build pass, and the changelog entries that matter are checked against how the code uses the dependency.
- **Documentation:** links and code samples work.

If a step's "Done when" doesn't name a check like this, that's a gap in the plan. Propose one, add it to the plan, and treat it as a small departure.

## Departures from the plan

A departure is anything that makes `plan.md` no longer describe what was built:

- a file changed, added, or removed that the plan doesn't name, or a named file that turned out not to need changing;
- a change inside a planned file that its step doesn't ask for;
- a different approach, signature, schema, or order than the plan says;
- a test added, dropped, or changed from what "Prove" names;
- a step split, merged, added, skipped, or reordered;
- a risk that turned out to be real, or a new one found.

When you hit one:

- **Small and local:** update `plan.md` and carry on. Tell the user in your next message. A departure is small and local only if *all* of these hold:
  - the step still implements the same requirements and proves them with at least the same tests;
  - it touches only modules the step already touches (a new private helper next to a planned file is fine);
  - no public interface changes: exported functions, classes, routes, APIs, events, CLI commands, or UI behaviour another step or the spec relies on;
  - no new dependency, schema or data change, configuration or environment variable, permission, or flag;
  - no other step needs to change because of it.
- **Changes the outcome:** anything that fails even one of those tests, or affects a spec requirement, the riskiest step, the rollout, or the intent. Stop and ask the user before writing more code. Give your recommendation. When in doubt, it's this one.
- **The plan is wrong or impossible:** stop, explain what you found, and propose a revised plan. Don't improvise around it.

Updating the plan means editing every section the departure touches ("Files that change", with each path as a full repo-relative path in backticks; the step itself; "Proof"; "Risks"), so the plan reads correctly on its own, and adding an entry to the implementation log:

```markdown
### <YYYY-MM-DD> S<n>: <short title>

- **Planned:** <what the plan said>
- **Actual:** <what was done instead>
- **Why:** <the reason, with file references if useful>
- **Approved by:** <the user's name, or "in-scope adjustment" for small and local departures>
```

Never edit `intent.md` or `spec.md`. If the implementation shows that the spec is wrong, record it in the implementation log and under open questions, and tell the user.

## Sync hook

While this skill is active, a `PreToolUse` hook runs [`scripts/check-plan-sync.sh`](scripts/check-plan-sync.sh) before every Bash command. On `git commit`, it works out which repository the commit is for, following any `cd <dir>` before the commit and `git -C <dir>`, so it still works when the repository isn't the session's directory. Then it finds the plan whose status is `implementing` and blocks the commit if it changes any file that isn't listed, as a full repo-relative path in backticks (`` `src/orders/retry.ts` ``), in the plan's "Files that change" section. A path mentioned anywhere else in the plan doesn't count. The file has to be listed in the version of `plan.md` that is being committed, so the only way through is to stage the plan update together with the code. Files inside the plan's own `sdlc/` folder are always allowed.

It also blocks `git add ... && git commit` in a single command, because a hook that runs before the command can't see what that command is about to stage.

When the hook blocks a commit, it's telling you about a departure. Treat it as one (see above). Don't work around the hook, don't rename files to dodge it, and don't add a path to the plan without updating the step and the implementation log too.

The hook is mechanical. It catches unplanned files, not a different approach inside a planned file, extra changes inside a planned file, or a skipped test. Those are your responsibility (see "Review the diff" in "Per step").

If the hook's script has a syntax error, the hook skips the check and prints a warning instead of blocking. If you see that warning, tell the user: the commits it let through weren't checked. After changing the script, run `bash scripts/test-check-plan-sync.sh`.

The hook only runs in this Claude Code session. To enforce the same check on every commit in the repository, including the engineer's own, the script also works as a git pre-commit hook:

```sh
bash /absolute/path/to/sdlc-implement-plan/scripts/check-plan-sync.sh --git
```

Use the absolute path `${CLAUDE_SKILL_DIR}/scripts/check-plan-sync.sh` in the pre-commit hook. Offer to install it, but only do it if the user agrees, and warn them first: while a plan on the current branch is `implementing`, it blocks *every* commit on that branch that touches a file the plan doesn't list, including their own quick fixes. Never overwrite an existing `.git/hooks/pre-commit`. If the project uses a hook manager (husky, lefthook, pre-commit, Captain Hook, GrumPHP), add it to that configuration instead, and keep in mind that committing that configuration affects the whole team.

## Finish

When every step is done:

1. Run the full test suite, lint, type check, and build.
2. Walk the plan's "Proof" table and check that every row has a passing test or a completed check. List the manual checks the user still has to do, with their exact steps.
3. Check the plan against the code once more: every file in "Files that change" was changed as described, and nothing changed that isn't listed.
4. Set the plan's status to `implemented` (or `implemented: open questions` if any remain), add a closing entry to the implementation log, and commit it.
5. Summarise for the user: the commits, each departure from the plan and who approved it, the manual checks left, and any open questions. Don't push or open a pull request unless they ask.
