# Plan — batch 09 (NRS 484B.450(1)(g)–(n))

These eight nodes share one duty: a vehicle shall not stop, stand or park at a listed place, with four `meets_duty` exceptions. Because the halt is prohibited, "stop" takes DEF-NRS-484A-260 (any halting). Stand and park are both kinds of halting. So the obligation reduces to `drv.motion.at_rest` and needs no passenger or loading carve-out. The exceptions are read the same way in every node, reusing the sibling mapping indexes:

- **Conflict with other traffic:** a queue directly ahead, or a closest-approach conflict with the `traffic` aggregate.
- **Compliance with law:** `required_by` with `halt` for `s`.
- **Police officer's direction:** a stop indication from a `police_officer` that governs s's region.
- **Official traffic-control device:** a stop sign, or a red indication, governing an approach to an intersection while s is at its stop point.

Each node carries `purpose standing_or_parking` with its halt/move scenario pair. `aggregates.jsonl` is empty: every term resolves to an admitted aggregate or an ontology atom. All eight nodes print `accept`.

**NRS_484B_450_1g (approach to a roadside signal)**
- **Decision:**
  - The place is within the literal distance of a signal head whose `dev.mounting` is `roadside` and which lies ahead along the designated direction of the carrier s occupies.
  - "Traffic-control signal" follows DEF-290 (alternately directs stop and proceed). It therefore takes traffic, pedestrian and railway-crossing heads, but not lane-control signals.
- **Reason:** "upon the approach to" describes position on the carrier relative to the head, not s's heading. "located at the side of a highway" is exactly what `dev.mounting` records.
- **Reversal signal:** reverse this if a reviewer or source reads "approach" as a measured approach zone ending at a stop line, or reads DEF-290 as covering lane-control signals.

**NRS_484B_450_1h (safety zone)**
- **Decision:**
  - The "adjacent curb" is a road edge on the zone's own side of the highway, with no centre line between them.
  - "Between" means s is abreast the zone, with the zone and the curb on opposite sides of s.
  - "Points on the curb opposite the ends" are reached with a Euclidean combination: the along-carrier gap beyond the zone's end, plus the ground distance to the curb, within the literal.
- **Reason:** the ontology has no "curb point opposite" atom. The along-gap and lateral offsets compose it without reading a gap as a distance.
- **Reversal signal:** reverse this if scenes record safety zones with no road edge on their side, such as medial islands with curbs on both sides. In that case the adjacency rule picks the wrong edge.

**NRS_484B_450_1i (railroad)**
- **Decision:**
  - The place is within the literal distance of a `st.railway_track` of kind `railroad`. Streetcar tracks are excluded by DEF-200.
  - The device exception adds `dev.railway_signal_or_gate` (lights flashing, or gate lowering, down or raising) to the sibling's stop-sign and red-signal reading.
- **Reason:** this is a deliberate departure from rule 7's reuse of the 1a index. DEF-145 names devices "placed ... by a public authority or railroad". At this place the halt a device most often commands is the railroad's own crossing signal. Without it, a driver stopped short of the track for flashing lights would be read as violating.
- **Reversal signal:** reverse this if the library gains a rule that requires a halt at active crossing devices. That halt would then arrive through `required_by` (s6), and the railway device could be dropped from s8 to restore the shared index.

**NRS_484B_450_1j (fire station entrance)**
- **Decision:**
  - Two places:
    - near the `st.fire_station_entrance`, within the first literal;
    - on the opposite side of the highway, within the second literal of that same entrance.
  - "Opposite side" means the highway's centre line lies between s and the entrance across s's heading.
  - DEF-190's private-ownership condition on "driveway" is not carried.
- **Reason:** the atom names the station's own driveway entrance. Requiring private ownership would leave publicly owned stations unprotected, which the words do not do.
- **Reversal signal:** reverse this if the scenes record highways without centre-line regions. The opposite-side test would then be undecidable, and a road-edge-based side test should replace it.

**NRS_484B_450_1k (excavation or obstruction)**
- **Decision:**
  - "Alongside or opposite" means a zero along-carrier gap to any `st.obstruction` on the same highway.
  - The standard "would obstruct traffic" is operationalized as the lateral clearance between s's body and the object being below `p.free_passage_width`. This is not a surrogate, and a `reading` narrowing records that only that width is read.
  - "traffic" in the standard is not claimed as an aggregate.
- **Reason:** the halt is judged on its geometry whether or not traffic comes.
- **Reversal signal:** reverse this if case law or a reviewer requires actual traffic to be impeded, or requires the width on the far side of the object to count. That would need the `traffic` aggregate and a different concept.

**NRS_484B_450_1l (double parking)**
- **Decision:**
  - The "vehicle stopped or parked" is another member of the vehicle aggregate, at rest under DEF-255's plain cessation of movement (not DEF-260's prohibited stop). It stands within `p.pull_over_edge_offset` of a road edge.
  - s is "on the highway side" when all three hold:
    - it overlaps that vehicle longitudinally;
    - it lies on the side away from that edge;
    - the lateral gap between them is below `p.free_passage_width`.
- **Reason:** the gap bound keeps a vehicle across the roadway from counting as "on the highway side".
- **Reversal signal:** reverse this if the scenes show vehicles stopped well off the edge, such as on a wide shoulder, being missed by the edge-offset test.

**NRS_484B_450_1m (bridge, elevated structure, tunnel)**
- **Decision:** the place is any overlap with `st.elevated_structure`, whose contract includes tunnels carrying the roadway. Both spans read the same atom.
- **Reason:** the atom's contract ("bridge, viaduct or tunnel carrying the roadway") covers every structure the words name.
- **Reversal signal:** reverse this if the ontology splits tunnels from elevated structures, or if a tunnel not carrying a highway appears.

**NRS_484B_450_1n (driveway, postal exemption)**
- **Decision:**
  - The place is within the literal distance of a `st.driveway_or_alley_entrance` of kind `driveway`, `private_road` or `property`. Alleys are excluded; public and private both count.
  - Subsection 2 lifts the duty for an `ru.official_vehicle` of kind `postal`, within the vehicle aggregate, when `fact.on_official_business` is declared true.
  - "Except as otherwise provided in subsection 2" is a `lifts_duty` exception carried as a scope-`none` residue, because its content is carried on s15 and s16.
- **Reason:** official business is not observable, so it is read as a declared fact rather than inferred from livery.
- **Reversal signal:** reverse this if the scene source cannot declare that fact. Postal vehicles would then always be read as non-exempt, and the exemption would need an observable reading of postal service.

## For the operator

- All eight nodes validate as `accept`. No parameter proposals, gaps or law-local aggregates were needed, and every parameter is already in the catalogue.
- Three choices deserve a reviewer's eye:
  - **1i:** the railway crossing device is added to the shared device exception. This departs from the sibling index.
  - **1k:** "would obstruct traffic" is read as a free-width test with no actual traffic required.
  - **1n:** the postal exemption depends on the scene source declaring `fact.on_official_business`. Without that declaration, postal vehicles are judged like any other.
- The 1a and LVMC 11.52.130(A)(11) mapping indexes were reused verbatim for the exception spans everywhere except 1i's device span.
