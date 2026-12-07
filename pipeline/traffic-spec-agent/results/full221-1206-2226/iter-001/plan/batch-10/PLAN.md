# Plan — batch 10: LVMC 11.52.130(A)(2), (4)–(9); LVMC 11.52.136

Eight nodes; no gaps, no new concepts, no law-local aggregates (`aggregates.jsonl` is empty).
Every node is `accept` under the validator.

## The lead-in shared by the 11.52.130(A) paragraphs

The seven (A)-paragraph nodes segment the shared lead-in as the sibling nodes of this iteration
(A1, A3, A10–A16) do, and they map it to the same atoms:

- **`(A) No person` → `ru.subject`.** It is an `observable_reading` of category agency: the duty binds
  the vehicle's controlled motion.
- **`a vehicle` → `ru.aggregate=DEF-NRS-484A-320::vehicle`.**
- **`shall stop, stand or park` → `drv.motion.at_rest`, `drv.motion.standing`.** This is the index
  mapping. "Stop" has two definitions, each with its own scope. DEF-NRS-484A-260 states the "when
  prohibited" scope, so it applies to these prohibitions. Its exception is restated by the law's own
  words, which carry it in full. Because a stand and a park are both halts, the node is violated
  wherever the vehicle is at rest.
- **`except when necessary to avoid conflict with other traffic`** →
  `drv.interaction.in_path_ahead`, `rel.surface_gap ≤ p.queue_standstill_gap`, the traffic aggregate,
  and the definition's "using any highway" (`rel.occupies` of `st.highway`). This follows the
  A1/A10–A16 reading, not A3's closest-approach reading. Reason: the ontology reads this exception
  through the subject's path, and a halted subject's closest approach measures others approaching it,
  which is not why its halt is necessary.
  - Reversal signal: a labelled recording where a halt is forced by a road user crossing *towards* the
    subject's path but not yet in it.
- **`in compliance with law` → `required_by halt`.** Because a node that reads a rule-set operator may
  not declare one, there is no `requires` case.
- **`or the directions of a police officer or a traffic control device`** is read from the source of
  the direction and the place it requires:
  - an officer's stop indication on the subject's region;
  - a stop sign, or a signal head showing a red or flashing-red indication, on the subject's carrier,
    with the subject within the stop-point tolerance of that carrier's entrance mark;
  - an active railway signal or gate on the subject's carrier.

  A device that is present but shows no indication is no direction to halt. Other halts that law
  requires (a school crossing warning, for instance) are reached through `required_by`.
  - Reversal signal: the operator names further devices whose instruction is a halt.

All three exceptions are `lifts_duty`. Each node declares the `standing_or_parking` purpose, and the
`purpose_standing_or_parking_halt` / `_move` pair checks it.

## Nodes

**LVMC_11_52_130_A2.**
- The fire lane is `st.curb_zone` of kind `fire_lane`, entered by footprint overlap.
- "Designated and posted … pursuant to the City's Fire Code" is a status reading: the posted zone is
  the evidence of the designation. The Fire Code is outside the corpus and adds no observable condition.
- "Attended or unattended" and "public or private property" are residues of scope `none`.
- Reversal signal: a recording with a posted fire lane that the source cannot record as a curb zone
  (a fire lane painted across a private lot). That would need an atom for a fire lane that is not at
  a curb.

**LVMC_11_52_130_A4.**
- The distance is the ground distance from the vehicle's body to any `st.fire_hydrant`, compared with
  a bound selected by the vehicle's location:
  - twenty feet where angle parking is permitted. That means an `angle_parking` sign governing the
    occupied space, or a space whose `angle_marking` is true; it reuses the index mapping of
    LVMC_11_52_070.
  - twenty feet where no parking is permitted. That means a `no_parking` / `no_standing` /
    `no_stopping` sign whose conditions hold, or a `no_parking` / `no_stopping` / `fire_lane` / red
    curb zone.
  - fifteen feet everywhere else. This is the reading of "parallel parking is permitted": the code's
    ordinary curbside parking where neither of the other two holds.
- The selection is a `Term.cond`, so it is decided only where both bounds agree. An unobserved
  association therefore leaves only the band between fifteen and twenty feet unknown.
- The three "whether or not" spans are residues of scope `none`.
- Reversal signal: the operator holds that "parallel parking is permitted" needs a positive permission
  (a `parking_permitted` sign or a marked parallel space) rather than the absence of the others.

