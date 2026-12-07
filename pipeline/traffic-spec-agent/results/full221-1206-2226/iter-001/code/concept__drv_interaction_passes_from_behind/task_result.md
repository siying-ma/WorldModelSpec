# drv.interaction.passes_from_behind — task result

## Final verdict
**OK** (3 witnesses, 3 names, reads 3 atoms).

## Gate runs
1. `UNUSED_CLAIM` (rel_bearing, rel_longitudinal_overlap, rel_same_direction). This run used the unchanged skeleton, so it did not count against the budget. After it I wrote the body and the witnesses.
2. `OK`. No changes after it.

## Body
`aligned ∧ rises(whollyAhead) ∧ since(¬whollyBehind, whollyBehind)`
- `whollyAhead` = `rel_bearing b a "ahead"` ∧ `rel_longitudinal_overlap b a < 0`
- `whollyBehind` = `rel_bearing b a "behind"` ∧ `rel_longitudinal_overlap b a < 0`
- `aligned` = `rel_same_direction a b [heading_tolerance]`

## Choices the record left open
- **Longitudinal component of the bearing:** I used the Boolean accessor `rel_bearing` with `"ahead"`/`"behind"`. This is the longitudinal component compared with zero, so it is the record's words exactly and needs no literal.
- **"at some earlier observation … not wholly behind since":** written as `since (¬behind) behind`. When a is wholly ahead it is not wholly behind, so the anchor that `since` finds is always an earlier observation.
- I declared no narrowings.

## Witnesses
- Two 4 m cars heading east, 1 s apart, 4 observations. b is on y = 0 at 10 m/s; a is on y = 4 m. Instance: heading_tolerance = 9/10.
- The window for every witness is t = 3 s.
- **holds:** a starts wholly behind, is beside b at t = 1 s and t = 2 s, and is wholly ahead for the first time at t = 3 s.
- **fails:** a is still beside b at t = 3 s (the bodies share 2 m of length).
- **blind:** the holds trace with rel.bearing, kin.position and rel.longitudinal_overlap masked.

## Why I finished
The gate returned OK.
