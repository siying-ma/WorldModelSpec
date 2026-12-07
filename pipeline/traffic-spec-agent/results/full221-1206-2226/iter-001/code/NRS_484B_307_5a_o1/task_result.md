# NRS_484B_307_5a_o1 — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing).

## Gate runs

1. `WITNESS_FAIL`: blind was unknown for `absent_atom:st_lane_enters` as well as the masked
   `dev.governs`. The carrier quantifier over `travel_region` also ranges over the intersection x
   (an intersection refines travel_region). Core evaluates `st_lane_enters x x` as unknown because
   an intersection carries no lane record, and with governance masked that branch stayed open.
   - Change: I added `.not (.same c x)` beside `st_lane_enters c x`.
2. The same files were accidentally submitted again. The harness did not count this run.
3. `OK`.

## How the rule is written

- **Class (a2):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a1, a3, and the leave):** ∃ intersection x such that both of these hold:
  - `drv_position_leaves_region s x`.
  - `since (¬ enters s x) (enters s x ∧ faces)`. This reads the selection at the latest entry
    into x. `faces` is: ∃ travel_region c with `rel_occupies s c` ∧ c ≠ x ∧ `st_lane_enters c x`
    ∧ ∃ traffic_signal d with `dev_governs d c` ∧ shows `green_arrow(straight)` ∧ shows none of
    the 22 other indications ("alone", as the record reads it).
- **Obligation:** ∀ intersection x, (the same whole selection) → (a5 ∨ a4), where hc is
  `drv_motion_heading_change_since_entry s x` with step `p.heading_since_step_carla_scene_graph`:
  - a5, the duty: ¬(hc ≥ p.turn_heading_min ∨ hc ≤ −p.turn_heading_min).
  - a4, the meets_duty exception written beside the duty: −p.turn_heading_min < hc < p.turn_heading_min.
- I set `purposes := [.deviceInstruction]` as the record declares; the skeleton lacked the field.

## Choices the node left open

- **Several carriers or heads:** written as existentials, following the record's "applies through
  each whose head so displayed".
- **"Alone":** the negation of every other `SignalIndication` spelling.
- **c ≠ x:** this adds no reading of my own. By `st.lane_enters`'s contract a region is never its
  own approach carrier, and the exclusion only removes a Core-caused unknown. It is still a leaf the
  record does not name, so I recorded it as a doubt in `node_report.json`.
- **purpose_device_instruction_off:** the narrative says a head governs only the neighbouring lane.
  The Core paired control (`purposeControls`, deviceInstruction) requires the same scenes with no
  device at all, so the witness has none. It still shows that no head governs c.
- **Added `branch_2`** (not_applicable): the head shows green_arrow(straight) together with
  circular_green, which exercises "alone".

## Witness geometry

- Intersection x: 20 m square. Approach lane c runs northbound into it and is governed by head 100.
- Sampling: 50 ms, which equals the step bound.
- Turns: the car enters at 800 ms and yaws ±90 deg/s for 1 s. It leaves x at 2450 ms with a heading
  change of ±90°, double the 45° bound.
- Straight: the car leaves x at 3250 ms with 0° heading change.

## Why I finished

The gate returned `OK`. The remaining doubts are in `node_report.json`.
