# NRS_484B_600_1e — task result

**Final verdict: OK** (4 witnesses, 3 names, composes nothing)

## Gate runs
1. `OK` — first run, on the files as written below. No changes after it.

## Rule
- Class of `s` (e2): `.atom "ru_aggregate" [s, "DEF-NRS-484A-320::vehicle"] []`.
- Applicability (e9): `.atom "ru_subject" [s] []`.
- Obligation (e1, e4): `kin_speed s ≤ 80 mph`. The limit is `.lit (Units.mph 80) .metrePerSecond`, the node's declared literal.
- Declarations (laws, binders, residues, etc.) are as the skeleton wrote them. I added no narrowings.

## Choices the node left open
- **Where `kin.speed` for e1 goes.** "Drive or operate" is read through speed (the record's agency narrowing). I put the speed only in the obligation. I did not add a "moving" condition (speed > 0) to the applicability, because the record states no such condition and its applicability is "s is a vehicle". A stopped vehicle therefore counts as compliant, not "not applicable".
- **"Greater than 80 mph" is unlawful**, so the duty is `≤` (exactly 80 mph complies).

## Witnesses
- `forbid`: a car (`motorVehicle`) at 37 m/s (about 82.8 mph) → violated.
- `permit`: a car at 30 m/s → compliant.
- `idle`: a pedestrian at 1.5 m/s. The vehicle class is false → not applicable.
- `blind`: a car with no speed or velocity recorded, and `kin.speed` masked → unknown.

## Why I finished
The gate returned `OK` on the first run, and I have no doubt left open.
