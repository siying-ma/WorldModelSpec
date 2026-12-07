# drv.motion.heading_change_since_entry — task result

## Final verdict: OK

(`3 witnesses, 3 names, reads 3 atom(s)`)

## Body

```lean
def entersR : Formula := .derived "drv_position_enters_region" [aU, aR] []
def body : Term := .headingSince "u" pStep entersR
```

The heading change of `u` integrated from its yaw rate (`kin.yaw_rate`, read by Core's
`headingSince`) since the latest rise of the claimed concept `drv.position.enters_region u r`, with
the formal parameter `step` as the sampling bound. Core's `headingSince` already gives what the
contract asks for: zero at the onset, not ended when ψ turns false, undefined before any onset, and
unknown on hidden onsets, gaps longer than `step` or missing yaw rates.

## Gate runs

1. **WITNESS_FAIL**: the `holds` and `blind` traces were not ones the adapter can produce. The yaw
   rate at a scene turns the heading over the interval before that scene, but my headings did not
   follow the 30 deg/s yaw rates. **Change:** I rebuilt the turn so the headings match the rates:
   45 deg/s at t = 2000 (heading north-east, with equal components so it is exactly 45°) and at
   t = 3000 (heading north), and 0 deg/s at every other scene.
2. **OK**.

## Witnesses

- Intersection 100: x ∈ [0, 20], y ∈ [-10, 10]. Bicycle 1 is observed seven times, 1 s apart.
- Instance values: step = 1000 ms, bounds = [80, 100] deg.
- **holds:** the bicycle enters at t = 1000, turns left by 90°, and leaves the intersection after
  t = 4000. The value over the window [4000, 6000] is 90, inside the bounds. Because the window
  falls after the bicycle has left, this also shows that leaving does not end the value.
- **fails:** the bicycle rides straight through. The value over [4000, 6000] is 0, outside the
  bounds.
- **blind:** the `holds` passage with `kin.yaw_rate` masked. The result is unknown over
  [4000, 6000].

## Choices the record left open

None needing a narrowing. The contract's words map directly onto `Term.headingSince`, using the
claimed concept as ψ and `step` as the step bound. All figures in the witnesses (geometry, rates,
step value, bounds) are the witness's own.

## Why I finished

The gate returned OK on the second run, so the record needed no change.
