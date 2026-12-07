# NRS_484B_203_1_o2 — task result

**Final verdict: OK** (5 witnesses, 8 names, composes nothing).

## Gate runs
1. `OK`, on the first write of both files. No further changes.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `s` not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance, negated) ∧ some
  lane `l0` with `rel_occupies s l0` and `st_lane_adjacency_count l0 ≤ 1` ∧ some road user `o`
  with `¬ same s o`, a vehicle (same aggregate), not at rest, and
  `drv_interaction_passes_oncoming s o` (p.oncoming_heading_tolerance).
- Obligation: for every such `o` (the same selection, written again), for every lane `l` with
  `rel_occupies o l`, `drv_motion_moves_against_carrier s l` (p.halt_speed_tolerance,
  p.oncoming_heading_tolerance) and count ≤ 1:
  `drv_position_lateral_intrusion s l ≤ p.half_road_encroachment_tolerance`.

## Choices the node left open
- The literal "one" (unit count) is written `.lit (Q.ofInt 1) .count`: `Units` has no count
  constructor. The gate accepted it (no BARE_LITERAL).
- I declared no narrowings. The record states the selection of the other vehicle and the
  opposing lane completely, so the formulas follow it directly.

## Witnesses
The road runs straight along x. On the two-lane road, lane 10 is eastbound and lane 11 is
westbound, each with a count of 1. On the four-lane road (`idle`), lanes 10 and 12 are eastbound
and lanes 11 and 13 are westbound, each with a count of 2. The subject car is 2 m wide and heads
east. The oncoming car is 1.8 m wide, heads west and stays in lane 11. The two bodies are abreast
and closing at all three instants, which are 100 ms apart.
- `forbid`: the subject's body reaches 0.6 m across the centre, above the 0.3 m tolerance → violated.
- `permit`: the subject's body stops 0.75 m short of the centre → compliant.
- `idle`: the same encroaching meeting, but every lane has a count of 2 → not applicable.
- `blind`: the `forbid` scene with `kin.extent` and `rel.longitudinal_overlap` masked → unknown.
- `branch_1`: the subject straddles the centre alone → not applicable.

## Why I finished
The gate returned OK on the first run, and I have no open doubt about the node's mapping.
