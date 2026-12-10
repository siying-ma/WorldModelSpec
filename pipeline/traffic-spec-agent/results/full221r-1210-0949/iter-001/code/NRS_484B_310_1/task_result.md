# NRS_484B_310_1 — task result

**Final verdict: OK** (17 witnesses, composes nothing), after 3 gate runs of 6.

## Gate runs
1. `WITNESS_FAIL` — "purpose device_instruction: the second witness holds a device". Core's
   purpose control for `deviceInstruction` wants the `_off` witness to be the same scenes with no
   device. The plan's narrative for it has a circular_green head instead. I rebuilt
   `purpose_device_instruction_off` as the `_on` scenes with the signal head removed. The
   circular_green head is still tested, by `idle`.
2. `VACUOUS` — the lane-first guard (`rel_occupies s l`, `st_lane_enters l x`) in both the
   applicability and the obligation moved no witness. I added `branch_9` (not_applicable): s is on
   a lane under a circular_green head, and beneath it is an approach roadway under a flashing red
   head. I also added `branch_10` (compliant): both heads flash red, and s halts at the crosswalk
   that marks only the lane. Through the roadway, that halt would fail.
3. `OK`.

## How the rule is written
- **Class:** `ru_aggregate` on both admitted aggregates (traffic, vehicle).
- **Applicability:** some intersection x that s enters (`drv_position_enters_region`). At the
  observation before the entry, s occupied a carrier c that enters x (`st_lane_enters`) and that a
  `traffic_signal` head governs (`dev_governs`) while showing `flashing_red`. c is a `lane`, or a
  `travel_region` only where no lane s occupies enters x.
- **The observation before the entry:** written `since (enters s x) (¬occupies s x ∧ ψ)`. Core's
  `since` step (`ψ ∨ (φ ∧ prev)`) makes this read ψ exactly at i−1 when it is read at the entry i.
- **Obligation:** carries the same selection of x and c again (rule 3c). For every carrier taken,
  it runs a three-valued search back from i−1:
  - **Halt:** at rest, on c, not in x, and either:
    - (marked) on no crosswalk marking c, and short of (offset ≥ 0) and within
      p.stop_point_tolerance of a crosswalk or pavement stop line marking c; or
    - (no mark) short of x and within the tolerance of x.
  - **End:** the approach start (on c, short of every governing mark and farther than the
    tolerance from each; with no mark, the same with respect to x), or the previous entry of s
    into x.
  - **Verdict:** `definedWhen (found ∨ ended) found`, where `found = since ¬End Halt` and
    `ended = since ¬Halt End`. A halt found first is compliant, an end reached first is violated,
    and neither is unknown. The start of the recording ends nothing.
- **Purpose:** `purposes := [.deviceInstruction]`, as the node declares.
- **Narrowings:** none.

## Choices the node left open
- **"Short of the mark":** I read it of the mark that the halt is made at, the one within the
  tolerance ("either mark suffices"). Under this reading, a halt past a pavement stop line but
  within the tolerance of the crosswalk and short of it counts.
- **No redundant leaves in the approach start:** I did not write "overlapping none" separately,
  because being farther than the tolerance from a mark already implies not overlapping it.
- **Extra witnesses:** `branch_4` to `branch_10` exercise the alternatives:
  - `branch_4`: a halt just past the stop line.
  - `branch_5`: a roadway approach carrier.
  - `branch_6`: the search ending at a previous entry.
  - `branch_7`: a halt too far upstream.
  - `branch_8`: no mark, driving through.
  - `branch_9` and `branch_10`: the lane-first guard.

## Why I finished
The gate returned OK. I recorded the doubts I could not settle in `node_report.json`:
- the `_off` purpose witness differs from the plan's narrative;
- the reading of "short of the mark";
- the history-boundary witness's approach start lies inside the recording, as the plan's
  narrative says.
