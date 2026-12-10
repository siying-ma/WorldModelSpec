# LVMC_11_30_030 — task result

**Final verdict: OK** (`5 witnesses, 8 names, composes nothing`).

## Gate runs
1. On the untouched skeletons: `UNUSED_CLAIM` (all claims unused, as expected). The harness did not count this run because the files matched the skeletons.
2. With the rule and witnesses written: **OK**. Nothing changed after it.

(I also spent one turn on a mistaken shell call that is not the gate command. The hook refused it and nothing ran.)

## How the rule is written
- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Selection of the stopped vehicle `v` and crosswalk `c`:** this is written once and used in both the applicability and the obligation, following rule 3c. It requires all of:
  - `v` is not `s` (`¬same v s`);
  - `v` is of the vehicle aggregate;
  - `drv_motion_at_rest v [p.halt_speed_tolerance]`;
  - `st_region_geometry_distance v c ≤ p.stop_point_tolerance`, with `c` ranging over regions of kind `crosswalk`;
  - some `p` of the pedestrian aggregate with `rel_occupies p c`;
  - `rel_same_direction s v [p.following_heading_tolerance]`;
  - `.since .tt (drv_interaction_wholly_behind s v)`.
- **Applicability:** `∃v ∃c (crosswalk). selection`.
- **Obligation:** `∀v ∀c (crosswalk). selection → ¬ drv_interaction_draws_ahead_from_behind s v`.

## Choices the node left open
- **"At some earlier observation" (t4)** is written `.since .tt φ`. That means "once", and it includes the observation being judged, because the language has no strictly-previous operator.
  - The only effect: the applicability can also hold at an observation where `s` is wholly behind `v` for the first time. That observation would read compliant instead of not applicable.
  - It cannot create or hide a violation, because `draws_ahead_from_behind` is false wherever `s` is wholly behind `v`, and it already requires an earlier wholly-behind observation.
  - I recorded this as a doubt in `node_report.json`. It is not a narrowing, since t4 is a trigger span.
- **Crosswalk kind:** I quantified over regions of kind `crosswalk` and did not test whether a crosswalk is marked. This follows the node's justification: the crosswalk contract already covers the unmarked crosswalk at an intersection.
- **"Every v and c":** the obligation quantifies universally over both `v` and `c`, with the pedestrian `p` existential, as the record states.

## Witnesses
All five use one geometry:
- a marked crosswalk at x ∈ [5, 9] m;
- `v` at rest with its front 2 m short of the crosswalk (the tolerance is 5 m);
- `s` in the adjacent eastbound lane;
- a pedestrian on the crosswalk.

| Witness | Expected verdict | What happens |
|---|---|---|
| `forbid` | violated | `s` is wholly behind `v`, then abreast, then wholly ahead of `v` and past the crosswalk |
| `permit` | compliant | `s` halts abreast of `v` and stays there |
| `idle` | not applicable | `s` is alone in the scene |
| `blind` | unknown | same as `forbid`, with `rel.occupies` masked |
| `branch_1` | not applicable | same as `forbid`, but the pedestrian stands at the kerb off the crosswalk, so no pedestrian occupies it |

## Why I finished
The gate returned OK on the first counted run. The one remaining doubt (the inclusive "once" on t4) is in `node_report.json`.
