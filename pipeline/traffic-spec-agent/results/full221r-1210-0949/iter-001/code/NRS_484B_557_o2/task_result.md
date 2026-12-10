# NRS_484B_557_o2 — task result

## Final verdict

**BARE_LITERAL** (gate run 3 of 6). The session stops here because the **node is wrong**. No change to the two files I own can fix this without breaking hard rule 2.

## Gate runs

1. **BUILD_FAIL**: I passed `Term.measure` a third argument (`[]`), which it does not take. I removed it.
2. **CHECK_FAIL**: My encoding of "s overlapped c at the observation before" (`rises (¬ occ c) ∨ (occ c ∧ ¬ rises (occ c))`) copied the bodies of the accepted concepts `drv.position.leaves_region` and `drv.position.enters_region`.
   - The node claims `drv.position.enters_region`, so I now call it.
   - The node does not claim `leaves_region`. I therefore rewrote the condition as `rel_occupies s c ∧ ¬ drv_position_enters_region s c`: s overlaps c now (e3's words) and did not newly enter it. I dropped the `branch` witness that relied on the leaves disjunct.
3. **BARE_LITERAL**: the formula reads the literals 15 ft (4.572 m) and 50 ft (15.24 m), but the node declares `literals: []`.

## What is wrong with the node: spans e5/e6 — the 50 ft / 15 ft band

Element e6 ("and afterward") maps to this condition: since the approach start, s has been at rest on c "with its body within 50 feet and not less than 15 feet of the crossing (st.region_geometry)". The approach start is itself defined by "its body more than 50 ft from x".

The justification says: "The figures are the law's own, stated in span e5 and carried there by NRS_484B_557_o1; this node reads the same band." Even so, the node:

- declares no `literals` entry for 50 ft or 15 ft, and
- lists no parameter carrying them. `params` holds only `p.halt_speed_tolerance`, `p.conflict_horizon` and `p.conflict_clearance`.

Without those two figures I cannot write e6 as mapped. Leaving the band out would weaken a condition span (the stop anywhere would count, not just a stop in the band), and hard rule 2 forbids weakening a condition span.

**What the plan must change:** declare the law's own figures as node literals so the rule can use them, e.g. `Units.feet 50` and `Units.feet 15` (unit metre) on span e5 or e6, as NRS_484B_557_o1 presumably does.

With that change the rule and witnesses as written should go through. They already use `Units.feet 50` and `Units.feet 15` through `fiftyFeet` / `fifteenFeet`.

## Second issue for the planner: span e3 / "from c it overlapped at the observation before"

The applicability prose says s enters x "from a travel region c it overlapped at the observation before". Stating that overlap exactly includes the case where s left c here, which needs `drv.position.leaves_region`. The node does not claim it, and the gate refuses an inline copy of it.

The rule now requires s to overlap c both at the entry and at the observation before. That does not cover a vehicle that moves wholly off c into the crossing between two observations. Either:

- claim `drv.position.leaves_region` and state the condition as `leaves_region(s, c) ∨ (occupies(s, c) ∧ ¬ enters_region(s, c))`, or
- confirm that e3's present-tense "travel region c s's footprint overlaps" is meant to hold at the entry too.

## Choices made where the node left the writing open

- **"Since the approach start":** written as `since (¬ approachStart) stoppedInBand`. This means some observation where s is at rest in the band on c with x ahead along c, followed by no new approach start up to the entry. Where the trace holds no earlier approach start, the search covers the recording.
- **"Recorded as entering no intersection":** written as every intersection region i satisfying `¬ st_lane_enters c i`. The witnesses include a distant intersection so that this leaf is decided.
- **Kind checks:** the region and device kinds are also stated as atoms (`st_railway_crossing x`, `st_travel_region c`, `dev_stop_sign d`) inside their quantifiers, so a region or device whose kind is unobserved reads as unknown.
- **Obligation:** `∀ r, ru_rail_vehicle r → ¬ (prim_closest_approach_within s r h ∧ prim_closest_approach_distance s r h < clearance)`.

## Witnesses

| Witness | Expected | What it shows |
|---|---|---|
| forbid | violated | Train closes to centre distance 0 within 1 s |
| permit | compliant | No train |
| idle | not_applicable | No stop sign |
| blind | unknown | `ru.rail_vehicle` masked |
| branch_1 | not_applicable | Halt, back off beyond 50 ft, re-enter without halting |
| branch_2 | not_applicable | Halt only 2 m short, inside 15 ft |

## Why I finished

The gate's `BARE_LITERAL` comes from the node itself: the condition it maps for e6 needs the law's figures 50 ft and 15 ft, and the node declares neither as a literal or a parameter. The only change that would pass the gate drops the band from a condition span, which hard rule 2 forbids. Following the procedure, I end the session and report the node to planning rather than spend the remaining runs.
