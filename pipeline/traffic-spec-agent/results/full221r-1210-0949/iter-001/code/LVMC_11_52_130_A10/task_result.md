# LVMC_11_52_130_A10 — task result

**Final verdict: OK** (26 witnesses; the rule composes no other rule).

## Gate runs
1. `UNUSED_CLAIM ru_subject`: I had left s1's `ru.subject` out. Fix: the class of `s` is now
   `ru_subject(s) ∧ ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
2. `VACUOUS`, three obligation leaves: the crosswalk distance under the stop-sign limb, and the
   stop-line entrance and stop-line distance under the traffic-signal limb. No witness exercised
   them. Fix: added `branch_19` (stop sign, its entrance crosswalk 17.75 m away → violated) and
   `branch_20` (red signal, s 0.75 m before its entrance stop line → compliant).
3. `OK`. The gate also said: "reported, not judged: 9 witness(es) not decided with the run's
   library as the rule-set members". This is because `requiredBy halt` reads the library, so these
   witnesses are not judged against it. They are judged with their own `setMembers`, as Core intends.

## How the node is written
- **Applicability (s9–s11):** there is some vehicle `v` such that:
  - `v` is at rest;
  - `v` occupies a highway `h`;
  - some road edge `e` lies on `h`, with `|prim_region_lateral_offset(v, e)| ≤ p.pull_over_edge_offset`;
  - `rel_longitudinal_overlap(v, s) > 0`;
  - the lateral (`"y"`) component of `rel_bearing(v, s)` and the offset have opposite signs, written as the two sign pairs;
  - `rel_surface_gap(v, s)` (the distance) `≤ p.free_passage_width`.
- **Obligation:** `¬at_rest(s)` ∨ one of:
  - **s4:** some traffic `t` approaches within the horizon to a distance below the clearance, or is in s's path ahead with the gap ≤ the queue gap;
  - **s5:** `requiredBy .halt "s"`;
  - **s6:** a police officer showing stop governs a travel region s occupies;
  - **s7:** either:
    - a stop sign, or a signal showing circular_red / flashing_red / red_arrow(any direction), governs a travel region `c` that s occupies, and s is within `p.stop_point_tolerance` of a stop line or crosswalk recorded as `c`'s entrance; or
    - a railway signal or gate that is flashing, lowering or down governs a travel region s occupies.
- `purposes := [.standingOrParking]`. No narrowings.

## Choices the node left open
- **"Other than s" (s4 and s9)** has no `same` leaf. The written conditions already rule out s itself:
  - s's bearing from itself has a zero lateral component, so the opposite-sign test is false for `v = s`;
  - s never approaches itself, because the relative velocity is zero;
  - s never lies in its own path ahead, because the longitudinal bearing is zero.
- **Lateral component of `rel_bearing`:** written with the `"y"` selector, the one Core's `evalMeasure` accepts (`"x"` is longitudinal and `"y"` is lateral, in v's frame).
- **`rel_surface_gap`:** read without a component, which gives the distance between the bodies, as the record says ("the gap between the bodies").
- **"a red_arrow":** written as `red_arrow(left|right|straight|u_turn)`, one disjunct per direction.
- **The witnesses' rule-set member:** one small rule, under which a school crossing guard's stop on a travel region s occupies requires a halt.
  - `branch_7` exercises s5 with it.
  - `branch_14` has a flagger showing stop, which shows that a non-police role does not trigger s6.

## Why I finished
The gate returned OK. I have no open doubt about the node's mapping, so there is no `node_report.json`.
