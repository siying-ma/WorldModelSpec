# NRS_484B_363_4 — task result

**Final verdict: OK** (8 witnesses, 12 names, composes nothing)

## Gate runs
1. **OK**: the rule (class, applicability, obligation) and all eight witnesses, written in one pass.
2. **OK**: I changed only the rule file's header comment, adding how each span is written, then re-ran the gate to confirm.

## The rule
- **Class of s:** `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- **Applicability:** there is a travel region r and a zone sign z such that:
  - s occupies r;
  - z is of kind school or school_crossing, is not an end sign, and governs r;
  - the trace declares `asm.school_session_day` and `asm.school_operation_half_hour_period` true (exceptions (a) and (b), negated);
  - exception (c) does not hold. Exception (c) means: some speed limit beacon governs r, `asm.pupils_in_class_hours` is declared, and every beacon governing r is not flashing;
  - exception (d) does not hold. Exception (d) means: no speed limit beacon governs r, and `prim_conditions_hold(z, s)` is false.

  Both exceptions are read for each (r, z) pair, as the record's applicability states.
- **Obligation:** there is no road user b that meets all of these: b is not s, b is in the vehicle aggregate, b is not at rest (`drv_motion_at_rest` with `p.halt_speed_tolerance`), and s passes b from behind (`drv_interaction_passes_from_behind(s, b)` with `p.following_heading_tolerance`). `rel.same_direction` is read inside that concept; the gate did not report it as an unused claim.

## Choices the node left open
- None that needed a narrowing; `narrowings` is empty.
- How I chose to build the witnesses:
  - `idle` has a school zone sign that governs only a third lane, which s never occupies. This makes the applicability decided false rather than unobserved.
  - `branch_3` has a beacon that is not flashing, with `asm.pupils_in_class_hours` declared true.
  - `branch_4` declares `asm.school_session_day` false.
  - The zone sign's legend is read with no restriction (`conditions := some {}`), so `prim_conditions_hold` is true wherever the witnesses need it.

## Why I finished
The gate returned OK, and I have no doubt left open about the record or the rule's form, so I did not write `node_report.json`.
