# NRS_484B_450_1n — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `BUILD_FAIL`: the witness file wrote speeds as the numeral `0`, and `Q` has no `OfNat` instance. I added `still := Q.zero`, used it for every speed of 0, and wrote `Int.ofNat k` where a scene index feeds `cm`.
2. `OK`: 17 witnesses, 27 names, composes nothing. The gate also printed this note, which it reports without judging: "4 witness(es) not decided with the run's library as the rule-set members".

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - `ru_subject s`.
  - Some `driveway_or_alley_entrance` region `e` whose kind is driveway, private_road or property, with `st_region_geometry_distance s e ≤ 5 ft`, written as `Units.feet 5`.
  - The s12/s13 exception, negated: `ru_official_vehicle s ∧ ru_official_vehicle_kind s postal ∧ fact.on_official_business [s]`.
- **Obligation:** `¬(at_rest ∨ standing)`, unless one of these holds:
  - **s4 (conflict):** some road user `o ≠ s` of `DEF-NRS-484A-285::traffic` meets one of two tests:
    - `prim_closest_approach_within(s,o,horizon)` holds and the closest-approach distance is below `p.conflict_clearance`;
    - `drv_interaction_in_path_ahead(s,o)` holds and `rel_surface_gap(s,o) ≤ p.queue_standstill_gap`.
  - **s5 (law):** `requiredBy .halt "s"`.
  - **s6 (police):** a `human_direction` device with role police_officer and indication stop governs a travel region that s occupies.
  - **s7 (devices):** either of these:
    - For some travel region `c` and intersection `x`, `drv_position_halted_short_of_entrance_mark(s,c,x)` holds, and `c` is governed by a stop sign or by a traffic signal showing circular_red, red_arrow (any direction), flashing_red or circular_yellow.
    - A railway signal or gate whose lights are flashing, or whose gate is lowering or down, governs a travel region that s occupies.
- **Purposes:** `[.standingOrParking]`, taken from the node's `purposes`. I added this because the skeleton did not list it.

## Choices the node left open
- **The `ru_official_vehicle` class atom in the s12 exception.** The `ru_official_vehicle_kind` attribute is unobserved (so unknown) on any road user without an official class. Without the class atom, every non-postal car would make the applicability unknown. The atom is s12's claimed `ru.official_vehicle`, so it denotes nothing beyond what the element states.
- **`drv.motion.standing` joined to `drv.motion.at_rest` by `or`.** Standing is a kind of halt, so the result reads the same as "at rest", which is how the record's obligation puts it.
- **The carrier `c` in s7** is quantified over `travel_region`, the kind s7's element claims.
- **Set members in the witnesses:** the s5 `requiredBy` ranges over one small rule, `MEMBER_halt_for_flagger`. It requires a halt where a flagger directing stop governs a travel region the road user occupies.
- **No narrowings declared.**

## Witnesses
These are the planned ones plus:
- `branch_4`: s is queued 2 m behind a car standing directly ahead.
- `branch_5`: a flagger directs stop, so the set member requires a halt.
- `branch_6`: a police officer directs stop.
- `branch_7`: a stop sign governs s's approach and s waits at the stop line.
- `branch_8`: a signal shows circular red over the same approach.
- `branch_9`: railway lights flashing.
- `branch_10`: railway gate down.
- `branch_11`: the entrance is of kind alley, so the rule does not apply.

## Why I finished
The gate returned OK.
