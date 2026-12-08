# NRS_484B_307_2b — task result

**Final verdict: OK** (25 witnesses; all six no_effect pairs checked against their rules).

## Gate runs
1. Skeleton, unchanged (not counted): DECLARATION_MISMATCH — `cases` empty and `permission` false.
   Fix: added `permission := true` and the `proceed_across_in_crosswalk` permits case.
2. First counted run, with the full rule and witnesses: **OK**.

## The rule
- Class (s1): `ru_aggregate(s, "DEF-NRS-484A-165::pedestrian")`.
- Applicability: some crosswalk k that s occupies (`rel_occupies`) and that lies on a highway h (`st_on_way`). Both marked and unmarked crosswalks count: `st_crosswalk_marked` is not read.
  - The traffic signal head g must direct crossing on k (`dev_governs_crossing`) and show `circular_green` with no other state of the `dev.traffic_signal` state set (c0, c1).
  - e1 (lifts_duty) is negated inside k's quantifier: no pedestrian head q directing k shows `dont_walk_flashing` without its countdown, or `dont_walk_steady`.
- Obligation: `tt`. The case `proceed_across_in_crosswalk` (permits) has `shown` = s within a crosswalk that lies on a highway, and `when` = `tt`.

## Choices the node left open
- **"Alone"**: written as `circular_green` shown and none of the other 22 spellings shown: the circular states, the flashing states, `dark`, `unknown`, and all four arrow kinds in all four directions. They are written as one negated disjunction. No narrowing is declared, because this is the record's wording ("no other state").
- **e1's scope**: e1 is placed per crosswalk (inside k's quantifier), because the words speak of a device directing the selected crosswalk.

## Witnesses
- The planned witnesses: permit, idle, blind, branch_1, branch_2, and the 12 no_effect witnesses.
- I added branch_3 to branch_10 so every leaf is exercised:
  - branch_3 and branch_4: the flashing indication without and with its countdown.
  - branch_5: green shown together with an arrow.
  - branch_6: s outside the crosswalk.
  - branch_7: the crosswalk lies on no highway.
  - branch_8: g directs another crosswalk.
  - branch_9: the don't-walk head directs another crosswalk.
  - branch_10: the subject is not a pedestrian.
- The reading's parameter values were not available to me. So the no_effect scenes use wide margins:
  - The vehicle is on an exact collision course 0.5–1.5 s ahead.
  - The neighbouring crosswalk is 5 cm from the pedestrian.
  - The pedestrian stands still for 120 s.

## Why I finished
The gate returned OK. I recorded one open doubt in `node_report.json`: whether the `unknown` indication counts as "another state".
