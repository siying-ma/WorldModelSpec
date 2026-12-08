# NRS_484D_100_1 — task result

**Final verdict: OK** (8 witnesses, 12 names, composes NRS_484D_165_3)

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No changes after it.

(One shell call before the gate was refused by the hook. It ran nothing and was not a gate run.)

## Rule
- Class: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability, made of three parts joined by AND:
  - **b2:** `existsRegion highway h, rel_occupies(s, h)`.
  - **Time (b7/b8/b9/b11):** `env_darkness`, or `env_visibility < Units.feet 1000`, or the lamps_on sign. For the sign there must be some `regulatory_sign` d with `dev_regulatory_sign_code(d, lamps_on)` and `prim_conditions_hold(d, s)`, and d must govern (`dev_governs`) some `travel_region` r that s occupies (`rel_occupies`).
  - **b4:** `not (ruleApplies NRS_484D_165_3 {s ↦ s})`, the composition as an exception.
- Obligation (b5): `sig_headlamp(s)` is low_beam or high_beam, or `sig_position_lamp(s)`.
- Narrowings: none of my own. Residues and abstractions are the skeleton's.

## Witnesses
| Witness | Expected | Scene |
|---|---|---|
| forbid | violated | Night, lamps off |
| permit | compliant | Night, low beam |
| idle | not applicable | Day, clear air, no sign |
| blind | unknown | env.darkness masked |
| branch_1 | violated | Fog: visibility 100 m, below 304.8 m |
| branch_2 | violated | lamps_on sign with no conditions governs the lane s is in |
| branch_3 | not applicable | Night, s at rest on a roadway lying on the highway, so NRS_484D_165_3 applies |
| branch_4 (added) | compliant | Night, only the position lamps lit. It exercises the position-lamp branch of the obligation. |

## Choices the node left open
None of substance. I wrote high_beam and low_beam as separate atom tests that one scene covers.

## Why I finished
The gate returned OK on the first run, and I have no doubt left open.
