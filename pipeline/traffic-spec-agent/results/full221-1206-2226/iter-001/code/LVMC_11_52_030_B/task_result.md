# LVMC_11_52_030_B — task result

## Final verdict: WITNESS_FAIL (node wrong: ended the session)

## Gate runs
1. **BUILD_FAIL**: the witness helper was named `at`, which is a Lean keyword. I renamed it `clock`.
2. **WITNESS_FAIL**:
   - forbid: expected violated, got unknown `[aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]`
   - permit: expected compliant, got unknown (same reason)
   - blind: the unknown comes from the taxicab aggregate, not from the masked `sig.door_open`
   - purpose_standing_or_parking_halt: expected violated, got unknown (same reason). The purpose control fails as a result.

   I made no further edits. The failure is in the node and the reading together, not in the Lean code.

## The rule as written (it follows the record's obligation text exactly)
- class: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`
- applicability (s2–s4): some `curb_zone` z with `rel_occupies(s, z)` and `st_curb_zone_colour(z, yellow)`
- obligation:
  - `¬ drv_motion_standing(s, p.halt_speed_tolerance)`
  - ∨ [commercial_vehicle aggregate ∧ `drv_motion_at_rest` ∧ `sig_door_open(s)` ∧ C]
  - ∨ [taxicab aggregate ∧ `drv_motion_at_rest` ∧ C]
  - where C = every `zone_sign` d of kind parking_restricted that governs a `travel_region` r which s occupies has `prim_conditions_hold(d, s)`
- `purposes := [.standingOrParking]`. I declared no narrowings, because the record left no choice open.

## Why the node is wrong

### Span s7 (`ru.aggregate=DEF-LVMC-11-02-140::taxicab`) and the reading's classification of it
The run's reading lists no class as **included** in `DEF-LVMC-11-02-140::taxicab`. Every motor-vehicle class is listed as **unresolved**, `ru.taxicab` itself included. As a result:
- The atom can never be true. It is unknown for every motor vehicle, a private car (`ru.motor_vehicle`) included, and false only for a trailer.
- Under the meets_duty `or`, any vehicle that is standing and is not a commercial vehicle gets an *unknown* obligation, unless C is false. So no private car standing in a yellow zone can ever be found in violation. The planned `forbid`, `blind` and `purpose_standing_or_parking_halt` witnesses are unreachable.
- The taxicab limb can never be true, so the planned `permit` witness (a taxicab at rest, compliant) is also unreachable.

**What planning must change:** either the reading must admit an included class for the taxicab aggregate (for example, `ru.taxicab`, with licensing read as presumed from the class), or s7 must be re-mapped to an atom that can be decided. Otherwise the planned scenarios must change: they cannot expect violated for a non-taxicab, or compliant for a taxicab, while the aggregate is unresolvable.

### Span s5/s6: secondary, likely to show up as VACUOUS once the issue above is fixed
The record reads "parking" through `drv.motion.standing`, which already fails when the vehicle is at rest with a door open. The commercial-vehicle exception requires at rest ∧ door open, so wherever it holds, `¬standing` already holds. Wherever it is unknown, `¬standing` is also unknown.

So the s5/s6 limb (the commercial_vehicle aggregate, `sig_door_open`, and the posted-conditions clause inside it) can never change a verdict. The planned `branch_1` is compliant through `¬standing` alone. Planning should decide whether s1's open-door reading should be dropped for this rule, or whether the s5/s6 limb is subsumed and should be recorded that way.

## Why I finished
The gate's failures follow directly from the taxicab aggregate being unresolvable under this run's reading, and the node maps s7 to that aggregate. I can't repair this in Lean without departing from the node, for example by dropping the taxicab limb or by using `ru.taxicab`, which is not claimed. Under the procedure, a node that is wrong ends the session.
