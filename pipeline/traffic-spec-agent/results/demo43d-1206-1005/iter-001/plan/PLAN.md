# Plan — NRS 484B.223(1)(b), NRS 484B.227(1)

No law-local aggregates (`aggregates.jsonl` is empty). Every aggregate claimed is admitted:
`DEF-NRS-484A-320::vehicle`, `DEF-NRS-484A-285::traffic`. No gaps.

## Concept `drv.lane.entering_adjacent_lane` (new)

**Decision.** This concept marks the start of a lane change. It holds at the observation where road user x's footprint starts to overlap lane m (it overlaps m here and did not at the observation before). At that observation x must also:
- overlap lane l, where m is l's left or right neighbour of the same direction (`st.lane_adjacency`);
- overlap no intersection;
- point along l: the cosine of the angle between x's heading and l's direction exceeds the formal `along_cosine`.

These conditions are the lane change exactly as the `st.lane_adjacency` contract defines it: a move into a same-direction neighbour, made while travelling along the lane and outside any intersection.

**Reason.** No catalogued concept denotes a lane change. The concept is one observation (an onset, read through `rises`), not an act over a stretch of time, so no `occasion` is needed.

**How it is built.**
- The heading-along test is a cosine *above* a bound. No accepted body computes that: `heading_against_carrier` bounds the cosine from below by the negative of its formal.
- The caller fills `along_cosine` with the catalogued `p.turn_heading_cos`, whose convention is the departure angle "beyond which a vehicle is turning rather than keeping or changing lane".

**Reversal signal.** Either of these would reverse the decision:
- the concept review finds that `rises` on occupancy misses lane changes on this source's sampling, for example a footprint that overlaps both lanes in no sample;
- an accepted concept appears that computes the heading-along cosine.

## `NRS_484B_223_1b`

**Decision.** One node. The obligation span is "must: (b) Not be moved from that lane until the driver has given the appropriate turn signal". The safety words are a separate `standard` span.

**Applicability.** All of these hold at the judged observation:
- lane l lies on a highway (`st.on_way`);
- l's same-direction lane count is at least the literal two;
- the lane marking on the side l shares with the lane moved into is painted (the ontology's reading of "clearly marked");
- `drv.lane.entering_adjacent_lane(x, l, m; p.turn_heading_cos)` holds.

**Obligation.** Two parts must both hold:
1. **Signal.** The signal of m's side (indicator or arm signal) shows at the onset and at the observation before it. This is written as φ ∧ ¬rises φ.
2. **Safety.** Every traffic road user occupying m is clear of x along x's heading. The clearance must be at least the follower's speed × `p.lane_change_headway`:
   - the clearance is the negative of `rel.longitudinal_overlap`, so a road user abreast of x never passes;
   - `rel.bearing` decides which of the two is the follower.

**Reading choices.**
- "ascertained" is an `observable_reading`, category `perception`: it is read through the outcome it secures.
- "the driver" is an `observable_reading`, category `agency`.
- **Not surrogate.** The safety standard only qualifies a concrete signalling duty.
- **"moved from that lane" is narrowed to a lane change.** A move onto a shoulder or bicycle lane, across the centre, or a turn at an intersection is not judged here. I read the clause's frame ("two or more … lanes for traffic traveling in one direction") as making the movement one between those lanes.
- **"Traffic" is claimed as the admitted aggregate.** In the law it qualifies the lanes. Here it also scopes which road users the safety bound reads.

**New parameter.** `p.lane_change_headway` is proposed, with a provisional value from lead/lag gap-acceptance studies. None of the following fit:
- `p.following_headway_*` are for following in one's own lane;
- `p.conflict_horizon` is defined for intersections;
- the closest-approach primitives cannot see a road user abreast at equal speed.

**Reversal signals.**
- A label check expects a shoulder pull-off without a signal to be `violated`. That would widen the act to departures onto non-lane regions, using the region and `prim.region_lateral_offset` for the side.
- The operator rules that a signal shown only at the crossing sample suffices. That would drop the "observation before" requirement.

## `NRS_484B_227_1_o1` — not re-emitted

The validator reports this node as already accepted. An accepted node is never re-planned, so I left it out of the blueprint. It stays as accepted: right-hand roadway read through `drv.motion.speed_along_carrier`.

## `NRS_484B_227_1_o2`

**Decision.** Obligation span: "and must not be driven over, across or within any dividing space, barrier or section".

**Applicability.** x is a vehicle whose footprint overlaps a highway h. On h lie a `median_or_divider` and two distinct roadways: the divided-highway definition, mapped to the same atoms as the mapping index uses.

**Obligation.** x overlaps no `median_or_divider` on h, unless at the same observation either:
- that median region carries the `opening` attribute (an opening or a crossover), or
- x overlaps an intersection on h.

The exception is `meets_duty`. "established by a public authority" is an `observable_reading`, category `status`.

**Mapping.** Unchanged from the index ("and must not be driven over, across or within …" → `rel.occupies`, `st.median_or_divider`). The only additions are `st.on_way` and `st.intersection`, which tie the median and the intersection to the divided highway.

**Reversal signal.** The source's `opening` attribute turns out to mark a whole median region rather than the opening itself. Then the exception would excuse crossings anywhere along that median, and the opening would need its own region.

## `NRS_484B_227_1_o3`

**Decision.** Obligation span: "or make any left turn, semicircular turn or U-turn".

**Why the earlier mapping changed.** The mapping index sends these words to the fenced concept `drv.motion.heading_left_or_reversed_from_carrier`. Its gate failure was an inline copy of `heading_across_carrier`. Its contract text is truncated in my inputs, so I cannot write a same-contract `_v2`. Instead, the words are mapped onto catalogued concepts only.

**Left turn.** Recognized on a roadway r of h that x overlaps, when all three hold:
- `drv.motion.yawing_left(x; p.yaw_rate_resolution)`;
- `drv.motion.heading_across_carrier(x, r) > 0`;
- `drv.motion.heading_against_carrier(x, r; −p.turn_heading_cos)`, which is the cosine below `p.turn_heading_cos`, so a lane change is no turn.

**U-turn / semicircular turn.** `drv.motion.turning_to_reverse(x; p.yaw_rate_resolution, p.reversal_heading_cos, p.reversal_turn_window)`. This carries the U-turn definition; a U-turn made in several movements is recognized by its last sweep (disclosed narrowing).

**Exception.** A turn begins before the vehicle reaches the opening or junction. The exception therefore holds where x overlaps an intersection, or an opening median region, of h within `p.turn_place_window` behind or ahead of the judged observation.

**Reversal signal.** Either of these:
- a coded witness shows a lawful left turn at a crossover flagged before x reaches the opening, even within the window: the window would then need to follow the turn's onset;
- the fenced concept's full contract becomes available, and a `_v2` calling `heading_across_carrier` would be preferred.

## For the operator

- **New parameter to review.** `p.lane_change_headway` (s) is proposed with a provisional value. It bounds the lead/lag clearance of a lane change under NRS 484B.223(1)(b).
- **Narrower reading of 223(1)(b).** "moved from that lane" is read as a lane change into a same-direction neighbour. Moves onto a shoulder are not judged by this node. If you want them covered, the node would read the shoulder region and the side from `prim.region_lateral_offset`.
- **Exception scope in 227(1).** The exception is read with every obligation of the line, as in the accepted o1. A median region's `opening` attribute is read as the opening or crossover itself.
