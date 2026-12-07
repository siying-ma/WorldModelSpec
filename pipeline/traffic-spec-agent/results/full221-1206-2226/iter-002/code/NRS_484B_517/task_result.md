# NRS_484B_517 — task result

**Final verdict: OK** (19 witnesses, 25 names, composes nothing).

## Gate runs
1. `BUILD_FAIL`: the witness file wrote speeds as the numeral `0`, but `Q` has no `OfNat` instance. Replaced them with `Q.zero`.
2. `VACUOUS`: these obligation leaves were not exercised: `rel_occupies [s, w]` and `st_curb_zone_kind [w, _]`. They were the passenger exception's re-selection of the zone, written as its own conjunct `existsRegion curb_zone w (zoneSelected w)`. That conjunct can never move a decided witness:
   - Replaced by `tt`, it changes nothing, because it is the applicability's selection repeated at the same instant.
   - Replaced by `ff`, it only turns an unknown passenger exception into a false one. Under this run's reading, `DEF-NRS-484A-160::passenger_vehicle` has no included class, so the exception is never true.

   I rewrote the obligation in the other form rule 3c gives: the duty owed at every selected zone. It is `forallRegion curb_zone w (zoneSelected w → (not at_rest ∨ stopException ∨ passengerException))`. "Stop there" (v10) is now the zone `w` the duty is read at. Because the applicability guarantees at least one such zone, this is equivalent to the first form.
3. `OK`.

## Choices the node left open
- **v1 `ru.subject`:** written as `ru_subject s`, conjoined in the applicability. s's class formula is the vehicle aggregate alone, as `class_elements` states.
- **Signal indications:** "red_arrow of any direction" is written as all four `red_arrow(dir)` spellings, together with `circular_red` and `flashing_red`.
- **"A door of s open":** written as `sig_door_open s` with no side, so any open door counts.
- **The two `sinceRise` terms:** each is conjoined with the condition it times (at rest, door open), so each one has a start wherever it decides the result.
- **Narrowings:** none declared. No reading beyond the record's mapping was chosen.

## Witnesses added beyond the plan
- `branch_5`: closest approach from behind (compliant).
- `branch_6`: stop sign at a near-side bus stop (compliant).
- `branch_7`: red signal at the same place (compliant).
- `branch_8`: railway lights flashing (compliant).
- `branch_9`: railway gate down (compliant).
- `branch_10`: a bus waiting behind the car (violated).
- `branch_11`: a motorcycle, excluded from passenger_vehicle (violated).
- `branch_12`: halted for more than `p.passenger_loading_stop_time` (violated).
- `branch_13`: door open for more than `p.door_open_passenger_time` (violated).

The witnesses that use `sinceRise` set `window`.

## Doubts (also in node_report.json)
- **v8:** under the run's reading, membership in passenger_vehicle is never true. The passenger exception can only be false or unknown, so a car meeting every other condition gets an unknown verdict, never compliant. The record anticipates this.
- **v10:** the duty is written as a universal over the selected zones, not as an existential re-selection inside the exception.

## Why I finished
The gate returned OK, and the remaining doubts are recorded in `node_report.json`.
