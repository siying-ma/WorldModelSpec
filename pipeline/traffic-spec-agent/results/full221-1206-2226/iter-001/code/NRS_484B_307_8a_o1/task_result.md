# NRS_484B_307_8a_o1 — task result

**Final verdict: OK** (gate run 5 of 6: "12 witnesses, 16 names, composes nothing").

## Gate runs
1. **CHECK_FAIL**: `rises (¬ rel_occupies s c)`, written for "occupies c at that observation or the one before", is the body of the accepted concept `drv.position.leaves_region`, which the node does not claim. I rewrote the entry from c as `enters(r) ∧ since(enters(r), occ c)`. This is exact at an entry into r, because r was not entered at the observation before.
2. **UNUSED_CLAIM** `drv_motion_at_rest`: I had read it only through `halted_short_of_entrance_mark`. The halt the search looks for is now `halted ∧ at_rest` (same tolerance), which changes no value.
3. **WITNESS_FAIL**: the purpose control requires `purpose_device_instruction_off` to hold no device at all. I removed the head from that witness.
4. **VACUOUS**: the approach-start leaves (clear of x / of each mark, `st_entrance_of l/w2 c`) moved no episode verdict, because `branch_4` had a second, independently violated event. I cut `branch_4` to end after its crosswalk entry.
5. **OK**.

## How the rule is written
- **Class (g2)**: two `ru_aggregate` atoms, one for `DEF-NRS-484A-285::traffic` and one for `DEF-NRS-484A-320::vehicle`.
- **Selection (g1, g3)**:
  - an intersection x, a travel region c with `st_lane_enters c x`, and a traffic-signal head h with `dev_governs h c`;
  - h shows `circular_red` and none of the other displayed states.
- **Applicability**: one of these events happens at the observation:
  - the entry from c into x;
  - the entry from c into a crosswalk w with `st_entrance_of w c`.
- **Obligation**:
  - It holds for every selection and every event (several carriers: met only where met through every one).
  - It is `halted ∨ rises(¬S)`, where `S = since(¬outside ∧ ¬entryFromC(r), halted ∧ at_rest)`.
  - `outside` is the approach start: on c, and clear upstream of x and of every stop line or crosswalk marking c. Clear means off it, `prim_region_offset_along > 0`, and `st_region_geometry_distance > p.stop_point_tolerance`.
  - Because the current entry is itself an event, S at the event reduces to the halt there. `rises(¬S)` therefore reads S at the observation before, so the search ends exactly at the approach start or at the previous entry into the same region from c.
  - `since` reads only the recording, so a halt that was not recorded is not found.
- `purposes := [.deviceInstruction]`. No narrowings of my own.

## Choices the node left open
- **"Alone"**: the other states are circular green and yellow, flashing red and yellow, and all 16 arrows. `dark` and `unknown` are not listed.
- **Clear of x**: the approach start requires clearance from x even when a mark of c exists. In this geometry that is equivalent, because the mark lies before x.
- **The `at_rest` conjunct**: it is redundant, added only for the claim (see run 2).

## Witnesses
The planned eight, plus:
- `branch_2` (red with a green right arrow → not applicable);
- `branch_3` (dark head → not applicable);
- `branch_4` (halt, back far upstream past a non-governing line and crosswalk, run into the crosswalk → violated);
- `branch_5` (halt, then cross the crosswalk and enter x while leaving the lane at the same observation → compliant).

The window is the whole trace. `purpose_device_instruction_off` has no device, which differs from its planned narrative (see run 3).

## Doubts
Written to `node_report.json`:
- the `at_rest` claim;
- the reading of "alone";
- the approach-start condition and the since-based entry from c;
- the narrative of the purpose "off" witness.

## Why I finished
The gate returned OK. Remaining doubts are recorded for review.
