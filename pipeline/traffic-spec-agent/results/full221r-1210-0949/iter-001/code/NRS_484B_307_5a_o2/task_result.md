# NRS_484B_307_5a_o2 — task result

**Final verdict: OK** (13 witnesses, 16 names, composes nothing)

## Gate runs
1. (uncounted, skeleton) `UNUSED_CLAIM` — baseline, every claim unused.
2. `WITNESS_FAIL` — branch_3 (pedestrian) compliant: I had miscomputed the relative offset, so the centres did not close within the pedestrian clearance. Moved the pedestrian so the paths meet (closest distance 0 at 1.5 s).
3. `VACUOUS` — the inner leaves of the lane-first guard (`rel_occupies s l`, `st_lane_enters l x`) were exercised by no witness, in both the applicability and the obligation. Added branch_8: g governs only a roadway approach segment under s's lane, so the rule does not apply.
4. `VACUOUS` — the obligation's copy of the guard was still unexercised. Added branch_9: a second head governs only the roadway under the lane, and its arrow rises while o is in X. o is owed no yield through that head.
5. `OK`.

## How the rule is written
- **Class (S4/S8):** `ru_aggregate` for DEF-NRS-484A-285::traffic and for DEF-NRS-484A-320::vehicle.
- **S2, "alone":** g shows `green_arrow(straight)` and none of the other 22 indication spellings, written as one negated disjunction over the enumeration.
- **S5, facing:** s occupies an approach carrier c of x (`st_lane_enters c x`) that g governs. Lanes are taken first: either a `lane` c, or a `travel_region` c where s occupies no lane entering x. This is the guard the `st.lane_enters` contract prescribes.
- **S6, branch (B):** s occupies x, and has at every observation `since` its entry (`drv_position_enters_region`). At that entry it was facing g with the arrow shown alone.
- **Applicability:** there is some intersection x and some traffic-signal head g for which (A) or (B) holds.
- **S10–S13:** o is any road user other than s (`same`) that is of the vehicle or pedestrian aggregate. o must occupy q now and at every observation `since` one where it occupied q and the arrow-alone display `rises`. q is either x itself, or a crosswalk recorded as `st_entrance_of` a travel-region carrier that enters x.
- **S9, yield:** any one of these satisfies the duty:
  - s is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance);
  - `kin_accel_longitudinal` ≤ −p.conflict_response_deceleration;
  - there is no conflict between s and o.

  "Conflict" means `prim_closest_approach_within` holds and `prim_closest_approach_distance` is below the clearance. The pedestrian horizon and clearance apply where o is a pedestrian; the vehicle ones apply otherwise. This is written as two implications because a primitive's horizon must be a constant term.
- **Obligation:** for every x and every g, wherever the applicability's selection holds through them (written again in full), every protected o is yielded to.

## Choices the node left open
- **"Alone":** I read it as "no other indication of the enumeration shown", including `dark` and `unknown`. This is the record's own wording ("green_arrow(straight) and no other state"), so no narrowing is declared.
- **"A carrier that enters x" (for the crosswalk):** I quantified it over `travel_region`, which covers lanes and the other carrier kinds.
- **Narrowings:** none of my own. The record's S12 observable reading is not restated.

## Witnesses added beyond the plan
- **branch_3 (violated):** a pedestrian in the crosswalk at L's entrance.
- **branch_4 (compliant):** s brakes at 3 m/s².
- **branch_5 (violated):** the rule applies only through (B): s is wholly within X.
- **branch_6 (violated):** the approach carrier is a roadway segment, not a lane.
- **branch_7 (not applicable):** the arrow is shown with circular_red, so it is not alone.
- **branch_8 (not applicable):** the lane-first guard decides in the applicability.
- **branch_9 (compliant):** the lane-first guard decides in the obligation.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`. It concerns what happens when the arrow is already showing at the start of a recording.
