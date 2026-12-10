# LVMC_11_12_070_A_o1 — task result

**Final verdict: OK** (gate run 2 of 6; a final re-run confirms it after a comment-only edit to the witness header).

## Gate runs
1. `VACUOUS`: the leaves `rel_occupies s l` and `st_lane_enters l x` were not exercised. These are the lane-first guard ("a carrier of another kind only where no lane s occupies enters x"). I added witness `branch_2` (violated): s straddles lane 33, which enters no intersection, and a roadway segment 40 that is recorded as a directed approach into x off h. Because no lane s occupies enters x, segment 40 is its approach carrier. A stop sign and the guard's stop both govern 40, and s keeps moving. I also widened the set-member stand-in rule's carrier quantifier from `lane` to `travel_region`.
2. `OK`: 6 witnesses, 10 names, composes nothing. The gate reported, without judging it, that 3 witnesses are "not decided with the run's library as the rule-set members". That is expected, because the witnesses use their own `setMembers` stand-in.

## How the rule is written
- **Class (a1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a4):** there is an intersection x and a highway h with `drv_road_priority_way_at x h`, and also an approach carrier c. c is either a `lane` that s occupies, that enters x and that does not lie on h, or a `travel_region` meeting the same three conditions while no lane s occupies enters x. The guard follows the record and the st.lane_enters contract. "x lies on h" is not restated, because the priority concept already contains it.
- **Obligation (a3, a2):** `requiredBy .halt "s" → drv_motion_at_rest s [p.halt_speed_tolerance]`. Where no rule requires the halt, the duty is complied with (`branch_1`).
- **Kinds:** the claims `st.intersection`, `st.highway`, `st.lane` and `st.travel_region` are carried as the region-quantifier kinds.
- **Narrowings:** none. The node left no choice open beyond the record.

## Witnesses
- `forbid`, `permit`, `idle`, `blind` and `branch_1` follow the narratives.
- `setMembers` is a small stand-in rule, `NRS_484B_350_1a`. Its requires-halt case holds while a school crossing guard governing a carrier s occupies shows `stop`.
- `branch_2` exercises the guard that takes lanes first.

## Why I finished
The gate returned OK, and no doubt about the record's mapping remains.
