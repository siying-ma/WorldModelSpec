# NRS_484B_450_1h — task result

**Final verdict: OK** (27 witnesses; the gate notes that 13 of them are not decided when the run's library stands in as the rule-set members. That note is reported, not judged.)

## Gate runs
1. **CHECK_FAIL**: `units: compares m^2 with m`, three times. The sign tests on products of two lateral offsets were compared with a zero in metres. Fix: compare them with `zeroSqMetres := zeroMetres * zeroMetres`.
2. **VACUOUS**: applicability leaf 3, the same-sign test inside "e is the road edge nearest s on its side". With the adjacent-curb test in place, this clause decides only an unusual layout. Fix: two witnesses.
   - `branch_20` (not applicable): a short road-edge stub far ahead is laterally nearer s than the curb on the curb's side.
   - `branch_21` (violated): the same kind of stub on the zone's side, nearer s than the zone.
3. **OK**.

## How the record is written
- **Class (s1, s3):** `ru_aggregate s DEF-NRS-484A-320::vehicle`. `ru_subject s` opens the applicability.
- **Applicability (p1/p2):** there is a safety zone z, a road edge e and a travel region c that s occupies such that:
  - z and e lie on opposite sides of s: the product of their lateral offsets is below 0 m².
  - e is the nearest road edge on its side.
  - e is z's adjacent curb, using the record's magnitude comparison.
  - Either the gap along c from s to z is zero (p1), or gap² + `st_region_geometry_distance(s,e)`² ≤ (`Units.feet 30`)² (p2).
- **Obligation:** s is neither at rest nor standing (s2), or one of these exceptions holds:
  - **s4:** another member of the traffic aggregate is in s's path ahead with surface gap ≤ `p.queue_standstill_gap`, or closes on s within `p.conflict_horizon` to a centre distance below `p.conflict_clearance`.
  - **s5:** `requiredBy halt s`.
  - **s6:** a `police_officer` gives a `stop` direction governing a travel region s occupies.
  - **s7:** s is `halted_short_of_entrance_mark` on an approach governed by a stop sign or a red signal head (circular_red, flashing_red or red_arrow in any direction). Or a railway signal or gate governs a region s occupies, with its lights flashing or its gate lowering or down.
- `purposes := [.standingOrParking]`. No narrowings were declared, because the record leaves no reading open.

## Witness choices
- **`setMembers`:** every witness uses one small member rule, "a flagger's stop direction governing the occupied region requires a halt". Without a member rule, `requiredBy` would be unknown everywhere. `branch_8` exercises it.
- **Extra branches 5–21:** these make every leaf decisive in at least one witness:
  - closing vehicle
  - vehicle ahead too far
  - vehicle beside
  - stop sign
  - red and green signal
  - stop sign with s far from the line
  - railway lights, railway gate, and railway dark/up
  - police directing proceed
  - crossing guard directing stop
  - abreast of the zone but beyond 30 ft of the curb (limb A alone)
  - beyond the zone's end by more than 30 ft
  - the two curb-stub layouts

## Why I finished
The gate returned OK. One doubt about the record's adjacent-curb reading is in `node_report.json`.
