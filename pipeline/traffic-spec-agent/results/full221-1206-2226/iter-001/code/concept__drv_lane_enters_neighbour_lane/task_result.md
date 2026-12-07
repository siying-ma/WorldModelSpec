# drv.lane.enters_neighbour_lane — task result

**Final verdict: OK** (3 witnesses, 7 names, reads 6 atoms)

## Gate runs
1. `UNUSED_CLAIM` (all seven claimed names) — I ran the gate on the files the harness wrote, before making any changes. The harness did not count this run.
2. `UNUSED_CLAIM` — I ran the gate again on the same unchanged files by mistake. This run was not counted either.
3. `OK` — after I wrote the body and the three scenes. This is the only run that counted.

## Body
All of the following conditions together:
- `.derived "drv_position_enters_region" [u, target] []`: the event of entering target. It calls the accepted concept rather than copying its body.
- `rel_occupies u origin`.
- `st_lane origin` and `st_lane target`: the kind atom, read for both formals ("the lane origin … the lane target"). I used no quantifier, because both are formals.
- `st_lane_adjacency origin side target`.
- `forallRegion "intersection" i (¬ rel_occupies u i)`: every intersection in the scene, as the contract says. `i` is tied to `u` through `rel_occupies`.
- `kin_heading u · st_lane_direction origin ≥ alignment_tolerance` (Core normalises both vectors).

## Choices the record left open
- I applied `st.lane` to both origin and target. The contract calls both of them lanes, and the element lists `st.lane` as "the kind of origin and target". I declared no narrowings, because there was no other choice to make.
- The witnesses use these values of their own: side `left` and alignment_tolerance 0.9. An intersection (region 102) sits ahead of the car and the car never reaches it, so the no-intersection condition is actually tested. `holds` and `blind` use the window t = 2 s, which is the entry instant. Because this is an event, the concept is false at the other observations.

## Why I finished
The gate returned `OK` on the first counted run. The record looked consistent and I found no defect in any concept the body calls.
