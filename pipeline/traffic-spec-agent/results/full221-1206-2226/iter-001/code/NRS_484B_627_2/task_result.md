# NRS_484B_627_2 — task result

**Final verdict: OK** (gate run 2 of 6)

## Gate runs
1. `UNUSED_CLAIM ru_subject`: the a1 claim `ru.subject` was not used. I conjoined `ru_subject(s)` into the applicability.
2. `OK`: 15 witnesses, 24 names, composes nothing. The gate also said: "reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members". This is information about `requiredBy` against the run's library. The witnesses themselves use their own `setMembers`.

## Rule as written
- Class of s: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability: `ru_subject(s)` ∧ ∃ roadway r. `rel_occupies(s, r)`.
- Obligation: the duty, or-ed with five `meets_duty` exceptions:
  - **Duty:** ¬(`drv_motion_at_rest(s)` ∧ ∃t≠s: traffic(t) ∧ `in_path_ahead(t, s)` ∧ surface_gap(t, s) ≤ speed(t)·headway + standstill gap).
  - **(i)** Some u≠s is a conflict: closest approach within the horizon below the clearance, or u in s's path ahead at a gap ≤ the standstill gap.
  - **(ii)** A police officer's stop direction governs a travel region s occupies.
  - **(iii)** There is an intersection x and a travel region c with `rel_occupies(s, c)` ∧ `st_lane_enters(c, x)` ∧ `drv_position_halted_short_of_entrance_mark(s, c, x)`, and c is governed by a stop sign or by a signal head showing `circular_red`, `red_arrow(any dir)` or `flashing_red`.
  - **(iv)** A railway signal or gate governing a travel region s occupies has its lights flashing or its gate lowering or down.
  - **(v)** `requiredBy .halt "s"`.
- `purposes := [.standingOrParking]`.

## Choices the node left open
- **`red_arrow`:** the record names it without a direction, so I spelled out all four directions as alternatives (they count as one enumeration leaf).
- **`rel_surface_gap`:** I read it without a component, i.e. as the distance, which is what the contract gives for that form.
- **`rel_occupies(s, c)` in (iii):** I wrote it to tie c to the binder for anchoring. It is already implied by the concept, so it adds nothing to the meaning.
- **No narrowings of my own.**

## Witnesses
- **Planned:** forbid, permit, idle, blind and the purpose pair.
- **`branch_1`–`branch_3`** as planned.
- **Extra branches I added:**
  - `branch_4`: a fast-closing follower, which exercises the closest-approach limb.
  - `branch_5`: a stop sign at a marked stop line.
  - `branch_6`: a red signal at the stop line.
  - `branch_7`: railway lights flashing.
  - `branch_8`: railway gate down.
  - `branch_9`: a flagger's stop. Exception (ii) does not cover it, because a flagger is not a police officer; it complies through `requiredBy`, via a small set-member rule requiring a halt under a flagger's stop.
- **Set member:** every witness uses that same member, so `requiredBy` is decided false where no flagger is present.

## Doubt (filed in node_report.json)
- **a7:** exception (i) lets the impeded follower itself be the conflicting road user. So a halt that creates a severe rear-end conflict counts as "necessary for safe operation" (`branch_4` passes as compliant). The rule follows the record as written.

## Why I finished
The gate returned OK, and the node maps every span in a form I could write without changing it. The one remaining doubt is filed for review.
