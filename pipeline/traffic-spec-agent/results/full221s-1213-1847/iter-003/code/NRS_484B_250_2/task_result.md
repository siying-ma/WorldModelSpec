# NRS_484B_250_2 — task result

**Final verdict: OK** (21 witnesses; the no_effect pairs for NRS_484B_250_4_o1/o2/o3 checked).

## Gate runs
1. (I made a mistake and ran the gate command with an extra argument, which the hook refused. It was not a gate run.)
2. Skeletons unchanged → `UNUSED_CLAIM` (not counted).
3. `WITNESS_FAIL`: in branch_8 and branch_9, v's heading stayed the same between t=0 and t=50 ms while its yaw rate was non-zero, so the trace lint rejected them. Fix: v's heading now changes direction at every scene.
4. `VACUOUS`: four inner leaves of the "lanes first" guard did no work in any witness: `rel_occupies s l` and `st_lane_enters l x` in the applicability, and `rel_occupies v l3` and `st_lane_enters l3 x` in the obligation's "enters ahead" copy. Fix: added branch_10 (s enters through a roadway approach segment with no lanes while touching an exit lane) and branch_11 (v enters 1 s after s through a roadway segment while touching an exit lane).
5. `OK`.

## How the rule is written
- **Applicability:** some intersection x that s enters (`drv_position_enters_region`). s comes in through an approach carrier c, lanes first: c is a travel region s occupies that enters x, and c is either a lane or there is no lane s occupies that enters x. x must not be controlled, meaning no travel region that is x itself or enters x is governed by an uncovered traffic signal, a stop sign or a yield sign.
- **Obligation:** the record's selection of x (entered and not controlled) is written again. For every approach carrier c of s, there is no road user v such that all of these hold:
  - v is not s, is in the vehicle aggregate, and is on s's right (`rel_bearing s v "right"`).
  - For some carrier w (also lanes first), v entered x through w within p.simultaneous_entry_time before now and still occupies x, or v enters x through w within that time after now.
  - w lies on a highway that c does not lie on.
  - The exception does not hold for (c, w): the exception is that c's and w's directions are opposed (dot product < −p.oncoming_heading_tolerance) and one of these holds: s has declared int.left_turn at x, v shows a left turn indicator, v gives a left arm signal, or v's heading change since entering x is at least p.turn_heading_min.

## Choices the node left open
- I ranged v's carrier w existentially: one carrier w that raises the conflict is enough. The duty through s's carriers is universal ("owed through each").
- The exception and v's bearing are read at the judged observation, which is s's entry. v's carrier is read at v's own entry observation, inside the time window.
- I wrote "governing x or a carrier entering x" as a single region quantifier: `same r x ∨ st_lane_enters r x`.
- I added no narrowings.

## Witnesses
These are the planned 12, plus branch_3 to branch_11:
- branch_3: v enters within the window *after* s (violated).
- branch_4: v is a bicycle (compliant).
- branch_5: both carriers lie on the same highway (compliant).
- branch_6: decoy devices that control nothing at x (violated).
- branch_7: a yield sign governs x itself (not applicable).
- branch_8: v comes from the opposite direction without turning, giving a 15° heading change (violated).
- branch_9: as branch_8, but v turns left 90° (compliant).
- branch_10 and branch_11: roadway approach carriers, as described in gate run 4.

## Why I finished
The gate returned OK. One doubt remains about how the record times the exception; I filed it in `node_report.json`.
