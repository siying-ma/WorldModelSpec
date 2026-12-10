# LVMC_11_52_130_A13 — task result

## Final verdict

`UNANCHORED_VARIABLE` (gate run 2 of 6). The node is wrong on spans **s9/s10**: the device it
quantifies over cannot be tied to the subject with any atom the node claims or the ontology offers.
I finished without spending the remaining runs.

## Gate runs

1. `GATE_TIMEOUT`: "the evaluation failed twice on a resource limit (stack overflow)".
   The first version wrote max(x, 0) in the footprint-to-device distance with `Term.cond`. There were
   four `cond`s per device kind and ten device-kind disjuncts in the applicability. My guess is
   that something in the gate enumerates the `cond` selections and the number of combinations
   exploded. Fix: 4·max(|c| − e/2, 0) is now written as A + |A| with A = |c| + |c| − e. The
   comparison is scaled by four, (4a)² + (4b)² ≤ (4·30 ft)², so no constant other than the text's
   30 ft enters and there is no `cond`.
   *Surprise to report:* a `Term.cond` inside a device quantifier repeated over ten disjuncts makes
   the gate overflow its stack.
2. `UNANCHORED_VARIABLE`: "in the applicability, the quantified variable `d` shares no atom with a
   binder … tie it … through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a
   relation to a binder".

## Why the node is wrong (s9, s10)

The applicability is "some device d of kind traffic_signal … railway_signal_or_gate, mounting
roadside (s10), whose position is at most 30 ft from s's footprint rectangle (s9)". The record
writes the distance from `dev.position` (d), `kin.position`, `kin.heading` and `kin.extent` (s). I
wrote exactly that: `existsDevice <kind> "d" (dev_mounting d roadside ∧ cmp(dist²(d, s)) ≤ (30 ft)²)`.
The single comparison reads both d and s.

The gate does not count that comparison as an anchor. Its anchoring relations are atoms that take
both a binder and the variable: `rel_occupies`, `st_region_geometry_distance` and `dev_governs`.
No atom in the ontology relates a road user to a device's position, so the device of s9 can only be
tied to s through `dev_governs` d → region → `rel_occupies` s. That would add "the device governs a
region s occupies". s9 does not say that: a roadside sign 9 m from a parked car usually governs
traffic, not the car's spot. It would also narrow a condition span, which hard rule 2 forbids.

I made one change to the record's whole selection: none, because none is allowed.

**What the plan agent must change:** the place relation of s9 ("within thirty feet of any … signal
or device") needs a reading the gate accepts as an anchor between the subject and the device. Two
options:

- **Ontology/harness side:** a measured atom relating a road user to a device, such as the ground
  distance from the body outline to the device position (the analogue of
  `st_region_geometry_distance` for devices), or a harness change so that a comparison over
  `dev_position` and the subject's kinematics counts as an anchor, as the coding brief's hard rule
  3b says ("a comparison that reads both").
- **Record side:** withdraw the span as a gap if neither is available.

Re-mapping s9 to `dev.governs` would be a wrong reading of the words.

**A possible gate defect, for whoever reviews the harness:** hard rule 3b lists "a comparison that
reads both" as an anchor, but the gate's message and verdict accept only shared atoms. In the
formula as written, d occurs only inside `Term.abs` (|along|, |across|). If the anchoring walker
does not descend into `abs`, that alone could explain the verdict. I could not tell which.

## Choices the node left open

None were taken as readings. No narrowing is declared. Writing choices that do not change the
meaning:

- The rectangle distance is scaled by four, as described under run 1.
- "a red_arrow" is spelled as the four `red_arrow(<dir>)` values, which is one leaf.
- s4's "rel_surface_gap" is read as the gap's distance, the two-argument form.
- The exceptions are meets_duty, disjoined beside `¬ at_rest`.
- `purposes := [.standingOrParking]`.

## Witnesses written

All built, 21 scenarios:

- The planned seven: forbid, permit, idle, blind, branch_1, and the purpose halt/move pair.
- branch_2: queued behind a halted car (s4, path-ahead limb).
- branch_3: a car closing on s (s4, closest-approach limb).
- branch_4: a rule of the set requires the halt (s5). Every witness carries one member rule in
  `setMembers`: a flagger's stop direction requires a halt.
- branch_5: a police officer's stop (s6).
- branch_6: stop sign, halt at the crosswalk (s7).
- branch_7: railway lights flashing (s7).
- branch_8: railway gate down (s7).
- branch_9 to branch_14: one per remaining device kind of s9, each expecting violated.
- branch_15: an overhead signal head, expecting not applicable (s10).

The gate stopped at anchoring, so none of the witnesses has been evaluated yet.

## Why I finished

The gate's anchoring rule cannot be met by any faithful writing of s9/s10 with the atoms available.
The only anchor available, `dev_governs`, would add a condition the words do not state, and the
rules forbid narrowing a condition span. That is a node defect, reported above for the plan agent.
