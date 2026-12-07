# NRS_484B_283_1d4_o2 — task result

**Final verdict: OK** (31 witnesses; all 10 no_effect pairs checked against their rules).

## Gate runs
1. **WITNESS_FAIL** — the rule, the planned witnesses and branch_4/branch_5 passed. Only the
   no_effect witnesses failed: they were still the permit trace, so none of the composed rules
   applied in them. After this run I gave each no_effect pair its own map and an earlier phase
   in which the composed rule applies, is complied with (`_complied`) or is violated (`_broken`):
   - 287_1a/1b: s waits mid-block at x = -20 while a car passes, or walks on 0.5 s from a
     zero-distance closest approach. 1b adds an overpass region.
   - 287_1c: an eastbound lane between two intersections, each with a flashing-yellow signal
     governing it. Complied crosses on the marked crosswalk; broken first crosses north at x = -10.
   - 287_1d/1e: an intersection containing crosswalk 13. 1d broken walks diagonally inside the
     intersection. 1e broken walks diagonally onto crosswalk 13 while the head shows steady.
   - 290_o1/o2/o3: s is blind. In the complied scenes a car stands 0.5 m short of s's path. o1
     broken has a car on a collision course at 10 m/s. o2 broken has a car creeping at 0.4 m/s.
     o3 broken has a car that was halted and then creeps on with s in front of it.
   - 350_1a/1b: a school-crossing guard directs stop to the roadway. The car stands still, drives
     on, or stands and then moves while s is on the highway.
2. A repeat run on identical files, started by mistake. The harness did not count it.
3. **OK**.
4. **OK** — a confirmation run after a change to the rule's header comment only.

## Choices the node left open
- **"Latest entry was lawful" (s10/s11):** written as `since(¬(enters ∧ ¬lawful), enters ∧ lawful)`.
  This means the same thing as the record, and it holds whether or not `since` counts its starting
  observation. No narrowing.
- **Where the duty runs (s13: on a roadway and in no safety zone):** placed in the applicability,
  as the record's applicability states it.
- **`purposes := [.deviceInstruction]`:** added from the record's `purposes`. The skeleton did not
  have it.
- **Extra witnesses:**
  - `branch_4` (not_applicable): s entered under flashing without a countdown. This exercises the
    countdown leaf.
  - `branch_5` (compliant): s halted under walk, then kept moving once the head turned steady. This
    exercises the steady-state leaf.

## Why I finished
The gate returned OK. I have no doubt about the node's mapping that would call for a node report.
