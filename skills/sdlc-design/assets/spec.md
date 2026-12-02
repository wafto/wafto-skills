# <Title>: spec

- **Author:** <Name>
- **Created:** <YYYY-MM-DD HH:MM>
- **Intent:** [intent.md](intent.md)
- **Status:** <draft | ready for review | blocked>

## Summary

<Two or three sentences: what will be built, where it fits in the
codebase, and the most important decision or concern.>

## Policy sources

| Area | Source | Notes |
| --- | --- | --- |
| Brand | <skill name, file path, or "none found"> | |
| Security | | |
| UX | | |
| Accessibility | | |
| Coding standards | | |
| <Other> | | |

## Requirements

### Functional

| ID | Requirement | Priority | Traces to |
| --- | --- | --- | --- |
| FR-1 | <The system shall ...> | <MUST / SHOULD / COULD> | <intent section> |

### Non-functional

| ID | Requirement | Priority | Traces to |
| --- | --- | --- | --- |
| NFR-1 | <Performance, security, accessibility, reliability, ...> | | |

### Acceptance criteria

- [ ] <Testable criterion> (FR-1)

## Design

### Overview

<The approach in a few paragraphs. A diagram if it helps.>

### Affected areas

| Area | Path | Change |
| --- | --- | --- |
| <module> | `path/to/file.ext` | <new / modified / removed: what and why> |

### Components

<Each new or changed component: its responsibility, its interface, and
how it fits existing patterns (with file references).>

### Data model

<New or changed entities, fields, indexes, migrations, retention.>

### Interfaces

<APIs, events, jobs, CLI commands: signatures, payloads, errors,
versioning.>

### User experience

<Flows, screens, states (empty, loading, error, success), copy, and
accessibility. Reference the UX and brand rules applied.>

### Security

<Trust boundaries, authentication and authorisation, input handling,
secrets, data protection, abuse cases, and the threats considered
along with their mitigations.>

### Observability

<Logs, metrics, traces, alerts, audit trail.>

### Rollout

<Feature flags, migration order, backwards compatibility, rollback.>

### Testing

<Unit, integration, end-to-end, security, and accessibility tests:
what each covers and where it lives.>

### Alternatives considered

<Design options rejected and why.>

## Compliance

| Policy | Rule | How the design meets it | Status |
| --- | --- | --- | --- |
| <source> | <rule> | <section or requirement ID> | <met / partial / conflict / not applicable> |

## Areas of concern

### Conflicts

<For each conflict, use the block below. Write "None." if there are
none.>

#### C1. <Short title>

- **Involves:** <rule A (source)> vs <rule B or intent requirement (source)>
- **Why both can't be met:** <...>
- **Options:** <option, and its cost> / <option, and its cost>
- **Recommendation:** <...>
- **Decision owner:** <role>
- **Decision:** <pending, or decided by whom and what>

### Risks

- <Risk: likelihood, impact, mitigation>

### Assumptions

- <Assumption: what is being assumed, and how to confirm it>

## Open questions

- <Question, and who can answer it>
