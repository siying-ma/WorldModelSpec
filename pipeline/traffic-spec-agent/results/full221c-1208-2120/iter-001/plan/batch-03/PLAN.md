# Plan — batch-03 (run full221c-1208-2120, iteration 001)

No law-local aggregates are needed; `aggregates.jsonl` is empty. Every class is an admitted aggregate claimed as `ru.aggregate=<id>`.

**NRS_484B_270_7b.**
- **Decision:** One node. A rider of a bicycle, electric bicycle or electric scooter who draws ahead of a motor vehicle from behind must, at every observation of that pass, have:
  - no contact with any road user;
  - a body gap of at least `p.bicycle_passing_clearance` to the vehicle while abreast of it;
  - no serious conflict with any other road user.
- **Reason:** The mapping index used `drv.interaction.passes_from_behind`, which is fenced. "Overtake and pass" means coming up from behind and drawing ahead, so this node uses `drv.interaction.draws_ahead_from_behind` instead. That concept was proposed this iteration and is reused here by id; it is not proposed again. "Safely without endangering" is a standard. It is turned into tests using the door-and-mirror clearance and the traffic-conflict technique, and is not a surrogate.
- **Reversal signal:** If a later catalogue makes a passing-clearance concept or a side-of-pass concept admissible, the abreast gap test should be rebased on it.

**NRS_484B_283_1c.**
- **Decision:** A vehicle that draws ahead of another vehicle, where that vehicle is at rest within `p.stop_point_tolerance` of a crosswalk and was approached from the rear with aligned headings, violates the rule when a pedestrian overlapped that crosswalk at any observation of the pass.
- **Reason:** What the driver "determined" and the stopped vehicle's purpose cannot be observed. They are read through the outcome: a pedestrian on the crosswalk shows that the vehicle stopped to let a pedestrian cross (observable_reading, category purpose). The exception is `meets_duty`.
- **Cross-references (no_effect):** Every rule cited in the reference is recorded as `cumulative`:
  - 484B.287(1)(a)–(e) bind only pedestrians.
  - 484B.290 and 484B.350(1)(a)–(b) add duties for drivers but permit no pass.
- **Reversal signal:** If the catalogue gains a concept for a pedestrian waiting to cross at a curb, it should be added to the exception.

**NRS_484B_307_2a.**
- **Decision:** A yield node only. "May proceed straight through or turn" has no "only", so it confines nothing and serves just to mark the traffic the yield binds. The "unless another device ... prohibits" clause is a residue with scope `none`, because it limits the permission and not the duty.
- **Reason (how yielding is tested):** For each protected road user that comes within the conflict horizon and clearance, the subject must be at rest or decelerating by at least `p.conflict_response_deceleration`. Pedestrians use the pedestrian crossing parameters.
- **Reason ("lawfully"):** "Lawfully" is cut into its own span (`l1`, and `l2` where it appears a second time). It is carried by an assumption: `asm.lawful_presence_in_intersection_or_adjacent_crosswalk`, `asm.lawful_presence_in_adjacent_crosswalk` or `asm.lawful_use_of_intersection`. The words that follow it are carried by presence atoms. A narrowing is not allowed on a condition span, which is why an assumption is used. The `lawful` rule-set operator was rejected for two reasons: an "every" scope over an incomplete rule set would never be true, and a case cannot read rule-set operators.
- **Reason ("at the time the signal is exhibited"):** This is read as the latest onset (a rise) of the display on the head that governs the subject's carrier.
- **Reversal signal:** If rule-set operators become readable with complete scopes, "lawfully" should be rebased on `lawful`.

**NRS_484B_307_3a.**
- **Decision:** A yield node built like 2a:
  - pedestrians in an adjacent crosswalk and other traffic in the intersection are protected;
  - both are counted from the onset of the circular green plus green turn arrow on one head.
- **Reason:** The permission covers every movement, so it confines nothing. The advisory sentence about opposing traffic is definitional, with a residue.
- **Reversal signal:** If heads that display the arrow separately from the circular green are recorded as different heads, the trigger should range over pairs of heads governing the same carrier.

