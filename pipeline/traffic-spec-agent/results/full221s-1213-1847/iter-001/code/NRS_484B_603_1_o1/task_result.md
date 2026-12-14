# NRS_484B_603_1_o1 — task result

**Final verdict: OK** (18 witnesses, 22 names, composes nothing; 1 coder narrowing). Gate runs used: 2 of 6.

## Gate runs

1. **GATE_TIMEOUT**: "the evaluation failed twice on a resource limit (stack overflow)". At that point the stopping-distance bound was written as `2a·D ≤ 2a·L`, so every comparison held four copies of the surface-dependent `Term.cond` deceleration (twelve `cond` nodes across the rule's D comparisons). The gate did not say which step overflowed.
   *Change:* D is now one `Term.cond` choice among three stopping distances, `v·T + v²/(a + a)`, one per surface. The divisor is a reading parameter only, so no divisor reads a measured atom, which the record requires. Each comparison is now `D ≤ L` or `L < D`. I also gave every quantified variable its own name (`xIn`, `lApproach`, `xAhead`, `lNarrow`, `hSight`, `lKeep`, `oPath`). The meaning is unchanged.
2. **OK**.

I can't tell which of the two changes cleared the overflow. The simpler term is the likelier fix.

## How the node is written

- **Class (t3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** s is on a highway (`existsRegion highway`, `rel_occupies`) and at least one of these holds:
  - (i) t5: s occupies an intersection, or occupies a lane whose `st_lane_enters` names an intersection.
  - (ii) t6/t8 "winding": `st_curvature > p.curvature_resolution`.
  - (iii) t7: `st_region_geometry_distance(s, crest) ≤ p.crest_vicinity_reach`.
  - (iv) t8 "narrow": s occupies a lane where `width − full width < v·k + v·k`.
  - (v) t9: some road user o ≠ s who is a pedestrian or a traffic member is in s's path ahead (`drv_interaction_in_path_ahead`). Alternatively, `prim_closest_approach_within` holds and the closest-approach centre distance is below `p.conflict_clearance`.
  - (vi) t10: precipitation, a wet road, ice or snow, darkness, or `env_visibility < D`.
- **Obligation (t2/t4):** four bounds, joined by `and`.
  - (1) Where (i), (iii) or (vi) holds, D must be within each limit: the `st_sight_distance` of every highway region s occupies, `env_visibility`, and in darkness `p.headlamp_sight_distance`. Being within every limit is the same as being at most the least one.
  - (2) Where (ii) holds, `v²·κ ≤ p.curve_lateral_acceleration`.
  - (3) For every lane s occupies, `v·k + v·k ≤ width − full width`.
  - (4) For every pedestrian or traffic member o ≠ s in the path ahead, `D ≤ rel_surface_gap(s, o)`.
- **t1** stays the node's residue.

## Choices the node left open

- **`st.sight_distance` "at s's position":** this atom is a value recorded on a region, so I read it from each highway region s occupies. D must be within every such value. This is declared as a `reading` narrowing on t4.
- **The limit in (1) is a conjunction:** D ≤ each limit is the same as D ≤ the least of them, so this is not a narrowing.
- **The surface selection:** `Term.cond` picks ice first, then wet road or precipitation, then dry, as the record orders them.

## Witnesses

forbid, permit, idle, blind and branch_1 follow the plan. The extra witnesses make sure every leaf affects at least one decided verdict:

| Witness | Situation | Expected |
|---|---|---|
| branch_2 | crossing an intersection | violated |
| branch_3 | in a lane that enters an intersection | violated |
| branch_4 | near a crest | violated |
| branch_5 | narrow lane | violated |
| branch_6 | converging vehicle, closest approach only | compliant |
| branch_7 | lead vehicle in the path, pulling away | violated |
| branch_8 | rain | violated |
| branch_9 | wet road | violated |
| branch_10 | ice | violated |
| branch_11 | darkness | violated |
| branch_12 | fog | violated |
| branch_13 | object of no road-user class in the path | not_applicable |
| branch_14 | the same object, on a gentle curve | compliant |

branch_13 and branch_14 are the only witnesses that exercise the pedestrian atom. Under the run's reading every pedestrian is also a member of the traffic aggregate, so the pedestrian test can only change a verdict for a road user that belongs to neither aggregate.

## Why I finished

The gate returned OK. The node maps its spans consistently with the atoms and parameters it claims. One doubt about my own sight-distance reading is recorded in `node_report.json`.
