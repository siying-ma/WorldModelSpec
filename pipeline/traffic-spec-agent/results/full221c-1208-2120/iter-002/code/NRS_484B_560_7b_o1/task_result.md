# NRS_484B_560_7b_o1 — task result

**Final verdict: OK** (7 witnesses; gate note: "reported, not judged: 2 witness(es) not decided with
the run's library as the rule-set members").

## Rule as written
- Class of `s` (c2): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (c6): `existsRegion railway_crossing x (st_railway_crossing_kind x railroad ∧
  (rel_occupies s x ∨ st_region_geometry_distance s x ≤ p.crossing_queue_reach))`.
- Obligation (c3/c4): `lawful (purpose deviceInstruction) s`, as the record's rule_set states.
- c5 (sibling) not carried. No narrowings of my own; residues, operationalizations etc. untouched.

## Witnesses
One member rule in `setMembers` (purpose deviceInstruction): on a roadway a stop sign governs and
occupying a railway crossing, `s` has halted at some earlier observation (`since tt (speed = 0)`).
- forbid (violated): drives through the railroad crossing at 12 m/s.
- permit (compliant): halts 2 m short, then crosses.
- idle (not_applicable): runs a stop sign at an intersection; no crossing in the scene.
- blind (unknown): forbid with `st.railway_crossing` masked.
- branch_1 (not_applicable): crossing of kind streetcar.
- branch_2 (compliant): halts 2 m short and stays — at the crossing only through the queue reach
  (exercises the distance leaf).
- branch_3 (violated): forbid with `st.region_geometry` masked — at the crossing only through
  `rel.occupies` (exercises the occupancy leaf).

## Gate runs
1. WITNESS_FAIL — ran too early, before the scenes were written (empty scenes). Then wrote the witnesses.
2. WITNESS_FAIL — the stop sign governed the crossing region, but a device may only govern travel
   regions or intersections. Added a roadway (region 12) for the sign to govern and changed the
   member rule to match. branch_3 also failed: when occupancy is observed, every structure needs a boundary.
3. WITNESS_FAIL — branch_3 (s with no extent) failed: a track whose occupancy is observed needs a
   footprint. Changed branch_3 to mask `st.region_geometry` instead.
4. OK.

## Choices
- Wrote `st.railway_crossing` "kind railroad" as a `railway_crossing` region quantifier plus the
  `st_railway_crossing_kind` accessor; `st.region_geometry` as `st_region_geometry_distance`.
- Observation (recorded as a doubt in node_report.json): if the geometry is observed, `rel.occupies`
  implies distance 0, so the occupancy disjunct only decides the result when the geometry is not
  observed.

## Why I finished
The gate returned OK.
