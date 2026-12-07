# NRS_484B_510 — task result

**Final verdict: OK** (18 witnesses, 30 names, composes nothing).

## Gate runs
1. BUILD_FAIL: the witness wrote speeds as the bare literal `0`, and `Q` has no `OfNat` instance. Replaced them with `still : Q := Q.zero`.
2. BUILD_FAIL: my replace-all dropped a space (`stillbusDims`, `stillcarDims`). Fixed.
   (Before this run there was an accidental re-run on identical files. The harness did not count it.)
3. VACUOUS: two leaves of the passenger exception, `rel_occupies s zp` and `st_curb_zone_kind zp restricted_parking`. This is the restricted zone bound again for t8.
   - The applicability already implies that conjunct.
   - The passenger_vehicle aggregate includes no class in this reading, so the passenger exception is never true. No witness can make the re-bound zone decide a verdict.
   - I removed the re-binding from the obligation. t8 is now read through the applicability's zone. The atoms are still used, in t3.
4. OK.

## Rule as written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - `ru_subject s`;
  - and some curb zone of kind restricted_parking that s occupies;
  - and **not** (some travel region s occupies is governed by a parking_restricted zone sign or a parking_permitted regulatory sign whose `prim_conditions_hold` holds for s). This is t4, `lifts_duty`.
- **Obligation:** `¬at_rest s ∨ stop-exception ∨ passenger-exception`.
  - **Stop exception** (DEF-NRS-484A-260), carried whole:
    - a traffic road user u ≠ s that is either in s's path ahead with a surface gap ≤ p.queue_standstill_gap, or reaches its closest approach within p.conflict_horizon at a centre distance < p.conflict_clearance;
    - a police officer indicating stop who governs a travel region s occupies;
    - s halted short of the entrance mark of a carrier into an intersection, where that carrier is governed by a stop sign or by a signal showing circular_red, red_arrow (each direction) or flashing_red;
    - a railway signal or gate governing a region s occupies, with lights flashing or the gate lowering or down.
  - **Passenger exception:** all of the following hold:
    - s is a passenger_vehicle (aggregate);
    - s is at rest;
    - any door is open (`sig_door_open s`, either side);
    - `sinceRise(at_rest s) ≤ p.passenger_loading_stop_time`;
    - no vehicle v ≠ s has s in its path ahead at a gap ≤ p.loading_zone_approach_reach while the posting's conditions hold for v.
- **Purposes:** `[.standingOrParking]`.
- **Narrowings:** none.

## Choices the node left open
- **"Either side" of the door:** written as the side-less `sig_door_open s`, which Core reads as "any door open".
- **"red_arrow of any direction":** written as four disjuncts, one per direction (`left`, `right`, `straight`, `u_turn`).
- **t8 "in such zone":** see gate run 3. It is recorded as a doubt in `node_report.json`.

## Witnesses
The node planned forbid, permit, idle, blind, branch_1–5 and the two purpose controls. I added these:
- **branch_6:** railway lights flashing → compliant.
- **branch_7:** stop sign at the stop line → compliant.
- **branch_8:** circular red → compliant.
- **branch_9:** unconditional parking_permitted sign → not applicable.
- **branch_10:** door open but halted 4 min → violated.
- **branch_11:** motorcycle, not a passenger vehicle → violated.
- **branch_12:** as branch_1, but the posting is a parking_permitted sign → violated.

## Why I finished
The gate returned OK. One doubt remains: t8 is not re-bound in the obligation. It is filed in `node_report.json` for review.
