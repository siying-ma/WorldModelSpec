# NRS_484D_165_3 — task result

## Final verdict
**VACUOUS** (gate run 1 of 6). I stopped here because the node is wrong. Neither file has a defect I can fix.

## Gate runs
1. **VACUOUS.** Applicability leaves 7–10 are `dev_regulatory_sign_code d lamps_on`, `prim_conditions_hold d s`, `dev_governs d g` and `rel_occupies s g`. These four leaves make up limb (c) of c6/c7 (the `lamps_on` sign).
   I changed nothing after this run, because no change to a witness or to the formula can fix it (explained below).

## What was written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- c3: `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- c4: s occupies a roadway that lies on a highway (`st_on_way`), or s occupies a shoulder that lies on a highway.
- c6/c7: `env_darkness`, or `env_visibility < Units.feet 1000`, or a `lamps_on` regulatory sign. The sign's conditions must hold for s, and it must govern a travel region that s occupies.
- c8: `env_darkness`, or `env_visibility < Units.feet 1000`.
- Applicability: at rest ∧ c4 ∧ c6 ∧ c8.
- Obligation: `sig_position_lamp s`.
- I added no narrowings.
- Witnesses: all seven planned scenes are built. These are the highway, roadway, shoulder and lane geometry; night, day and fog conditions; and a `lamps_on` sign in branch_1.

## Why the node is wrong (spans c6/c7 with c8)
The record's applicability is "one of the times of NRS 484D.100 holds (darkness; or visibility < 1,000 ft; or a lamps_on sign…) **and** darkness holds or visibility < 1,000 ft".

The c8 conjunct is limbs (a) and (b) of the c6 disjunction. So `times ∧ light` is equivalent to `light` in every case, including under three-valued logic:
- Wherever `light` is true, `times` is already true through (a) or (b).
- Wherever `light` is false or unknown, the conjunction is false or unknown, whatever limb (c) says.

As a result, limb (c) can never change a verdict. The atoms it uses are `dev.regulatory_sign`, `dev.governs`, `prim.conditions_hold`, `st.travel_region` and the second `rel.occupies`. The planned `branch_1` (a lamps_on sign in daylight) also shows this: its verdict is not applicable whether limb (c) holds or not.

No witness can exercise these leaves. Writing the rule without them would leave atoms the node claims unused and would drop a limb that is part of the record's c6 mapping. Neither option is mine to take.

## What the plan agent must change
Pick one of these:
- **(a) Map c6/c7 to the darkness and visibility atoms only,** and drop `dev.regulatory_sign`, `dev.governs`, `prim.conditions_hold`, `st.travel_region` and the c6 use of `rel.occupies` from the claims. Record limb (c) of NRS 484D.100 as having no effect here, because c8 independently requires that the light be insufficient.
- **(b) Re-read c6 and c8 so that limb (c) can decide the verdict on its own.** This is only possible if the words allow it: for example, if "and there is insufficient light…" is not read as a separate conjunct that applies to every time. As written, the statute's "and" makes it a separate conjunct, so option (a) is the faithful repair.

If option (a) is chosen, `branch_1` should either be dropped or kept as a not-applicable illustration with no claimed atoms of its own.

## Choices left open
- I wrote the 1,000 ft literal as `.lit (Units.feet 1000) .metre`.
- I wrote "below 1,000 feet" as strict `<`. The words are "insufficient … to reveal … within a distance of 1,000 feet", the same reading as the record's.

## Why I finished
The gate's VACUOUS verdict comes from a logical redundancy in the node's applicability. No witness can make limb (c) decide anything. Removing the limb would contradict the node's claims, so the node must be repaired by planning.
