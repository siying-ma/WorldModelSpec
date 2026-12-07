# LVMC_11_52_130_A15 — task result

**Final verdict: OK** (20 witnesses, 32 names, composes nothing; the gate notes "reported, not
judged: 9 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. `DECLARATION_MISMATCH` (uncounted, files were still the skeletons): purposes and the
   `requiredBy:halt` rule-set operator were missing. I then wrote the whole rule and witnesses.
2. `CHECK_FAIL` — `units: compares m^2 with m`: `S·C > 0` compared an area with `0 m`. Changed the
   zero to `0 m · 0 m`.
3. `OK`.

## How the rule is written
- Class of s: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle` (s1, s3).
- Obligation (s2): `¬(drv.motion.at_rest s ∨ drv.motion.standing s)`.
- Applicability: (i) obstruction ∨ (ii) pedestrian hazard ∨ (iii) visual obstruction, conjoined
  with the negated exceptions s4, s5 (`requiredBy .halt "s"`) and s6. This follows the record's
  `applicability` text, which puts the three standards there. The idle narrative also needs them
  there: idle is not_applicable.
- (iii) line of sight: `S·C > 0`, `S·C < C·C`, `(2·(S×C))² ≤ width(s)²·(C·C)`, using bearings from
  m in m's frame. This compares without dividing, as the record says.
- s6 is written as `((stop ∨ red signal ∨ active rail) ∧ near mark) ∨ (active rail ∧ near railway
  crossing)`. The railway device's clause appears twice because only that device's halting place
  also includes the railway crossing. No read-once form of that condition exists.
- `rel.surface_gap` is read without a component (the distance), as the record states it.
- I declared no narrowings of my own.

## Witnesses
There are the 9 planned witnesses plus `branch_4`…`branch_14`:
- One for each s6 path: police; stop sign + stop line; red signal + crosswalk; stop sign +
  intersection; rail lights + stop line; rail gate + stop line; rail lights + crossing; rail gate +
  crossing.
- `branch_12`: a flagger, for s5 through a set member.
- `branch_13`: a sidewalk hazard.
- `branch_14`: a pedestrian standing in the roadway, on no crosswalk.

Every witness has `setMembers := [flaggerHalt]`, a small rule requiring a halt where a flagger
directs a stop over a travel region the vehicle occupies. Without it, `requiredBy` would be unknown
in every witness.

## Open point
With the run's library as the set, 9 witnesses are undecided. The gate reports this but does not
judge it. In practice the s5 exception (`requiredBy halt`) may leave the verdict unknown wherever
the rule would otherwise be violated. This is recorded in `node_report.json`.

## Why I finished
The gate returned OK on run 3 of 6.
