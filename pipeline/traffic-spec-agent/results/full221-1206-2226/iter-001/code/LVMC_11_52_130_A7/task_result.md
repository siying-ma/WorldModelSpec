# LVMC_11_52_130_A7 — task result

**Final verdict: OK** (28 witnesses; "reported, not judged: 14 witness(es) not decided with the run's
library as the rule-set members").

## Gate runs

1. Skeleton, uncounted: `DECLARATION_MISMATCH` (no purposes, no `requiredBy`). Expected before any edit.
2. `BUILD_FAIL`: I wrote `.atom name args` without the third `params` list. I added a helper
   `atm name args := .atom name args []` and fixed the set member's atom in the witness file.
3. `VACUOUS`: four leaves did no work in any witness:
   - the two "no stop line / no crosswalk marks the carrier" leaves;
   - the railway `lights flashing` leaf;
   - the railway `gate lowering/down` leaf.

   To fix this I added `branch_21`, where a stop line and a crosswalk mark only the inner lane's
   entrance, and the halt short of the intersection the curb lane enters counts. I changed `branch_13`
   to lights flashing with the gate up. I added `branch_22`, with the lights dark and the gate lowering.
4. `OK`.

## How the rule is written (no narrowings declared)

- **Class (a3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **a1:** `ru_subject s` is in the applicability.
- **p1:** `∃ e : driveway_or_alley_entrance`. The entrance's kind is driveway, private_road or property; alley is left out, and the private attribute is not read for the place. The subject is at that place when either:
  - the ground distance (`st_region_geometry_distance`) is at most `Units.feet 5`, or
  - the subject is abreast of `e` along a travel region `lc` it occupies (`prim_region_gap_along s e lc ≤ 0`), with the ground distance at most `p.curbside_frontage_reach`.
- **p2/p3:** inside the same quantifier over `e`, the formula is `¬(private e ∧ fact.private_way_owner_or_invitee [s, e] ∧ at_rest s)`, so the exception relieves only the entrance it names. Following element p2, "the parking" is read as the subject's halt (`drv.motion.at_rest`).
- **p4/p5:** `¬(ru_official_vehicle s ∧ ru_official_vehicle_kind s postal ∧ fact.on_official_business [s])`.
- **a4:** `¬∃ o` meeting all of:
  - `o ≠ s`;
  - `o` is in the subject's path ahead (`in_path_ahead s o`);
  - `rel_surface_gap s o ≤ p.queue_standstill_gap`;
  - `o` is in the traffic aggregate;
  - `o` occupies some highway region.
- **a5:** `¬ requiredBy .halt "s"`.
- **a6:** `¬` (i ∨ ii ∨ iii):
  - **(i)** A police officer indicating stop governs a travel region the subject occupies.
  - **(ii)** On a travel region `ls` the subject occupies, a stop sign governs `ls`, or a traffic signal governs it showing circular_red, flashing_red or a red arrow (any direction). In addition, the subject's body is within `p.stop_point_tolerance` of one of:
    - a stop line or crosswalk that marks `ls`'s entrance (`st_entrance_of`);
    - where no such mark exists, the intersection `ls` enters (`st_lane_enters`), with the subject not occupying that intersection.
  - **(iii)** A railway signal or gate governs a travel region the subject occupies, with lights flashing or the gate lowering or down, and the subject occupies no railway crossing.
- **Obligation (a2):** `¬(at_rest s ∨ standing s)`, both at `p.halt_speed_tolerance`.
- **Purposes:** `[.standingOrParking]`.

### Choices the node left open

- **"Not in it" (a6):** I applied it only to the intersection limb, as the record's sentence places it. A halt at a stop line is not additionally required to be outside the intersection.
- **"A red_arrow":** I read it as a red arrow of any direction (four spellings of one atom).
- **"Abreast":** I wrote it as gap-along `≤ 0`; the primitive is never negative.
- **Set member for a5:** every witness carries one small rule in `setMembers`, which requires a halt of a road user whose body overlaps a sidewalk. It holds only in `branch_14`.

## Gate observation

The gate reports that 14 witnesses are not decided when the run's actual library is used as the
`requiredBy` members. The a5 exception (`requiredBy`) is unknown wherever the library declares no
case requiring a halt, or a case that could hold is unknown. On real traces this rule's applicability
can therefore be unknown even where every other exception is decided false. This follows from the
record's a5 reading, so I recorded it as a doubt in `node_report.json`.

## Why I finished

The gate returned `OK`. Every span is written as the node maps it, and no narrowing was needed.
