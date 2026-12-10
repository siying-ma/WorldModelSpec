# Plan — batch 12

## NRS_484B_627_2 (NRS 484B.627(2))

**Decision.** This is one node with one binder, `s`, of the admitted aggregate `DEF-NRS-484A-320::vehicle`. It applies while `s` is at rest (`drv.motion.at_rest`) with its footprint on a roadway (`rel.occupies`, `st.roadway`). It is violated where a member `b` of the traffic aggregate (`DEF-NRS-484A-285::traffic`) is impeded or blocked by `s`. That member must be on a highway, since the definition says "using any highway", and `s` must lie in `b`'s path ahead (`drv.interaction.in_path_ahead` of `b` and `s`).
- **Impede:** `b` closes on `s` to a conflict, meaning it comes within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`.
- **Block:** after such an approach, `b` has been held behind `s` since, at a body gap of at most `p.queue_standstill_gap` (a past `since`).

If no such road user exists, the rule is compliant, including when `s` is alone in the scene.

**Exceptions.** Both are `lifts_duty`, so when either holds the rule does not apply.
- **"necessary for safe operation"** (s7) is operationalized by three conditions:
  - a traffic member is held in `s`'s own path ahead at queue spacing; or
  - a traffic member ahead of `s` (by `rel.bearing`, longitudinal component) closes on it to a conflict; or
  - `s` is recorded disabled.

  The conflict is taken only from road users ahead. Without that restriction, the very vehicle `s` impedes from behind would excuse the stop.
- **"in compliance with law"** (s8) is the rule-set operator `required_by halt s`.

**Purpose.** The node declares `standing_or_parking`, because the words constrain where a vehicle may come to rest. It declares no cases.

**Reason.** "bring … to a complete stop" maps to `drv.motion.at_rest`, whose contract quotes "complete cessation from movement". "stop" has two definitions (DEF-NRS-484A-255 and DEF-NRS-484A-260), and the plan does not choose between them:
- Both describe the halt as cessation of movement.
- DEF-260's exceptions are contained in the law's own exceptions. Avoiding conflict with other traffic falls under "safe operation", and complying with an officer's or a device's directions falls under "in compliance with law".

So the verdict is the same under either definition. The stop is judged at every observation while the vehicle is at rest. This is disclosed as a reading on s3, so that a halt which starts blocking traffic after it began is judged when it blocks.

**Reversal signals.**
- The operator selects DEF-260 and wants its exceptions composed separately from s7 and s8.
- A labelled recording shows a vehicle held behind a halted `s` where the gap or bearing reading disagrees with the label.
- The operator reads "safe operation" more broadly than the contracts carry, for example to include an obstruction on the path ahead. Narrowing the exception is not permitted on an exception span, so that would need an added factor in the operationalization: `st.obstruction` with a region bound ahead.

## For the operator

- **Ambiguous "stop".** The table leaves "stop" unresolved (DEF-NRS-484A-255 vs DEF-NRS-484A-260). As explained above, the node's verdict does not depend on which applies. If the run resolves it, no remapping is needed.
- **Reading of "necessary for safe operation".** It is read through two things only: conflicts with traffic ahead, and the vehicle being unable to move under its own power (`ru.disabled`). Other hazards, such as an obstruction or a road-surface defect, do not excuse the stop under this plan.
- **"normal and reasonable movement".** This is read only through traffic that closes on, or is held behind, the halted vehicle in its own path. Traffic that passes in an adjacent lane without closing on it is not impeded.
- **The `required_by halt` exception.** It is decided only as completely as the library's `requires` cases. If the run declares the set incomplete, the node reports unknown wherever that exception could decide the verdict.
