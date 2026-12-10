# NRS_484B_450_1f: task result

**Final verdict: OK** (16 witnesses, 22 names, composes nothing; the gate notes "1 witness(es) not decided with the run's library as the rule-set members", which it reports and does not judge).

## Gate runs
1. **DECLARATION_MISMATCH** on the untouched skeleton: `purposes` and the `requiredBy` operator were missing. The harness did not count this run. I then wrote the rule (class, applicability, obligation, `purposes := [.standingOrParking]`) and all the witnesses.
2. **VACUOUS**: the stop-line limb of s8 (`st_entrance_of l c` and its distance) changed no witness. In branch_1 the crosswalk limb is also true, because the crosswalk is 2 m away. I added `branch_10`, which has a stop line set back so that s is 5.5 m from the crosswalk (more than the 5 m stop-point tolerance, less than 20 ft). Only the stop line fixes the stopping place there.
3. **OK**.
4. **OK** again, after I edited only the rule's header comment.

## How the rule is written
- **Class:** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s11):** some crosswalk whose `st_region_geometry_distance` from s is at most `Units.feet 20`.
- **Obligation:** `¬ at_rest(s)` or one of four exceptions:
  - **conflict (s5):** some other traffic user is in s's path ahead with the gap between bodies ≤ `p.queue_standstill_gap`, or is approaching within the horizon to a distance below `p.conflict_clearance`;
  - **law (s6):** `requiredBy .halt "s"`;
  - **police (s7):** a police officer's stop direction governs a travel region s occupies;
  - **device (s8):** written exactly as the obligation text describes it.

## Choices the node left open
- **`red_arrow`:** the record gives no direction, so I accept all four directions (`left`, `right`, `straight`, `u_turn`).
- **`rel_surface_gap`:** read as the distance between the bodies (two arguments, no component).
- **`ru.subject`** is used in the subject's class formula.
- **`requiredBy` witnesses:** a small member rule `W_flagger_stop` (a flagger's stop governing a region s occupies requires a halt) is in `setMembers`. It makes the s6 limb false in every scene except `branch_4`, where it holds.
- **No narrowings declared.**

## Why I finished
The gate returned OK. I have one open doubt about the s8 approach-carrier guard, recorded in `node_report.json`.
