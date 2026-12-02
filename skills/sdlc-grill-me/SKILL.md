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
   - Follow up on vague, contradictory, or hand-wavy answers ("it should be fast", "handle errors properly") until they're concrete or the user marks them as an open question.
   - Challenge assumptions. Point out cheaper alternatives, overlaps with existing features, and scope that could be cut. Be direct, not agreeable.
   - Work through each branch of the decision tree. Resolve decisions that others depend on first.
4. **Cover the ground.** Before stopping, make sure you've covered every area in the checklist below that applies. Skip areas that don't apply rather than asking filler questions.
5. **Confirm.** Summarise the intent in a few bullets and ask the user whether it's accurate and complete. Correct anything they flag.
6. **Write the file.** See "Output" below. Tell the user the path when you're done.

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
- The author is the person being grilled, not you. Use their name only, taken from `git config user.name`. Don't include an email address. If it's not set or you're not in a repository, ask the user during the confirm step. If several people answered, list each of them.
- Create the directory if needed. Never overwrite an existing `intent.md`. If the user is revisiting an earlier idea, ask whether to update that file or start a new one.

Read the template at [`assets/intent.md`](assets/intent.md) (relative to this skill's directory) and fill it in. Replace every `<placeholder>`. Leave out sections that don't apply, and don't pad them.

The sections above the log are the distilled result, and the log is the evidence behind it. Every statement in the distilled sections must come from the user's answers or from something you found in the codebase. Mark anything you inferred as "(inferred)" instead of presenting it as decided.
