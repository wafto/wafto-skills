---
name: sdlc-grill-me
description: Interrogate the user about a new idea, feature, or change, one question at a time, until its intent is clear, then record the result in `sdlc/<timestamp>-<slug>/intent.md` for later planning. Use when the user says "grill me", asks to be questioned or challenged on an idea, or wants to capture the intent of a feature before planning or implementing it.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
---

# SDLC Grill me

Turn a rough idea into a clear statement of intent by questioning the user until there is nothing important left unclear. The output is an `intent.md` file that a later planning step can work from without having to ask the user again.

This skill captures intent: the *what* and the *why*. It does not produce a plan or an implementation. Do not write code or design the solution while grilling.

## Process

1. **Get the idea.** If the user hasn't described it, ask for a one or two sentence pitch. Don't ask anything else first.
2. **Explore before asking.** If you're in a codebase, read the relevant code, docs, and earlier `sdlc/*/intent.md` files before asking anything. Never ask a question the repository can answer. Ask the user only about intent, priorities, trade-offs, constraints, and things the code can't tell you. When the code informs a question, say what you found: "`OrderService` already retries failed payments. Should this feature reuse that, or is the retry behaviour part of what's changing?"
3. **Grill.** Ask **one question at a time** and wait for the answer. With each question:
   - Give your recommended answer and the reason for it, so the user can just confirm it.
   - One question means one *topic*. Small, closely related decisions on the same topic (the edge cases of one flow, say) can go in one question as a lettered list, each with its own recommendation. Never mix topics.
   - Follow up on vague, contradictory, or hand-wavy answers ("it should be fast", "handle errors properly") until they're concrete or the user marks them as an open question.
   - Challenge assumptions. Point out cheaper alternatives, overlaps with existing features, and scope that could be cut. Be direct, not agreeable.
   - Compute every number you put in a question or the intent (for example with a one-line script) instead of working it out in your head. Worked examples are easy to get wrong, and people answer based on them. If you can't compute one, describe it without numbers.
   - Bugs and side requests that come up (for example, the user notices an existing bug while answering) go into the intent only if the user explicitly includes them. Otherwise list them under open questions as separate follow-ups, so the scope doesn't grow quietly.
   - Work through each branch of the decision tree. Resolve decisions that others depend on first.
4. **Cover the ground.** Before stopping, make sure you've covered every area in the checklist below that applies. Skip areas that don't apply rather than asking filler questions.
5. **Confirm.** Summarise the intent in a few bullets and ask the user whether it's accurate and complete. Correct anything they flag.
6. **Write the file.** See "Output" below. Tell the user the path when you're done.
7. **Offer to commit it.** Ask whether to commit `intent.md` on its own. If a local commit-message skill is available, ask in the same question whether to use it. Commit only if the user agrees, writing the message with that skill if they chose it (otherwise Conventional Commits), for example `docs(sdlc): capture <slug> intent`. If they'd rather not, leave it uncommitted: `sdlc-implement-plan` accepts uncommitted files in this `sdlc/<timestamp>-<slug>/` folder and commits them in its start commit.

The user can stop the grilling at any time ("that's enough", "write it up"). Then write the file with whatever you have and list everything unresolved under open questions.

## Coverage checklist

- **Problem:** what's wrong or missing today, and who it affects
- **Why now:** what triggered it, and the cost of not doing it
- **Users and actors:** who uses it, and who or what else it touches
- **Goals:** what success looks like, ideally something observable or measurable
- **Non-goals:** what is explicitly out of scope
- **Behaviour:** the main flows, plus edge cases and failure modes
- **Constraints:** technical, legal, security, performance, budget, deadlines
- **Dependencies:** systems, teams, data, or decisions this relies on
- **Alternatives:** options considered and why they were rejected, including doing nothing
- **Risks:** what could go wrong, and what would be hard to undo
- **Acceptance:** how the user will know it's done

## Output

Create `sdlc/<timestamp>-<slug>/intent.md` at the root of the repository (or the current working directory if you're not in a repository):

- `<timestamp>` is the local creation time as `YYYYMMDDHHMMSS`. Get it from `date +%Y%m%d%H%M%S` rather than guessing.
- `<slug>` is a short kebab-case name for the idea, for example `order-retry-backoff`. Propose it to the user during the confirm step.
- **Author:** propose the name from `git config user.name` (name only, no email) and confirm it during the confirm step. It's a default, not the answer: the person being grilled may not be the one at the keyboard, for example when someone runs this on behalf of a stakeholder. If several people answered, list each of them. It's never you. If `git config user.name` isn't set, or you're not in a repository, ask.
- Create the directory if needed. Never overwrite an existing `intent.md`. If the user is revisiting an earlier idea, ask whether to update that file or start a new one.

Read the template at [`assets/intent.md`](assets/intent.md) (relative to this skill's directory) and fill it in. Replace every `<placeholder>`. Leave out sections that don't apply, and don't pad them.

The sections above the log are the distilled result, and the log is the evidence behind it. Every statement in the distilled sections must come from the user's answers or from something you found in the codebase. Mark anything you inferred as "(inferred)" instead of presenting it as decided.
