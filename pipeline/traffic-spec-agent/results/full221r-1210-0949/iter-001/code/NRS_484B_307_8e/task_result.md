# NRS_484B_307_8e — task result

**Final verdict: OK** (11 witnesses, 13 names, composes nothing).

## Gate runs
1. `OK` — first run, on the files as first written. No changes after it.

## How the rule is written
- **h2 (class):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **h1 + h3 (`faced c x`):** s occupies a travel region `c` that enters intersection `x` (`st_lane_enters`), its footprint not on `x`, and steady red alone governs `c`. That means some traffic signal head governing `c` shows `circular_red`, and no head governing `c` shows any other state. The other states are every spelling of the enumeration except `circular_red` and `unknown`. The carrier guard from the `st.lane_enters` contract is written out: `c` is a lane s occupies, or no lane s occupies enters `x`.
- **h7:** `since (¬ occupies s x) (faced c x)`: s faced the red on the approach and has not overlapped the intersection since.
- **h5:** `.asm "asm.within_city_limits"`.
- **h4 + h6 (obligation):** the obligation is the negation of an event. Using the same selection of `x` and `c`, rewritten in full (rule 3c), the event is that s enters (`drv_position_enters_region`) a travel region `r` that lies on a highway `h`. `x` lies on `h` and `c` does not. At the observation before, s overlapped a driveway or alley entrance or no highway region. No head governing `r`, or governing a travel region on `h` that enters `x`, shows `circular_red`. "At the observation before" is written as `since (occupies s r) (P ∧ ¬ occupies s r)`. When the entry happens at the judged observation, the only observation that can satisfy this is the one just before it.

## Choices the node left open
- **No narrowings declared.** Every formula follows the record's applicability and obligation directly.
- **A head showing the `unknown` indication** is not counted as showing "another state". A head that shows `[circular_red, unknown]` is therefore read as red alone, and a head that shows only `[unknown]` is read as not red. This is recorded as a doubt in `node_report.json`.

## Witnesses
These are the planned `forbid`/`permit`/`idle`/`blind` witnesses plus branches 1–7:
- `branch_1` (violated): the observation before the entry is on driveway entrance D2.
- `branch_2` (compliant): a red head governs the lane s enters.
- `branch_3` (compliant): a red head governs the cross street's approach lane.
- `branch_4` (violated): the approach is on a roadway segment, which tests the non-lane carrier guard.
- `branch_5` (not_applicable): red plus a green arrow, so the red is not alone.
- `branch_6` (compliant): s overlapped the intersection before it went through the lot.
- `branch_7` (compliant): s comes back out onto its own street after the signal turns green.

## Why I finished
The gate returned `OK`. The one open doubt, about the `unknown` indication, is in `node_report.json`.
