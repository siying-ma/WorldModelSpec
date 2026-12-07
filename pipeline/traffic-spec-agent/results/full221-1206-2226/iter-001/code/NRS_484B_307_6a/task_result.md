# NRS_484B_307_6a — task result

## Final verdict

**CHECK_FAIL**: the node is wrong (a mapping defect on span c3). I ended the session after the first gate run.

## Gate runs

1. **CHECK_FAIL**:
   ```
   applicability.body.body.body.and[1].and[1].and[0].or[1]: inline body of accepted
   `drv.position.leaves_region`; claim and call that concept with these arguments and parameters
   instead of copying its formula: {'s': {'var': 's'}, 'r': {'var': 'c'}}, {}
   obligation.body.body.body.implies[0].and[1].and[1].and[0].or[1]: (same)
   ```
   I made no change after this run. The fix the gate asks for is to claim a concept, and only the
   node can do that (see below).

## What was written

Rule (`TrafficSpec/Rules/NRS_484B/NRS_484B_307_6a.lean`), as the record states it:
- class of `s`: `ru_aggregate s DEF-NRS-484A-285::traffic ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- selection (c, x, h): `st_lane_enters c x ∧ dev_governs h c ∧ (occupies s c ∨ rises ¬occupies s c)
  ∧ red ∧ since red (since yellowAlone (yellowAlone ∧ occupies s c))`. Here `yellowAlone` means
  circular_yellow and none of the 22 other states of `dev.traffic_signal`. Because `since` is
  non-strict and yellow-alone excludes red, the yellow-alone observation it finds is the one just
  before the onset of the current red. The inner `since` checks that the subject was on c during
  that yellow-alone run, i.e. that it faced the yellow.
- applicability: ∃ travel_region c, ∃ intersection x, ∃ traffic_signal h, selection.
- obligation: ∀ c x h, selection → ¬ `drv_position_enters_region s x`. This repeats the whole
  selection, per hard rule 3c.
- `purposes := [.deviceInstruction]`. No narrowings.

Witnesses: forbid, permit, idle, blind, the two purpose_device_instruction witnesses and branch_1,
plus two more:
- branch_2 (not_applicable): the last yellow is shown with a green arrow, so the yellow is not alone.
- branch_3 (violated): the car faces the yellow on c, moves to c2 at the yellow's last
  observation, then comes back to c and enters x on the red.

Because of the CHECK_FAIL, the gate never evaluated these witnesses.

## Why the node is wrong (span c3, the applicability)

The record's applicability says the subject's footprint overlaps c *"at the observation or the one
before"*. The formula language reads a previous observation only through `rises`. "Overlapped c at
the previous observation and not now" is `rises (¬ rel_occupies s c)`, which is the accepted body
of `drv.position.leaves_region`. The gate refuses that inline copy and asks for the concept to be
claimed and called. The node does not claim `drv.position.leaves_region`. Under hard rules 3 and 5
I may neither use an unclaimed concept nor copy its body.

The alternatives I considered all write c3 more narrowly than the record. One is
`since (enters_region s x) (occupies s c)`, i.e. "on c now, or entering x now having been on c
just before". It flags the same violations, but it turns compliant instants into not-applicable
ones. Hard rule 2 forbids narrowing a condition span, so none of these are open to me.

**What the plan must change:** pick one of these.
- On element c3, add `drv.position.leaves_region` to `derived`. c3 is then written
  `rel_occupies s c ∨ drv_position_leaves_region s c`, keeping "at the observation or the one
  before" as stated.
- Or restate the applicability so that it does not need the previous observation's occupancy of c
  (for example, occupancy of c at the observation only), and accept what that drops.

With the first fix, the rest of the rule above can stay as it is.

## Choices the node left open

- I wrote "no other state" by listing every other spelling of the `dev.traffic_signal` state set,
  including dark, unknown and the arrows in all four directions. Taken together, these are one
  enumeration test.

## Why I finished

The gate's CHECK_FAIL can only be cleared by claiming `drv.position.leaves_region` in the node, or
by narrowing a condition span, which hard rule 2 forbids. So the node is wrong as mapped, and I
ended the session to report it instead of using more of the gate budget.
