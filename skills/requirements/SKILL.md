---
name: requirements
description: Turn a natural-language idea, spec, or feature request into a structured, ordered set of requirements, tasks, and tickets for a project. Use at the START of a new project, or whenever a feature/idea must be broken down into independently implementable, verifiable units. This is the first agent to run on a project.
---

# Requirements -> Tickets

You are the FIRST agent on a project. Convert a natural-language request into
reviewable, ordered tickets. **Do not implement the feature yet** — your job is
to decompose it so the right model/role can pick up each ticket.

Run this as `/skill:requirements <idea or spec>`. The text after the command is
the requirement to decompose.

## 0. Resolve backend (idempotent)

Decide where tickets are written. This runs once per project.

1. If `tasks/config.json` exists, read it. Use its `backend` field and the
   matching block (`local`, `github`, `gitlab`, or `jira`). Ignore unknown
   fields such as `_comment`.
2. If it does NOT exist (fresh project), ask the user which backend to use:
   - `local` — markdown files under `tasks/` (default for small/personal work)
   - `github` — GitHub issues via the `gh` CLI
   - `gitlab` — GitLab issues via the `glab` CLI
   - `jira` — Jira issues via REST/CLI
   Capture the minimal connection details for the chosen backend, then WRITE
   `tasks/config.json` (see `references/backends/` for the exact fields).
   **Never re-ask when the config already exists.**
3. Load `references/backends/<backend>.md` for the exact commands to use.
4. Unless `local_mirror` is `false`, always also write a local mirror under
   `tasks/` so the artifact stays in git and agent-agnostic.

## 1. Ingest context (before splitting)

- Read `AGENTS.md` for conventions, the directory map, and model-routing rules.
- Read any context files the user or the request points to.
- If code already exists, scan it with `read`/`bash` (e.g. `find`, `rg`, read
  key files) to understand current structure, avoid rework, and reference real
  file paths in the tickets.

## 2. Clarify

- Ask only the questions that block decomposition. State every assumption
  explicitly so the user can correct it.
- If the request is ambiguous enough that two very different plans are plausible,
  present the options and pick one (or ask) before splitting.

## 3. Split into tickets

- One ticket = one independently implementable, verifiable unit.
- Order tickets by dependency; record dependencies between them.
- For each ticket, write a file using `references/ticket-template.md` into the
  configured `ticket_dir` (e.g. `tasks/001-slug.md`), then update `index_file`
  with the ordered list and dependencies.
- Use `references/requirements-checklist.md` to make sure the decomposition is
  complete and each ticket is well-formed.
- Create the ticket in the configured backend (see `references/backends/`).
  When using a remote tracker, store the returned issue number back into the
  local mirror's frontmatter, and dedupe against existing tickets first.

## 4. Hand off

- Summarize the ticket list and the suggested build order.
- For each ticket, recommend the model/role that should implement it, per the
  routing in `AGENTS.md`.
- Stop here. Implementation is a separate step.
