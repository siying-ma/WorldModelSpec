# NRS_484B_587_1 — task result

## Final verdict

`UNANCHORED_VARIABLE` (gate run 1 of 6). I ended the session because the node is wrong: the s2
trigger, as the record maps it, cannot be written with anchored variables using the atoms the node
claims.

## Gate runs

1. `UNANCHORED_VARIABLE`: in the applicability, the ramp-lane variable `r` and the sign variable
   `d` of the s2 trigger ("some regulatory sign of code entrance or exit governs a ramp lane of the
   scene") share no atom with the binder `s`, nor with a variable tied to it. I made no change
   after this run (see below).

## What was written

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability:
  `ru_subject s ∧ (∃ h:controlled_access. enters_region s h ∨ leaves_region s h) ∧ (∃ r:ramp_lane. ∃ d:regulatory_sign. dev_governs d r ∧ (code d = entrance ∨ code d = exit))`.
- Obligation (s7 is `meets_duty`, so it sits beside the duty): for every controlled-access `h`, either
  - `s` does not enter `h`, or at that observation `s` occupies a ramp lane governed by an `entrance` sign; and
  - `s` does not leave `h`, or `since (¬occ s h) (occ s h ∧ s occupies a ramp lane governed by an exit sign)`.
- Witnesses: forbid, permit, idle and blind, plus `branch_1` (leaves by a signed exit lane, compliant) and `branch_2` (leaves onto a frontage road, violated). Because the gate stopped at the anchoring check, the witnesses were never evaluated.

I made no choices beyond the record's and declared no narrowings.

## Why I finished — the node is wrong

**Span s2** ("When official traffic-control devices are erected giving notice thereof,"). The
record's `applicability` reads this as "some regulatory sign of code entrance or exit governs a
ramp lane **of the scene**". Its narrowing also says "no relation of the sign to the particular
highway being recorded beyond the ramp lane it governs". The element claims `dev.regulatory_sign`,
`dev.governs` and `st.ramp_lane`. None of these relates the ramp lane, or the sign, to the subject
`s` or to the controlled-access region `h` that `s` enters or leaves:

- `dev_governs` ties `d` to `r` only.
- `rel_occupies` ties `s` to `r` only if `s` is on the lane. That is the s7 exception's condition, not s2's trigger. The forbid scene depends on the trigger holding while `s` is on no ramp lane.

So the trigger asks whether any sign anywhere in the scene qualifies. Rule 3b forbids that, and
the gate refuses it. I can't anchor it without adding a relation the record does not state, or a
tautological tie that would only satisfy the checker. Either would misstate the record.

**What planning must change.** The trigger has to tie the devices to the highway that `s` enters
or leaves. The words "giving notice thereof" refer to devices about that controlled-access
highway. One option is to claim `st.on_way` (`st_on_way r h`: the ramp lane lies on the highway
region `h`) on s2 and s7, and read the trigger as "a regulatory sign of code entrance or exit
governs a ramp lane `r` lying on `h`, where `s` enters or leaves `h`". Then `r` is tied through `h`,
and `h` is tied to `s` through the enters/leaves concepts. A geometric relation would also work.
The narrowing that disclaims any sign-to-highway relation should then be withdrawn or revised.

The s7 exception, as written, is anchored: `r` is tied by `rel_occupies s r`, and `d` by `dev_governs d r`.
