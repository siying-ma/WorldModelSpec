# NRS_484B_330_1 — task result

**Final verdict: OK** (15 witnesses, composes nothing), after 2 of 6 gate runs.

## Gate runs
1. `WITNESS_FAIL` — branch_2/3/4 (turn indications) were rejected by the trace lint. They set a
   non-zero yaw rate while keeping the heading fixed. Fix: the subject now drives straight with
   yaw rate 0 until 6 s. Over the last second its heading turns 5° (unit heading
   (0.99619, ±0.08716), lateral offset ±0.22 m), and its yaw rate at 7 s is ±5 deg/s.
2. `OK`.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (a3–a5): there is some `travel_region` `r` that meets all of these:
  - `s` occupies `r`.
  - A `human_direction` device with role `flagger` governs `r`.
  - `r` is also governed by either:
    - a `temporary_traffic_control` device, or
    - a `zone_sign` of kind `temporary_traffic_control` that is not an end sign.
- Obligation (a2): the record's whole selection of `r` is written again (rule 3c). For every
  flagger device `d` that governs `r`, the indication held over `p.immediate_stop_window` is read
  with `holdsFor .time` on (`d` governs `r` ∧ role flagger ∧ indication). What each indication
  requires:

  | Indication | Requirement |
  |---|---|
  | stop | `drv_motion_at_rest s [p.halt_speed_tolerance]` |
  | slow | `kin_accel_longitudinal ≤ p.deceleration_resolution` |
  | turn(left) or turn(u_turn) | yaw rate ≥ −`p.yaw_rate_resolution` |
  | turn(right) | yaw rate ≤ `p.yaw_rate_resolution` |
  | turn(straight) | \|yaw rate\| ≤ `p.yaw_rate_resolution` |
  | proceed | no constraint |

- Case `flagger_directs_stop` (`requires .halt`):
  - `when` is the selection of `r` with a flagger's stop held over the window.
  - `shown` is `drv_motion_at_rest`.

## Choices the node left open
- **Window content:** the window requires the device's governance of `r` and its flagger role to
  hold at every observation along with the indication. This follows the case's wording "has
  governed a travel region … at every observation of the window".
- **Narrowings:** none of my own. Every reading used is the record's.

## Witnesses
- **Scene:** one eastbound lane, 8 observations at 1 s intervals. Every witness speaks about the
  instants 5–7 s, the window being 4.5 s.
- **Planned witnesses:** all seven, as the node gives them (forbid, permit, idle, blind,
  stop_halt/drive/creep).
- **Extra branch witnesses I added:**

  | Witness | Situation | Expected |
  |---|---|---|
  | branch_1 | slow, and `s` accelerates | violated |
  | branch_2 | turn(left), and `s` turns right | violated |
  | branch_3 | turn(right), and `s` turns left | violated |
  | branch_4 | turn(straight), and `s` turns | violated |
  | branch_5 | area marked only by a TTC zone sign | violated |
  | branch_6 | flagger present, but no marked area | not_applicable |
  | branch_7 | proceed indication | compliant |
  | branch_8 | only a TTC end sign | not_applicable |

## Why I finished
The gate returned `OK`. I have no doubt left open about the node's mapping, so I wrote no
`node_report.json`.
