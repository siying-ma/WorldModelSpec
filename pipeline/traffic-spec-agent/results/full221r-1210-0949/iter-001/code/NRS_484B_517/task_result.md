# NRS_484B_517 — task result

## Final verdict

`WITNESS_FAIL` (1 gate run of 6). The node is wrong: its planned `permit` witness cannot be built
under the run's reading. The session ends here and reports the defect.

## Gate runs

1. `WITNESS_FAIL` — `permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]`.
   Every other witness got its expected verdict: `forbid`, `idle`, `blind`, `branch_1`, both purpose
   witnesses, and the extra branches `branch_2` … `branch_9`. Nothing changed after this run: the
   failure is the node's, not the files'.

## What is wrong with the node (spans d10 / d11–d14, scenario `permit`)

The d10 exception ("the driver of a passenger vehicle") is carried as
`ru.aggregate=DEF-NRS-484A-160::passenger_vehicle`. In this run's reading that aggregate has
**no included class**: "included (none); unresolved ru.bus, …, ru.motor_vehicle, …". By the
`ru.aggregate` contract and `Core/Vocab/Atoms.lean` `ru_aggregate`, membership is true only where
the road user has an included class. So for every road user the atom is either unknown (if it has
an unresolved class, like a car) or false (motorcycle, trailer, …). It is never true.

So:
- the meets_duty passenger-loading exception (d10–d14, with d13's operationalization) **can never
  make the rule compliant**. At best it leaves a halt unknown. On a passenger vehicle it is
  either inert or makes the verdict undecidable.
- the planned `permit` witness ("A car of the passenger-vehicle aggregate comes to rest … opens a
  door … leaves within the passenger time") cannot be built. No class list makes the car a member,
  so the halt is `unknown`, never `compliant`. The gate shows exactly this.

What the plan or reading agent must change (one of):
- revise the reading of `DEF-NRS-484A-160::passenger_vehicle` so that some class is included
  (e.g. `ru.motor_vehicle`, if the definition's words support it), or
- re-map span d10 to an aggregate or atom a road user can satisfy, or declare it a gap and
  re-plan the `permit` scenario (and the passenger leaves it exercises) to match.

## Choices made in the written rule (kept in the files for the repair session)

- d1 `ru.subject`: conjoined into the applicability as `ru_subject s`.
- Selection (d4–d8): `rel_occupies s z` ∧ (kind bus_stop ∧ s no bus ∨ kind taxicab_stand ∧ s no
  taxicab). Applicability: some such curb zone. Obligation: for every such zone, as the record
  says ("the duty is read for each"), the zone selection is repeated in full.
- d2 duty: `¬ drv_motion_at_rest s` ∨ the exceptions of the defined word "stop" ∨ passenger loading.
- "Red arrow" in the signal-head exception is written for all four arrow directions (one atom,
  one leaf).
- The railway exception is lights `flashing` ∨ gate `lowering` ∨ gate `down`. Two branches
  (lights only, gate only) exercise its two atoms.
- Passenger loading: s in the passenger-vehicle aggregate; `onceWithin .time p.door_open_passenger_time s (sig_door_open s)`; `¬ holdsFor .time p.door_open_passenger_time s (at_rest s)`; and no other road user b of the bus or taxicab aggregate, off z, with `drv_interaction_in_path_ahead b s` and `rel_surface_gap b s ≤ p.curb_zone_approach_reach`.
- `purposes := [.standingOrParking]`, from the node's `purposes`. No narrowings were declared.
- Extra witnesses: branch_2 (queue), branch_3 (approaching conflict), branch_4 (police stop),
  branch_5 (stop sign), branch_6 (red signal), branch_7 (railway lights), branch_8 (railway gate),
  branch_9 (taxicab stand, violated).

## Why I finished

The only failure is the `permit` witness. It needs a member of `DEF-NRS-484A-160::passenger_vehicle`,
and the run's reading admits no member. That defect lies in the node and its reading, not in the
Lean files. Changing the witness to reach `compliant` some other way would misstate the plan's
scenario, so I stopped after one gate run and am reporting it.
