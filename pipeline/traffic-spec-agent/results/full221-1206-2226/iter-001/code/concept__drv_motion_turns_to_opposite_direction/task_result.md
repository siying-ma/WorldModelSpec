# drv.motion.turns_to_opposite_direction — task result

## Final verdict
**OK** (3 witnesses, 1 name, reads 1 atom).

## Gate runs
1. **OK**: first run, nothing changed after it.

## Body
`|prim_heading_change(u; window)| ≥ reversal_heading_min ∧ |prim_heading_change(u; window)| ≤ 360 deg − reversal_heading_min`.
The 360 is the declared literal (`Units.degrees 360`). Both bounds are inclusive, as the contract says ("at least", "at most").

## Choices the record left open
None. Taking the magnitude as `abs` and making both bounds inclusive is what the contract's words say, so no narrowings are declared.

## Witnesses
- Instance: window = 10 s, reversal_heading_min = 150 deg, so the band is [150, 210] deg.
- Trace: one car, 10 observations 1 s apart. The yaw rate turns the heading 45 deg per second, and the heading vectors turn with it. This satisfies the trace check that compares heading against yaw rate.
- **holds**: the car drives east, then makes a 180 deg left turn from 3 s to 6 s and drives on west. The scenario judges 6000–9000 ms, where the change is 180 deg, inside the band.
- **fails**: a 90 deg left turn, then the car drives on north. The change never exceeds 90 deg, which is below 150 deg.
- **blind**: same as holds, but the yaw rate is missing at 4 s and `kin.yaw_rate` is masked, so the change is unknown.

## Why I finished
The gate returned OK on the first run.
