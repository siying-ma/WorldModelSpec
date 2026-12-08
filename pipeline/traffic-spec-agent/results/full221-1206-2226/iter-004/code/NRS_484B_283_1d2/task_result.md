# NRS_484B_283_1d2 — task result

**Final verdict: OK** (gate run 2 of 6 counted; plus one uncounted run on unchanged files)

## The rule

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: `∃ pedestrian_signal h, ∃ crosswalk c:` `dev_governs_crossing h c` ∧
  `rises (state h dont_walk_steady)` ∧
  `since (steady h) (since (F h) (F h ∧ rel_occupies s c))`, where
  `F h = state h dont_walk_flashing ∧ dev_pedestrian_signal_countdown h`.
  Because of `rises`, the outer `since` can only be anchored at the observation before. So the rule
  applies exactly where h has just turned steady after showing the flashing countdown, and s overlapped c
  at some observation of that flashing-with-countdown run.
- Obligation: `¬ ∃ roadway r, rel_occupies s r` at that observation.
- `purposes := [.deviceInstruction]`, as the node declares it. Everything else is unchanged from the skeleton.

## Gate runs

1. **WITNESS_FAIL** (counted). The rule and the 7 main witnesses (forbid, permit, idle, blind,
   branch_1, and both purpose witnesses) passed. All 20 `no_effect` witnesses failed: they were still
   copies of `permit`, and the composed rules neither applied and complied nor were broken in them.
   - **Change:** I built a real episode for each one. An earlier part makes the composed rule apply and
     comply, or be broken. The same countdown crossing on c follows in every episode:
     - 287_1a/1b: a mid-block crossing at x = -6, with s halting while a car passes, or walking on into
       a car's collision course. 1b also has an overpass region.
     - 287_1c: two intersections, each with a flashing-yellow signal, and lanes. In the broken version
       s crosses outside the marked crosswalk.
     - 287_1d: an intersection containing c, with lanes entering it. s either crosses on c or walks
       diagonally off any crosswalk.
     - 287_1e: a diagonal crossing w whose head g shows walk. In the broken version s walks a diagonal
       path into c while h shows dont_walk_steady, before the walk phase.
     - 290_o1/o2/o3: s is also of the white-cane class. In the complied versions the car waits at rest.
       In the broken versions it is on a collision course, or drives on with s 0.6 m ahead, or moves
       off with s 0.2 m ahead.
     - 350_1a/1b: a school crossing guard governs the roadway. The car stays at rest, or moves against
       the stop, or moves on after the proceed signal while s is on the highway.
2. (uncounted: I re-ran it by mistake on unchanged files) same result as run 1.
3. **OK** (counted).

After the OK I changed only the comment block in the rule header, which records how each span is written.

## Choices the node left open

- "At the observation before": written as `rises steady ∧ since steady (…)` and not as a separate
  "previous" operator, since the language has none. This is exactly the record's applicability; it is
  not a narrowing.
- I declared no narrowing of my own. The reading of s10 is the record's own narrowing and is not
  restated.
- Witness parameters: the reading table for this node is empty. I don't know the values of the
  composed rules' parameters (halt tolerance, conflict horizon, clearance, encounter reach, immediate
  stop window), so their scenes use wide margins: speed exactly 0 for "at rest", a closest approach
  of 0 m at 2/3 to 1 s, gaps of 0.2 to 0.6 m, diagonal walking at about 46°, and a 6-observation wait
  before the stop window is judged.

## Why I finished

The gate returned OK on the rule and all 27 witnesses. I have no open doubt about the node's mapping,
so I wrote no `node_report.json`.
