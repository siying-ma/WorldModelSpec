# LVMC_11_40_140_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 6 witnesses, 8 names, composes nothing`).

## Gate runs
1. `OK`: this was the first run, so nothing was changed afterwards.

## Rule as written
- **Class (s1):** an `or` of `ru_aggregate s` over the three admitted ids: `DEF-NRS-484A-025::bicycle`, `DEF-LVMC-11-02-082::electric_bicycle` and `DEF-LVMC-11-02-083::electric_scooter`.
- **Applicability (s2, s3, s5):** `asm.in_business_or_residence_district` ∧ there is some `sidewalk` region w such that:
  - `drv_position_enters_region s w`, and
  - there is some `driveway_or_alley_entrance` region e such that `rel_occupies s e` ∨ `drv_position_leaves_region s e`.
- **Obligation (s4, with s5's 'immediately prior'):** for every `sidewalk` w selected as above (I repeated the whole selection, per rule 3c): `onceWithin .path p.stop_point_tolerance s (drv_motion_at_rest s [p.halt_speed_tolerance] ∧ ¬ rel_occupies s w)`.

## Choices the node left open
- **Entrance kinds:** I did not single out any entrance kind (driveway, private road, alley or property). The record says "of any kind".
- **Region relations:** I added nothing beyond what the record states. In particular, I did not require any relation between the sidewalk w and the entrance e, because the record states none.
- **Narrowings:** none.

## Witnesses
- **Layout:** a sidewalk strip at y ∈ [0, 3] m, with an entrance at y ∈ [3, 8] m. In `branch_2` the entrance is set back to [4, 8] m.
- **Rider:** 2 m long, riding at 2 m/s with one observation per second. The 5 m path window separates the two halt cases:
  - `permit` halts 2 m of path before the entry, so the halt counts.
  - `branch_1` halts 10 m of path before the entry, so it does not count.
- **Branch coverage:**
  - `branch_2` engages the duty through `leaves_region`: at the entry the rider has left the entrance but no longer occupies it.
  - `forbid` engages it through `rel_occupies`.
  - `idle` enters the sidewalk 18 m from the only entrance.
  - `blind` masks `kin.speed`.

## Why I finished
The gate returned OK on the first run. I have no doubt about the node's mapping left open, so I wrote no `node_report.json`.
