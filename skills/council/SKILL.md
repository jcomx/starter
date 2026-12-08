---
name: council
description: Council-of-models pattern. Ask several models for independent proposals, have judges vote with the model names hidden, then merge the strongest ideas. Use when there is NO clear test or automatic check — e.g. architecture, visual design, copy, naming, trade-offs.
status: draft
---

# Council of Models

> DRAFT — skeleton + pattern definition + initial config. Mechanical details
> still being finalized. This skill is expected to evolve over time.
>
> **Definition:**
> "Ask several models for independent proposals, have judges vote with the model
> names hidden, then merge the strongest ideas. Use it when there is no clear
> test or automatic check, such as architecture or visual design."

## Why this is a skill, not a tool
- It is a multi-step **orchestration workflow** (fan out → anonymize → blind-judge
  → merge), not a single atomic operation.
- It composes existing capabilities (run a prompt on a specific model, write/read
  files, fresh subagents) rather than providing a new primitive.
- It is agent-agnostic and instruction-based — the category `skills/` exists for.
- Precedent: the `requirements` skill is the same kind of multi-step playbook.

## When to use
- The decision has **no clear test / automatic check** (architecture, visual
  design, copy, naming, trade-offs). If an eval/test exists, prefer "Best of N".
- You want a panel of diverse models to beat a single model / single judge.
- **Note**: For a true "council" effect, it is highly recommended to use multiple judges to ensure a diversity of perspectives and more robust aggregation.

## 0. Resolve config (idempotent)
Read `skills/council/config.json` (see `references/config.md`). On a fresh project it
holds the template defaults (local Ollama models); edit `proposers`/`judges` to
match this project's models. The skill re-reads it every run. Key fields:
`proposers`, `judges`, `proposals_per_model`, `aggregation`, `criteria`,
`mechanism`, `output_dir`, `keep_proposals`, `tie_policy`.

## 1. Fan out (proposers)
- Start with the **Council Question** (the core decision to be made).
- For each proposer in `proposers`, run the brief **independently and in
  parallel** (`mechanism`: `subagent`, `ollama`, or `auto`).
- Each proposer writes its proposal to a **temporary local markdown file**:
  `skills/council/runs/<run-id>/proposals/P<n>.md` (neutral IDs,
  `proposals_per_model` files per model).
- The proposal file contains **only the proposal** — no model name, no "I am
  Qwen…". This is what makes the vote blind.

## 2. Anonymize (the "blind" part)
- Proposals are already neutral-ID files (`P1`, `P2`, …). Shuffle the order
  judges see them in.
- Keep the `P<n>` → model mapping in a sidecar that judges do NOT read
  (`skills/council/runs/<run-id>/mapping.json`).

## 3. Blind vote (judges)
- Each judge in `judges` runs in a **fresh thread** and **reads the proposal
  files** from `output_dir` (via `read`), scoring/ranking them against
  `criteria`. A model reviewing its own output is biased, so judges are fresh.
- Each judge writes its scores to `skills/council/runs/<run-id>/votes/<judge>.md`.
- Aggregate per `aggregation` (`plurality` / `borda` / `weighted`).

## 4. Merge + reveal
- Merge the strongest ideas from the top proposals into a single winner
  (the pattern is *merge*, not just *pick*).
- Unmask via `mapping.json`; write `skills/council/runs/<run-id>/result.md`
  with the merged winner, the vote tally, and the rationale.
- If `keep_proposals` is `false`, clean up the run dir afterwards.
- Optionally hand the winner to the `requirements` skill as the chosen direction.

## References
- [config](references/config.md) — Configuration schema and default values.
- [logic](references/logic.md) — Mathematical and procedural specification.
- [proposal-template](references/proposal-template.md) — Template for proposer outputs.
- [judge-prompt](references/judge-prompt.md) — Prompt template for judges.
