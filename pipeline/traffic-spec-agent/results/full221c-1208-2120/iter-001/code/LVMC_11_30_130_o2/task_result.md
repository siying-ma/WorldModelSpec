# LVMC_11_30_130_o2 — task result

## Final verdict

No gate run. The node is wrong, so I stopped before writing any formulas. Both files are still the harness skeletons, unchanged.

## Gate runs

None. The defect is in the record itself, so a gate run could not have settled it.

## Why I finished: the node is wrong (span b5, and the applicability built on it)

The record's `applicability` says the duty arises when:

> "... some pedestrian (**pedestrian aggregate**) whose footprint overlaps a roadway approaches s within p.pedestrian_crossing_conflict_horizon ..."

The narrowing on b5 says the same thing: "necessity is read only for the **pedestrians** on a roadway the sentence is about". The law's words in b3 and b5 also name pedestrians ("colliding with any pedestrian upon any roadway ... when necessary").

**Nothing in the node claims the pedestrian class:**

- The elements claim only `ru.aggregate=DEF-NRS-484A-320::vehicle` (a2, the subject) and `sig.horn` (b4).
- The b5 operationalization claims `rel.occupies`, `st.roadway`, `prim.closest_approach_within`, `prim.closest_approach_distance`, `drv.motion.at_rest` and `kin.time`. None of these carries the class of the other road user.
- The applicability's "(pedestrian aggregate)" gives no aggregate id. I cannot write it as `ru_aggregate p "<id>"`: the only aggregate claimed is the vehicle one, and an id I invent would be an unclaimed atom.
- An atom that carries the class does exist (`ru.pedestrian`, or a posted pedestrian aggregate), but the node does not claim either. Rule 3 says I must not write those words with an unclaimed atom, and must not declare `no_atom` on them.

The quantifier over the other road user could be written with the claimed names alone. But the rule would then apply to any road user on a roadway in conflict with s, including another vehicle. That widens the condition that decides when the duty applies, beyond what both the words and the record state. A condition span cannot be narrowed or weakened, so the only honest outcome is to report the record.

## What the plan agent must change

Add the pedestrian class to the b5 operationalization's `concepts`: either `ru.aggregate=<the posted pedestrian aggregate id>` or `ru.pedestrian`. Name the same id in the `applicability` text so the coder can bind the quantified road user with it.

Once that is done, the rule I intend to write is:

- **Class of `s`:** `.atom "ru_aggregate" [s, .lit "DEF-NRS-484A-320::vehicle"] []`
- **Conflict at one observation:** `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` and, for some road user `p` that is not `s`, all of the following:
  - `p` has the pedestrian class
  - `p` occupies some region `r` of kind `roadway`, with `r` tied to `p` by `rel_occupies`
  - `prim_closest_approach_within(s, p; horizon)` holds
  - `prim_closest_approach_distance(s, p; horizon) < p.pedestrian_crossing_conflict_clearance`
- **Applicability:** `holdsFor .time p.perception_reaction_time "s" conflict`
- **Obligation:** `onceWithin .time p.perception_reaction_time "s" (sig_horn s)`

I made no reading choices, because no formula was written.
