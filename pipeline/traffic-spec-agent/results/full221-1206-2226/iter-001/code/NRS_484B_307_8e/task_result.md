# NRS_484B_307_8e — task result

**Final verdict: OK** (6 witnesses, 11 names, composes nothing)

## Gate runs
1. Skeleton, unchanged (not counted): `DECLARATION_MISMATCH` — `purposes [] ≠ ['device_instruction']`. Added `purposes := [.deviceInstruction]` to the rule.
2. Rule and witnesses written: **OK**.

## How the rule is written
- **Class (e2):** `ru_aggregate s "DEF-NRS-484A-285::traffic" ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (e1, e3, e8):** `asm.within_city_limits` ∧ ∃ intersection x, ∃ travel_region c, ∃ traffic_signal h:
  `st_lane_enters c x ∧ dev_governs h c ∧ since (redAlone h ∧ ¬occ s x) (occ s c ∧ redAlone h)`.
- **Obligation (e4–e8):** for every (x, c, h) with the same selection, it is not the case that there is a highway h2 with
  `st_on_way x h2 ∧ ¬st_on_way c h2`, a travel region r with `st_on_way r h2 ∧ drv_position_enters_region s r ∧ ¬∃ traffic_signal g (dev_governs g r ∧ shows g circular_red)`,
  and the subject was off every highway region at an observation after its last occupancy of c under the red alone, with the red alone held since, s out of x and off c:
  `since stillRed (offWay ∧ since stillRed (occ s c ∧ redAlone h))`, where `stillRed = redAlone h ∧ ¬occ s x ∧ ¬occ s c`.

## Choices the node left open
- **"Red alone" (e1):** `shows h circular_red` and none of circular_green, circular_yellow, flashing_red, flashing_yellow, or any green, yellow, red or flashing-yellow arrow (all 4 directions). `dark` and `unknown` are not counted as a second displayed state. This is recorded as a doubt in `node_report.json`.
- **"Since it last occupied c" (e8):** I carried `¬occ s c` through both `since` chains in the obligation, so the off-way observation has to come after the last occupancy of c.
- **e7:** The record says "no head governing r, nor any carrier of h2 entering x that r is, displays circular_red". I wrote this as: no traffic signal head that governs r shows circular_red. This is also recorded as a doubt.
- I declared no narrowings. All the choices above stay within the record's own wording.

## Witnesses
- **Geometry:** two highways crossing at the intersection x. The approach lane c (northbound, enters x) is governed by hC. Lane E of H2, east of x, is governed by hE. The lot at the south-east corner lies outside both highways.
- **forbid / purpose_on:** s waits on c under hC red alone, crosses the lot, and enters E (hE green) → violated.
- **permit:** s waits on c the whole time → compliant.
- **idle:** hC is green and s drives straight through → not applicable.
- **blind:** the forbid trace with `rel.occupies` masked → unknown.
- **purpose_off:** the forbid scenes with no devices → not applicable.

## Why I finished
The gate returned OK on the first counted run. I left the remaining doubts in `node_report.json` for review.
