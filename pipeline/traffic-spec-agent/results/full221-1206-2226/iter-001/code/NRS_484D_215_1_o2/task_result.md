# NRS_484D_215_1_o2 — task result

## Final verdict
`BARE_LITERAL` (gate run 1 of 6). The session ends here because **the node is wrong**: there is no Lean fix for this.

## Gate runs
1. `BARE_LITERAL`: `formula literals [('762/5','metre'), ('1524/5','metre')] ≠ the node's declared literals [('762/5','metre')]`.
   The 500‑foot figure (f11) is declared. The 1,000‑foot figure (304.8 m) that f5 borrows from NRS 484D.100(1)(b) is not.
   I made no change after this run (see below).

(Before that run, by mistake, I issued one shell command with extra arguments. The hook refused it and it never ran,
so it was not a gate run.)

## The node defect (for the plan agent)
- **Span f5** (borrowing f6) claims `env.visibility`. Both its justification and the record's `applicability` read it as
  "env.visibility below the borrowed 1,000 feet" (NRS 484D.100(1)(b): "not clearly discernible at a distance of 1,000 feet ahead").
- The record's `literals` list only `f11: 500 ft`, and no parameter in `params` carries the visibility bound. A rule cannot say
  "visibility below 1,000 feet" without a magnitude:
  - written through `Units.feet 1000`, the figure is an undeclared literal (`BARE_LITERAL`);
  - left out, `env.visibility` becomes a claimed but unused atom (`UNUSED_CLAIM`) and limb (b) of the borrowed times is lost.
- **Fix:** add a literal to the record, `{ "span": "f5", "text": "1,000 feet", "value": 1000, "unit": "ft" }`. It is the figure of the borrowed
  definition text (f6 → NRS‑484D‑100‑1). If literals may only sit on reference spans, put it on `f6` instead. Either way, the
  gate's declared literals must include 304.8 m.

## What the files hold (ready once the literal is declared)
- Rule: `clsS` is `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`. The applicability is the conjunction of:
  - not `drv_motion_at_rest s (p.halt_speed_tolerance)`;
  - some highway h with a roadway or a shoulder r on it (`st_on_way r h`) that s occupies;
  - one of: `env_darkness`, or `env_visibility < Units.feet 1000`, or a `regulatory_sign` d with code `lamps_on`,
    `prim_conditions_hold d s`, and `dev_governs d r` for a `travel_region` r that s occupies;
  - some o ≠ s with `ru_aggregate o DEF-NRS-484A-320::vehicle`, `rel_oncoming s o (p.oncoming_heading_tolerance)`, and
    `rel_surface_gap s o ≤ Units.feet 500`.

  The obligation is `sig_headlamp s low_beam`.
- Witnesses: forbid, permit, idle, blind and branch_1/2 as planned. I added these branches so every leaf is exercised:
  - branch_3: s at rest → not applicable;
  - branch_4: s on the shoulder → violated;
  - branch_5: daytime fog at 100 m visibility → violated;
  - branch_6: daytime with a lamps_on sign → violated;
  - branch_7: daytime, clear, no sign → not applicable.

  The witness checks never ran, because the gate stopped at the literal check.

## Choices the node left open
- **Obligation:** f12's duty, under the record's own reading (upper beam = glare, off = no distribution), and the f13/f15 deemed
  lower beam both come down to `sig_headlamp = low_beam`. I wrote them as one leaf rather than a redundant `.or`. I declared no narrowing.
- **f4:** the roadway or shoulder must lie on a highway region (`st_on_way`). Both limbs share one highway quantifier.
- **f9:** the vehicle aggregate is written once, on o (f10). On s it would be implied by the motor‑vehicle class and would be vacuous.

## Why I finished
The gate requires every magnitude in the rule to be a declared literal or a reading parameter. The node maps f5 to a
visibility bound of 1,000 feet but declares neither. No legitimate edit to the two files can pass both `BARE_LITERAL` and
`UNUSED_CLAIM`, so the blueprint has to change.
