# NRS_484B_127_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 7 witnesses, 6 names, composes nothing`).

## Gate runs
1. OK. This was the first run, so nothing changed after it.

(Before that, one shell call was refused because it was not the gate command. It used no gate run.)

## What was written
- **Class of `s` (s2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s3):** `existsUser b` (b is not s, `ru_aggregate b` vehicle, `drv_interaction_follows s b` with `p.following_heading_tolerance`).
- **Obligation (s3+s4):** `forallUser b` (the same selection → `rel_surface_gap[s,b,longitudinal] ≥ H·kin_speed s + p.following_closing_time·closing`).
  - `H = cond(env_ice_or_snow, ice, cond(env_wet_road, wet, dry))`.
  - `closing = cond(kin_speed s > kin_speed b, kin_speed s − kin_speed b, 0 m/s)`.
  - Every part comes from the record's obligation text.

## Choices the node left open
- The record says the closing speed counts only "where positive". I wrote this as a `Term.cond` on `speed s > speed b`, with a zero m/s literal otherwise.
- I declared no narrowings, because the record's own narrowings cover the readings.

## Witnesses
- **Setup:** one eastbound lane, 0–2000 m long. Each trace has 3 instants, 0.1 s apart, and the follower drives at 30 m/s.
- **Planned witnesses:**
  - `forbid`: dry road, 20 m gap against the 60 m bound.
  - `permit`: dry road, 100 m gap.
  - `idle`: the car is alone.
  - `blind`: the gap and the extents are masked.
  - `branch_1`: wet road, 75 m gap, between the dry bound (60 m) and the wet bound (90 m).
- **Witnesses I added:**
  - `branch_2`: dry road, leader at 20 m/s, gap shrinking from 68 m to 66 m. It breaks only the closing term (bound 70 m).
  - `branch_3`: icy road, 120 m gap, between the wet bound (90 m) and the ice bound (180 m).

## Why I finished
The gate returned OK on the first run, and no doubt about the node's mapping remains, so I wrote no `node_report.json`.
