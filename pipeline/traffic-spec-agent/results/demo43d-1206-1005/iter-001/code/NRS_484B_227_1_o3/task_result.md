# NRS_484B_227_1_o3 — task result

**Final verdict: OK** (8 witnesses, 13 names, composes nothing). Gate runs used: 4 of 6.

## Gate runs
1. `BUILD_FAIL`: the witness passed a bare `0` as a `Q` to `Build.pad`, and `Q` has no numeric literal instance. Changed it to `Units.seconds 0`.
2. `WITNESS_FAIL`: the adapter refuses a scene where the heading stays the same but the yaw rate is non-zero. The yaw rate at a scene is held over the interval before it. Rewrote every pose list so that the yaw rate at each scene equals the heading change over the preceding second. Each turn now ends on a scene with yaw rate 0, so padding repeats a consistent scene.
3. `VACUOUS`: the intersection leaves (`st_on_way i h`, `rel_occupies x i`) did not change any verdict. In `branch_4` the last scene's footprint touched the intersection edge at x = 70, so the window ahead also covered it. Moved that scene to x = 73. Also rebuilt `branch_2` so that the 60° turn begins just before the intersection, which only the window ahead covers.
4. `OK`.

## How the rule is written
- **Class:** `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a2):** some highway `h` that x overlaps (`rel_occupies`), with a median_or_divider on `h` and two roadways on `h` (`st_on_way`) that are not the same region (`.not (.same r1 r2)`).
- **Obligation:** for every highway `h`, the applicability's whole selection of `h` (repeated here under rule 3c) implies (no turn ∨ exception). This follows the a6 `meets_duty` exception.
  - **No left turn:** no roadway `r` on `h` that x overlaps satisfies all of:
    - `yawing_left(x; p.yaw_rate_resolution)`;
    - `heading_across_carrier(x, r) > 0`, compared with a zero of unit `.ratio`;
    - `heading_against_carrier(x, r; −p.turn_heading_cos)`.
  - **No U-turn:** not `turning_to_reverse(x; p.yaw_rate_resolution, p.reversal_heading_cos, p.reversal_turn_window)`.
  - **Exception:** x overlaps an intersection on `h`, or a median_or_divider on `h` with `st_median_or_divider_opening`. It must do so at some observation within `p.turn_place_window` behind (`onceWithin .time`) or ahead (`within .time`).
- **Choices left open:** none beyond the record, so no narrowings were declared. The only extra definition is the zero of unit `.ratio` that the across-component is compared with.

## Witnesses
- **`forbid`:** a 20°/s left turn on R1, away from any opening.
- **`permit`:** a U-turn through the opening M2. At 2 s only the window ahead exempts it; at 3 s x overlaps M2.
- **`idle`:** one roadway, no median.
- **`blind`:** `kin.yaw_rate` masked.
- **`branch_1`:** a U-turn on a wide R1. At 2 s the heading is 30° off, so no left turn; only `turning_to_reverse` decides.
- **`branch_2`:** a left turn at an intersection, covered by the window ahead.
- **`branch_3`:** a 10° lane change, so `heading_against` is false.
- **`branch_4`:** added by me. A U-turn on R1 just after crossing an intersection, covered only by the window behind.

## Doubt (also in node_report.json)
- **a5:** `turning_to_reverse` only recognises pointing against a lane or roadway that x overlaps. A U-turn across a median opening onto the opposite roadway ends pointing *along* R2, so the U-turn limb never holds for it. Only the left-turn limb catches it, and only while x is still on R1. The record's own a5 narrowing partly acknowledges this; it says the sibling o2 judges the part of the turn over the median.

## Why I finished
The gate returned `OK`.
