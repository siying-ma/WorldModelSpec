# NRS_484B_283_1d2 — task result

## Final verdict: WITNESS_FAIL (budget spent)

The only remaining failure is the pair of `no_effect_10` witnesses: the gate never finds
`NRS_484B_350_1b` engaged for the vehicle in them. Everything else passes the gate: the rule, the
seven planned witnesses of this rule (forbid, permit, idle, blind, branch_1, both purpose
witnesses), and the no_effect witnesses for entries 1–9 (287_1a–e, 290_o1–o3, 350_1a), each
complied and each broken. Some checks may run only after the witnesses pass (e.g. VACUOUS); the
gate never got that far, so they have not run.

## The rule (as written)

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` (s8).
- `countdownOn` (s7): `dev_pedestrian_signal_state h dont_walk_flashing ∧ dev_pedestrian_signal_countdown h`.
- `crossedDuringCountdown` (s9): `since countdownOn (countdownOn ∧ rel_occupies s c)`. This means
  s overlapped c at some observation of the current run of countdown observations.
- Applicability (s4, s7, s9, and the timing of s10): there is some `pedestrian_signal` h and some
  `crosswalk` c with `dev_governs_crossing h c`, h shows `dont_walk_steady` here, and
  `rises (¬ crossedDuringCountdown)`. In words: at the observation before, h was flashing with the
  countdown and s had been on c during that run; here the countdown has ended. This is the
  record's applicability, read through its own s10 narrowing.
- Obligation (s10): `forallRegion roadway r, ¬ rel_occupies s r`, so s overlaps no roadway.
- `purposes := [.deviceInstruction]`. No narrowings of my own; the record's s10 narrowing is the
  only reading.

## Gate runs

0. (Skeleton, not counted) DECLARATION_MISMATCH: `purposes` was empty. I set `[.deviceInstruction]`.
1. WITNESS_FAIL: the core witnesses passed. All no_effect witnesses failed because they did not
   engage the composed rules (the gate requires each composed rule to apply and be complied with,
   or be violated, in the paired witnesses). I built real scenes for all ten entries.
2. WITNESS_FAIL: entries 1–9 passed. Only `NRS_484B_350_1b` (no_effect_10) failed. In that scene
   the vehicle was at rest throughout, on a roadway governed by a school-crossing-guard stop,
   with the roadway on highway 5.
3. WITNESS_FAIL, same failure. I changed the vehicle to arrive moving, then come to rest under the
   stop, and had the guard go from proceed to stop, in case the "since" needs an onset.
4. WITNESS_FAIL, same failure. I re-sampled at 20 Hz with every kinematic field observed
   (acceleration, yaw rate, path length, gear, brakes, …), in case a sampled-duration step or an
   unset field left 350_1b unknown.
5. WITNESS_FAIL, same failure. The guard's stop now ended (stop 0.5–4 s, then proceed) and the
   vehicle proceeded after that, in case 350_1b only engages after the stop direction is lowered.
6. WITNESS_FAIL, same failure. I lengthened the stop to 12 s at 10 Hz before lowering it, in case
   350_1b's anchor needs 350_1a's `p.immediate_stop_window` to have elapsed.

## Why I finished

The gate budget is spent. I could not make `NRS_484B_350_1b` engage from its record. As written,
its applicability is:

- the vehicle overlaps a travel region governed by a school-crossing-guard direction;
- that region is on a highway (`st.on_way`);
- since an observation at which the vehicle was at rest under the guard's stop on a governed
  region it overlapped, it has overlapped a governed region at every observation.

Every scene I built from run 2 onward meets all of that. The same building blocks work for other
entries: the roadway (`ways = [5]`) and highway 5 satisfy 287_1a's `st.on_way`/`st.highway`
selection, and the guard device (role `school_crossing_guard`, `governs = [1]`) and the vehicle
satisfy 350_1a. So 350_1b's library formula reads something its contract does not state. Without
reading that rule, which I may not do, I cannot tell what.

**For the plan / repair agent:** check `NRS_484B_350_1b`'s accepted formula against the contract
shown to this node. Either:
- correct the contract summary, so its no_effect witnesses can be built from it; or
- reconsider whether entry 10 (no_effect on 350_1b, `map: {}`) should stay on this node. 350_1b
  binds only a vehicle and maps nothing to this pedestrian.

This rule and its witnesses for entries 1–9 need no change. Only the two `no_effect_10_*` scenes
(`guardScene` in the witness file) need re-shaping once 350_1b's real engagement condition is
known.

## Choices left open by the record

- "The observation before" is written with `rises (¬ X)` rather than a frame operator, since the
  language has no `next`/`prev`. Together with `dont_walk_steady` here, it is exactly "steady here,
  flashing with countdown (and s on c during that run) at the observation before".
- The obligation binds every roadway, as the record says ("overlaps no roadway").
- In the no_effect_5 witnesses, the "broken" case is written as the contract reads 287_1e: s enters
  the marked diagonal crosswalk while that crosswalk's own pedestrian head (device 12) shows steady
  don't walk.
