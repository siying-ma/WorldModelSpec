# NRS_484B_267_2d — task result

## Final verdict: OK

The gate returned `OK` with 11 witnesses and 16 names. The rule composes no other rule.

## Gate runs
1. Skeleton files, before any edit. Result: `UNUSED_CLAIM`. This run was not counted against the budget because the files were identical to the skeletons. I then wrote the rule and the witnesses.
2. Result: `OK`. Nothing changed after this run.

## How the rule is written
- **Class of s:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** some road user `e`, other than `s`, is selected, and `s` is not being directed by an officer. A selected `e`:
  - is in `ru_aggregate DEF-NRS-484A-020::authorized_emergency_vehicle`, or is `ru_official_vehicle` with kind `regulatory_agency`;
  - shows a `sig_warning_lamp` that is red, flashing and facing front;
  - is being approached by `s`: `prim_closest_approach_within` (horizon `p.siren_warning_horizon`) holds, and `prim_closest_approach_distance` is below `p.siren_warning_clearance`;
  - is not `drv_motion_at_rest` (`p.halt_speed_tolerance`);
  - and `rel_same_direction s e` holds (`p.following_heading_tolerance`).
- **The t8 exception (kind `lifts_duty`)** is placed in the applicability, negated: `existsDevice human_direction d` with role `police_officer`, any indication, and `dev_governs d r` for some `travel_region` `r` that `s` occupies (`rel_occupies s r`).
- **Obligation:** for every `e` meeting the same selection, written out again in full, both of these hold:
  - not (`s` not at rest and `rel_longitudinal_overlap s e > 0`);
  - not `drv_interaction_passes_from_behind s e` (`p.following_heading_tolerance`).

## Choices the node left open
- **"Any indication"** is written as a disjunction over the `HumanIndication` spellings: stop, proceed, slow, and turn(left / right / straight / u_turn).
- **The t8 exception** speaks of `s`, not of the selected `e`, so it stays in the applicability only (rule 6 / 3c).
- **No narrowings of my own:** I made no reading beyond the record's.

## Witnesses
The node planned seven scenarios: forbid, permit, idle, blind and branch_1 to branch_3. I added four more so that every leaf is exercised:
- **branch_4** (not applicable): a police officer directing traffic governs the lane `s` is in.
- **branch_5** (violated): `e` is a regulatory-agency official vehicle rather than an emergency vehicle.
- **branch_6** (compliant): `s` is at rest while their bodies overlap.
- **branch_7** (not applicable): the closest approach lies beyond the clearance.

branch_2 uses two observations 2 s apart, so that `e` is still closing on `s` at the observation where `s` is wholly ahead.

## Why I finished
The gate returned `OK`. I left one doubt about how the t8 exception reads, recorded in `node_report.json`.
