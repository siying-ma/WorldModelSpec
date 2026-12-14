# NRS_484B_450_1c — task result

**Final verdict: OK** (gate run 4 of 6): 17 witnesses, 26 names, composes nothing; "reported, not
judged: 1 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. `CHECK_FAIL` — `st_lane_enters` on a carrier `c` ranged over `travel_region` lacked the lane-first
   guard. Added `laneFirst := st_lane c ∨ ¬∃ lane ln, rel_occupies s ln ∧ st_lane_enters ln x`, the
   form the gate states (st.lane_enters' contract), plus witness `branch_10` (a roadway approach
   segment with no lanes, stop sign + stop line) to exercise the guard.
2. `UNUSED_CLAIM ru_subject` — added `ru_subject s` to the class of `s` (s1).
3. `VACUOUS` on the guard's `rel_occupies s ln` and `st_lane_enters ln x` — added `branch_11`
   (violated): s occupies lane 101 entering the intersection and the roadway segment 106 beneath it;
   the stop sign and stop line belong to 106 only, so the lane decides and nothing excuses the halt.
4. `OK`.

## Rule
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (s9): `∃ intersection x, rel_occupies s x`.
- Obligation: `¬ at_rest(s) ∨ s4 ∨ s5 ∨ s6 ∨ s7` (all four exceptions `meets_duty`, beside the duty).
  s4 is the traffic-aggregate existential (in_path_ahead + surface_gap ≤ queue gap, or closest
  approach within horizon with distance < clearance); s5 `requiredBy .halt "s"`; s6 the police
  officer's stop direction that governs a travel region s occupies; s7 the stop sign or red/flashing-red
  signal head governing s's approach carrier, with s at the marked place, or the active railway signal
  or gate.
- `purposes := [.standingOrParking]`; no narrowings declared.

## Choices the node left open
- **s7, "s's footprint not overlapping x"**: attached to the "or of x" alternative only (the record's
  comma after "or of x"), not to the stop line / crosswalk alternatives. Recorded as a doubt.
- **s7, lane-first guard**: required by the gate from st.lane_enters' contract; it reads `st_lane`
  (kind) and a `lane` quantifier, which the node does not list among its claimed atoms. Recorded as a
  doubt.
- **Red arrow "of any direction"**: written as four `red_arrow(<dir>)` disjuncts (left, right,
  straight, u_turn).
- **s5 witnesses**: `setMembers` holds one small member rule (`W_halt_on_railway_crossing`: a road
  user on a railway-crossing region must halt) so `requiredBy` is decided false in the violated
  scenes and true in `branch_4`.

## Witnesses
forbid, permit, idle, blind (rel.occupies masked), purpose halt/move, branch_1 (oncoming conflict),
branch_2 (police stop), branch_3 (queue ahead), branch_4 (required by law), branch_5 (stop sign +
stop line), branch_6 (red signal + crosswalk), branch_7 (flashing red, halt before adjacent
intersection), branch_8 (railway lights flashing), branch_9 (railway gate down), branch_10 (roadway
approach segment), branch_11 (lane-first guard, violated).

## Why I finished
The gate returned OK. The two s7 doubts are in `node_report.json`.
