# Plan — iteration 2 (returned laws LVMC-11-30-130, NRS-484B-307-7a)

The accepted nodes `LVMC_11_30_130_o1`, `LVMC_11_30_130_o3` and `NRS_484B_307_7a_o2` are not re-planned
and are left out of this blueprint. Only the two returned nodes are re-planned. The validator accepts both.

## LVMC_11_30_130_o2 — "and shall give warning by sounding the horn" (standard "when necessary")

**What came back.** The coder left `drv.motion.at_rest`, `kin.time` and both closest-approach primitives
unused. The repair then put two carriers on the standard span, and the validator rejected that.

**Most likely cause.** The record's applicability quantified over pedestrians on a roadway, but no span
claimed the pedestrian aggregate, `rel.occupies` or `st.roadway`. All of those words had been folded into
the sibling span b3. So the coder could not write the conflict the operationalization describes.

**The fix: a new cut of the text.**
- "with any pedestrian" (b4) and "upon any roadway" (b5) are now condition spans of this node. They claim
  `ru.aggregate=DEF-NRS-484A-165::pedestrian` and `rel.occupies` with `st.roadway`. The warning is given to
  the pedestrians this sentence is about, so these words are not the sibling's alone.
- Only "shall exercise due care to avoid colliding" stays a sibling.
- `kin.time` is no longer claimed, because the gate found that a time window does not read it.

**Change to the obligation.** The horn must have sounded during the current conflict episode, written with
`since`. The applicability holds once the conflict has lasted one perception-reaction time (`holdsFor`).
- The earlier version used `onceWithin`. That made the driver sound the horn again in every
  reaction-time window of a long conflict.
- With `since`, one warning during the conflict is enough, and a late warning ends the violation from
  then on.

**What would reverse this:** the gate again reports the conflict claims as unused, or a labelled recording
shows that one warning per conflict is too lenient.

## NRS_484B_307_7a_o1 — "only to make the movement indicated by the arrow signal,"

**What came back.** The coder left `dev.governs`, `dev.traffic_signal`, `drv.motion.at_rest` and
`drv.motion.heading_change_since_entry` unused. The repair then needed two carriers on the standard span
"is permitted to cautiously enter the intersection", and the validator rejected that.

**The fix: a new cut of the text.**
- "is permitted to" (p1) is a residue of scope none. The permission adds no condition; the duty is the
  confinement that "only" places on the entry.
- "cautiously" (st1) is the standard on its own.
- "enter the intersection" (c4) is its own element: `drv.position.enters_region`, `rel.occupies`,
  `st.intersection`.

**Assumption dropped.** The old record carried "as is permitted / by other signal indications" with
`asm.no_red_permission_beside_flashing_yellow_arrow`. That was not a legal region class or a calendar
condition, so it was not a proper assumption. The merged span c2 is now an element on `dev.traffic_signal`
and `dev.governs`. Its justification reads the permissions from the corpus's own words:
- circular_green, circular_yellow and flashing_yellow permit every movement.
- An arrow of direction d2 permits d2's movement.
- A red indication permits nothing beside a flashing yellow arrow. The red permissions in NRS 484B.307(8)
  and (9) are stated for red alone, or red with a green arrow, which is read as its own arrow.
- A flashing red permits only after a stop under NRS 484B.310.

**Caution parameters simplified.** The caution operationalization now uses only `p.conflict_horizon` and
`p.conflict_clearance` for every road user. The old record switched to the pedestrian parameters on a
pedestrian aggregate that it never claimed.

**The rule as now planned:**
- Caution is checked at the entry observation.
- The movement is checked at the leave observation, using the heading change since that entry.
- "Facing the signal" is read at the entry observation.
- A scenario with a flashing yellow arrow beside circular_red (branch_3) checks the red reading.
- The forbid and permit scenarios have no other road user in the scene, so the duty binds s alone.

**What would reverse this:** a corpus rule that gives a red indication shown with a flashing yellow arrow a
permission of its own, or a gate report that the head state at the entry cannot be read with `since`. In
the second case, the head's condition would move onto the observation before the entry.

## For the operator

- `asm.no_red_permission_beside_flashing_yellow_arrow` is no longer used by any node of this plan. It can
  be retired.
- The accepted `NRS_484B_307_7a_o2` still carries the lawfulness assumptions
  `asm.lawful_presence_in_intersection_or_adjacent_crosswalk` and `asm.lawful_use_of_intersection`. This
  plan does not touch them, because that node is accepted.
- No new gaps, parameters, facts or concepts are proposed.
