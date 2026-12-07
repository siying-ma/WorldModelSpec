# NRS_484B_257_1_o1 — task result

**Final verdict: OK** (24 witnesses; 1 narrowing declared by the coder; composes nothing).

## Gate runs

1. **CHECK_FAIL**: the history bound was written with `rises (¬ rel_occupies s x)` (s leaving x),
   which the gate flagged as an inline copy of the accepted concept `drv.position.leaves_region`.
   The node doesn't claim that concept. Fix: I bound the search at the previous entry with the
   claimed `drv.position.enters_region`, as
   `act P ∨ rises ¬(since (¬enters s x ∧ ¬upstream P) (act P))`. At the entry, the `since` is false
   unless the act happens there, so its falling at the entry reads it at the observation before.
   This matches the record's bound exactly, so I dropped the narrowing I had declared for the
   exit-based bound.
2. **WITNESS_FAIL**: the highway structures had no boundary, which the adapter rejects when
   occupancy is derived from geometry. Fix: I gave H1 and H2 their road polygons.
3. **OK**.

## How the node is written

- **Class**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability**: there is an intersection x and a travel region c such that:
  - s enters x (`drv_position_enters_region`);
  - c enters x (`st_lane_enters c x`);
  - s occupied c, and not x, at the observation before the entry. This is written as
    `since (occ s x) (occ s c ∧ ¬occ s x)`, which is exact at an entry;
  - a stop or yield sign governs c;
  - the exception does not hold. The exception is: s is a member of `DEF-NRS-484A-285::traffic`,
    and either a `police_officer` human-direction device governs x or c, or
    `drv_control_stop_go_signal_operating x` holds.
- **Obligation**: for every such pair (x, c), with the whole selection and the exception repeated
  per rule 3c, if a stop sign governs c or there is a through-highway conflict, then the halt is
  made at the place.
  - **Conflict**: there is a vehicle v other than s, and a highway h with `priority_way_at x h` on
    which c does not lie. v is either:
    - in x, having entered it from a carrier a on h, or
    - outside x, on a carrier a on h that enters x.

    In addition, `prim_closest_approach_within` must hold within the horizon, with
    `prim_closest_approach_distance` below the clearance.
  - **Place**, tried in this order:
    1. a pavement stop line recorded as marking c;
    2. otherwise a crosswalk recorded as marking c;
    3. otherwise x itself.
  - **Act**: s is on c and at rest; its reference point is short of the place along c
    (`prim_region_offset_along ≥ 0`); its body is within the stop-point tolerance of the place
    (`st_region_geometry_distance`); and, for a crosswalk or x, its body does not overlap the place.
  - **Approach start**: s is on a carrier the place is recorded as marking (for x, a carrier that
    enters x), short of the place along that carrier, and farther from it than the tolerance.
    "Off the place" follows from a positive distance, so I didn't write it separately.

## Choices the node left open

- Where several pavement stop lines (or crosswalks) mark c, a halt at any one of them meets the
  duty. I declared this as a narrowing on `ob1`.
- "v within x having entered it from a carrier on h" is read the same way as the subject's own
  approach: at the observation before v's current stay in x began, v was on a and not in x.
- `purposes := [.deviceInstruction]` is set from the node's `purposes`. The skeleton didn't
  include it; the gate accepted it.

## Witnesses

The seven planned witnesses, plus 17 branch witnesses:

| Witness | Scene | Expected |
|---|---|---|
| branch_1 | officer governs x | not applicable |
| branch_2 | signal head in stop-and-go operation | not applicable |
| branch_3 | two lanes, officer on c2, halts at c's line | compliant |
| branch_4 | same two lanes, no halt | violated |
| branch_5 | yield sign, no vehicle on the through highway | compliant |
| branch_6 | yield sign, vehicle approaching on the through lane | violated |
| branch_7 | yield sign, vehicle in x having come from the through lane | violated |
| branch_8 | crosswalk place, halts short of it | compliant |
| branch_9 | halts on the crosswalk | violated |
| branch_10 | intersection-edge place, halts short of x | compliant |
| branch_11 | comes to rest with its nose in x | violated |
| branch_12 | halts past the stop line | violated |
| branch_13 | halts farther from the line than the tolerance | violated |
| branch_14 | halts, then reverses out of the stopping zone (stop-line place) | violated |
| branch_15 | same as branch_14, crosswalk place | violated |
| branch_16 | same as branch_14, intersection-edge place | violated |
| branch_17 | halts, enters x, backs out, re-enters without another halt | violated |

## Why I finished

The gate returned OK after three of the six runs, with every leaf exercised. One doubt is recorded
in `node_report.json`.
