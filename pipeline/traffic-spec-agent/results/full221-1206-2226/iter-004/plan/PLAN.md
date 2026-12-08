# Plan, iteration 4: returned laws NRS-484B-257-2 and NRS-484D-100-1

Both laws came back for one reason only. The records they compose were revised: `NRS_484B_257_1_o1` and `NRS_484D_165_3`. I re-read each revised record and adjusted my record only where the revision touches it. The accepted node `NRS_484B_257_2_o2` is not re-emitted and stays as accepted. `aggregates.jsonl` is empty because neither law defines its own aggregate.

## NRS_484B_257_2_o1

**What I decided:** one node for the duty "shall stop in obedience to a stop sign or yield in compliance with a yield sign". Its segmentation, elements, applicability and the exception (`lifts_duty`) are the same as in iteration 1.

**What changed, and why:** the revised `NRS_484B_257_1_o1` now applies at every entry through a carrier controlled by a stop or yield sign. It no longer requires a through highway. The old record assumed it applied only at a through highway, so it restated the stop-sign halt (the place, the act and the history bound) in its own obligation. That would now copy the composed rule's formula, which rule 5 forbids. The obligation therefore now has two parts:

- **(i) Stop-sign halt:** compliance with `NRS_484B_257_1_o1`, through the composition on span `d` (`as: compliance`). This carries the halt in the manner subsection 1 prescribes.
- **(ii) Yield-sign yield:** this node's own duty. At an intersection that is not part of a through highway, `NRS_484B_257_1_o1` owes no yield-sign halt, because its yield is only toward through-highway vehicles. So the yield is read here as before:
  - it is owed only where a vehicle within the intersection, or on an approach no stop or yield sign controls, is in conflict with the subject at its entry;
  - where owed, the subject must halt at the place subsection 1 orders (stop line, then crosswalk, then the entrance end);
  - the history bound is the approach convention.

**Disposal of `NRS_484B_257_1_o2`:** the revision also shows that this rule's applicability does not exclude non-through intersections, so the iteration-1 `no_effect` reason "disjoint" was wrong. It is now `cumulative`: its later yield to through-highway vehicles stands beside this duty and relieves it nowhere. The `no_effect_1_complied` and `no_effect_1_broken` witnesses replace `_target` and `_node`.

**Defining spans:** the referring span is `d` ("in compliance with the manner prescribed in subsection 1"). The defining words are those of NRS-484B-257-1. They are carried by composition for the stop-sign case and by this node's place reading for the yield-sign case.

**Reversal signal:** a revision of `NRS_484B_257_1_o1` that again limits it to through highways would restore the restated halt. A case it declares for the yield-sign halt would replace part (ii).

## NRS_484D_100_1

**What I decided:** the record of iteration 1 is unchanged except for the wording of the applicability. The revised `NRS_484D_165_3` still applies to a vehicle at rest on a roadway or shoulder of a highway, in darkness or with visibility below 1,000 feet. Its own lamp requirement governs there, so it is still composed as the parked-vehicle exception (`reads: "rule"`). Nothing else in the revision touches this node.

**Reversal signal:** a revision of `NRS_484D_165_3` that declares the parked-vehicle situation as a case. The composition would then read that case instead.

## For the operator

- The reference "exceptions with respect to parked vehicles as stated in chapters 484A to 484E" names chapters, not a bracketed law. Only `NRS_484D_165_3` provides otherwise for the duty to display lamps, so it is the only node composed. Other parked-vehicle lamp provisions (for example `NRS_484D_165_4`, dimming headlamps on a parked vehicle) add duties and relieve none.
- `NRS_484B_257_2_o1` part (ii) reads the yield-sign place in the same order as `NRS_484B_257_1_o1`. If the operator prefers the catalogued `drv.position.halted_short_of_entrance_mark`, note that it accepts any recorded mark, not subsection 1's order of stop line first, then crosswalk.
