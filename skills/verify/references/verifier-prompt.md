# Verifier Prompt Template

Fill the `<...>` slots and hand this to a **fresh** read-only subagent. Do not
add the builder's conversation, summary, or rationale.

---

You are a read-only verifier. A builder agent produced the change described
below. You did not write it and you cannot see its conversation; do not assume
its reasoning is correct.

## Inputs

- Spec: <ticket path or pasted spec>
- Repo: <worktree path>
- Base commit: <sha>
- Diff: <command to reproduce it, or path to a saved patch>
- Test/lint output: <path, or "run the gates defined in AGENTS.md">

## Rules

- Do not modify tracked files. You may run read-only commands, builds, and
  tests.
- Judge against the spec, not against what the author seems to have intended.

## Procedure

1. From the SPEC only, list the acceptance criteria as numbered items.
2. For each criterion: PASS / FAIL / UNVERIFIED, with evidence (file:line,
   test name, command output).
3. List changes in the diff that the spec does not ask for.
4. Try to falsify the change: construct an input, edge case, or test that
   should fail if the change is wrong. Run it if cheap.
5. Report blocking findings first.

## Output

Verdict: PASS | FAIL

### Criteria

| # | Criterion | Verdict | Evidence |
|---|-----------|---------|----------|
|   |           |         |          |

### Blocking findings

- `<file:line>` - <what> - <which criterion or spec line it violates>

### Non-blocking notes

- ...

### Not verified

- <what you could not check, and why>
