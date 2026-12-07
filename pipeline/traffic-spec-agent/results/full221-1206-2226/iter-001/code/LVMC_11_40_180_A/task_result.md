# LVMC_11_40_180_A — task result

**Final verdict: OK** (gate run 1 of 6: `OK`, 9 witnesses, 4 names, composes nothing).

## Gate runs
1. `OK` — first submission; nothing changed afterwards.

## The rule
- Class of `s`: `ru_aggregate` disjunction over the three admitted ids (DEF-NRS-484A-025::bicycle,
  DEF-LVMC-11-02-082::electric_bicycle, DEF-LVMC-11-02-083::electric_scooter).
- Applicability (s3, s4): `existsRegion sidewalk w (rel_occupies s w ∧ fact.lies_on_named_street_segment [w])`;
  st.sidewalk is carried by the quantifier kind `sidewalk`.
- Obligation (s1): `drv_motion_at_rest s [p.halt_speed_tolerance]`. The obligation does not refer to the region.
- Case `riding_on_listed_sidewalk` (requires halt): `shown` is the at-rest concept, and `when` is `.tt`
  because the case's situation is the applicability itself.
- s5 is a residue, as in the node.

## Choices the node left open
- None needed a narrowing: `narrowings` is empty.
- I added witnesses `branch_1` (an electric scooter riding on a listed sidewalk → violated) and `branch_2`
  (an electric bicycle riding there → violated). Without them, the electric-scooter and electric-bicycle
  class leaves would not change the verdict of any decided witness.

## Witness geometry
One sidewalk rectangle, 100 m × 3 m. Its map-record fact is declared true or false in every scene. A
subject of 1.8 m × 0.6 m sits on the centre line and is observed three times, 1 s apart. Speeds are
4 m/s, 1 m/s (creep) and 0, against a tolerance of 0.1 m/s. `blind` masks only `kin.speed`.

## Why I finished
The gate returned `OK` on the first run, and I have no open doubts about the node's mapping.