**NRS_484B_307_4a_o1 / 4a_o2.**
- **Decision:** Two nodes.
  - **o1:** "May proceed only in the direction indicated" becomes a movement duty, judged where the subject leaves the intersection after entering on a green turn arrow alone. It uses `drv.motion.heading_change_since_entry`, compared against `p.turn_heading_min` or `p.u_turn_heading_min`.
  - **o2:** The yield. There are no time words, so protection is presence at the judged observation.
- **Reason:** "Only" confines the entry, so it is an obligation. "So long as the arrow is illuminated" is read at the entry.
- **Reversal signal:** If a lane-level movement concept (exit carrier relative to entry carrier) is admitted, the heading-change test should be replaced with it.

**NRS_484B_307_5a_o1 / 5a_o2.**
- **Decision:** Two nodes.
  - **o1:** "Must not turn right or left" on a green straight-through arrow alone. The magnitude of the heading change since entry, read at the exit, must be below `p.turn_heading_min`.
  - **o2:** The yield, protecting those present at the onset of the arrow.
- **Reason:** These are separate duties with separate events.
- **Reversal signal:** Same as 4a.

**NRS_484B_307_7a_o1 / 7a_o2.**
- **Decision:** Two nodes.
  - **o1:** Joins the caution standard, judged at entry, with the movement duty, judged at exit.
    - "Cautiously" is operationalized through the traffic-conflict technique: at entry, any conflicting road user requires the subject to be at rest or decelerating. It is not a surrogate.
    - The exception "other such movement as is permitted by other signal indications displayed at the same time" is `meets_duty`. The exception is cut into three spans:
      - "or other such movement" is the exception span, carried by the heading change at exit;
      - "as is permitted" is carried by the assumption `asm.no_red_permission_beside_flashing_yellow_arrow`;
      - "by other signal indications displayed at the same time." is carried by the signal atoms.

      Only green and yellow indications are read: circular indications permit any movement, and arrows permit their own direction.
    - Two branch scenarios cover a flashing yellow arrow with circular green, going straight (compliant), and an entry into conflict without slowing (violated).
  - **o2:** The yield to pedestrians and to other traffic within the intersection, at the judged observation.
- **Reversal signal:** If caution is to bound the entry speed itself, a speed parameter from the catalogue would be needed.

**NRS_484B_307_9a_o1 / 9a_o2.**
- **Decision:** Two nodes.
  - **o1:** The movement duty on a steady red with a green turn arrow. The reference to paragraph (b) is composed as an exception reading case `proceed_on_unchanging_red_arrow` of NRS_484B_307_9b at the entry observation. A branch scenario has a motorcycle going straight under that case (not applicable).
  - **o2:** The yield. Its reference to 9b is a `cumulative` no_effect, because 9b's own permission requires the same yield in its item (4).
- **Reason:** In both nodes the advisory sentence is definitional, with a residue.
- **Reversal signal:** If 9b's case is renamed or split, the o1 composition must follow it.

## For the operator

- **Concept substitution:** `drv.interaction.draws_ahead_from_behind` replaces the fenced `passes_from_behind` in NRS_484B_270_7b and NRS_484B_283_1c, against the mapping index. The concept is reused by id and not re-proposed.
- **"Lawfully":** In every 307 node it is its own span, carried by a new `asm.*` assumption (three ids in total, plus `asm.no_red_permission_beside_flashing_yellow_arrow` in 7a). If a reviewer prefers the `lawful` rule-set operator once scopes are complete, these assumptions are what would be replaced.
- **No-effect witnesses:** NRS_484B_283_1c carries 20 witness scenarios and NRS_484B_307_9a_o2 carries 2. In each pair, the `_complied` scenario is expected `violated` and the `_broken` scenario is expected `compliant`.
- **Movement duties:** Every "only" confinement (4a, 7a, 9a) and the turn prohibition (5a) is judged with `drv.motion.heading_change_since_entry` at the exit from the intersection.
- **No new proposals:** No parameters or concepts are proposed, and no literals are used.
