Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): (none).
It holds at an observation exactly when:
(
  the measured `rel_bearing` of `a`, `b`, 'x' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")] is more than 0 metre
  AND
  the absolute value of the measured `rel_bearing` of `a`, `b`, 'y' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")] is at most (1/2 ratio times (the measured `kin_extent` of `a`, 'width' [the body's size along its axes about the reference point: a trace writes the half-length, half-width and half-height; a formula reads the full length, width and height, twice each] plus the measured `kin_extent` of `b`, 'width' [the body's size along its axes about the reference point: a trace writes the half-length, half-width and half-height; a formula reads the full length, width and height, twice each]))
)