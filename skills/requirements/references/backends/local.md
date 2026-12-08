# Backend: local

Tickets are markdown files in the repo. No external tooling required.

## Config fields
- `ticket_dir` — where ticket files live (default `tasks`).
- `index_file` — the ordered index (default `tasks/index.md`).
- `local_mirror` — `true` by default; for `local` this is the primary store.

## Create a ticket
1. Write `tasks/NNN-slug.md` from `references/ticket-template.md`.
2. Append the ticket to `index_file` in build order, with its dependencies.

## Dedupe
List existing tickets first:
```bash
ls tasks/*.md 2>/dev/null
```
Skip or merge any that already cover the same unit.

## Index format
```markdown
# Tickets

| # | Title | Type | Depends on | Status |
|---|-------|------|------------|--------|
| 001 | ... | feature | - | proposed |
| 002 | ... | task | 001 | proposed |
```
