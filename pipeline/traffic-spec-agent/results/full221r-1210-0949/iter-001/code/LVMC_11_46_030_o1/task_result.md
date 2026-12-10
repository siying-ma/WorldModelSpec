# LVMC_11_46_030_o1 — task result

**Final verdict: OK** (11 witnesses, 16 names, composes nothing). Used 3 of 6 gate runs.

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes []` did not match the node's `['device_instruction']`. Fix: added `purposes := [.deviceInstruction]`.
2. `VACUOUS`: no witness exercised `st_on_way k2 h` (in the nearest-crosswalk exclusion) or `rel_occupies s l` (in the lanes-first guard). Fix:
   - extended `branch_3` with a lane on another way that s does not occupy;
   - added `branch_4`, where a crosswalk on another way lies nearer ahead than k but is not on lane 10's highway.
3. `OK`.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Warning for crosswalk k (v4, v5, v6):** this holds when two things are true:
  - **A device or person governs the carrier and gives the warning.** The carrier c is a lane s occupies, or, only where s occupies no lane, another travel region it occupies. The device is either an active `crossing_warning_signal` governing c, or a `human_direction` governing c with role flagger, school_crossing_guard or police_officer and indication stop.
  - **k is the nearest crosswalk ahead on c's highway.** k lies on the highway h that c lies on (`st_on_way`), has a positive `prim_region_offset_along s k c`, and no crosswalk on h has a smaller positive offset.
- **Event (applicability), with `asm.within_city_limits`:** the warning is given for k, and `rises (st_region_geometry_distance s k < 50 ft)`.
- **Obligation:** for every crosswalk with an event, `rises (not S)`, where `S = since W (at_rest ∧ W)` and `W` = warning for k ∧ distance ≥ 50 ft.
  - At the event S is false, so `rises (not S)` means S held at the observation before the event.
  - `W` ends the search exactly at the latest observation without the warning, or at the previous event. An earlier event would need the distance below 50 ft with the warning given, and `W` excludes that.
  - `since` reads only the recording, so history before it is not counted.

## Choices the node left open
- **Which carrier the search reads.** In the search, "the warning was given for k" is read through any carrier s occupies (lanes first), the same reading the event uses. It is not tied to the carrier of the event.
- **Duty per carrier.** The record owes the duty through each governed carrier. I wrote it per crosswalk instead (`forallRegion` over crosswalks with an event). Each carrier selects its nearest crosswalk, so this is equivalent: met only if met for every crosswalk, violated if violated for any.
- No narrowings were declared.

## Witness note (doubt recorded in node_report.json)
The `permit` narrative says s "later moves on after the guard shows proceed". Under the record's event, that is not compliant but not applicable: once the guard shows proceed, no warning is given, so crossing 50 ft is not an event. To reach the planned `compliant` verdict, the witness does this:
- s halts at 41 m from k while the guard shows stop;
- s moves on and crosses 50 ft while the guard still shows stop (the event, which is compliant);
- the guard shows proceed only afterwards.

## Why I finished
The gate returned OK. One doubt about the permit narrative versus the event definition is left for review in `node_report.json`.
