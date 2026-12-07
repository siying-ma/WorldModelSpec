# NRS_484B_307_9b — task result

**Final verdict: OK** (14 witnesses, 24 names, composes nothing).

## Gate runs
1. `DECLARATION_MISMATCH` on the untouched skeletons (not counted): no `permits` case, and `permission` was false. Fixed by adding `permission := true` and the case `proceed_on_unchanging_red_arrow`.
2. `BUILD_FAIL`: I used strings for region and device ids, but `RegionId` and `DeviceId` are `Nat`. Renumbered them.
3. `DECLARATION_MISMATCH`: "narrowing on b4 (permission), a span this node does not carry". Removed the narrowing (the u-turn reading below) and recorded it as a doubt in `node_report.json`.
4. `WITNESS_FAIL`: the lint requires every structure to have a boundary when occupancy is observed, and the highways had none. Gave w1 and w2 polygons.
5. `OK`.

## How the rule is written
- **Class (b2):** the five admitted aggregates and `ru_trimobile`, joined by "or".
- **Applicability:** there is some travel region c and intersection x such that:
  - c enters x (`st_lane_enters`);
  - **position:** s is on c, or has been in x (or is leaving it) at every observation since it was last on c (`since`);
  - **waited (b1, b6–b8):** at some earlier observation s was halted at its stopping place under the red-with-arrow, and green indications rose at least the literal 2 times. Those indications are on heads governing a carrier c2 that enters x and lies on a way (`st.highway`, `st_on_way`) that c does not lie on. The rises are counted from the start of the latest run of "halted under the red-with-arrow", and the red-with-arrow has held at every observation since. "Red-with-arrow" means a head governing c shows `circular_red`, a green arrow (left, right or u_turn), and not `circular_green`;
  - **no prohibition (b10):** at the observation s leaves x, no regulatory sign governing c or x whose conditions hold for s is coded `no_right_turn` when the heading change is at most −`p.turn_heading_min`, or `no_left_turn` when it is at least +`p.turn_heading_min`;
  - **yields (b12–b17, with b13's operationalization):** every other road user that is in conflict with s is yielded to. A conflict is either:
    - a pedestrian in a crosswalk marking the entrance of a carrier into x, within the pedestrian horizon and clearance; or
    - a member of traffic occupying x, within the vehicle horizon and clearance.

    Yielding means s is at rest or decelerating at least `p.conflict_response_deceleration`.
- **Obligation:** `.tt`; `permission := true`.
- **Case `proceed_on_unchanging_red_arrow`** (`permits`, `when := .tt`, because the applicability already holds the whole situation). `shown` is the b4 act, with the same selection of c and x:
  - s is not at rest; and
  - s either enters x, or leaves x straight (|Δ| below `p.turn_heading_min`) or turned beyond it to the side opposite the arrow its head shows.
- Residue b9: the node's, unchanged.

## Choices the node left open
- **Opposite of a u-turn arrow:** taken as a right turn. The gate does not accept a narrowing on b4, so this is reported in `node_report.json`.
- **Which cycles count (b7):** any green indication (circular green or any green arrow) of a cross-way head rising counts as one cycle.
- **"Has been at rest since that indication's onset" (case text):** I read this as the wait counted from when s halted under the indication, not as a requirement that s was already halted when the red began.

## Witnesses
| Witness | Scenario | Expected |
|---|---|---|
| permit | the planned compliant passage | compliant |
| idle | a car whose class list is empty | not applicable |
| blind | as permit, with `dev.traffic_signal` masked | unknown |
| branch_1 | inside x | compliant |
| branch_2 | at the observation of leaving x | compliant |
| branch_3 | right turn under a left arrow, `no_right_turn` sign governing c | not applicable |
| branch_4 | mirrored: left turn under a right arrow, `no_left_turn` sign governing x | not applicable |
| branch_5 | right arrow, halted after the wait | compliant |
| branch_6 | u-turn arrow | compliant |
| branch_7 | pedestrian conflict, s at rest | compliant |
| branch_8 | pedestrian conflict, s moving without braking | not applicable |
| branch_9 | car conflict in x, s not braking | not applicable |
| branch_10 | car conflict in x, s braking | compliant |
| branch_11 | right turn with no sign | compliant |

The idle car carries no class, because `motor_vehicle` is unresolved under `DEF-NRS-484A-135::motorcycle`. A car labelled `motor_vehicle` would make the class unknown rather than false.

## Why I finished
The gate returned OK. Two doubts remain, both in `node_report.json`:
- **b4:** the u-turn arrow reading.
- **b10:** the turn is read only at the observation of leaving x, so the case holds at entry even on a passage that ends in a prohibited turn.
