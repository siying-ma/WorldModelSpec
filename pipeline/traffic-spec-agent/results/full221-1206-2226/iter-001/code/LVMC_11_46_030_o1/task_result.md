# LVMC_11_46_030_o1 — task result

**Final verdict: OK** (14 witnesses, 18 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL`: "purpose device_instruction: the second witness holds a device". `purpose_device_instruction_off` had kept the zone sign. I removed every device from that witness. It is still `not_applicable`, because there is no zone sign and no warning.
2. `OK`.
3. `OK`. I re-ran the gate after editing only comments: the rule header's per-span account and a note on the purpose-off witness.

## Rule as written
- **Class of s (d1, d2):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** there is a travel region k and a crosswalk c where:
  - s occupies k;
  - a zone sign of kind school_crossing that is not an end sign governs k;
  - c and k lie on one highway h;
  - `prim_region_offset_along(s,c,k) ≥ 0`;
  - W(k) holds. W(k) means an active crossing warning signal governs k, or a person directing traffic who governs k shows stop.
- **Obligation:** for every travel region k and crosswalk c, if the whole selection above holds, then `¬(rises inZone ∧ ¬halted)`.
  - `inZone` is `offset ≥ 0 ∧ prim_region_gap_along < 50 ft`, with 50 ft written as `Units.feet 50`.
  - `halted` is `W(k) since (W(k) ∧ drv_motion_at_rest(s, p.halt_speed_tolerance) ∧ offset > 0 ∧ ¬inZone)`.
- `purposes := [.deviceInstruction]`, as the record declares. The skeleton did not have it.
- The node's kind atoms are written as quantifier kinds: `st.crosswalk`, `st.highway`, `st.travel_region`, `dev.zone_sign`, `dev.crossing_warning_signal` and `dev.human_direction`.

## Choices the node left open
- **Where `ru.subject` goes:** I put it in s's class, beside the aggregate, because d1 is a subject span.
- **Narrowings:** none. The record's two observable readings (agency, and status through the zone sign) are its own and are not restated.

## Witnesses
- **Layout:** lane k runs east along y ∈ [0,4], next to a second lane 11, both on highway h. Crosswalk c spans x ∈ [50,54]. s is 4 m long.
- **Zone boundary:** the fifty-foot zone starts at reference point x ≈ 32.76. At x = 30 s is outside it, and at x = 40 inside it.
- **Planned witnesses:**
  - `forbid`: drives from x = 10 to x = 40 at 10 m/s.
  - `permit`: halts at x = 20 and stays there.
  - `idle`: the warning signal is inactive.
  - `blind`: `dev.governs` is masked, and the scene also has governs unobserved.
  - `purpose_on`: the same as `forbid`.
  - `purpose_off`: no devices at all.
- **Branches I added:**
  - `branch_1` (compliant): halts outside the zone, then proceeds.
  - `branch_2` (violated): a guard shows stop.
  - `branch_3` (n/a): a school sign rather than a school_crossing sign.
  - `branch_4` (n/a): the zone sign is an end sign.
  - `branch_5` (violated): the warning lapses after the halt.
  - `branch_6` (n/a): the guard shows proceed.
  - `branch_7` (n/a): the warning signal governs only the other lane.
  - `branch_8` (n/a): the zone sign governs only the other lane.
- **Untested halt conditions:** no witness checks the halt's `offset > 0` and `¬inZone` conditions on their own; each would need a vehicle that reverses. The gate did not ask for them.

## Why I finished
The gate returned OK. I found nothing wrong with the node, so I have no defect to report.
