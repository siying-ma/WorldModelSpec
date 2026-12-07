# LVMC_11_48_060 — result

**Final verdict: OK** (gate run 1 of 6: `OK — 5 witnesses, 9 names, composes nothing`).

## Gate runs
1. OK — the first write of the rule and witnesses; nothing changed afterwards.

## How the rule is written
- `truckRoute r`: some `regulatory_sign` device of code `truck_route` governs `r` (f2, f4).
- `onTruckRoute`: s's footprint overlaps a truck-route travel region.
- `fromOtherRoute t2`: s overlaps a truck-route travel region t1 lying on a highway h1 on which t2 does not lie (f4).
- `stretch t2 = since (¬onTruckRoute ∧ ¬fact.call_due_enroute(s)) (fromOtherRoute t2)` (f4, and f5 negated over each observation of the stretch).
- Applicability: `rises onTruckRoute ∧ ∃ t2 travel_region (occupies s t2 ∧ truckRoute t2 ∧ rises (¬ stretch t2))`.
- Obligation: `¬ rises (¬ since (¬onTruckRoute) (street ∧ ¬onTruckRoute))`. Here `street` means s overlaps a travel region u that is not an intersection, that no truck_route sign governs, and that lies on a highway (f1, f2, f3).
- Class: `ru_aggregate s "DEF-NRS-484A-305::truck"`.

## Choices the node left open
- **Previous observation.** `since` is non-strict and the language has no "previous" operator. At the arrival s is on a truck route, so both `since` formulas are false there, and `rises (¬X)` reads X as it stood at the previous observation. There is one corner case. Suppose that at the arrival s also overlaps a truck-route region on a highway that t2 does not lie on. Then `stretch t2` holds at the arrival itself, and the rule is not engaged. I did not declare this as a narrowing because the span is a trigger, which may not be narrowed. It is recorded as a doubt.
- **"Not an intersection"** is written as: no intersection region that s overlaps is u (`existsRegion intersection i (occupies s i ∧ same i u)`, negated).
- **f5.** The record says "declared true at no observation of the stretch". This is written as `¬fact` at each observation of the stretch. Where the source declares nothing, the result is unknown, not "not declared true". Every witness declares the fact.
- **Witnesses.** I added a `no_parking` regulatory sign that governs u in forbid, so that the sign-code leaves are exercised. Forbid also passes through an intersection between u and t2, so that the stretch continues after the street use.

## Why I finished
The gate returned OK. The doubts above are in `node_report.json`.
