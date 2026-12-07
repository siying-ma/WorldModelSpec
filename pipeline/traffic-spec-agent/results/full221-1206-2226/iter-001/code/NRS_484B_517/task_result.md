# NRS_484B_517 — task result

## Final verdict

`WITNESS_FAIL`: the node is wrong as mapped against this run's reading. I ended the session after one counted gate run.

## Gate runs

1. (uncounted, skeleton) `DECLARATION_MISMATCH`: `cases` and `purposes` were missing. That is expected on the skeleton.
2. (uncounted, skeleton, run again by mistake) Same result.
3. (counted, 1 of 6) `WITNESS_FAIL`:
   - `permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]`
   - `case 0 (passenger_loading_stop, span v10): no witness exercises its positive control`

   Everything else passed: the build, the static checks, anchoring, the declarations, the claims and the other 14 witnesses (forbid, idle, blind, branch_1…branch_9, and both purpose controls). The only failure is the planned `permit` witness, together with the `permits` case control that depends on it.

## Why the node is wrong (span v8, and with it the case on v10)

The node writes v8 ("the driver of a **passenger vehicle**") as `ru.aggregate=DEF-NRS-484A-160::passenger_vehicle`. The run's reading for that aggregate is: **included (none)**; unresolved: bus, commercial_motor_vehicle, emergency_vehicle, fire_apparatus, limousine, moped, motor_vehicle, official_vehicle, school_bus, taxicab, tour_or_shuttle_bus, tow_car, transit_bus, trimobile, truck, vehicle_combination.

`ru_aggregate` is true only when the road user carries an included class (`Core/Vocab/Atoms.lean`, `ru_aggregate` and its contract). With no included class, the atom can never be true for any road user. It is unknown for every motor vehicle and false for the rest (motorcycle, trailer, and so on). So:

- The passenger exception (meets_duty, v8–v17) can never hold, and neither can the `passenger_loading_stop` permits case. At best it is unknown.
- The planned `permit` witness ("a passenger car … with its curb door opened 20 s ago") can only come out `unknown`, never `compliant`. The case's `positive` control cannot be exercised by any trace.

No formula or witness I could write fixes this without dropping the claimed aggregate or reading v8 otherwise. Both are outside the coder's authority: v8 is an exception span, which is never narrowed.

**What the plan must change:** pick one of the following.
- (a) Have the reading of `DEF-NRS-484A-160::passenger_vehicle` resolve at least one class as included, for example the motor vehicles the definition admits.
- (b) Re-map v8 to a claim that can be decided on observable classes.
- (c) If the definition is undecidable from classes by design, replan `permit` as an `unknown` witness and declare the gap. The permits case on v10 cannot be demonstrated as compliant in that case.

## How the rule is written (choices left open)

- **Applicability:** `ru_subject s`, and some `curb_zone` z with `rel_occupies s z` and either (kind `bus_stop` and s is not of `DEF-NRS-484A-030::bus`) or (kind `taxicab_stand` and s is not of `DEF-NRS-484A-270::taxicab`). v3/v5 exclude one kind of zone for one class and not the other, so under rule 3c they belong to the zone selection. The passenger exception re-binds the zone with the same whole selection ("stop there").
- **Obligation:** `¬at_rest`, or the exception of 'stop', or the passenger exception. The exception of 'stop' has four parts:
  - conflict with traffic: in s's path ahead within `p.queue_standstill_gap`, or a closest approach within `p.conflict_horizon` below `p.conflict_clearance`;
  - a police officer's stop direction governing a travel region s occupies;
  - s halted short of the entrance mark of a carrier c into an intersection x (concept), where a stop sign governs c, or a signal head governing c shows circular_red, red_arrow of any of the four directions, or flashing_red;
  - a railway signal or gate governing a travel region s occupies, with lights flashing or the gate lowering or down.

  I stated `rel_occupies s c` beside the halted-short concept call. The concept already requires it, so the meaning is unchanged; it makes the anchoring explicit.
- **v12/v14:** `sig_door_open s` with any side; the record names none.
- **Case:** `passenger_loading_stop` (permits). Its `when` is the passenger exception and its `shown` is `at_rest s`. Purposes: `[.standingOrParking]`.
- **Narrowings added:** none.
- **Witnesses:** the `permit` and `branch_1` traces cover 0–30 s, judged at 25–30 s, so the narrative's 30 s at rest and 20 s door-open hold at the judged instants. I added `branch_3`…`branch_9` to exercise the police, stop-sign, signal, railway gate, railway lights, closest-approach and taxicab-on-taxicab-stand leaves.

## Why I finished

The only remaining failure comes from the node's mapping of v8 against this run's aggregate reading. No change to the rule or the witnesses can make the planned `permit` witness compliant, so further gate runs would be wasted. The node must be repaired by planning, as described above.
