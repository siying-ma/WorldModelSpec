# NRS_484B_510 — task result

## Final verdict

`WITNESS_FAIL` (1 counted gate run). **The node is wrong**: span t5's admitted aggregate cannot be
true of any road user, so the planned `permit` witness (and the `passenger_loading_stop` permits case)
can never be satisfied.

## Gate runs

1. (uncounted: files identical to skeletons) `DECLARATION_MISMATCH`: `cases` and `purposes`
   missing from the skeleton. I added them to the rule.
2. (counted) Full rule + 13 witnesses (the 9 planned ones plus branch_4 police officer, branch_5
   railway gate down, branch_6 closest-approach conflict, branch_7 parking_permitted sign) →
   `WITNESS_FAIL`:
   ```
   permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]
   case 0 (`passenger_loading_stop`, span t6): no witness exercises its `positive` control
   ```
   The gate reported no other failure. Every other witness reached its expected verdict, and the
   gate raised no build, check, anchoring, claim or declaration finding.

## Why the node is wrong (span t5)

t5 ("except that a driver of a passenger vehicle") maps to
`ru.aggregate=DEF-NRS-484A-160::passenger_vehicle`. The run's reading classifies that aggregate as
**included: (none)**, and every vehicle class as unresolved (ru.motor_vehicle, ru.bus, ru.taxicab, …).
`ru_aggregate` (Core/Vocab/Atoms.lean) is true only when the user carries an included class.
Here it is therefore never true:
- unknown for every road user carrying an unresolved class (any car), and
- false for everything else.

The passenger exception is the only way a halted car with no conflict and no directing device
complies, and it is a conjunction with this atom. So it is never true. The `permit` witness
("a passenger car … compliant") evaluates to unknown, and the `permits` case
`passenger_loading_stop` can never hold. The `branch_1` witness still comes out violated only
because the exception fails on the waiting vehicle, whatever the aggregate gives.

The plan or reading agent must change one of these:
- **Resolve the aggregate's reading.** DEF-NRS-484A-160::passenger_vehicle needs at least one
  included class (for example ru.motor_vehicle if the definition admits it, or classes the
  definition clearly names).
- **Re-map t5** to atoms that can decide it, such as a named class atom the run admits, or an
  observable reading of "passenger vehicle".
- **Re-plan the `permit` witness and the `passenger_loading_stop` case** if the class truly cannot be
  decided from a scene. That means accepting that the passenger exception is never decided: unknown
  for an at-rest car with a door open. Then t5 should go back to planning as a gap.

## How the rule is written (kept in the files for the repair session)

- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability:
  - `ru_subject s`;
  - ∃ curb_zone z: `rel_occupies s z ∧ st_curb_zone_kind z restricted_parking` (t3);
  - ¬(t4): a parking_restricted zone sign, or a parking_permitted regulatory sign, that governs a
    travel region s occupies and whose `prim_conditions_hold` for s.
- Obligation: `¬at_rest(s) ∨ avoidConflict ∨ directed ∨ passengerStop`.
  - `avoidConflict`: a traffic road user u ≠ s that is either
    - in s's path ahead with a surface gap ≤ p.queue_standstill_gap, or
    - closest-approaching s within p.conflict_horizon at a centre distance < p.conflict_clearance.
  - `directed`, any one of:
    - a police_officer giving the stop indication, governing a travel region s occupies;
    - `drv_position_halted_short_of_entrance_mark s c x` at a carrier c governed by a stop sign, or
      by a signal showing circular_red, red_arrow (any direction) or flashing_red;
    - a railway signal or gate governing a region s occupies, with lights flashing or the gate
      lowering or down.
  - `passengerStop`, all of:
    - the passenger_vehicle aggregate;
    - at rest;
    - the restricted_parking zone, bound again;
    - `sig_door_open s` (either side);
    - `sinceRise(at_rest) ≤ p.passenger_loading_stop_time`;
    - no vehicle v ≠ s with s in v's path ahead, a surface gap ≤ p.loading_zone_approach_reach,
      and the posted conditions holding for v.
- Case `passenger_loading_stop` (permits): shown = at_rest s, when = passengerStop.
  Purposes: `[.standingOrParking]`.
- Choices the node left open: I added no narrowings. "Either side" of the door is written as the
  side-less `sig_door_open s` (any door open), as the record says. "Red arrow of any direction" is
  written as four disjuncts.
- Not yet built: witnesses for the stop-sign and red-signal limbs of `directed`. The adequacy rule
  may ask for them once the node is repaired.

## Why I finished

The only failure is a node defect that no change to the rule or witnesses can fix. The planned
`permit` witness needs a member of an aggregate whose reading includes no class. The node needs
re-planning: the t5 aggregate reading or mapping, as described above.
