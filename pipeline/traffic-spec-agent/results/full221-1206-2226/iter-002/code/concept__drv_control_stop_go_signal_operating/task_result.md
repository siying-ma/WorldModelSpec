# drv.control.stop_go_signal_operating — task result

**Final verdict: OK** (7 witnesses, 12 names, reads 9 atoms)

## Gate runs
1. Skeleton, unchanged (not counted): `UNUSED_CLAIM` — the body was still `.tt`.
2. After writing the body and the witnesses: `OK`.

## Body
`trafficBranch ∨ pedestrianBranch`:
- **trafficBranch**: some device `d` of kind `traffic_signal` has `dev_traffic_signal d`,
  `dev_traffic_signal_uncovered d` and `¬ dev_inoperative d`, and shows at least one of the 19
  stop-and-go indications (`dev_traffic_signal_shows`: circular_green/yellow/red, and the green,
  yellow, red and flashing-yellow arrows in each of left/right/straight/u_turn). It must also be
  associated with r in one of four ways:
  - `dev_governs d r`;
  - `st_intersection r` and some travel region c (`st_travel_region c`) with `dev_governs d c` and
    `st_lane_enters c r`;
  - some travel region c with `dev_governs d c` and `st_entrance_of r c`;
  - `dev_governs_crossing d r`.
- **pedestrianBranch**: some device `p` of kind `pedestrian_signal` has `dev_pedestrian_signal p`,
  a state of walk, dont_walk_flashing or dont_walk_steady, and `dev_governs_crossing p r`.

Three-valued logic and the quantifiers produce the contract's fail and unknown cases.

## Choices the record left open
- **Carrier quantifier kind:** the record says the carriers are travel regions, so both carrier
  quantifiers range over the kind `travel_region` and read `st_travel_region c` explicitly.
- **No kind test on r in the entrance branch:** the record says `st_entrance_of` already carries
  the kind of r, so that branch does not check it.
- **Pedestrian heads:** they are not required to be uncovered or operative, because the contract
  only asks for them to display walk, dont_walk_flashing or dont_walk_steady.

None of these goes beyond what the contract's words say, so no narrowings are declared.

## Witnesses
The three scenarios follow the record's narratives: `holds` passes through the lane-enters
branch, `fails` covers the flashing-red head, the dark pedestrian head and the green head that
governs only other regions, and `blind` masks `dev.governs` with the head's governance
unobserved.

Four more compliant witnesses each pass through one of the other branches:
- `holds_entrance`: the entrance-mark branch;
- `holds_governs`: `dev_governs d r` directly, with a green_arrow(left) indication;
- `holds_crossing`: a traffic head directing crossing on r;
- `holds_pedestrian`: a pedestrian head showing walk.

## Why I finished
The gate returned `OK` on the second run (the first, uncounted run was on the unchanged
skeleton). The record needed no changes.
