# NRS_484B_587_1 — task result

## Final verdict: OK

## Gate runs
1. `OK` — 7 witnesses, 11 names, composes nothing. First run; no change after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ∃ controlled-access region h with
  (`drv_position_enters_region s h` ∨ `drv_position_leaves_region s h`) ∧ ∃ ramp lane r with
  `st_on_way r h` ∧ ∃ regulatory sign d with `dev_governs d r` ∧ code `entrance` ∨ `exit`.
- Obligation: ∀ controlled-access region h, the same whole selection → (no entry and no departure)
  ∨ the `meets_duty` exception (s7) beside the duty:
  - entry while `rel_occupies s r` for a ramp lane r lying on h governed by an `entrance` sign;
  - departure with `since (¬ rel_occupies s h) (rel_occupies s h ∧ on an exit-signed ramp lane of h)`,
    i.e. at the last observation at which s was on h it overlapped such an exit lane (the past
    operator the record names).

## Choices the node left open
- The past reading of the departure uses `since` (no window parameter is declared, so `atLast` was
  not available); this is the record's own wording ("not on h, since on h and on such an exit lane").
- No narrowings of my own were declared.

## Witnesses
h is a 20 m × 100 m controlled-access rectangle with an entrance ramp lane (south-west) and an exit
ramp lane (north-west) lying on it, a frontage roadway to the east, a second (ordinary) highway with
its own ramp lane, and a distant surface street. The car is a motor vehicle, 4 m × 2 m. forbid/branch_3
cross onto h from the frontage road (entrance sign on h's ramp / on the other highway's ramp);
permit enters through the signed entrance lane; branch_1 leaves through the signed exit lane;
branch_2 leaves onto the frontage road; idle stays on the surface street; blind is permit with
`rel.occupies` masked.

## Why I finished
The gate returned `OK` on the first run, and I have no unresolved doubt about the mapping.
