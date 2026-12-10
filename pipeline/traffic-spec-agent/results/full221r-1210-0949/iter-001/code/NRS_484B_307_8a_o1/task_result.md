# NRS_484B_307_8a_o1 — task result

**Final verdict: OK** (19 witnesses, composes nothing).

## Gate runs
0. (uncounted, skeletons) DECLARATION_MISMATCH: `purposes` missing → set `purposes := [.deviceInstruction]`.
1. CHECK_FAIL: the search's "off P at the previous observation" used `rises (not (rel_occupies s P))`, which is the body of the accepted concept `drv.position.leaves_region`. The node does not claim that concept. I restated the search as `since (enters P) (since (¬occ P ∧ ¬approachStart) act)`. The inner `since` fails at the event because s is on P, so the outer one reads it at the observation before the entry. This also cuts the search at an earlier overlap of P.
2. OK.

## How the rule is written
- **Class (d2):** `ru_aggregate s traffic ∧ ru_aggregate s vehicle`.
- **Carrier (d3):** c ranges over `travel_region`. s occupies c and `st_lane_enters c x` holds for an `intersection` x. Guard: c is a lane s occupies, or no lane s occupies enters x. A head governs c through `dev_governs`.
- **Red alone (d1):** some `traffic_signal` governing c shows `circular_red`, and no head governing c shows any of the other 22 spellings.
- **Place (d5–d7):**
  - First, the stop line whose observed entrances list c.
  - Failing that, when every stop line is observed not to mark c, the crosswalk that marks c.
  - Failing both, x itself.
  - The event is `drv_position_enters_region s P`.
- **Act (d4):** all of the following at one observation:
  - `drv_motion_at_rest` (p.halt_speed_tolerance);
  - s on c and off P;
  - `prim_region_offset_along s P c > 0`;
  - `st_region_geometry_distance s P ≤ p.stop_point_tolerance`.
- **Approach start:** s on c and off P, with P ahead and farther than the tolerance.
- **Search:** see run 1 above.
- **Obligation:** repeats the whole selection of c, x and P and owes the duty through every selected carrier and place (∀ with implications).

## Choices left open
- **No narrowings.** None of the readings is narrower than the record's words.
- **"Any other state"** includes `dark` and `unknown`, following the record literally (doubt filed).
- **"Previous occurrence of the same event"** is read as any earlier overlap of P (doubt filed).
- **The carrier is read at the event observation;** the language has no previous-observation operator (doubt filed).
- **`st.stop_line`'s `marked_by`** is not written. By its contract every stop line is marked by pavement or by a sign, so the record's "(marked_by pavement or sign)" holds for every stop line.

## Witnesses
The planned seven, plus branch_1…12:
- **Stop line, crosswalk and bare-intersection layouts:** each has a no-halt, a halt, a halt-then-back-beyond-tolerance, and a halt-then-re-entry witness.
- **Roadway carrier:** one witness where no occupied lane enters the intersection.
- **Red with a green arrow:** one witness (not applicable).

## Why I finished
The gate returned OK. Two doubts remain open for review and are recorded in `node_report.json`.
