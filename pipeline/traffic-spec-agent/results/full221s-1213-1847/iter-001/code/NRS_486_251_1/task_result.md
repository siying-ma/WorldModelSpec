# NRS_486_251_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 8 names, composes nothing`).

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No changes after it.

## The rule
- Class (m1): `ru_aggregate s "DEF-NRS-486-041::motorcycle" ∨ ru_aggregate s "DEF-NRS-486-038::moped"`.
- Applicability:
  - m2 is `¬ drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - m3 is `∃ highway h. rel_occupies s h`.
  - m4/m5/m6 are `env_darkness ∨ env_visibility < Units.feet 1000`.
  - These three parts are joined by `and`.
- Obligation (m7): `(sig_headlamp s low_beam ∨ sig_headlamp s high_beam) ∧ sig_position_lamp s`.
- The declarations (laws, binders, operationalizations, residues, etc.) are left as the skeleton set them. I added no narrowings: the record's own narrowings on m2 and m7 cover the choices.

## Witnesses
The scene is one highway rectangle and a motorcycle riding east at 12 m/s, observed 3 times 1 s apart.
- forbid: night, headlamp off, tail lamp lit. Expected violated.
- permit: night, low beam on, tail lamp lit. Expected compliant.
- idle: day, visibility 5000 m, lamps off. Expected not applicable.
- blind: night, tail lamp lit, `sig.headlamp` masked. Expected unknown.
- branch_1: day with fog (visibility 100 m, under 1,000 ft), lamps off. Expected violated. This exercises the visibility leaf.
- branch_2: night, low beam on, position lamps off. Expected violated. This exercises the position-lamp leaf.
- branch_3: night, standing still (speed 0), lamps off. Expected not applicable. This exercises the at-rest leaf.
- branch_4: night, riding at y = 50, outside the highway. Expected not applicable. This exercises the occupancy leaf.

## Choices left open
None beyond the record's. I tested `high_beam` together with `low_beam` as one enumeration leaf.

## Why I finished
The gate returned OK on the first run, and I have no doubt left open about how the record maps the spans.