**LVMC_11_52_130_A5.**
- `st.obstruction` of kind `sidewalk_elevator_or_chute`.
- "In front of" and "within a space of five feet on each side" are read together:
  - along the carrier the subject occupies, `prim.region_gap_along` is at most five feet (zero means
    in front);
  - across the carrier, a bound of the rule's own: the ground distance is at most a new parameter,
    `p.curbside_frontage_reach` (one curb-lane width).
- Reversal signal: labels that count a vehicle in a second lane as "in front of" the chute.

**LVMC_11_52_130_A6.** "On or blocking a sidewalk" means footprint overlap with `st.sidewalk`, as in
the index mapping for "upon any sidewalk". A vehicle blocks a sidewalk only by standing on part of it.
- Reversal signal: a labelled blocking that has no overlap.

**LVMC_11_52_130_A7.**
- **The place.** The driveway is `st.driveway_or_alley_entrance` of kind `driveway`, `private_road`
  or `property`. Alley is excluded: an alley is no driveway.
  - The law's "public or private" overrides the ownership clause of DEF-NRS-484A-190.
  - "In front of or within five feet" is the A5 reading plus a plain five-foot ground distance.
- **The owner exception (`lifts_duty`).** It holds for the same entrance the place selects, when the
  source records that entrance as `private`, and with the new declared fact
  `fact.private_way_owner_or_invitee` (kind `permit`, subjects `user_region`).
  - "The parking of a vehicle" is read as any halt of that vehicle there. Reading it literally would
    let the controller park but forbid its briefer halt to load.
  - Reversal signal: the operator rules that a halt which is not parking stays forbidden to the
    controller.
- **The USPS exception from (B).** It is `ru.official_vehicle` of kind `postal` (index mapping from A1)
  with `fact.on_official_business` (reused).
  - "Paragraphs (1) and (7)" stays inside this exception span. It names this node's own paragraph,
    and A1 carries the same words.
- Branches 2 and 3 differ only in the fact; branch 4 shows that a public entrance is outside the
  exception.

**LVMC_11_52_130_A8.** `st.railway_track` of kind `railroad`. DEF-NRS-484A-200 leaves out streetcars.
The ground distance to the track outline (its outermost rails) is the distance to the nearest rail,
at most fifty feet. A halt that an active crossing device directs is excepted through span a6, as
branch_1 shows. Without that, every lawful halt before a crossing would violate this paragraph.

**LVMC_11_52_130_A9.**
- The entrance is `st.fire_station_entrance`, either within twenty feet, or on the opposite side of
  the way within seventy-five feet.
- "Public street or thoroughfare" covers any public way (`st.highway`), so the city-limit clause of
  the street definition does not restrict it.
- **"Opposite side" is read without a new atom.** The road edge on the same way nearest the subject
  must lie on the other side of the subject, across its heading, from the entrance
  (`prim.region_lateral_offset` of opposite sign). This works on one-way and two-way streets alike.
- **"Such station" is read as its entrance**, which is the station's place on the street the opposite
  side faces.
- Reversal signal: the operator holds that the station's whole frontage is meant. That would need an
  atom gap for a fire-station region; it would be filed as `st.fire_station`.

**LVMC_11_52_136.**
- "Shall park" → `drv.motion.standing` (index mapping of LVMC_11_52_050). DEF-NRS-484A-155 has a
  merchandise-loading exception, and it is read through the same open door (a purpose reading).
- The access aisle is `st.parking_space` of designation `access_aisle`. The conditions of
  DEF-LVMC-11-02-030 are read from that designation and marking (a status reading).
- Reversal signal: labelled loading through a rear cargo door, which `sig.door_open` does not observe.

## For the operator

- **New parameter:** `p.curbside_frontage_reach`, 3.5 m, one curb-lane width (A5, A7). It sets how far
  across the carrier a vehicle may stand and still be "in front of" a feature at the roadway's side.
- **New declared fact:** `fact.private_way_owner_or_invitee` (permit, user_region).
- **Readings to confirm:**
  - A4: parallel parking is permitted by default where no angle-parking or no-parking indication
    governs.
  - A7: the owner exception covers any halt, not only parking.
  - A9: "such station" is measured to its entrance.
  - A7 and A9 override the private-ownership clause of DEF-NRS-484A-190 by their own words ("public or
    private driveway"; "any fire station").
- **No gaps filed.** The cheapest change if a reading is refused is an atom gap, `st.fire_station`
  (A9).
