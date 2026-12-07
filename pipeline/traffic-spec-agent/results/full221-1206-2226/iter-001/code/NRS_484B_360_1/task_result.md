# NRS_484B_360_1 — task result

**Final verdict: OK** (4 witnesses, 2 names, composes nothing)

## Gate runs
1. `OK` — first run, on the files as first written. Nothing changed afterwards.

## Rule
- Class of `s` (n1): `ru_aggregate(s, "DEF-NRS-484A-230::school_bus")`, the admitted aggregate.
- Applicability (n3): `.fact "fact.transporting_pupils_to_or_from_school" [s]`.
- Obligation (n2): `kin_speed(s) ≤ 55 mph`, using the text's literal written as `Units.mph 55`
  in m/s. "Shall not exceed" means a speed exactly at the limit complies.

## Witnesses
One school bus (track 1) heads east and is observed at 3 instants, 1 s apart:
- forbid: the fact is true and the bus travels at 60 mph. Result: violated.
- permit: the fact is true and the bus travels at 50 mph. Result: compliant.
- idle: the fact is declared false (a deadhead run, with only the driver on board) and the bus
  travels at 60 mph. Result: not applicable.
- blind: the fact is true, speed and velocity are unobserved, and `kin.speed` is masked.
  Result: unknown.

## Choices left open
None. The rule declares no narrowing. Reading "shall not exceed" as `≤` follows the record's
"at most".

## Why I finished
The gate returned OK on the first run, and no doubt was left open.
