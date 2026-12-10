# NRS_484B_250_4_o2 — task result

**Final verdict: OK** (12 witnesses, 21 names, composes nothing)

## Gate runs
1. Run on the unchanged skeletons (not counted): `UNUSED_CLAIM` for every claimed name, as expected before any formula was written.
2. First counted run, after writing the rule and 12 witnesses: **OK**. Nothing was changed after it.

## How the rule is written
- **Class (g1/g6):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (g2–g5, g10):** some intersection `x` and some travel region `c`, with
  `since (rel_occupies s x) (entry ∧ approachCarrier ∧ signalInoperative ∧ afterStop)`.
  - **Entry:** `drv_position_enters_region s x`.
  - **approachCarrier:** `st_lane_enters c x`, `rel_occupies s c`, and the guard from the `st.lane_enters` contract: `c` is a lane (`st_lane c`), or no lane `s` occupies enters `x`.
  - **signalInoperative:** some uncovered `traffic_signal` head governs `c` or `x`, and every uncovered head governing `c` or `x` is `dev_inoperative`.
  - **afterStop:** `rises (¬S)`, where `S = since (on c ∧ off x) (at rest ∧ on c ∧ off x ∧ stopPlace)`. `S` is false at the entry itself, so this says `S` held at the observation just before the entry. That excludes a halt followed by an earlier entry into x.
  - **stopPlace:** one of three places, in order:
    - a pavement stop line marking `c`, with the offset along `c` ≥ 0 and the body within `p.stop_point_tolerance`;
    - else a crosswalk marking `c`, with `s` off it, offset > 0 and within the tolerance;
    - else, with no such crosswalk either, short of `x` (offset > 0) within the tolerance.
- **Obligation:**
  - **Yield (g12), for every intersection `x` that `s` occupies and enters through an approach carrier:**
    - (a) no vehicle other than `s` overlapping `x` is in conflict with `s`;
    - (b) no vehicle other than `s` that is on an approach carrier into `x` which `s` does not occupy, is off `x`, is at rest, and has `sinceRise(at_rest o) > sinceRise(at_rest s)`.
  - **Caution (g11), at every applicable observation:** no road user other than `s`, of any class, is in conflict with `s` (closest approach within `p.conflict_horizon` to below `p.conflict_clearance`).
- **Narrowings declared:** none.

## Choices the node left open
- **Stop line "at" (g10):** besides the body being within the tolerance, the reference point must not be past the line along `c` (offset ≥ 0). Recorded as a doubt.
- **Obligation's selection of `x` (rule 3c):** entry plus approach carrier. The signal and stop conditions are not repeated there; the yield duties depend only on `x`. Recorded as a doubt.
- **g12 (a) is redundant:** at the entry observation, the g11 test implies it, so it can never change a verdict. The gate accepted it. Recorded as a doubt for the planner.

## Witnesses
- **The planned six:**
  - `forbid`: a car waiting on the cross approach since 4 s before `s`'s halt.
  - `permit`: a dark head that governs the intersection itself.
  - `idle`: a green head on `c`.
  - `blind`: `dev.inoperative` masked, with the forbid scene.
  - `branch_1`: a southbound car in the intersection, closest approach 0.7 m.
  - `branch_2`: no halt.
- **Added:**
  - `branch_3`: a halt at the crosswalk; only a sign-indicated stop line marks `c`, and a pavement line marks `E`.
  - `branch_4`: a halt short of the intersection; a crosswalk marks only `E`.
  - `branch_5`: an operative green head governing the intersection itself.
  - `branch_6`: an approach on a roadway segment, straddling a lane that enters no intersection; the waiting car makes it violated.
  - `branch_7`: two vehicles in the intersection that do not conflict (one moving away, one passing 3.5 m clear).
  - `branch_8`: a pedestrian conflict one second after the entry, not at it.

## Why I finished
The gate returned OK. The doubts above are in `node_report.json` for review.
