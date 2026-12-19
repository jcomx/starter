# Council config

Per-project config for the `council` skill, read from `skills/council/config.json`
(living next to the skill so the template root stays minimal). This file is the
**example / default for a fresh project** (this template defaults to `mechanism:
"subagent"` with provider-qualified model IDs; swap to local Ollama tags when
using `mechanism: "ollama"`). The skill re-reads it on every run, so editing it
is enough — no restart. Unknown fields (like `_comment`) are ignored.

## Fields

### `proposers` (array) — the council
Each entry is a model that produces an **independent** proposal.
- `id` — the model identifier, passed **verbatim** to the selected `mechanism`.
  - `subagent`: use a provider-qualified model ref `providerID/modelID` (e.g.
    `ollama/qwen3.8:27b-mlx`, `antigravity/gemini-4-hydrogen`).
  - `ollama`: use the local Ollama tag (e.g. `qwen3.8:27b-mlx`).
  Replace with models that exist in this project/environment.
- `label` (optional) — a human label for traceability (e.g. `qwen`, `gemma`). Not shown to judges.
- `family` (recommended) — the model family (e.g. `qwen`, `gemma`, `llama`).
  Used to check model diversity.

Default (template, `mechanism: "subagent"`): `ollama/qwen3.8:27b-mlx` (qwen),
`ollama/gemma4:26b-mlx` (gemma), `ollama/llama3.2:3b-mlx` (llama) — three
distinct families. The `ollama/llama3.2:3b-mlx` id is a **placeholder** — swap
it for a real third-family model available to you.

**Diversity rule:** use at least three proposers from three distinct families.
Same-family models tend to reason alike and weaken the council even with a
blind vote.

### `judges` (array) — who votes
Models that evaluate and rank the anonymized proposals. Each judge runs in a
**fresh thread** (a model is biased reviewing its own output).
- `id` — the model identifier, passed **verbatim** to the selected `mechanism`
  (same contract as proposers: `providerID/modelID` for `subagent`, bare Ollama
  tag for `ollama`).
- `label` (required) — the stable judge key. It names `votes/<judge>.md` and
  the `presentation_order` key in `mapping.json`; use a short unique value
  (e.g. `gemma-12b`).
- `family` (recommended) — the model family, used for diversity checks.

**Diversity rule:** use at least three judges, and every judge `id` must be
**different from every proposer `id`**. Prefer judges from families not used by
the proposers. If the environment cannot supply three different judge families,
the judge families may overlap the proposer families, but the judge models
themselves must still be different. The overlap stays visible in `config.json`,
where each entry records its `family`.

Default (template, `mechanism: "subagent"`): `ollama/gemma4:12b-mlx` (gemma-12b),
`ollama/gemma4:e2b-mlx` (gemma-e2b), and `antigravity/gemini-4-hydrogen`
(gemini) — three different models (use the IDs your environment actually exposes).

### `proposals_per_model` (int, default 1)
How many proposals each proposer produces. `1` = one design per model.

### `aggregation` (string, default `borda`)
How votes combine:
- `plurality` — most first-place votes wins.
- `borda` — rank points per judge (n, n-1, …, 1); highest total wins.

### `criteria` (array, default `["quality","simplicity","risk","fit"]`)
What "strongest" means for this decision. Used by judges.

### `mechanism` (string, default `subagent`)
How a proposer/judge model is actually invoked:
- `subagent` — spawn a fresh subagent per model. `id` must be a provider-qualified
  model ref (`providerID/modelID`) that the environment can resolve.
- `ollama` — shell out to `ollama run <id> -p "<prompt>"` (useful for local
  development). `id` is the local Ollama tag.
- `auto` — pick the available one; every configured `id` must already be valid
  for the mechanism that is selected (avoid mixed-ID configs; use `auto` only when
  all IDs match that mechanism's form).

### `output_dir` (string, default `skills/council/runs`)
Where a run's artifacts go. Each run creates `<output_dir>/<run-id>/`:
- `proposals/P1.md`, `P2.md`, … — **anonymized** proposal files (neutral IDs,
  no model name inside). Judges read these files.
- `votes/<judge>.md` — each judge's vote (ranking + rationale); `<judge>` is the
  judge's `label`.
- `mapping.json` — `proposals` (id → model/label) plus `presentation_order`
  (`<judge>` label → proposal IDs). Written and read by the orchestrator only;
  judges never read it. Schema in `SKILL.md` step 3.
- `result.md` — the merged winner, the tally, and the unmasked mapping.

This dir holds only ephemeral artifacts and **must be git-ignored**. The template
ignores the default `skills/council/runs/`; if you change `output_dir`, add the
new path to `.gitignore` too.

### `keep_proposals` (bool, default `true`)
Keep the run dir after finishing (traceability). `false` deletes `proposals/`
(and `votes/` if present) but keeps `mapping.json` and `result.md` as the
decision record.

### `tie_policy` (string, default `merge-top-2`)
Which proposals feed the merge step:
- `merge-top-2` — merge the top two (lowest IDs win a tie for first).
- `merge-all` — merge every proposal tied for first.
- `first` — use only the winner.
- `user` — ask the user when there is a tie.

## Run-id
A run is identified by a timestamp + short random suffix, e.g.
`<output_dir>/2026-01-08T12-00-00-a1b2/`. Generated in step 1 of `SKILL.md`;
this keeps concurrent or repeated runs from clobbering each other.
