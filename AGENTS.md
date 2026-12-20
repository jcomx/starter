# AGENTS.md

> Canonical, agent-agnostic context for this project. Read this first.
> This file is the single source of truth for conventions, the directory map,
> and model routing. It is symlinked/aliased into agent-specific locations
> (e.g. `CLAUDE.md` -> `AGENTS.md`).

## 1. Project

<!-- One paragraph: what this project is, its goal, and its current stage. -->
_TODO: describe the project._

## 2. Directory map

```
AGENTS.md            # this file (canonical context)
skills/              # agent skills (symlinked into .pi/skills, .claude/skills)
prompts/             # reusable prompt templates / slash commands
tasks/               # ticket output + tracker config (see tasks/config.json)
docs/                # longer-lived documentation
scripts/             # project + agent helper scripts
src/                 # application code
```

## 3. Conventions

<!-- Coding style, naming, commit conventions, branch model, etc. -->
- _TODO: language, formatter/linter, commit message style, branch strategy._
- **Quality gates** (read by the `verify` skill): `build: <cmd>`, `test: <cmd>`,
  `lint: <cmd>` - or leave empty if the project has none.

## 4. Model routing

<!-- Which model/role handles which kind of work. Adjust to your setup. -->
- **Architect / hard reasoning / planning / multi-file refactors:** `qwen3.8:27b-mlx`
- **Fast iteration / standard edits:** `gemma4-26b-mlx`
- **Lightweight subtasks (summaries, high-volume checks):** smaller local model

## 5. Workflow & Skills

The project follows a structured workflow, starting with requirements and progressing through task execution.

### Core Workflow
The **first** agent on a project is the `requirements` skill. It turns a
natural-language idea into a structured, ordered set of tickets.

- Run it: `/skill:requirements <your idea or spec>`
- It resolves the ticket backend from `tasks/config.json` (asks once if missing).
- Tickets are written to `tasks/` (local mirror) and/or the configured tracker.
- Each ticket is then picked up by the appropriate model/role (see §4).

See `skills/requirements/SKILL.md` for the full workflow.

### Verify builder output
After a builder finishes a ticket, the `verify` skill checks the result
independently: the orchestrator spawns ONE fresh, read-only verifier subagent
and hands it artifacts only - spec snapshot, diff pin, gate output - never the
builder's conversation.

- Run it: `/skill:verify <ticket path or spec> [diff range]`
- Use it for changes that matter; self-review is fine for trivial changes when
  tests give feedback, but it must still produce the verdict table - no table
  means unverified.
- The verdict is PASS, FAIL, or FAIL - unverified: any UNVERIFIED acceptance
  criterion, or a gate failure caused by the diff, means the ticket is never
  recorded as verified. A gate failure that also fails identically at base is a
  non-blocking note.
- Scope is one builder output - not a PR review, not cross-builder integration.
  Specialized verifiers (security, edge cases, concurrency) are future work.

See `skills/verify/SKILL.md` for the full workflow.

### Specialized Skills
The `council` skill can be invoked at any stage of the workflow—whether during initial planning, feature design, or while investigating a specific issue—to coordinate multiple models and reach a consensus on complex, judgment-heavy decisions.

- Run it: `/skill:council <your question>`

See `skills/council/SKILL.md` for the full workflow.

## 6. Context files

When starting work, read this file first, then any context files the user or a
ticket points to. If code already exists, scan it (`find`, `rg`, `read`) before
planning so tickets reference real paths and avoid rework.
