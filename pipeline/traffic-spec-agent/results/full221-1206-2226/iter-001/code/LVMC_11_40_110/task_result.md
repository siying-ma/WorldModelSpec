# LVMC_11_40_110 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 8 witnesses, 6 names, composes nothing. Nothing changed after it.

(One earlier shell call that was not the gate command was refused by the hook before it ran. It was not a gate run.)

## How the rule is written
- **Class of `s` (s1):** the disjunction of `ru_aggregate s` over the three admitted ids (bicycle, electric bicycle, electric scooter).
- **Applicability:**
  - "riding" is the record's observable reading: `not drv_motion_at_rest s p.halt_speed_tolerance`.
  - s2: some `roadway` region with `rel_occupies s r`.
  - s4 (lifts_duty): written negated, as no `bicycle_lane_or_path` region with `rel_occupies s b`.
- **Obligation (s3):** a `count` aggregate over road users `p` that are in the subject's rank. A road user is in the rank if it is the subject (`same p s`), or if it is not the subject and also:
  - belongs to one of the three aggregates,
  - is not at rest, and
  - satisfies `drv_interaction_abreast s p p.following_heading_tolerance p.abreast_lateral_gap`.

  The duty holds where that count is `≤` the text's literal 2, which is the same as "one plus the others' count does not exceed two". Where a relation is unobserved, the count is a range, and the verdict is unknown only if that range crosses 2.

## Choices the node left open
- **The count:** I counted the rank with the subject included and compared it with `le 2`, so the only literal is the text's "two". The alternative was "others ≥ 2", which would need an undeclared literal 1.
- **How the literal is written:** `.lit (Q.ofInt 2) .count`. `Units` has no count constructor.
- **Narrowings:** none of my own. The rank-from-the-subject reading and both observable readings are the record's.

## Witnesses
- All riders are 1.8 × 0.6 m, travel at 5 m/s heading east, and ride 1 m apart centre to centre. That gives a lateral gap of 0.4 m against the 1.0 m bound.
- **forbid:** three bicycles on the roadway, subject in the middle → violated.
- **permit:** two bicycles on the roadway → compliant.
- **idle:** three e-scooters on a sidewalk beside a roadway they do not touch → not applicable.
- **blind:** the forbid geometry with overlap, extent and surface gap masked. The occupancy record is stated so that applicability stays decided → unknown.
- **branch_1:** three bicycles inside a bicycle path within the roadway → not applicable.
- **branch_2:** one bicycle alone → compliant.
- **branch_3 and branch_4** (added): three abreast riders made up of e-bikes and an e-scooter, and three e-scooters → both violated. These exercise the electric bicycle and electric scooter aggregate leaves.

## Why I finished
The gate returned OK on the first run, and I have no open doubt about the mapping.
