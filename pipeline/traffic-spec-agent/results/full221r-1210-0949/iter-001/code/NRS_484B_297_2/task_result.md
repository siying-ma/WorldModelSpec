# NRS_484B_297_2 — task result

**Final verdict: OK** (9 witnesses; composes NRS_484B_297_6_o1 and NRS_484B_297_6_o2)

## Gate runs
1. On the untouched skeletons: CHECK_FAIL because the exception compositions were missing. The harness did not count this run.
2. With the rule and the five planned witnesses plus branch_2–4: VACUOUS. The obligation repeats the highway selection, and its sidewalk leaves (rel_occupies s w, st_on_way w h, the reach comparison) moved no witness. I added branch_5: a violated scene with a sidewalk 3 m away that lies on another highway.
3. VACUOUS again, on the obligation's reach comparison only. I added to branch_5 a sidewalk on the walked highway about 23 m from the pedestrian.
4. **OK**.

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: for some `highway` h, there is a `travel_region` c that s overlaps and that lies on h. c must be a carrier: a lane s overlaps, or, where s overlaps no lane, a roadway or shoulder s overlaps. The kind tests use kind quantifiers anchored by rel_occupies, joined with `same`. In addition:
  - s moves along c (`drv_motion_moves_along_carrier`).
  - s overlaps no sidewalk.
  - Every sidewalk on h is more than `p.sidewalk_reach` from s's body (`st_region_geometry_distance`).
  - The rule applies only where neither NRS_484B_297_6_o1 nor NRS_484B_297_6_o2 applies (both negated, s ↦ s).
- Obligation: for every highway h that the whole selection above picks (written again, per rule 3c), every carrier k of s on h satisfies `drv_motion_moves_against_carrier`.

## Choices the node left open
- "Overlaps no lane" (the carrier guard) covers every lane, not only lanes on h, as the record writes it. I declared no narrowing: the record's own S6 narrowing covers the reading of "left side facing traffic".

## Witnesses
- **forbid / permit / blind:** as the plan describes them, using the south and north shoulders of a two-way highway. In blind, kin.velocity is masked.
- **idle:** s walks in a lane, with a sidewalk on the same highway 4 m from its body.
- **branch_1:** s steps from a sidewalk into the adjacent lane beside an impassable section, then walks east with traffic. From the 12th observation on, its body is more than 13 m from the sidewalk, so only the 297(6) exception keeps the rule from applying.
- **branch_2:** a roadway written without lanes is the carrier; s walks against it (compliant).
- **branch_3:** s walks against the westbound lane. The roadway beneath has no direction and is not a carrier (compliant).
- **branch_4:** s overlaps a sidewalk that lies on another highway (not applicable).
- **branch_5:** a sidewalk on another highway is near, the sidewalk on the walked highway is far, and s walks with traffic (violated).

## Why I finished
The gate returned OK. I left one doubt in `node_report.json`: the two composed exceptions have the same applicability, so no witness can tell them apart.
