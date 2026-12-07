# LVMC_11_12_070_A_o2 — task result

**Final verdict: OK** (7 witnesses, 12 names, composes nothing)

## Gate runs
1. **VACUOUS** — the `rel_occupies s x` leaf (the φ of `since (occupies s x) (occupies s c)`) in both
   applicability and obligation did no work: in every witness s's body overlapped both cS and x at the
   entry observation, so the `since` was decided by ψ at that observation alone. Fix (witness only):
   s now moves 7 m per step (y = -15, -8, -1), so at t = 1 s it is on cS only and at t = 2 s inside x
   only. The entry then depends on s occupying x since it occupied cS.
2. **OK**.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s3): there is an intersection x that s enters here (`drv_position_enters_region s x`),
  and a travel region c with `since (rel_occupies s x) (rel_occupies s c)`, `st_lane_enters c x` and
  `drv_road_yield_controlled_carrier c`. There is also a highway h with `drv_road_priority_way_at x h`.
- Obligation (s5–s8): following rule 3c, x is selected again in full. For every such x and every
  highway h that is the priority way at x, there is no road user v that is not s, is in the vehicle
  aggregate, and meets either:
  - (a) (s6): v occupies x, and `since (rel_occupies v x) (∃ travel_region c2: rel_occupies v c2 ∧ st_on_way c2 h ∧ st_lane_enters c2 x)`; or
  - (b) (s7+s8): there is a travel region c2 such that v occupies c2, `st_on_way c2 h`,
    `st_lane_enters c2 x`, v does not occupy x, and
    `st_region_geometry_distance v x ≤ kin_speed v × p.yield_critical_gap`. This is written as a
    product, not a ratio.
- Choices the node left open:
  - In (a) I wrote `rel_occupies v x` as a separate conjunct beside the `since`. The record says
    "occupies x and has occupied it continuously since…", and the conjunct makes that explicit
    whatever reading of `since` the evaluator uses (ψ at the present observation).
  - I used no narrowings of my own: the record's readings (entry-time yield, observable device
    reading) are carried as mapped.

## Witnesses
One fixed map:
- Intersection x, on the main highway (hMain) and the side highway (hSide).
- Main-street approach lane cM: no device.
- Side-street approach lanes cS and cS2: governed by a stop sign.

Scenarios:
- **forbid:** v is 23 m from x at 15 m/s, against a bound of 75 m.
- **permit:** v is 173 m from x.
- **idle:** s stands on cS.
- **blind:** v is 53 m from x with `kin.speed` masked.
- **branch_1:** v crosses x after coming from cM.
- **branch_2:** s is alone.
- **branch_3:** v is close on cS2, which is on hSide, not the through highway.

## Why I finished
The gate returned OK, and no doubt is left open about the mapping, so I wrote no `node_report.json`.
