# LVMC_11_52_060 — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['standing_or_parking']`. The skeleton did not include the node's purpose, so I added `purposes := [.standingOrParking]`.
2. `OK`.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is a `highway` region `h` and `rel_occupies s h`.
- Obligation: `¬(at_rest(s, p.halt_speed_tolerance) ∧ (B lane ∨ B roadway))`. Here `B k` means: there is a region `c` of kind `k`, `s` occupies `c`, and for every `road_edge` `e`, projection > `Units.feet 15`.
- Projection = `st_region_geometry_distance(s,e) + length(s)·|d×h| + width(s)·|d·h|`.
  - `d` is the normalised `st_lane_direction` of `c` (x, y).
  - `h` is the normalised `kin_heading` of `s` (x, y).
  - `kin_extent` is read as full length and full width.

## Choices the node left open
- **Lanes and roadways:** each carrier kind has its own quantifier: "lane or roadway" became two existentials joined by `or`.
- **"For such a carrier c":** I wrote this as an existential over the occupied carriers. A violation needs some carrier for which every road edge is beyond fifteen feet.
- **Narrowings:** none of my own. The record's narrowings cover the reading.

## Witnesses
| Witness | Scene | Verdict |
|---|---|---|
| `forbid` / `purpose_standing_or_parking_halt` | 10 m combination, at rest, heading north, rear on the curb line; projection 10 m | violated |
| `permit` | Car parallel to the curb, 0.25 m off, 1.9 m wide; projection 2.15 m | compliant |
| `idle` | Car 40 m off the highway | not applicable |
| `blind` | Car at heading (0.6, 0.8), 1 m from the curb, lane direction masked | unknown |
| `branch_1` | Car driving at 10 m/s, 8 m from the curb | compliant |
| `branch_2` (added) | Same combination on a roadway with a direction and no lanes, to exercise the roadway branch | violated |
| `purpose_standing_or_parking_move` | Same combination moving north at 0.5 m/s | compliant |

## Doubts
Recorded in `node_report.json`:
- **No road edge in the scene:** the "every road edge" quantifier is then vacuously true, so a resting vehicle would read as violated.
- **Mixed carrier directions:** if one carrier gives compliance and another's direction is unobserved, the existential reads unknown. The record says unknown only "where … every such direction is unobserved".

## Why I finished
The gate returned OK.
