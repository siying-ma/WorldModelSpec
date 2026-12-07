# LVMC_11_27_010_A — task result

**Final verdict: OK** (12 witnesses, 13 names, composes nothing)

## Gate runs
1. **WITNESS_FAIL**: I ran the gate on the finished rule with the harness's skeleton witnesses, which were still empty (no tracks), so every witness and case control failed. The rule itself built. I then wrote all twelve witnesses.
2. **BUILD_FAIL**: in the witness I wrote region and device ids as strings. `RegionId` and `DeviceId` are `Nat` (`Core/Foundations/Handles.lean`), so I changed them to numbers: trail 10, road 11, zone sign 20, regulatory sign 21.
3. **OK**.

One more Bash call went through the gate command with an extra argument. The hook refused it, so it did not run the gate. It does not count as a gate run.

## Rule
- Class (s2): `ru_aggregate(s, DEF-NRS-484A-320::vehicle) ∧ ¬ru_trailer(s)`.
- Applicability:
  - `¬ru_emergency_vehicle(s) ∧ ¬ru_pedestrian(s)` (s7, s10)
  - `∧ asm.trails_dedicated_to_city` (s5)
  - `∧ ∃ travel_region r. rel_occupies(s,r)` (s3)
    - `∧ ∃ zone_sign z. dev_governs(z,r) ∧ kind trail` (s4)
    - `∧ ∃ regulatory_sign d. dev_governs(d,r) ∧ code motor_vehicles_prohibited ∧ prim_conditions_hold(d,s)` (s6)
    - `∧ ¬fact.maintenance_work_on_region(s,r)` (s8/s9; this is about the selected region, so it sits inside the selection).
- Obligation (s1): `drv_motion_at_rest(s; p.halt_speed_tolerance)`.
- Case `on_posted_trail`: requires halt; `shown` is the same at-rest formula; `when := .tt`.
- Purpose: `deviceInstruction`.

## Choices left open
The record decided every span, and I added no narrowings. The obligation names no region, so I did not repeat the region selection there (rule 3c does not apply).

## Witnesses
- **Layout:** a trail (bicycle lane or path, y ∈ [-3, 3] m) next to a roadway (y ∈ [5, 13] m).
- **Signs:** where a scene has them, both signs govern the trail and are unconditional.
- **Declarations:** every scene declares the trail assumption true and the maintenance fact for (1, trail). The fact is false except in branch_2, where it is true.
- **Speeds:** drive 10 m/s, creep 1 m/s, halt 0 m/s.
- **idle / blind:** the car is on the roadway, which no sign governs. In blind, `rel.occupies` is masked.
- **branch_1:** an ambulance.
- **branch_3:** only the zone sign is posted.
- **purpose_off:** the same scenes with no devices.

## Doubts (in node_report.json)
- **s4:** an end-of-trail zone sign also counts as designating the trail. The record does not exclude it.
- **s10:** `¬ru_pedestrian` is mostly redundant given the vehicle class.

## Why I finished
The gate returned OK on both files.
