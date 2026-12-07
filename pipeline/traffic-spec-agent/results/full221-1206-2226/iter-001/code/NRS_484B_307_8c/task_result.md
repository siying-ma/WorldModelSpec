# NRS_484B_307_8c — task result

**Final verdict: OK** (15 witnesses, 31 names, composes nothing)

## Gate runs
1. **WITNESS_FAIL** — "purpose device_instruction: the second witness holds a device". The paired control needs `purpose_device_instruction_off` to have no device at all. The planned narrative instead had the red head governing only the neighbouring lane. Change: that witness now holds no device. Every other part of its scenes is the same as `purpose_device_instruction_on`.
2. **VACUOUS** — leaves in the obligation's copy of the selection that no decided witness moved: `st_on_way x w`, `st_on_way md w`, `st_on_way ow w`, the cross-product comparison, the one-way-roadway occupancy, the left-neighbour test, and the left-turn heading comparison. Change: added two witnesses.
   - `branch_8` (violated): layout B, the left turn made at constant speed while the westbound car closes on the subject.
   - `branch_9` (violated): like forbid, plus a median on h1 only and a distant highway that x does not lie on.
3. **OK**.

## Choices the node left open
- **The selection of (c, x)** is written once as `sel`. The applicability is ∃c ∃x `sel`. The obligation is ∀c ∀x (`sel` → yield duty), which writes the whole selection again (rule 3c).
- **k6/k12 position.** Either the subject is on c and not on x, and later enters x moving (`eventually (enters_region ∧ ¬at_rest)`). Or it is on x, has stayed on x since it was last on c, and has stayed on x since it entered moving.
- **k2.** Written as `since (redAlone h) (redAlone h ∧ halted_short_of_entrance_mark s c x ∧ lanePos)`: the subject halted at some observation since the red's onset, and the red held throughout after that.
- **k1, "red alone".** circular_red is shown and none of the other 21 spellings of the head's state.
- **k5/k11, lane position.** Read at the halt observation:
  - Rightmost: ordinal = count.
  - Leftmost: no lane is its left neighbour. This avoids a bare literal 1; it is recorded as a doubt.
- **k7/k13, the turn.** A strong `until` on the next leaving of x, comparing `heading_change_since_entry` (step = the reviewed carla step parameter) with ∓`p.turn_heading_min`.
- **k8/k14, the intersecting highway.** For every highway that x lies on and c does not:
  - Two-directional: no median on it, and two travel regions on it with a negative dot product of their directions.
  - One-way to the right or left: the sign of the cross product c × r.
- **k15–k18, the duty.** For every other road user o that moves and proceeds as the signal at x directs, and is in conflict (pedestrian horizon and clearance for a pedestrian, the general ones for other traffic), the subject is at rest or decelerating at least `p.conflict_response_deceleration`.
  - "Proceeds as directed" means either: on a carrier entering x (or on x having entered from it) that a head showing circular_green or a green arrow governs; or on a crosswalk marking such a carrier's entrance, directed by a pedestrian head showing walk, or dont_walk_flashing with its countdown, or by a traffic head showing circular_green.
- **Case and purpose added.** The skeleton did not carry them, but the node does: `cases` holds `turn_on_red_after_stop` (permits; `when` = the yield condition, `shown` = moving), and `purposes` = `[.deviceInstruction]`.
- **No narrowings declared.**

## Doubts (also in node_report.json)
- k11: "ordinal 1" written through the left-neighbour relation.
- k8: "opposed" and "to the right/left" read as the signs of the dot and cross products.
- k5: the lane position read at the halt observation.

## Why I finished
The gate returned OK on the third run.
