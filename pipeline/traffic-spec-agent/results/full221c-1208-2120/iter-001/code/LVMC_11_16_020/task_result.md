# LVMC_11_16_020 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 5 witnesses, 7 names, composes nothing. Nothing changed afterwards.

## Rule as written
- Class of `s`: `ru_subject s`.
- Applicability: limb (a) ∨ limb (b).
  - (a) `∃ r : travel_region. rel_occupies s r ∧ ∃ d : zone_sign. dev_zone_sign_kind d school ∧ dev_governs d r`,
    and `asm.pupils_in_class_hours` and `asm.school_session_day`.
  - (b) `asm.on_school_grounds_or_parking_lot` (s7 "at all times" is the node's residue).
- Obligation: `kin_speed s ≤ Units.mph 15` (the declared literal; "prima facie" read as a maximum,
  which is the record's own narrowing, so it is not repeated here).

## Choices the node left open
- `dev.zone_sign` is read through the `zone_sign` device quantifier and `dev_zone_sign_kind … "school"`.
  I added no condition on the sign's `end` attribute because the record states none (see the doubt in
  `node_report.json`).
- No narrowings were declared.

## Witnesses
- The scene is one eastbound lane, 200 m × 4 m. The subject (track 1) drives along it, with its
  position advancing by its speed each second, over three instants.
- forbid: the lane is governed by a school zone sign, both school-hours assumptions are true and the
  grounds assumption is false. The subject travels at 12 m/s, so the expected verdict is violated.
- permit: the same scene at 6 m/s, so the expected verdict is compliant.
- idle: the lane is governed by a zone sign of kind speed_zone, not school. The hours assumptions are
  true and the grounds assumption is false, so the expected verdict is not_applicable.
- blind: the same as forbid with `kin.speed` masked, so the expected verdict is unknown.
- branch_1: there is no device, the grounds assumption is true and the hours assumptions are false.
  The subject travels at 10 m/s, so the expected verdict is violated.

## Why I finished
The gate returned `OK` on the first run. One doubt remains about how the zone sign is read (whether
an end-of-zone sign counts); it is recorded in `node_report.json`.
