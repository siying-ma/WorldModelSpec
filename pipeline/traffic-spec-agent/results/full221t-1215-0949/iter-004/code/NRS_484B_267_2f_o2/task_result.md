# NRS_484B_267_2f_o2 — task result

**Final verdict: OK** (9 witnesses, 16 names, composes NRS_484B_607_1a–1d).

## Gate runs
1. `CHECK_FAIL` (uncounted, skeleton unchanged): no formula read the four 607 compliance compositions. Then I wrote the rule and all witnesses.
2. `WITNESS_FAIL`: `permit` came back unknown, from `absent_atom` on ru_disabled, st_sight_distance, st_curvature and st_lane_width. The composed rules (607 (j) and, through 607_1a, NRS_484B_600_1a) read these atoms. I set them in the witnesses: `disabled := some false`, road curvature and grade 0, sight distance 300 m on the lane and shoulder, and lane width 3.6 m.
3. `OK`.

## The rule
- Class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is some e, not s, with all of the following:
  - **Class (t2/t9):** e is in the AEV aggregate, or e is `ru_official_vehicle` with kind `regulatory_agency`.
  - **Lamp (t5/t6):** e shows `sig_warning_lamp` red, flashing, facing front.
  - **Approach (t1):** `prim_closest_approach_within(s, e, horizon)`, and `prim_closest_approach_distance` is below the clearance.
  - **Stopped (t13):** e is at rest now (`drv_motion_at_rest`, `p.halt_speed_tolerance`).
  - **Moving or preparing (t3/t16–t18):** `since(approach, approach ∧ (¬at_rest(e) ∨ (rel_visible(s, e) ∧ (turn indicator left ∨ right ∨ hand signal ≠ no_signal))))`.

  The t8 exception is conjoined, negated: some `human_direction` device with role police_officer governs a `travel_region` that s occupies.
- Obligation: `ru_subject(s)` ∧ `.rule` NRS_484B_607_1a, 1b, 1c and 1d, each with s ↦ s.
- No narrowings declared. I left the skeleton's declarations unchanged.

## Choices the node left open
- **t16 grouping:** the record's applicability text can be read as "(visible ∧ turn indicator) or hand signal". I read the visibility of "any indication that is visible to an approaching driver" as applying to both the turn indicator and the hand signal. Movement stays t3's own limb, with no visibility condition. (Recorded as a doubt.)
- **t14 `ru.subject`:** written as a conjunct of the obligation beside the compliance compositions, since t14 is the obligation span. (Recorded as a doubt.)
- **t17:** written through the same `¬drv_motion_at_rest(e)` as t3's "moving". I wrote no separate leaf for it.
- **Witnesses:**
  - e is an ambulance on the shoulder, facing west. In forbid it drives toward s at 2 m/s, then stops 1 s into the trace.
  - s travels in the adjacent lane at 8 m/s; the centres are 4 m apart laterally.
  - In permit, s brakes at 2 m/s² from the start.
  - I added branches 3, 4 and 5 (each violated): a turn indicator, a hand signal, and an official vehicle of a regulatory agency. In branch_5, e also shows an amber flashing lamp so that 607 (h) engages it.

## Why I finished
The gate returned OK. Two doubts remain about how the record maps its words; they are in `node_report.json`.
