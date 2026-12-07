# LVMC_11_20_060_o3 — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing). The gate ran 2 times out of a budget of 6.

## Gate runs
1. **VACUOUS**: no witness moved the leaf `rel_occupies s r` inside the `since` formula ("s has stayed on r"), in either the applicability or the obligation. I added two witnesses, each judged at t = 2 only (`window := (2000, 2000)`):
   - `branch_4` (not_applicable): the subject enters the roadway from the driveway, then pulls back wholly onto the entrance while a dangerous car approaches. Making the applicability's leaf true would make the rule apply there.
   - `branch_3` (compliant): the roadway is built as two abutting roadway regions. The subject enters both regions, then turns east and stays across only one of them and the entrance. A dangerous car is on the other region only. Making the obligation's restated leaf true would make the rule violated there.
2. **OK**.

## How the rule is written (no narrowing declared)
- **s1**: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **c1**: `.asm "asm.in_business_or_residence_district"`.
- **t1**: the formula `∃ e` ranges over regions of kind `driveway_or_alley_entrance`. Entrance `e` counts when its kind is `alley`, its kind is `property`, or its `private` attribute is recorded true. This follows the record's reading of "alley, driveway or building".
- **t3**: the formula `∃ r` ranges over regions of kind `roadway`, with `since (occ s r ∧ occ s e) (drv_position_enters_region s r ∧ occ s e)`.
- **c3 + o3**: the obligation is written for every roadway `r` and every entrance `e`. It restates the selection in full, as rule 3c requires: whenever the selection holds, `s` is at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), or no vehicle `v` meets all of these conditions:
  - `v` is not `s`;
  - `v` occupies `r`;
  - `prim_closest_approach_within(s, v, p.yield_critical_gap)` holds;
  - `rel_surface_gap(s, v) < kin_speed(v) · p.yield_critical_gap`.

## Witnesses
| Witness | Scene | Expected verdict |
|---|---|---|
| `forbid` | other car at 30 m, 10 m/s; the 50 m danger bound is broken (gap ≈ 18 m, then ≈ 8 m) | violated |
| `permit` | other car at 90 m; the gap stays above 50 m (≈ 77 m, then ≈ 67 m) | compliant |
| `idle` | the car drives along the roadway | not applicable |
| `blind` | `kin.speed` masked | unknown |
| `branch_1` | no other road user | compliant |
| `branch_2` | public alley entrance, to exercise the entrance-kind limb | violated |
| `branch_3` | two abutting roadway regions (see gate run 1) | compliant |
| `branch_4` | the subject pulls back onto the entrance (see gate run 1) | not applicable |

## Choices left open
None beyond the record. The rule names the region pair through two nested quantifiers, existential in the applicability and universal in the obligation.

One doubt is recorded in `node_report.json`. "On said roadway" is read, as the record says, as the same roadway region `r`. Where a source splits one roadway into several abutting regions, a vehicle on a neighbouring region is not counted; `branch_3` shows this.

## Why I finished
The gate returned OK.
