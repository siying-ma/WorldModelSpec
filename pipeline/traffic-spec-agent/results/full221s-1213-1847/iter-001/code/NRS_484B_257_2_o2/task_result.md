# NRS_484B_257_2_o2 — task result

## Final verdict: VACUOUS (node defect, span t07: `drv.position.enters_region`)

Everything else in the node is implemented and passes the gate. The files build and pass the
static checks, the anchoring check, the declaration comparison, all 18 witnesses, the
halt/drive/creep stop controls and the device-instruction purpose controls. The one remaining
defect is a leaf that, as the node maps it, does no work on any trace.

## Gate runs

| # | counted | verdict | what changed after it |
|---|---|---|---|
| 0 | no (skeleton) | DECLARATION_MISMATCH: `cases`, `purposes` missing | Wrote the rule: classes, applicability, obligation, the case `unobligated_vehicle_conflict` (requires halt) and `purposes := [.deviceInstruction]`. Wrote 18 witnesses: the 11 planned ones plus branch_3 to branch_9. |
| 1 | yes | VACUOUS: `rel_occupies s l` and `st_lane_enters l x` (the lanes-first guard), `dev_governs d2 c` (the yield sign), `drv_position_enters_region s x` | The gate flips one leaf at one observation at a time. In branch_3 (yield sign) and branch_7 (unlaned roadway approach), s was on its approach at several observations, so no single flip changed the verdict. Rebuilt both on the drive pattern, where s is on its approach at the first observation only. |
| 2 | yes | VACUOUS: `drv_position_enters_region s x` only (applicability leaf 8, obligation leaf 8) | Stopped: this one is the node's defect, not a missing witness (see below). |

(Before the first counted run I also mistakenly tried one shell command other than the gate. The
hook refused it; nothing ran.)

## The defect: t07 claims `drv.position.enters_region`, which the record leaves no work

- The record's **applicability** is: "s overlaps x and has overlapped x at every observation since
  an observation at which it occupied an approach carrier c into x … governed by a stop sign or a
  yield sign". In formula form this is `occ s x ∧ since (occ s x) (approach s x)`, and the entry
  into x plays no part in it. Any formula equivalent to this reading is independent of
  `enters_region`. I wrote it as `since (occ s x) (approach ∨ (enters_region ∧ approach))`, which
  is the record's reading with the entry as an alternative observation of the same kind. The gate
  rightly finds the leaf vacuous.
- The only way to give the leaf work is to require the entry: the duty runs "from that entry on"
  (the t07 justification), for example `since (occ s x) (enters_region s x ∧ approach)`. That
  breaks the record's own planned stop controls. `Scenario.stopControls` requires s at rest, with
  speed exactly zero, at every instant of `stop_unobligated_vehicle_conflict_halt`. An entry is a
  rise of occupancy, which a body at rest throughout cannot show. The case would then hold nowhere
  in the halt witness ("the case holds nowhere in the halt witness"). Requiring the entry would
  also narrow the applicability of condition spans t07 and t15. Hard rule 2 forbids that.
- So the record is inconsistent. Its applicability text and its halt control make t07's
  `drv.position.enters_region` dead. Its t07 justification ("the yield is judged from that
  entry on") would require a recorded entry that the halt control excludes.

**What the plan must change (one of):**
1. **Recommended:** drop `drv.position.enters_region` from t07's `derived`. t07's words ("prior to
   entering an intersection", the x that s entered) are already carried by `rel.occupies` and
   `st.intersection`, together with the `since` the applicability states: s has stayed in x since
   it was on its sign-governed approach.
2. Or make the applicability require an observed entry from the approach. That also means
   replacing the halt-control situation with one in which the entry is recorded, which the
   control's "at rest throughout" does not allow. So option 1 is the consistent fix.

The rule file keeps the claimed concept where t07 places it; I did not delete it.

## How the rule is written (choices the node left open)

- **Lanes first** (`st.lane_enters` contract) uses one quantifier over `travel_region`. The guard is
  "c is a lane (`∃ l0 : lane, same l0 c`) or the road user occupies no lane entering x". This
  states it once for each road user.
- **Sign governance**: `∃ stop_sign d1, dev_governs d1 c ∨ ∃ yield_sign d2, dev_governs d2 c`.
- **t02, stop-and-go signal**: this exception speaks of x, so it is part of the selection of x and
  is repeated in the obligation's re-selection (rule 3c). The same holds for t09 (no
  `priority_way_at x h` for any highway h). **t01, police direction**, speaks of the road user, so
  it stays in the applicability only. It reads "traffic" as `ru_aggregate s DEF-NRS-484A-285::traffic`.
- **Obligation**: for every selected x, s is at rest (`drv.motion.at_rest`,
  `p.halt_speed_tolerance`) or no vehicle v ≠ s is in conflict. A conflict needs both of the
  following:
  - `since (occ v x) (unobligated approach of v)`;
  - one of two proximity tests:
    - (a) v overlaps x, and the centres approach within `p.conflict_horizon` to below
      `p.conflict_clearance`;
    - (b) v does not overlap x, and the centres approach within `p.yield_critical_gap` to below
      `p.conflict_clearance` (the operationalization).

  When v is not in x, the `since` reduces to "v is on such a carrier now", so (a) and (b) share it.
- **An unobligated approach excludes x itself** (`¬ same c2 x`). x is no approach carrier, and its
  missing lane record would otherwise make `st_lane_enters x x` unknown. That unknown would leak
  into verdicts, including a stray reason in `blind`. "Not so obligated" is
  `¬ drv.road.yield_controlled_carrier c2`.
- **The case** `unobligated_vehicle_conflict`: `when` is a selected x with a conflicting v, and
  `shown` is `at_rest s`.
- No narrowings of my own.

## Witnesses (beyond the planned ones)

- branch_3: yield sign instead of a stop sign; violated.
- branch_4: through highway, because h's west approach is unsigned; not applicable.
- branch_5: a stop-and-go signal at x; not applicable.
- branch_6: a motorcycle wholly within x that entered from an unsigned approach (part (a), the
  conflict horizon); violated.
- branch_7: s on an unlaned roadway approach segment, overlapping an exit lane; violated.
- branch_8: v on an unlaned roadway approach segment; violated.
- branch_9: v within x with no approach observation in the recording; compliant.

## Why I finished

The gate's only remaining objection is the vacuous t07 leaf `drv.position.enters_region`. The
procedure says to report it, not delete it: the node claims a concept that its own applicability
and halt control leave no work. The planning session must resolve this, preferably by dropping
the concept from t07 (see above). 2 of the 6 counted gate runs were used.
