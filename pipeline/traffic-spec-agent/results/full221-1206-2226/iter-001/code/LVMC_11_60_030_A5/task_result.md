# LVMC_11_60_030_A5 — task result

**Final verdict: OK** (10 witnesses, 11 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` — `blind` was unknown for `fact_missing:fact.route_terminus_at_region`, not only for the
   masked `rel.occupies`. Fix: the `blind` scenes declare the route-terminus fact false for the bus stop
   (10) and the lane (11), so only the occupancy decides the unknown.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-030::bus"`.
- Applicability: not `ru_aggregate s "DEF-LVMC-11-02-150::tour_bus"`; and a region `r` that `s` occupies
  which is a `curb_zone` of kind `bus_stop`, or a `curb_zone` or `travel_region` with
  `fact.route_terminus_at_region [s, r]`; and a `zone_sign` or `regulatory_sign` `d` that governs a
  `travel_region` `t` that `s` occupies, with a decided duration limit (`dev_zone_sign_duration_limit d ≥ 0`).
- Obligation: no such `r` and `d` (same selection repeated, rule 3c) with `standing s ∧ occupies s r` now and
  `sinceRise (standing s ∧ occupies s r) > limit d`. `drv_motion_standing` takes `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]` (from the node's `purposes`).

## Choices the node left open
- I read "a sign whose conditions state a duration limit" as the limit measure being decided (≥ 0 s).
- I wrote the region "(curb zone or travel region)" of the terminus fact as two region quantifiers, one per kind.
- I wrote the period stood as `Term.sinceRise` of "standing and occupying r", which is how kin.time is
  carried. The gate accepted this as using the `kin.time` claim.
- I added the witness `branch_4` (a passenger-loading curb zone declared a terminus, violated) so that the
  curb-zone limb of the terminus disjunct is exercised.

No narrowings were declared.

## Why I finished
The gate returned OK. `node_report.json` records one doubt for review.
