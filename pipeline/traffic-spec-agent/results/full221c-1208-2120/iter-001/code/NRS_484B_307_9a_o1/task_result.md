# NRS_484B_307_9a_o1 — task result

**Final verdict: OK** (9 witnesses, 11 names, composes NRS_484B_307_9b)

## Gate runs
1. `BUILD_FAIL` — the witness used string region and device ids, but `RegionId` and `DeviceId` are `Nat` (`Foundations/Handles.lean`). Fix: switched to numeric ids with named constants.
   (I also re-ran the gate once by mistake on the same files. The harness did not count that run.)
2. `CHECK_FAIL` — I had written "overlapped c at the observation before the entry" as `rises (¬ rel_occupies s c)`. That copies the body of the accepted concept `drv.position.leaves_region`. Fix: I now call `drv_position_leaves_region s c` there; the node claims it in o1.
3. `OK`.

## How the rule is written
- **s1:** `ru_aggregate s traffic ∨ ru_aggregate s vehicle`.
- **t1 + c1 (applicability):**
  - There is an intersection `x` that s leaves at this observation (`drv_position_leaves_region s x`).
  - At s's latest entry into `x`, written `since (¬ enters s x) (enters s x ∧ …)`, the following held:
    - a `travel_region` c with `st_lane_enters c x` was occupied by s there or at the observation before. This is written `rel_occupies s c ∨ drv_position_leaves_region s c`;
    - c is governed (`dev_governs h c`) by a `traffic_signal` h that showed `circular_red` together with `green_arrow(left|right|u_turn)`.
- **r1:** `¬ ruleCase NRS_484B_307_9b proceed_on_unchanging_red_arrow {s↦s}`, read at that same entry observation (inside the `since`), as the record states.
- **o1 (obligation):**
  - For every x, c and h, the whole selection of the applicability is restated.
  - The arrow direction d is read at the same latest entry, `since (¬ enters) (enters ∧ shows h green_arrow(d))`.
  - Then `drv_motion_heading_change_since_entry s x` (step `p.heading_since_step_carla_scene_graph`) must be:
    - at least `p.turn_heading_min` for a left arrow;
    - at most `−p.turn_heading_min` for a right arrow;
    - at least `p.u_turn_heading_min` for a U-turn arrow.
  - Keeping the direction out of the shared selection does not change the meaning: both `since`s are anchored at the same latest entry. It does mean each direction's comparison is a separate leaf that a witness can exercise.

## Choices the node left open
- **"Or the observation before it"** (applicability, c1) is written through `drv.position.leaves_region` on c, which is a claimed concept. No narrowing is needed: it states exactly the record's words.
- **"Other than an intersection"** gets no conjunct of its own. `st_lane_enters c x` only holds for a carrier, never for an intersection. An intersection used as c is decided false through `dev_governs` in the witnesses. This is recorded as a doubt in `node_report.json`.
- **No narrowings declared.**

## Witnesses
- **Shared geometry:**
  - intersection `x` at [0,16]×[−8,8];
  - approach lane `c` entering `x`, with a stop line and a 3 m crosswalk between `c` and `x`;
  - exit lanes recorded as entering no intersection;
  - cross-street approaches, with a separate head `hx`;
  - one scene every 50 ms.
- **Planned witnesses:**
  - `forbid`: left arrow, car goes straight, 0°.
  - `permit`: left arrow, car turns left about 90°.
  - `idle`: circular green only.
  - `blind`: as `forbid`, with `kin.yaw_rate` masked.
  - `branch_1`: a motorcycle halts short of the stop line through the red-with-green-left-arrow display while the cross street's green begins twice, then goes straight. I built it from the 9(b) contract alone; under the gate it is not applicable.
- **Extra branches I added:**
  - `branch_2`: right arrow, straight → violated.
  - `branch_3`: U-turn arrow, left turn of about 90° → violated.
  - `branch_4`: a 3 m motorcycle no longer overlaps `c` at its entry but did one observation before → violated. This exercises the leaves-region limb.
  - `branch_5`: a road user of no aggregate class → not applicable.

## Why I finished
The gate returned `OK`. One doubt that I could not settle is written to `node_report.json`.
