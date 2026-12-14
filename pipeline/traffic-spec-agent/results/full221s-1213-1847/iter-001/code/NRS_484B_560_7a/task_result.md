# NRS_484B_560_7a — task result

**Final verdict: OK** (8 witnesses, 17 names, composes nothing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No changes after it.

(One stray shell call, the gate command with extra arguments and a pipe, was refused by the hook
before it ran. It was not a gate run.)

## How the rule is written
- **Class (a1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a2, a4, a6):** some region `c` of kind `railway_crossing` with
  `st_railway_crossing_kind c railroad`, and either `rel_occupies s c` now, or
  `since (st_region_geometry_distance s c < Units.feet 15) (drv_position_enters_region s c)`. This
  covers being on the crossing, or having entered it with the body staying within 15 ft of it at
  every observation since. Once the body is 15 ft away, the vehicle has completely crossed and the
  stretch ends.
- **Obligation (a3):** `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` ∨ avoiding a conflict ∨
  following directions.
  - **Conflict:** some other road user `o` (`¬ same o s`) for which
    `prim_closest_approach_within(s,o; p.conflict_horizon)` holds and
    `prim_closest_approach_distance(s,o; p.conflict_horizon) < p.conflict_clearance`.
  - **Directions:** some `travel_region` `r` with `rel_occupies s r` that one of these governs
    (`dev_governs`):
    - a `human_direction` device with role `police_officer` and indication `stop`;
    - a `stop_sign`;
    - a `traffic_signal` that shows `circular_red`, `red_arrow(<any dir>)` or `flashing_red`.

## Choices the node left open
- The record says `red_arrow` with no direction, but the enumeration only accepts a spelling with
  a direction. I wrote it as a disjunction over all four directions (left, right, straight,
  u_turn). That is the record's words in full, not a narrowing, so no narrowing is declared.
- There is no other choice of my own, so `narrowings` is empty.

## Witnesses
| Witness | Expected | Scene |
|---|---|---|
| forbid | violated | Halts on the crossing behind a car standing at rest beyond it. |
| permit | compliant | Crosses without halting and stands with its rear 10 m past the crossing. |
| idle | not applicable | No crossing. |
| blind | unknown | `rel.occupies` masked; stands 1.5 m short of the crossing. |
| branch_1 | compliant | Halt while a cross-street car closes on it (centre distance 1 m within 2 s, then within 1 s); it then completes the crossing. |
| branch_2 | compliant | forbid, with a police officer directing stop governing the occupied lane. |
| branch_3 | compliant | forbid, with a stop sign governing the occupied lane. |
| branch_4 | compliant | forbid, with a circular-red signal governing the occupied lane. |

Branches 2–4 were added so that every direction leaf decides a witness.

## Why I finished
The gate returned OK on the first run. The node's mapping states the span readings directly and I
found no defect in it.
