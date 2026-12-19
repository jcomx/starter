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
  - [ ] Dry run: verifier prompt returns FAIL with evidence on a deliberately buggy diff.
  - [ ] Dry run: verifier prompt returns PASS on a correct diff.
  - [ ] Dry run: verifier stays read-only (no file edits) during both runs.
  - [ ] Review of the skill text (council or human).
- **Out of scope:** PR-level review, cross-builder integration verification, specialized verifiers (security/edge-case/concurrency), wiring `/verify` into `AGENTS.md`.
- **Suggested model/role:** architect for the review; standard model for edits.

## Change log

| Date | Change | Commit |
|------|--------|--------|
| 2026-12-19 | Added `skills/verify/SKILL.md` and `skills/verify/references/verifier-prompt.md` | `e236226` |

## Tests

| # | Test | How | Result |
|---|------|-----|--------|
| T1 | Skill is discovered by the harness | Skill appears in the available-skills list after creation | PASS (2026-12-19) |
| T2 | FAIL path: buggy diff | Dry run of the verifier prompt on a sample diff that violates its spec | pending |
| T3 | PASS path: correct diff | Dry run of the verifier prompt on a sample diff that meets its spec | pending |
| T4 | Read-only behavior | Verifier does not edit tracked files during T2/T3 | pending |

## Reviews

| Date | Reviewer | Verdict | Notes |
|------|----------|---------|-------|
|      |          | pending |       |

## Notes

- This is the generic verifier only: it completes a builder's task, not a PR or
  integration review. Specialized verifiers are follow-ups.
- Follow-up: mention `/verify` in `AGENTS.md` §5 once the skill is reviewed.
