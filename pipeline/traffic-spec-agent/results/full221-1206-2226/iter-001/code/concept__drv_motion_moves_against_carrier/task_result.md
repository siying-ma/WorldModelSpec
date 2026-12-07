# drv.motion.moves_against_carrier — task result

## Final verdict
**OK** (gate run 1 of 6): 3 witnesses, 3 names, reads 3 atoms.

## Gate runs
1. `OK`. I wrote the body and the witnesses in one pass, and nothing changed after this run.

## Body
```
kin_speed u > speed_tolerance
∧ (vx·dx + vy·dy) < 0
∧ |vx·dx + vy·dy| ≥ alignment_tolerance · kin_speed u
```
- `vx`, `vy` come from `kin_velocity u "x"/"y"`.
- `dx`, `dy` come from `st_lane_direction c "x"/"y"`. Core already reads this as a unit vector (`Geom.unit`), so the body does no normalising.
- The body does not read occupancy, because the record leaves that to the caller.

## Choices the record left open
- **"exceeding" is strict (`gt`).** The contract says "exceeding" and "at rest within speed_tolerance", so a speed equal to the tolerance counts as at rest.
- **The component test has two parts.** The body checks "negative" (`< 0`) and "absolute value at least alignment_tolerance × speed" as two separate comparisons, the way the contract states them. Folding them into one bound, `≤ −a·s`, would also accept a component of exactly zero when alignment_tolerance is 0. The record's words don't allow that, so this follows the words and isn't a narrowing. No narrowings were declared.

## Witnesses
- **Shoulder:** region 100, a rectangle from 0 to 40 m in x and 0 to 3 m in y, with its designated direction east.
- **Pedestrian:** track 1, walking at 1.5 m/s and observed at 0, 1 and 2 s.
- **Instance values:** speed_tolerance 0.1 m/s and alignment_tolerance 0.7.

| Scenario | What happens | Result |
|---|---|---|
| holds | The pedestrian walks west, against the direction. The component is −1.5 m/s. | compliant |
| fails | The pedestrian walks east, with the direction. The component is +1.5 m/s. | violated |
| blind | The same scene as holds, with `st.lane_direction` masked. | unknown |

## Why I finished
The gate returned OK on the first run. The record is consistent: every element maps onto a claimed atom, and every claimed atom is used.
