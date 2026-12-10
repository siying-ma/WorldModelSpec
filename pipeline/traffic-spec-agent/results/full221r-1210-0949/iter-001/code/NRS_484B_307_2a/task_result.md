# NRS_484B_307_2a — task result

**Final verdict: OK** (11 witnesses, 16 names, composes nothing)

## Gate runs
1. `VACUOUS` — the obligation's copy of the lane guard (`rel_occupies s l`, `st_lane_enters l x` inside
   "s overlaps no lane entering x") moved no witness: the applicability's copy was exercised
   (branch_6), the obligation's could not be through a not-applicable witness.
   Change: added `branch_7` (compliant) — two heads: head 41 governs lane 12 (green alone since before
   the recording, so no onset), head 40 governs roadway 11 beneath it and turns green while a
   pedestrian is in the crosswalk. The roadway is no approach carrier, so nobody is protected through
   head 40; dropping the guard in the obligation would make this violated.
2. `OK`.

## How the rule is written
- Class of `s`: `ru_aggregate` traffic ∧ `ru_aggregate` vehicle.
- S2 "circular green alone": `dev_traffic_signal_shows g circular_green` ∧ ¬(it shows any other state
  of the `SignalIndication` enumeration, every arrow direction included).
- S5 approach: some lane `c` that s overlaps, that enters x and that g governs; or some travel-region
  carrier with the same relations where s overlaps no lane entering x (the guard `st.lane_enters`
  prescribes).
- S6: `since (rel_occupies s x) (enters_region s x ∧ approach)` covers a vehicle that entered under the
  green and is still within x.
- Applicability: ∃ intersection x, ∃ traffic-signal head g, (approach ∨ entered).
- Obligation: ∀ x, ∀ g with the whole selection again → ∀ o ≠ s, a vehicle or pedestrian that is protected,
  s yields. Protected = `since (occ o q) (occ o q ∧ rises greenAlone)` with q = x, or q a crosswalk recorded
  (`st_entrance_of q k`) as marking the entrance of a travel-region carrier k that enters x. Yield = at rest
  (`drv_motion_at_rest`, p.halt_speed_tolerance) ∨ accel ≤ −p.conflict_response_deceleration ∨ no conflict.
  Conflict = `prim_closest_approach_within` ∧ distance < clearance. Which pair of parameters applies
  (pedestrian or vehicle) is chosen by two guarded disjuncts on `ru_aggregate o pedestrian`, because a
  primitive's parameter must be a constant term, so `Term.cond` cannot be used there.

## Choices the node left open
- "Any other state" is every `SignalIndication` spelling except `circular_green`, `dark` and `unknown`
  included. They are tested as disjuncts of one negated `or`, so they count as a single leaf.
- No narrowings declared. The S12 observable reading is the record's own and is not restated.

## Witnesses
forbid, permit, idle, blind as planned. branch_1–3 as planned. Additional ones:
- branch_4 (n/a): green shown with a green left arrow, so the green is not alone.
- branch_5 (violated): the approach is a roadway recorded as an approach segment, with no lane.
- branch_6 (n/a): s is in a lane g does not govern and on the governed roadway beneath it.
- branch_7 (compliant): see run 1.

In branch_3, s is drawn moving straight through x rather than turning. The duty does not depend on the
direction s takes (S8), so the verdict is the same.

## Why I finished
The gate returned OK. I have no open doubts about the record's mapping.
