# NRS_484B_327_2 — task result

**Final verdict: OK** (10 witnesses, 11 names, composes nothing).

## Gate runs
1. Skeleton, unchanged (not counted): DECLARATION_MISMATCH. Cases and purposes were missing from the skeleton.
2. Skeleton, unchanged (not counted; I ran it again by mistake): same verdict.
3. Rule and witnesses written: **OK**.

An attempt to pipe the gate command was refused by the hook. It did not run.

## How the rule is written
- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-285::traffic"`.
- **Applicability (e3–e5):** the rule applies when there is a region `r` of kind `travel_region` that meets all of these:
  - `rel_occupies s r`;
  - for some region `h` of kind `highway`, `st_on_way r h`;
  - one of the following holds:
    - a `regulatory_sign` `d` governs `r` (`dev_governs d r`), has `dev_regulatory_sign_code d closed_to_traffic`, and `prim_conditions_hold d s`;
    - a `temporary_traffic_control` device `d` governs `r`.
- **Obligation (e2):** `drv_motion_at_rest s` with `p.halt_speed_tolerance`.
- **Case `on_closed_highway`:** `requires halt`. `shown` is the same at-rest call and `when := .tt`, because the record's situation is the whole applicability.
- **Purposes:** `[.deviceInstruction]`.

## Choices the node left open
None of substance. The kinds `st.highway`, `st.travel_region`, `dev.regulatory_sign` and `dev.temporary_traffic_control` are written as quantifier kinds. `narrowings` is empty because every reading I used is the record's own.

## Witnesses
- **Setup:** highway 10 is a 100 × 20 m rectangle. Lane 11 is an eastbound strip of it, recorded as lying on highway 10.
- **Devices:** sign 100 is `closed_to_traffic` with `conditions := some {}`. Device 101 is the barricade.
- **Timing:** each witness has three observations, one second apart.
- **Speeds:**
  - drive: 13 m/s
  - creep: 1 m/s
  - halt: 0 m/s
  - pedestrian walk (`branch_1`): 1.5 m/s
- **Blind:** the sign has `governsObserved := false`, and `dev.governs` is masked.
- **Idle and `purpose_device_instruction_off`:** the same scenes with no devices.

## Why I finished
The gate returned OK on the first counted run. I have no unsettled doubts about how the record maps its spans, so I did not write `node_report.json`.
