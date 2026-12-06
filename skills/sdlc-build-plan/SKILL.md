---
name: sdlc-build-plan
description: Turn an `sdlc/<timestamp>-<slug>/intent.md` and its `spec.md` (written by sdlc-grill-me and sdlc-design) into an implementation plan that names the files that change, the order of the work, the risks, and the tests that prove it, interrogated and iterated until an engineer who never saw the conversation could implement it, and saved as `plan.md` next to the spec. Use when the user asks for an implementation or build plan for a captured intent and spec, says "plan the build" or "write the plan", or wants the step that follows sdlc-design.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
---

# SDLC Build plan

This is the third step, after `sdlc-grill-me` and `sdlc-design`. Read an `intent.md` and its `spec.md` and write a `plan.md` in the same folder. The plan says exactly how to build the spec into the codebase: which files change, in what order, what could go wrong, and which tests prove each part works.

The bar is the **cold-read test**: an engineer who has never seen this conversation, the intent grilling, or the design discussion must be able to implement the change from `plan.md` alone (plus the repository, the intent, and the spec it links to). If they would have to ask a question, the plan isn't done.

The plan is not the implementation. Don't write the code. Signatures, file skeletons, migration outlines, and short snippets that remove ambiguity are fine. Working code is not.

## Process

1. **Find the inputs.**
   - If the user gave a path or slug, use it.
   - Otherwise list `sdlc/*/spec.md`, pick the newest one without a `plan.md`, and confirm it with the user before going on.
   - Both `intent.md` and `spec.md` must exist. If the spec is missing, stop and suggest running `sdlc-design` first.
   - If `plan.md` already exists in that folder, never overwrite it. Ask whether to revise it or stop. (A draft you wrote yourself in this session for the cold-read check doesn't count; keep updating that one.)
2. **Read both fully.** The intent is the source of truth for *what* and *why*; the spec is the source of truth for *how*. The plan implements the spec. Don't quietly redesign it.
   - If the spec's status is `blocked`, or it has unresolved conflicts that affect the work, tell the user. Plan only if they decide to go ahead, and record that decision and who made it.
   - If the spec turns out to be wrong or incomplete once you look at the code, don't patch it in the plan silently. Raise it with the user, and record the deviation under "Deviations from the spec".
3. **Study the codebase.** Verify every file the spec's "Affected areas" names, and find the ones it missed: callers, tests, fixtures, factories, migrations, config, routes, translations, docs, CI. Find how tests are written and run here, and the exact commands for tests, lint, type checks, and build. Every path in the plan must be real (or explicitly marked as new), and every command must be one that works in this repository: run each one once and check it does what its name says. A command that passes without checking what it claims to (for example, a lint script that only checks one file) goes under "Before you start" as a known gap.
4. **Choose the local skills.** See "Choose the local skills to use" below. Do this before drafting, so the plan follows them from the start.
5. **Draft the plan.** See "Planning rules" below.
6. **Interrogate the plan.** See "Interrogation" below. This is the core of the skill. Don't skip it, even for small changes.
7. **Cold-read check.** See "Cold-read check" below. Fix every gap it finds, then check again until it passes.
8. **Confirm.** Summarise the plan in a few bullets: the order of the work, the riskiest step, the main alternatives rejected, and anything still open. Ask the user whether anything is wrong or missing, and correct what they flag. Only now, after the user confirms, can the status become `ready`.
9. **Write the file.** See "Output" below. Tell the user the path and list any open questions or deviations from the spec.
10. **Offer to commit it.** Ask whether to commit `plan.md` on its own. If a local commit-message skill is available, ask in the same question whether to use it. Commit only if the user agrees, writing the message with that skill if they chose it (otherwise Conventional Commits), for example `docs(sdlc): add <slug> plan`. If they'd rather not, leave it uncommitted: `sdlc-implement-plan` accepts uncommitted files in this `sdlc/<timestamp>-<slug>/` folder and commits them in its start commit.

The user can stop at any time ("that's enough", "write it up"). Then write the file with what you have, set the status to `draft`, and list everything unresolved, including whether the cold-read check was run, under open questions.

## Choose the local skills to use

Local skills can encode how the engineer or team wants work done: where files go, how they're named, how code is written and committed. Which ones apply to this plan is the user's decision. `sdlc-implement-plan` follows the chosen ones while implementing and treats any mismatch with the plan as a departure, so the plan must already agree with them, or every mismatch becomes a stop during implementation.

- **Find them.** List the local skills available in this session, at user level and in the project, wherever your harness keeps them (for example `~/.claude/skills/` and `.claude/skills/` in Claude Code, or `.agents/skills/` elsewhere).
- **Propose and ask.** Pick out the ones that could shape the plan: any skill that decides file locations, file names, structure, test conventions, or the shape of the code in the stack the plan touches, plus any for committing. Say which steps each would affect and why, and ask the user which to use, in one question where they can pick several. Recommend the ones you'd use, but use only the ones they pick.
- **Load the chosen ones.** Load each the way your harness does (the Skill tool in Claude Code, or by reading its `SKILL.md`) and read its instructions. Don't plan from its description alone. For example:
  - `ux-atomic-component`: for every UI component the plan creates or reshapes, use it to decide the atomic stage (atom, molecule, organism, template, page), and with it the path, the name, and what the component composes. Put those paths in "Files that change".
  - A coding-standards skill for the stack (for example, `php-guidelines-from-spatie` for PHP or Laravel): use it for class and file names, where things live, and the patterns the "Do" instructions describe.
  - `git-commit-message`: nothing to plan, but list it so the implementer knows commits follow it.
- **Record them.** List the chosen skills in "Before you start" (or "none"), so `sdlc-implement-plan` starts from the same choice, and on each step list the skills it uses. Where a skill decided something in the plan (a path, a name, a structure), say so in the step, so a reader knows where the decision came from.
- **Skill against spec.** If a skill would place or shape something differently from the spec, follow the skill in the plan unless the spec says why not, and record it under "Deviations from the spec".
- **Missing skills.** If the user's or project's instructions (for example, `CLAUDE.md` or `AGENTS.md`) name a skill that isn't available in this session, say so in the same question and carry on without it. Note it under open questions if it would have shaped the plan.

## Planning rules

- **Files that change.** List every file that will be created, modified, deleted, or renamed, with what changes in it and why. Group by step. Include tests, migrations, config, and docs, not just source files. No "and related files", "etc.", or globs. List only files a step actually changes: a file the spec mentions but the plan leaves alone goes under "Deviations from the spec", not here, because every listed path is one the sync check will let through. Write each path as a full repo-relative path in backticks (`` `src/orders/retry.ts` ``): `sdlc-implement-plan` checks every commit against this table and blocks files that aren't listed in it.
- **Order of work.** Break the work into numbered steps. Each step:
  - is small enough to review on its own, ideally one commit or one pull request;
  - leaves the codebase building, with tests passing, so the work can stop or be shipped after any step;
  - lists its prerequisites (earlier steps, migrations, flags, access, data);
  - says exactly what to do, in terms concrete enough that two engineers would make the same change;
  - lists the chosen skills it uses (see above);
  - names the tests that prove it, one by one, and the command to run them (they're implemented test-first, one at a time). A step with no behaviour to test, such as a migration, config, CI, a dependency upgrade, or docs, names the check that proves it instead;
  - ends with a "done when" that someone else can check.

  Order the steps so that dependencies come first (schema before code that reads it, interfaces before callers), risk surfaces early (do the step most likely to invalidate the plan first, or spike it), and backwards-incompatible changes come behind a flag or after the code that tolerates both states. Write the test before or with the change it proves, not in a final "add tests" step.
- **Proof.** Every functional requirement, non-functional requirement, and acceptance criterion in the spec maps to at least one test or check, with its type (unit, integration, end-to-end, migration, manual, monitoring), its location, and what it asserts. Anything that can't be proven automatically gets a manual check with exact steps and expected results. Any requirement without proof goes under open questions.
- **Rollout and rollback.** If the spec has a rollout section, turn it into steps: flag creation and removal, migration order, deploy order across services, and how to undo each step that's hard to reverse.
- Mark anything you inferred rather than took from the intent, the spec, or the code as "(inferred)".
- **Compute every number you state,** in questions as much as in the document: run the arithmetic (for example with a one-line script) instead of working it out in your head. Worked examples are easy to get wrong, and people act on them. If you can't compute an example, describe it without numbers rather than inventing them. Every expected value in "Prove" and "Done when" must be computed this way.

## Interrogation

Interrogate the draft with the user, one question at a time, the same way `sdlc-grill-me` does: with each question, give your own answer first, backed by what you found in the code, so the user can confirm, correct, or push back. Be critical of your own plan. The purpose is to find what's wrong with it, not to defend it.

Cover at least these three questions, in this order:

1. **What could this change break?** Look beyond the files being edited: other callers of changed functions, consumers of changed APIs, events, or schemas, existing data that doesn't fit the new shape, background jobs and queues in flight during deploy, caches, permissions, performance under real data volumes, other teams or services, and the build or CI itself. For each item, say how the plan prevents it, detects it (which test or check), or accepts it.
2. **Which step is most risky, and why?** Name one. Consider what's hardest to reverse, least understood, most coupled, or most likely to invalidate later steps. Then say how the plan reduces that risk: move it earlier, spike it first, split it, put it behind a flag, add a rollback path, or add a test that fails loudly.
3. **What did you choose not to do?** List the alternatives you considered for the approach, the order, and the testing strategy, and why each was rejected. Include the obvious simpler option and doing less. If the user prefers a rejected option, re-plan.

Follow up on whatever these questions shake loose. Update the draft after each answer, not at the end. Record every question and answer in the plan's interrogation log.

## Cold-read check

Once the interrogation is done, test the plan against a reader who has no context:

- If the Agent tool is available, spawn a fresh subagent (not a fork, which would inherit this conversation). Give it only the path to `plan.md` (write a draft first, marked `draft`) and the repository. Tell it to act as an engineer about to implement the plan, without making any changes, and to report every point where it would have to stop and ask, guess between two readings, or look for something the plan doesn't point to. Don't give it your conclusions or tell it what to look for beyond that.
- If no subagent is available, do the check yourself: re-read the plan as if you'd never seen the conversation, step by step, and ask at each step whether the reader knows exactly which file to open, what to change, how to run the tests, and how to tell they're done.

Treat every gap as a defect in the plan. Fix it, or ask the user if you can't, and check again. Record each round's findings, and what you changed, in the interrogation log. The plan passes when a round finds no gaps that would block an implementer *and* the text it read is the final text. Fixes made after the last round are unchecked: run another round, or, for small fixes, re-read every edited passage in context and check that each still reads correctly on its own.

## Output

Write `plan.md` in the same folder as the `intent.md` and `spec.md` it was built from.

Read the template at [`assets/plan.md`](assets/plan.md) (relative to this skill's directory) and fill it in. Replace every `<placeholder>`. Leave out sections that don't apply instead of padding them. Never drop the files that change, order of work, risks, or proof sections. If one of them is genuinely empty, say so explicitly and why.

- **Author:** propose the name from `git config user.name` (name only, no email) and confirm it during the confirm step. It's a default, not the answer: the person who asked for the plan may not be the one at the keyboard, for example when someone runs this on behalf of a stakeholder. If several people asked for it, list each of them.
- **Created** comes from `date "+%Y-%m-%d %H:%M"`. Don't guess it.
- **Status** is `ready` only if the cold-read check passed on the final text, there are no blocking open questions, and the user confirmed the plan. Otherwise it's `draft` or `blocked`, with the reason. Leave the later statuses (`implementing`, `implemented`), each step's `not started` status, and the empty "Implementation log" section as the template has them: `sdlc-implement-plan` fills them in.
- Give every step an ID (`S1`, `S2`) and trace it to the spec requirements it implements. Every spec requirement must map to at least one step and at least one proof. Anything you can't map goes under open questions.
- Don't edit `intent.md` or `spec.md`.
