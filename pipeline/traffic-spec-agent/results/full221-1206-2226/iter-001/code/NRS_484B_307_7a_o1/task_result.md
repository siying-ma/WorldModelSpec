# NRS_484B_307_7a_o1 — task result

**Final verdict: OK** (11 witnesses, 13 names, composes nothing). The gate ran 2 of the 6 allowed times.

## Gate runs
1. **WITNESS_FAIL**
   - `blind`: the verdict was unknown because of `absent_atom:st_lane_enters`, which is not the masked `dev.governs`. The carrier quantifier (kind `travel_region`) also ranges over the intersection x. The subject occupies x at the entry, and Core reads `st_lane_enters x x` as unknown because an intersection has no lane record.
   - The purpose control said "the second witness holds a device". `purpose_device_instruction_off` had head 30 governing only the neighbouring turn lane.

   Changes made: added `not (same c x)` to `facing`, and made `purpose_device_instruction_off` the same scenes with no device at all.
2. **OK**

## How the rule is written
- **Class:** both admitted aggregates, joined with `ru_aggregate`.
- **Applicability:** there is some intersection x that s leaves now (`drv_position_leaves_region`). At the latest entry into x (`since (not enters) (enters ∧ …)`, with `drv_position_enters_region`), s occupied some travel region c other than x, with `st_lane_enters c x`. Some `traffic_signal` head governing c also showed `flashing_yellow_arrow` (left, right or u_turn) at that entry.
- **Obligation:** for every intersection x that s leaves, at its latest entry, **every** carrier c that was facing a turn arrow satisfies two conditions:
  - **Caution (d4):** no other road user is within `prim_closest_approach_within` with `prim_closest_approach_distance` below the clearance.
  - **Movement (d5 with d6):** either a head on c shows `circular_green`, or for some direction a head on c shows `flashing_yellow_arrow(dir)` or `green_arrow(dir)` and the movement matches. The movement is read with `until (not leaves) (leaves ∧ M(dir))` from the entry. M(dir) compares `drv_motion_heading_change_since_entry` (step `p.heading_since_step_carla_scene_graph`) with the record's bounds.

## Choices the node left open
- **Every carrier, not some carrier.** The rule requires the duty through every selected carrier, following the `st.lane_enters` contract ("the duty is owed through each"). To check the heading change per carrier, the movement is read forward from the entry with `until`.
- **Duty and exception combined.** For each direction, the duty's limb (the flashing yellow arrow of that direction) and the exception's limb (a green arrow, or a flashing yellow arrow on another head) sit in one disjunction. `circular_green` is the exception's limb for any movement.
- **The `not (same c x)` guard.** The relation `st_lane_enters c x` already implies c ≠ x, so the guard adds no exclusion beyond it. It is there to stop Core's unknown reading of the relation on an intersection.
- **No narrowings declared.**
- **Extra witnesses `branch_3`/`_4`/`_5`:** a flashing yellow arrow right with a right turn, a green arrow straight with straight travel, and a flashing yellow arrow u_turn with a 180° turn. They exercise the per-direction movement leaves.
- **`purpose_device_instruction_off` holds no device.** The narrative has a head governing only the neighbouring lane, but the gate's paired purpose control requires the same scenes without any device.

## Why I finished
The gate returned OK. The doubts left open are recorded in `node_report.json`.
