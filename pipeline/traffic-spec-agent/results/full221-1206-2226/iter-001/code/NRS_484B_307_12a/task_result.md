# NRS_484B_307_12a — task result

**Final verdict: OK** (7 witnesses, 11 names, composes nothing)

## Gate runs
1. Skeleton, unchanged (not counted): DECLARATION_MISMATCH — `cases` empty and `permission` false.
2. After writing the rule and the witnesses: **OK**.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s1, s2).
- Applicability (t1, c1, c2, c3): there is a highway `h` and a lane `L` such that `rel_occupies s L`
  and `st_on_way L h`, and there is a `lane_control_signal` device `g` with
  `dev_lane_control_signal_state g green_down_arrow`, `dev_governs g L`, and the head lies ahead of
  `s` along its heading: `(dev_position g − kin_position s) · kin_heading s > 0`.
- Obligation: `tt`, `permission := true`.
- Case `drive_in_green_arrow_lane` (permits): `shown` writes out the whole lane selection again
  (rule 3c), so it refers to the same lane. `when := .tt`, because the case's situation is the
  applicability.

## Choices the node left open
- **"Ahead":** I wrote it as a strictly positive dot product, as the c2 justification states.
- **Case `shown`:** it is the same formula as the applicability. p1 maps "may drive in" to
  occupying a lane over which the green arrow is shown.
- I declared no narrowings.

## Witnesses
`permit` (compliant), `idle` (red_x, not applicable), `blind` (`dev.governs` masked, and governance
unobserved in the scene, unknown). I also added these, each not applicable:
- `branch_1`: the green head is behind the vehicle.
- `branch_2`: the vehicle is under a red_x head, and the green head governs the adjacent lane.
- `branch_3`: the lane lies on no highway.
- `branch_4`: the road user is a bicycle.

## Why I finished
The gate returned OK. One doubt about p1 is left open and is recorded in `node_report.json`.
