# LVMC_11_40_180_B — task result

**Final verdict: OK** (15 witnesses: the 11 planned ones plus 4 extra branches; the rule composes nothing).

## Gate runs
1. On the untouched skeletons: DECLARATION_MISMATCH (the skeleton had no `cases` or `purposes`). Not counted against the budget.
2. Run by mistake with an extra `--help` argument; the hook refused it, so the gate never ran.
3. Ran again on the untouched skeletons by mistake: the same DECLARATION_MISMATCH. Not counted.
4. After writing the rule and the witnesses: **OK**.

## How the rule is written
- **Class (s5):** the subject is in one of the three admitted aggregates. This is an `or` of three `ru_aggregate` atoms.
- **Applicability:** made of these parts:
  - `asm.within_city_limits` (s3), and
  - some device `g` of kind `regulatory_sign` (s1, s6) whose code is either:
    - `bicycle_ebike_escooter_prohibited`, or
    - `bicycles_prohibited`, but only when the subject is in the bicycle aggregate (s4), and
  - `prim_conditions_hold g s` (s7), and
  - `g` governs a region the subject's footprint overlaps (`rel_occupies`) (s2). That region can be:
    - a sidewalk (`dev_governs_sidewalk`), or
    - a roadway (`dev_governs`), or
    - a lane (`dev_governs`).

  Roadway and lane get separate quantifiers because both are claimed and `lane` does not refine `roadway`.
- **Obligation (s8):** `drv_motion_at_rest s` with `p.halt_speed_tolerance`. It names no region, so no region selection had to be repeated in it.
- **Case `on_signed_region`:** requires halt, `shown` = at rest, `when = .tt` (its situation is the applicability). **Purpose:** `deviceInstruction`.
- **Narrowings:** none added.

## Choices the node left open
- **Extra witnesses** so every leaf is exercised:
  - `branch_3`: a bicycle on a governed roadway.
  - `branch_4`: an electric bicycle on a sidewalk under a `bicycle_ebike_escooter_prohibited` sign.
  - `branch_5`: the sign's time window does not cover the scene's civil time, so its conditions fail and the rule does not apply.
  - `branch_6`: the city-limits assumption is false, so the rule does not apply.
- **`branch_2`** builds only a lane region, with no roadway region, so it exercises the lane branch alone.

## Why I finished
The gate returned OK. No doubt about the node's mapping remains, so I wrote no `node_report.json`.
