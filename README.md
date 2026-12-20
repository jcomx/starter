# starter

Reusable project template for Pi, Claude Code, and compatible AI coding agents featuring parallel build lanes and review roles.

## How to use this repository

This repo is a **template**, not an application. It gives your agents one canonical instruction file, a ticket-based workflow, and a small set of reusable skills. Shared files live at the root; agent-specific folders are symlinks so you never maintain two copies.

What you get:

```text
AGENTS.md          # canonical conventions, directory map, model routing — edit this
CLAUDE.md          # symlink -> AGENTS.md
skills/            # canonical skills; symlinked into .claude/ and .pi/
tasks/             # ticket mirror + ticket-backend config
```

### Use it as a template

1. **Create your project**
   - **With the GitHub CLI** (authenticate once with `gh auth login`), then:
     ```sh
     gh repo create my-project \
       --template jcomx/starter \
       --public \
       --clone
     cd my-project
     ```
     Use `--private` (or `--internal`) instead of `--public`, and prefix the name with an owner (`my-org/my-project`) to create it in an organization. `--clone` puts the new repo in the current directory. See [`gh repo create`](https://cli.github.com/manual/gh_repo_create).
   - **On the web**: click **Use this template → Create a new repository**, then clone your copy.
   - **With plain `git clone`**: this is *not* the same as using the template — you get this repo's history and its default branch as-is:
     ```sh
     git clone git@github.com:jcomx/starter.git my-project
     cd my-project
     git remote remove origin
     git remote add origin <your-new-repo-url>   # optional
     ```
   - Template creation copies the files from the template's **default branch**. Do not pass `--include-all-branches` (or check *Include all branches* on the web) unless you really want the template's other branches too.
2. **Keep the symlinks intact.** `CLAUDE.md → AGENTS.md`, `.claude/skills → ../skills`, `.pi/skills → ../skills`. If a ZIP download or a Windows checkout dropped them, recreate them from the repo root:
   ```sh
   ln -s AGENTS.md CLAUDE.md
   mkdir -p .claude .pi
   ln -s ../skills .claude/skills
   ln -s ../skills .pi/skills
   ```
3. **Make the template yours**
   - Edit [AGENTS.md](AGENTS.md): project description (§1), conventions (§3), and model routing (§4). `CLAUDE.md` follows automatically — do not edit the symlink directly.
   - Edit [tasks/config.json](tasks/config.json): choose the ticket backend (`local`, `github`, `gitlab`, or `jira`). The `requirements` skill only asks you for this if the file is missing.
   - Edit [skills/council/config.json](skills/council/config.json): set `proposers` and `judges` to the models actually available in your environment.
4. **Open the repo root in your agent** (Pi, Claude Code, or another compatible agent) and invoke a skill with `/skill:<name> <your request>`, or your agent's equivalent slash command. Agents read `AGENTS.md` from the root, so start there.

> Note: the template's own `PLAN.md` (design rationale) lives on the `meta/plan` branch of [jcomx/starter](https://github.com/jcomx/starter). It is deliberately not on the default branch, so repositories created from this template do not contain it. This is also why you should leave `--include-all-branches` off.

### Workflow at a glance

```text
idea / spec
   └─ /skill:requirements  ->  ordered tickets in tasks/
        └─ implement tickets (model/role chosen per AGENTS.md §4)
             └─ /skill:verify   ->  independent PASS/FAIL check of the builder's output
                  └─ /skill:council  ->  conditional: only when a decision has no objective test
                       └─ winning direction -> back to requirements if it needs splitting
```

### Which skill do I need?

| Situation | Skill |
| --- | --- |
| Starting a new project, or a feature spanning several files | [`requirements`](#requirements--turn-an-idea-into-tickets) |
| Scope is fuzzy and you want reviewable units before coding | [`requirements`](#requirements--turn-an-idea-into-tickets) |
| You want different models/roles to pick up different pieces | [`requirements`](#requirements--turn-an-idea-into-tickets) |
| A builder finished a ticket and you want an independent check | [`verify`](#verify--independent-builder-output-checks) |
| You are unsure a diff really does what the ticket asked | [`verify`](#verify--independent-builder-output-checks) |
| Architecture, naming, copy, UI direction, or a trade-off with no clear test | [`council`](#council--blind-multi-model-decisions) |
| A correct answer exists and a test, lint, or build can confirm it | neither — just implement and verify |
| Small one-file / one-line change | neither — just do it |

### Skills

#### `requirements` — turn an idea into tickets

- **Invoke:** `/skill:requirements <idea or spec>`
- **What it does:** resolves the ticket backend from `tasks/config.json` (asks once if absent), reads `AGENTS.md` and any pointed-to context, scans existing code, then splits the request into ordered, dependency-aware tickets. It writes a local mirror under `tasks/` and creates issues in the configured backend. It deliberately **stops before implementation**.
- **Use it when:** starting a project; adding a feature that touches multiple files; the scope is ambiguous and you want to agree on the pieces first; you want each ticket routed to a different model/role per `AGENTS.md` §4.
- **Skip it when:** the change is trivial, or you are still exploring and need a conversation rather than a work breakdown.
- **Config:** `tasks/config.json` (`backend`, `ticket_dir`, `index_file`, `local_mirror`, plus per-backend settings).
- **Output:** `tasks/001-<slug>.md`, an ordered `tasks/index.md`, and optionally remote issues.

#### `verify` — independent builder output checks

- **Invoke:** `/skill:verify <ticket path or spec> [diff range]`
- **What it does:** assembles a frozen artifact manifest (spec snapshot, diff pin, gate record), runs the project gates, then spawns ONE fresh, read-only verifier subagent that judges the diff against the ticket's acceptance criteria — never the builder's conversation. The verifier returns PASS/FAIL per criterion with evidence. The overall verdict is PASS only when every criterion passes, no diff-caused gate failure remains, and there is no material out-of-scope change. A FAIL (including a diff-caused gate failure or a material out-of-scope change) takes precedence; when nothing fails but a criterion is UNVERIFIED the verdict is FAIL - unverified. A gate failure that also fails identically at base is just a non-blocking note. The ticket is never recorded as verified without a PASS.
- **Use it when:** a builder agent reports a ticket done and the change matters; you want an independent check before merging; self-review would just be the same context agreeing with itself.
- **Skip it when:** the change is trivial (docs, typo, formatting) and tests give feedback (self-review must still produce the verdict table); or there is no spec or acceptance criteria to verify against (the skill stops and asks for one).
- **Config:** none. It reads the gate commands from `AGENTS.md` and the acceptance criteria from the ticket.
- **Output:** a verdict report — overall verdict, per-criterion table with spec references and evidence, out-of-scope changes, blocking findings, non-blocking notes, and not-verified items.
- **Scope:** one builder output. It is not a PR review, not cross-builder integration, and not a security/edge-case/concurrency review — those are future specialized verifiers (see the skill's Roadmap).

#### `council` — blind multi-model decisions

- **Invoke:** `/skill:council <the decision to make>`
- **What it does:** configured proposers answer independently → proposals are anonymized (`P1`, `P2`, …) → fresh judges rank them blind against the configured criteria → votes are aggregated (Borda or plurality) → the strongest ideas are **merged** into one winner with a tally and rationale.
- **Use it when:** there is no objective pass/fail check — architecture, visual design, copy, naming, prioritization or other trade-offs; you want several diverse perspectives instead of one model's first guess. Using multiple judges is recommended for a robust result.
- **Skip it when:** a test, lint, or build can settle the question; it is a factual lookup; or the decision is too small to justify the extra work.
- **Config:** `skills/council/config.json` (`proposers`, `judges`, `proposals_per_model`, `criteria`, `aggregation`, `mechanism`, `output_dir`, `keep_proposals`, `tie_policy`).
- **Output:** `skills/council/runs/<run-id>/result.md` plus the decision record. Run artifacts are ephemeral and gitignored by default; if you change `output_dir`, add the new path to [.gitignore](.gitignore).
- **Hand-off:** the winning direction can be fed back into `requirements` if it needs to be split into tickets.
