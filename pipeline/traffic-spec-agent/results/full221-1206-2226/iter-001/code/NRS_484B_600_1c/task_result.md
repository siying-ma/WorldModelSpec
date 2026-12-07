# NRS_484B_600_1c — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing)

## Gate runs
1. `VACUOUS`. Three leaves were never exercised: `dev_governs d2 r` in the "sign alone" check (applicability and obligation), and `dev_governs b r` in the obligation's "no beacon" check. Fix: I added two witnesses.
   - `branch_3` (not_applicable): the car is in lane 1, which has a zone sign of 11 m/s and a beacon that is not flashing. A second sign (maximum, 29 m/s) governs only lane 2.
   - `branch_4` (compliant): the car straddles lane 1 (maximum sign of 29 m/s, no beacon) and lane 2 (zone sign of 11 m/s, beacon not flashing), at 20 m/s.
2. `OK`.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s` and ∃ travel region `r`, ∃ speed limit sign `d` such that:
  - `rel_occupies s r`
  - `dev_governs d r`
  - the sign's kind is maximum, structure_maximum or zone
  - `inEffect`
- **inEffect:** either no `speed_limit_beacon` governs `r`, or `definedWhen` (`d` is the only speed limit sign governing `r`) (every beacon governing `r` flashes). So when two or more signs and a beacon govern `r`, whether the limit is in effect is unknown, as the record states.
- **Obligation:** for every `r` and `d`, if the whole selection above holds, then `kin_speed s ≤ dev_speed_limit_sign_value d` (rule 3c).

## Choices left open
- "Two or more such signs" is read as speed limit signs of any kind. This follows the record's words "r being governed by that sign alone among speed limit signs".
- No other choices were needed, so no narrowings are declared.

## Why I finished
The gate returned OK, and no doubts about the node's mapping remain.
