# LVMC_11_22_040_o2 — task result

**Final verdict: OK** (7 witnesses, 4 names, composes nothing)

## Gate runs
1. `OK` on the first run; nothing changed afterwards.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `existsRegion "sidewalk" w (rel_occupies s w)` (st.sidewalk is used as the quantifier's kind; rel.occupies ties w to s).
- Obligation: `not (drv_motion_standing s [p.halt_speed_tolerance])`. The concept carries the definition's passenger exception (an open door), so the rule does not restate it.
- `purposes := [.standingOrParking]`, as the node declares. Every other declaration is the skeleton's.

## Choices the node left open
- I did not restate the sidewalk region in the obligation. The record's obligation is about standing only, and the rule is only judged where the applicability holds. I declared no narrowing: the record's own `observable_reading` on o2 covers "permit".

## Witnesses
A roadway rectangle (y 0–5) and a sidewalk rectangle (y 5–9). The subject is a motor vehicle with a half-extent of 2 × 1 × 1 m, heading east.
- `forbid`: at rest at (0,7), doors `some []`.
- `permit`: the same, with the curb-side door open.
- `idle`: at rest at (0,2), so its footprint is 2 m clear of the sidewalk.
- `blind`: at rest on the sidewalk, door state `none`, `sig.door_open` masked.
- `branch_1` and `purpose_standing_or_parking_move`: moving along the sidewalk at 2 m/s.
- `purpose_standing_or_parking_halt`: at rest on the sidewalk, doors closed.

## Why I finished
The gate returned OK on the first run, and I have no doubts left open.
