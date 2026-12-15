# NRS_484B_607_1a — task result

**Final verdict: OK** (9 witnesses, 17 names, composes NRS_484B_600_1a).

## Gate runs
1. Run on the unchanged skeletons (by mistake, before I wrote anything): CHECK_FAIL because no formula read
   `NRS_484B_600_1a`. The harness did not count it against the budget because the files were identical to the skeletons.
2. Run with the rule and the 9 witnesses written: **OK**.

## How the rule is written
- **Class of `s`**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s1 (approach)**: `drv_interaction_ahead_within_travel_time(s, e)` with horizon `p.incident_approach_time`. It is joined with
  a `highway` region `hw` and two `travel_region`s, one occupied by `s` and one by `e`, each lying `st_on_way` on `hw`.
- **s7/s8 (a)**: the authorized-emergency-vehicle aggregate, `drv_motion_at_rest` (`p.halt_speed_tolerance`), and
  `sig_warning_lamp e red flashing front`.
- **s10 (b)**: the tow-car aggregate, at rest, and either an amber flashing lamp or a blue steady lamp.
- **s12 (h)**, which also carries s11 (e): the vehicle aggregate, (at rest, or slower than the flow), and an amber
  flashing lamp.
  - "Slower than the flow" means two things hold together. First, some road user `o` ≠ `e` qualifies: it is in the
    traffic aggregate, has `rel_same_direction(e, o)` (`p.following_heading_tolerance`), and has
    `rel_surface_gap(e, o)` ≤ `p.traffic_flow_reach`. Second, `kin_speed e + p.traffic_flow_speed_shortfall` is less
    than the `median` of `kin_speed` over those same road users.
- **s13 (j)**: the vehicle aggregate and `ru_disabled e`.
- **s3 (lifts_duty)**: in the applicability, negated. Some `human_direction` device `d` with role `police_officer`
  `dev_governs` a `travel_region` that `s` occupies.
- **Applicability**: some `e`, not the same as `s`, that `s` is approaching and that is a traffic incident; and no
  officer is directing.
- **Obligation**: for every `e`, if (`holdsFor .time p.perception_reaction_time s` (approaching incident `e`)), then both of these hold:
  - `rule NRS_484B_600_1a {s↦s}`;
  - `since(approaching incident e, approaching incident e ∧ kin_accel_longitudinal s ≤ −p.deceleration_resolution)`.

  The obligation repeats the applicability's whole selection of `e`. The officer exception, which concerns `s`, stays
  in the applicability only.

## Choices left open by the node
- No narrowings declared. Each element is written as the record maps it.
- The variable names are mine: `e`, `o`, `m`, `hw`, `rs`, `re`, `d`, `rd`. I used `m` for the median's variable so that
  it does not share a name with the `o` of the existence check.

## Witnesses
- The planned witnesses: forbid, permit, idle, blind, branch_1 (slower than flow), branch_2 (officer), branch_3
  (stalled).
- I added two:
  - **branch_4** (violated): a tow car at rest showing only a steady blue lamp, to exercise limb (b).
  - **branch_5** (violated): a utility vehicle at rest with an amber flashing lamp and no flow within reach, to exercise
    the "stopped" leaf of limb (h).
- The permit scene supplies what NRS_484B_600_1a needs to be compliant: sight distance, visibility, darkness, wet road,
  ice and snow, precipitation, curvature, lane width and extent.

## Observation (no defect claimed)
Limb (b)'s "flashing amber" alternative is logically covered by limb (h): every tow car is a vehicle, and "at rest
with an amber flashing lamp" satisfies (h). It is written as the record states it, and the gate accepted it.

## Why I finished
The gate returned OK.
