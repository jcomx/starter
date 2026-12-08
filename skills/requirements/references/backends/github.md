# Backend: github

Tickets are GitHub issues created with the `gh` CLI.

## Prereqs
- `gh` installed and authenticated (`gh auth status`).
- `tasks/config.json` -> `github.repo` set to `owner/repo`.

## Config fields
- `github.repo` — `owner/repo`.
- `github.labels` — labels to apply (default `["requirement"]`).
- `github.cli` — `gh` (default).

## Create a ticket
1. Write the ticket body to a temp file (from `references/ticket-template.md`).
2. Create the issue:
```bash
gh issue create --repo <repo> --title "<title>" --label <labels> --body-file <tmp.md>
```
3. Capture the returned issue number and write it into the local mirror's
   frontmatter (`Tracker: github #<number>`).

## Dedupe
Check open issues first to avoid duplicates:
```bash
gh issue list --repo <repo> --label <label> --state open --search "<title>"
```

## Local mirror
Keep `tasks/NNN-slug.md` in sync with the issue so the artifact stays in git.
