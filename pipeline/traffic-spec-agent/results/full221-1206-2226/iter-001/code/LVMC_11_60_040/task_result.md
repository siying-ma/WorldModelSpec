# LVMC_11_60_040 — task result

## Final verdict

`WITNESS_FAIL` (1 gate run of 6). The node is wrong: no witness can be written for it as the run
classifies its subject aggregate. I ended the session to report it.

## Gate runs

1. `WITNESS_FAIL`. Every witness except `idle` came out unknown, for one reason:
   `aggregate_unresolved:DEF-LVMC-11-02-140::taxicab`. The `blind` witness was unknown for that
   reason, not for the masked `sig.door_open`. The purpose control failed because the `halt`
   witness was unknown rather than violated.

## What was written

Rule (`library/TrafficSpec/Rules/LVMC_11/LVMC_11_60_040.lean`), each span written as the node maps it:
- class of `s` (t1): `ru_aggregate s "DEF-LVMC-11-02-140::taxicab"`.
- applicability: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (t2, "such vehicle")
  ∧ `asm.within_city_limits` (t4) ∧ ∃ highway `h`, `rel_occupies s h` (t3/t4)
  ∧ ¬∃ curb_zone `z`, `rel_occupies s z` ∧ `st_curb_zone_kind z taxicab_stand` (t5/t6).
- obligation: `¬ drv_motion_standing s p.halt_speed_tolerance` (t2)
  ∨ (`drv_motion_at_rest s p.halt_speed_tolerance` ∧ `sig_door_open s`) (t7/t9, meets_duty, beside the duty).
- `purposes := [.standingOrParking]`. No narrowings of my own.
- Choice left open: the node did not say which formula carries the "such vehicle" aggregate. I put it
  in the applicability.

Witnesses: one city street (a highway, an eastbound lane, and a taxicab_stand curb zone beside the
lane). The taxicab, with classes `[.taxicab, .motorVehicle]`, is on the lane clear of the stand, or
inside the stand for `idle`. Speeds are 0 or 2–5 m/s against the 0.1 m/s tolerance.

## Why the node is wrong (t1, subject class)

The run's reading classifies `DEF-LVMC-11-02-140::taxicab` with **no included class**: every
road-user class is unresolved, `ru.taxicab` among them. Under Core's `aggregateMembership`
(`Core/Language/Semantics.lean`), a road user is a member only when it carries an included class,
so membership is never true. It is unknown (`aggregateUnresolved`) for any user that carries a
class, and false for a user that carries none. `aggregateOverrides` is empty in every judging
evaluation (`Core/Vocab/Primitives.lean`, `Ctx`). So on every trace the rule is either unknown or
not applicable. No `forbid`, `permit`, `branch_1` or purpose witness can be decided, and `blind`
cannot be unknown for its masked atom.

What planning must change (one of these):
- Map t1 to the class atom `ru.taxicab` instead of the aggregate. The `ru.aggregate` contract says
  it is "Not a stand-in for: a named road-user class for which the applicable definitions … permit
  its own class atom — that class's own atom". `ru.taxicab` is that class.
- Or keep the aggregate and have the reading classify `ru.taxicab` as **included** in
  `DEF-LVMC-11-02-140::taxicab`. The definition is "a motor vehicle which is properly licensed
  under State and local law to provide taxicab service for a charge or fee", and the `taxicab`
  class denotes that vehicle.

## A second point for planning (t7/t9; the gate did not reach it)

The meets-duty disjunct `at_rest ∧ door_open` is always absorbed by `¬standing`, because
`standing = at_rest ∧ ¬door_open`. That holds in three-valued logic too:
`¬A ∨ D ∨ (A ∧ D) = ¬A ∨ D`. So the `drv.motion.at_rest` leaf can never move a verdict, and once
the class is fixed the gate's adequacy check will likely return `VACUOUS` on it. The node's own
justification for t9 and its residue on t8 already say the exception and the duty agree. Planning
should either:
- drop the `drv.motion.at_rest` claim on t7 and record t7/t9 as already met by the definition of
  standing (no element of their own), or
- give the exception content that standing does not already carry.

## Why I finished

The failure comes from the node's t1 mapping combined with the run's classification of its
aggregate, not from the formulas or the scenes. No change within my two files can make a member of
`DEF-LVMC-11-02-140::taxicab` decidable. Writing the class with `ru_taxicab` would use an unclaimed
atom and change the node's mapping, which is not mine to do. The next five gate runs would all
return the same verdict, so I stopped and reported the defect.
