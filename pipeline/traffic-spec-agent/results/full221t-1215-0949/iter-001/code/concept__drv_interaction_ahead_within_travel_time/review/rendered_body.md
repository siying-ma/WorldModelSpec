Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): `horizon` in s.
It holds at an observation exactly when:
(
  the measured `rel_bearing` of `a`, `b`, 'x' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")] is more than 0 metre
  AND
  the measured `rel_bearing` of `a`, `b`, 'x' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")] is at most (the measured `kin_speed` of `a` [magnitude of velocity] times `horizon` (a parameter the caller sets))
)