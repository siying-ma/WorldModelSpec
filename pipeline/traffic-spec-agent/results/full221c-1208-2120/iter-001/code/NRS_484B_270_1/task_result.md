# NRS_484B_270_1 — task result

## Final verdict

`CHECK_FAIL`. The node is wrong: its rule set on f5 (`lawful`, scope `every`, who `b`) cannot be written in this library.

## Gate runs

1. **CHECK_FAIL** (counted). The full rule was written; the witness file was still the skeleton.
   ```
   NRS_484B_270_1: a rule-set operator a rule of whose set reads a declared intention names `b`, not the subject `s`
   ```
2. **CHECK_FAIL** twice more on the same files. I started these by mistake, and the harness did not count them because the files had not changed. The message was the same.

Counted runs used: 1 of 6.

## What was written

All in the rule file `library/TrafficSpec/Rules/NRS_484B/NRS_484B_270_1.lean`:

- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- **f6, the rider:** a road user `b` other than `s` (`.not (.same s b)`) that is in the bicycle, electric bicycle or electric scooter aggregate, the three joined by `.or`.
- **f5, "lawfully":** `.lawful .every "b"`, as the record's `rule_sets` entry requires.
- **Applicability:** `.existsUser "b" (rider ∧ lawful)`.
- **Obligation (f3 with the f2 standard):** for every such `b`:
  - `s` and `b` are not in contact (`.not rel_contact s b`), and
  - where `prim_closest_approach_within s b [p.conflict_horizon]` holds and `prim_closest_approach_distance s b [p.conflict_horizon] < p.conflict_clearance`, then either `drv_motion_at_rest s [p.halt_speed_tolerance]` holds or `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- **Narrowings:** none. The record left no choice open.

I did not build the witness scenes. Core refuses the rule before any trace is read, and no witness can change that.

## Why the node is wrong

- **The span:** f5 ("lawfully"), through the rule set `{op: lawful, who: b, scope: every}`.
- **Why it can't be written:** `Rule.check` refuses a rule-set operator that names a road user other than the subject when a rule in its set reads a declared intention. The rule (`Formula.lawful` / `Rule.check` in `Core/Language/RuleEval.lean`) is: "a declared intention read … by a rule-set operator naming another road user a rule of whose set reads one".
  - The `every` scope takes in every rule in the run that is not a surrogate and not a permission (`RuleSet.lawfulMembers`, `inScope .every = true`).
  - Some of those rules read declared intentions.
  - So `.lawful .every "b"` is refused for any `who` other than `s`. Here the rider `b` has to be the one judged lawful, so `who` cannot be `s`.
  - Hard rule 6d gives me no other spelling of the record's operator, and I may not change its scope or who it names.
- **What the plan agent must change:**
  - Give f5 a scope whose rules read no declared intention, either directly or through rules they compose. For example `.subjectClass` (or `.asClass`) on the bicycle, electric bicycle and electric scooter aggregates, one `lawful` per aggregate, joined with that aggregate's class test. Only do this if no rule in those scopes reads an intention.
  - Otherwise, mark "lawfully" as a residue or a gap, because the library cannot state it for a road user other than the subject.
  - The rest of the node (f1, f3, f6, the f2 operationalization) wrote cleanly and needs no change.

## Why I finished

The record's own rule-set operator breaks a Core check that does not depend on my formulas or witnesses. I can't fix it inside these two files without changing the scope or the road user the record names, which would rewrite the blueprint. Per the brief, I'm ending the session and reporting the node as wrong instead of spending more gate runs.
