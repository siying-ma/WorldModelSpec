# LVMC_11_52_305_A — task result

**Final verdict: WITNESS_FAIL** (`branch_2: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-170::trailer]`).
The node is wrong; the session ends without OK.

## Gate runs

1. (skeletons, not counted) DECLARATION_MISMATCH — `purposes [] ≠ ['standing_or_parking']`.
2. (skeletons, not counted; an accidental repeat) same verdict.
3. UNUSED_CLAIM `ru_subject` — after writing the class, applicability, obligation, `purposes := [.standingOrParking]`
   and 16 witnesses. Fix: conjoined `ru_subject s` into the applicability (p3).
4. WITNESS_FAIL — only `branch_2` fails; every other witness (forbid, permit, idle, blind, branch_1,
   branch_3, both purpose controls, and my own branch_4 to branch_10) passes, and no other check reported.

## How the rule is written

- Class: `ru_aggregate s commercial_vehicle ∨ ru_aggregate s trailer ∨ (ru_vehicle_combination s ∧ ru_aggregate s vehicle)`.
- Applicability: `ru_subject s` ∧ s occupies a `highway` ∧ city-limits asm ∧ (residence-district asm ∨ school/park asm)
  ∧ (length ≥ 24 ft ∨ unladen mass > 8000 lb) ∧ ¬(parking_permitted sign whose conditions hold governs a
  travel region s occupies) ∧ ¬(commercial ∧ ((at_rest ∧ door open on either side ∧ sinceRise(at_rest) ≤
  p.commercial_loading_dwell_time) ∨ fact.essential_work_nearby s)).
- Obligation: `¬ drv_motion_standing s`.
- Choices left open: none of my own. I declared no narrowings. B(1) and its standard p17 go in the
  applicability as a lifts_duty exception, because `branch_1` expects `not_applicable`.

## Why the node is wrong

**Span p10 ("trailer,")** is mapped to `ru.aggregate=DEF-LVMC-11-02-170::trailer`. In this run's reading
that aggregate has **no included class**; `ru.trailer` is only *unresolved*. `ru_aggregate` is true only
when the road user carries an included class. So the trailer limb is never true: for a road user of
class `trailer` it is unknown (`aggregate_unresolved`), and false for everything else. Core
(`Vocab/Atoms.lean`, `ru_aggregate`) and gate run 4 both confirm this. As a result, the planned
`branch_2` cannot reach its planned `violated` verdict with the mapping the node states. In it, a
trailer tracked on its own, 8 m long and not commercial, stands on the street. No witness can be
built differently to fix this: the claimed atom itself cannot hold.

A related problem: the p11 alternative "the drawn unit is a trailer of the admitted aggregate" also
reads this aggregate.

**What the plan must change** (pick one):
- Resolve `ru.trailer` under `DEF-LVMC-11-02-170::trailer` in the reading as included, or as included
  beside a non-commercial condition, so that a standalone non-commercial trailer is a member; or
- Re-map p10 to an atom that can hold for a standalone trailer (e.g. `ru.trailer`, together with
  whatever the definition's "other than a commercial vehicle" exclusion requires), if the
  definitions allow the class atom; or
- If the run means to leave trailer membership unresolved, re-plan `branch_2` to expect `unknown`,
  and accept that p10 never engages the rule.

## Smaller point for review (not blocking)

The obligation is "not standing", and standing requires every door closed. So a commercial vehicle
at rest with a door open for longer than `p.commercial_loading_dwell_time` reads **compliant**, not
violated. My `branch_4` witness shows this. The p17 dwell bound therefore only moves the verdict
between `not_applicable` and `compliant`; it never yields a violation. The plan may want to check
whether that is what it intends for B(1)'s "but only for that period of time".

## Why I finished

The only remaining failure comes from the node's mapping of p10 together with the run's aggregate
reading, not from the Lean. Rule 3 bars me from writing p10 with an unclaimed atom, and the planned
verdict of `branch_2` is fixed. I am ending the session and reporting the node.
