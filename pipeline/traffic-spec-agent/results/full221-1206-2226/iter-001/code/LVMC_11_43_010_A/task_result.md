# LVMC_11_43_010_A — task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK` — 5 witnesses, 4 names, composes nothing. Nothing changed after it.

## What I wrote
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (a3): `existsRegion roundabout r (rel_occupies s r)`.
- Obligation (a5): `forallRegion roundabout r (rel_occupies s r → ¬ drv_motion_circulates_clockwise_about(s, r; p.halt_speed_tolerance))`. This repeats the applicability's selection of the region, as the record's obligation says ("for every roundabout region r the subject's footprint overlaps").

## Choices the node left open
None. The record states the region selection, the quantifier, the concept and the parameter, so I added no narrowing of my own.

## Witnesses
The roundabout is a square of ±30 m around its reference point at the origin. The subject is a motor vehicle at (20, 0) moving at 5 m/s, which is 50× the 0.1 m/s tolerance:
- **forbid:** moves south, so it travels clockwise → violated.
- **permit:** moves north, so it travels counterclockwise → compliant.
- **idle:** on a lane at (100, 0), outside the roundabout (the roundabout is still built) → not applicable.
- **blind:** same as forbid, with `kin.velocity` masked → unknown.
- **branch_1:** moves west, straight at the reference point → compliant.

## Why I finished
The gate returned OK on the first run, and no doubt about the node's mapping remains.
