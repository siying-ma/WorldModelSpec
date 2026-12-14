# LVMC_11_52_130_A13 — task result

**Final verdict: OK** (23 witnesses; the gate notes that 9 witnesses are not decided when the run's
library stands in for the rule-set members. It reports this and does not judge it.)

## Gate runs
1. **GATE_TIMEOUT (stack overflow).** The first draft wrote the e9 body-to-device distance with
   `Term.cond` (max(0, ·) of the excess along and across). `Formula.elimCond` rewrites every
   comparison over a `cond` into `(φ∧A) ∨ (¬φ∧B) ∨ (A∧B)` before evaluation. With four `cond`
   occurrences per comparison and eleven device kinds, the formula grew exponentially.
2. **GATE_TIMEOUT (stack overflow).** I balanced the disjunction over device kinds, but the cause
   was not the nesting depth, so this did not help.
   (I also ran the gate once more by mistake on unchanged files. That run was not counted.)
3. **OK**, after these changes:
   - **e9 without `cond`.** With e = 2|lon| − length (and likewise across with the width),
     e + |e| is four times the outside distance. The rule compares the sum of the squares with
     (4 × thirty feet)². This is exact, and the only literal is the text's thirty feet.
   - **Applicability lifted out of the device kinds.** The highway / `st_on_way` /
     `rel_occupies` part now sits outside the disjunction over the eleven kinds. The meaning is
     unchanged.
   - **e7 carrier test written once.** "A carrier s occupies that a halt-directing device
     governs and that s is at the mark of" now appears once, instead of once per device kind.
   - **Lane test.** The carrier-is-a-lane guard is now the class atom `st_lane c` (the claimed
     `st.lane`) instead of `same` against a lane quantifier.
   - **New witnesses.** branch_15 to branch_17 were added.

## How each span is written
- **e1, e3:** the class of s is `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **e9–e11 (applicability):** ∃ highway h that s occupies, ∃ travel region r on h, and for one of
  the 11 device kinds ∃ device d of that kind such that:
  - d governs r;
  - d's mounting is roadside;
  - s's oriented body box is within 30 ft of d's position.
- **e2 (duty):** ¬ `drv_motion_at_rest s p.halt_speed_tolerance`, combined by `or` with the four
  meets_duty exceptions below.
- **e4:** ∃ u ≠ s in the traffic aggregate such that either:
  - u is in s's path ahead (`drv_interaction_in_path_ahead`) and `rel_surface_gap s u` (the
    distance read) ≤ `p.queue_standstill_gap`; or
  - `prim_closest_approach_within s u p.conflict_horizon` holds and the closest-approach
    distance < `p.conflict_clearance`.
- **e5:** `requiredBy halt s`. The witnesses carry one member rule, a flagger's stop direction
  requiring a halt.
- **e6:** a human_direction device with role police_officer and indication stop governs a travel
  region s occupies.
- **e7:** both branches start from a carrier c that s occupies.
  - **At the mark:** c is governed by a stop sign, by a signal showing circular_red,
    red_arrow(any direction) or flashing_red, or by a railway signal or gate with lights flashing
    or gate lowering/down/raising. c also enters an intersection i, and c is a lane or no lane s
    occupies enters i. s's body is within `p.stop_point_tolerance` of a stop line or crosswalk
    marking c's entrance, or of i.
  - **At a railway crossing:** an active railway device governs c, and a railway crossing is
    within `p.crossing_queue_reach` of s's body.
- **Purposes:** `[.standingOrParking]`.

## Choices the node left open
- **red_arrow:** taken in all four directions, because the record says "a red_arrow" without a
  direction.
- **e9 formulation:** the record states the distance; I chose an exact algebraic way to compute
  it, with no approximation.
- **Narrowings:** none declared. Every span is written as the record maps it.

## Why I finished
The gate returned OK, and no doubt about the node's mapping remains open.
