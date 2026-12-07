Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): `heading_tolerance` in ratio, `lateral_gap` in m.
It holds at an observation exactly when:
(
  the measured `rel_longitudinal_overlap` of `a`, `b` [the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies] is more than 0 metre
  AND
  (
    `rel_same_direction` holds of `a`, `b` at `heading_tolerance` (a parameter the caller sets) [headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1]
    AND
    the measured `rel_surface_gap` of `a`, `b`, 'lateral' [distance between the nearest points of two bodies, each body's footprint read with its own heading and extent: zero when they touch or overlap, never negative; its longitudinal and lateral components are the lengths of the vector between those nearest points along and across the subject's heading, and a read without a component is the distance; a supplied gap with a negative component reads unknown, never as its magnitude, as zero or as contact] is at most `lateral_gap` (a parameter the caller sets)
  )
)