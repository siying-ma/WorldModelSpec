# LVMC_11_52_130_A14 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 16 witnesses, 27 names, composes nothing. The gate also said: "reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members". This is information only. With the run's library in place of the witnesses' own member rule, `requiredBy halt s` does not decide on 6 witnesses. The verdict was not affected. Nothing was changed after this run.

## How the rule is written
- **Class (s3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s` (s1) ∧ s8 ∧ ¬s4 ∧ ¬s5 ∧ ¬s6.
  - **s8:** s overlaps a `bicycle_lane_or_path` region and a `roadway` region (`rel_occupies`).
  - **s4:** some road user b, not s (`same`), in the traffic aggregate, with `drv_interaction_in_path_ahead s b` and `rel_surface_gap s b ≤ p.queue_standstill_gap`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** either of two cases:
    - a police officer's stop direction (`human_direction`, role `police_officer`, indication `stop`) governs a `travel_region` that s occupies; or
    - on some travel region c that s occupies: `(A ∨ R) ∧ (M ∨ (R ∧ X))`, where
      - **A** is a stop sign governing c, or a traffic signal governing c that shows circular_red, red_arrow (any of the four directions) or flashing_red;
      - **R** is a railway signal or gate governing c, with lights flashing or gate lowering or down;
      - **M** is s's body (`st_region_geometry_distance`) within `p.stop_point_tolerance` of a stop line or crosswalk with `st_entrance_of` c, or of an intersection that c enters (`st_lane_enters`);
      - **X** is s's body within `p.stop_point_tolerance` of a railway crossing.

      By absorption this equals (A∧M) ∨ (R∧M) ∨ (R∧X), which is the record's reading.
- **Obligation (s2):** `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both with `p.halt_speed_tolerance`.
- **Purposes:** `[.standingOrParking]`.

## Choices the node left open
- **Where `ru.subject` goes:** I put it in the applicability, since the class lists only the vehicle aggregate.
- **How s6 is written:** I used the factoring above, which states the same thing as the record's reading.
- **Narrowings:** none.

## Witnesses
- **The seven planned witnesses**, plus:
  - `branch_2`: at rest with a door open, so stopped but not standing → violated. This exercises `at_rest`.
  - `branch_3`: a car directly in s's path ahead, 1.5 m away → n/a (s4).
  - `branch_4`: an emergency vehicle with its siren on, with the member rule requiring a halt → n/a (s5).
  - `branch_5`: a police officer directing stop → n/a.
  - `branch_6`: a stop sign and a stop line → n/a.
  - `branch_7`: a red signal and a crosswalk → n/a.
  - `branch_8`: a stop sign, with the bicycle lane recorded as entering an intersection → n/a.
  - `branch_9`: railway lights flashing → n/a.
  - `branch_10`: railway gate down, lights dark → n/a.
- **Member rule:** every witness includes one small rule in `setMembers`: halt for an emergency vehicle sounding its siren, with a case requiring a halt. This makes `requiredBy` decided. It holds only in `branch_4`.

## Why I finished
The gate returned `OK` on the first run. I have no doubt left open about the node's mapping.
