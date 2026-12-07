# Plan — batch 06 (LVMC 11.40.100 – 11.40.180)

Eight law lines, eleven nodes, two new concept records (`drv.interaction.abreast`,
`drv.interaction.wholly_behind`). No law-local aggregates, no gaps. The validator accepts every node
and concept.

Decisions that hold across the batch:

- **Subject spans are whole.** Each list "a bicycle, electric bicycle, or electric scooter" is one
  subject span. It claims the three admitted aggregates (`DEF-NRS-484A-025::bicycle`,
  `DEF-LVMC-11-02-082::electric_bicycle`, `DEF-LVMC-11-02-083::electric_scooter`), and the binder admits
  any of them.
- **"ride", "operate", "operator", "rider" are agency words.** Each is read through the device's
  controlled motion and disclosed as `observable_reading`/`agency`. Riding means the device is not at
  rest (`drv.motion.at_rest` negated, `p.halt_speed_tolerance`), the same reading the batch used for
  LVMC 11.38.030. *Reversal:* an operator ruling that walking a bicycle while moving is not riding. That
  ruling would bring in `ru.rider_posture`, and the `requires`/halt cases of 11.40.180(A)/(B) would be
  withdrawn.
- **Parameters already proposed by earlier batches are reused under the same name, value and
  convention:** `p.halt_speed_tolerance`, `p.following_heading_tolerance`, `p.stop_point_tolerance`,
  `p.pedestrian_yield_clearance`, `p.pedestrian_yield_horizon`. The bicycle parameters are new
  proposals.

## LVMC_11_40_100_o1 — keep to the right as practicable

- **Decision.** The obligation is the subject's lateral offset (`prim.region_lateral_offset`) from a
  road edge on its right (`st.road_edge`). That offset must be within `p.bicycle_right_edge_offset`
  while the subject rides on a roadway.
- **Standard.** "As practicable" bounds the distance. It is relieved while the subject passes alongside
  another road user (`drv.interaction.passes_alongside`), because the sentence itself expects passing.
  The catch-all is read only through these two (disclosed narrowing).
- **Not surrogate.** The standard qualifies a concrete position duty.
- **Reversal signal:** a labelled ride where an obstruction, or a lane too narrow to share, makes edge
  riding impracticable and the rule reports violated. That would add an obstruction-relief selector to
  the bound.

## LVMC_11_40_100_o2 — due care when passing (surrogate)

- **Decision.** "Due care" is the whole duty and a state-of-mind standard, so the node is a
  **surrogate**.
- **Reading.** Due care is read as the lateral surface gap of at least `p.bicycle_passing_clearance`
  while the subject passes alongside a vehicle.
- **Which vehicles.** The vehicle (`DEF-NRS-484A-320::vehicle`) is either standing or proceeding.
  "Standing" is the defined word (`DEF-NRS-484A-250`), carried whole by `drv.motion.standing`. So a car
  at rest with a door open (receiving passengers) is neither standing nor proceeding, and is out of
  scope (`branch_1`). Bicycles are not vehicles under NRS 484A.320, so passing another bicycle is out
  of scope. That is literal, not a reading.
- **Reversal signal:** the operator classifying the passed party more widely.

## LVMC_11_40_110 — not more than two abreast

- **New concept.** `drv.interaction.abreast(a,b)` is a state concept: overlap along a's heading,
  aligned headings, and a lateral body gap within `lateral_gap` (filled by `p.abreast_lateral_gap`).
  `drv.interaction.passes_alongside` cannot carry this because it requires a speed difference.
- **Rule.** The rule counts the moving riders of the three aggregates that are abreast of the subject.
  It is violated when one plus that count exceeds the literal `two`.
- **Exception.** "Paths or parts of roadways set aside for the exclusive use…" is
  `st.bicycle_lane_or_path` (`lifts_duty`).
- **Disclosed reading.** The rank is counted from the subject. In a three-wide rank whose outer riders
  are beyond the gap from each other, the middle rider is the one violated.
