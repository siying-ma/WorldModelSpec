# NRS_484B_300_1 — task result

**Final verdict: OK** (gate run 4 of 6; 54 witnesses; composes NRS_484B_307_8c, 8d, 9b, 12a; all 20
no_effect entries checked against the library rules).

## Gate runs
1. **BUILD_FAIL**: Nat/Int coercion errors in three pose generators in the witness file (`5 * k` with
   `k : Nat`). Fixed with `Int.ofNat k`.
2. **WITNESS_FAIL**: the four heading-change no_effect entries (4a_o1, 5a_o1, 7a_o1, 9a_o1) were
   undecided on their witnesses. Those library rules integrate yaw rate with the reviewed step
   `p.heading_since_step_carla_scene_graph`, and my 0.5 s sampling is coarser than that bound. I
   resampled those eight traces at 50 ms (`interp`, `dtFine`) and set the right turn's yaw rate so it
   integrates to −90°. In the same edit I added `branch_4`…`branch_10`, one per further device kind
   of span t4, so that each kind's guard leaf decides a witness.
3. **WITNESS_FAIL**: TraceLint (exact, no tolerance) rejected the 50 ms traces. A sample kept the
   previous heading while carrying a non-zero yaw rate. I changed `interp` to interpolate headings
   too, and the first sample of each segment now carries the previous key's rate.
4. **OK**.

## The rule
- Class of `s`: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: three parts.
  - Span t6, as a `lifts_duty` exception (negated): no `human_direction` device with role
    `police_officer` governs a `travel_region` that `s` occupies.
  - Span t2, as exceptions: `.not (.ruleCase …)` for 8c `turn_on_red`, 8d `proceed_after_two_cycles`
    and 9b `proceed_after_two_cycles`, each mapping s ↦ s.
- Obligation:
  - Guard (span t4): a device governs a travel region `s` occupies. There is one existential for each
    of the nine claimed device kinds (traffic_signal, lane_control_signal, stop_sign, yield_sign,
    regulatory_sign, speed_limit_sign, zone_sign, railway_signal_or_gate,
    temporary_traffic_control).
  - Duty under the guard: `lawful (purpose deviceInstruction) "s"` (span t5) and
    `.rule "NRS_484B_307_12a" [(s, s)]` (span t2, compliance).
  - Where no such device governs, the duty is met.

## Choices the node left open
- **Police direction (t6):** I read it as the device's presence with role `police_officer`. The
  record names no indication, so I did not test one.
- **Exception scope (t6):** the governed region is any `travel_region`, so an officer governing the
  intersection counts too. The `idle` witness relies on this while the subject is inside the
  intersection.
- **Narrowings:** none declared.
- **Witness set members:** the `lawful` read ranges over small device-instruction rules written in
  the witness file (`allMembers`). They stand in for the 307 instruction rules and for one rule per
  further device kind (prefixed `W_`). Every figure in them belongs to the witness, not the rule.

## Things the gate reported but did not judge
- "reported, not judged: 35 witness(es) not decided with the run's library as the rule-set members".
- "real-library check not finished: 26 witness(es)".

## Coverage gaps (the gate did not flag them)
- No witness exercises the 8d or 9b exception leaves, because the plan names no scene for them.
  Building one blind would take a motorcycle held through more than two cross-street green cycles.
- The `.rule NRS_484B_307_12a` conjunct can never be false, since 12a is a permission.
- Both points are recorded as doubts in `node_report.json`.

## Why I finished
The gate returned OK with the node written as its record maps it. The doubts that remain are about
the record, not something I can fix in the files, so they are reported in `node_report.json`.
