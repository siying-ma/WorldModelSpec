# NRS_484B_507_1 — task result

## Final verdict: VACUOUS (node defect, session ended)

## Gate runs
1. **VACUOUS**: obligation leaves 24–30 never decide a witness. These are the whole interference
   condition of subsection 2 (spans a16–a19): `ru_aggregate m DEF-NRS-484A-130::motor_vehicle`,
   `fact.transporting_materials m`, `drv_interaction_in_path_ahead m s`,
   `rel_surface_gap m s ≤ p.curb_zone_approach_reach`, and the re-selected freight zone with
   `rel_occupies s z`, `st_curb_zone_kind z freight_loading` and `¬ rel_occupies m z`.
   Every other leaf passed: the applicability, the at-rest duty, the queue and conflict exceptions,
   the four directing devices, and the materials-loading dwell. All 20 witnesses gave their
   expected verdicts.

No further runs: no witness can fix this, because the problem is in the node's own logic (below).
1 of 6 runs used.

## Why the node is wrong
The obligation the node states is
`¬at_rest ∨ (i) ∨ (ii) ∨ (iii)`, where

- (ii), the materials exception from a7/a8: `onceWithin 1200 s door_open ∧ ¬holdsFor 1200 s at_rest`
- (iii), the passenger exception from a13/a15/a16–a19: `onceWithin 60 s door_open ∧ ¬holdsFor 60 s at_rest ∧ ¬(interfering motor vehicle m)`

The two exceptions use the same observable, a door of s open during a halt (sig.door_open). The
passenger window (`p.door_open_passenger_time` = 60 s) is shorter than the materials window
(`p.commercial_loading_dwell_time` = 1200 s). Because of that:

- a door open at some observation of the last 60 s is also open at some observation of the last 1200 s;
- if s was not at rest throughout the last 60 s, it was not at rest throughout the last 1200 s. Both
  `holdsFor` windows are cut at the recording's start in the same way.

So wherever (iii) holds, (ii) holds too, under three-valued evaluation as well. (iii) can never
change the verdict. In particular the a16–a19 condition (not interfering with a materials-carrying
motor vehicle waiting to enter the zone) has no effect: a passenger halt that blocks such a vehicle
is still compliant through (ii). The law means the opposite: subsection 2 lets a vehicle stop at the
zone for passengers only when it does not interfere.

The cause is the observable reading of a8 (narrowing: "purpose read through a halt with a door
open; what is carried is not observed") combined with a15 ("passengers and freight are not told
apart"). Read together, the materials exception covers every passenger halt, and the interference
condition, the claimed motor_vehicle aggregate and the fact `fact.transporting_materials` all do
nothing.

## What the plan agent must change
The materials exception (a8) and the passenger exception (a15) need readings that tell them apart.
If they cannot be told apart from what is observable, the plan must say how the two subsections
combine. Possible routes:
- read the materials exception so that it does not cover a halt that interferes with a waiting
  materials vehicle; this is a reading of the law that the plan must justify, not one I can choose;
- give a8 a distinguishing observable or a declared fact, e.g. s itself declared
  `fact.transporting_materials` for the materials exception, so that passenger loading by a vehicle
  not carrying materials goes only through (iii);
- or record the passenger-interference limit as a gap or residue, if the plan accepts that the
  current observables cannot express it, and drop the claims a16–a19 then leave unused.

## Choices made in the files (for the repair session)
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: `ru_subject s` ∧ ∃ curb_zone z (`rel_occupies s z` ∧ `st_curb_zone_kind z freight_loading`) ∧ asm.
- "Stop" exceptions (DEF-NRS-484A-260):
  - queue: ∃r≠s, `in_path_ahead s r` with surface-gap distance ≤ `p.queue_standstill_gap`;
  - conflict: ∃r≠s, `prim_closest_approach_within s r` with closest-approach distance < `p.conflict_clearance`;
  - device: ∃ travel_region g that s occupies and that a device of one of the four kinds governs,
    in its halt state. The red-arrow states are spelled once per direction.
- Materials exception (ii) and passenger exception (iii) are written as the obligation text states
  them. The zone is selected again inside (iii) under `forallRegion`, as rule 3c requires.
- `purposes := [.standingOrParking]`, which the skeleton omitted but the node declares.
- No narrowings of my own.

## Why I finished
The gate returned VACUOUS on leaves that cannot affect the verdict on any trace, because of how the
node itself is written: its passenger exception is entailed by its materials exception. Rule 4 of
the procedure says to report this to planning, not to delete the atoms. A Lean rewrite cannot fix
it without changing the node's reading.
