# LVMC_11_22_050 — task result

**Final verdict: OK** (7 witnesses, 10 names, composes nothing).

## Gate runs
1. `WITNESS_FAIL` — the rule was written, but the witnesses were still the harness's empty scenes ("subject names track 1, which is not in this scene"). The rule built and passed the static checks. I then built all the witness scenes.
   - I also launched a second run on identical files by mistake. The gate did not count it against the budget, and it returned the same verdict.
2. `OK` — no changes after it.

## The rule
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s` and some `controlled_access` region `a` that `s` enters or leaves (`drv_position_enters_region s a` or `drv_position_leaves_region s a`).
- **Obligation:** for every `controlled_access` region `a`, either:
  - the duty holds: `s` neither enters nor leaves `a`; or
  - the `meets_duty` exception e1 holds:
    - `s` enters `a` while its footprint overlaps a `ramp_lane` `l` with `st_on_way l a`; or
    - `s` leaves `a` while its footprint overlaps such an `l`, or a `lane` `m` with `st_lane_connectivity l m`.
- The obligation selects the region the same way the applicability does: a controlled-access region that `s` enters or leaves.

## Choices the node left open
None that needed a narrowing. The blueprint's obligation fixes the structure: every region, entry or exit, and for an exit either the ramp lane or the lane it leads into. The only drafting choice was where to put `ru_subject`; I put it in the applicability.

## Witnesses
The node planned six witnesses: forbid, permit, idle, blind, branch_1 and branch_2. I added **`branch_3`** (compliant): a car leaves the highway while still on an off-ramp that extends beyond the highway's boundary. No planned witness reached the "leaving with the footprint on the ramp lane itself" limb, so this one exercises it.

For `blind`, the lane is labelled `lane` with `unobservedKinds := [.rampLane]`, and the manifest masks `st.ramp_lane`.

## Why I finished
The gate returned OK on the second counted run, and no doubt about the node's mapping is left open.
