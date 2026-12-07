Arguments: `u` (a track).
Parameters (bounds the caller sets): `window` in s, `reversal_heading_min` in deg.
It holds at an observation exactly when:
(
  the absolute value of the primitive `prim_heading_change` of `u` with `window` (a parameter the caller sets) [the signed heading change (degrees, left positive) of a road user over the window behind the observation, integrated from `kin.yaw_rate`, the window cut at the first observation (no rotation before the trace is assumed); unknown where the window is sampled too sparsely or a yaw rate is missing] is at least `reversal_heading_min` (a parameter the caller sets)
  AND
  the absolute value of the primitive `prim_heading_change` of `u` with `window` (a parameter the caller sets) [the signed heading change (degrees, left positive) of a road user over the window behind the observation, integrated from `kin.yaw_rate`, the window cut at the first observation (no rotation before the trace is assumed); unknown where the window is sampled too sparsely or a yaw rate is missing] is at most (360 degree minus `reversal_heading_min` (a parameter the caller sets))
)