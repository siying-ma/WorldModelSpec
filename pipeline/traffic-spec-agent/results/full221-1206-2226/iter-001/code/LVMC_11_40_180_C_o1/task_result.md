# LVMC_11_40_180_C_o1 — task result

**Final verdict: OK** (gate run 1 of 6: "7 witnesses, 6 names, composes nothing").

## Gate runs
1. OK — the first submission of the rule and witnesses; nothing changed after it.

## How the rule is written
- **Class of `s` (s1):** `ru_aggregate s` of any of the three admitted ids (bicycle, electric
  bicycle, electric scooter), joined with `or`.
- **Applicability (s2):** `existsRegion (.lit "sidewalk") r (rel_occupies s r)`. The quantifier's
  kind carries `st.sidewalk`.
- **Obligation (s3, s4, s5):** `forallUser p ((ru_aggregate p pedestrian ∧
  prim_closest_approach_within s p horizon ∧ prim_closest_approach_distance s p horizon <
  clearance) → drv_motion_at_rest s halt_speed_tolerance)`.
  - `p` is anchored to `s` through the two primitives.
  - Where the centres do not approach, the distance primitive is undefined. The `within` leaf is
    then false, so it decides the conjunction.
  - A scene with no pedestrian is compliant.

## Choices the node left open
- **Comparison against the clearance:** I used a strict `lt`, because the record says "below the
  clearance".
- **No `not same s p` guard:** I did not exclude the subject from `p` with a `same` check. The
  subject's own `ru_aggregate` for the pedestrian id is false, because none of the rider classes
  is included or unresolved under that id.
- **No narrowings:** I added none of my own. The record's two narrowings (agency on s1, halting
  on s3) belong to the plan and are not restated.

## Witnesses
The plan's five scenarios (`forbid`, `permit`, `idle`, `blind`, `branch_1`) are written as planned.
I added two:
- **`branch_2` (violated):** an electric bicycle in the `forbid` conflict, so the electric-bicycle
  class leaf is exercised.
- **`branch_3` (compliant):** an approach within the horizon at a 3 m offset, which is above the
  clearance, so the distance comparison is exercised.

## Why I finished
The gate returned OK on the first run, and no doubt about the record's mapping is left open, so
there is no `node_report.json`.