- **Reversal signal:** a labelled three-wide rank whose edge riders are expected violated. That would
  replace the count with a chain over the rank.

## LVMC_11_40_120 — use the available path

- **"Adjacent to a roadway".** This relates two regions. Per rule 0b it is read through a relation
  atom: the path and the roadway lie on the same highway (`st.on_way`). This is how the words are
  carried, not a narrowing.
- **"Usable" is the standard.** It reads as follows:
  - the path is within `p.bicycle_path_reach` of the rider's body (`st.region_geometry`);
  - it is not closed by a temporary traffic control device or a closing or riding-prohibition sign
    whose conditions hold;
  - the rider would not ride it against its designated direction (`drv.motion.moves_against_carrier`).
- **Obligation.** While the rider moves on the roadway outside an intersection, its footprint must
  overlap such a path. A bicycle lane in the roadway counts as "such path".
- **Reversal signal:** the operator ruling that a path outside the highway's boundary lines is
  "adjacent". That has no relation atom and would become an `atom` gap.

## LVMC_11_40_130 — reasonable and prudent speed (surrogate)

- **Surrogate.** The standard is the duty.
- **Factors.** Each factor is read by degree:
  - stopping distance: `p.bicycle_perception_reaction_time` plus braking at a surface-selected
    deceleration (`env.ice_or_snow`, otherwise `env.wet_road`, otherwise dry);
  - this is compared with the smaller of `st.sight_distance` and `env.visibility`;
  - lateral acceleration in a bend: speed² × `st.curvature` against
    `p.bicycle_lateral_acceleration_max`.
- **Place.** It is read at the roadway the subject occupies, which is the anchor the validator asked
  for.
- **Scope.** Only "a bicycle" is named, so electric bicycles and scooters are out of scope.
- **Reversal signal:** labels that turn on traffic density or pedestrians. Those factors are disclosed
  as unread.

## LVMC_11_40_140_o1 / _o2 — sidewalk crossing at an alley, driveway or building

These mirror LVMC_11_20_060_o1/_o2 (same mapping index entries, same assumption
`asm.in_business_or_residence_district`, same parameters).

- **"Such vehicle".** It refers back to the bicycle, electric bicycle or scooter. The NRS 484A.320
  vehicle aggregate excludes all three, so it is **not claimed**: claiming it would empty the rule.
  *Reversal:* the selection role insisting that the word claims the aggregate. The node would then never
  apply, and that would be reported to the operator.
- **"Stop" (ambiguous in the table).** The duty requires a stop, so it is `DEF-NRS-484A-255`, carried
  by `drv.motion.at_rest`.
- **o1 timing.** "Immediately prior" is the words' own timing. It is written as a `.path` window of
  `p.stop_point_tolerance` before the footprint enters the sidewalk, and that window claims
  `kin.path_length`.
- **o2 standard.** "As may be necessary to avoid collision" is operationalized by closest approach
  within `p.pedestrian_yield_horizon` to below `p.pedestrian_yield_clearance`. Yielding is read as being
  at rest during such a conflict (disclosed).
- **No `requires` case on o2.** The conflict depends on the subject's own velocity, so the case could
  not hold alike for a halt, a drive and a creep.

## LVMC_11_40_180_A — Fremont Street sidewalks

- **The place.** "On Fremont Street between Main Street and Seventh Street" is a map record of the
  sidewalk region. It is a new declared fact, `fact.lies_on_named_street_segment` (`map_record`,
  `region`). The id names the kind of fact, not the place; the meaning names the segment.
- **The posting sentence.** It directs the City, and the riders' prohibition stands whether or not the
  area is posted. It is a residue of scope `none`.
- **Case.** `riding_on_listed_sidewalk` requires a halt. Its halt, drive and creep witnesses are
  planned.

## LVMC_11_40_180_B — signed sidewalks and roadways

