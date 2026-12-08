# NRS_484B_257_2_o1 — task result

**Final verdict: OK** (21 witnesses; composes NRS_484B_257_1_o1; no_effect on NRS_484B_257_1_o2 checked on
no_effect_1_complied and no_effect_1_broken).

## Gate runs (5 of 6 used)

1. **CHECK_FAIL**: my "φ at the previous observation" helper (`(φ ∧ ¬rises φ) ∨ rises ¬φ` on
   `rel_occupies s c`) copied the bodies of `drv.position.enters_region` and `drv.position.leaves_region`.
   I replaced it with `since (s occupies x) (s occupies c ∧ ¬ s occupies x)`. Read beside the entry
   into x, this is exactly "s occupied c at the observation before the entry".
2. **WITNESS_FAIL**: the highway regions had no boundary, so the adapter could not produce the
   scenes once occupancy was derived. I gave both highways rectangles.
3. **WITNESS_FAIL**: branch_4 came out compliant. At the entry, s's body had already left c, so no
   traffic was on the region the officer governs, and the officer exception did not hold. Because
   257_1_o1 is excepted by the officer alone, the verdict was compliant. I fixed the witness to match
   its narrative ("while s occupies c"): at the entry, s's body still overlaps c.
4. **VACUOUS**: 16 obligation leaves were flagged:
   - `st_on_way` in the obligation's re-selection of x;
   - the stop-sign leaf of "yield sign and no stop sign";
   - the officer limbs;
   - `rel_occupies v x`;
   - the leaves that read "no line" and "no crosswalk";
   - the approach-start leaves for the crosswalk and x-edge places.

   What I changed:
   - **`st_on_way` removed from the obligation's re-selection only.** Its copy there can never move a
     verdict, because `drv.road.priority_way_at` already requires x on h. The obligation now reads
     ¬∃h. priority_way_at(x,h), which selects the same regions.
   - **branch_7 extended.** It now has a sign-indicated stopping place on c, plus a pavement line and
     a crosswalk that mark cN only.
   - **branch_12 to branch_14 added:**
     - branch_12 covers the officer limbs, the stop sign and v inside x. It has two police officers,
       a flagger, a child on c, a stop sign on cE and v inside x.
     - branch_13 covers the approach start when the place is a crosswalk.
     - branch_14 covers the approach start when the place is the entrance end at x.
5. **OK**.

## How the node is written (also in the rule header)

- **Class (b):** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (e, f, g, and a negated):**
  - an intersection x that s enters (`drv_position_enters_region`);
  - no highway h with `st_on_way x h ∧ drv_road_priority_way_at x h`;
  - some travel region c with `st_lane_enters c x`, occupied by s at the observation before the entry,
    and governed by a stop or yield sign;
  - and not the exception, which is either of:
    - a police officer (`dev_human_direction_role`) governs x or c while a member of
      DEF-NRS-484A-285::traffic occupies a travel region the officer governs;
    - `drv_control_stop_go_signal_operating x`.
- **Obligation:**
  - **(i):** `.rule "NRS_484B_257_1_o1" [s ↦ s]`.
  - **(ii):** for every x and c selected again, including the negated exception per (x, c) under
    rule 3c, where c has a yield sign and no stop sign and a vehicle is in conflict, the halt must be
    found.
    - **Conflict:** a vehicle v ≠ s is within x, or on a carrier entering x that is not
      `drv_road_yield_controlled_carrier`. It meets both `prim_closest_approach_within` and
      `prim_closest_approach_distance ≤ p.conflict_clearance`.
    - **Act:** `drv_motion_at_rest`, s on c, `prim_region_offset_along ≥ 0`, and
      `st_region_geometry_distance ≤ p.stop_point_tolerance`. The place is taken in this order:
      1. a pavement stop line marking c;
      2. otherwise a crosswalk marking c, with s off it;
      3. otherwise c's entrance end at x, with s off x.
    - **Search:** `since (¬entry ∧ ¬approach start) act`, read at the entry and at the observation
      before it (`F ∨ rises ¬F`), so the current entry does not end its own search.
      - The approach start is s on a carrier the place marks (for x, a carrier entering x), off the
        place, short of it, and farther from it than the tolerance.
      - When neither end of the search is in the recording, `since` is false, so the verdict comes
        from what the recording holds.

## Choices the node left open

None that narrow the words; `narrowings` is empty.
- "At the observation before the entry" is written with `since` (above). It is exact at an entry.
- The halt is searched for from the entry observation inclusive.

## Why I finished

The gate returned OK. One doubt is recorded in `node_report.json`: the obligation's re-selection of
x is written without the `st_on_way` conjunct.
