# LVMC_11_32_040 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 10 witnesses, 10 names, composes nothing. Nothing changed afterwards.

## How the rule is written
- **Class (e2):** `ru_aggregate s "DEF-NRS-484A-285::traffic" ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (e1):** some `lane_control_signal` device `d` governs (`dev_governs`) a `lane` `l` that lies on (`st_on_way`) a `highway` `h`, with `rel_occupies s h`.
- **Obligation (e5 + e4):** for every lane `l` and every `lane_control_signal` head `d`: if `l` lies on some highway and `d` shows `red_x` and governs `l`, then `¬ drv_position_enters_region s l` and `¬ (rel_occupies s l ∧ ¬ drv_motion_at_rest s p.halt_speed_tolerance)`.
- **Case `travel_green_lane` (e3, permits):** `shown` = `s` overlaps a lane governed by a head showing `green_down_arrow`; `when` = that, plus `s` overlapping no lane governed by a head showing `red_x`.
- **Purpose:** `deviceInstruction`.

## Choices the node left open
- **Anchoring the applicability.** The record's applicability ("some lane control signal head governs a lane that lies on a highway") says nothing that ties the head, lane or highway to the subject. The gate needs each quantified variable anchored, and the only anchoring atom the node claims is `rel.occupies`. So I tied the highway to the subject with `rel_occupies s h`, meaning the street or highway carrying the signals is the one the vehicle is on. This changes no instant at which the duty can be broken, because entering or being in a lane of that highway means overlapping the highway. It only makes instants where the vehicle is off the highway `not_applicable` instead of `compliant`. I declared no narrowing for it, since e1 is a trigger span. I recorded it as a doubt in `node_report.json`.
- **"lying on a highway" in the obligation:** written as `existsRegion highway h (st_on_way l h)` in the antecedent.
- **The permitted act** is shown as overlapping the green-governed lane. e3 claims no `drv.motion.at_rest`, so the act does not read motion.

## Witnesses
Two lanes, A and B, on one highway. Head 10 governs A and head 11 governs B. In every witness the vehicle drives at 10 m/s, except in branch_1, where it stands at 0 m/s.
- `forbid` / `purpose_device_instruction_on` (violated): the vehicle changes lanes from A (green) into B (red).
- `purpose_device_instruction_off` (n/a): the same scenes with no devices.
- `permit` (compliant): the vehicle stays in A.
- `idle` (n/a): no heads.
- `blind` (unknown): the vehicle is in B under red, with `dev.governs` masked.
- `branch_1` (compliant): the vehicle is disabled and at rest in B while B's head turns from green to red.
- `branch_2` (violated): the forbid lane change with speed unobserved, so the entry alone decides.
- `branch_3` (violated): the vehicle drives in B under red from the start without entering it, so the travel alone decides.
- `branch_4` (n/a): the vehicle is off the highway.

## Why I finished
The gate returned `OK` on the first run. One doubt remains about the applicability's anchoring tie, and it is reported in `node_report.json`.
