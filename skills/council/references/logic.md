# Council Logic Specification

This document defines the mathematical and procedural logic used by the `council` skill for aggregation and merging.

## 1. Aggregation Logic

The `aggregation` field in `config.json` determines how individual judge rankings are converted into a single winner.

### Borda Count (Default)
The Borda count is a positional scoring system.
1. **Ranking**: Each judge ranks the $N$ proposals from $1^{st}$ place to $N^{th}$ place.
2. **Point Assignment**:
   - $1^{st}$ place: $N$ points
   - $2^{nd}$ place: $N-1$ points
   - ...
   - $N^{th}$ place: $1$ point
3. **Summation**: The total score for each proposal is the sum of points assigned by all judges.
4. **Winner**: The proposal with the highest total score is the winner.

### Plurality
1. **Ranking**: Each judge identifies their single favorite proposal.
2. **Summation**: The total score is the count of $1^{st}$ place votes.
3. **Winner**: The proposal with the most $1^{st}$ place votes wins.

## 2. Candidate Selection and Ties

After aggregation, order the proposals by total score (`borda`) or first-place
votes (`plurality`), highest first. Equal totals are ordered by neutral ID
(`P1` before `P2`) only to make the result deterministic — a lower ID does not
mean a better proposal. Judges must not tie proposals in their own votes (see
`judge-prompt.md`), so ties come only from equal totals across judges.

The `tie_policy` field decides which proposals feed the merge step:

- `merge-top-2` (default): merge the first two proposals in that order. If
  three or more tie for first, keep the two with the lowest IDs.
- `merge-all`: merge every proposal tied with the first-place proposal (just
  the winner when there is no tie).
- `first`: use only the first proposal; no runner-up is merged.
- `user`: on a tie for first, pause and ask the user which tied leader(s) to
  keep; with no tie, merge the winner.

With a single proposal, every policy reduces to merging that proposal. A tie
below first place never changes the winner; it only affects the order used to
pick the merge candidates.

## 3. The Merge Step

The goal of the merge is to produce a single, high-quality recommendation that incorporates the best elements of the top-ranked proposals.

### Procedure
1. **Identify Candidates**: Based on the `tie_policy`, select the proposal(s) to merge.
2. **Synthesize**: The orchestrator reads the full text of the selected proposal(s).
3. **Draft Decision Memo**: The orchestrator generates a final response using the following structure:
   - **Recommendation**: A clear statement of the chosen path.
   - **Why**: A synthesis of the evidence and reasoning from the top proposals.
   - **Tradeoffs and Risks**: A summary of the risks identified during the investigation.
   - **Final Call**: Concrete next steps for implementation.

### Merge Strategy (Example: `merge-top-2`)
"Take the core architecture/direction from the primary winner, but incorporate the specific edge-case protections or implementation details suggested by the second-best proposal."