- **Which signs.** "Signs prohibiting the riding of bicycles, electric bicycles, or electric scooters"
  are `dev.regulatory_sign` of code `bicycle_ebike_escooter_prohibited`, which binds all three classes.
  Code `bicycles_prohibited` binds a bicycle subject only (`branch_1`, `branch_2`).
- **Which regions.** A sign is tied to the subject's sidewalk by `dev.governs_sidewalk`, and to a
  roadway or lane by `dev.governs`. In both cases its conditions must hold (`prim.conditions_hold`).
- **Readings.** The Director's authority and determination are the sign's legal status, read through
  its presence (`observable_reading`/`status`). "In the City" reuses `asm.within_city_limits`.
- **Pedestrians and traffic named in the determination.** "Pedestrian or vehicular traffic" names the
  grounds of the determination, not road users the rider's duty reads, so those aggregates are not
  claimed.
- **"Any other sidewalk".** It is carried as written by the sign's governance. A sign posted under (A)
  carries the same prohibition, so the two duties are cumulative.
- **Purpose and case.** Purpose is `device_instruction`, with its on/off pair. Case `on_signed_region`
  requires a halt, with its halt, drive and creep witnesses.
- **Reversal signal:** the operator ruling that "other" excludes the Fremont segment. That would add
  the negated map-record fact to the applicability.

## LVMC_11_40_180_C_o1 — yield to pedestrians on the sidewalk

- **Standard.** The standard span is "the right-of-way" itself. Its definition (`DEF-NRS-484A-210`)
  carries the danger-of-crash standard ("direction, speed and proximity"), operationalized by closest
  approach with the pedestrian yield parameters.
- **Obligation.** Being at rest during such a conflict.
- **Scope.** A scene with no pedestrian is compliant (`branch_1`).

## LVMC_11_40_180_C_o2 — audible signal before overtaking a pedestrian

- **Rule 4c duty.** Event: `drv.interaction.passes_from_behind(s,p)`. Act: `sig.horn` or `sig.siren`;
  a bell is within sig.siren's "siren, whistle or bell".
- **History bound.** The stretch the subject spent wholly behind p, ending at the latest such run, uses
  the new state concept `drv.interaction.wholly_behind`. That concept is the same notion the
  `passes_from_behind` contract uses, exposed so it is called and not copied. A signal once alongside
  is too late (`branch_1`).
- **`history_boundary`.** It expects `violated` when the approach began before the recording and no
  signal is recorded.
- **Disclosed narrowing.** A spoken warning is not carried, because no atom observes voice.
- **Reversal signal:** labelled passes with a spoken warning expected compliant. That would make
  "audible signal" an `atom` gap, proposing a `sig.voice_warning` row.

## For the operator

- **New parameters to review:**
  - `p.bicycle_right_edge_offset`
  - `p.bicycle_passing_clearance`
  - `p.abreast_lateral_gap`
  - `p.bicycle_path_reach`
  - `p.bicycle_perception_reaction_time`
  - `p.bicycle_braking_deceleration_dry`, `_wet` and `_ice`
  - `p.bicycle_lateral_acceleration_max`
- **New declared fact:** `fact.lies_on_named_street_segment` (map record for the Fremont Street
  segment of 11.40.180(A)). A map adapter must supply it for sidewalk regions. If it is not supplied,
  that node reports unknown on every sidewalk.
- **Surrogates:** LVMC_11_40_100_o2 (due care) and LVMC_11_40_130 (reasonable and prudent speed). Their
  verdicts are evidence, not legal conclusions.
- **Vehicle aggregate in 11.40.140.** "Such vehicle" refers back to devices that NRS 484A.320 excludes
  from "vehicle". The aggregate is not claimed on that word.
- **Voice warnings in 11.40.180(C).** A spoken warning cannot be observed, so the audible-signal duty
  counts only a horn or a bell as the signal. A rider who calls out instead is judged violated. An
  atom for voice warnings would close this.
