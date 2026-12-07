# NRS_484B_253_o1 — task result

## Final verdict: VACUOUS (node defect, reported)

## Gate runs (3 of 6)

I also tried one malformed command (the gate command with an extra argument). The hook refused
it and it did not run.

1. **CHECK_FAIL**: I had written "occupied the carrier at the previous observation" as
   `(occ ∧ ¬rises occ) ∨ rises ¬occ`. The checker read that as inline bodies of
   `drv.position.enters_region` and of the unclaimed `drv.position.leaves_region`.
   Fix: the previous occupancy at the entry is now `since(occ u x, occ u c ∧ ¬occ u x)`, and
   "since it came onto its carrier" calls `drv_position_enters_region`.
2. **WITNESS_FAIL**: no witness exercised the `positive` control of the permits case
   `left_turn_after_yielding`. The composed rule NRS_484B_413_2 was unknown on `permit`.
   Fix: the witnesses now sample every 10 ms so 413_2's heading-change step is met, the subject's
   yaw rate is observed as 0, and each lane is 1 of 1 in its direction so 413_2's lane-change
   limb is decided false. 413_2 is then not engaged, and the case holds on `permit`.
   I also added `branch_1` (violated): the opposing vehicle is already in the intersection with
   its speed unrecorded.
3. **VACUOUS**: every leaf of the meets_duty exception is flagged: the leaves of y
   (`ru_aggregate u`, `st_lane_enters e/e2`, `rel_occupies`, `enters_region`, the direction
   dot product, the gap comparison), of sg (`sig_turn_indicator left`, `sig_hand_signal left`,
   the carrier leaves), and ref (`rule NRS_484B_413_2`). All leaves of the duty itself pass, and
   every witness (forbid, permit, idle, blind, branch_1) returns its expected verdict.

## Why the node is wrong (spans y, sg, ref, mm; `exception_kinds`)

Rule 6 places a meets_duty exception beside the duty: `obligation = duty ∨ (y ∧ sg ∧ ref)`.
In this record the exception can never decide a verdict:

- **The duty:** no vehicle v ≠ s approaches from the opposite direction AND is within x or an
  immediate hazard AND is in conflict (closest approach within p.conflict_horizon, below
  p.conflict_clearance).
- **y ("having so yielded"), as the element maps it:** no vehicle v ≠ s approaches from the
  opposite direction AND is within x or an immediate hazard. This is the same condition without
  the conflict conjunct.
- **y implies the duty**, in three-valued logic too: where y is true, every candidate's hazard
  conjunct is false, so the duty is true. So `y ∧ sg ∧ ref` is true only where the duty already
  holds, and the disjunction equals the duty on every trace.
- **The sg and ref leaves cannot move any verdict**, under any witness or mutation. Where y is
  false the exception is false whatever the signal is; where y is true the duty already decides.
  The y leaves could only be "exercised" by a mutation that breaks y's own meaning.

The words support this. The signal ("having given a signal ... when and as required") is a
condition of the *permission* ("may make such left turn"), not a way of meeting the yield duty.
The signalling duty itself is NRS_484B_413_2's. In this node those words belong only to the
permits case, which the record already declares (`cases: left_turn_after_yielding`).

**What the plan agent must change:**

- Do not record y, sg and mm as `meets_duty` exceptions written beside the duty.
- Carry y, sg and ref (and their atoms `sig.turn_indicator`, `sig.hand_signal`, and the y atoms
  if kept) as the situation of the permits case `left_turn_after_yielding` only.
- Or, if the exception is meant to stay in the obligation, withdraw the sg/ref claims from it.
  They cannot affect this node's verdict, and the gate's adequacy rule will always reject them
  there.

I did not repair this in Lean. The files keep the record's form (`duty ∨ (y ∧ sg ∧ ref)` plus the
case), as the instructions require on VACUOUS ("do not delete the atom").

## Choices the node left open

- **Previous observation.** "The carrier occupied at the observation before its latest entry" is
  `since(occ u x, enters_region(u, x) ∧ since(occ u x, occ u c ∧ ¬occ u x))`. At the entry
  observation, the inner `since` reads exactly the preceding observation, because u is outside x
  there.
- **Carrier quantifiers.** Both carriers range over `travel_region` (st.travel_region claimed in
  c2) and are restricted by `st_lane_enters c x`.
- **"Since it came onto its approach carrier."** Read as
  `since(¬enters_region(s, c), left signal)`: a left signal at some observation after the
  latest rise of s onto c.
- **"Within the intersection or so close …"** Written as `occ v x ∨ distance ≤ speed · gap`, as
  the obligation text states.
- No narrowings were declared.

## Why I finished

The gate's VACUOUS verdict comes from the node's own structure: a meets_duty exception that the
duty entails, so its signal and composition leaves can never move a verdict. No witness can fix
this. Per the instructions this is a node defect, and the plan agent must fix it.
