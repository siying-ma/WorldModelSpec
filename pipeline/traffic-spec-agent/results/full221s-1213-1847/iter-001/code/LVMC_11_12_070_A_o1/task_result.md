# LVMC_11_12_070_A_o1 — task result

## Final verdict

`UNUSED_CLAIM` (`drv_motion_at_rest`). **The node is wrong**: I stopped here and did not work around it.

## Gate runs

0. (Two runs by accident, not counted, on the files exactly as the harness wrote them: `CHECK_FAIL`, "no formula reads
   `LVMC_11_20_040` as compliance". This was the placeholder `.tt` obligation.)
1. Rule and witnesses written → `UNUSED_CLAIM drv_motion_at_rest`. Nothing changed after this run (see below).

## What was written

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (a1).
- Applicability (a3): `existsRegion intersection x` such that either
  - a lane `c` that `s` occupies (`rel_occupies`) enters `x` (`st_lane_enters`), or
  - no lane `s` occupies enters `x`, and a `travel_region` `c` that `s` occupies enters `x` (this is the
    lanes-first guard of the `st.lane_enters` contract).

  In either case, some `highway h` has `drv_road_priority_way_at x h`, and for every `highway h2`,
  `priority_way_at x h2 → ¬ st_on_way c h2` ("c lies on no such h").
- Obligation (a2/a2b): `.rule "LVMC_11_20_040" [("s","s")]`, the compliance composition. A rule that is not engaged
  counts as complied with.
- Witnesses: a cross-shaped layout. Through highway h runs east–west with lane hw (no device). Minor way m
  runs north–south with lane c, which has a stop sign and a pavement stop line marking c. Each trace ends at
  the observation where s enters x while still on its lane:
  - **forbid:** s drives through at 10 m/s.
  - **permit:** s halts with its front 10 cm short of the line, then enters.
  - **idle:** s is on hw, a lane of h.
  - **blind:** same as forbid, with `st.lane_enters` masked.

  These witnesses have not been judged: the gate stopped at the claims check.
- No narrowings were added.

## Why the node is wrong (span a2)

Span a2 ("shall stop") claims `derived: ["drv.motion.at_rest"]`. Its justification says "drv.motion.at_rest within
p.halt_speed_tolerance", and it puts *where and when* the halt is owed entirely in the a2b composition
(`LVMC_11_20_040` as `compliance`). The record's own `obligation` is just that composition. There is nothing
left in this rule for `drv.motion.at_rest` to say:

1. The node's `params` is `[]`. Calling `drv_motion_at_rest` needs its `speed_tolerance` parameter, and
   `p.halt_speed_tolerance` is not declared, so any call would be a PARAM_MISMATCH or an undeclared parameter.
2. Any use of the concept beside `.rule "LVMC_11_20_040"` would do one of two things:
   - restate the at-rest act of LVMC_11_20_040 without its place and history bound, which is inlining the
     composed rule (forbidden by rule 6) and changes the duty;
   - or be a vacuous tautology written only to satisfy the claim check.

**What the plan agent must change:** on span a2, drop `drv.motion.at_rest` from the element (a2 carries no atom
of its own: the stop "as required by this Code" is the composed rule's act). Alternatively, fold a2 into the
a2b reference. Keep `params` empty. Nothing else in the record needs to change for the rule written here.

## Choices the node left open

- "c lies on no such h" is written as: for every highway with priority at `x`, `c` does not lie on it. The
  existence of a priority way is a separate conjunct.
- The applicability's "or enters x at the observation while occupying such a carrier" is covered by the
  occupancy limb. Occupying such a carrier is already enough, and `drv.position.enters_region` is not
  claimed.

## Why I finished

The `UNUSED_CLAIM` comes from the node's mapping of span a2, not from the Lean. The only fixes would change the duty, inline
LVMC_11_20_040, or add a parameter the node does not declare. Under the procedure, a claim mismatch that
cannot be fixed against the node ends the session with a report.
