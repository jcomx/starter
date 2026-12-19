---
name: council
description: Council-of-models pattern. Ask several models for independent proposals, have judges vote with the model names hidden, then merge the strongest ideas. Use when there is NO clear test or automatic check — e.g. architecture, visual design, copy, naming, trade-offs.
---

# Council of Models

> **Definition:**
> "Ask several models for independent proposals, have judges vote with the model
> names hidden, then merge the strongest ideas. Use it when there is no clear
> test or automatic check, such as architecture or visual design."

## Why this is a skill, not a tool
- It is a multi-step **orchestration workflow** (fan out → anonymize → blind-judge
  → merge), not a single atomic operation.
- It composes existing capabilities (run a prompt on a specific model, write/read
  files, fresh subagents) rather than providing a new primitive.
- It is agent-agnostic and instruction-based — exactly what the `skills/`
  category exists for.
- Precedent: the `requirements` skill is the same kind of multi-step playbook.

## When to use
- The decision has **no clear test / automatic check** (architecture, visual
  design, copy, naming, trade-offs). If an eval/test exists, prefer "Best of N".
- You want a panel of diverse models to beat a single model / single judge.
- **Note**: For a true "council" effect, it is highly recommended to use multiple judges to ensure a diversity of perspectives and more robust aggregation.

## 0. Resolve config (idempotent)
Read `skills/council/config.json` (see `references/config.md`). On a fresh project it
holds template defaults for `mechanism: "subagent"` (provider-qualified model
IDs); edit `proposers`/`judges` (and `mechanism`/IDs if you use local Ollama) to
match this project's models. The skill re-reads it every run. Key fields:
`proposers`, `judges`, `proposals_per_model`, `aggregation`, `criteria`,
`mechanism`, `output_dir`, `keep_proposals`, `tie_policy`.

> **If you change `output_dir`**, also add that path to the project's
> `.gitignore`. Run artifacts are ephemeral and must never be committed; the
> template only ignores the default `skills/council/runs/`.

## 1. Create the run
- Generate a `run-id` from a timestamp plus a short random suffix, e.g.
  `2026-01-08T12-00-00-a1b2`:
  `run_id="$(date +%Y-%m-%dT%H-%M-%S)-$(openssl rand -hex 2)"`
- Create `<output_dir>/<run-id>/` with `proposals/` and `votes/` subdirs
  (`mkdir -p`). Every later step writes under this dir.
- If the dir already exists, regenerate the suffix so runs never collide.

## 2. Fan out (proposers)
- Start with the **Council Question** (the core decision to be made).
- Assemble a **brief** that every proposer receives, containing:
  - the Council Question and the constraints/deliverables it implies;
  - the `criteria` from config (proposers optimize for them; they do not score);
  - the instruction to follow `references/proposal-template.md`;
  - the rule that a proposal must not name or hint at its model or provider.
- If `proposals_per_model` is greater than 1, ask for that many distinct
  alternatives.
- For each proposer in `proposers`, run the brief **independently and in
  parallel** (`mechanism`: `subagent`, `ollama`, or `auto`).
- Each proposer writes its proposal to a **temporary local markdown file**:
  `<output_dir>/<run-id>/proposals/P<n>.md` (neutral IDs,
  `proposals_per_model` files per model).
- The proposal file contains **only the proposal** — no model name, no "I am
  Qwen…". This is what makes the vote blind.

## 3. Anonymize (the "blind" part)
- Proposals are already neutral-ID files (`P1`, `P2`, …). Give **each judge its
  own** review order over the proposal IDs. Use a balanced order (Latin square)
  when feasible so no proposal keeps the same position across judges; if that is
  impossible (e.g. more judges than proposals), randomize each order and record
  it as-is.
- The orchestrator writes `<output_dir>/<run-id>/mapping.json` before any judge
  runs:
  ```json
  {
    "proposals": [
      { "id": "P1", "model": "ollama/qwen3.8:27b-mlx", "label": "qwen" },
      { "id": "P2", "model": "ollama/gemma4:26b-mlx", "label": "gemma" },
      { "id": "P3", "model": "ollama/llama3.2:3b-mlx", "label": "llama" }
    ],
    "presentation_order": {
      "gemma-12b": ["P1", "P2", "P3"],
      "gemma-e2b": ["P2", "P3", "P1"],
      "gemini": ["P3", "P1", "P2"]
    }
  }
  ```
  Counts follow `config.json`; the example shows the template's three proposers
  and three judges. `presentation_order` is keyed by `<judge>` — the judge's
  `label` (same name used for `votes/<judge>.md`) — and lists every proposal ID
  exactly once.
- This sidecar is for the orchestrator only; judges never read it.

## 4. Blind vote (judges)
- Each judge in `judges` runs in a **fresh thread** using
  `references/judge-prompt.md` (fill `{{question}}` and `{{criteria}}`), then
  **reads the proposal files** from `<output_dir>/<run-id>/proposals/` (via
  `read`) and ranks them against `criteria`. A model reviewing its own output
  is biased, so judges are fresh.
- Give each judge the proposal paths in that judge's (`label`) order from
  `mapping.json` — only those paths, never the mapping file or model names.
- Each judge writes its vote to `<output_dir>/<run-id>/votes/<judge>.md`
  (where `<judge>` is the judge's `label`).
- Aggregate per `aggregation` (`plurality` / `borda`).

## 5. Merge + reveal
- Merge the strongest ideas from the top proposals into a single winner
  (the pattern is *merge*, not just *pick*).
- Unmask via `proposals[].model` in `mapping.json`; write
  `<output_dir>/<run-id>/result.md`
  with the merged winner, the vote tally, and the rationale.
- If `keep_proposals` is `false`, delete `proposals/` (and `votes/` if present)
  but keep `mapping.json` and `result.md` as the decision record.
- Optionally hand the winner to the `requirements` skill as the chosen direction.

## References
- [config](references/config.md) — Configuration schema and default values.
- [logic](references/logic.md) — Mathematical and procedural specification.
- [proposal-template](references/proposal-template.md) — Template for proposer outputs.
- [judge-prompt](references/judge-prompt.md) — Prompt template for judges.
