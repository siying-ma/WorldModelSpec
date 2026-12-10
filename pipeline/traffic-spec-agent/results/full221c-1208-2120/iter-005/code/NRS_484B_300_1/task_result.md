# NRS_484B_300_1 — task result

## Final verdict: WITNESS_FAIL (gate budget spent; one failure cannot be fixed by the coder)

What failed in the last run:

- `no_effect 19`: in `no_effect_19_broken`, `NRS_484B_307_12a` is violated at no observation where it applies. **No trace can pass this check.** 12a is a permission: its obligation is `tt` and it is never violated. This is a defect in the node.
- `no_effect 1, 3, 5, 8, 11, 17`: in their `_broken` witnesses, the yield rules `NRS_484B_307_2a`, `3a`, `4a_o2`, `5a_o2`, `7a_o2` and `9a_o2` are never violated where they apply. The cause is unresolved (see below).

Every other witness passed the last run, including the `no_effect` pairs of 4a_o1, 5a_o1, 6a, 7a_o1, 8a_o1, 8a_o2, 8e, 9a_o1, 12b and the four pedestrian-only rules. These had all passed by run 4 and the last edit did not change them.

## The rule as written

- **Class (a3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a5, `lifts_duty`, negated):** not (some travel region `r` that `s` occupies is governed by a `human_direction` device whose role is `police_officer`). Any indication counts, as the record reads "otherwise directed".
- **Applicability (a2, the three `exception` compositions):** `.not (.ruleCase …)` for
  - `NRS_484B_307_8c` / `turn_on_red_after_stop`
  - `NRS_484B_307_8d` / `proceed_on_unchanging_red`
  - `NRS_484B_307_9b` / `proceed_on_unchanging_red_arrow`

  Each uses the map `s ↦ s`.
- **Obligation (a4 + a6):** `.lawful (.purpose .deviceInstruction) "s"`.
- **The a4 atoms** (`dev.governs`, `rel.occupies`, `st.travel_region`) are used in a5's selection. In the record they describe the same relation of a device instruction reaching `s`.
- **Choices left open:** none. No narrowing is declared, and the residues, operationalizations and other declarations are the skeleton's.

## The witnesses

- **Set members:** each witness's `setMembers` holds small device-instruction rules written in the witness file. They are: full stop at a stop sign, yield on a signal, arrow movement, no entry on red without a prior stop, remain stopped on red, stay on the highway under red, and no travel under a red X.
- **Branches beyond the plan:**
  - `branch_1`: the officer's direction.
  - `branch_2`: a motorcycle proceeding on an unchanging red, the case of 8d.
  - `branch_3`: the same under red with a green arrow, the case of 9b.

  `no_effect_12_complied` exercises the 8c case: a right turn on red after stopping, which lifts the "remain stopped" member.
- **Turning traces** are sampled every 50 ms, with the yaw rate observed at every sample.

## Gate runs

1. *(skeleton, not counted)* CHECK_FAIL: the compositions were not read. I wrote the rule and all witnesses.
2. *(accidental duplicate of 1, not counted)*
3. BUILD_FAIL: integer literals in the path tuples defaulted to `Nat`. I annotated them.
4. BUILD_FAIL: `List.range` did not resolve under `open TrafficSpec`. I used `_root_.List.range` (`upTo`).
5. WITNESS_FAIL:
   - The assumption id `within_city_limits` is ill-formed. I kept only `asm.within_city_limits`, and 8e then passed.
   - The six yield rules were not violated. I moved each conflict 0.3 s away, made the subject accelerate (+1 m/s²), and observed its engine, parking brake and gear.
   - 12a was not violated (impossible, as above).
6. WITNESS_FAIL: the same six yield rules and 12a. I rewrote the conflicts as 200 ms traces of 7–8 observations, where the centres close from 15–27 m to 1–3 m and the closest approach is 0.1–1.5 s ahead.
7. BUILD_FAIL: `upTo` was used before its definition. I moved it up.
8. WITNESS_FAIL: the same seven entries. The budget is spent.

## The six yield rules (unresolved)

Each of the six rules applies and is complied with in its `_complied` witness, where no other road user is present. In each `_broken` witness:

- The subject is a car on lane 11, the approach governed by head 40, which shows the rule's display. For 2a, 3a and 5a_o2 the display rises at the second observation.
- It drives at 10–15 m/s, accelerating at +1 m/s², so it is neither at rest nor braking.
- It closes on another road user that is within the place each rule names, for its whole run:
  - a pedestrian within crosswalk 16, which records itself as marking lane 11's entrance;
  - or a pedestrian, or a southbound car, within the intersection.
- The closest-approach centre distance is about 0 m. The time to it falls from 1.5 s to 0.1 s.

By each rule's contract the duty should be violated there. Two runs with different geometry and sampling gave the same result, so the cause looks like something in these library rules or in a concept they call (`drv.motion.at_rest`, the closest-approach conditions, the "footprint within" reading). The contracts do not let me see which. The repair or planning session should evaluate these six rules on the `_broken` traces in `library/TrafficSpecWitness/NRS_484B/NRS_484B_300_1.lean`.

I wrote no `dependency_defect.json`: I cannot name the concept or show a contract verdict that it breaks.

## Why I finished

The gate budget is spent. Independently of that, the node is wrong on span a2, `no_effect` entry 19 (`NRS_484B_307_12a`, reason `cumulative`):

- **Why it fails:** 12a is a permission, with obligation `tt`. The gate's cumulative check needs the composed rule to be violated in the `no_effect_19_broken` witness, and a permission is never violated. The plan's own narrative says so ("A permission is never violated. On the nearest trace: … NRS_484B_307_12b … is violated").
- **What the plan must change:** pick the `no_effect` treatment for a permission that the gate can verify. For example, file it so that the witness pair shows 12a applying in a compliant scene and 12b violated in the neighbouring red-X lane; or drop the entry, since 12b, entry 20, already covers the device instruction.

As it stands, no coding of this node can reach `OK`.
