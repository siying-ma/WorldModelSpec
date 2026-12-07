# LVMC_11_30_070_A — task result

**Final verdict: WITNESS_FAIL** (`blind`). The cause is a defect in the concept
`drv.control.stop_go_signal_operating`, reported in `dependency_defect.json`.

## Gate runs (4 of 6 used)

1. **WITNESS_FAIL**: `blind` was unknown for `absent_atom:st_lane_enters`, not for the masked
   `dev.governs`. The first scene had a single two-way roadway with no entry record.
   Change: I renumbered the regions and listed the lanes first, to test whether region order mattered.
2. **WITNESS_FAIL**: same message, so region order does not matter. (`Core/Foundations/Unknown.lean`
   concatenates the reasons of all unknown operands.)
   Change: I replaced the two-way roadway with two one-way roadways (a divided way), each recorded as the
   approach segment into the intersection ahead of it. I also gave each intersection an
   `enters_intersection: null` record.
3. **WITNESS_FAIL**: TraceLint refuses `lane.enters_intersection` on an intersection ("only a lane, a
   roadway, a shoulder or a bicycle lane or path … enters an intersection as an approach").
   Change: I removed the intersections' entry record and kept the one-way roadways.
4. **WITNESS_FAIL**: `blind` is still unknown for `absent_atom:st_lane_enters`.

Every carrier in the `blind` scene (lanes 3 and 4, one-way roadways 7 and 8) now records its entry. The
only regions left without one are the highway, which is not a travel region, and the two intersections.
It follows that the concept tests "governs a carrier that enters r" on every travel region, intersections
included, and reads `st_lane_enters(c, r)` with `c` an intersection. An adapter can never record that
reading. Once `dev.governs` is masked, the `c = intersection` disjunct is unknown on both atoms. So
`st_lane_enters` is always among the reasons, in any scene that has an intersection, and this rule's
applicability needs two intersections. No witness geometry can isolate `dev.governs`.

The same reading is a contract violation without any masking. Take a head that governs only an
intersection x2 (governance observed). For a different intersection x1 that no head is associated
with, the contract says the concept **fails**: "a head associated only with another region of the scene"
is not denoted, and every carrier's entry and entrance mark is observed. The concept instead reads
`governs(d, x2)` true and `st_lane_enters(x2, x1)` absent, so it returns unknown.
`dependency_defect.json` carries that scene, with kind `undecided` and contract verdict `fails`. What
the concept must change: read "a carrier that enters r" only on regions that can be carriers (a lane or
a kind refining it, a roadway, one-way roadway, shoulder, or bicycle lane or path). Alternatively,
decide `st_lane_enters` as false where `c` is known to be an intersection.

I did not inspect the concept body; I can only read Core. The diagnosis rests on the gate's reason
list together with the elimination above.

## The rule as written (`Rules/LVMC_11/LVMC_11_30_070_A.lean`)

- **Class (d3):** `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- **Applicability (d1, d2, d4), as the record's applicability states it:**
  - s occupies no intersection.
  - s occupies some lane l, which lies on a highway h (`st_on_way l h`).
  - There are intersections x1 and x2 on h, with `prim_region_offset_along(s, x1, l) > 0` and
    `prim_region_offset_along(s, x2, l) < 0`.
  - No intersection x3 on h has an offset along l strictly between those of x2 and x1.
  - `drv_control_stop_go_signal_operating` holds at x1 and at x2.
  - s is crossing: it occupies some roadway, and for every lane c it occupies,
    `drv_motion_moves_along_carrier(s, c; p.halt_speed_tolerance, p.pedestrian_along_way_tolerance)`
    is false.
- **Obligation (d5, meets_duty):** s occupies some crosswalk. This is the record's obligation. The
  crossing that d4 forbids is already in the applicability, so the crosswalk is the only way to meet
  the duty.
- **No narrowings declared:** every choice follows the record's applicability and obligation text.

## Witnesses (`TrafficSpecWitness/LVMC_11/LVMC_11_30_070_A.lean`)

- **Base scene:**
  - Way h runs x -100..100 and holds two signalled intersections, x1 (40..60) and x2 (-60..-40).
  - Lanes 3 (eastbound, entering x1) and 4 (westbound, entering x2) run x -40..40, with one-way
    roadways 7 and 8 under them.
  - Heads 1 and 2 govern lanes 3 and 4. Both are uncovered, operative, direct no crosswalk, and show
    circular_green.
  - The pedestrian walks north at 1.4 m/s across lane 3 at x = 0, so its velocity's component along
    the lane is 0, against the 0.87 cosine.
- **Scenarios:**
  - `permit` adds a marked crosswalk under the pedestrian.
  - `idle` sets head 2 to flashing_red.
  - `blind` is the forbid scene with `dev.governs` masked.
  - `branch_1` has the pedestrian walking east along lane 3.
  - `branch_2` (added) puts an unsignalled intersection x3 at 15..25 between x1 and x2. It exercises
    the "adjacent" leaf, and the expected verdict is not applicable.
- On run 4 only `blind` failed; forbid, permit, idle, branch_1 and branch_2 met their expected verdicts.

## Why I finished

The `blind` witness the node plans cannot be met while the called concept reads `st_lane_enters` on
intersections. This is a concept defect, not a fault in the rule or the witness, so I filed it as
`dependency_defect.json` and stopped with 2 gate runs unused. Further runs could not change the outcome.
