# NRS_484B_203_1_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 9 witnesses, 4 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)` ∧ ∃ o.
  (`¬ same s o` ∧ `ru_aggregate o vehicle` ∧ `¬ drv_motion_at_rest(o, p.halt_speed_tolerance)` ∧
  `drv_interaction_passes_oncoming(s, o, p.oncoming_heading_tolerance)`).
- Obligation: ∀ o. (the same selection of o) → `rel_bearing s o "left"`. The selection is
  restated in full, and it is tied to `s` through `passes_oncoming(s, o)`.

## Choices the node left open
- `rel.bearing` is written as the Boolean side reading `rel_bearing [s, o, "left"]`, which Core
  evaluates as "lateral component > 0". This is the record's own narrowing on s4, so it is not
  restated as a narrowing of mine. I declared no narrowings of my own.
- The obligation restates the applicability's selection of `o` in full: o is another road user,
  a vehicle, not at rest, and passing s oncoming.

## Witnesses
The geometry is a two-way roadway. Cars are 4 m × 2 m and move at 10 m/s, sampled every 0.1 s
for 3 instants, and stay abreast throughout. The scenes give positions, headings and extents;
Core computes the relations from them.
- forbid: the oncoming car is at y = −3 m (on the subject's right). Expected and got violated.
- permit: the oncoming car is at y = +3 m (on its left). Expected and got compliant.
- idle: the other car travels the same way. Expected and got not applicable.
- blind: the same scene as permit, with the four planned atoms masked. Expected and got unknown.
- branch_1: the subject car is alone. Expected and got not applicable.
- branch_2–5, which I added to exercise the leaves:
  - branch_2: the subject is at rest.
  - branch_3: the oncoming vehicle is at rest.
  - branch_4: the oncoming road user is a pedestrian.
  - branch_5: the subject is a pedestrian.

  All four expected and got not applicable.

## Why I finished
The gate returned OK on the first run. I see no defect in the node, and I have no open doubt
about it.
