# Connectivity endpoint domain

`st.lane_connectivity` describes a lane's successor lanes. Its relation is false
when either endpoint is observed not to be a lane. A lane's unobserved successor
list remains unknown; an observed empty list remains false. An absent region or
an uncertain lane classification is not evidence of a non-lane endpoint.

The formula dispatcher now applies this domain before reading the successor
list. It uses no direction threshold and adds no inferred connection, neighbor,
carrier direction or intersection occupancy. The change does not rewrite the
stored successor lists or change `st.lane_adjacency`.

This matters to a departure concept whose target can be a shoulder or bicycle
lane/path: checking that the target does not lead back into the origin must not
demand a lane-successor record on a known non-lane target. A geometry-derived
lane-to-shoulder departure with the origin's successor list observed previously
returned unknown for this reason. The same known departure now returns true.

## Accepted-record impact

- Calls between lane endpoints have the same value and unknown reasons as before.
- Calls with a known non-lane endpoint now return false. Their negation can
  consequently become true; this is supported by the relation's domain, not by
  treating a missing list as empty.
- A call with no known non-lane endpoint still reads the original successor list;
  unobserved connectivity and absent regions are not defaulted to false.

Copied records and their callers must pass the existing re-gating step after a
Core change. Witness changes in the non-lane group require a semantic review;
expected results must not simply be changed to fit the new output. The current
debug package's 28 rules and 14 concepts are checked together on their original
witnesses, plus geometry-derived departure controls. Its generated rule and
concept source files are unchanged; the Core correction is separately disclosed.

## Larger runs

This is a shared Core correction for subsequent fresh runs, rather than a rule
special case. The workspace has no generated full256 library to certify yet.
Before a full256 result is accepted, re-gate inherited records, run generation
against the corrected Core and audit the final dependency graph and real-data
results. Connectivity, adjacency, local carrier direction and intersection
occupancy remain distinct observations; this fix does not supply missing ones.

For any new adjacency/departure reading, verify geometric controls for genuine
lateral movement, longitudinal continuation, intersection crossing, and missing
evidence. Non-connectivity alone does not prove geometric adjacency. A crossing
control that omits its actual intersection is an incomplete-map stress test,
not by itself a semantic counterexample on a complete, consistent map.
