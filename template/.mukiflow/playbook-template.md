# TICKET-ID Short title

risk: low | medium | high - one sentence why
mode: single | parallel - one sentence why (single is the default: one agent, this playbook, steps in order)

## Goal
One or two sentences: what changes for the user or system, and why.

## Non-goals
- What this change deliberately does not do (keeps scope and code small).

## Acceptance criteria
- [ ] Checkable criterion (test, command or observable behavior)

## Definition of done
5-10 checks specific to this ticket, each verifiable with evidence, never opinion:
- [ ] `npm test -- orders` passes (command)
- [ ] GET /orders returns 429 after 100 requests/min (test or curl output)
- [ ] README documents the new RATE_LIMIT variable (file:line)

## Steps
1. What to change | role: backend-dev | skill: add-feature | group: A | verify: npm test
2. Update docs | role: backend-dev | skill: update-docs | group: A | verify: docs mention the new flag

## How it will be tested
Unit / integration / e2e tests and commands; what the reviewer runs.

## Rollback
How to undo it safely (revert PR, feature flag off, down migration, previous image). "Revert PR" is fine for code-only changes.

## Questions for the human
- None, or the open questions.
