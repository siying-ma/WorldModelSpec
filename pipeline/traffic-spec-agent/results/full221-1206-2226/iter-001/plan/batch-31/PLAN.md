# Plan — batch 31

**NRS_484B_587_1.** Decision: one node, applicable when a vehicle's footprint enters or leaves a controlled-access region while entrance or exit signs govern a ramp lane of the scene. It is compliant when the entry is made over a ramp lane governed by an `entrance` sign. A departure is compliant when, at the observation before it, the vehicle overlapped a ramp lane governed by an `exit` sign. "shall not drive a vehicle onto or from any controlled-access highway" is one obligation span, because a node carries exactly one. Reason: "onto or from" is an event at one observation, so `drv.position.enters_region` and `drv.position.leaves_region` carry it. The devices "giving notice" are read as a status condition, not as the manoeuvre. Reversal signal: the ontology gains an atom for the access points of a controlled-access highway. Or reviewers find that a departure should be judged at the leaving observation rather than at the one before it.

**NRS_484B_587_2a.** Decision: on a controlled-access region, a vehicle whose footprint overlaps a shoulder or median, or overlaps no lane with a painted marking, must be at rest. This is the `requires`/`halt` case `outside_marked_lane`, with the halt, drive and creep witnesses. "shall not drive" is a condition span read through `drv.motion.at_rest`, so s7 is the node's single obligation span. Exceptions:
- "Required by an emergency" lifts the duty through the reused `fact.emergency_at_hand`.
- Subsection 3 meets the duty for the 210(4) vehicles on a paved shoulder governed by a `shoulder_use_permitted` sign whose conditions hold.

The 210(4) list is carried as a definition reference (source NRS-484B-210-1, quoting the (a)–(f) list), with a `why` saying only the vehicle classes are borrowed. s9 names it in `source_spans` and claims the vehicle aggregate alongside the listed classes. The subsection 4 intro ("The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to:") is a residue with scope `none`. A `no_effect` entry against NRS_484B_210_1 was rejected because the span does not name that law by its own words.

Reason: "on a controlled-access highway" (s6) is mapped only to `rel.occupies` + `st.controlled_access`. This differs from the index mapping of the same words in NRS_484B_208_1, which also reads a lane. Here the lanes belong to the obligation span s7, and reading them in s6 would turn the condition into the duty.

Gore areas have no region atom, so they are read only as "no marked lane under the footprint".

Reversal signal: the validator rejects the cross-law definition source for the 210(4) list. Or the ontology gains a gore-area region.

**NRS_484B_587_2b.** Decision: the same frame as 2a. The duty: no `drv.lane.enters_neighbour_lane` between a ramp lane and a non-ramp lane across a marking of the origin lane on that side whose type is `solid` or `double_solid` and whose colour is white. Reason: the line that "separates" the two lanes is the marking on their shared side. `solid_broken` is not read as solid. "shall not drive" is a condition span, and the subsection 4 intro is the same residue as in 2a. Reversal signal: reviewers read `solid_broken` as solid on the side being crossed, or want shoulder crossings included.

**NRS_484B_600_1c.** Decision: speed is at most the value of every in-effect maximum, structure_maximum or zone speed limit sign governing the occupied region. The beacon reading comes from the ontology. Reason: "posted by a public authority" is a status reading of the sign. The "particular portion" is the governed region the vehicle occupies. Reversal signal: minimum signs should be excluded explicitly elsewhere, or advisory limits are added to the ontology.

**NRS_484B_600_1e.** Decision: an unconditional speed bound against the literal 80 mph. Reason: "In any event" adds no condition. Reversal signal: none expected.

**NRS_484B_603_1.** Decision: one surrogate node whose stopping-distance bound applies at every observation of a vehicle. The listed occasions are factors of that one bound, not separate triggers:
- intersection, crest and curve → sight distance;
- weather → surface deceleration and visibility;
- special hazards → conflicting road users;
- narrow or winding → lane margin and curve lateral acceleration.

Reason: the statute states a duty to keep speed safe by degree; it does not state a list of places. "Approaching a curve" is read through the sight distance at the vehicle's position and, once on the curve, through its curvature. The ontology carries no curvature ahead of the road user. "Legal requirements" and "due care" are read through the same bound. "Lower than the prescribed limits does not relieve" is a residue with scope `none`. Reversal signal: the ontology gains preview curvature, or reviewers want each occasion as its own node.

**NRS_484B_620_2.** Decision: speed is at most the in-effect maximum or zone limit on a region governed by a `speed_zone` zone sign. "Upon the road" is read through the reused `asm.within_city_limits`, negated: under DEF-NRS-484A-215 a road is a highway outside a city, so the node applies only where the trace declares the scene outside city limits. Reason: no observable atom separates a road from a street. Reversal signal: the corpus reads "road" as any highway, in which case drop the assumption.

**NRS_484B_627_1a.** Decision: the duty applies once the impeding situation has held for `p.slow_vehicle_pull_right_time` (new, 10 s). The situation: a moving traffic follower within its two-second headway, and the subject more than `p.impeding_speed_margin` (new, 4.5 m/s) below the posted maximum. It also needs one lane each way and enough paved width. The subject must then be on a paved shoulder on its right or within `p.pull_over_edge_offset` of the right edge. Reason: "impede" is operationalized by the platooning differential, measured against the posted limit. The compliance with NRS 484B.630 is a residue, since that section is outside the corpus. Reversal signal: there is no posted maximum (the verdict is then unknown), or the corpus adds 484B.630.

## For the operator

- **Two new parameters, both values to review:**
  - `p.impeding_speed_margin` = 4.5 m/s, from the HCM two-lane platooning differential.
  - `p.slow_vehicle_pull_right_time` = 10 s.
- **The 210(4) list** in 587-2a/2b is carried as a definition reference to NRS-484B-210-1.
- **`asm.within_city_limits`** is reused negated in 620-2.
- **"to drive (or operate)" is a trigger span** in 600-1c, 600-1e and 620-2, so that the speed comparison is each node's single obligation span.
- **NRS 484B.627(1)(a):** "extreme right side" is operationalized with `p.pull_over_edge_offset`. Its blind witness masks `rel.surface_gap` together with `kin.extent`, so Core cannot recompute the gap.
- **NRS 484B.603(1) is a surrogate:** its verdicts are evidence, not legal conclusions.
- **NRS 484B.630 is not in the corpus,** so the "comply with NRS 484B.630" clause of 627-1a is a residue.
