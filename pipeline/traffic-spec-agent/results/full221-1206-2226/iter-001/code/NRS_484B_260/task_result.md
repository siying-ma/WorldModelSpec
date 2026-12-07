# NRS_484B_260 — task result

## Final verdict: OK (9 witnesses, 12 names, composes nothing)

## Gate runs
0. Baseline on the untouched skeletons (not counted): UNUSED_CLAIM, as expected.
1. WITNESS_FAIL — `blind` was unknown for `absent_atom:st_on_way`, not for the masked atom. When the
   entrance kind is masked, every structure is a candidate entrance, and the highway region had
   no recorded `ways`. Fix: the witness's highway region now records `ways := some []` (it lies on no
   other way). The rule did not change.
2. VACUOUS — the `rel_occupies s r` leaf of the `since` ("has occupied r at every observation since
   the entry") had no effect on any witness, in both the applicability and the obligation. Every
   decided instant came at the entry itself. Fix: added `branch_5`. In it, s enters r at rest, then
   pulls further onto r while a vehicle closes on it, so it is violated only at the post-entry
   observation.
3. OK.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is a highway `h` and a roadway `r` with `st_on_way r h`, such that
  `since (rel_occupies s r) (drv_position_enters_region s r ∧ previously(onPrivateEntrance h))`.
  Here `onPrivateEntrance h` = some `driveway_or_alley_entrance` `e` with `rel_occupies s e`, the
  private attribute true, and `st_on_way e h`.
- Obligation: `drv_motion_at_rest s` **or** there is no highway `h` that satisfies both:
  - the applicability's whole selection of `h`, repeated (rule 3c);
  - some `v` ≠ s of the vehicle aggregate that is on a `travel_region` lying on `h`, with
    `prim_closest_approach_within s v gap` and `prim_closest_approach_distance s v gap ≤ clearance`.

## Choices the node left open
- **"At the observation before the entry" (u3).** The language has no previous-observation
  operator. I wrote it exactly as `(A ∧ ¬rises A) ∨ rises(¬A)`. This is valid at every observation
  except the first, and the entry (a rise) is never the first. It is an encoding, not a narrowing,
  so no narrowing is declared. `branch_3` exercises the `rises(¬A)` limb: s is clear of e at its
  entry. `branch_4` exercises the `rises A` limb: s reaches e and r at the same observation, which
  is not applicable under the record's reading.
- **Witness geometry.** Every witness figure is my own: the highway, roadways, two lanes, and a
  private driveway entrance south of the roadway. In `branch_2` and `branch_5`, the approaching
  vehicle's centre path comes within the 2.5 m clearance of a halted or just-moving subject,
  because that is what the parameter's convention denotes. Bodies never overlap at any recorded
  instant.

## Why I finished
The gate returned OK. I left one doubt about the record's reading of u3 in `node_report.json`.
