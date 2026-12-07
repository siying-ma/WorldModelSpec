# NRS_484B_257_2_o2: result

**Final verdict: OK** (18 witnesses, 19 names, composes nothing)

## Gate runs
0. The skeleton was run once by mistake, before I edited anything. The harness did not count this run because the files were still the skeletons. Verdict: UNUSED_CLAIM, as expected.
1. **VACUOUS** (counted run 1). Everything built and all 14 witnesses passed. The leaves flagged were the obligation's copies of these selection leaves:
   - the yield-sign governance;
   - `st_on_way`;
   - the police-officer exception's role, `governs(p,x)`, `lane_enters(cp,x)`, `governs(p,cp)`, `ru_aggregate(w,traffic)`, `governs(p,r)` and `occupies(w,r)`.

   I did not change the rule. I changed and added witnesses so that the applicability holds and the obligation's copy of each of those leaves can turn the selection off:
   - branch_5 is now a yield-sign entry that is *violated*: a pedestrian conflicts with s.
   - branch_11: a flagger, who is not a police officer, directs x.
   - branch_12: an officer directs only an exit lane that enters no intersection, with a car standing in it.
   - branch_13: an officer directs cN, where only a child stands. A child is not a member of the traffic aggregate.
   - branch_14: there are two intersection records over the same square. x2 is part of a through highway (h3). v approaches x2 on h3's free approach, and approaches x on an approach controlled by a yield sign.
2. **OK** (counted run 2).

## How the rule is written (choices the node left open)
- **Entry through a carrier "occupied at the observation before":** the language has no previous-observation operator. At the entry instant I write it as `since(occ s x, ¬occ s x ∧ occ s c)`. Because `enters_region s x` holds at that instant (s did not occupy x at the observation before), this is exactly `occ s c` at the previous observation.

  The whole entry condition is `since(occ s x, enters_region s x ∧ ∃c …)`. This means s has stayed in x since its latest entry, and it carries "within x" as well. For v, "within x having entered from an uncontrolled carrier" uses the same construction, with `¬yield_controlled_carrier(cv)`.
- **Exception a:**
  - "stop_go_signal_operating … of c" is conjoined, negated, to the choice of the entry carrier c, because c is bound there.
  - "… of x" and the police exception are negated in the selection of x.
- **Obligation:** for every intersection x, it repeats the applicability's whole selection of x (rule 3c) and then requires both of these:
  - (i) no vehicle v ≠ s that is not obligated to stop or yield approaches s within `p.yield_critical_gap` to a distance ≤ `p.conflict_clearance`;
  - (ii) no road user o ≠ s approaches s within `p.conflict_horizon` to a distance ≤ `p.conflict_clearance`.
- No narrowings were declared.

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
