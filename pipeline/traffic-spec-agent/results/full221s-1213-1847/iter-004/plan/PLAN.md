# Plan — iteration 4

## NRS_484B_300_1 (NRS-484B-300-1, returned)

**Decision.** I kept the record coded in iteration 3 and changed only how it handles `NRS_484B_307_12a`. Iteration 3 marked 12a as a `cumulative` no_effect entry. The gate cannot check that: 12a is a permission (case `drive_in_green_arrow_lane`), so it is never violated. That means no trace can serve as the `no_effect_20_broken` witness. A `disjoint` entry would be false, because the green arrow lane and this node's duty hold together.

The iteration-4 repair tried a gap on t2. The validator returned it, because every node of a law t2 names must be disposed of by a composition or a no_effect entry.

In this plan, 12a is instead composed on t2 `as: compliance` (map `s→s`). A green down arrow is the instruction that a lane control signal gives. Complying with it is part of obeying the instructions of the devices, and it never relieves another device's instruction. Since a permission is never violated, this conjunct adds no way to violate the rule. It still keeps 12a in the dependency set.

I did not compose it as an exception reading its case. That would lift the whole duty wherever s drives under a green arrow, including against a red signal ahead, which the words do not give.

**Other changes.**
- The old witnesses `no_effect_20_*` are removed. The 12b entry is now 20th in the list, so its witnesses are renamed `no_effect_20_complied` and `no_effect_20_broken`.
- Two scenarios cover the green arrow:
  - `branch_2`: s runs a red signal from a green-arrow lane. Expected verdict: violated.
  - `branch_3`: s drives under a green arrow and nothing else instructs it. Expected verdict: compliant.

Every other mapping, composition, no_effect entry, rule-set operator and narrowing is unchanged from iteration 3, because the returned reason concerns none of them.

**Reversal signal.** This decision would be reversed in either of two cases:
- the gate rejects a compliance composition of a permission;
- the operator rules that 12a "otherwise provides" a lifting of the duty. One example would be a reversible lane whose arrow overrides a static lane designation.

In either case, 12a would be composed `as: exception` with `reads: "case"`, together with a narrowing that confines the exception to instructions about using that lane.

## For the operator

- NRS-484B-307-11 is named in the reference but has no node in the library, so no composition or no_effect entry disposes of it. It is the same as in earlier iterations, which the validator accepted.
- The reference "except as otherwise provided in" names a permission node (12a) that provides nothing otherwise. The schema offers no disposition that fits this exactly. I composed it `as: compliance`, which is neutral in effect. A `no_effect` reason for a permission that relieves nothing (for example `permits_nothing_otherwise`) would represent this more directly.
