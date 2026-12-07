# NRS_484B_560_3_o1 — task result

## Final verdict

No gate run was made (0 of 6 used). **The node is wrong**: span y5's element does not claim the atoms
its own obligation text needs, so the obligation cannot be written without unclaimed atoms. Hard rule 3
forbids using unclaimed atoms and forbids declaring `no_atom` for words a surface atom can carry.

## What is wrong: span y5 ("shall keep as far to the right of the highway")

The record's obligation is: "every lane l s's footprint overlaps (rel.occupies, st.travel_region) whose
**direction agrees with s's heading** (cosine of the angle between them at least
p.following_heading_tolerance, kin.heading) is **the rightmost lane of its direction on the highway**
it lies on (st.on_way, st.highway)".

The elements of y5 claim `rel.occupies`, `st.travel_region`, `st.highway`, `st.on_way` and `kin.heading`.
Two parts of the obligation can't be stated with these:

1. **"whose direction agrees with s's heading"**: this compares the lane's designated direction with
   `kin.heading`. Only `st.lane_direction` carries a lane's direction. `st.travel_region` is a pure
   kind test (`isKind … .travelRegion`), and `st.on_way` only lists the highways a region lies on.
   Without `st.lane_direction` there is nothing to compare the heading with.
2. **"the rightmost lane of its direction on the highway"**: only `st.lane_adjacency` carries this.
   Its forms are `st_lane_adjacency_ordinal` = `st_lane_adjacency_count` (ordinal from the left equal
   to the count of lanes in that direction), or `st_lane_adjacency_right` (no right neighbour of the
   same direction). Nothing claimed orders lanes across the highway. `st.region_geometry` gives
   reference points and polygons, but it can't tell lanes of the same direction from opposite-direction
   lanes or shoulders. Shoulders are also travel regions, so a geometric "nothing to the right" reading
   would require driving on the shoulder, which goes beyond the record's "rightmost lane of its direction".

**What planning must change:** add `st.lane_direction` and `st.lane_adjacency` to y5's element atoms.
The obligation then reads as: for every travel region l with `rel_occupies s l` whose
`st_lane_direction` agrees with `kin_heading s` (dot product ≥ p.following_heading_tolerance), l is
the rightmost lane of its direction on its highway, by `st_lane_adjacency_ordinal`/`_count` or by
`st_lane_adjacency_right`. Alternatively, restate the obligation using only what the claimed atoms can
carry. As it stands, the `st.highway` / `st.on_way` claim ("on the highway it lies on") only does work
if the rightmost test compares lanes across a highway. With `st.lane_adjacency` that comparison is
already part of the atom, so planning should also check whether `st.highway` / `st.on_way` are still
needed. Otherwise the gate would return `UNUSED_CLAIM`.

## What was written

- `clsS`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- `applicability` (y2, y3): `requiredBy .halt "s"`, and some `railway_crossing` region r of kind
  `railroad` such that s occupies r, or (some travel region l that s occupies has
  `prim_region_offset_along s r l > 0`, and `st_region_geometry_distance s r ≤ p.crossing_queue_reach`).
- `obligation`: left as `.tt` and marked as blocked by the defect above.
- Witnesses: not built. Their geometry depends on how the obligation is finally written: the lane
  direction and adjacency fields must be set.

## Choices left open

None made. The y6 standard (`drv.interaction.abreast s u` with the two parameters, and
`rel_bearing s u "right"`, u ≠ s, as a `meets`-style disjunct of the obligation) is straightforward
once y5 can be written.

## Why I finished

The blueprint's y5 mapping is missing the atoms that carry the lane's direction and its rightmost
position. Hard rule 3 says that in this case the node is wrong and must be reported, not worked around.
Running the gate would only have reported the `.tt` obligation (UNUSED_CLAIM/VACUOUS), so I used no
runs.
