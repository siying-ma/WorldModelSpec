# LVMC_11_40_140_o1 — task result

## Final verdict

**CHECK_FAIL** (1 gate run of 6). The gate's check is right: the record has a mapping defect, so I
stopped and am reporting it here instead of hiding the copy in a rewritten form.

## Gate runs

1. **CHECK_FAIL**:
   ```
   applicability.and[1].body.and[1].body.or[1]: inline body of accepted `drv.position.leaves_region`;
     claim and call that concept with these arguments and parameters instead of copying its formula:
     {'s': {'var': 's'}, 'r': {'var': 'e'}}, {}
   obligation.body.implies[0].and[1].body.or[1]: (same)
   ```
   I made no change after this run (see below). I also ran `gate --help` once by mistake. The hook
   refused it, so it did not run the gate.

## What was written

- **Class of `s` (s1):** the three `ru_aggregate` atoms, joined with `or`.
- **Applicability:** `asm.in_business_or_residence_district`, and some `sidewalk` region `w` with
  `drv_position_enters_region s w` (s5), and some `driveway_or_alley_entrance` region `e`
  (s3) that the footprint occupies **at the judged observation or at the one before**. The record
  states this condition in its applicability. I wrote it as
  `rel_occupies s e ∨ rises (¬ rel_occupies s e)`.
- **Obligation:** for every sidewalk `w` selected as in the applicability (rule 3c; "each entry …
  owes its own halt"), `onceWithin .path p.stop_point_tolerance s (drv_motion_at_rest s
  [p.halt_speed_tolerance] ∧ ¬ rel_occupies s w)`.
- **Witnesses:** forbid, permit, idle, blind and branch_1, plus three added branches:
  - branch_2: the entrance is occupied only at the observation before the entry; the rider is an
    electric bicycle.
  - branch_3: the rider halts only once it is already on the sidewalk.
  - branch_4: the assumption is declared false.

  The gate never reached the witnesses.

## The node is wrong: span s3 (with the applicability's "or the one before")

- **What the record says.** The applicability requires the footprint to overlap the entrance "at
  that observation or the one before". The part "at the one before, not at this one" is exactly the
  accepted concept `drv.position.leaves_region(s, e)`, the falling edge of `rel.occupies`. The gate
  recognised my formula as that concept's body and requires the concept to be claimed and called.
- **Why I can't fix it in Lean.** s3 claims only `rel.occupies` and `st.driveway_or_alley_entrance`.
  - Calling `drv_position_leaves_region` would use a name the node does not claim (UNCLAIMED_ATOM).
  - Inlining its body is refused (CHECK_FAIL).
  - Dropping "or the one before" would narrow a trigger span, which rule 2 forbids. It would also
    lose the case where the rider has just left the entrance at the sidewalk's edge (the
    branch_2 geometry).
  - Re-encoding the same previous-observation test through another operator would be the same copy
    of the concept, only disguised.
- **What planning must change.** Add `drv.position.leaves_region` to the `derived` list of the
  element for s3. The applicability then reads
  `∃ e : driveway_or_alley_entrance, rel_occupies s e ∨ drv.position.leaves_region s e`.
  Alternatively, restate the applicability without the observation-before clause, if planning
  judges that reading adequate. With the claim added, the rule and witnesses as written need only
  that one leaf swapped in both formulas.

## Choices the node left open

None. No narrowing was declared.

## Why I finished

The first gate run showed that the node's claims cannot carry its own applicability. A claimed
concept missing from the node is a defect for planning to fix, not one to work around in Lean.
