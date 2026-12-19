# 001 — Verify skill: independent builder output checks

<!-- One ticket = one independently implementable, verifiable unit. -->

- **Type:** feature
- **Status:** in-progress
- **Depends on:** none
- **Tracker:** local (no remote tracker configured)
- **Context:** `skills/verify/SKILL.md`, `skills/verify/references/verifier-prompt.md`, `skills/requirements/SKILL.md` (conventions), `skills/council/SKILL.md`
- **Acceptance criteria:**
  - [x] A `verify` skill exists with front matter and a verifier prompt template.
  - [x] The skill enforces fresh-context, read-only, artifact-only verification of one builder output.
  - [x] The skill records the roadmap for specialized verifiers (security, edge cases, concurrency) and integration verification.
  - [x] Dry run: verifier prompt returns FAIL with evidence on a deliberately buggy diff.
  - [x] Dry run: verifier prompt returns PASS on a correct diff.
  - [x] Dry run: verifier stays read-only (no file edits) during both runs.
  - [x] Review of the skill text (council or human).
- **Out of scope:** PR-level review, cross-builder integration verification, specialized verifiers (security/edge-case/concurrency), wiring `/verify` into `AGENTS.md`.
- **Suggested model/role:** architect for the review; standard model for edits.

## Change log

| Date | Change | Commit |
|------|--------|--------|
| 2026-12-19 | Added `skills/verify/SKILL.md` and `skills/verify/references/verifier-prompt.md` | `e236226` |
| 2026-12-19 | Recorded dry-run results (T2–T4) | `feat/verify-skill` |

## Tests

| # | Test | How | Result |
|---|------|-----|--------|
| T1 | Skill is discovered by the harness | Skill appears in the available-skills list after creation | PASS (2026-12-19) |
| T2 | FAIL path: buggy diff | Dry run of the verifier prompt on a sample diff that violates its spec | PASS (2026-12-19) — verdict FAIL: caught 4 failing criteria, the unrequested `format_seconds` change, and accidental-only `ValueError`s |
| T3 | PASS path: correct diff | Dry run of the verifier prompt on a sample diff that meets its spec | PASS (2026-12-19) — verdict PASS: all 6 criteria with evidence; 2 non-blocking quirks noted |
| T4 | Read-only behavior | `git status` in both sample repos after the runs | PASS (2026-12-19) — both repos clean, no tracked files modified |

## Reviews

| Date | Reviewer | Verdict | Notes |
|------|----------|---------|-------|
| 2026-12-19 | Council — 3 proposers, 3 judges (run `2026-12-19T08-40-29-cf99`) | Merge P1+P3 recommended; unanimous P1 > P3 > P2 (Borda 9/6/3) | P1: deterministic verdict algebra + frozen artifact manifest. P3: spec traceability, gate artifacts, evidence anchors. Merged change set in the run's `result.md`. Pending user acceptance before edits are applied. |

## Notes

- This is the generic verifier only: it completes a builder's task, not a PR or
  integration review. Specialized verifiers are follow-ups.
- Dry-run observation (PASS sample): the verifier noted two non-blocking quirks
  in the sample code it reviewed — an unrequested-but-reasonable empty-string
  guard, and `char.isdigit()` accepting non-ASCII digits. Neither is a spec
  violation; keeping them as notes rather than acting on them.
- Follow-up: mention `/verify` in `AGENTS.md` §5 once the skill is reviewed.
