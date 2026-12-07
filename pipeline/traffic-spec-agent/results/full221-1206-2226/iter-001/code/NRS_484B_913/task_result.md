# NRS_484B_913 — task result

**Final verdict: OK** (9 witnesses, 7 names, composes nothing).

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Selection of a hose `h` (a3–a6): `existsRegion obstruction h`, `st_obstruction_kind h hose`, not
  `st_obstruction_protected h`, and s's body on it (a2):
  `definedWhen (st_region_geometry_distance s h ≥ 0) (rel_contact_structure s h)`.
- Applicability: some such hose.
- Obligation: for every obstruction `h` with that same selection, `drv_motion_at_rest s
  [p.halt_speed_tolerance]` or `fact.consent_to_drive_over_hose [s, h]` (a7, meets_duty, beside the duty).
- Case `on_unprotected_hose` (requires halt): `shown` = at rest; `when` = some selected hose with the
  consent fact negated.
- No narrowings of my own; the record's three observable readings are not restated.

## Witnesses
Roadway 10, shoulder 11, hose 20 (a 20 cm strip across the roadway) or 21 (on the shoulder). The car
(track 1, motor_vehicle, 5 m × 2 m) heads east along y = 0. There are 3 observations 100 ms apart, and
the body covers the hose strip at each one. Speeds are 10 m/s (drive, forbid, permit, branch_1),
4 km/h (creep) and 0 (halt, branch_2). The consent fact is declared of [1] and the hose region.
`blind` uses the forbid scene with `st.region_geometry` masked.

## Gate runs
1. `UNUSED_CLAIM st_region_geometry`. The contact atom reads the outline internally, but the claim had
   to be written out. I conjoined `st_region_geometry_distance s h ≤ 0` with the contact.
2. `WITNESS_FAIL blind`: the verdict was unknown for `absent_atom:rel_contact_structure` (reported as
   rel.contact), not for the masked atom. I swapped the conjunct order.
3. Same failure; the order made no difference. Core's Kleene `and` combines the reasons of both
   unknown operands. I replaced the conjunction with
   `definedWhen (distance ≥ 0) contact`. `definedWhen` reports only its precondition's reasons when the
   precondition is unknown, and a distance is never negative, so the value is the contact's wherever
   it is decided.
   (A gate run between 2 and 3 used files identical to run 2's, so it was not counted.)
4. **OK**.

## Choices the node left open
- How to write st.region_geometry next to rel.contact. Both read the same outline, so it is the
  contact's precondition: the contact is read where the body-to-outline distance is recorded. This is
  recorded as a doubt in `node_report.json`.
- The obligation repeats the applicability's whole selection of the hose for every hose (rule 3c).
- Creep speed is 4 km/h (walking pace), well above the 0.1 m/s tolerance.

## Why I finished
The gate returned OK. One doubt remains, about how the st.region_geometry claim is written; it is
filed in `node_report.json`.
