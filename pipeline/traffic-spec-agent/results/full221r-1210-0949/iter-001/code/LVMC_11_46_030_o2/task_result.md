# LVMC_11_46_030_o2 — task result

**Final verdict: OK** (13 witnesses, 15 names, composes nothing).

## Gate runs
1. OK — the first run, on the rule and witnesses as described below. No further changes.

(A stray shell command was refused by the hook before this run. It was not a gate run and changed nothing.)

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- `warningGivenForK` (v4–v6, v10–v12), read at one observation: there is a highway h with `st_on_way k h`, and a travel region c that meets all of the following:
  - s occupies c, lanes first: `st_lane c`, or s occupies no lane.
  - `st_on_way c h`.
  - `prim_region_offset_along s k c > 0`.
  - k is the nearest such crosswalk on h: no crosswalk k2 on h is ahead of s at a smaller offset.
  - Some device governs c (`dev_governs d c`) and gives the warning. It is either a crossing warning signal whose `active` attribute is true, or a person directing traffic whose role is flagger, school_crossing_guard or police_officer and whose indication is stop.

  When the device turns inactive or is removed, the person shows proceed, or the person no longer governs the carrier (v10–v12), this formula is false, and that ends the duty.
- Applicability: `asm.within_city_limits ∧ ∃ crosswalk k. since(warningGivenForK k, warningGivenForK k ∧ at_rest s)`.
- Obligation: `drv_motion_at_rest s p.halt_speed_tolerance`.
- Case `warning_still_given` (requires halt): `shown := at_rest s`, `when := tt`. Purpose: `deviceInstruction`.

## Choices the node left open
- k is bound outside the `since`, so the warning has to be given for the same crosswalk at every observation. The record's applicability says "for k at every observation since", and this matches it.
- The carrier, the way and the device are read again at each observation. This follows the record's own narrowing that where a device and a person both warn, the duty lasts while either still warns. I declared no narrowing of my own.
- The kinds `st.crosswalk`, `st.highway`, `st.travel_region`, `dev.crossing_warning_signal` and `dev.human_direction` are written as quantifier kinds. `st.lane` is written as an atom for the "lanes first" rule.

## Added witnesses
- **branch_2** (not applicable): s occupies both a lane and a shoulder, and the warning governs only the shoulder. Lanes first, so the rule does not apply.
- **branch_3** (violated): s is on the shoulder only, a flagger governs the shoulder, and s moves on.
- **branch_4** (violated): the forbid scene plus a crosswalk behind s and a crosswalk ahead on another way. This checks the "nearest ahead on the same way" leaves.

## Why I finished
The gate returned OK on the first run, and no doubt about the mapping is left open.
