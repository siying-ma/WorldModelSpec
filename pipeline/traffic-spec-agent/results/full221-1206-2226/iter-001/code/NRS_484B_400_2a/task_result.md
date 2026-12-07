# NRS_484B_400_2a — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing, 1 coder narrowing).

## Gate runs
0. (skeleton, uncounted) `UNUSED_CLAIM`: every claimed name was unused, as expected for the placeholders.
1. `VACUOUS`: in the obligation, the restated two-directional condition (`st_on_way x h`,
   `st_on_way m h`, `st_on_way w h`) moved no witness, because wherever the applicability held,
   that condition already held for the one intersection entered. **Change:** I added the witnesses
   `branch_3` and `branch_4` (both compliant). In each, s enters x through its ordinal-1 lane, and
   at the same observation it also enters a second, overlapping intersection 11, through an
   ordinal-2 lane. s is declared to intend a left turn there too. Intersection 11 lies only on
   highway 22, and that highway carries a median (`branch_3`) or a one-way roadway (`branch_4`).
   So 11 is not selected, and the obligation does not fail through it.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is an intersection x (`existsRegion intersection`) for which three things
  hold:
  - s enters x (`drv_position_enters_region s x`).
  - s is declared to intend a left turn at x (`intent int.left_turn s x`).
  - Every highway h with `st_on_way x h` has no `median_or_divider` and no `one_way_roadway`
    lying on it (`st_on_way` to h).
- Obligation: for every intersection x that meets the same whole selection (repeated as rule 3c
  requires), s occupies a lane c (`rel_occupies`). That lane enters x (`st_lane_enters c x`), and
  no lane c' is its left neighbour (`st_lane_adjacency c "left" c'` false for every lane c').

## Choices the node left open
- **o1, "ordinal 1"** (declared as a `reading` narrowing). The node declares no literal 1, so I
  did not compare the measure `st_lane_adjacency ordinal` with 1. Instead I wrote the lane with no
  left neighbour of its direction. The contract of `st.lane_adjacency` makes that the leftmost lane:
  "ordinal 1 is the leftmost lane", and the left pair is false on the left of a lane of ordinal 1.
  When the neighbours and the ordinal are masked, the result is unknown (the `blind` witness).
- **o1, several lanes.** Following the record ("violated where s overlaps no such lane; compliant
  where it does"), the lane is chosen by an existential: one qualifying lane among those s occupies
  is enough. I recorded this as a doubt (see below).

## Witness geometry
- There are two crossing highways, 20 (east–west) and 21 (north–south), and x is the square
  [-10, 10]².
- Highway 20 has two lanes in each direction, all entering x. Lane 31 is ordinal 1 (beside the
  centreline) and lane 32 is ordinal 2.
- s is 4 m × 2 m and heads east at 8 m/s. It enters x at t = 1 s, its body overlapping both its
  lane and x.
- `branch_1` adds a one-way roadway on highway 21. `branch_2` adds a median on highway 20.

## Why I finished
The gate returned OK on the second counted run.

One doubt is left open and written to `node_report.json`: the record's existential over the
approach lanes against the "owed through each carrier" rule in the `st.lane_enters` contract.
