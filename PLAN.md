# Starter Repo — AI Agents Setup Plan

## Goal
Create a reusable, agent-agnostic `starter` template repository for AI coding agent workflows (supporting **Pi**, **Claude Code**, and other compatible agents) from a single canonical source of truth.

## Agent-Agnostic Architecture & Symlink Strategy
Instead of maintaining duplicate `.pi/` and `.claude/` directories, keep all shared instructions, skills, and prompts in generic root-level files and directories, and expose them to specific agents via symlinks:

- **Canonical Sources:**
  - `AGENTS.md` — shared project conventions, directory map, workflows, and model-routing guidelines.
  - `skills/` — reusable agent skills.
  - `prompts/` — reusable prompt templates / slash commands.
- **Agent Symlinks (managed via `scripts/link-agents.sh` or committed relative symlinks):**
  - **Pi (`.pi/`):**
    - `.pi/skills` -> `../skills`
    - `.pi/prompts` -> `../prompts`
    - *(Pi reads root `AGENTS.md` natively.)*
  - **Claude Code (`.claude/`):**
    - `CLAUDE.md` (or `.claude/CLAUDE.md`) -> `AGENTS.md` (or `../AGENTS.md`)
    - `.claude/skills` -> `../skills`
    - `.claude/commands` -> `../prompts`

## Model & Cost Strategy (Local / Ollama Setup)
Google AI Free Tier rate limits (RPM/RPD) are blocking progress, so we've moved to **fully local models** via **Ollama** (no API costs, no rate limits):

- **Primary Architect / Hard Reasoning / Planning:** `qwen3.8:27b-mlx` (Ollama) — used for repo scaffolding, multi-file refactors, planning, and debugging.
- **Fast Iteration / Standard Edits:** `gemma4-26b-mlx` (Ollama) — used for routine edits and quick turns.
- **Lightweight Subtasks:** smaller local Ollama models — background tasks, summaries, and high-volume checks.

All models run locally through the Ollama provider; no external API keys or quotas required.

## Deliverables to Scaffold
1. Generic root layout: `AGENTS.md`, `skills/`, `prompts/`, `docs/`, `scripts/`, `src/`.
2. Symlink setup script (`scripts/link-agents.sh`) and/or relative symlinks mapping `AGENTS.md`, `skills/`, and `prompts/` into `.pi/` and `.claude/` (plus `CLAUDE.md`).
3. Optional agent-specific config templates (e.g., `.pi/settings.json`, `.claude/settings.json`) kept minimal and separate from shared canonical files.
4. Starter `README.md` explaining the symlinked single-source-of-truth structure and how to clone and run the template with any supported agent.
