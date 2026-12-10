# NRS_484B_450_1g — task result

## Final verdict

**UNANCHORED_VARIABLE** (last gate run). The session ends because the node is wrong for the
gate: it gives no anchoring atom the applicability can use to tie the signal head to the subject
without narrowing a condition span.

## Gate runs

| # | verdict | what changed after it |
|---|---|---|
| 0, 0′ | DECLARATION_MISMATCH (skeleton, not counted) | baseline: purposes and `requiredBy` missing |
| 1 | UNANCHORED_VARIABLE (`d` in applicability) | first full rule + 11 witnesses. Head quantifier outermost; distance = one comparison with `cond`/`abs`; approach nested in carrier quantifiers. Next: rewrote the approach comparison as (head projection) > (subject projection) |
| 2 | UNANCHORED_VARIABLE (`d`) | moved the carrier quantifier outside the head quantifier, so the approach comparison reading `d`, `c` and `s` is a top-level conjunct of `d`'s body |
| 3 | GATE_TIMEOUT (stack overflow, twice) | removed `cond` from the distance (written as "beside ∨ in line ∨ corner disc"); collapsed the two carrier quantifiers into one with an `st_lane c` guard; added witnesses branch_12–17 for the beside and in-line distance cases of each head kind |
| 4 | UNANCHORED_VARIABLE (`d`) | none: stopped here (2 runs left unused) |

Run 3 cannot be read as anchoring passing: the gate returned GATE_TIMEOUT. I don't know whether
the anchoring check had already passed or overflowed before reaching a verdict. Runs 1, 2 and 4
agree. The head is tied to `s` only by comparisons that read `dev_position d` alongside
`kin_position s` / `kin_heading s` / `kin_extent s` (the 30-ft distance) and alongside
`st_lane_direction c` (the approach). The gate does not accept such a comparison as an anchor:
its message names only `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or an atom
relating the variable to a binder.

## Why the node is wrong (for the plan agent)

**Spans s11–s14 (applicability), the quantified signal head `d`.**

The record reads the place by position:
- s11: ground distance from s's body outline to `dev.position` ≤ 30 ft.
- s12: the head lies ahead of `kin.position` along the carrier's `st.lane_direction`.
- s13: "any" head of `dev.traffic_signal` / `dev.pedestrian_signal` /
  `dev.railway_signal_or_gate`, "whatever it displays".
- s14: `dev.mounting` = roadside.

None of these atoms relates the device to a road user or a region. The gate only accepts a
relation atom (in practice `dev_governs d r` for a device) as an anchor. Its comparison of a
device measure with a subject measure does not count.

The node does claim `dev.governs`, but only for s7 and s8. Writing `dev_governs d c` into the
applicability would:
- narrow s13's "any official traffic-control signal" to heads that govern the subject's carrier.
  A pedestrian head, a railway device or a cross-street head would no longer count.
- write s12 with an atom whose contract says it is "Not a stand-in for: a position", and which
  the s12 element does not map.

Hard rules 2 and 3b forbid both. So I report the defect instead of writing it.

What the plan must change (one of):
1. Give s11/s12 a claimed relation atom (or a derived concept) that ties a device to the subject
   or to the carrier it occupies by position. For example, a concept taking the subject and a
   device and stating "the device's position lies within distance D of the body outline, ahead
   along the carrier". The head would then be anchored through a relation, not a bare comparison.
2. Or, if the harness is meant to accept "a comparison that reads both" as an anchor (the task
   instructions say so), the anchoring check needs fixing. It rejected
   `(dev_position d · dir c) > (kin_position s · dir c)` as a top-level conjunct of `d`'s body
   (run 4).

Reading s12 as `dev.governs` is not an option: it is a different reading from the record's.

## Choices the node left open, and what I chose (as the files stand)

- **s2:** `ru_subject s` is a conjunct of the applicability; the class is the vehicle aggregate
  alone.
- **s11:** the outline–point distance is computed in s's body frame from `kin.position`,
  `kin.heading` and `kin.extent`. It is written as the exact union "beside ∨ in line ∨ within
  30 ft of the nearest corner", doubled (|t|+|t| against full sizes, 30 ft + 30 ft), so that only
  the text's 30 ft enters. There is no `cond`, and no root is taken.
- **s12:** the record's guard (a lane s occupies, or any travel region where s occupies no lane)
  is written as one `travel_region` quantifier with `st_lane c ∨ ¬∃ lane l occupied`.
- **s5:** `rel_surface_gap` is read as the distance (no component).
- **s8:** the carrier ranges over `travel_region` existentially with no lane guard, because the
  record names none (rule 3b). Red arrows are written for all four directions.
- **s6:** the witnesses carry one set member: a rule requiring a halt where a flagger directs stop
  on a travel region the road user occupies. It is false where no flagger is present.

No narrowings declared.

## Other observations for the operator

- **Run 3 stack overflow:** the formula used `Term.cond` inside squared terms. That version had
  6 copies of the distance term, each with 2 `cond`s and 4 `abs` nested inside products; the
  same structure without `cond` did not overflow. Core's `cond` evaluation (`condAt`) is linear,
  so the overflow is probably in a gate-side analysis of `cond` terms.

## Why I finished

The gate's anchoring check needs a relation atom for the signal head. The only claimed one
(`dev.governs`) would narrow a condition span and replace the record's positional reading.
Rule 3b says to report that the node gives no usable anchoring atom, not to write around it.
