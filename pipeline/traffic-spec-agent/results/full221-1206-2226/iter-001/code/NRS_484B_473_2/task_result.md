# NRS_484B_473_2 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 7 witnesses, 8 names, composes nothing. Note printed by the gate: "reported, not judged:
   3 witness(es) not decided with the run's library as the rule-set members" (informational; the
   witnesses are judged against their own `setMembers`).

## Rule as written
- Class (s2): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- s1/s8 (headlamps displayed, used in place of cowl/parking lamps): `sig_headlamp s low_beam ∨ sig_headlamp s high_beam`.
- s3: `lawful (purpose standingOrParking) "s"` (the record's rule_set).
- s4: `drv_motion_standing s [p.halt_speed_tolerance] ∨ holdsFor time p.commercial_loading_dwell_time s (drv_motion_at_rest s [p.halt_speed_tolerance])`.
- s5: `env_darkness`.
- s6: `existsRegion highway h (rel_occupies s h)`.
- s7 (obligation): `sig_headlamp s low_beam`.

## Choices left open
None beyond the record; no narrowing declared.

## Witnesses
forbid (violated), permit (compliant), idle (n/a, daylight), blind (unknown, sig.headlamp masked),
branch_1 (n/a, driving at 15 m/s), branch_2 (n/a, headlamps off), plus my own branch_3 (violated:
at rest with the curb door open for 1300 s on high beam, judged over the last 50 s — exercises the
dwell-time limb of "parked"). Every witness has a single `setMembers` rule: a no-parking curb-zone
rule (purpose standing_or_parking) that never applies because no curb zone is built, so `lawful` is true.

## Why I finished
The gate returned OK on the first run.
