# LVMC_11_12_080_B — task result

**Final verdict: OK** (7 witnesses, 9 names, composes nothing)

## Gate runs
1. Three uncounted runs on the untouched skeletons (`UNUSED_CLAIM`; two of them were accidental
   re-runs, all reported by the harness as not counted against the budget).
2. Counted run 1, with the rule and witnesses written: **OK**. Nothing changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-305::truck"` or
  (`ru_vehicle_combination s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`).
- Applicability (s3): `existsRegion roadway r (rel_occupies s r)` and
  `not (drv_motion_at_rest s [p.halt_speed_tolerance])`.
- Obligation (s4–s6): `forallUser v (holdsFor .time p.space_opening_time s (drv_interaction_follows s v [p.following_heading_tolerance])
  → rel_surface_gap(s, v, longitudinal) ≥ p.overtaking_vehicle_length + kin_speed s · p.overtaking_reentry_headway)`.

## Choices the node left open
- The record says "for every v that s follows here and has followed at every observation of the
  window". I wrote this as the `holdsFor` window alone, because that window includes the judged
  observation, so it already covers "follows here". I added no separate conjunct for it. The OK
  verdict on the forbid and branch_3 witnesses (violated) and the branch_2 cut-in (compliant)
  matches this reading.
- `st.roadway` appears only as the kind of the region quantifier (`existsRegion (.lit "roadway")`),
  not as a separate atom. The gate counted that as using the claim.
- I declared no narrowings.

## Witnesses
The scene has one eastbound roadway with two lanes. The subject is track 1 and travels at 20 m/s,
so the bound is 46 m. The forbid witness has a 15 m gap and the permit witness an 80 m gap. In idle,
the truck stands still (0 m/s) 3 m behind a stopped car. Blind is the forbid trace with
`rel.surface_gap` and `kin.extent` masked. In branch_1 the only car ahead is in the other lane. In
branch_2 a car cuts in at 10 s with a 15 m gap, and the instants judged are 12–14 s. In branch_3 a
vehicle combination travels at 15 m/s with a 10 m gap, against a bound of 36 m. All traces run from
0 to 14 s at 1 s steps, with the judged window set to 12–14 s.

## Why I finished
The gate returned OK on the first counted run. I have no open doubts about the node's mapping.
