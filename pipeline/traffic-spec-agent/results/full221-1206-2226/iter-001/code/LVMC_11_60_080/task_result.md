# LVMC_11_60_080 — task result

**Final verdict: OK** (18 witnesses, 21 names, composes nothing)

## Gate runs
1. `BUILD_FAIL`: the witness passed the numeral `0` as a `Q` speed, and `Q` has no numeral instance for it. Fixed by passing speeds as integers through `Units.metresPerSecond`.
2. `DECLARATION_MISMATCH`: `purposes [] ≠ ['standing_or_parking']`. Fixed by adding `purposes := [.standingOrParking]`, which is the node's declared purpose; the skeleton had left it out.
3. `OK`. After this run I changed only the rule's header comment, to record how each span is written.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability:
  - not `DEF-NRS-484A-020::authorized_emergency_vehicle` (u1);
  - not `ru_taxicab` (u13);
  - there is a `curb_zone` r of kind `taxicab_stand` that `s` occupies (u5/u6).
- Obligation: for every curb zone r with that same selection, s is not at rest, or one of these holds:
  - (a) another road user is in s's path ahead, with the gap between them ≤ `p.queue_standstill_gap`;
  - (b) a travel region s occupies is governed by one of:
    - a police officer directing stop;
    - a red signal (circular_red, flashing_red, or red_arrow in any direction);
    - a stop sign;
    - a railway signal with lights flashing, or a railway gate that is down;
  - (c) all of the following:
    - s has a door open;
    - the time since s's halt on r began is ≤ `p.door_open_passenger_time` (written with `sinceRise`);
    - no taxicab that is off r has s in its path ahead within `p.taxistand_approach_reach`.

## Choices left open
- "A red_arrow" is written as all four `red_arrow(dir)` spellings.
- "A door open" is `sig_door_open s` with no side given.
- I declared no narrowings.
- I added branch_6–branch_12 so that every leaf is exercised:
  - one witness each for the officer, the red signal and the stop sign;
  - two railway witnesses: lights flashing, and gate down;
  - a taxicab beyond the reach (compliant);
  - a taxicab on the stand itself (compliant).

## Doubt (also in node_report.json)
- u10: `sinceRise` counts from the first observation when the halt was already under way at the start of the recording. A halt that began before the recording therefore reads shorter than it was.

## Why I finished
The gate returned OK on run 3, using 3 of the 6 runs.
