# LVMC_11_30_130_o2 — task result

**Final verdict: OK** (5 witnesses, 8 names, composes nothing)

## Gate runs
1. `BUILD_FAIL` — the witness gave the roadway a string id (`"rw"`); `RegionId` is `Nat`. I changed it to region `10`.
   (By mistake I ran the gate again on the same files. It reported the same failure, and the harness did not count that run.)
2. `OK`.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `.tt`. The record's applicability says only that the subject is a vehicle, and the class already states that. s1 is a residue.
- Obligation: `(¬ drv_motion_at_rest(s; p.halt_speed_tolerance) ∧ ∃ user p. ru_aggregate p "DEF-NRS-484A-165::pedestrian" ∧ (∃ roadway r. rel_occupies p r) ∧ prim_closest_approach_within(s,p; horizon) ∧ prim_closest_approach_distance(s,p; horizon) < clearance) → (sig_horn s ∨ onceWithin .time horizon s (sig_horn s))`.
  This follows the record's obligation sentence. The pedestrian (s5, on a roadway per s6) is quantified inside the obligation, as the record says. That is why `branch_1`, where no pedestrian is present, is compliant rather than not applicable.
- Anchoring: `p` is tied to the binder through the closest-approach primitives, and `r` is tied to `p` through `rel_occupies`.
- Narrowings: none of my own. The record left nothing open that I had to choose.

## Witnesses
- The roadway runs from x = −50 m to 200 m and y = −5 m to 5 m.
- The subject drives east at 10 m/s; the pedestrian crosses north at 1 m/s at x = 22 m.
- They are in conflict at t = 0, 1 and 2 s: closest approach about 2.2, 1.2 and 0.2 s ahead, at a distance of about 0.2 m. That is against a 3 s horizon and a 3 m clearance. At t = 3 s there is no conflict.
- Verdicts:
  - `forbid`: horn silent → violated.
  - `permit`: horn only at t = 0 → compliant.
  - `idle`: the subject is a bicycle → not applicable.
  - `blind`: `sig.horn` masked → unknown.
  - `branch_1`: no pedestrian → compliant.

## Why I finished
The gate returned `OK`.

One doubt is recorded in `node_report.json`. The skeleton's docstring listed s5 and s6 as applicability conditions, but the record's obligation and its `branch_1` scenario put them inside the obligation, and I wrote them there.
