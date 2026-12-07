# LVMC_11_16_060 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 11 names, composes nothing`).

## Gate runs
1. `OK` — the first submission of the rule and witnesses. No changes after it.

## The rule
- Class: `ru_subject s`.
- Applicability: `∃ highway h, rel_occupies s h` ∧ ¬posted. Here, posted is
  `∃ travel_region r, rel_occupies s r ∧ ∃ speed_limit_sign d, dev_governs d r ∧ kind ∈ {maximum, structure_maximum, zone} ∧ inEffect ∧ value ≠ 25 mph`.
- inEffect: `∀ speed_limit_beacon b, dev_governs b r → definedWhen (∀ speed_limit_sign d2, dev_governs d2 r → same d2 d) (flashing b)`.
  If no beacon governs the region, the limit is in effect. If beacons govern it and `d` is the only sign there, the limit is in effect only while they flash. If two or more signs govern it, the result is undecided, as the record states.
- Obligation: `kin_speed s ≤ Units.mph 25`.

## Choices the node left open
- In the record, "undecided where two or more such signs govern a region a beacon governs" sits next to "that sign is the only speed limit sign governing it". I read uniqueness over **every** speed limit sign, minimum signs included, which follows the second phrase. This is recorded as a doubt in `node_report.json`. No narrowing was declared.
- The sign kinds and the beacon are quantifier kinds (`existsDevice`/`forallDevice`). Highway and travel region are region-quantifier kinds.

## Witnesses
`forbid`, `permit`, `idle`, `blind` (dev.governs masked; the sign's `governsObserved := false`), `branch_1` (a 25 mph sign, so the value does not differ) and `branch_2` (a parking lot off the highway) are as the node plans them. I also added:
- `branch_3` (violated): a 45 mph sign and a dark beacon govern s's lane, and a 35 mph sign governs only the other lane.
- `branch_4` (not_applicable): the same scene with the beacon flashing and s at 15 m/s.

These two exercise the beacon leaves, the uniqueness pre-condition and the occupancy of the governed region.

## Why I finished
The gate returned `OK` on the first run.
