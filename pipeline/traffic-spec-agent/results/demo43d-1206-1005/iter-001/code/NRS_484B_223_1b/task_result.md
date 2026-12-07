# NRS_484B_223_1b — task result

**Final verdict: OK** (13 witnesses, 13 names, composes nothing).

## Gate runs
1. `OK`. This was the first run, so nothing changed after it.

## How the rule is written
- Class of x: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is a highway `h`, a lane `l` and a lane `m` such that:
  - `st_on_way l h` holds;
  - `st_lane_adjacency` count of `l` is ≥ two;
  - `rel_occupies x l` holds ("that lane");
  - `m` is `l`'s left or right neighbour (`st_lane_adjacency l side m`), and `l`'s marking on that side is one of the painted types (broken, solid, double_solid, solid_broken, dotted);
  - `drv_lane_entering_adjacent_lane x l m (p.turn_heading_cos)` holds.
- Obligation: the obligation picks out `h`, `l` and `m` again with every relation the applicability used, once for each side. For every selection:
  - the signal for that side (indicator or arm) is shown at this observation and did not start at this observation (`.not (.rises …)`), so it was also shown at the observation before;
  - every road user `y` that is not x, is of `DEF-NRS-484A-285::traffic` and has a footprint overlapping `m` satisfies: `rel_longitudinal_overlap x y + (cond (rel_bearing x y ahead) (speed x) (speed y)) · p.lane_change_headway ≤ 0 m`.

## Choices the node left open
- The literal "two" is written as `.lit (Units.ratio 2 1) .count`, because `Units` has no count constructor. The gate accepted this.
- The marking colour is not read. The node names only the marking type.
- I declared no narrowings. Every reading here is the record's own.

## Witnesses added beyond the plan
- **branch_6** (compliant): left arm signal, indicator off. This tests the hand-signal leaf.
- **branch_7** (violated): the indicator first comes on at the onset of the move. This tests the "until … has given" (not-risen) leaf.
- **branch_8** (violated): y is 25 m behind and faster, at 30 m/s. This tests the bearing condition's "else" side: y is the follower.
- **branch_9** (violated): y is 15 m ahead and slower, at 10 m/s. This tests the "ahead" side: x is the follower.

## Remarks (no doubt filed)
- Every road-user class is an included member of `DEF-NRS-484A-285::traffic`, so no witness with an observed class can make that aggregate leaf false. The gate still did not report it as vacuous.

## Why I finished
The gate returned OK on the first run. No doubt remained about the mapping, so I did not write `node_report.json`.
