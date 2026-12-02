---
name: sdlc-design
description: Turn an `sdlc/<timestamp>-<slug>/intent.md` (written by sdlc-grill-me) into a requirements and design spec for building it into the existing codebase, checked against the project's brand guidelines, security policies, and UX standards, and saved as `spec.md` next to the intent. Use when the user asks to design, spec, or plan a captured intent, says "write the spec", or wants the step that follows sdlc-grill-me.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
---

# SDLC design

This is the second step after `sdlc-grill-me`. Read an `intent.md` and write a `spec.md` in the same folder. The spec covers requirements and design for building the intent into the existing codebase. It should be complete enough to hand to an engineering team without them having to come back with questions.

The spec describes *how* the system will meet the intent. It is not the implementation. Interface signatures, schemas, and short illustrative snippets are fine. Working code is not.

## Process

1. **Find the intent.**
   - If the user gave a path or slug, use it.
   - Otherwise list `sdlc/*/intent.md`, pick the newest one without a `spec.md`, and confirm it with the user before going on.
   - If `spec.md` already exists in that folder, never overwrite it. Ask whether to revise it or stop.
2. **Read the intent fully,** including the interrogation log. The intent is the source of truth for *what* and *why*. Don't quietly change it. If the design can't meet part of the intent, record that as a concern (see below).
3. **Resolve blocking gaps only.** If an open question in the intent, or a gap you find, blocks a design decision, ask the user about it. Ask one question at a time and give a recommended answer. Don't re-run the grilling. Gaps that don't block design go under open questions.
4. **Study the codebase.** Find the architecture, conventions, the modules and data the feature touches, existing patterns to reuse, the test setup, and CI/deploy. Every design decision should point to concrete files (`path/to/file.ext:line`) where it can. Prefer extending existing patterns to inventing new ones. When the design departs from an existing pattern, say why.
5. **Gather the policies.** See "Policies" below. Do this before designing, not afterwards as a check.
6. **Design.** Write requirements first, then the design that meets them. Check each design choice against the gathered policies as you go.
7. **Check compliance.** Fill in the compliance table, with one row for each applicable policy rule. Every row that is not "met" needs an entry under areas of concern.
8. **Confirm.** Summarise the design, the key decisions, and every conflict in a few bullets. Ask the user whether anything is wrong or missing, and correct what they flag. Don't resolve conflicts on the user's behalf unless they decide them here. If they do, record the decision and who made it.
9. **Write the file.** See "Output" below. Tell the user the path and list any unresolved conflicts.

## Policies

The spec has to conform to the project's **brand guidelines**, **security policies**, and **UX standards**, along with any other standards that apply (accessibility, coding style, language and framework guidelines, legal or privacy rules).

Collect them from every source available:

- **Skills.** Look through the skills available in this session for any that cover brand, design system, security, UX, accessibility, privacy, or coding standards for the stack the feature touches. For example, use a PHP/Laravel guidelines skill if the feature touches a Laravel app. Load each relevant skill with the Skill tool and apply it. Don't rely on the skill's description alone.
- **Repository.** Check `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `SECURITY.md`, `docs/`, ADRs, design tokens and theme files, component libraries, lint and formatter configs, and CI security checks such as SAST, dependency scanning, and secret scanning.
- **The intent itself.** Constraints the user stated count as policy for this feature.

Rules:

- List every source you used in the spec's "Policy sources" table.
- **Never invent policy.** If no source covers an area (for example, there are no brand guidelines), write that in the table and under areas of concern. You may fall back to a recognised baseline, such as OWASP ASVS for security or WCAG 2.2 AA for accessibility, but label it as a baseline and not as company policy.
- Quote or name the specific rule you're applying, so a reviewer can check it.

## Conflicts and concerns

This is the most important part of the spec for reviewers. Don't hide it, soften it, or settle it silently.

- **Policy against policy.** Two rules can't both be met. Example: the brand requires a light-grey text colour that fails the accessibility contrast standard.
- **Policy against intent.** The user wants something a policy forbids. Example: the intent asks for passwordless magic links, but the security policy requires MFA.
- **Codebase against design.** The existing code makes the clean design impractical, or forces a trade-off.

For each conflict, write down:

- The rules or requirements involved, with their sources.
- Why they can't all be met.
- The options and what each one costs.
- Your recommendation and the reason for it. By default, legal, security, and accessibility requirements should outweigh brand and convenience. Still flag the conflict, because who decides is not up to you.
- Who needs to decide (for example, security, design, or product). If you know the decision, record it.

If any conflict blocks implementation, set the spec's status to `blocked` and say what would unblock it.

Also record risks, assumptions you made, and anything in the intent you couldn't verify against the code.

## Output

Write `spec.md` in the same folder as the `intent.md` it was built from.

Read the template at [`assets/spec.md`](assets/spec.md) (relative to this skill's directory) and fill it in. Replace every `<placeholder>`. Leave out sections that don't apply instead of padding them. Never drop the compliance or areas-of-concern sections, though. If there are no concerns, say so explicitly.

- **Author** is the person who asked for the spec. Use their name only, from `git config user.name`, and no email. If it's not set, ask.
- **Created** comes from `date "+%Y-%m-%d %H:%M"`. Don't guess it.
- Give every requirement an ID (`FR-1`, `NFR-1`) and trace it to the intent section it comes from. Every intent goal and acceptance criterion must map to at least one requirement. Anything you can't map goes under areas of concern.
- Mark anything you inferred rather than took from the intent, the code, or a policy as "(inferred)".
- Don't edit `intent.md`.
