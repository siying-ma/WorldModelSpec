Arguments: `s` (a track).
Parameters (bounds the caller sets): `speed_tolerance` in m/s.
It holds at an observation exactly when:
(
  the measured `kin_speed` of `s` [magnitude of velocity] is at most `speed_tolerance` (a parameter the caller sets)
  AND
  it is not the case that (`sig_door_open` holds of `s` [a door open; **side** ∈ {traffic, curb}])
)