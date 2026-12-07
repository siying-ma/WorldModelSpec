# Plan — batch 01 (iteration 1)

Eight laws, ten nodes, five concept records. Every record passes the validator. One node,
`LVMC_11_16_020`, has an `atom` gap, so it will not be coded until the gap is resolved. No law-local
aggregates (`aggregates.jsonl` is empty).

## Concepts proposed

- `drv.motion.at_rest` comes from DEF-NRS-484A-255 ("complete cessation from movement"). Speed is
  read against a resolution tolerance. The table lists "stop" in 11.12.070(A) as ambiguous between
  DEF-NRS-484A-255 and DEF-NRS-484A-260. Each of those definitions states its own scope ("when
  required" / "when prohibited"). The stop here is required, so 255 applies by its own words, and no
  choice between the two is made. Reversal: the operator's precedence names 260 for this law.
- `drv.position.enters_region` is the entry event: occupancy of a region that the caller passes as a
  formal rises at this observation.
- `drv.interaction.follows` means the road user is directly behind another in the same lane, with
  headings aligned and nobody between them. Nodes of 11.12.080(A) and 11.12.080(B) both use it.
- `drv.road.yield_controlled_carrier` means a stop sign, a yield sign or a flashing-red head governs
  the carrier.
- `drv.road.priority_way_at` (intersection x, highway h): no carrier of h that enters x is
  yield-controlled, and some carrier of another way that enters x is. This is how the devices show
  a through highway (DEF-NRS-484A-275: given the right-of-way, entrances yield "in obedience to
  either an authorized stop sign or a yield sign, or other official traffic-control device"). The
  through-highway reading is shared by 070-A, 070-B and 040. It is a concept with region formals,
  never a region the concept finds for itself. Reversal: the operator wants through-highway status
  carried as a map-record fact or an assumption instead of read from the devices.

## Nodes

**LVMC_11_12_070_A_o1 (stop at the entrance).** One of two obligations in (A). The text says "as
required by this Code" and names no rule, only the Code as a whole. So it is a `required_by halt`
rule-set on the subject: at an entrance to a through highway, wherever some rule requires the
subject to be at rest, it is at rest. The words fix the timing by reference to the Code, so this is
not the approach-search convention. The node reads a rule-set operator, so it declares no
`requires` case. Risk: `requiredBy` stays unknown until the library has a rule that declares a
`requires halt` case, for example a stop-sign rule. The forbid and permit witnesses depend on one.
Reversal: the gate reports the witnesses undecidable because no such case exists in the library.

**LVMC_11_12_070_A_o2 (yield on entering).** Judged at the subject's entry into x from a
yield-controlled carrier, with some highway h the priority way at x. Yielding means not entering
while either of these holds:
- (a) a vehicle that came from a carrier of h is still in x; or
- (b) a vehicle on a carrier of h that enters x is an immediate hazard.

"Immediate hazard" is operationalized by gap acceptance: distance to x ≤ speed × `p.yield_critical_gap`
(proposed). This is not a surrogate, because the standard qualifies a concrete duty. A conflict
after the subject has entered is disclosed as a narrowing that this node does not judge. Reversal:
a labelled entry where the conflict arises only after entry and the labeller calls it a failure to
yield.

**LVMC_11_12_070_B.** There is one obligation: through-highway traffic yields. "Said driver having
so yielded" refers to the yield in (A). It is composed as `compliance` with `LVMC_11_12_070_A_o2`
(subject ↦ v), read under `since` at v's entry together with `ruleApplies`. So v counts only while
it remains in x after entering from an entrance and having yielded. "about to enter or cross" is an
imminent movement, so it is read by the movement under way (observable_reading `intention`). "may
proceed" is a permission to the other driver and does not change this node's duty, so it is a
residue with `scope: none`. I did not add a separate permission node because no node of the batch
reads it. The node waits on `LVMC_11_12_070_A_o2`. Reversal: some node needs a `permits` case for
proceeding after yielding; that would require a permission node.

**LVMC_11_12_080_A.** This is a surrogate: "reasonable and prudent" is the whole duty. The
following gap must be at least:
- the subject's speed × a headway chosen by surface condition (ice > wet > dry), plus
- the closing speed × `p.following_closing_time`.

The speed of both vehicles enters by degree. "traffic upon the street" is a named factor that no
contract carries as a degree, so it is disclosed as a narrowing. The admitted `traffic` aggregate is
not claimed, because no road user of it is read. The empty supplementary "(C)" is covered as
boilerplate. Reversal: a reviewer requires the traffic factor to be read, for example as a density
term.

**LVMC_11_12_080_B.** The subject is either a truck (aggregate) or a `ru.vehicle_combination` that
is in the vehicle aggregate. The node applies while the subject is travelling on a roadway (not at
rest). "Whenever conditions permit" is operationalized as having followed the same road user for
`p.space_opening_time`. "Sufficient space … without danger" is a surrogate: gap ≥
`p.overtaking_vehicle_length` + speed × `p.overtaking_reentry_headway`. With no road user ahead,
the duty is met. Limitation: a drawing vehicle that the source tracks separately from its trailer
carries no "draws" relation, so it is judged only when it is a truck. Reversal: the operator adds a
drawing relation.

**LVMC_11_16_020 (gap).** This is one duty (≤ 15 mph) with three alternative conditions. "Such prima
facie limit also shall apply" only attaches the second sentence's conditions to the same limit, so
it is a residue with `scope: none`. The conditions:
- The school zone is read from the school zone sign (status).
- School hours on session days is `asm.school_in_session_hours`.
- School grounds and lots is `asm.on_school_grounds`, a premises class.
- The second sentence needs grounds that adjoin the zone, are not separated by a barrier, and are
  in use by children. No atom has a grounds region, a relation between it and a street, or a
  separation attribute. This is filed as an `atom` gap (`st.school_grounds`) on s9–s11.

The node is not coded until the gap is resolved.

**LVMC_11_16_030.** The 15 mph limit applies while the subject occupies a crossing x and its track
t, when the view was obstructed at some observation within 100 ft of x during an approach that
continued unbroken to x (`since`). Obstructed means either:
- sight distance shorter than the distance to x (view of the crossing), or
- `st.sight_along_way` to t below 400 ft (both directions; the atom takes the smaller).

The exceptions lift the duty when a railroad flagger, or a crossing device that is not indicating a
train, governs the region the subject occupies. "Clearly visible" is operationalized with
env.visibility and sight distance ≥ `p.crossing_signal_visibility_distance`. "such railway" is read
as the track the subject's footprint overlaps on x; no relation atom ties a track to a crossing.
"steam, electric or any other motor railway" is a residue with `scope: none`. Reversal: the
operator adds a crossing–track relation.

**LVMC_11_16_040.** This has the same structure as 030. The view along each other way that meets at
x must be ≥ 100 ft. The view along the subject's own way is the view of x. "or street or highway"
is a residue with `scope: none`, because the condition is stated only of "such intersection". There
are two exceptions:
- the subject arrived on the priority way (through street);
- x is traffic-controlled: a signal governs x or an approach to it, or an approach is
  yield-controlled.

**LVMC_11_16_060.** The 25 mph limit applies on any highway. It is lifted where a maximum,
structure-maximum or zone speed limit sign that is in effect governs the occupied region and states
a different value. "in effect" follows the beacon reading. "as set forth in this Title" is read as
the posting's legal status, evidenced by the sign (status). Reversal: the operator reads "this
Title" as a rule-set operator.

**Subject classes.** 020 and 060 have no subject word, so they use `ru.subject`. 030 and 040 read
"the driver" through DEF-NRS-484A-080 ("drives … a vehicle") and claim the vehicle aggregate. The
validator accepted this. Reversal: the selection role rejects the vehicle aggregate for those laws.

**"prima facie".** Every speed limit carries a reading narrowing: speed above the limit is read as
violated, and the rebuttal is not modelled.

## For the operator

- Gap `st.school_grounds` (LVMC_11_16_020 s9–s11): a school-grounds region with the streets it
  adjoins and a barrier-separation attribute. It blocks LVMC-11-16-020.
- New assumptions: `asm.school_in_session_hours`, `asm.on_school_grounds`. They are declared per
  trace, so a trace that runs in and out of school grounds cannot be stated precisely.
- New parameters to review: `p.halt_speed_tolerance`, `p.yield_critical_gap`,
  `p.following_heading_tolerance`, `p.following_time_headway_dry` / `_wet` / `_ice`,
  `p.following_closing_time`, `p.space_opening_time`, `p.overtaking_vehicle_length`,
  `p.overtaking_reentry_headway`, `p.crossing_signal_visibility_distance`.
- `LVMC_11_12_070_A_o1` depends on the library having a rule that declares `requires halt` cases.
  The obvious ones are stop-sign rules.
- The `(A)`/`(B)` paragraph labels of 080 are covered inside the subject span, and the empty
  supplementary `(C)` is covered with a leading space. The bare label also occurs inside the display
  mark, so a bare-label span is rejected.
