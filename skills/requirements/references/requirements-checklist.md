# Requirements checklist

Run this before finalizing the ticket set.

## Decomposition
- [ ] Every ticket is independently implementable and verifiable.
- [ ] No ticket is so large it hides a sub-task; no ticket is so small it is noise.
- [ ] Tickets are ordered by dependency; dependencies are recorded.
- [ ] Each ticket has at least one observable, testable acceptance criterion.
- [ ] "Out of scope" is stated for each ticket to prevent scope creep.

## Completeness
- [ ] The original request is fully covered by the ticket set (nothing dropped).
- [ ] Edge cases, error handling, and empty/invalid inputs are covered.
- [ ] Cross-cutting concerns (config, auth, logging, tests, docs) are assigned to a ticket.
- [ ] Migration / backward-compatibility is a ticket if the change affects existing data or APIs.

## Context
- [ ] `AGENTS.md` was read; conventions and model routing are respected.
- [ ] Existing code was scanned; tickets reference real file paths and avoid rework.
- [ ] Assumptions are listed explicitly for the user to confirm.

## Handoff
- [ ] Each ticket names the model/role that should implement it.
- [ ] The index file lists tickets in build order with dependencies.
- [ ] Remote tickets (if any) are created, deduped, and their numbers stored in the local mirror.
