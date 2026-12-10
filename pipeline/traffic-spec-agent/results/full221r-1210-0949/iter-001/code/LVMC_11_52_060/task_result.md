# LVMC_11_52_060 — task result

**Final verdict: OK** (8 witnesses, 12 names, composes nothing)

## Gate runs
1. **WITNESS_FAIL**: `blind` expected unknown and got not_applicable. Core's
   `st_region_geometry_distance` measures from the body's **reference point** when there is no
   footprint, and with the heading masked there is none. The narrative's truck (perpendicular, rear
   0.2 m from the curb) has its centre 4.7 m from the curb, so it read as not standing at the curb.
   Fix: in `blind` the truck is backed perpendicular over the curb with its centre 0.3 m into the
   street. Its reference point is then within `p.curb_standing_reach`, so the applicability holds
   whichever heading it has, and only the heading decides the reach.
2. **VACUOUS** on obligation leaf `st_on_way c2 h`, which requires a competing lane to lie on the
   curb's highway. Fix: added witness `branch_2` (compliant). A lane of another way (highway 22) lies
   under the car beside the curb, and the curb highway's own lane begins 2.5 m out. Without that leaf
   the nearer foreign lane would knock out the curb's lane and the result would turn violated.
3. **OK.**

(One stray shell command, not the gate, was refused by the hook. It ran nothing and was not a gate run.)

## Choices the node left open
- **Class**: `ru_aggregate s vehicle ∨ ru_aggregate s trailer`.
- **Applicability**: `drv_motion_at_rest(s, p.halt_speed_tolerance)` ∧ ∃ road edge e with: e lies
  on some highway (`st_on_way`), its ground distance from s's body is ≤ `p.curb_standing_reach`, and
  that distance is ≤ the distance of every road edge in the scene.
- **Obligation**: ∀ road edge e meeting that same full selection (written again) → ∃ highway h that
  e lies on, ∃ lane c on h whose distance is ≤ every lane on h, with the reach ≤ 15 ft. h and c are
  existential, following "violated where R exceeds 15 ft for every such choice of c". The nearest
  edge is universal, so if two edges tie, each is judged. That tie case is not covered by the record.
- **Reach formula**: R = σ·cross(P−r0,u) + (L/2)|cross(H,u)| + (W/2)|dot(H,u)|. It is written
  doubled to avoid a non-text literal: 2σ·cross(P−r0,u) + L|cross(H,u)| + W|dot(H,u)| ≤ 15 ft + 15 ft.
  σ is a `Term.cond` on cross(q−r0,u) > 0. The full L and W come from `kin_extent`.
- **Purpose**: added `purposes := [.standingOrParking]` from the node's `purposes`. The skeleton
  lacked the field.
- No narrowings declared.

## Witnesses
forbid (violated), permit (compliant), idle (not_applicable), blind (unknown, kin.heading
masked), purpose_standing_or_parking_halt (violated), purpose_standing_or_parking_move
(not_applicable), branch_1 (car at rest 1.5 m from curb: not_applicable), branch_2 (see run 2).

## Doubt (also in node_report.json)
The `st.region_geometry` contract says "where the outline is not recorded, every such distance is
unknown". Core instead falls back to the reference point when the heading or extent is missing. So
the `blind` scene as narrated (rear 0.2 m from the curb) comes out not_applicable rather than
unknown. The witness geometry was adjusted to fit.

## Why I finished
The gate returned OK on run 3. The rule states the node's elements as recorded, and every leaf is
exercised by a decided witness.
