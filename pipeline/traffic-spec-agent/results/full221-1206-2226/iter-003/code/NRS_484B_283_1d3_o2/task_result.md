# NRS_484B_283_1d3_o2 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 28 witnesses, all 10 no_effect pairs checked. No change was needed afterwards.

(Before that, one shell call written with a pipe was refused by the hook without running the gate; it
was not a gate run.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: `existsDevice pedestrian_signal h`, `existsRegion crosswalk c`, `dev_governs_crossing h c`,
  and `h` shows `dont_walk_steady` now, and the previous observation is read through
  `rises (not (flashNoTimer ∧ continuedCrossing))`. Because `flashNoTimer` is false wherever `h` shows
  steady, this is exactly "flashNoTimer ∧ continuedCrossing held at the observation before".
  - `flashNoTimer` = state `dont_walk_flashing` ∧ ¬`dev_pedestrian_signal_countdown`.
  - `walkEntry` = `since (¬E) (E ∧ walk)`, where E = `drv_position_enters_region s c`. It means s's
    latest entry onto c so far was under walk. An entry before the recording is no rise, so it is not
    counted.
  - `runStart` = `flashNoTimer ∧ rises (¬(¬flashNoTimer ∧ walkEntry))`. This holds at the first
    observation of a flashing run whose preceding observation had `walkEntry`, which is "the latest entry
    before that run under walk" as the applicability states it.
  - `continuedCrossing` = `since flashNoTimer (rel_occupies s c ∧ since flashNoTimer runStart)`. It means
    s overlapped c at some observation of the run.
- Obligation: `(∀ roadway r, ¬rel_occupies s r) ∨ (∃ safety_zone z, rel_occupies s z)`.
- `purposes := [.deviceInstruction]`, from the node's `purposes`. The skeleton had omitted it.
- I made no narrowings of my own. The record's s13 narrowing is the plan's and is not restated.

## Choices left open
- **"The observation before":** written with `rises` over the negation, as explained above. The language
  has no `prev` operator, so this was the only way to express it.
- **"Latest entry before that run":** I followed the applicability text, so the entry is judged at the
  observation just before the run starts. The s10 element says only "latest entry". The two readings
  differ only when s enters under walk, leaves c, and re-enters during the flashing run. This is recorded
  as a doubt in `node_report.json`.
- **Witness `no_effect_5_broken`:** its narrative says s walks "outside the diagonal crossing the devices
  mark". The scene that makes NRS_484B_287_1e's own duty fail is different: s steps onto the marked
  diagonal crossing while the head directing it shows `dont_walk_steady`. The trace's doc comment says
  so. This rule is compliant on it, as planned.

## Why I finished
The gate returned OK, the only acceptance signal.
