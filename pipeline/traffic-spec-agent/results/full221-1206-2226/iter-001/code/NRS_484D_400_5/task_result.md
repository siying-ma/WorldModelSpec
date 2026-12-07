# NRS_484D_400_5 — task result

**Final verdict: OK** (6 witnesses, 3 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL`: no witness exercised the `outside` control of the two permits cases
   (`siren_on_call_or_pursuit`, `warning_lamps_without_siren`). The aggregate was the binder's
   class and the applicability was `.tt`, so no scene could hold the class and fail the
   applicability. Change: the binder class became `.tt` and the applicability became
   `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"`. This matches the
   record's `applicability` text, and the `idle` car (`motor_vehicle` only) is now outside the
   applicability.
2. `OK`.
3. `OK`, re-run after editing only the header comment.

(One shell call that was not the gate command was refused by the hook before it ran. It did not reach the gate.)

## The rule
- Obligation (g4–g7, meets_duty): `¬sig_siren s ∨ fact.emergency_call_response(s) ∨ fact.pursuit_of_violator(s)`.
  When the siren sounds and neither fact is declared, the verdict is unknown, as the record states.
- Case `siren_on_call_or_pursuit` (permits): `when` = either fact, `shown` = `sig_siren s`.
- Case `warning_lamps_without_siren` (permits): `when` = `.tt`, `shown` = a lit warning lamp ∧ ¬siren.
- g3 and g8 are the node's residues.

## Choices the node left open
- **Any warning lamp.** `sig_warning_lamp` needs at least a colour argument. "Warning lamps" names no colour, so I wrote it as the disjunction over the four colours the atom admits (red, blue, amber, white). Together they mean "a lamp of any colour is lit", so I declared no narrowing.
- **Where the aggregate sits.** The aggregate atom is in the applicability, not the binder class (see run 1). That is what let the permits-case `outside` controls be exercised. The record's subject `class_elements` lists the aggregate, and I kept the binder's declaration. I've noted this as a doubt in `node_report.json`.

## Witnesses
One emergency vehicle (or, for `idle`, a motor vehicle), track 1, drives east at 10 m/s for three instants.
- `forbid`: siren sounding, both facts false.
- `permit`: siren sounding, emergency call true.
- `idle`: a non-member car with its siren sounding.
- `blind`: `sig.siren` masked, both facts false.
- `branch_1`: siren sounding, pursuit true and emergency call false.
- `branch_2`: red flashing lamp lit, siren silent, both facts false.

## Why I finished
The gate returned OK. One doubt about where the class atom sits is open and is recorded in `node_report.json`.
