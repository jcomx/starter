---
name: verify
description: Independently verify a builder's task output. Use after a builder agent completes a ticket to run a fresh, read-only verifier thread that checks the diff against the ticket's acceptance criteria instead of the builder's own reasoning. Scope is one task, not a full PR or cross-builder integration review.
---

# Verify a Builder's Output

Use this after a builder agent (any stack: Go, Node/TypeScript, ...) reports a
task done. The goal is an **independent verdict**, not a second opinion from the
same context.

Run as `/skill:verify <ticket path or spec> [diff range]`.

`[diff range]` is optional: when it is omitted, the base resolves from the
builder's recorded start sha or the merge-base with the default branch - see §1.

**One task per pass.** This pass answers only: does this diff do what the ticket
asked for, and nothing it didn't? It is NOT a PR review, NOT an integration
check across builders, and NOT a security/deep review. See "Roadmap" at the end.

## Why this is a skill, not a tool

- It is a multi-step orchestration workflow (assemble manifest → spawn verifier
  → handle verdict → re-check), not a single atomic operation.
- It composes existing capabilities (fresh subagents, shell, file reads) rather
  than providing a new primitive.
- It is agent-agnostic and instruction-based, like the `requirements` and
  `council` skills.

## 1. Assemble the artifact manifest

Freeze the inputs before spawning anything. Collect exactly these, and nothing
from the builder's conversation:

- **Spec snapshot** - the ticket's acceptance criteria (and out-of-scope
  section), pasted verbatim; or path + revision/hash if too large. If no ticket
  exists, use the user's request. If neither exists, stop and ask: verification
  without a spec is just a vibe check. Reuse the snapshot verbatim on every
  re-check; if it changed mid-loop, stop and treat it as a new verification.
- **Diff pin** - resolve the base first, in this order: the `[diff range]`
  argument if given (record it verbatim); else the base sha recorded when the
  builder started; else `git merge-base <default-branch> HEAD` (`origin/HEAD`,
  falling back to `origin/main` or `main`). Record the resolved base sha and how
  it was resolved. Then capture the HEAD sha, `git status --porcelain`, and the
  change itself:
  - clean worktree: `git diff <base>...HEAD` saved to a patch file;
  - dirty worktree: `git diff <base>` (covers staged and unstaged tracked
    edits) saved to a patch file, plus the untracked files from
    `git ls-files --others --exclude-standard` listed in the manifest - the
    verifier reads them as part of the change.
- **Repo/worktree path** - where the builder's output lives.
- **Gate record** - the exact build/test/lint commands from `AGENTS.md`, their
  exit codes, and where the output is saved - or "no gates defined in
  AGENTS.md". Never guess commands the project does not define.

Before spawning, check: the spec exists, base is an ancestor of HEAD
(`git merge-base --is-ancestor <base> HEAD`), and the change is non-empty (the
patch is non-empty or untracked files are listed). If any check fails, stop and
fix the artifact instead of spawning a verifier on the wrong input.

Never pass the builder's chat, summary, or self-justification. The verifier
judges the artifacts.

## 2. Run the mechanical gates

Run the gates before spawning anything and save their output as part of the
manifest.

- If a gate fails, check whether it also fails at the base commit before
  bouncing the change: a pre-existing failure is not the builder's defect.
- If a gate fails because of the diff, skip the model verifier and send the
  change straight back to the builder - a failing build needs no reviewer.

Gate output is an artifact: the verifier reruns a gate only to reproduce a
specific failure, or when the output is missing or ambiguous.

## 3. Spawn the verifier

Start ONE fresh subagent, read-only, in the builder's worktree, using the prompt
in `references/verifier-prompt.md` with the manifest filled in.

- Fresh thread every pass, including re-checks after a fix. Reusing the old
  verifier thread re-introduces anchoring.
- The verifier may run builds/tests but must not edit tracked files, and its
  falsification probes must not create or modify files either. If a probe needs
  a new file, network access, or a long run, it is reported under "Not
  verified" instead of improvised.
- If several builders finished in parallel, run one verifier per builder
  output. They are independent and can run concurrently.
- Do not add specialized reviewers to this pass; the Roadmap is where those
  belong.

## 4. Handle the verdict

The overall verdict is decided in this order (first match wins):

| Overall | Condition |
|---|---|
| FAIL | Any criterion FAIL, or a material out-of-scope change |
| FAIL - unverified | No FAIL, but any criterion UNVERIFIED (state what was attempted and what evidence would resolve it) |
| PASS | Every criterion PASS, and no material out-of-scope change |

FAIL takes precedence: unverified criteria remain in the table, are re-checked
after the fix, and escalate if they persist.

- **PASS** - only now record the verdict (criteria table + evidence) and report.
- **FAIL** - send only the blocking findings back to the builder, not the whole
  verifier transcript. Each finding carries the criterion number, spec
  reference, and reproduction/evidence. After the fix, rerun from step 1 with a
  NEW verifier.
- **FAIL - unverified** - the ticket is never recorded as verified. Return it
  for evidence or a narrowed spec. If the same criterion is still UNVERIFIED
  after a fix (evidence unavailable, or the spec is not verifiable), escalate
  to the user instead of looping.
- **Disagreement** - if the builder disputes a finding, do not arbitrate in the
  builder's thread. Spawn a fresh verifier with the finding and the builder's
  counter-argument as artifacts, or escalate to the user.
- Never mark a ticket verified from the builder's own say-so.

## 5. Report

Keep the verifier's verdict table, blocking findings, and unverified items.
State the pass/fail/unverified counts and what was not checked.

## Rules

- The verifier never sees the builder's reasoning.
- The verifier never edits files.
- Evidence (spec reference + file:line or command output) is required for
  every criterion.
- Self-review is allowed only for trivial changes (docs, typos, formatting)
  when tests give feedback - and it must still produce the same verdict table.
  Say explicitly in the report when you skip the subagent; no table means
  unverified.
- A verifier that cannot fail anything is a rubber stamp.

## Roadmap

This skill is intentionally the **generic** verifier: it completes the
builder's task, nothing more. Later, add specialized verifiers on top of the
same artifact handoff - e.g. security reviewer, edge-case reviewer, concurrency
reviewer - plus a separate integration verifier for the merged result across
builders. Do not grow this skill into those roles; keep its scope to one
builder output.
