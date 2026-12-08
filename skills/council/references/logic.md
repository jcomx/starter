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

### Weighted
1. **Scoring**: Each judge assigns a score (0.0 to 1.0) to each proposal based on the `criteria`.
2. **Summation**: The total score is the sum of all individual scores for that proposal.
3. **Winner**: The proposal with the highest total score wins.

## 2. Tie-Breaking Policy

If two or more proposals have the same score, the `tie_policy` from `config.json` is applied:

- `merge-top-2`: The two highest-scoring proposals are selected for the merge step.
- `merge-all`: All proposals tied for the top score are selected for the merge step.
- `first`: The proposal with the lowest neutral ID (e.g., `P1` before `P2`) is selected.
- `user`: The orchestrator pauses and asks the user to break the tie.

## 3. The Merge Step

The goal of the merge is to produce a single, high-quality recommendation that incorporates the best elements of the top-ranked proposals.

### Procedure
1. **Identify Candidates**: Based on the `tie_policy`, select the winning proposal(s).
2. **Synthesize**: The orchestrator reads the full text of the selected proposal(s).
3. **Draft Decision Memo**: The orchestrator generates a final response using the following structure:
   - **Recommendation**: A clear statement of the chosen path.
   - **Why**: A synthesis of the evidence and reasoning from the top proposals.
   - **Tradeoffs and Risks**: A summary of the risks identified during the investigation.
   - **Final Call**: Concrete next steps for implementation.

### Merge Strategy (Example: `merge-top-2`)
"Take the core architecture/direction from the primary winner, but incorporate the specific edge-sace protections or implementation details suggested by the second-best proposal."
