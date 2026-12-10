# NRS_484B_307_9a_o2 — task result

## Final verdict

`WITNESS_FAIL`. The only failures left come from the `no_effect` entry 1 (r1 → NRS_484B_307_9b,
cumulative). **The node is wrong at that entry** (see "Why I finished").

## Gate runs

0. (not counted: skeleton files) `UNUSED_CLAIM`, as expected. I ran it by mistake before writing anything.
1. `WITNESS_FAIL`. The rule was written and built, and the static checks passed, but the witnesses
   were still skeletons, so every scene lacked track 1. The gate also reported the three no_effect
   messages. Change after this run: I wrote all the witnesses.
2. `WITNESS_FAIL`. The path length in `no_effect_1_complied` was shorter than the
   straight-line move between k 1 and k 2. Two no_effect messages remained:
   - in no_effect_1_complied, `NRS_484B_307_9b` "does not apply …, or is not complied with (or is
     unknown) at some observation";
   - in no_effect_1_broken, `NRS_484B_307_9b` "is violated at no observation at which it applies".
   Changes after this run: I fixed the path length and gave head 500 `uncovered`, `inoperative` and
   `mounting` values, in case 9b reads them.
3. `WITNESS_FAIL`. Only the same two no_effect messages remain. Every witness of this rule (forbid,
   permit, idle, blind, the two no_effect witnesses for this rule's own verdict, branch_1 and
   branch_2) now gets its expected verdict.

## How the rule is written (choices the node left open)

- **s1:** `ru_aggregate` traffic ∧ `ru_aggregate` vehicle.
- **t1:** a `traffic_signal` head showing `circular_red` together with `green_arrow(left|right|u_turn)`.
- **c1:** the record's approach and within limbs are written as one formula. It requires a travel
  region c with `st_lane_enters c x`, and then
  `since (occupies s x) ((enters_region s x ∨ ¬occupies s x) ∧ occupies s c ∧ ∃h governs h c ∧ combo h)`.
  - When j is the judged observation and s is outside x, this is the approach limb.
  - When j is an entry, or j is the observation before an entry and s has occupied x continuously
    since, this is the within limb: "at its latest entry, or the observation before it".
  - "c other than an intersection" gets no leaf of its own. `st_lane_enters` admits only carriers,
    and for c = x the approach limb (s on x and not on x) is contradictory. A separate leaf could
    never move a witness.
- **o1:**
  - Yielding means `drv_motion_at_rest` or `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
  - Danger is `prim_closest_approach_within ∧ prim_closest_approach_distance < clearance`. It uses
    the pedestrian-crossing parameters when u is of the pedestrian aggregate and the conflict
    parameters otherwise, as the record says.
- **c2 + c3 + l1:** u is of the pedestrian aggregate and occupies a crosswalk k with
  `st_entrance_of k e ∧ st_lane_enters e x`, under `asm.lawful_presence_in_adjacent_crosswalk`.
- **c4 + c5 + l2:** u is of the traffic aggregate and occupies x, under `asm.lawful_use_of_intersection`.
- **Obligation:** for every u with `¬same u s`, if there is an intersection x where s is facing
  (the whole selection written again), u is owed a yield at x, and danger(u) holds, then s yields.
- **No narrowings.**

The branch witnesses cover leaves the planned scenes miss:

- **branch_1:** the within limb entered at the entry observation itself.
- **branch_2:** other traffic in the intersection, judged with the conflict parameters.

## Why I finished — the node is wrong at r1 / `no_effect` entry 1

The `no_effect` entry maps r1 to `NRS_484B_307_9b` as "cumulative". That plans a witness,
`no_effect_1_broken`, in which 9b must be **violated** at some observation where it applies. 9b's
record says "Obligation: None: a permission". In Core, a permission's obligation is `.tt`, and
`Rule.verdicts` (`RuleEval.lean`) never returns `violated` for it. So no trace can satisfy
`no_effect_1_broken`, and the gate reports "`NRS_484B_307_9b` is violated at no observation at
which it applies". I built the planned narrative: a motorcycle goes straight on red with a green
left arrow, without stopping. The gate still reports that message.

`no_effect_1_complied` also fails: 9b "does not apply … or is not complied with (or is unknown) at
some observation". The trace is a motorcycle on lane 10 under red with a green left arrow, then
inside the intersection having entered from lane 10. That meets 9b's stated applicability at every
observation, as far as its contract states it. I cannot read 9b's formulas, so I could not find
which leaf of 9b is false or unknown there. This needs checking too, but it is secondary: the
broken witness cannot pass in any case.

**What the plan agent must change.** Paragraph (b) is a permission that keeps the same yield. A
cumulative no_effect entry, with a complied/broken witness pair, cannot be shown against a rule that
is never violated. Planning should do one of these:
- record r1's relation to 9b under a reason or witness form the gate accepts for a permission
  target;
- or carry r1 differently, for example as a reference with no effect on this duty.

Either way, the plan must not require a witness in which 9b is violated. If a complied witness is
kept, planning should check which of 9b's leaves it needs observed.
