# Plan — batch 05 (stopping, standing and parking in specified places)

Eight laws, one node each; no concept records, no law-local aggregates (`aggregates.jsonl` is
empty). Every node binds one road user `s` of the admitted aggregate
`DEF-NRS-484A-320::vehicle`; "a person" is `ru.subject`, read through the vehicle's controlled
motion (agency reading). Each node declares the purpose `standing_or_parking`.

**Common reading of "stop, stand or park".** "Stop", when prohibited, is DEF-NRS-484A-260 ("any
halting, even momentarily"), so the prohibition is read as `drv.motion.at_rest`. Standing and
parking are narrower halts, so the stop prohibition covers them. The exceptions DEF-NRS-484A-260
attaches to "stop" travel with the word (rule 0c):
- **Avoiding conflict:** another member of traffic is in the path ahead within
  `p.queue_standstill_gap`, or approaches within `p.conflict_horizon` to below
  `p.conflict_clearance`.
- **A police officer's direction:** a `police_officer` stop direction governs a region `s`
  occupies.
- **A device's direction:** a stop sign or a red/yellow signal governs `s`'s approach carrier,
  with `s` within `p.stop_point_tolerance` of the marked entrance.

In the 450 lines the text states these exceptions itself, so each sits on its own span. In 460,
477 and 500 they are carried in the obligation element from the definition. These spans reuse
the mappings the earlier batches used for the same words in NRS_484B_450_1a/1g. Under all
three readings the exceptions excuse the halt whether it is a stop, a stand or a park. Read
literally, the standing and parking prohibitions would still catch a halt made in a queue,
which would be absurd.
*Reversal signal:* the operator rules that the standing and parking definitions are to be
applied without stop's exceptions.

**"In compliance with law"** (450 lines) is a `required_by halt` rule-set operator on `s`. These
nodes therefore declare no `requires` case.

## Nodes

**NRS_484B_450_1m.**
- **Decision:** applies while `s`'s footprint overlaps an `st.elevated_structure`, which covers
  "bridge, viaduct or tunnel". It reuses LVMC_11_52_130_A16's mapping of the same words.
- **Reversal signal:** a source that tells tunnels apart from bridges under another kind.

**NRS_484B_450_1n.**
- **Distance:** "within 5 feet" is a literal. It is read as the ground distance from `s`'s body
  to a `st.driveway_or_alley_entrance` of kind driveway, private_road or property. The kind alley
  is excluded, because an alley is a highway. The private attribute is not read: the law's words
  "public or private" widen DEF-NRS-484A-190.
- **Pointer to subsection 2:** "Except as otherwise provided in subsection 2" only points to the
  supplementary subsection of this same line. Its exception (a USPS vehicle on official
  business) is carried here directly, on its own spans:
  - **Postal vehicle:** `ru.official_vehicle` of kind postal, beside the vehicle aggregate.
  - **Official business:** the reused `fact.on_official_business`.
  - **Pointer words:** a residue of scope none.
- **Reversal signal:** the operator wants a separate node for subsection 2.

**NRS_484B_450_1o.** "Official traffic-control devices prohibit" is read through two kinds of
device:
- regulatory signs `no_stopping`, `no_standing` or `no_parking` that govern `s`'s region and
  whose conditions hold;
- curb zones of kind `no_stopping` or `no_parking`.

Each prohibition forbids the halt its defined word names:
- **Stopping:** any halt.
- **Standing:** `drv.motion.standing`.
- **Parking:** a halt, except one with a door open lasting at most
  `p.commercial_loading_dwell_time`. This reads DEF-NRS-484A-155's "temporarily ... loading or
  unloading of merchandise or passengers".

This is why the obligation span here also needs the standing and parking concepts, beyond the
index's plain `drv.motion.at_rest`.
*Reversal signal:* the ontology adds a curb kind or a sign code for standing prohibitions.

**NRS_484B_460.**
- **Applicability:** applies on a highway region on which lies a parking space with an angle
  device. Such a device is either an `angle_parking` sign that governs the space and whose
  conditions hold, or the space's official `angle_marking`.
- **Obligation:** a halt is lawful only in such a space with `s`'s heading aligned to the
  space's marked axis, within the proposed `p.parking_angle_heading_tolerance`.
- **When the axis counts as the indicated angle:**
  - where `angle_marking` is true;
  - where a governing sign's legend states no angle;
  - where the sign's legend angle is within the proposed `p.parking_angle_resolution` of the
    space's recorded angle.
- **Limit:** a sign legend angle that differs from the space's angle cannot be compared with a
  heading, because the formula language has no trigonometry. The verdict through that space is
  then unknown.
- **"Other than at the angle":** carried as a `meets_duty` exception.
- **Reversal signal:** an angle-valued heading measure in Core would let the legend angle be
  read directly.

**NRS_484B_477_1a.**
- **Ordinance:** "Unless otherwise provided by ordinance…" is the new assumption
  `asm.local_alley_ordinance` (lifts the duty). It follows the precedent of
  `asm.local_micromobility_ordinance`.
- **Place:** "in a business district" is `asm.in_business_district`; "within an alley" is
  `st.alley` with occupancy.
- **Loading goods:** "expeditious loading or unloading of goods" is a purpose reading: a door open
  during the halt, for at most `p.commercial_loading_dwell_time`. That parameter's convention is
  exactly the expeditious-loading bound.
- **Reversal signal:** a source recording cargo handling.

**NRS_484B_477_1b.**
- **Which alleys:** "in any other alley" is split so each part has one carrier:
  - "in any other": `asm.in_business_district` declared false;
  - "alley": `st.alley`.
- **Width condition:** the width left beside `s` is read across its heading. On each side it
  runs to the nearest road edge, cut short by any halted member of traffic or obstruction lying
  abreast. The larger side is compared with the 10-foot literal.
- **Reuse:** these are the atoms LVMC_11_52_050 uses for the same words, plus `kin.extent` and
  `st.obstruction`.
- **Reversal signal:** an alley-edge atom distinct from `st.road_edge`.

**NRS_484B_477_2.**
- **Decision:** "block the driveway or entrance to any abutting property" is read as `s`'s body
  lying within `p.curbside_feature_reach` of an entrance region of kind driveway, private_road or
  property. That parameter's convention is the distance at which a vehicle "stands in front of
  the feature".
- **Reversal signal:** a source recording the entrance's opening width, which would allow an
  occlusion test.

**NRS_484B_500.**
- **Decision:** the devices "erected at hazardous or congested places" are a `dev.zone_sign` of
  kind `hazardous_place` that does not mark a zone's end and whose conditions hold. The
  designated place is the travel region that sign governs.
- **Congested places:** the ontology has no separate kind, so `hazardous_place` is read as the
  designation these words make. This is disclosed as a status reading.
- **Reversal signal:** the operator says that kind excludes congested places. A
  `congested_place` zone-sign kind would then be filed as an atom gap.

## For the operator
- **New parameters (460):** `p.parking_angle_heading_tolerance` (ratio, 0.97) and
  `p.parking_angle_resolution` (deg, 5). Both need review.
- **New assumption:** `asm.local_alley_ordinance` (477-1a, 477-1b).
- **Stop's exceptions read across stand and park:** the reading of DEF-NRS-484A-260's exceptions
  as excusing standing and parking halts as well is a corpus-wide convention for these stopping
  prohibitions. Confirm or reject it once.
- **Zone-sign kind (500):** `hazardous_place` is read as covering congested places.
