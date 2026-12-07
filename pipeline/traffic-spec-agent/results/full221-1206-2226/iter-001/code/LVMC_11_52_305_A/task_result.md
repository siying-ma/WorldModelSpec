# LVMC_11_52_305_A — task result

**Final verdict: OK** (gate run 2 of 6: "12 witnesses, 16 names, composes nothing").

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['standing_or_parking']`. The skeleton did not include the purpose. I added `purposes := [.standingOrParking]`.
2. `OK`.

After run 2 I edited only the rule's header comment, to record how each span is written. No formula changed.

## How the rule is written
- Class: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability is the conjunction of:
  - `ru_subject(s)`
  - the listed kind: commercial, recreational or trailer aggregate, or `ru_vehicle_combination`
  - the size: length (`kin_extent`) ≥ `Units.feet 24`, or `ru_unladen_mass` > `Units.pounds 8000`
  - on a street: some `highway` region that `s` occupies
  - both assumptions declared
  - not permitted by a sign: no `parking_permitted` regulatory sign governs a travel region `s` occupies with `prim_conditions_hold(d, s)`
  - not covered by subsection (B): it is not the case that `s` is commercial and either
    - it is at rest with a door open (either side) and `sinceRise(at_rest) ≤ p.commercial_loading_dwell_time`, or
    - the trace declares `fact.essential_work_nearby` for it.
- Obligation: `¬ drv_motion_standing(s, p.halt_speed_tolerance)`.
- Narrowings: none. The record left no open choice on a carried span.

## Witnesses
- **The eight planned witnesses**, all as the plan describes them.
- **branch_3** (violated): a 6 m commercial vehicle of 5000 kg. This is the unladen-mass limb.
- **branch_4** (violated): a 15 m vehicle combination. This is the combination limb.
- **branch_5** (not_applicable): the vehicle loads with its curb door open, within the dwell time.
- **branch_6** (compliant): the vehicle is at rest with its traffic-side door open for 1400 s, past the dwell time.

## Doubts (also in node_report.json)
- **s8 (recreational vehicle, trailer):** in this run's reading, neither aggregate includes any class. Every vehicle class is either left unresolved or excluded, so those two leaves can only be unknown or false, never true. A real RV or a standalone trailer that is not otherwise caught gets `unknown`. The gate accepted this.
- **s14 (dwell time):** the obligation is "not standing", and a vehicle at rest with a door open is not standing. So once the dwell time is exceeded, the verdict moves from not_applicable to compliant, never to violated. The dwell bound therefore never produces a violation. This is what the record's obligation says ("compliant where it is ... at rest with a door open"), but it may not be what the words intend.

## Why I finished
The gate returned OK with every planned witness passing, and I added branch witnesses for each limb of the alternatives. The two doubts above are about how the record maps the words, not about defects in the code, so I filed them as doubts rather than as a node defect.
