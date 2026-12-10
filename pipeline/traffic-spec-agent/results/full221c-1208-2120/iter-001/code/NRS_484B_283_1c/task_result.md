# NRS_484B_283_1c — task result

**Final verdict: OK** (gate run 3 of 6): 24 witnesses; all ten no_effect entries checked on their complied/broken pairs.

## Gate runs
1. **BUILD_FAIL**: the witness used string region and device ids. `RegionId` and `DeviceId` are `Nat`, so they became numeric ids held in named defs.
2. **WITNESS_FAIL**: every `no_effect_*_complied` witness failed. In those scenes the composed rule was never engaged. The gate needs the composed rule to apply at some observation and to be complied with (never violated or unknown) at every one. Each complied scene was rebuilt so the rule is engaged and met:
   - **287(1)(a)/(b):** a pedestrian stands at rest on the roadway mid-block (for (b), under an overpass region).
   - **287(1)(c):** the crossing pedestrian is in a lane between two intersections under flashing-yellow signals, inside the marked crosswalk.
   - **287(1)(d):** the unmarked crosswalk lies inside an intersection with an approach lane entering it, and the pedestrian walks across that lane.
   - **287(1)(e):** a pedestrian walks diagonally inside a marked crosswalk at a far intersection, with a pedestrian signal showing WALK.
   - **290 (o1–o3):** a blind pedestrian stands on the highway ahead of s, 21.5 m to the side of its path.
   - **350(1)(a)/(b):** s waits at rest under a school crossing guard's STOP on a guarded segment of its own highway stretch. The guard then shows proceed, s leaves, and it later passes v while a pedestrian is on the crosswalk.

   The crossing pedestrian was also slowed to 0.25 m/s, from y = −5.5, so it stays in the lane and clear of s.

   The broken witnesses already passed on run 2.
3. **OK**.

## How the rule is written
- **Class (s1):** `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** there is a road user `v` with all of the following:
  - it is in the vehicle aggregate and is not `s`;
  - it is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance);
  - some region `k` of kind `crosswalk` (marked or unmarked) is within p.stop_point_tolerance of it (`st_region_geometry_distance v k`);
  - `s` draws ahead of it (`drv_interaction_draws_ahead_from_behind s v`);
  - `s` approached it from the rear: `since (¬whollyBehind s v) (whollyBehind s v ∧ rel_same_direction s v)`. That means the headings were aligned at the latest observation at which `s` lay wholly behind `v`.
- **Obligation:** for every `v` and every crosswalk `k`, re-bound with the same selection (class, not `s`, at rest, within the tolerance of `k`, approached from the rear), the formula is `¬drawsAhead ∨ noPedestrianSinceBehind`. The `meets_duty` exception sits beside the duty.
  - `noPedestrianSinceBehind` is `since (¬ped ∧ ¬whollyBehind) (whollyBehind ∧ ¬ped)`.
  - `ped` means some road user of `DEF-NRS-484A-165::pedestrian` overlaps `k` (`rel_occupies`).
  - So no pedestrian may be on the crosswalk at any observation from the latest one at which `s` lay wholly behind `v` up to this one.

## Choices the node left open
- I used `since` for "at the latest observation at which s lay wholly behind v". The record states that bound and this is its exact past-time form; no window parameter was added.
- In the obligation, "drawing ahead" is the duty's own leaf (`¬drawsAhead`), not part of the re-bound selection. This is logically equivalent to putting it in the selection, and it states the duty "shall not overtake" explicitly.
- No narrowing was declared, and no record narrowing was restated.

## Why I finished
The gate returned OK. I hold no doubt about the node's mapping, so I wrote no `node_report.json`.
