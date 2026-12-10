# NRS_484B_307_9a_o1 — task result

**Final verdict: OK** (11 witnesses; composes NRS_484B_307_9b).

## Gate runs
1. Skeleton, unchanged (uncounted): CHECK_FAIL, the i2 exception composition was not read yet. This was expected.
2. After writing the rule and 10 witnesses: VACUOUS. The leaves `rel_occupies s l` and `st_lane_enters l x` were never exercised. They sit in the carrier guard "or no lane s occupies enters x", which no lane-only witness reaches.
   Fix: added `branch_5`. In it, s approaches on a roadway approach segment that enters X. s also overlaps a lane that is recorded as entering no intersection. A lane that enters X exists, but s never occupies it.
3. OK.

## How the rule is written
- **Class (i3):** `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** some intersection x (`existsRegion intersection`) that s leaves here (`drv_position_leaves_region`).
  - It goes back via `since` (stay) to an entry into x (`drv_position_enters_region`). "Stay" means: no new entry, and s occupies x or leaves it here.
  - At that entry, s occupied a travel region c that:
    - enters x (`st_lane_enters`), and is a lane or no lane s occupies enters x (the `st.lane_enters` guard);
    - is governed (`dev_governs`) by a traffic signal head showing `circular_red` and `green_arrow(d)` for some d in left, right, straight or u_turn.
  - Conjoined with `¬ ruleCase NRS_484B_307_9b proceed_after_two_cycles {s↦s}` (i2, exception).
- **Obligation (i6):** for every intersection x with the same whole selection, there is some d such that:
  - the head showed red plus `green_arrow(d)` at that entry; and
  - `drv_motion_heading_change_since_entry(s, x)` (step `p.heading_since_step_carla_scene_graph`) is d's movement. It is read at the observation before leaving, written `since (leaves s x) (occupies s x ∧ …)`, which at a leaving observation is exactly the previous observation.
  - The movement bands are:
    - left: in [turn_min, u_turn_min);
    - right: in (−u_turn_min, −turn_min];
    - u_turn: |·| ≥ u_turn_min;
    - straight: |·| < turn_min.
- `purposes := [.deviceInstruction]`, as the node declares. No narrowings were declared.

## Choices left open
- **i1:** "steady red with a green turn arrow" is read as a single head showing both `circular_red` and `green_arrow(d)`. This follows the element's justification ("several states may be displayed at once").
- **"Read at the observation before s leaves x":** there is no `next`/`previous` operator, so I wrote it with `since` anchored on the leave event. This is not a window.

## Witnesses
The geometry uses 50 ms sampling. The car approaches on a northbound lane into a 20 m square intersection.

| Witness | Arrow | Movement | Expected |
|---|---|---|---|
| forbid | left | straight | violated |
| permit | left | left turn, +90° | compliant |
| idle | none (circular_green only) | straight | not applicable |
| blind | left, `dev.traffic_signal` masked | straight | unknown |
| purpose on | left | straight | violated |
| purpose off | no device | straight | not applicable |
| branch_1 | right | right turn | compliant |
| branch_2 | u_turn | straight | violated |
| branch_3 | straight | straight | compliant |
| branch_4 | right | left turn | violated |
| branch_5 | left, on a roadway approach segment | straight | violated |

## Why I finished
The gate returned OK, and the open readings are recorded as doubts in `node_report.json`.
