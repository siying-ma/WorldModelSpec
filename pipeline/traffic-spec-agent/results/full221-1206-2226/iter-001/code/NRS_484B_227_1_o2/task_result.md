# NRS_484B_227_1_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 11 witnesses, 12 names, composes nothing`).

## Gate runs
1. `OK`. This was the first and only run. The rule and the witnesses were written in one pass before it.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (t):** there is a highway `h` that `s` occupies, with a median or divider lying on it (`st_on_way`) and two distinct roadways lying on it (`.not (.same r1 r2)`).
- **Obligation (o2):** this re-selects every `h` with the applicability's whole selection (`selected h`). At each one:
  - **(a)** `s` occupies no median or divider that lies on `h`.
  - **(b)** If `s` is not `drv_motion_at_rest` (checked with `p.halt_speed_tolerance`), then for **every** lane and **every** roadway lying on `h` that `s` occupies, the heading is not a left turn and not opposed:
    - Left turn: `dot < p.following_heading_tolerance` and `cross > 0`, where `cross` = direction × heading.
    - Opposed: `dot < −p.following_heading_tolerance`.
  - Heading and direction are read through their normalised `x`/`y` components.
- **Exception (ex, meets_duty):** `.or duty exception`. The exception holds where `s` occupies an intersection, or occupies a median or divider whose `opening` attribute is true.
- **Narrowings added:** none. Every reading is the record's own.

## Choices the node left open
- **Which regions the exception covers:** the record's exception does not say the intersection or the opened median must lie on `h`, so I did not add that condition.
- **Zero literal:** the zero that `cross` is compared with is written as `.lit Q.zero .ratio`, because the cross product of two unit vectors is a ratio. The skeleton's `zeroMetres` is kept but not used.

## Witnesses
- The 5 planned witnesses: `forbid`, `permit`, `idle`, `blind`, `branch_1`.
- I added `branch_2`…`branch_7` so that every leaf has a witness that exercises it:
  - `branch_2` (violated): roadway only, no lanes mapped, heading opposed.
  - `branch_3` (violated): lane only, the roadway's direction is not recorded, left turn (dot 0.6, cross 0.8).
  - `branch_4` (compliant): slight left drift (dot 0.96).
  - `branch_5` (compliant): right turn (cross −0.8).
  - `branch_6` (compliant): at rest, facing the wrong way.
  - `branch_7` (compliant): left turn inside an intersection.

## Why I finished
The gate returned `OK`. I recorded one doubt in `node_report.json`: if a roadway's direction is not recorded, the turn limb is unknown even when the lane's direction already shows compliance.
