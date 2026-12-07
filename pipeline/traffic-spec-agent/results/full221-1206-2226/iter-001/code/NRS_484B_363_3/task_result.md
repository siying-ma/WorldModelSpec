# NRS_484B_363_3 — task result

## Final verdict

`UNANCHORED_VARIABLE` (gate run 1 of 6). I stopped the session at that point because the node itself is wrong (span `xa`). Details below.

## Gate runs

1. **UNANCHORED_VARIABLE**: "in the applicability, the quantified variable `c` shares no atom with a binder, nor with a variable of that formula that does … tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder".
   `c` is the road user quantified for exception (a), "no children present". Nothing changed after this run: the fix it asks for would need a narrowing or an atom that the node forbids or does not claim (see below).

## What was written

Both files are complete. The build reached the anchoring check, so it got past build and static check.

- **Rule (`NRS_484B_363_3.lean`)**
  - Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
  - Under way: `|kin_yaw_rate s| > p.yaw_rate_resolution`.
  - Readings: `some_moment` is `onceWithin time p.u_turn_window s (U ∧ φ)`. `throughout` is `¬onceWithin(U ∧ ¬φ)`, joined with φ at the observation as the record's applicability states.
  - Zone pair (r, z): r is a `travel_region`; z is a `zone_sign` of kind school or school_crossing, not an end sign, and governs r.
  - Exceptions (d) and (e) speak of the zone's region. They sit negated inside the selection, in both the applicability and the obligation.
  - Exceptions (b) and (c) are the trace's assumptions.
  - Exception (a) covers the whole scene and stays in the applicability.
  - Obligation: `¬(rises turn ∧ ∃ zone pair (same selection and exceptions) overlapped at some under-way observation of the window)`.
- **Witnesses**: 23 scenes, all from one parameterised generator over a static three-lane map with a 16 s U-turn trace: the 16 planned witnesses plus branches 5 to 11, which exercise the end sign, assumption (c), assumption xd2, and the window and at-observation readings of (d), (e) and (a). None of them has been judged by the gate yet, because the anchoring check fails first.
- **Choices left open**: none taken. No narrowing is declared.

## Why I finished: the node is wrong at span `xa`

Span `xa` reads "(a) When there are no children present".

- **What the record says.** It maps the span to `ru.child` alone. Its justification says: "'no children present' is no road user of class ru.child in the scene … 'present' is read as present in the scene the trace records, not narrowed to a region." Its applicability says: "no road user of class ru.child is in the scene at the observation and at every under-way observation of that window".
- **Why that cannot be written.** It needs a road-user quantifier (`existsUser c (ru_child c)`) with no tie to the subject. The gate's anchoring rule (hard rule 3b) refuses exactly that.
- **Why no claimed atom can supply the tie:**
  - `rel_occupies c r` with the zone's region r would narrow "present" to "on the zone's lane". The record expressly rejects that narrowing. It would also be wrong on the ground: children stand on sidewalks, not travel lanes.
  - `xa` is an exception span, which is never narrowed (hard rule 2).
  - The node claims no relation between the child and the zone or the subject: no `dev.governs_sidewalk`, `rel.centre_distance`, `rel.visible` or `st.region_geometry_distance`.
  - A tautological `same` tie would only defeat the check, so I did not write one.

**What the plan agent must change on `xa`**, one of:

1. **Anchor the children to the zone.** For example, claim an atom that places the child relative to the zone or the subject, and declare the place where children count as "present":
   - `rel_occupies` of the child on a sidewalk or crosswalk region tied to the zone's lane (with `st.sidewalk` and a governing relation such as `dev.governs_sidewalk`); or
   - `rel.centre_distance` / `rel.visible` between the child and the subject, with a proximity parameter.
   This would be an observable reading of "present", recorded as the plan's narrowing.
2. **Withdraw `xa` as a gap.** Do this if "present anywhere in the recorded scene" is the reading the plan intends: Core's anchoring rule cannot state a scene-wide road-user quantifier.

The rest of the node (s1, o1, c1, xb, xc, xd1–xd3, xe1–xe2, d9, the occasion) was written as mapped and raised no objection from the gate. If `xa` is re-mapped as in option 1, only the `childPresent` definition in the rule and the child's placement in the witnesses need to change.
