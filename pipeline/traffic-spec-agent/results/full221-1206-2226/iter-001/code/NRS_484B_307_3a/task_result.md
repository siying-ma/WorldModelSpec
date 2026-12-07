# NRS_484B_307_3a — task result

**Final verdict: OK** (11 witnesses, 14 names, composes nothing; the gate also reported, without
judging, that 5 witnesses are not decided when the run's library is used as the members of
`lawful`).

## Gate runs
1. `WITNESS_FAIL`: `blind` was unknown for `absent_atom:st_lane_enters` as well as for the masked
   `dev.governs`. The intersection is itself a `travel_region` candidate for `c`, and it carries no
   lane record, so `st_lane_enters x x` is unknown. Because the subject was inside the intersection
   at the conflict, nothing else decided that candidate.
2. `WITNESS_FAIL`: I tried giving the intersection a lane record (`entersNoIntersection`). The
   adapter lint rejects that, since only carriers may carry the relation. I reverted it.
3. `OK`: `blind` now uses the conflict of `branch_4`, where the subject is still only in its
   approach lane c. There the intersection candidate is decided false by occupancy (the subject is
   not in x), and the only open selection is the one through c, which is open only on `dev.governs`.

## How the rule is written
- Class of `s`: `ru_aggregate` traffic ∧ `ru_aggregate` vehicle.
- Applicability: ∃ intersection x, ∃ travel_region c, ∃ traffic_signal g such that
  `st_lane_enters c x` ∧ `dev_governs g c` ∧ g shows circular_green ∧ g shows green_arrow(left |
  right | u_turn) ∧ (s occupies c ∨ (s occupies x ∧ `since` (s occupies x) (s occupies c))).
- Obligation: for every x, c, g with that same whole selection, both of the following imply
  `yields`:
  - Every pedestrian p ≠ s that occupies a crosswalk k marking the entrance
    (`st_entrance_of k a`) of some travel_region a entering x, is `lawful (purpose
    deviceInstruction)`, and is in conflict with s (closest approach within
    p.pedestrian_crossing_conflict_horizon, distance < p.pedestrian_crossing_conflict_clearance).
  - Every traffic-aggregate road user o ≠ s that occupies x, is lawful in the same scope, and is in
    conflict with s (p.conflict_horizon, p.conflict_clearance).

  `yields` = `drv_motion_at_rest`(p.halt_speed_tolerance) ∨ `kin_accel_longitudinal` ≤
  −p.conflict_response_deceleration.
- `purposes := [.deviceInstruction]`. The residues c2 and c10 are the node's.
- Open choices: none beyond what the record states. "At most minus" is written as `le` and "below"
  as `lt`. No narrowing is declared.

## Witnesses
Planned: forbid, permit, idle, blind, branch_1, branch_2, branch_3, purpose_on and purpose_off.
I added two:
- `branch_4` (violated): s is still only in approach lane c and closes on a lawful pedestrian in
  the crosswalk at c's own entrance. This exercises the `occupies c` disjunct of "facing".
- `branch_5` (compliant): as forbid, but s slows at 3 m/s² at the conflict. This exercises the
  deceleration limb of yielding.

`lawful` ranges in every witness over one small device-instruction member rule: a pedestrian within
a crosswalk whose pedestrian head shows dont_walk_steady is non-compliant. That rule makes p
unlawful in `branch_3`.

## Why I finished
The gate returned OK. One doubt is left open and recorded in `node_report.json`: the
travel-region quantifier in c1 also admits the intersection itself, on which `st_lane_enters` is
always unknown.
