# NRS_484B_267_2b — task result

**Final verdict: OK** (9 witnesses, 16 names, composes nothing).

## Gate runs
1. **OK**: this was the first run. I changed nothing after it.

## How the rule is written
- **Class of `s` (t7):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`. The word "other" is written as `not (same s e)`.
- **Applicability:** some `e` satisfies `selectsE`, and no officer directs `s`.
  - `selectsE` requires all of the following:
    - `e` is not `s`;
    - `e` is an authorized emergency vehicle (by the aggregate), or `ru_official_vehicle` with kind `regulatory_agency` (t2/d1);
    - `e` shows a lit `sig_warning_lamp` that is red, flashing and facing front (t5, borrowing t6);
    - `e` is moving, meaning not `drv_motion_at_rest` (t3/d2), **or** `e` is preparing to move, meaning `rel_visible s e` and either a hand signal other than `no_signal` (d3) or a turn indicator showing left or right (d1);
    - `s` is approaching `e`: `prim_closest_approach_within` holds with `p.siren_warning_horizon`, and the closest-approach distance is below `p.siren_warning_clearance` (t1).
  - The t8 exception (`lifts_duty`) is negated. It holds where some `human_direction` device with role `police_officer`, giving any indication, governs a `travel_region` that `s` occupies (`rel_occupies`).
- **Obligation (b0/b1, the surrogate):** where `s` is not at rest, for every `e` that `selectsE` picks, it is not the case that `e` comes within `p.conflict_horizon` and the closest-approach distance is below `p.conflict_clearance`. The obligation repeats the whole selection of `e` ("for every such e"). The officer exception stays only in the applicability, because it is about `s`, not about `e`.
- **t4:** carried as a residue, as the record gives it.

## Choices the node left open
- **"Any indication" (t8):** I wrote this as an `or` over every `HumanIndication` spelling: stop, proceed, slow, and turn(left / right / straight / u_turn). An officer whose indication is not observed therefore leaves the exception unknown rather than lifting the duty. This matches the record's wording, "giving any indication", so I declared no narrowing.
- There are no other readings and no narrowings.

## Witnesses
The five planned witnesses: forbid, permit, idle, blind (with `sig.warning_lamp` masked), and branch_1 (an officer directs `proceed`).

I added four branch witnesses so that every leaf is tested:
- **branch_2 (violated):** the vehicle is an official vehicle of a regulatory agency.
- **branch_3 (violated):** the ambulance stands still, is visible from `s`, and its driver gives a hand signal.
- **branch_4 (violated):** the ambulance stands still, is visible from `s`, and its left turn indicator is on.
- **branch_5 (compliant):** `s` stands still while the ambulance comes towards it.

## Why I finished
The gate returned OK on the first run, and I have no open doubt about how the record's mapping is written, so I wrote no `node_report.json`.
