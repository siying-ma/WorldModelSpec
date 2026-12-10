# NRS_484B_267_2d — task result

**Final verdict: OK** (7 witnesses, 15 names, composes nothing).

## Gate runs
1. (uncounted, skeleton) `UNUSED_CLAIM` — the baseline, before any edit.
2. (uncounted, skeleton, run by mistake while the files were still unchanged) `UNUSED_CLAIM`, the same.
3. (counted, 1 of 6) `OK` — on the first written rule and witnesses.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- d8 (lifts_duty, negated in the applicability): a device of kind `human_direction` with role
  `police_officer` (no indication is read, so any indication counts) that `dev_governs` a
  `travel_region` r with `rel_occupies s r`.
- Selection of e (`eSelected`): `¬ same s e`; the emergency-vehicle aggregate, or
  `ru_official_vehicle_kind e regulatory_agency`; `sig_warning_lamp e red flashing front`;
  `¬ drv_motion_at_rest e` (p.halt_speed_tolerance); `rel_same_direction s e`
  (p.following_heading_tolerance); approach (d1) = `onceWithin time horizon A ∨ since (overlap s e > 0) A`,
  where A = `prim_closest_approach_within s e h ∧ prim_closest_approach_distance s e h < p.siren_warning_clearance`.
- Applicability: no officer's direction, and `existsUser e eSelected`.
- Obligation: `forallUser e (eSelected → ¬(¬ at_rest s ∧ overlap s e > 0) ∧ ¬ draws_ahead_from_behind s e)`.
  The obligation repeats the whole selection of e, so it covers "for every such e".

## Choices the node left open
- `ru.official_vehicle` is written through its kind accessor `ru_official_vehicle_kind`, because
  `ru_official_vehicle` is not a Boolean atom name the formula language allows. The gate counted
  the claim as used.
- No narrowings were declared. Everything is written as the record maps it.

## Witnesses
forbid, permit, idle, blind and branch_1 match their narratives. In branch_2, s goes from wholly
behind e to wholly ahead of it between two observations, so the result comes from the overtake leaf
alone. I added `branch_3` (violated): it uses a window more than the 8 s horizon after the last
approach, while the bodies have stayed abreast since. This exercises the `since` part of d1. Each
witness names its window.

## Why I finished
The gate returned OK, and I have no doubt left about the record's mapping.
