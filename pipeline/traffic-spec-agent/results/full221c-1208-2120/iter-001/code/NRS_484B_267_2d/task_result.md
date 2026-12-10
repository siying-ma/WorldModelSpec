# NRS_484B_267_2d — task result

**Final verdict: VACUOUS** (node defect: the preparing-to-move leaves of d3/d11/d13 cannot be reached under the record's d9 mapping)

## Gate runs

1. (uncounted, skeletons) `UNUSED_CLAIM`: every claimed name unused, as expected before writing.
2. `VACUOUS`: no witness exercised `rel_visible`, `sig_turn_indicator` and `sig_hand_signal`, in both the applicability and the obligation. The `since` branch of d1 (`rel_longitudinal_overlap > 0` since the approach) was also unexercised.
   → Added witness `branch_3` (violated). The duty is engaged only because the bodies stayed abreast since the approach, beyond `p.siren_warning_horizon` after it. s's speed is unobserved inside the horizon, so the earlier instants are unknown.
3. `VACUOUS`: only the preparing-to-move leaves remain (applicability leaves 8, 9, 12; obligation leaves 5, 6, 9).

## How the rule is written

- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is no police officer (`existsDevice human_direction` with role `police_officer` that `dev_governs` a `travel_region` s `rel_occupies`), and some e satisfies all of the following (call this `selected`):
  - e is not s;
  - e is an authorized emergency vehicle (aggregate) or `ru_official_vehicle` of kind `regulatory_agency`;
  - e shows `sig_warning_lamp` red, flashing, front;
  - e is moving or preparing to move: not `drv_motion_at_rest`, or (`rel_visible s e` and (turn indicator left, right or both, or hand signal other than `no_signal`));
  - e is not at rest and `rel_same_direction s e`;
  - s has approached e: the approach (`prim_closest_approach_within` with `prim_closest_approach_distance < p.siren_warning_clearance`) held `onceWithin .time p.siren_warning_horizon`, or held `since` which the longitudinal overlap has been above zero.
- Obligation: `forallUser e (selected → ¬(¬at_rest s ∧ overlap > 0) ∧ ¬draws_ahead_from_behind s e)`. The whole selection is repeated because the obligation is a separate formula.
- No narrowings: every span is written as the record maps it.

## Witnesses

Two eastbound lanes (L1 and L2). s is in L1 and e is in L2, 3.5 m apart across the heading. The scenes are forbid, permit, idle, blind, branch_1 (police officer governs L1), branch_2 (regulatory-agency vehicle, overtaken between two observations) and branch_3 (the `since` branch). In the last run the gate reported only VACUOUS, with no witness failure.

## Why I finished: the node is wrong

**Spans d3/d11–d13 against d9.** The record's applicability requires e to be "moving or preparing to move (not at rest; or visible from s and showing a turn indicator lit or a hand signal other than no_signal)". It also requires, from d9, that e "is moving (not at rest) with its heading aligned with s's".

Write M = `¬drv.motion.at_rest(e)` and P = the preparing-to-move indication. The record yields `(M ∨ P) ∧ M`, which equals M in three-valued logic too:
- M true: both conjuncts are true.
- M false: the whole is false.
- M unknown: `(u ∨ P) ∧ u` is unknown whatever P is.

So `rel.visible`, `sig.turn_indicator` and `sig.hand_signal` can never move a verdict, and no witness can exercise them. The gate's VACUOUS is correct, and per the procedure I did not delete the atoms.

**What the plan agent must change**, either:
- (a) for subsection (d), where the duty only bites on a vehicle "moving in the same direction of travel", drop the preparing-to-move reading (d11–d13, and the elements claiming `rel.visible`, `sig.turn_indicator`, `sig.hand_signal`) from this node. Mark those spans as residue or no_effect with the reason that d9's "moving" subsumes them. Or:
- (b) re-map d9 so it does not itself require e to be moving (for example, heading alignment only). Then the d3 disjunction carries "moving or preparing to move". This changes the reading of "is moving in the same direction" and is the plan's call. (a) is the faithful option.

Everything else in the node writes and tests cleanly. Once the unreachable claims are resolved, the rule and witness files can stand as they are, with the preparing-to-move disjunct removed under option (a).
