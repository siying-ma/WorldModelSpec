# NRS_484B_307_7a_o2 — task result

**Final verdict: OK** (13 witnesses, 16 names, composes nothing).

## Gate runs
1. `WITNESS_FAIL`: in branch_5, crosswalk 31's `entranceOf` named lane 20, which is not in that scene
   (that scene replaces the lane with roadway 50). Fix: in branch_5's structures, crosswalk 31 now marks roadway 50.
2. `VACUOUS`: three leaves did nothing in any witness:
   - `st_lane_enters l x` in the lane guard (applicability, and the selection restated in the obligation);
   - `rel_occupies p x` (a pedestrian inside the intersection itself).

   Fix: in branch_5, s now straddles lane 21, which enters no intersection, while it approaches on the
   roadway segment. That makes the guard's entry test decisive. I also added branch_7 (violated), with the
   pedestrian inside the intersection and outside every crosswalk.
3. `OK`.

## How the rule is written
- **Class**: both admitted aggregates, traffic and vehicle, each written as `ru_aggregate`.
- **Applicability**: `existsRegion intersection x (since φ ψ)`, where:
  - ψ = s is on an approach carrier `c` under a flashing yellow arrow, ∧ (¬occupies(s,x) ∨ enters_region(s,x)).
  - φ = occupies(s,x) ∧ ¬enters_region(s,x).
  - "Under a flashing yellow arrow" means: s occupies `c`, `c` enters `x`, and a `traffic_signal` device
    governs `c` and shows `flashing_yellow_arrow(dir)` for one of the four directions.
  - Approach carriers are taken as `st.lane_enters` instructs: a lane, or a carrier of another
    travel-region kind only where no lane s occupies enters `x`.

  This single `since` covers both limbs of the record:
  - **Approach limb**: s is on the carrier and its footprint does not overlap `x`.
  - **Inside limb**: s is in `x` after entering from such a carrier at an observation where the arrow
    showed, and has stayed in `x` at every observation since.

  Putting ¬enters in φ stops the `since` from anchoring at an approach observation when the arrow no
  longer showed at the actual entry. Witness branch_6 exercises this.
- **Obligation**: for every intersection `x` the selection picks (the whole selection is restated, per
  rule 3c), and every pedestrian-aggregate road user `p ≠ s` that is either:
  - in `x`, or
  - in a crosswalk that `st_entrance_of` records as marking a travel-region carrier entering `x`,

  it is not the case that both of these hold:
  - a conflict: closest approach within the horizon, at a distance below the clearance;
  - s is not granting precedence, i.e. it is not at rest (`drv_motion_at_rest`, halt tolerance) and is not
    decelerating at least the conflict response deceleration (`kin_accel_longitudinal ≤ −decel`).
- **Purposes**: `[.deviceInstruction]`, as the node declares.
- **Narrowings**: none. The record dictated every reading.

## Choices left open
- **When "entered at an observation at which the head displayed the arrow" is read.** I read it at the
  observation where the footprint first overlaps `x` (`drv.position.enters_region`). At that observation,
  s must still occupy the approach carrier under the arrow. I recorded this as a doubt in
  `node_report.json`.
- **Witness geometry.** Every figure belongs to the witness file only. Each conflict scene breaks the
  3 m / 3 s bound by a wide margin (closest approach about 0.4 to 2.1 m), and each clean scene keeps
  closest approaches beyond 6 m or later than the horizon.

## Why I finished
The gate returned OK.
