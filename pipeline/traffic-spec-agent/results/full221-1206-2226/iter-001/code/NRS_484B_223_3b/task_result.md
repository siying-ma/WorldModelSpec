# NRS_484B_223_3b — task result

**Final verdict: OK** (5 witnesses, 8 names, composes nothing)

## Gate runs
1. `VACUOUS` — applicability leaf `rel_occupies(s, c2)`: in the "lane that is no centre turn lane"
   exclusion I had written `¬∃ centre_turn_lane c2. occupies(s, c2) ∧ same(c2, l)`. The occupancy
   conjunct was redundant (l is already occupied). I removed it; the exclusion is now
   `¬∃ centre_turn_lane c2. same(c2, l)`.
2. `OK`.

(Before the first gate run I also tried a command that was not the gate command. The hook refused
it and it did not run. It used no gate run.)

## How the rule is written
- Class (f3): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- "On a centre turn lane" (f1/f4): `existsRegion "centre_turn_lane" c (rel_occupies s c)`.
- Applicability (f5), the record's three limbs, conjoined:
  - (i) `rises (drv_motion_heading_change_since_entry_into_kind(s, centre_turn_lane; p.heading_since_step_carla_scene_graph) ≥ p.turn_heading_min)`;
  - (ii) `onceWithin .time p.left_turn_completion_time s (on a centre turn lane)`;
  - (iii) `since (¬R) (R ∧ ∃ lane l. occupies(s,l) ∧ ¬∃ centre_turn_lane c2. same(c2,l) ∧ moves_along_carrier(s,l; p.halt_speed_tolerance, p.following_heading_tolerance))`, where R = `rises (on a centre turn lane)`.
- Obligation (f4): `atLast .time p.left_turn_completion_time s (on a centre turn lane) (distanceWhile s (on a centre turn lane) ≤ Units.feet 200)`.

## Choices the node left open
- "A lane that is no centre turn lane": a `lane` quantifier also covers centre turn lanes, because
  that kind refines lane. I excluded them with `same` against a centre-turn-lane quantifier. This
  only states what the record says; it is not a narrowing.
- I declared no narrowings of my own. The record's f4 reading narrowing is already the plan's.

## Witnesses
The highway has an eastbound lane, the centre turn lane, a westbound lane and a driveway to the
north. It is sampled every 50 ms (the step parameter), with the car at 20 m/s. The yaw rate and
heading are consistent with the trace lint, and the path length grows by |dx|+|dy| per sample.
- **forbid** (violated): about 115 m in the centre turn lane, then a 90° left turn.
- **permit** (compliant): about 25 m, then the same turn.
- **idle** (not applicable): the car stays in the through lane.
- **blind** (unknown): the forbid trace with `kin.path_length` masked.
- **branch_1** (not applicable): about 115 m in the centre turn lane, then the car moves back to the through lane without yawing.

Every witness's `window` is the whole trace.

Note: no witness shows an entry onto the centre turn lane that does **not** come from a through
lane while moving along it (limb iii false). The gate did not flag that limb as vacuous, so I added
no branch for it.

## Why I finished
The gate returned OK on the second run. The rule writes the node's elements as mapped, and I left
no doubt about the mapping open.
