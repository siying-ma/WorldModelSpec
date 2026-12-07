# LVMC_11_52_130_A9 — task result

**Final verdict: OK** (19 witnesses, 30 names, composes nothing; the gate reports, without judging,
that 9 witnesses are not decided when the run's own library is used as the rule-set members).

## Gate runs
1. `CHECK_FAIL — units: compares m^2 with m`. p2's "opposite sides" was written as the product of
   the two lateral offsets compared with `0 m`. I changed the comparison to `0 m × 0 m`.
2. `OK`.

## How the rule is written
- Class (a1, a3): `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Place (p1 ∨ (p2 ∧ p3)), with a single quantifier over fire station entrances `e`:
  - p1: `dist(s,e) ≤ 20 ft`.
  - p2 ∧ p3: the subject occupies a highway `h` that `e` lies on (`st_on_way e h`). Some road edge
    `r` on `h` is the nearest to the subject: its distance is at most that of every road edge on
    `h`. The lateral offsets of `r` and `e` have opposite signs (their product is below zero). And
    `dist(s,e) ≤ 75 ft`.
- a4 (negated): another road user `o` of `DEF-NRS-484A-285::traffic`. It occupies some highway,
  lies in the subject's path ahead (`drv_interaction_in_path_ahead s o`), and has
  `rel_surface_gap s o ≤ p.queue_standstill_gap`.
- a5 (negated): `requiredBy .halt "s"`.
- a6 (negated), one of three limbs:
  - A police officer directs stop over a travel region the subject occupies.
  - A stop sign, or a signal showing circular red, flashing red or a red arrow, governs a carrier
    the subject occupies. That carrier enters an intersection the subject is not in. The subject is
    within `p.stop_point_tolerance` of a stop line or crosswalk marking the carrier's entrance, or
    of the intersection where no such mark exists.
  - An active railway signal or gate (lights flashing, or gate lowering or down) governs a travel
    region the subject occupies, and the subject is on no railway crossing.
- Obligation (a2): `¬(at_rest ∨ standing)`, both with `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]` (from the node's `purposes`).

## Choices the node left open
- "Opposite sign" is written as `lat(r) · lat(e) < 0 m·0 m`: one comparison, so the units match.
- "a red_arrow" is read as a red arrow in any of the four directions.
- No narrowings were declared.

## Witnesses
- The 9 planned scenarios, plus branches 4–13. These exercise each limb of a6: police officer,
  stop sign with stop line, red signal with crosswalk, no mark with the intersection near, a mark
  far behind the subject (violated), and the railway signal with lights flashing, gate down, and
  dark with the gate up (violated).
- Branch 11 exercises a5: an emergency vehicle with its siren on.
- a5 is resolved through one small set member written in the witness file,
  `member_halt_for_siren`: a road user must halt while another road user sounds a siren.

## Why I finished
The gate returned OK on run 2. I left one doubt for the operator in `node_report.json`, about
a5's dependence on the library.
