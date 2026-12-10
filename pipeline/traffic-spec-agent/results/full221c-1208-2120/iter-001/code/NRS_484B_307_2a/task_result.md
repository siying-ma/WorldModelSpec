# NRS_484B_307_2a — task result

## Final verdict: OK (7 witnesses, 15 names, composes nothing)

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (not counted: files identical to the skeletons).
2. Rule and witnesses written → `OK`. No change after it.

## How the rule is written
- **s1/s2 (class):** `ru_aggregate s DEF-NRS-484A-285::traffic ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **t1:** `greenAlone h` — `dev_traffic_signal_shows h circular_green` and none of the other
  dev.traffic_signal states (every circular, flashing, dark/unknown and arrow spelling in every direction).
- **c1/p1:** `faces x c h` = `since (occupies s x) (carrierGreen ∧ (enters_region s x ∨ ¬occupies s x))`,
  where `carrierGreen` is: c not an intersection, s occupies c, `st_lane_enters c x`, `dev_governs h c`,
  `greenAlone h`. At the judged observation this is the approach branch. Otherwise s has been in x at
  every observation since the latest one at which it was on such a carrier and either was still
  outside x (the observation before its entry) or entered x there. Quantifiers: `x` over intersections,
  `c` over travel regions, `h` over traffic signals.
- **c3/c4/c5/l1/c6 and o1 (obligation):** the obligation repeats the applicability's whole selection
  (`∀x ∀c ∀h, faces x c h → …`). For every other road user `u` (`¬ same u s`) that was present at the
  latest rise of `greenAlone h` (`since (¬ rises G) (rises G ∧ present)`), where present means within x
  or within a crosswalk k that marks the entrance (`st_entrance_of`) of a travel region entering x, plus
  the declared lawfulness assumption: if `u` is in conflict with `s` (vehicle aggregate with
  conflict horizon/clearance, or pedestrian aggregate with the pedestrian horizon/clearance, using
  `prim_closest_approach_within` and `prim_closest_approach_distance < clearance`), then `s` is at rest
  (`drv_motion_at_rest`, halt tolerance) or `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
- **c2:** the node's residue; nothing is written for it.
- No narrowings declared. Every choice above follows the record's applicability and obligation text.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable), blind (unknown, dev.traffic_signal
masked), plus branch_1 (compliant: s at rest on its approach yields to a vehicle in the intersection,
which exercises at_rest and the approach limb), branch_2 (violated: s enters on the green onset and
closes on a vehicle standing in the intersection, which exercises the enters_region limb, the vehicle
conflict and presence within x), and branch_3 (not applicable: s enters from a lane under red while
another head that governs the intersection shows green, which exercises "c other than an intersection").

## Why I finished
The gate returned OK on the first counted run. One doubt about how c6 is read within the recording
is filed in `node_report.json`.
