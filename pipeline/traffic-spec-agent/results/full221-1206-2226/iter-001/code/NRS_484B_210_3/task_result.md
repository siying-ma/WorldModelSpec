# NRS_484B_210_3: result

**Final verdict: OK** (9 witnesses, 9 names, composes nothing)

## Gate runs
1. **CHECK_FAIL**: `applicability: measure rel_bearing: component`. I had written the bearing as
   `.cmp (.measure "rel_bearing" [s, v, "lateral"]) .gt 0`, but the measured form only accepts `x`/`y`
   components. I changed it to the Boolean atom `.atom "rel_bearing" [s, v, "left"] []`, which reads as
   "lateral component of v from s positive" (`rel_bearing_left`, `Core/Language/Semantics.lean`).
2. The same files went through the gate again by mistake. The gate did not count this run because the
   files were identical; the verdict was again CHECK_FAIL.
3. **OK** after the change in run 1.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (v2): `existsUser v`: v is in the vehicle aggregate, `¬ drv_motion_at_rest v`
  (p.halt_speed_tolerance), `drv_interaction_passes_alongside s v` (p.following_heading_tolerance,
  p.halt_speed_tolerance), and `rel_bearing s v "left"`.
- Obligation (v3): `¬ (A ∨ B)`.
  - A: some `shoulder` region r with `rel_occupies s r` and `¬ st_shoulder_paved r`.
  - B: some `highway` region h with `rel_occupies s h`, while s occupies no `roadway` region and no
    `shoulder` region recorded paved.
  - Every region quantifier is tied to `s` through `rel_occupies`.

## Choices the node left open
- No narrowings were needed: the record fixes every span. I did not add `¬ same s v`; the subject
  cannot pass itself, because `passes_alongside(s, s)` is false.

## Witnesses
The scene is a highway with two eastbound and two westbound lanes, a southern shoulder whose paved
attribute varies by witness, and an unpaved northern shoulder. The subject runs at 8 m/s and the
other vehicle at 5 m/s. The bodies are abreast at all three instants, one second apart.
- `forbid`: the subject is on the unpaved southern shoulder and passes a car in the right lane → violated.
- `permit`: the subject in the right lane passes a car in the left lane → compliant.
- `idle`: the subject is alone in the right lane → not_applicable.
- `blind`: same as `forbid`, but the shoulder's paved attribute is not recorded and `st.shoulder` is masked → unknown.
- `branch_1`: no shoulder is recorded; the subject is on the highway but off the roadway → violated (limb B).
- `branch_2`: the shoulder is recorded paved → compliant (the paved term in both limbs).
- `branch_3`: the other vehicle is at rest → not_applicable (`at_rest` leaf).
- `branch_4`: the subject passes on the left using an unpaved left shoulder → not_applicable (bearing leaf).
- `branch_5`: the vehicle passed is a bicycle → not_applicable (aggregate leaf on v).

## Why I finished
The gate returned OK and there is no open doubt about the node's mapping.
