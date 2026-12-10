# PLAN — batch 03: LVMC 11.52.130(A)(2), (4), (5), (6), (7), (8), (15), (16)

All eight lines share the lead-in of 11.52.130(A): "No person shall stop, stand or park a vehicle
except when necessary to avoid conflict with other traffic in compliance with law or the directions
of a police officer or a traffic control device, in any of the following places". Each line is one
node with one obligation span, so the node ids are the law ids with `-` → `_` and no ordinal. No
concept record, no gap, no aggregate of my own (`aggregates.jsonl` is empty).

## Shared decisions (all eight nodes)

- **Subject.** `(A) No person` → `ru.subject`, with an `observable_reading` (agency) narrowing:
  the conduct of whoever controls the vehicle is judged on the vehicle. `a vehicle` →
  `ru.aggregate=DEF-NRS-484A-320::vehicle`, the admitted aggregate. The only binder is `s`.
  *Reversal signal:* the operator admits a person-level subject class.
- **Obligation.** `shall stop, stand or park` → `drv.motion.at_rest`. This reuses the mapping of
  A1, A3 and A11. "Stop" is ambiguous in the definitions table. Here it is a prohibition, so
  DEF-NRS-484A-260 governs ("any halting, even momentarily"). Standing and parking are halts too,
  so the duty is "not at rest at the place". This is disclosed as a reading narrowing on the
  obligation span. DEF-260's exceptions are word for word the law's own exception spans, so
  they are carried once, by those spans. *Reversal:* a gate finding that a halt with a door
  open, as for loading, must stay outside "stop".
- **Exceptions** (all `meets_duty`; the halt is compliant):
  - `except when necessary to avoid conflict with other traffic` is read through s's path.
    Some road user `t` of the traffic aggregate (`DEF-NRS-484A-285::traffic`) is in s's path
    ahead (`drv.interaction.in_path_ahead s t`). Either `t` is within `p.queue_standstill_gap`
    (`rel.surface_gap`), or it closes on `s` within `p.conflict_horizon` to below
    `p.conflict_clearance` (`prim.closest_approach_*`). This uses the same atoms as A11's span.
    I require `t` to be in s's path for both branches. The reason: with `s` at rest, closest
    approach alone would excuse any halted vehicle that traffic merely drives past, or comes
    up behind. *Reversal:* a labelled recording where a halt for a crossing road user, not yet
    in s's path, is excused.
  - `in compliance with law` → rule-set operator `required_by`, with conduct `halt` and who `s`
    (rule 5a). It names no rule.
  - `or the directions of a police officer`: a `dev.human_direction` with role `police_officer`
    and indication `stop`, governing a travel region s occupies. This is the same mapping as
    A11's.
  - `or a traffic control device`: a stop sign, a red/yellow/flashing-red signal head, or an
    active railway signal or gate governs the carrier `s` occupies. The halt must be at that
    device's place:
    - within `p.stop_point_tolerance` of a stop line or crosswalk marking the carrier's
      entrance (`st.entrance_of`);
    - or, where none marks it, within that tolerance of the intersection the carrier enters
      (`st.lane_enters`);
    - or, for a railway device, within `p.crossing_queue_reach` of the crossing, off the
      crossing.

    Vehicles queued behind are excused by the conflict exception. This span claims more atoms
    than A11's (`st.lane_enters`, `st.intersection`, `st.railway_crossing`) for two reasons:
    A8's place lies within 50 ft of a track, and an unmarked entrance should not leave a
    device-directed halt unexcused. *Reversal:* the coder declares the railway branch
    unstatable.
- **Purpose.** Each node declares `standing_or_parking`, because the words constrain where a
  vehicle may stand or be parked. Each has the paired witnesses `purpose_standing_or_parking_halt`
  and `_move`. No node declares a case, since each reads `required_by`.

## LVMC_11_52_130_A2 — fire lane
- **Place:** the fire lane span → `rel.occupies` + `st.curb_zone` kind `fire_lane`, the same as
  "(A) red" of LVMC_11_52_030_A. "Designated and posted ... pursuant to the City's Fire Code" is
  a legal status read from the zone's presence (`observable_reading`, status).
- **Residue:** "whether the vehicle is attended or unattended ... public or private property"
  is a scope-`none` residue. It restricts nothing.
- **Reversal:** a source that records fire lanes off the curb (a lot aisle) as no curb zone.

## LVMC_11_52_130_A4 — fire hydrant
- **Distance:** the body-to-hydrant ground distance (`st.fire_hydrant`, `st.region_geometry`)
  against the literals 15 ft and 20 ft.
- **20 ft condition:** the 20 ft limit applies where angle parking is permitted or no parking is
  permitted:
  - angle parking: `dev.governs_parking_space` of an `angle_parking` sign over the space `s`
    occupies, which reuses LVMC_11_52_070's mapping;
  - no parking: a `no_parking`/`no_standing`/`no_stopping` sign whose conditions hold governs
    s's region, or a `no_parking`/`no_stopping`/`fire_lane`/red curb zone. This reuses
    NRS_484B_410's mapping.
- **15 ft condition:** "(a) At a location where parallel parking is permitted" is a
  scope-`none` residue. Every location falls under (a) or (b), and 20 ft covers 15 ft, so the
  15 ft limit holds everywhere.
- **Residue:** the "whether or not posted / painted / public or private" words are also a
  scope-`none` residue.
- **Reversal:** the operator holds that a location of a fourth kind (e.g. a bus zone) takes
  neither distance.

