# drv.motion.heading_change_since_entry_into_kind — task result

**Final verdict: OK** (3 witnesses, 6 names, reads 3 atoms)

## Gate runs
1. On the harness skeletons, by mistake (uncounted): `UNUSED_CLAIM` (body was the placeholder).
2. On the skeletons again, also uncounted, also `UNUSED_CLAIM`. I meant to read a Core file and ran the gate instead.
3. After writing the body and the witnesses: **OK**. This was the only counted run.

## Body
`headingSince "u" (.param "step") (existsRegion kind r (rel_occupies u r))`

- ψ is "u overlaps some region of the given kind". It ranges over the union of those regions, so moving into an adjoining region of the kind while still overlapping one is not a rise, and therefore not a new entry.
- The literal formal `kind` is the quantifier's kind. It reads `st.centre_turn_lane`, `st.turn_lane` or `st.intersection` depending on the value given.
- Core's `headingSince` contract covers every clause of the record's contract:
  - the start is the latest definite rise of ψ, or the first observation where ψ holds from the start;
  - leaving the regions or halting does not end it;
  - the value is undefined if ψ never held;
  - it is unknown if an unknown ψ could hide the start, if an interval is longer than `step`, or if a yaw rate is missing.
- `step` is the declared formal, passed directly.

## Choices left open
None. No narrowing was declared.

Witness figures are my own:
- **Instance:** kind `centre_turn_lane`, step 1000 ms, bounds [45°, 180°].
- **Map:** the car's lane, two adjoining centre-turn-lane segments that share the edge x = 60 m, and an opposing lane. Occupancy is derived from the footprints.
- **Observations:** 1 s apart. The window is t = 7–8 s; before the entry the value is undefined.
- **holds:** the car enters at t = 2 s, changes segment at t = 4 s, then turns left at 45 °/s at t = 6 s and t = 7 s. The value is 90°.
- **fails:** the car enters, travels along the lane and drifts back without yawing. The value is 0°.
- **blind:** same as holds, but the yaw rate is absent after the entry and `kin.yaw_rate` is masked. The value is unknown.

## Why I finished
The gate returned OK.
