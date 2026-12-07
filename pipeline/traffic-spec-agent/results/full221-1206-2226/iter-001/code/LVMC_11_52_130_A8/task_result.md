# LVMC_11_52_130_A8 — task result

**Final verdict: OK** (15 witnesses; "reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. Skeletons unchanged (not counted): DECLARATION_MISMATCH — purposes and the rule-set operator were missing → wrote the rule, added `purposes := [.standingOrParking]`, `.requiredBy .halt "s"`, and the witnesses.
2. UNUSED_CLAIM `ru_subject` → added `ru_subject s` to the subject binder's class (a1).
3. VACUOUS — the two "no stop line / no crosswalk marks this carrier" leaves of a6 (ii) were never exercised → added `branch_8` and `branch_9` (violated): a red signal governs the lane, the subject stands just short of the intersection the lane enters, and a far stop line (branch_8) or far crosswalk (branch_9) marks the lane's entrance, so the intersection's edge is not the halt point.
4. **OK**.

Afterwards I only edited the rule's header comment (the per-span notes). The formulas did not change.

## Choices the node left open
- **a6 (ii), "not in it"**: I applied this only to the intersection limb, as the record's sentence places it. It is not applied to the stop-line or crosswalk limbs.
- **a6 (ii), red arrows**: I wrote `red_arrow(<dir>)` as four disjuncts, one per `ArrowDir` (left, right, straight, u_turn).
- **a6 (iii), "the subject not on the crossing"**: The subject occupies no `railway_crossing` region of the scene. The surface has no relation tying a crossing to its device, so this reads "no crossing at all", not "the device's crossing".
- **a6 (ii), the mark is recorded but the subject is far from it**: The intersection limb does not apply in that case. The record says "with no such mark".
- **a2**: Written as `¬at_rest ∧ ¬standing` with `p.halt_speed_tolerance`. Because `standing` implies `at_rest`, the `standing` conjunct never decides anything by itself. Both are kept because the record claims both.
- **a5 witnesses**: Every witness has one witness-only set member, `flaggerRule`. It says a vehicle must halt where a railroad flagger directing stop governs a travel region the vehicle occupies, and its case `halt_for_flagger` requires that halt. `branch_3` exercises it: a5 holds while every a6 limb is false, because a flagger is no police officer.

## Added witnesses
- `branch_3`: a5, flagger — not applicable
- `branch_4`: police officer — not applicable
- `branch_5`: stop sign and stop line — not applicable
- `branch_6`: red signal and crosswalk — not applicable
- `branch_7`: flashing-red signal, no mark, intersection edge — not applicable
- `branch_8`: far stop line — violated
- `branch_9`: far crosswalk — violated

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
