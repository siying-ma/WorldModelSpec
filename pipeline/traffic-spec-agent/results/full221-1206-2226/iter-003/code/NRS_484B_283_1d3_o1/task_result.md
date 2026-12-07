# NRS_484B_283_1d3_o1: task result

## Final verdict
`UNANCHORED_VARIABLE`. The node is wrong: the applicability it records cannot be anchored to the subject without adding a condition the record doesn't state.

## Gate runs
1. `BUILD_FAIL`: the witness file used a bare `0` where it needed a `Q` (no `OfNat Q 0` instance). I changed it to `Q.zero`.
2. `UNANCHORED_VARIABLE`: in the applicability, neither the quantified device `h` nor the crosswalk `c` is tied to the binder `s`. The obligation passed the check, because `drv_position_enters_region(s, c)` ties `c` to `s`.

I stopped after run 2 because the remaining defect belongs to the record, not to the Lean.

## How the rule is written
- **Class of `s` (s8):** `ru_aggregate(s, "DEF-NRS-484A-165::pedestrian")`.
- **Applicability (s4 + s7):** `existsDevice pedestrian_signal h. existsRegion crosswalk c.` `dev_governs_crossing(h,c) ∧ dev_pedestrian_signal_state(h, dont_walk_flashing) ∧ ¬dev_pedestrian_signal_countdown(h)`.
- **Obligation (s9):** `forallDevice pedestrian_signal h. forallRegion crosswalk c.` (the same selection, written out again) `→ ¬drv_position_enters_region(s, c)`.
- **s12:** this is the record's residue (scope none), so the obligation has no extra disjunct for it.
- **Purposes:** `[.deviceInstruction]`, as the node declares.
- **Narrowings:** none.

## Witnesses
- **Geometry:**
  - A two-lane east–west highway with sidewalks on both sides.
  - Crosswalk `c` (region 10) spans the roadway at x 3..7 m.
  - Head `h` (device 100) has `governsCrossing = [10]`.
  - The pedestrian is track 1.
- **Planned witnesses:** forbid, permit, idle, blind, branch_1, branch_2 and the two purpose witnesses are built from their narratives.
- **no_effect witnesses:** these are still placeholders. Each one is `s` waiting on the sidewalk while `h` flashes. They were never reached because the gate stopped at the anchoring check.

## Why I finished: the node is wrong
**Spans s4/s7 (the applicability).** The record says:

> "s is a pedestrian, and at the observation some pedestrian signal head h directing crossing on a crosswalk c … shows dont_walk_flashing without its countdown attribute."

Neither `h` nor `c` is related to `s`. The gate rejects this as `UNANCHORED_VARIABLE`: as written, the rule applies to any pedestrian anywhere in the scene as soon as any head anywhere flashes.

None of the record's claimed atoms can anchor it faithfully:
- `rel_occupies(s, c)` (or entering `c`) in the applicability would make the planned `permit` witness (s waits on the sidewalk, not on `c`, expected compliant) not applicable.
- It would also change the trigger, which is a condition span and must not be narrowed.
- A tautological tie such as `occ ∨ ¬occ` would only evade the check. I did not write one.

**What the plan must change:** the applicability has to relate the crosswalk `c` (and through `dev_governs_crossing`, the head `h`) to the pedestrian `s` in a way that still covers a pedestrian waiting at the crossing. For example:
- `s` within some distance of `c` (`st.region_geometry_distance` with a reading parameter); or
- `s` occupying a sidewalk or waiting area that `c` connects to.

Either option has to be claimed, and justified by the words "in place" / "proceed to cross", with the matching witnesses planned. Alternatively, the plan could re-scope the applicability so the head/crosswalk selection lives only where an anchor exists (for example the obligation), as long as the `idle` / `branch_2` / `purpose_off` not-applicable verdicts stay reachable.
