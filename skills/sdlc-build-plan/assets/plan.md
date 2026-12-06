# <Title>: plan

- **Author:** <Name>
- **Created:** <YYYY-MM-DD HH:MM>
- **Intent:** [intent.md](intent.md)
- **Spec:** [spec.md](spec.md)
- **Status:** <draft | ready | blocked: reason>
  <!-- sdlc-implement-plan later sets: implementing | implemented |
  implemented: open questions -->

## Summary

<Two or three sentences: what will be built, how many steps, the riskiest
step, and anything an implementer must know before starting.>

## Before you start

- **Prerequisites:** <access, accounts, services, data, decisions, other
  work that must land first>
- **Setup:** <commands to get a working environment, if not standard>
- **Skills:** <the local skills the user chose for this plan, e.g.
  `ux-atomic-component`, `git-commit-message`, or "none">
- **Commands:**
  - Tests: `<command>`
  - Lint / format: `<command>`
  - Type check: `<command>`
  - Build: `<command>`

## Files that change

<Every file, as a full repo-relative path in backticks. sdlc-implement-plan
blocks any commit that touches a file not listed here.>

| Path | Change | Step | Why |
| --- | --- | --- | --- |
| `path/to/file.ext` | <new / modified / deleted / renamed> | S1 | <what changes and which requirement it serves> |

## Order of work

### S1. <Short title>

- **Status:** not started
- **Implements:** <FR-1, NFR-2>
- **Depends on:** <none, or earlier steps and prerequisites>
- **Files:** `path/to/file.ext`, `path/to/test.ext`
- **Skills:** <skills this step uses and what each decided, or "none">
- **Do:**
  1. <Concrete change, precise enough that two engineers would make the
     same one. Signatures or short snippets only where they remove
     ambiguity.>
- **Prove:** <tests to write or update, one per line, each with what it
  asserts, and the command to run them. For a step with no behaviour to
  test (migration, config, CI, dependency, docs), the check that proves
  it instead>
- **Done when:** <checkable condition with the command that checks it,
  e.g. "`<command>` passes and the new test fails if the guard in X is
  removed">
- **Rollback:** <how to undo this step, if it's not just a revert>

## Proof

| Requirement | Test or check | Type | Location | Asserts |
| --- | --- | --- | --- | --- |
| FR-1 | <test name> | <unit / integration / e2e / migration / manual / monitoring> | `path/to/test.ext` | <what it proves> |

### Manual checks

<Only for what can't be automated: exact steps and expected results.>

## Risks

### What could break

| What | How it could break | Prevented / detected by | Step |
| --- | --- | --- | --- |
| <caller, consumer, data, job, service> | <failure mode> | <guard, test, flag, monitor, or "accepted: why"> | S1 |

### Riskiest step

<Which step, why it's the riskiest, and how the plan reduces that risk.>

### Rollout and rollback

<Flags, migration and deploy order, how to undo steps that are hard to
reverse, and what to watch after release.>

## Alternatives not chosen

- <Option, for the approach, the order, or the testing strategy, and why
  it was rejected>

## Deviations from the spec

<Where the plan differs from spec.md, why, and who agreed. Write "None."
if there are none.>

## Open questions

- <Question, who can answer it, and which steps it blocks>

## Interrogation log

<Each question asked about the plan, with the answer and what changed in
the plan as a result, in order. Then each cold-read round: the gaps it
found and how they were fixed.>

**Q1. What could this change break?**
<answer, and changes made>

**Q2. Which step is most risky?**
<answer, and changes made>

**Q3. What did we choose not to do?**
<answer, and changes made>

**Cold read, round 1**
<gaps found, and fixes>

## Implementation log

<Filled in by sdlc-implement-plan: departures from the plan, who approved
them, flaky tests, and where work stopped. Leave empty.>
