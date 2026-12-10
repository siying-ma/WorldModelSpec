# NRS_484B_560_3_o2 — result

**Final verdict: OK** (gate run 6 of 6; budget spent exactly). After the last gate run I only edited the rule file's header comment, so the formulas did not change.

## Gate runs
1. **BUILD_FAIL**: I wrote `Term.measure` with a third `[]` argument, but `measure` takes only an atom and its args. Fixed in the rule and in the witness's member rule.
2. **WITNESS_FAIL**: the police-officer device governed the railway-crossing region, but a device may only govern travel regions. It now governs lanes 101 and 102.
3. **VACUOUS**: three kinds of leaf did no work in any witness:
   - `rel_occupies s c` (applicability and obligation) and `rel_occupies v c` (obligation): the reach test always decided these alone.
   - the `st_lane_marking` variants: every lane was painted on both sides, so flipping one side changed nothing.

   Fixes: lane markings are now painted on the left only, with the right side `none`. I also added `branch_2`.
4. **WITNESS_FAIL**: my first `branch_2` gave the crossing no polygon, which the adapter refuses when occupancy is observed.
5. **WITNESS_FAIL**: my second `branch_2` gave the bodies no extent, so their footprints were undefined, which the adapter also refuses.
6. **OK**: final `branch_2` (expects violated). The car and the truck stand abreast on the crossing, and `st.region_geometry` is masked in the manifest, so only occupancy can show they are at the crossing. The gate added a note: "4 witness(es) not decided with the run's library as the rule-set members". This is expected: the `requiredBy` is decided by the small member rule in each witness's `setMembers`.

## Choices
- **f2**: `.requiredBy .halt "s"`. The witnesses supply one member rule: a motor vehicle must be at rest where a human director shows `stop`. In `idle` the director shows `proceed`.
- **f3**: the crossing is a `railway_crossing` region whose kind is `railroad`, and s is at it by `rel_occupies` or by `st_region_geometry_distance ≤ p.crossing_queue_reach`.
- **f7**: the obligation selects the crossing again in full (railroad kind, s at it), and v must be at the same crossing by the same test. v ranges over all road users; `.not (.same s v)` excludes s, and `ru_aggregate` limits v to the traffic aggregate. The duty is that v is not `drv_interaction_abreast` of s.
- **f8**: the highway s is on is a `highway` region s occupies. Four pairwise distinct lanes must lie on it (`st_on_way`), each painted on its left or right with one of the five painted types. Lanes count whatever their direction. The exception is negated in the applicability.
- I declared no narrowings: the record dictated every choice.

## Why I finished
The gate returned OK. I left one doubt in `node_report.json` (span f8): lanes count anywhere on the highway region, not only at the crossing.
