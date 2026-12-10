# NRS_484B_307_3a — task result

**Final verdict: OK** (8 witnesses, 15 names, composes nothing)

## Gate runs
1. Two accidental invocations ran before any edit, on the unchanged skeletons: `UNUSED_CLAIM`.
   The harness did not count them against the budget because the files were identical to the
   skeletons.
2. First counted run, after I wrote the rule and the witnesses: **OK**. Nothing changed after it.

## How the rule is written
- **Class (s1/s2):** `s` is in both the traffic aggregate and the vehicle aggregate.
- **t1:** head `h` shows `circular_green` and a `green_arrow` pointing left, right or u_turn. This
  is one atom read with three spellings.
- **c1/p1 (applicability):** there is an intersection `x`, a travel region `c` and a traffic
  signal `h` with `st_lane_enters(c,x)` and `dev_governs(h,c)`. "Facing" is a single strict
  `since` with `occupies(s,x)` as the condition that must keep holding. The starting condition is
  that `s` is on `c`, `h` shows the display, and either `s` enters `x` at that observation
  (`drv.position.enters_region`) or `s` is outside `x`. This covers three situations:
  - `s` is approaching and not yet in `x`.
  - `s` is entering `x` from `c`.
  - `s` has stayed in `x` since its latest entry, and at that entry, or at the observation before
    it, `s` was on `c` under the display.
- **o1/c2–c6 (obligation):** it rebinds `x`, `c` and `h` with the whole selection used in the
  applicability. A road user `u` other than `s` is protected if, at the latest rise of the display
  (a strict `since` meaning no later rise):
  - `u` was a pedestrian (with the l1 assumption) in a crosswalk `k` marking the entrance
    (`st_entrance_of`) of a travel region `c2` that enters `x`; or
  - `u` was traffic (with the l2 assumption) in `x`.

  A conflict means the closest approach comes within the horizon and below the clearance. The
  pedestrian-crossing horizon and clearance apply when `u` is a pedestrian; the general ones
  apply otherwise. The duty is met when `s` is at rest (`drv.motion.at_rest`) or its longitudinal
  acceleration is at most −`p.conflict_response_deceleration`.

## Choices the node left open
- **"c, other than an intersection":** carried by `st_lane_enters(c,x)`, which only a carrier
  records; I added no separate kind exclusion.
- **Two sets of conflict bounds:** chosen by the pedestrian-aggregate membership of `u`, written
  as two disjuncts. A `Term.cond` would not work here because a primitive's horizon must be a
  constant term.
- **Narrowings:** none declared.

## Witnesses
`forbid`, `permit`, `idle` and `blind` follow the planned narratives. I added four branch
witnesses:
- `branch_1`: a pedestrian in the crosswalk, closest approach about 2.67 m. Only the
  pedestrian-crossing clearance is broken.
- `branch_2`: `s` enters `x` clear of its lane, and the conflict arises only inside `x`.
- `branch_3`: the display rises at the same observation as the entry.
- `branch_4`: a vehicle passes with a closest approach of about 2.79 m. This is compliant under
  the vehicle clearance.

## Why I finished
The gate returned OK on the first counted run. I left one doubt for review in `node_report.json`.
