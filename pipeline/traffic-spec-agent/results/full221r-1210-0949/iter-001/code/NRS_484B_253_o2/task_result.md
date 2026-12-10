# NRS_484B_253_o2 — task result

**Final verdict: OK** (10 witnesses, 17 names, composes NRS_484B_413_2). 4 of 6 counted gate runs used.

## Gate runs

Before the first counted run I ran the gate three times by mistake on the untouched skeletons. The harness did not count those: CHECK_FAIL, the composition was not yet written.

1. **WITNESS_FAIL**: trace lint. A turning body kept the same heading vector between scenes while its yaw rate was 12 deg/s. Fix: the heading turns slightly further left at every scene of a turn (`neAt j`).
2. **VACUOUS**: four groups of leaves were never exercised:
   - the lanes-first guard of s, t and the oncoming vehicle (`occ u l`, `st_lane_enters l x`);
   - the obligation's copy of k1 (`clearOfOncoming`);
   - the obligation's heading-change leaf.

   Fix: new witnesses `branch_4` to `branch_6`, and `branch_3` rebuilt on a map with an unlaned approach:
   - approach through one-way roadway segments without lanes, each beside a lane that leaves x;
   - several turners, where only the one that yielded may be no conflict for s;
   - a vehicle standing in x.
3. **VACUOUS**: four leaves remained (the standing-vehicle branch of k1 in the obligation). In `branch_6`, s was itself on a collision course when t2 began its turn, so t2 failed k1 on two counts. Fix: s waits at rest short of x until t2 has started, then pulls in.
4. **OK.**

## How the node is written
- **Class / k5:** `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- **k6:** s occupies an approach carrier `cs` (an `st.travel_region` entering x), lanes first:
  - `cs` is a lane (`existsRegion lane` with `same`), or s occupies no lane that enters x.
  - The obligation covers every such `cs` and every x.
- **j1, k4:** t is a vehicle other than s, occupies x and is not at rest. It is turning: yaw rate above `p.yaw_rate_resolution`, or heading change since entry at least `p.turn_heading_min`.
- **j5:** t's carrier `ct` is the one it occupied at its latest entry into x.
- **Opposition:** dot product of the two `st.lane_direction` vectors below minus `p.oncoming_heading_tolerance`.
- **k1:** read at the start of t's present movement in x: its last observation at rest in x, or its entry into x if it has not halted since. At that observation there was no oncoming vehicle w that was all of:
  - approaching through a carrier opposed to `ct`, occupied now or at w's latest entry;
  - within x, or (j7) its body's distance to x below its speed × `p.yield_critical_gap`;
  - in conflict with t (`prim.closest_approach_within` / `_distance`).
- **k2:** left indicator or left arm signal at some observation from the latest observation at which t occupied `ct`.
- **k3:** `.rule NRS_484B_413_2 [s ↦ t]` complied with from that observation on.
- **k7:** at s's entry into x, no such t is in conflict with s.

## Choices the node left open
- **"since it last occupied its approach carrier" (k2, k3):** read literally, from the *latest* observation at which t occupied `ct`.
- **j3:** carried by k4's turn under way, with no separate conjunct. Its signal atoms are used by k2.
- **Oncoming vehicle in k1:** required to be in the same vehicle aggregate ("any vehicle").

None of these is declared as a narrowing: they are condition spans, which may not be narrowed. They are recorded as doubts in `node_report.json`.

## What the witnesses cover, and what they don't
- **NRS_484B_413_2 is never engaged for t:** t's heading change stays below 45° in every recording, so k3 holds in every witness. No witness has 413_2 engaged and complied with (it would need about 300 ft of recorded path with the signal on).
- **`forbid` narrative:** at t's movement start, s is beyond speed × gap from x, as the narrative says.

## Why I finished
The gate returned OK. The doubts are filed in `node_report.json`.
