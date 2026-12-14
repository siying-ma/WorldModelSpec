# LVMC_11_52_130_A9 — task result

## Final verdict: OK

## Gate runs
1. `OK` — 17 witnesses, 32 names, composes nothing. Reported, not judged: 4 witnesses are not
   decided when the run's library stands in for the rule-set members. That is expected: `requiredBy
   .halt` reads the whole library, and any case of it that could hold leaves the d5 exception
   unknown. The witnesses use their own `setMembers`. No changes followed.

(One earlier shell call was refused by the hook before it ran. It was not a gate run.)

## How the rule is written
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is some fire station entrance e where either
  - the distance from s's body to e is at most `Units.feet 20` (d9), or
  - s occupies a highway h, e lies on h, s is on the opposite side, and the distance to e is at
    most `Units.feet 75` (d11/d12).
  - **Opposite side:** some centre line on h has a lateral offset from s with the same strict sign
    as e's offset and a magnitude no greater than e's.
  - The side test is wrapped in `definedWhen (some centre line lies on h)`, so with no centre line
    it is unknown rather than false, as the record requires.
- Obligation: `¬ at_rest s`, or one of the four `meets_duty` exceptions:
  - d4: a road user of the traffic aggregate is in s's path ahead within the queue gap, or is
    closing on s (closest approach) below the conflict clearance.
  - d5: `requiredBy .halt "s"`.
  - d6: a police officer's stop direction governs a travel region s occupies.
  - d7: one of two device cases:
    - a stop sign, or a signal showing circular_red, flashing_red or red_arrow in any direction,
      governs a carrier c that s occupies, and c enters an intersection i. Following the
      `st.lane_enters` contract, c must be a lane, or no lane that s occupies enters i. s's body
      must also be within the stop-point tolerance of the stop line or crosswalk marking c's
      entrance, or of i itself.
    - a railway signal or gate in its warning state governs c, and s is within the crossing reach
      of a railway crossing.
- `purposes := [.standingOrParking]`, as the node declares.

## Choices the node left open
- "One sign" is read as both offsets strictly positive or both strictly negative, so a zero offset
  is not opposite. This stays within the words, and no narrowing is declared because d11 is a
  condition span.
- No narrowings declared.

## Witnesses
- The 8 planned witnesses.
- `branch_3` to `branch_11`, so that every exception leaf decides at least one witness:
  - fire-official halt through the member rule (requiredBy)
  - police direction
  - stop sign with stop line
  - red signal with crosswalk
  - stop sign at the intersection edge
  - roadway carrier under the approach guard
  - railway lights flashing
  - railway gate down
  - a vehicle closing from behind
- Each witness carries a small member rule (`memberHalt`: a fire official's stop direction
  requires a halt), so `requiredBy` is decided.

## Why I finished
The gate returned OK. One doubt remains about d7 and is filed in `node_report.json`.
