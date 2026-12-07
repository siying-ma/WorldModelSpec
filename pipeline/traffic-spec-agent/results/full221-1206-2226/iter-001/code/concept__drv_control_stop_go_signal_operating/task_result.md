# drv.control.stop_go_signal_operating — task result

## Final verdict

**VACUOUS** (counted gate run 3 of 6). The record is wrong: its three scenarios cannot exercise
four leaves the elements map. Details and the changes the plan needs are below.

## Body as written

```
∃ d ∈ devices(traffic_signal).
    dev_traffic_signal d ∧ dev_traffic_signal_uncovered d ∧ ¬ dev_inoperative d
    ∧ (shows d circular_green ∨ circular_yellow ∨ circular_red
       ∨ shows d {green_arrow, yellow_arrow, red_arrow, flashing_yellow_arrow}(left|right|straight|u_turn))
    ∧ ( dev_governs d r
      ∨ (st_intersection r ∧ ∃ c ∈ regions(travel_region). st_travel_region c ∧ dev_governs d c ∧ st_lane_enters c r)
      ∨ ((st_crosswalk r ∨ st_stop_line r) ∧ ∃ c ∈ regions(travel_region). st_travel_region c ∧ dev_governs d c ∧ st_entrance_of r c)
      ∨ dev_governs_crossing d r )
∨ ∃ p ∈ devices(pedestrian_signal).
    dev_pedestrian_signal_state p ∈ {walk, dont_walk_flashing, dont_walk_steady} ∧ dev_governs_crossing p r
```

No narrowings: the guards on r (intersection; crosswalk or stop line) only restate what the
relation they guard presupposes of r. The `dev.pedestrian_signal` claim is met through the device
quantifier's kind and the head's state attribute. Run 3 confirmed that the gate counts it as used
without a separate `dev_pedestrian_signal p` leaf, which would always be true or unknown on the
quantifier's candidates.

## Gate runs

Several runs were not counted: the first three on the unchanged skeletons (UNUSED_CLAIM, expected),
and one repeat of identical files.

1. **WITNESS_FAIL** — `blind` was unknown also for `absent_atom:st_lane_enters`: the
   intersection r is itself a travel-region candidate c and has no lane record. The narrative does
   not fix r's kind, so I made r in `blind` a region whose lane-entry branch is decided false.
2. **VACUOUS** — `st_crosswalk r`, `st_stop_line r`, `st_entrance_of r c`, `dev_pedestrian_signal p`,
   `dev_pedestrian_signal_state p walk|…`. I removed the redundant `dev_pedestrian_signal p` leaf.
   I rebuilt `blind` with r a crosswalk marking a lane's entrance, plus a dark pedestrian head
   directing crossing on r, to try to make the pedestrian state decide.
3. **VACUOUS** — `st_crosswalk r`, `st_stop_line r`, `st_entrance_of r c`,
   `dev_pedestrian_signal_state p walk` (none of its 3 variants exercised). The `dev_pedestrian_signal`
   claim was accepted without the leaf.

## Why the record is wrong (for the plan agent)

The gate counts a leaf as doing work only where forcing it to a constant changes a witness's
verdict. The record's scenarios cannot do that for these leaves:

- **Element "governs a carrier whose entrance r marks (st.entrance_of)" → atoms `st.crosswalk`,
  `st.stop_line`.** These two can enter the body only as a guard on r. That guard is redundant:
  `st_entrance_of` is already false for a region known to be neither a stop line nor a crosswalk.
  A guard on r can change a verdict only in a compliant witness where r is that kind and this branch
  alone makes the body true. `holds` and `fails` both put r on an intersection; Trace admission does
  not let an intersection list entrances. In `blind`, the masked `dev.governs` leaves the direct
  disjunct `dev_governs d r` unknown, so the branch never decides there. With one compliant witness,
  at most one of the two kinds could ever be exercised.
  **Change:** drop `st.crosswalk` and `st.stop_line` from this element; `st.entrance_of` carries it.
  Once the guards are gone, `fails` already exercises `st_entrance_of`: it has an operating head
  governing a lane that a crosswalk elsewhere marks.
- **Element "a pedestrian signal head … displaying walk, dont_walk_flashing or dont_walk_steady"
  (`dev.pedestrian_signal`'s state).** To exercise it, a witness needs a pedestrian head that
  directs crossing on r and whose state alone decides the verdict.
  - `fails` says no head other than the flashing-red one is associated with r, and r is an
    intersection (a pedestrian head directs crosswalks).
  - `holds` is already made true by the traffic head.
  - `blind` masks `dev.governs`, which also leaves `dev.governs_crossing` unknown, so a pedestrian
    head there cannot decide.

  **Change:** give a scenario a pedestrian head associated with r whose state decides it. For
  example, make `fails`' r a crosswalk with a dark pedestrian head directing crossing on it and a
  flashing-red traffic head governing the lane whose entrance r marks. `holds` would keep r as the
  intersection reached through `st.lane_enters`. Alternatively, mask an atom in `blind` that does
  not also mask `dev.governs_crossing`.

## Witnesses as left

- `holds`: intersection 100 = r, lane 1 entering it, and traffic head 10 (uncovered, operative,
  circular_red) governing lane 1.
- `fails`: head 10 shows flashing_red on lane 1. Elsewhere, associated only with other regions:
  intersection 300; lane 2 entering it; crosswalk 200 marking lane 2; operating head 11 governing
  lane 2 and directing crosswalk 200; pedestrian head 12 showing walk and directing crosswalk 200.
- `blind`: r = crosswalk 100 marking lane 1, which enters intersection 300. Head 10 shows
  circular_green with its governance unobserved; dark pedestrian head 12 directs crossing on 100.
  Its verdict is unknown only through `dev.governs`.

## Why I finished

The remaining VACUOUS leaves come from the record, not from Lean or the scenes. The narratives fix
r as an intersection in `holds` and `fails`, and `blind`'s mask blocks the other branches. The
element's line-kind claims are redundant guards that no set of three witnesses could exercise in
full. The procedure says to stop and report this rather than reinterpret the contract or rewrite
the narratives, so I used 3 of the 6 counted gate runs.
