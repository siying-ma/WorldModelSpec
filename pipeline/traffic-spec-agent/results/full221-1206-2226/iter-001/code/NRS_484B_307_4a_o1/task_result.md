# NRS_484B_307_4a_o1 — task result

**Final verdict: OK** (10 witnesses, 11 names, composes nothing)

## Gate runs
1. (skeleton, uncounted) `DECLARATION_MISMATCH`: `purposes [] ≠ ['device_instruction']`. A second, accidental run on the skeleton was also uncounted.
2. (first counted run) `OK`, after I wrote the rule (with `purposes := [.deviceInstruction]`) and all the witnesses.

## How the rule is written
- **Class (s1):** `ru_aggregate` of `s` with `DEF-NRS-484A-285::traffic` and with `DEF-NRS-484A-320::vehicle`, joined by `and`.
- **Applicability:** for some intersection `x`, some `travel_region` carrier `c` and some `traffic_signal` head `g`:
  - `s` leaves `x` here (`drv_position_leaves_region`).
  - At its latest entry into `x`, these held. The entry point is read as `since (not enters) (and enters φ)`.
    - c1: `dev_governs g c`, `st_lane_enters c x` and `rel_occupies s c` all held.
    - c0: `g` showed a `green_arrow` of left, right or u_turn, and none of circular_green, circular_yellow or circular_red.
- **Obligation (o1):** for every `x`, `c` and `g` that meet the whole selection again (the same formula as the applicability), the heading change of `s` since its latest entry into `x` lies in the band of some green arrow that `g` showed at that entry:
  - left: at least `p.turn_heading_min`;
  - right: at most minus `p.turn_heading_min`;
  - u_turn: at least `p.u_turn_heading_min`;
  - straight: absolute value below `p.turn_heading_min`.

  The heading change is `drv_motion_heading_change_since_entry` with step `p.heading_since_step_carla_scene_graph`.
- The quantifiers are bound at the observation where `s` leaves. The display, governance, occupancy and entry topology are read back at the entry through `since`.

## Choices the node left open
- **No narrowings of my own.** Everything follows the record's applicability, obligation and narrowing.
- **Idle witness:** the head shows circular_green together with green_arrow(left). The scene still matches the narrative ("shows circular_green"). Adding the arrow means the "alone" leaf is what decides `not_applicable`, so the witness tests that leaf.
- **Extra witnesses:**
  - `branch_3`: a U-turn arrow with a 180° U-turn (compliant), to test the u_turn band.
  - `branch_4`: a left arrow plus a straight arrow, driving straight (compliant), to test the straight band.

## Why I finished
The gate returned `OK`. I found no defect in the node and left no doubt open, so I wrote no `node_report.json`.
