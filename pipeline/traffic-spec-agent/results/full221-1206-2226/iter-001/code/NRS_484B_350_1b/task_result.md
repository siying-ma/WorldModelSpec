# NRS_484B_350_1b — task result

**Final verdict: OK** (11 witnesses, composes nothing).

## Gate runs
1. (uncounted, skeleton unchanged — run by mistake before editing) `DECLARATION_MISMATCH`: `cases [] ≠ [persons_on_highway_after_guard_stop requires:halt]`. Then I wrote the rule, the case and the witnesses.
2. `OK`.

## How the record was written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (as the record states it): s overlaps (`rel_occupies`) a `travel_region` r governed (`dev_governs`) by a `human_direction` device whose role is `school_crossing_guard` (any indication), with r on a `highway` h (`st_on_way`). This is conjoined with `since (s overlaps a region a guard's direction governs) (at_rest s ∧ s overlaps a region governed by a guard's direction showing stop)`. Core's `since` is ψ now, or φ now and `since` at the previous observation, so the halt is the onset and the guarded overlap is required at every observation after it.
- Obligation: `drv_motion_at_rest s [p.halt_speed_tolerance]`, or for every highway h re-selected with the whole selection (a travel region s overlaps, lying on h, governed by a guard's direction), no user with `ru_pedestrian` overlaps h.
- Case `persons_on_highway_after_guard_stop` (requires halt): `shown` = at rest. `when` = the guarded region s overlaps lies on a highway that a pedestrian overlaps.
- No narrowings of my own; the record left no choice open beyond those it states.

## Witnesses
forbid, permit (the guard is tracked as a pedestrian and walks off with the child before the vehicle moves), idle (no guard), blind (forbid with `ru.pedestrian` masked), branch_1 (no pedestrian at all) and branch_2 (proceed throughout, no halt). Two added branches:
- branch_3 (not_applicable): the vehicle waits at rest under a *proceed* direction, then moves with a child on the highway. This exercises the `stop` indication leaf.
- branch_4 (not_applicable): the guard shows stop throughout and the vehicle never halts. This exercises the `at_rest` leaf of the halt onset.

There are also the three paired stop controls: halt, drive at 12 m/s and creep at 1.2 m/s. They share one external situation and all start at rest under the stop direction.

## Why I finished
The gate returned OK on the first counted run. No doubt remains open about the record's mapping.
