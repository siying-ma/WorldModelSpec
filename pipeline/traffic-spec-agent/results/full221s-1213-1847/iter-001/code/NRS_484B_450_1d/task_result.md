# NRS_484B_450_1d — task result

**Final verdict: OK** (22 witnesses; "reported, not judged: 1 witness not decided with the run's
library as the rule-set members" — branch_11, which exercises s5 through this file's own member rule).

## Gate runs
0. (uncounted, skeleton) DECLARATION_MISMATCH — purposes and the `requiredBy halt` operator missing. Wrote the rule and witnesses.
1. BUILD_FAIL — `Term.measure` takes no params list; removed the stray `[]`.
2. CHECK_FAIL — `st_lane_enters` on a carrier ranged over `travel_region` needs the lane-first guard
   of the st.lane_enters contract. Added `laneFirst` (`st_lane c ∨ ¬∃ lane n. rel_occupies s n ∧ st_lane_enters n x`)
   in the form the gate prescribed, and witness branch_16 (a roadway approach segment with an
   unoccupied entering lane beside it, s on a lane that enters nothing) so its inner leaves do work.
3. WITNESS_FAIL — hydrant built as a point; with occupancy observed every structure needs a
   boundary. Made the hydrant a 30 cm square, near edge at the stated distance.
4. OK.

## How the rule is written
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: `(¬angle ∧ ∃hydrant ≤ 15 ft) ∨ (angle ∧ asm ∧ ∃hydrant ≤ 20 ft)`. `angle` = s occupies a
  parking space governed (dev_governs_parking_space) by an angle_parking regulatory sign whose
  conditions hold for s, or whose angle_marking is true. Distances are `st_region_geometry_distance`
  against `Units.feet 15/20`.
- Obligation: `¬at_rest(s, p.halt_speed_tolerance)` or one of the four meets_duty exceptions, as written
  in the record (s4 in-path/gap or closest approach, s5 `requiredBy .halt "s"`, s6 police stop direction
  governing a travel region s occupies, s7 stop sign / red-type signal on an approach carrier with s
  within p.stop_point_tolerance of its recorded stop line, crosswalk or the intersection without
  occupying it, or an active railway signal/gate governing a region s occupies).
- "red_arrow of any direction" is written as the four `red_arrow(<dir>)` spellings.
- No narrowings were declared.

## Choices the node left open
- s4's "other than s" is written `¬ same u s` inside the user quantifier.
- The s5 witnesses use one member rule written in the witness file (a halt required where a flagger's
  stop direction governs a travel region the road user occupies); branch_11 has a flagger, not a
  police officer, so s6 stays false and s5 decides.
- The lane-first guard uses `st_lane`, which the node does not claim; the gate's CHECK_FAIL prescribed
  it from the st.lane_enters contract and then accepted it (recorded as a doubt in node_report.json).

## Witnesses beyond the plan
branch_4 (stop sign + crosswalk), branch_5 (flashing_red + intersection distance), branch_6/7 (railway
lights / gate), branch_8 (police), branch_9 (queue ahead), branch_10 (closest approach), branch_11
(s5), branch_12/13 (angle by sign only / by marking only, 20 ft branch), branch_14/15 (same, ordinance
declared absent, 3 m: not applicable), branch_16 (roadway approach carrier).

## Why I finished
The gate returned OK.
