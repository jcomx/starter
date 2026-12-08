# Backend: jira

Tickets are Jira issues created via the REST API (or a Jira CLI if available).
There is no universal Jira CLI, so use `curl` against the REST API by default.

## Prereqs
- `tasks/config.json` -> `jira.base_url`, `jira.project`, `jira.issue_type`.
- Authentication token available (e.g. env var `JIRA_TOKEN`, or `jira.auth`).

## Config fields
- `jira.project` — Jira project key (e.g. `PROJ`).
- `jira.issue_type` — issue type to create (default `Task`).
- `jira.base_url` — e.g. `https://jira.example.com`.
- `jira.auth` — where the token lives (e.g. `env:JIRA_TOKEN`).

## Create a ticket
```bash
curl -sS -X POST \
  -u "user:${JIRA_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
        "fields": {
          "project": { "key": "PROJ" },
          "issuetype": { "name": "Task" },
          "summary": "<title>",
          "description": "<body>"
        }
      }' \
  "${JIRA_BASE_URL}/rest/api/3/issue"
```
1. Use the `references/ticket-template.md` body as the `description`.
2. Parse the returned `id` / `key` and write it into the local mirror's
   frontmatter (`Tracker: jira <key>`).

## Dedupe
Search existing issues first:
```bash
curl -sS -u "user:${JIRA_TOKEN}" \
  "${JIRA_BASE_URL}/rest/api/3/search/jql?jql=project=PROJ+AND+status!=Done+AND+summary~\"<title>\""
```

## Local mirror
Keep `tasks/NNN-slug.md` in sync with the issue so the artifact stays in git.
