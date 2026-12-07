# drv.interaction.passes_oncoming — task result

**Final verdict: OK** (3 witnesses, 2 names, reads 2 atoms)

## Gate runs
1. `OK` — first run, with the body and the witnesses below. No changes after it.

## Body
`.and (.cmp (.measure "rel_longitudinal_overlap" [a, b]) .gt (.lit 0 .metre))
      (.atom "rel_oncoming" [a, b] [.param "heading_tolerance"])`

- "above zero" is written `gt` against a zero literal in metres.
- "headings are opposed" is `rel_oncoming` with the formal `heading_tolerance` as its cosine tolerance.
- The two are joined by a three-valued `and`: false where either is false, unknown where one is unknown and the other is not false.

## Choices the record left open
None. No narrowings were declared.

## Witnesses
- Instance: `heading_tolerance` = 9/10 (`Units.ratio 9 10`).
- Cars have half-extent 2.5 × 1 × 0.75 m and a speed of 5 m/s. There are three observations, 100 ms apart. The lanes are 4 m wide, with their centres at y = −2 and y = 2.
- `holds`: car 1 heads east and car 2 heads west. Their centres are 3, 2 and 1 m apart along x, so the overlap is 2, 3 and 4 m. The headings are exactly opposed, and the cars are closing. Result: compliant.
- `fails`: both cars head east, with car 2 1 m ahead. The overlap is 4 m, but the headings are aligned. Result: violated.
- `blind`: the same scenes as `holds`, with `rel.longitudinal_overlap` and `kin.extent` masked. Result: unknown.
- No relation is supplied in any scene: Core computes both atoms from the kinematics.

## Note for the plan agent (not a gate defect)
`rel.oncoming` means "opposed **and closing**", both in its atom contract and in Core's computation (`Vocab/Atoms.lean`, `rel_oncoming`). Once the two centres have passed each other along `a`'s heading, the distance between the cars grows. From then on the atom is false, so this concept is false for the second half of a pass even while the bodies are still abreast. The concept's contract says only "headings are opposed". The `holds` witness keeps car 2's centre ahead of car 1's at every instant so that it stays inside the closing phase. If the callers (NRS 484B.203(1)) need the whole pass, the record would need a reading of opposed headings that does not require closing.

## Why I finished
The gate returned `OK` on the first run.
