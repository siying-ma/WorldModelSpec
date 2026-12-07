# LVMC_11_30_030 — task result

## Final verdict

`UNANCHORED_VARIABLE` (gate run 1 of 6). I finished the session because the node itself is wrong, as explained below.

## Gate runs

1. **UNANCHORED_VARIABLE.** In the applicability, the variables `w`, `c` and `p` are not tied to the binder `s`. Nothing changed after this run.

## What was written

- **Class of s:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `existsUser w (w ≠ s ∧ ru_aggregate w vehicle ∧ drv_motion_at_rest w [p.halt_speed_tolerance] ∧ existsRegion crosswalk c (st_region_geometry_distance w c ≤ p.stop_point_tolerance ∧ existsUser p (p ≠ s ∧ p ≠ w ∧ ru_aggregate p pedestrian ∧ rel_occupies p c)))`. This is the record's applicability, written word for word.
- **Obligation:** `forallUser w (<the same selection> → ¬ drv_interaction_passes_from_behind s w [p.following_heading_tolerance])`.
- **Witnesses:** forbid, permit, idle, blind and branch_1 are built from the narratives. The geometry is described in the witness header. The gate never reached them.
- **Narrowings:** none of my own.

## Why the node is wrong

**Spans a1/a2 (applicability) together with a3/a4.** The record's applicability selects:
- a stopped vehicle `w`, tied to crosswalk `c` by `st.region_geometry`;
- a pedestrian `p` on `c`, tied to it by `rel.occupies`.

None of these is related to the subject `s`. The only relation between `s` and `w` that the node claims is `drv.interaction.passes_from_behind`, and the record places it in the obligation (a4). The gate checks each formula on its own, and a negated `same` anchors nothing. So the applicability as the record states it asks whether *any* vehicle anywhere in the scene is stopped at *any* crosswalk with a pedestrian on it. The gate rejects that as unanchored.

Within the node's claims, I cannot anchor `w` in the applicability without doing one of three things, none of which is allowed:
- narrowing the trigger (for example, requiring `s` itself to be near `c`, which the record does not say);
- inventing a relation the record does not claim;
- moving the pass event into the applicability, which would change the duty.

**What the plan agent must change.** The applicability needs a claimed relation between `s` and `w`. The law's "the driver of any other vehicle **approaching from the rear**" (a3/a4) supplies one. Read the approach from the rear as a subject/applicability condition on `s` relative to `w`, through an anchoring relation the surface offers, and claim it on that span. Two candidates:
- `rel.bearing` of `s` from `w` with a negative longitudinal component, together with `rel.same_direction` (or `rel.ahead_behind_in_lane`), at the observation or in a window behind;
- an equivalent derived concept for "approaching from the rear".

The pass itself (`drv.interaction.passes_from_behind`) stays in the obligation. Alternatively, the record could state explicitly that the selection of `w` is tied to `s` by some other claimed relation. Either way, the node must claim a name that relates `s` and `w` inside the applicability.

## Why I finished

Hard rule 3b says: "If the node claims no anchoring atom, the node is wrong: report it." The record's applicability has no claimed relation between the binder and the selected vehicle, crosswalk and pedestrian. Any fix within the two files would mean inventing or narrowing the trigger, so I stopped after one gate run instead of spending the budget.
