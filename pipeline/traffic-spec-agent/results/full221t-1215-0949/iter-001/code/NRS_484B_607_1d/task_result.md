# NRS_484B_607_1d — task result

**Final verdict: OK** (16 witnesses, 26 names, composes nothing)

## Gate runs

1. Four uncounted runs on the unchanged skeletons. Three were accidental: I invoked the shell when I meant to read a file. Each returned `UNUSED_CLAIM` (nothing written yet), and the harness did not count them.
2. **GATE_TIMEOUT** (counted). All 16 witnesses passed. The mutation-adequacy phase did not finish: 101 leaves × 2 replacements × 15 decided witnesses took about 4.5 s per witness. The cause was the stopping-sight-distance comparison. The surface deceleration (a `cond` nested in a `cond`) appeared four times in it, and `elimCond` expands each `cond` by cases, giving roughly 4⁸ comparisons.
   - Changes: I wrote the comparison as `2d·(visibility − v·t) < v²`, with `2d` selected once by a single nested `cond` (ice, else wet, else dry, each written `p + p`). I also cut the traces from 11 observations 1 s apart to 6 observations 2 s apart (window t = 8–10 s).
3. **OK** (counted).

## How the node is written

- **Class (s2):** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** `∃e (approach ∧ incident) ∧ ¬officerDirects`.
  - **approach (s1):** e is not s; `drv_interaction_ahead_within_travel_time s e` with horizon p.incident_approach_time; and a `travel_region` s occupies and one e occupies lie on one `highway` (`st_on_way`).
  - **incident (s7–s13):**
    - (a) emergency-vehicle aggregate, `drv_motion_at_rest` (p.halt_speed_tolerance), and a lamp red/flashing/front.
    - (b) tow-car aggregate, at rest, and a lamp amber/flashing or blue/steady.
    - (e)/(h) see the choices below, joined with (at rest ∨ slower) and an amber flashing lamp. "Slower than the normal flow" is the record's median comparison: an `aggregate .median` of the speeds of the road users that are not e, belong to traffic, have `rel_same_direction` with e and a `rel_surface_gap` at most p.traffic_flow_reach. It is false where no such road user exists.
    - (j) vehicle aggregate and `ru_disabled`.
  - **s3 (lifts_duty):** negated. A `human_direction` device with role police_officer that `dev_governs` a travel region s occupies.
- **Obligation:** for every e that occupies a lane now and for which `holdsFor .time p.pull_over_time (approach ∧ incident)` holds, one of (A), (B) or (C).
  - **(A)** s occupies a lane, and every lane L it occupies is clear of each lane M of e: not M, not M's left or right neighbour, and not across the centre. Across the centre means:
    - the direction dot product is below −p.oncoming_heading_tolerance;
    - both lanes are leftmost;
    - both lie on one highway that carries no `median_or_divider` and no `centre_turn_lane`.
  - **(B) impossible:**
    - For a lane L that s occupies: no lane N on a highway that L lies on, with direction dot product ≥ p.following_heading_tolerance, is clear.
    - If s occupies no lane: no lane on a highway that a travel region of s lies on is clear.
  - **(C) unsafe:**
    - Traffic: another road user o (not s, not e) occupies a lane that neighbours a lane of s and is not e's, at a `rel_surface_gap` to s below speed × p.lane_change_critical_gap.
    - Weather: visibility below the stopping sight distance, written as above.

## Choices the node left open

These are written out in the rule header. The first two are also filed as doubts in `node_report.json`.

- **"Ordinal 1" (s5).** I wrote it as "no lane is its left neighbour" (`forallRegion lane K, ¬st_lane_adjacency L left K`). Comparing the ordinal with 1 would need a literal the node does not declare. This form agrees with the ordinal wherever the ordinal or the neighbour is recorded.
- **(e) ∨ (h) (s11/s12).** A utility vehicle is an official vehicle, and official vehicles are in the vehicle aggregate, so (e) is a subset of (h). Written literally, the official-vehicle and kind leaves cannot change any verdict, and adequacy rejects them. I wrote it as `utility ∨ (¬utility ∧ vehicle)`. This is the same set in two-valued logic. It is only weaker toward unknown when a vehicle's utility status is unknown.
- **Stopping sight distance (s14).** I multiplied the comparison through by 2d, which is exact because d > 0. This avoids a divisor and a literal 2.
- **No narrowings declared.** None of these choices states a span more narrowly than its words.

## Witnesses

All 16 pass at t = 8–10 s.

- **forbid** — violated: stalled vehicle in lane 3, s in lane 2.
- **permit** — compliant: s in lane 1.
- **idle** — not applicable.
- **blind** — unknown: no neighbours or ordinals recorded, `st.lane_adjacency` masked.
- **branch_1** — compliant: a vehicle in lane 1 alongside s.
- **branch_2** — compliant: two lanes, so no clear lane exists.
- **branch_3** — compliant: tow car with an amber lamp on the shoulder, in no lane.
- **branch_4** — violated: undivided two-way road. An emergency vehicle stands in the westbound lane; s is in the eastbound lane next to the centre while E2 is clear.
- **branch_5** — compliant: branch_4 with a median.
- **branch_6** — compliant: branch_4 with a centre turn lane.
- **branch_7** — violated: a utility vehicle at rest with an amber lamp.
- **branch_8** — violated: a truck with an amber lamp at 15 m/s in 20 m/s traffic.
- **branch_9** — not applicable: a police officer governs s's lane.
- **branch_10** — violated: s on the shoulder while lane 1 is clear.
- **branch_11** — compliant: fog, 40 m visibility.
- **branch_12** — compliant: one lane each way, so s's only lane is adjacent across the centre.

## Why I finished

The gate returned OK on the second counted run. Two doubts remain about how s5 and s11/s12 are written. I could not settle them inside the node, so they are filed in `node_report.json` for review.
