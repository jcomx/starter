# Backend: gitlab

Tickets are GitLab issues created with the `glab` CLI.

## Prereqs
- `glab` installed and authenticated (`glab auth status`).
- `tasks/config.json` -> `gitlab.project` set to `group/project`.

## Config fields
- `gitlab.project` — `group/project`.
- `gitlab.labels` — labels to apply (default `["requirement"]`).
- `gitlab.cli` — `glab` (default).

## Create a ticket
1. Write the ticket body to a temp file (from `references/ticket-template.md`).
2. Create the issue:
```bash
glab issue create --project <project> --title "<title>" --label <labels> --description "$(cat <tmp.md>)"
```
3. Capture the returned issue number and write it into the local mirror's
   frontmatter (`Tracker: gitlab #<number>`).

## Dedupe
Check open issues first to avoid duplicates:
```bash
glab issue list --project <project> --label <label> --search "<title>"
```

## Local mirror
Keep `tasks/NNN-slug.md` in sync with the issue so the artifact stays in git.
