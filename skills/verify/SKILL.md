---
name: verify
description: Independently verify a builder's task output. Use after a builder agent completes a ticket to run a fresh, read-only verifier thread that checks the diff against the ticket's acceptance criteria instead of the builder's own reasoning. Scope is one task, not a full PR or cross-builder integration review.
---

# Verify a Builder's Output

Use this after a builder agent (any stack: Go, Node/TypeScript, ...) reports a
task done. The goal is an **independent verdict**, not a second opinion from the
same context.

Run as `/verify <ticket path or spec> [diff range]`.

**One task per pass.** This pass answers only: does this diff do what the ticket
asked for, and nothing it didn't? It is NOT a PR review, NOT an integration
check across builders, and NOT a security/deep review. See "Roadmap" at the end.

## Why this is a skill, not a tool

- It is a multi-step orchestration workflow (assemble artifacts → spawn verifier
  → handle verdict → re-check), not a single atomic operation.
- It composes existing capabilities (fresh subagents, shell, file reads) rather
  than providing a new primitive.
- It is agent-agnostic and instruction-based, like the `requirements` and
  `council` skills.

## 1. Assemble the artifacts

Collect exactly these, and nothing from the builder's conversation:

- **Spec** - the ticket (`tasks/<n>-slug.md`) or the user's request if no ticket
  exists. If neither exists, stop and ask for the spec: verifying without one
  is just a vibe check.
- **Diff** - `git diff <base>...HEAD` (or the builder's worktree diff). Save it
  to a file if it is large.
- **Repo/worktree path** and base commit.
- **Project gates** - read `AGENTS.md` for the project's build/test/lint
  commands. Never guess commands the project does not define.

Never pass the builder's chat, summary, or self-justification. The verifier
judges the artifacts.

## 2. Pre-run the mechanical gates

If tests/lint are quick, run them before spawning anything and include the
output as an artifact.

If the gates fail, skip the model verifier and send the change straight back to
the builder - a failing build needs no reviewer.

## 3. Spawn the verifier

Start ONE fresh subagent, read-only, in the builder's worktree, using the prompt
in `references/verifier-prompt.md` with the artifacts filled in.

- Fresh thread every pass, including re-checks after a fix. Reusing the old
  verifier thread re-introduces anchoring.
- The verifier may run builds/tests but must not edit tracked files. If it finds
  a fix, it reports it; the builder applies it.
- If several builders finished in parallel, run one verifier per builder
  output. They are independent and can run concurrently.

## 4. Handle the verdict

- **PASS** - record the verdict table (criteria + evidence) in the ticket or
  task log, then report. Do not discard the evidence.
- **FAIL** - send only the blocking findings back to the builder, not the whole
  verifier transcript. After the fix, rerun from step 1 with a NEW verifier.
- **Disagreement** - if the builder disputes a finding, do not arbitrate in the
  builder's thread. Spawn a fresh verifier with the finding and the builder's
  counter-argument as artifacts, or escalate to the user.
- Never mark a ticket verified from the builder's own say-so.

## 5. Report

Keep the verifier's verdict table, blocking findings, and unverified items.
State the pass/fail counts and what was not checked.

## Rules

- The verifier never sees the builder's reasoning.
- The verifier never edits files.
- Evidence (file:line, command output) is required for every criterion.
- Self-review is allowed only for trivial changes (docs, typos, formatting)
  when tests give feedback - say explicitly in the report when you skip the
  subagent.
- A verifier that cannot fail anything is a rubber stamp.

## Roadmap

This skill is intentionally the **generic** verifier: it completes the
builder's task, nothing more. Later, add specialized verifiers on top of the
same artifact handoff - e.g. security reviewer, edge-case reviewer, concurrency
reviewer - plus a separate integration verifier for the merged result across
builders. Do not grow this skill into those roles; keep its scope to one
builder output.
