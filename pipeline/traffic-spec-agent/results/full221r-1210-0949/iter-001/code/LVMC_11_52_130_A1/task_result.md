# LVMC_11_52_130_A1 — task result

**Final verdict: OK** (25 witnesses, 35 names, composes LVMC_11_52_130_A3; gate note: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. (uncounted, skeleton unchanged) CHECK_FAIL: the `unless` composition on A3 was missing (expected for the skeleton).
2. (uncounted, skeleton unchanged) Run by mistake, same result.
3. BUILD_FAIL: the witness used the bare numeral `0` as a `Q` speed. Replaced it with `still := Units.metresPerSecond 0`.
4. BUILD_FAIL: one remaining `0` in branch_1. Fixed.
5. **OK**.

## How the node is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle ∧ ru_subject s`.
- Applicability: not (ru_official_vehicle s ∧ kind postal ∧ fact.on_official_business s) ∧ posted place ∧ ¬ruleApplies A3 {s↦s} (s9 unless, scoping s10). The posted place is one of:
  - a regulatory sign of code no_stopping, no_standing or no_parking whose conditions hold and that governs a travel region s occupies;
  - a sign of those codes or parking_permitted, or a parking_restricted zone sign, whose conditions hold and state a duration limit (limit ≥ 0 s);
  - s occupies a curb zone of kind no_stopping, no_parking, passenger_loading or freight_loading.
- Obligation: ¬(i ∨ ii ∨ iii ∨ iv ∨ v) ∨ exceptions (a)–(d), each limb as in the record's obligation:
  - (iii) parked is standing, or `holdsFor .time p.commercial_loading_dwell_time` at_rest.
  - (iv) is `sinceRise at_rest > dev_zone_sign_duration_limit d`.
  - (a) is the s4 conflict exception.
  - (b) is `requiredBy .halt "s"`.
  - (c) is a police officer's stop direction.
  - (d) is a stop sign or red signal with a stop line or crosswalk marking the entrance (`st_entrance_of`) within p.stop_point_tolerance, or a railway signal or gate with lights flashing or gate lowering or down.
- `purposes := [.standingOrParking]` (the node's purpose; the skeleton did not list it).
- No narrowings were chosen.

## Witnesses
- The 10 planned witnesses, plus branch_5 … branch_19, which exercise each duty limb and each exception limb:
  - conflict approach;
  - queued in the path ahead;
  - requiredBy, through a flagger member rule;
  - police officer;
  - stop sign with stop line;
  - red signal with crosswalk;
  - railway lights flashing;
  - railway gate down;
  - no_standing;
  - no_parking while standing;
  - no_parking dwell over 1200 s;
  - parking_restricted zone over its limit;
  - no_stopping curb;
  - no_parking curb;
  - halted far from the stop line.
- Every witness carries one member rule, a flagger stop requiring a halt. Without it, `requiredBy` would be unknown because the library would declare no case requiring a halt.

## Choices left open and doubts
- **Permit witness differs from the plan.** The `permit` narrative ("no_parking sign with empty conditions") cannot be compliant under the record's formula. Limb (iv) reads the sign's duration limit, and Core reports it unknown, not false, where the legend states none. The permit sign therefore states a two-hour limit.
- **"State a duration limit"** is written as `limit ≥ 0`. It is unknown, not false, where no limit is stated.
- Both doubts are in `node_report.json` for review.

## Why I finished
The gate returned OK. The remaining doubts come from the Core vocabulary (no decidable "states no duration limit") and are recorded in `node_report.json`. They are not choices I could settle within the record's mapping.
