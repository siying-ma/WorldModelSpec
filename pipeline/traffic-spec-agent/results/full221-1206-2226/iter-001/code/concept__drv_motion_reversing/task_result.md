# drv.motion.reversing — task result

**Final verdict: OK** (gate run 1 of 6: "3 witnesses, 2 names, reads 2 atom(s)").

## Gate runs
1. OK — first run, on the body and witnesses described below; nothing changed after it.

## Body
`(vx·hx + vy·hy) < −speed_tolerance`, where `v` is `kin_velocity u` and `h` is `kin_heading u`.
Each is read by its `"x"`/`"y"` component, and Core normalises the heading. So the body holds
when the velocity component along the heading is negative and its magnitude exceeds
speed_tolerance. It fails when the component is zero, positive or within the tolerance. If
either atom is unobserved, the result is unknown.

## Choices the record left open
- None needed a narrowing. The contract fixes both the dot-product reading ("component … along
  its heading") and the strict comparison ("exceeds"), so `narrowings` is empty.

## Witnesses
- One instance, with speed_tolerance = 0.1 m/s.
- One car (track 1) at the origin, heading east, observed 3 times at 1 s intervals.
- **holds:** velocity 1.5 m/s west, giving compliant.
- **fails:** velocity 3 m/s east, giving violated.
- **blind:** velocity 1.5 m/s west, but `kin.velocity` is masked, giving unknown.

## Why I finished
The gate returned OK on the first run.
