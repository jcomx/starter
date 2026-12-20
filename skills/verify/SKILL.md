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
  re-check; record a hash of the snapshot text in the manifest and, if the hash
  changed mid-loop, stop and treat it as a new verification.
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
- **Gate record** (filled in by §2) - for each gate in `AGENTS.md`, the exact
  command, HEAD result, base result, and output paths:
  `gate <cmd> - head: PASS|FAIL (output: <path>) - base: PASS|FAIL|not run
  (output: <path> or reason) - relation: head pass | clean at base | same failure
  at base | worsened or new failure | no comparable base | unclear`.
  Also record **Pre-existing failures**: each failure present in both base and
  HEAD output, by test/rule/error signature with output paths, or `none`. If
  `AGENTS.md` declares no gates, record `Gate commands: none defined in
  AGENTS.md`. Never guess commands the project does not define.

Before spawning, check: the spec exists, base is an ancestor of HEAD
(`git merge-base --is-ancestor <base> HEAD`), and the change is non-empty (the
patch is non-empty or untracked files are listed). If any check fails, stop and
fix the artifact instead of spawning a verifier on the wrong input.

Never pass the builder's chat, summary, or self-justification. The verifier
judges the artifacts.

## 2. Run the mechanical gates

Run every gate from `AGENTS.md` once on the builder's worktree and save each
output as part of the manifest.

When a gate fails at HEAD, check the same gate at the base commit:

- Create a detached throwaway worktree outside the builder's worktree (e.g.
  `<session-tmp>/verify-base`; `git worktree add --detach <tmp> <base>`), reuse
  it for all failing gates in this pass, set it up using only setup commands
  documented in `AGENTS.md`, and run each failing gate there once. Save its
  output. Always remove the worktree afterward, including on failure
  (`git worktree remove --force <tmp>`); `<tmp>` is disposable and owned by this
  check.
- **Base passes, or fails on a different failure:** the failure is diff-caused.
  Skip the model verifier and send the change back to the builder with the
  command and both outputs.
- **Base fails with the same failure:** pre-existing. Record it under
  Pre-existing failures with both output paths and continue to the verifier.
  A failure signature is the test/rule identifier plus its normalized assertion
  or error text. "Same" means every HEAD failure signature also appears in the
  base output; a same-named failure with changed error text is a changed
  failure, and additional or changed failures are diff-caused.
- **Base cannot run or is not comparable:** record `base: not run` with the
  reason (missing dependency, setup failure, timeout, environment error). Do
  not record a setup/environment error as a pre-existing gate failure. Treat
  the HEAD failure as diff-caused for gating: send it back to the builder, or
  escalate to the user if the cause is plainly environmental.
- **Comparison unclear:** record `relation: unclear`, continue to the verifier
  with both outputs, and let it apply the prompt rule: unclear means
  diff-caused unless the base output shows the same failure.

A gate that fails at both commits with the same failure is non-blocking
unless the HEAD output shows a new or worse failure.

Gate output is an artifact: the verifier reruns a gate only to reproduce a
specific failure, or when the output is missing or ambiguous.

## 3. Spawn the verifier

Start ONE fresh subagent, read-only, in the builder's worktree, using the prompt
in `references/verifier-prompt.md` with the manifest filled in.

- Fresh thread every pass, including re-checks after a fix. Reusing the old
  verifier thread re-introduces anchoring.
- The verifier may run builds/tests but must not edit tracked files or create
  non-ignored files; ignored build/test artifacts are acceptable. Its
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
| FAIL | Any criterion FAIL, a diff-caused gate failure, or a material out-of-scope change |
| FAIL - unverified | No FAIL, but any criterion UNVERIFIED (state what was attempted and what evidence would resolve it) |
| PASS | Every criterion PASS, no diff-caused gate failure, and no material out-of-scope change |

FAIL takes precedence: unverified criteria remain in the table, are re-checked
after the fix, and escalate if they persist. A gate failure recorded as
pre-existing (same failure at base) is listed under Non-blocking notes and does
not by itself change the verdict.

- **PASS** - only now record the verdict (criteria table + evidence) and report.
  Record it durably where the ticket lives: append a `## Verification` section
  with the verdict table and pinned base/HEAD to the ticket, or comment on the
  tracker issue; set the ticket status to done only on PASS.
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

## Known issues

Accepted limits of the gate baseline check - do not work around them ad hoc:

- **The base worktree is not the builder's environment.** It lacks
  ignored/untracked files (dependencies, `.env`, generated code) and is set up
  only with commands documented in `AGENTS.md`. If the gate cannot run there, it
  is `base: not run`, never pre-existing. *Accepted because the skill cannot
  know arbitrary project setup and must not invent install commands; a
  conservative bounce beats excusing a regression.*
- **Gates may have side effects or share state.** Repo-local writes stay in the
  disposable worktree, but caches, databases, ports, containers, and external
  services are shared with the HEAD run; cleanup force-removes the worktree.
  *Accepted because sandboxing is CI's job, not this template's; compare failure
  signatures rather than exit codes.*
- **One run per commit; flakiness is not measured.** A flaky gate can be
  misclassified in either direction, with no retry or quarantine protocol beyond
  the verifier's rerun-to-reproduce rule. *Accepted because retry policy belongs
  to the project or CI, and extra runs cost time.*
- **Cost is one extra gate run per failed gate, plus setup**, only after a HEAD
  failure. *Accepted because it avoids a full verifier pass on a new failure and
  never runs for green gates.*
- **No comparable base counts against the change.** A skipped, timed-out, or
  environment-failed base check does not prove a failure is pre-existing. A
  human may accept that risk, but the verifier still treats the failure as
  diff-caused. *Accepted because an unproven "pre-existing"
  claim is indistinguishable from excusing a regression.*

## Roadmap

This skill is intentionally the **generic** verifier: it completes the
builder's task, nothing more. Later, add specialized verifiers on top of the
same artifact handoff - e.g. security reviewer, edge-case reviewer, concurrency
reviewer - plus a separate integration verifier for the merged result across
builders. Do not grow this skill into those roles; keep its scope to one
builder output.
