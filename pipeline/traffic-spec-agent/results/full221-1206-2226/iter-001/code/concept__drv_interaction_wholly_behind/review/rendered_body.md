Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): (none).
It holds at an observation exactly when:
(
  `rel_bearing` holds of `b`, `a`, 'behind' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")]
  AND
  the measured `rel_longitudinal_overlap` of `b`, `a` [the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies] is less than 0 metre
)