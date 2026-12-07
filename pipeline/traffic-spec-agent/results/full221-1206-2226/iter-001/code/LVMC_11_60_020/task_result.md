# LVMC_11_60_020: task result

## Final verdict
`WITNESS_FAIL`: `branch_1: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]`.
The node is wrong: its planned scenario `branch_1` can't be met under the run's reading. I ended the session there.

## Gate runs
1. On the untouched skeleton: `DECLARATION_MISMATCH` (`purposes [] ≠ ['standing_or_parking']`). This run was not counted. I added `purposes := [.standingOrParking]` when I wrote the rule.
2. On the full rule and 15 witnesses: `WITNESS_FAIL`, on `branch_1` only. All other witnesses gave their expected verdicts: forbid, permit, idle, blind, branch_2 to branch_9 and the two purpose witnesses. No build, check, anchoring, claim or vacuity defect was reported.

## How the rule is written (the record's reading; no narrowing was declared)
- **Class (s1, s3):** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - Either some `curb_zone` z with `rel_occupies s z`, `st_curb_zone_kind z bus_stop`, and ¬`ru_aggregate s DEF-NRS-484A-030::bus` (s5, s8, s4).
  - Or some `curb_zone` z with `rel_occupies s z`, `st_curb_zone_kind z taxicab_stand`, and ¬`ru_aggregate s DEF-LVMC-11-02-140::taxicab` (s7, s8, s6).
- **Obligation (s2):** `¬standing(s) ∧ (at_rest(s) → excepted)`. Both concepts are called with `p.halt_speed_tolerance`. `excepted` is true when either of these holds:
  - Some road user u ≠ s is `in_path_ahead s u` and `rel_surface_gap s u ≤ p.queue_standstill_gap`.
  - Some `travel_region` r that s occupies is governed (`dev_governs`) by one of these:
    - a `human_direction` device with role police_officer and indication stop;
    - a `traffic_signal` showing circular_red, red_arrow(left/right/straight/u_turn) or flashing_red;
    - a `stop_sign`;
    - a `railway_signal_or_gate` with lights flashing, or gate lowering or down.
- **Extra witnesses:**
  - `branch_4` to `branch_8` each exercise one device limb: police officer, signal, stop sign, railway lights, railway gate.
  - `branch_9` is a trailer standing in a taxicab stand. It exercises the taxicab-exception leaf, because a trailer is the only vehicle class the reading decides is not a taxicab.

## Why the node is wrong (span s6, planned scenario `branch_1`)
- `branch_1` plans this: "A bus stands with its doors closed in a taxicab_stand curb zone: the bus is relieved only in a bus stop" → **violated**.
- To be violated, the applicability's taxicab-stand limb needs `ru.aggregate DEF-LVMC-11-02-140::taxicab` to be decided **false** for a bus.
- The run's reading classifies `DEF-LVMC-11-02-140::taxicab` with **no included class**. It leaves `ru.bus`, `ru.taxicab`, `ru.motor_vehicle` and every other motor-vehicle class **unresolved**.
- Under `ru.aggregate`'s contract (and `Core/Vocab/Atoms.lean: ru_aggregate`, read once for included and once for unresolved classes), a road user carrying an unresolved class is **unknown**, never false.
- So a bus, or any motor vehicle, in a taxicab stand makes the applicability unknown, and the verdict is unknown. The gate confirmed this: `aggregate_unresolved:DEF-LVMC-11-02-140::taxicab`.
- No honest scene can reach `violated` for a bus. Making the bus "not a taxicab" by another route, for example inferring it from the bus definition's "other than a taxicab", would write a fact the record doesn't state.

### What the plan must change (one of these)
- Re-plan `branch_1` so it shows the taxicab-stand limb with a road user the reading decides is not a taxicab (only `ru.trailer` is today, as `branch_9` shows), or expect `unknown` for the bus. Or:
- Revise the reading or admission of `DEF-LVMC-11-02-140::taxicab` so that the classes its definition leaves out (for example `ru.bus`, which DEF-NRS-484A-030 defines as "other than a taxicab" in its second limb) are classified **excluded** rather than unresolved.
  - Even then, `ru.taxicab` itself is unresolved ("properly licensed" can't be observed), so the taxicab-stand limb is only ever decided for vehicles excluded outright.

## Choices the node left open
- **"red_arrow of any direction":** written as the four `red_arrow(dir)` spellings in one disjunction. This is the same atom, so it counts as one leaf.
- **`rel_surface_gap`:** read without a component, which is the distance between the bodies, as the contract allows.
- **The excepting road user u:** must not be s itself (`¬ same s u`). That follows from the record's "some road user u other than s".

## Why I finished
The gate run passed every witness except the planned `branch_1`. The reading for `DEF-LVMC-11-02-140::taxicab` makes that witness impossible to reach. That is a defect in the node and plan, not something to fix in Lean, so I ended the session and reported it.
