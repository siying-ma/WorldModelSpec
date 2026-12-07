# drv.road.yield_controlled_carrier — task result

**Final verdict: OK** (3 witnesses, 6 names, reads 5 atoms)

## Gate runs
1. `UNUSED_CLAIM` on the untouched skeleton (not counted against the budget).
2. `VACUOUS`: the flashing-red head's `dev_governs` leaf did no work, because the only head in
   `fails` governed c. **Change:** added a second head to `fails` that shows flashing red but
   governs only lane 101, so that leaf now decides the verdict.
3. `OK`.

## Body
`travel_region(c) ∧ (∃ stop_sign d. governs(d,c) ∨ ∃ yield_sign e. governs(e,c) ∨ ∃ traffic_signal h. governs(h,c) ∧ shows(h, flashing_red))`

## Choices the record left open
- **st.travel_region**: no Boolean atom reads a region's kind, so I wrote it as
  `existsRegion (.lit "travel_region") "r" (same r c)`. This quantifier is pinned to the formal
  `c` and does not range over other regions. It is not a narrowing, because the meaning is the
  same; the concept file's header explains it.
- No narrowings were declared. The contract's false and unknown cases come straight from
  three-valued `or` and `existsDevice`: an unobserved governance or an unobserved head state
  makes the result unknown.

## Witnesses
Lane 100 is c (eastbound) and lane 101 is a second lane (westbound), with one car on lane 100.
- `holds`: a stop sign governs lane 100.
- `fails`: a stop sign and a yield sign govern lane 101 only. A head governing lane 100 shows a
  steady circular red, and a flashing-red head governs lane 101 only. Governance is observed for
  every device.
- `blind`: a stop sign sits beside the lane, governance is unobserved, and `dev.governs` is masked.

## Why I finished
The gate returned `OK`.
