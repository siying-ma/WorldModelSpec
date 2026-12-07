# NRS_484B_307_8d — task result

**Final verdict: OK** (4 witnesses, 28 names, composes nothing).

## Gate runs
1. `VACUOUS` — applicability leaf `rel_occupies s x` moved no decided witness: in `permit` the
   subject was on c at every instant of engagement. Added `branch_1` (compliant): the second
   cross-street green onset occurs while the motorcycle is inside x, off c, having entered x from c,
   so engagement there rests on the "overlapping x having last entered it from c" limb.
2. `OK`.

## How the rule is written
- Class of `s`: disjunction of the five admitted aggregates (`ru_aggregate` with the aggregate id)
  and `ru_trimobile`.
- Applicability (m1, m2, m6, m7): ∃ travel region c, ∃ intersection x: `st_lane_enters c x`;
  `since (occupies s x) (occupies s c)` (on c, or in x continuously since being on c); ∃ traffic
  signal h with `dev_governs h c`, `since (redAlone h) (halted c x ∧ redAlone h)` and
  `count (crossGreen c x) (halted c x ∧ redAlone h) ≥ 2`. `redAlone` = shows circular_red and none of
  the other 21 states; `crossGreen` = some head governing a carrier entering x that lies on a
  highway on which c does not lie shows circular_green or a green arrow.
- Permission: `permission := true`, `obligation := .tt`, one `permits` case
  `proceed_on_unchanging_red`:
  - `shown`: same selection, subject not at rest, `drv_position_enters_region s x`.
  - `when`: same selection; no prohibited turn (m9: not until(in x, leaves x ∧ heading change since
    entry ≥ turn min with a governing no_left_turn sign whose conditions hold, or ≤ −turn min with
    a no_right_turn sign); yields (m11–m14: every other pedestrian/traffic road user proceeding as
    directed by the signal at x whose closest approach within the horizon is below the clearance —
    pedestrian parameters for a pedestrian, conflict parameters otherwise — finds the subject at
    rest or decelerating at least p.conflict_response_deceleration).
- The literal "two" is `twoCycles : Nat := 2`, the `count` bound.
- No narrowings declared (every carried span is a condition or trigger).

## Choices the node left open
- The halt is read as starting under the red alone (start of the latest run of the halt under red),
  not exactly at the red's onset.
- The turn of m9 is read ahead from the observation (strong until to the leaving of x), since at the
  leaving the record's applicability no longer holds.
- Idle: the passenger car has an observed, empty class list. `ru.motor_vehicle` is unresolved under
  `DEF-NRS-484A-135::motorcycle` in the run's reading, so a car labelled motor_vehicle would make the
  class unknown, not false.

These choices are recorded as doubts in `node_report.json`, together with the `branch_1` engagement
artefact (the rule engages in x even where the two cycles completed only after the subject moved)
and the case leaves (m9, m11–m14) that no witness exercises.

## Why I finished
The gate returned OK on run 2. The doubts I could not settle are in `node_report.json`.
