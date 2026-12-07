# LVMC_11_30_040 — task result

**Final verdict: OK** (13 witnesses, composes nothing)

## Gate runs
1. `OK` on the first run. Nothing changed after it.

(Before that I tried one shell command that was not the gate command. The hook refused it, so it did not run and did not use a gate run.)

## How the rule is written
- **Class (b1):** `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- **Applicability:** `∃ crosswalk c. rel_occupies s c` ∧ `¬ drv_motion_at_rest s [p.halt_speed_tolerance]` ("shall move").
- **Obligation:** `∀ crosswalk c. rel_occupies s c → (rightHalf ∨ impracticable)`, where:
  - **rightHalf (b3):** `(px − cx)(−hy) + (py − cy)(hx) ≤ 0`. It uses `kin_position` x/y of s, `st_region_geometry` x/y of c (the reference point) and `kin_heading` x/y of s.
  - **impracticable (b2):** one of two conditions:
    - Another road user o (`¬ same s o`) with `rel_bearing s o "right"` (the lateral component is negative) and `rel_surface_gap s o < p.pedestrian_passing_clearance`.
    - An obstruction r with `prim_region_lateral_offset s r < 0` and `st_region_geometry_distance s r < p.pedestrian_passing_clearance`.
- The obligation selects each crosswalk again, exactly as the applicability does (`rel_occupies s c`), so every crosswalk s occupies is checked.

## Choices left open
- I used the Boolean atom `rel_bearing … "right"` for "rel.bearing lateral component negative". Core defines that atom as lateral < 0, so it says the same thing.
- Nothing else needed choosing beyond the record's own narrowings, so `narrowings = []`.

## Witnesses
These are the planned witnesses plus extra branches, so that every leaf changes the verdict in at least one witness:
- **Planned:**
  - `forbid` (violated)
  - `permit` (compliant)
  - `idle` (not applicable)
  - `blind` (unknown: heading, bearing and surface gap masked)
  - `branch_1` (compliant: a pedestrian close on the right)
- **Extra branches:**
  - `branch_2`: compliant — an obstruction close on the right.
  - `branch_3`: violated — a pedestrian on the right, beyond the clearance.
  - `branch_4`: violated — a pedestrian close on the left.
  - `branch_5`: violated — an obstruction on the right, beyond the clearance.
  - `branch_6`: violated — an obstruction close on the left.
  - `branch_7`: not applicable — s at rest.
  - `branch_8`: compliant — a second crosswalk that s does not occupy.
  - `branch_9`: not applicable — the road user is a motor vehicle.

## Why I finished
The gate returned `OK` on the first run. I have no doubts left about the node, so I did not write `node_report.json`.
