# LVMC_11_30_130_o3 — task result

**Final verdict: OK** (6 witnesses, 10 names, composes nothing).

## Gate runs
1. OK — first run, on the files as first written. No further edits.

(One shell call before it was refused by the hook. It was a placeholder `echo`, not the gate, and it did not count as a gate run.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is a road user `k` with `ru_child k`, `k` occupies some `roadway` region (`existsRegion "roadway" r`, `rel_occupies k r`), `rel_visible s k`, and either
  - (`prim_closest_approach_within s k horizon` and `prim_closest_approach_distance s k horizon < clearance`), or
  - `rel_contact s k`.
- Obligation: (`drv_motion_at_rest s` with the halt speed tolerance, or `kin_accel_longitudinal s ≤ −conflict_response_deceleration`), and for every `k` that is a visible child on a roadway, `¬ rel_contact s k`.
- a1 is the node's residue and has no formula. Narrowings: none.

## Choices the node left open
- **"No such child" in the obligation.** The obligation repeats the applicability's choice of child: child class, on a roadway, visible from s. It leaves out the conflict part (`closest approach ∨ contact`). The reason: with "not in contact" as the consequent, `(A ∧ (C ∨ contact)) → ¬contact` is logically the same as `A → ¬contact`. So the set of children is the same. Keeping that part would only add leaves that no witness can ever move. I recorded this as a doubt in `node_report.json`.
- **Witnesses.** Beyond the four planned ones I added two:
  - `branch_1` (compliant): the subject is at rest while a child approaches in conflict. This exercises `drv.motion.at_rest`.
  - `branch_2` (violated): the subject is at rest with a visible child against its front. The bodies overlap and there is no approach, so the rule applies through contact alone and is violated by that contact. This exercises both `rel_contact` leaves.
- **Speeds.** The forbid narrative's "9 m/s" is ambiguous. I gave the 9 m/s to s and had the child run at 3 m/s; the closest approach is about 0.95 m against a 3 m clearance.

## Why I finished
The gate returned OK on the first run, and the node did not look wrong to me.
