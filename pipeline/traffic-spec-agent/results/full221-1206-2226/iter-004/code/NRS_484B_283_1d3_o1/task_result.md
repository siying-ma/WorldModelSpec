# NRS_484B_283_1d3_o1 — task result

**Final verdict: OK** (29 witnesses, 8 names, composes nothing; every no_effect pair 1–10 checked).

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['device_instruction']`. The skeleton did not
   set `purposes`; added `purposes := [.deviceInstruction]` and filled in the header's per-span notes.
2. `OK`.

(Before the first gate run, one Bash call with extra arguments was refused by the hook. It was not a
gate run.)

## The rule
- Class (s8): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability (s4, s7, and the record's s9 vicinity narrowing): there is a device `h` of kind
  `pedestrian_signal` and a region `c` of kind `crosswalk` such that all of these hold:
  - `dev_governs_crossing h c`;
  - `dev_pedestrian_signal_state h dont_walk_flashing`;
  - not `dev_pedestrian_signal_countdown h`;
  - `st_region_geometry_distance s c ≤ p.pedestrian_vicinity_reach`.
- Obligation (s9): for every pedestrian_signal `h` and crosswalk `c`, the same selection (bound again
  in full) implies not `drv_position_enters_region s c`.
- s12 is a residue with scope none, so it is not written. Its meets_duty permission ("may continue to
  cross") changes no verdict, because continuing across is not an entry.

## Choices the node left open
None beyond the record. No narrowings were declared. The vicinity reach is the record's own s9
narrowing.

## Witnesses
- **Shared layout:** a 10 m roadway on highway 11 with a marked crosswalk c at x ∈ [0, 4] m and
  sidewalks on both sides. Head h directs only c.
- **forbid / purpose_on:** s walks north from the kerb and steps onto c while h flashes with no
  countdown.
- **permit:** s waits 0.7 m from c.
- **idle:** h shows walk.
- **blind:** `dev.pedestrian_signal` is masked.
- **branch_1:** s enters c under walk and continues across while h flashes.
- **branch_2:** h flashes with its countdown.
- **branch_3:** s is about 16 m from c.
- **purpose_off:** the same scenes as purpose_on with no devices.
- **no_effect pairs:** each sibling rule is engaged before or around s waiting next to c:
  - mid-block crossing, and the same at an overpass region;
  - two signalled intersections;
  - an intersection crossed straight versus diagonally, including a scramble crossing with its own
    head;
  - a blind pedestrian with a yielding, non-yielding, halting or proceeding vehicle;
  - a school crossing guard's stop.

## Why I finished
The gate returned OK on both files. I have no open doubt about the record's mapping, so I wrote no
`node_report.json`.
