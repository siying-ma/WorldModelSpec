# drv.interaction.draws_ahead_from_behind: task result

**Final verdict: OK** (gate run 1 of 6: "3 witnesses, 1 names, reads 2 atom(s)").

## Gate runs
1. OK. This was the first and only run, and nothing changed after it.

## Body
- `bBehindA` = `drv_interaction_wholly_behind [b, a]`: b lies wholly behind a, measured along a's heading.
- `aBehindB` = `drv_interaction_wholly_behind [a, b]`: a lies wholly behind b, measured along b's heading.
- `cameFromBehind` = `since (¬bBehindA) (aBehindB ∧ ¬bBehindA)`. At observation k this is true when a lay wholly behind b at some observation j ≤ k and b lay wholly behind a at no observation from j to k. Core's `since` includes the current observation and looks only at the recording, so the search back stops at the latest observation where b lay wholly behind a, or at the first observation. That is the contract's history boundary.
- `body` = `rises (¬cameFromBehind)`. This means `cameFromBehind` held at the observation before and does not hold now. Because `cameFromBehind` at k equals `¬bBehindA(k) ∧ (aBehindB(k) ∨ cameFromBehind(k−1))`, it can only stop holding after k−1 if b lies wholly behind a at k. So this single edge is exactly the contract's event, and it gives the contract's false and unknown cases:
  - false at the first observation;
  - false while b stays wholly behind a;
  - false wherever b is not wholly behind a;
  - unknown only where a relation that is not observed could change the answer.

  I did not add a separate `rises(bBehindA)` conjunct: it would be redundant, and that leaf would do no work.

## Witnesses
Two cars heading east in neighbouring lanes. The bearing and the overlap come from Core's own geometry. Each scenario is judged at t = 2000 ms (`window`).
- **holds:** a is 10 m behind b, then abreast, then 10 m ahead.
- **fails:** a stays 10 m behind b throughout.
- **blind:** the holds trace, with `rel.longitudinal_overlap` and `kin.extent` masked.

## Choices the record left open
None. The contract fixes the event, where the search stops, and the unknown cases, so I declared no narrowings. My only choice was how to write it with the operators available (the language has no `previous`), and the header explains it.

## Why I finished
The gate returned OK on the first run.
