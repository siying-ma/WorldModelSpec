# NRS_484B_307_7a_o1 — task result

**Final verdict: OK** (14 witnesses, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['device_instruction']`. The skeleton had no
   `purposes` field. I added `purposes := [.deviceInstruction]`.
2. `OK`.

## How the rule is written
- **Class (a3):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a1, a2, a4, a5, a7):** ∃ intersection x, travel region c, traffic signal g. At the
  observation where s leaves x (`drv_position_leaves_region`), the formula
  `since (¬occ s x) (occ s x ∧ since (occ s x) (enters s x ∧ …))` reads the latest entry into x. It
  also requires that s occupied x at every observation from that entry to the one before this. At
  the entry:
  - c is an approach carrier: s occupies it, `st_lane_enters c x` holds, and c is a lane
    (`st_lane c`) or no lane s occupies enters x;
  - g governs c (`dev_governs`);
  - g displays `flashing_yellow_arrow(d)` for one of the four directions.
- **Obligation:** for every such x, c and g (the same selection is restated as the antecedent,
  rule 3c), two things must hold.
  - **Movement (a8 + a9), read at the observation before leaving:** the heading change since entry
    (`drv_motion_heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`) is
    sorted into straight, left, right or u_turn by the record's bounds. These four classes cover
    every value without overlap.
    - The movement is permitted if, for every movement m that was made, at the entry some head
      governing c displayed `flashing_yellow_arrow(m)` (the duty) or `green_arrow(m)` (a9).
    - Alternatively (a9, `or`-ed beside the duty), it is permitted if at the entry some head
      governing c displayed `circular_green` and the movement is not a U-turn.
  - **Caution (a6):** at the entry, no road user o ≠ s of the traffic aggregate has
    `prim_closest_approach_within s o` within `p.conflict_horizon` with a closest-approach distance
    below `p.conflict_clearance`.

## Choices the node left open
- **Reading the earlier observations:** the core language has no "previous observation" operator.
  So "the observation before s leaves x" and "the entry observation" are both written with
  `since` anchored on occupancy of x. No narrowing is needed because this is exactly the record's
  reading.
- **Merging the duty and the a9 exception:** the duty (the movement the arrow indicates) and a9's
  arrow permissions (`green_arrow(e)` and `flashing_yellow_arrow(e)` on any head governing c) are
  written in one condition for each movement. Circular green is written once, as a disjunct beside
  them. Because exactly one movement is made, this is equivalent to "the movement is the arrow's,
  or one another indication permits". I recorded this as a doubt in `node_report.json`.
- **No narrowings were declared.**

## Witnesses
The 8 planned witnesses are there, plus `branch_3` to `branch_8`:
- `branch_3`: fya(right), s turns left → violated.
- `branch_4`: fya(left), s turns right → violated.
- `branch_5`: fya(left) + green_arrow(straight), s goes straight → compliant.
- `branch_6`: roadway-only approach → violated.
- `branch_7`: an ungoverned lane over a governed roadway → not applicable.
- `branch_8`: a governed lane over a roadway whose head shows fya(right), s turns left → compliant.

All traces use one scene every 50 ms, so they meet the 50 ms step parameter.

## Why I finished
The gate returned OK on run 2.
