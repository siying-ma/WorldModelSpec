# NRS_484B_307_7a_o1 — task result

## Final verdict

No gate run. The session ends with a **node defect** in span `st1` (the operationalization of
"cautiously"). The rule and witness files are left as the harness wrote them, so nobody can take
this rule as accepted.

## Gate runs

None (0 of 6 used). The defect is in the node's claims, not in Lean, and no formula I could write
would both follow the record and use only the names it claims.

## The defect: span `st1`, "is permitted to cautiously enter the intersection"

The record's obligation, part (1), and the operationalization's convention both choose the conflict
thresholds by the class of the other road user `u`:

> "p.pedestrian_crossing_conflict_horizon and p.pedestrian_crossing_conflict_clearance **where u is
> of the pedestrian aggregate**, p.conflict_horizon and p.conflict_clearance otherwise"
>
> convention: "… (the pedestrian horizon and clearance for a pedestrian) …"

The node claims **nothing that says whether `u` is a pedestrian**:

- The `st1` operationalization claims only `drv.position.enters_region`,
  `prim.closest_approach_within`, `prim.closest_approach_distance`, `drv.motion.at_rest` and
  `kin.accel_longitudinal`.
- The only road-user class claims are the subject's two aggregates (span `s1`):
  `ru.aggregate=DEF-NRS-484A-285::traffic` and `ru.aggregate=DEF-NRS-484A-320::vehicle`. No element
  or operationalization claims `ru.pedestrian` or a pedestrian aggregate.
- The claimed aggregates can't stand in for it either. Traffic minus vehicle covers bicycle,
  electric bicycle, electric scooter, rail vehicle and pedestrian, so a condition built from them
  would give a cyclist the pedestrian thresholds. The record says the vehicle thresholds apply
  "otherwise".

The surface has an atom that can carry these words (`ru.pedestrian`, or `ru.aggregate` with a
pedestrian aggregate id), but the node doesn't claim it. Under hard rule 3 I may not use an
unclaimed atom, and I may not declare `no_atom`. I also can't drop the class test: the four
conflict parameters must all be used, and choosing between the two pairs needs it. So the node is
wrong as it stands.

**What the plan agent must change:** in the `st1` operationalization (or an element on `st1`), claim
the atom that decides whether the other road user `u` is a pedestrian. That is either
`ru.pedestrian` or an admitted pedestrian aggregate (`ru.aggregate=<definition id>::pedestrian`),
whichever the representation decisions allow. Then admit that aggregate in the run's reading if it
is the aggregate.

## The rule as I would write it once the claim exists (for the next session)

- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-285::traffic"` **and**
  `ru_aggregate s "DEF-NRS-484A-320::vehicle"`. The applicability says "of the traffic and vehicle
  aggregates", meaning vehicular traffic.
- **Selection at the entry, `Sel(x, c, h, d)`:**
  `.since (¬ enters s x) (enters s x ∧ ¬∃y:intersection. same c y ∧ st_lane_enters c x ∧ (rel_occupies s c ∨ drv_position_leaves_region s c) ∧ dev_governs h c ∧ dev_traffic_signal_shows h "flashing_yellow_arrow(d)")`.
  - The latest entry is the last observation where `enters` held; `since` with `¬enters` finds it.
  - "this observation or the one before" is `occupies s c` now, or `leaves_region s c`. The second
    is occupancy of `c` at the previous observation and not now, written through the claimed
    concept rather than a copy of its body.
  - "other than an intersection" is written with a `same` against an intersection quantifier,
    because `st_intersection` is no Boolean atom name. It comes first in the conjunction, so a
    false value decides before `st_lane_enters` on a non-carrier can be unknown.
- **Applicability:** `∃x:intersection. (enters s x ∨ leaves s x) ∧ ∃c:travel_region. ∃h:traffic_signal. ∨_{d∈{left,right,u_turn}} Sel(x,c,h,d)`.
- **Obligation:** `∀x ∀c ∀h`:
  - **Part (1):** `enters s x ∧ ∨_d Sel → ∀u. (¬same u s ∧ prim_closest_approach_within s u H(u) ∧ prim_closest_approach_distance s u H(u) < C(u)) → (drv_motion_at_rest s [halt tol] ∨ kin_accel_longitudinal s ≤ −p.conflict_response_deceleration)`.
    `H(u)` and `C(u)` are `Term.cond (pedestrian u) ped veh`, and this needs the missing claim.
  - **Part (2):** `leaves s x ∧ Sel(d) → Move(d) ∨ Exc(x,c)`, for each `d`.
    - `Move(d)` compares `drv_motion_heading_change_since_entry s x [p.heading_since_step_carla_scene_graph]`
      with ±`p.turn_heading_min` / `p.u_turn_heading_min`. "Straight" is `|Δ| < p.turn_heading_min`.
    - `Exc` is `.since (¬enters s x) (enters s x ∧ ∃h2. dev_governs h2 c ∧ shows h2 circular_green|circular_yellow|flashing_yellow)`,
      or, for each `d2`, `.since (… ∃h2. dev_governs h2 c ∧ shows h2 green_arrow|yellow_arrow|flashing_yellow_arrow(d2)) ∧ Move(d2)`.
      Red indications grant nothing, per `asm.no_red_permission_beside_flashing_yellow_arrow`.
- **Choice left open:** where the assumption is read (`.asm`) if the gate requires a declared
  assumption to be read. The natural place is beside `Exc`, as the licence that red indications add
  no permitted movement.

## Why I finished

The record's standard for `st1` chooses its conflict thresholds by a pedestrian class the node
doesn't claim. Writing it faithfully needs an unclaimed atom. Writing it without that atom changes
the reading for every non-vehicle, non-pedestrian road user, or leaves two declared parameters
unused. By the session's rules that makes the node wrong, so I stopped without spending gate runs
and am reporting it to the plan agent.