## LVMC_11_52_130_A5 — sidewalk elevator or chute
- **Elevator:** `st.obstruction` of kind `sidewalk_elevator_or_chute`.
- **"In front of ... or within five feet on each side":** read along the curb as
  `prim.region_gap_along` ≤ 5 ft (literal), along a carrier `s` occupies (lanes first). The
  primitive leaves the bound across the direction to the rule. That bound is the body-to-outline
  ground distance ≤ `p.curbside_feature_reach`, a new parameter. I propose it with value 4.0 m:
  a sidewalk width plus curb shy distance.
- **Reversal:** a recording where a vehicle in a second lane counts as "in front of" the
  elevator.

## LVMC_11_52_130_A6 — sidewalk
- **Place:** "On or blocking a sidewalk" → `rel.occupies` + `st.sidewalk`. The atoms follow
  LVMC_11_22_040_o2's mapping of "stand thereon".
- **"Blocking" as overlap:** a body that overlaps no part of the sidewalk leaves it unblocked.
- **Reversal:** a labelled case of blocking without overlap, such as a load or an open door over
  the sidewalk.

## LVMC_11_52_130_A7 — driveway (with 11.52.130(B))
- **Place:** a `st.driveway_or_alley_entrance` of kind `driveway`, `private_road` or `property`,
  read with the same along-curb geometry as A5 (5 ft literal, `p.curbside_feature_reach`).
  - DEF-NRS-484A-190 makes a driveway a privately owned way. But the law's own words "public or
    private driveway" widen it, so the `private` attribute is not read for the place.
  - Alleys are not driveways.
- **Owner exception (`lifts_duty`).** It holds where:
  - `s` is parking (`drv.motion.standing`, the defined "parking", as LVMC_11_52_300 maps it);
  - the same driveway `d` is recorded private;
  - a new declared fact `fact.owner_or_invitee_of_region` (kind `permit`, subjects
    `user_region`) is true for `s` and `d`.

  A halt with a door open is stopping or standing, not parking, so it is not excepted (branch_2).
  *Reversal:* the operator reads "parking" here to include every halt by the owner.
- **(B) postal exception (`lifts_duty`):** `ru.official_vehicle` kind `postal` (as A1 maps it)
  plus the catalogued `fact.on_official_business`.
  - The words "Paragraphs (1) and (7) of Subsection (A)" only pick out which provisions (B)
    exempts. For this node that is itself, so they are kept inside the exception span, not made
    a composition.
  - Paragraph (1) is A1's concern; its plan carries the same exemption.

## LVMC_11_52_130_A8 — railroad track
- **Place:** body-to-track ground distance ≤ 50 ft (literal). `st.railway_track` is the outline
  of the outermost rails, so this distance is the distance to the nearest rail. The kind is
  `railroad`: DEF-NRS-484A-200 excludes streetcars (branch_1).
- **Halts at a crossing:** a halt at an active crossing is excused by the railway branch of the
  device exception (permit scenario).
- **Reversal:** a source whose track outline is a centreline.

## LVMC_11_52_130_A15 — undue obstruction, pedestrian hazard, visual obstruction
- **Spans:** the three standards are standard spans. The aggregate words get element spans of
  their own: "traffic" → traffic, "pedestrians" → pedestrian, "motorists" → the vehicle
  aggregate, read as a moving vehicle. "Motorist" has no posted definition. I do not claim a new
  aggregate for it.
- **Not a surrogate.** The prohibited act, a halt, is concrete. The standards bound where it is
  forbidden.
- **Operationalizations:**
  - *Undue obstruction or interference:* some traffic road user `t` has `s` in its path ahead,
    and is either held at rest within `p.queue_standstill_gap` or in a serious conflict with `s`
    (`p.conflict_horizon` / `p.conflict_clearance`). An obstruction traffic passes freely is not
    undue.
  - *Hazard for pedestrians:* `s` on a crosswalk or sidewalk, with a pedestrian within
    `p.pedestrian_vicinity_reach`.
  - *Visual obstruction:* a moving vehicle `m` is in conflict with a road user `x` that is not
    visible from `m` (`rel.visible`), and `x` is within the new parameter `p.occlusion_reach`
    (proposed value 2.0 m) of `s`.
- **Narrowings:** each reading is disclosed as a narrowing on its standard span.
- **Reversal:** label-check disagreement on recordings of curbside halts beside moving traffic.

## LVMC_11_52_130_A16 — bridge, elevated structure, tunnel, underpass
- **Place:** `rel.occupies` + `st.elevated_structure` ("bridge, viaduct or tunnel carrying the
  roadway"). An underpass, the passage carrying a roadway beneath another way, is read as a
  tunnel of that kind where the source records it.
- **Reversal:** a source that records underpasses under no structure region. That would be
  filed as an atom gap.

## For the operator
- Two new parameters are proposed, with provisional values for review:
  - `p.curbside_feature_reach` (4.0 m), used by A5 and A7;
  - `p.occlusion_reach` (2.0 m), used by A15.
- A new declared fact is proposed: `fact.owner_or_invitee_of_region` (permit, user_region), used
  by A7.
- The conflict exception of 11.52.130(A) is read through s's path ahead in this batch. A11–A14
  of the earlier batch read the same span with the same atoms. If their coded reading lets a
  road user outside s's path excuse a halt, the two batches should be reconciled toward the
  path-based reading.
- A4 reads (a) "parallel parking is permitted" as every location that is not under (b). The
  15 ft limit therefore applies at every location.
