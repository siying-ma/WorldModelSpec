# LVMC_11_52_340 — task result

**Final verdict: OK** (9 witnesses, 7 names, composes nothing).

## Gate runs
1. On the untouched skeletons, not counted against the budget: `DECLARATION_MISMATCH`, purposes `[]` ≠ `['standing_or_parking']`. The skeleton was missing the node's purpose.
2. Same files, not counted: the same verdict. I ran it again by mistake; no gate run was charged.
3. Rule and witnesses written, with `purposes := [.standingOrParking]` added: **OK**.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `¬(ru_official_vehicle s ∧ ru_official_vehicle_kind s municipal) ∧ ∃ p : parking_space, rel_occupies s p ∧ st_parking_space_designation p municipal`.
- Obligation: `¬ drv_motion_standing s [p.halt_speed_tolerance]`.

## Choices the node left open
- **s4 ("other than a City vehicle")**: I wrote the exception as the class atom `ru_official_vehicle` together with the `kind = municipal` attribute. The kind attribute alone is unknown for a road user that has no official kind, such as a private car. That would make the applicability unknown for every private car. Adding the class atom keeps the record's reading (official vehicle of kind municipal) and is decidedly false for a non-official vehicle. This is not a narrowing: both atoms come from the claimed `ru.official_vehicle`.
- No narrowings were declared. The observable readings of s2 and s6 are the record's own.

## Witnesses
- The 6 witnesses the node planned.
- Three extra witnesses, so that every leaf is exercised:
  - `branch_1` (not applicable): the car stands in a space of general designation.
  - `branch_2` (violated): a postal official vehicle stands in the municipal space. It is an official vehicle but not a City vehicle.
  - `branch_3` (compliant): the car is at rest with its curb door open.

## Why I finished
The gate returned OK. I have no doubts about the node's mapping.
