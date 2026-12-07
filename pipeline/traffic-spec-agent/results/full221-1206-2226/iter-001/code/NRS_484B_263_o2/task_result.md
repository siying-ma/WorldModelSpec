# NRS_484B_263_o2 — result

**Final verdict: OK** (10 witnesses, 9 names, composes nothing)

## Gate runs
1. **VACUOUS**: the `rel_occupies s q` leaf in the not-a-ramp-lane test was redundant and did no work, and the exit direction (`enters_region s R`) had no witness. Fix: I removed that leaf. `q` is now tied to `T` by `same`. I also added `branch_6`, an exit from the through lane into the exit lane with a closing vehicle, which expects violated.
2. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (t2):** `s` occupies a `controlled_access` region `ca`, plus a `ramp_lane` region `R` and a `lane` region `T` that is not a ramp lane. It is moving between them in either direction, written as `since (occ dst ∧ occ src) (enters_region s dst ∧ occ src)`.
- **Obligation (t4–t7):** `s` is at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), or there is no road user `v` that meets all of these:
  - `v` is not `s`.
  - `v` belongs to both the vehicle and the traffic aggregates.
  - `v` occupies a `controlled_access` region that `s` occupies, and it occupies a `lane`.
  - `v` approaches `s` within `p.yield_critical_gap` with a closest distance of at most `p.conflict_clearance`.
  - `v` approaches `s` within `p.conflict_horizon` with a closest distance of at most `p.conflict_clearance`.

## Choices the node left open
- "Not a ramp lane" is written as no `ramp_lane` region being the same as `T`, because no Boolean kind atom is available.
- The entry has to be recorded in the trace (a `since` over `enters_region`).
- No narrowings were declared.

## Witnesses
The planned five are `forbid`, `permit`, `idle`, `blind` and `branch_1`. I added:
- `branch_2`: the subject is at rest; expects compliant.
- `branch_3`: the vehicle is in the controlled-access region but in no lane; expects compliant.
- `branch_4`: the vehicle is in a lane but outside the controlled-access region; expects compliant.
- `branch_5`: the approaching road user is a pedestrian, not a vehicle; expects compliant.
- `branch_6`: an exit movement; expects violated.

`blind` masks `rel.occupies` as planned. That hides every road user's occupancy, not only the approaching vehicle's.

## Doubts (in node_report.json)
- **t5 has no independent effect:** with the reading's values, the 3 s horizon test (t7) implies the 5 s gap test (t5), so t5 never decides a verdict on its own.
- **Entry before the recording:** a straddle that began before the trace starts does not engage the rule.

## Why I finished
The gate returned OK on the second run.
