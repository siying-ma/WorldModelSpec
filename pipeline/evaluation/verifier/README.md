# Traffic-law verifier: evaluation guide

This directory holds a ready-to-use verifier package and what you need to run it on recorded
driving data. A package checks a driving trace against the traffic laws one pipeline run
formalized, and says, for every law, whether the trace violates it and why.

| path | what it is |
|---|---|
| `demo53/` | The package built from pipeline run `demo53-1215-1114` after its label stage ended (2026-12-15 20:10, awaiting an operator decision), from the run's tree on 2026-12-15: 28 rules of the 22 demo laws, 23 concepts, the monitor, the explainer, the `verify` command with its optional intake, and its Python API. The run is a copy of `demo52-1214-0521` (the last of the copy runs demo50, demo51 and demo52) with the operator's readings of 2026-12-15. The rules are generated, gated, reviewed by the rule reviewer and label-repaired to the end of the stage; 21 laws were accepted (NRS-484B-400-2a without training data) and one ended blocked: NRS-484B-223-1b, whose one mismatched recording the operator ruled an extreme boundary case (section 2); its last rule is in the package. Its code, Core and explainer are those of main 38f09f9c; its Python and README are `template/` of main 584209c0, with the intake and README updated to intake v9 in 278456afd (2026-12-20). Its own `README.md` is the reference for the package. |
| `nurec5/` | The package built on 2026-12-29 from pipeline run `nurec5-1228-2341` after its label stage ended `complete` (2026-12-29 01:51): 28 rules of the 22 demo laws, 23 concepts, the monitor, the explainer, the `verify` command with its intake profiles (`nurec` is intake v2), and its Python API. The run is the last of the NuRec sim-to-real copy runs nurec1 → nurec5, trained on the NuRec training split (dataset `nurec-demo53-transfer-1e5cxfb3-train-x10`, 99 recordings, window-v1 labels); every law was accepted: 16 with training data (7 aligned, 9 `unverified`: every plain label decided is a match, and some recordings stay unknown) and 6 `accepted_without_training_data`. Its code, Core and explainer are those of main 7879c4a68, and its Python and README are `template/` of that commit, unchanged. Run it on NuRec data with `--intake nurec`. Its own `README.md` is the reference for the package. |
| `nurec5h/` | A hand-edited copy of `nurec5/` (operator decision, 2026-12-29), not a pipeline output: one stop-speed threshold for every rule, `p.speed_resolution` 0.3 m/s (NRS-484A-450-2 reads it where it read `p.practical_stop_speed_tolerance`, which is removed from the reading); one speed-measurement tolerance for every speed-limit rule, `p.speed_measurement_tolerance` 0.75 m/s (read by NRS-484B-600-1c as before, added to NRS-484B-600-1e as speed at most 80 mph plus the tolerance, and to NRS-484B-600-1a as the speed less the tolerance, floored at zero, in every bound); and `p.stop_point_tolerance` 3 m, the critical distance for a stop before the line that the data producer stated (NRS-484A-450-2, NRS-484B-250-4, NRS-484B-257-1). Its `PROVENANCE.json` lists the edits under `hand_edits`. Everything else is `nurec5/`. Run it on NuRec data with `--intake nurec`. |
| `heldout4h/` | The package for the held-out set, built on 2026-12-25 from test run `heldout4h-1225-1054` and its base chain `full221t-1215-0949` → `heldout31-1221-0415` → `heldout4h-1225-1054`. It holds the 359 accepted rules of the chain (every held-out law among them: 27 from heldout31, and 650-1, 205-4, LVMC-11-12-020 and LVMC-11-42-030 from heldout4h) and 28 concepts; `drv.interaction.passes_from_behind` is fenced and not registered. The held-out runs are test runs: their rules are generated and gated, with no review and no label stage. Core is the final full split (142 atom ids, no school-bus signal device); its code is that of main b0b15705b, and its Python and README are `template/`. Check a held-out law with `--law <ID>`. Its own `README.md` is the reference for the package. |
| `template/` | The package's command, Python API, `install.sh` and README, copied into every package that is built. Edit here, not in a package. |
| `evaluate_cases.py` | Runs a package on every recorded case of a dataset and compares each law verdict with the case's label. |

Building packages and testing the explainer live next door, in `../verifier_tools/` (see its README).

## 1. Launching the evaluation step

### 1.1 Install a package (once per machine)

Requirements: Linux or macOS, `bash`, `curl`, `git`, Python 3.8+, about 2 GB of disk.

```bash
cd demo53
./install.sh
```

This installs the Lean toolchain manager (elan) when no `lake` is on the path, then builds two
programs: `lean/.lake/build/bin/monitor` (computes verdicts) and `lean/.lake/build/bin/explain`
(explains them). The first build takes a few minutes.

### 1.2 Check one trace

```bash
./verify TRACE.json --manifest MANIFEST.json                 # every packaged law
./verify TRACE.json --manifest MANIFEST.json --law NRS-484B-600-1e
./verify TRACE.json --manifest MANIFEST.json --explain-all    # explain every verdict, not only violations
./verify TRACE.json --manifest MANIFEST.json --json           # the full report as JSON
./verify TRACE.json --manifest MANIFEST.json --intake carla  # take CARLA data in first (section 1.3)
./verify --list                                               # the packaged laws, rules and intake profiles
```

- `TRACE.json` is a trace in the Core format, `{"scenes": [...]}`, one scene per observation.
- `MANIFEST.json` says, for each atom, whether the source observed it (`exact`,
  `estimate:<class>`, `subject`) or could not see it (`absent`).
  - An absent atom is blanked before evaluation, so a rule that needs it says `unknown`, never
    `compliant`.
  - Without `--manifest`, every atom is taken as observed.

Exit status:

| status | meaning |
|---|---|
| `0` | no law is violated |
| `1` | at least one law is violated |
| `2` | an error |

Real output (from the earlier smoke25 package; the format is the same), a vehicle at 85 mph against the 80 mph cap:

```
NRS-484B-600-1e      VIOLATED        Basic rule (1)(e)
    NRS_484B_600_1e        violated        1.5 s
        veh=track 31: violated at t=0.05–8.00 s
          why, at t=0.05 s:
          rule NRS_484B_600_1e at t=50 ms (observation 1), veh=track 31: verdict violated
          applies: true
          obligation:
            false: kin_speed(veh=track 31) = 37.967  ≤  35.763
                right side: 35.763
```

A law's verdict joins the verdicts of its rules. A rule's verdict joins the verdicts of its
groundings, one grounding per assignment of road users to the rule's roles (for example
`veh=track 31`). Only the trace's subject (the ego, the scenes' `subject`) is judged by default: a rule's first role,
its subject, is bound to the ego alone, and the other road users enter only where the rule ranges
over them (for instance "every vehicle approaching from the opposite direction"). A trace whose
scenes name no subject is refused. `--all-road-users` (Python: `all_road_users=True`) binds the
subject role to every road user the rule admits, and takes about that many times longer.

The first verdict of this list that occurs wins:

| verdict | meaning |
|---|---|
| `violated` | at some observation the rule applied and its obligation failed |
| `undecided` | the rule did not finish within the deadline, or the monitor failed |
| `unknown` | the outcome turns on something the trace does not supply (the reasons are listed) |
| `compliant` | the rule applied and its obligation held throughout |
| `not_applicable` | the rule never applied |

### 1.2a Focus on the subject (default)

Before monitoring, the verifier keeps of a trace's intersections and lanes only those that concern
its subject (the ones it occupies or enters, the lanes into and through them, the lanes anyone
occupies and their neighbours), where occupancy is observed; elsewhere the trace is left whole. The
package README (Focus) states the rule; `--no-focus` turns it off.

### 1.3 Data from a limited parser: the intake (optional)

The full specification needs every atom of the vocabulary, and the verifier reads data as delivered
by default. A parser that cannot produce some road-user classes, structure kinds or device kinds
declares them `absent` in its manifest. Every rule asking whether a road user, structure or device
is of such a class or kind then says `unknown`. For such a source the verifier can take the data in
by the parser's profile first:

```bash
./verify TRACE.json --manifest MANIFEST.json --intake carla
python3 evaluate_cases.py demo53 /path/to/delivery/work/demo-train --intake carla
python3 evaluate_cases.py demo53 /path/to/delivery/work/demo-train --manifest NEW_MANIFEST.json --intake carla
```

The profile is not tied to one version of the manifest. It reads the manifest it is given: each
recording's own, or, with `--manifest`, one the data producer provides again, whatever its version
or `source`. The rule depends on that manifest's atom statuses alone. An `absent` road-user class, structure kind or
device kind becomes `exact`, meaning not produced, hence not present, and the trace drops it from
its `unobserved_classes` and `unobserved_kinds` lists; `st.ramp_lane`, newer than the CARLA manifests,
is treated so where a manifest does not list it. Value attributes (curvature, grade, gear,
civil time, ...) and the abstract `st.travel_region` stay absent, so rules reading them stay `unknown`. A scene that states one of the
generator's assumption ids the profile aliases (`asm.way_within_business_or_residential_district`,
`asm.way_outside_business_district`) and not the id of the same meaning the rules read
(`asm.business_or_residential_district`, `asm.outside_business_district`, and for both district ids also
`asm.inside_business_or_residential_district`) gets that id beside it with the same value. A lane that
states a direction, `leads_to` `[]` and no `enters_intersection`, whose entrance end lies at the map's
edge (within 2 m of its extent, more than 20 m from every intersection), is given `enters_intersection`
`null` (operator, 2026-12-09). The states CARLA never gives are declared `exact` where the manifest declares them
absent or does not list them (operator, 2026-12-01): every road user that states none is given
`sig.hand_signal` `no_signal`, `false` for horn, siren, compression brake and `disabled`, and no open
door or lit warning lamp; every device is given no sidewalks, parking spaces or crosswalks of its own.

Choosing the profile is the caller's statement that the data comes from that parser. A trace that
lists positively a class its manifest declares absent is refused. The report's `intake` block names
the manifest's `source`, what was converted, and what stayed absent and why. The package's README
lists the profiles: `carla` is the operator's ruling of 2026-11-24 for the CARLA generator, with the
decisions of 2026-12-01 (the states not given, `st.ramp_lane`, the aliases). Its rule, lists, signals and aliases are those of the pipeline's delivery intake (`../overlays/intake.py`), which in addition
admits only the manifest sources of the training deliveries it was written for and derives the
declared fact `fact.same_travel_group` from each recording's metadata, which the verifier does not
receive; where both are in
the tree, the verifier's tests check that the rule, lists, signals and aliases agree. A verdict reached through an
intake rests on the profile's ruling as well as on the trace.

For real-world data reconstructed from recorded drives (NuRec ClipGT), take the data in with
`--intake nurec` (operator, 2026-12-15). That source declares a class, kind or state `absent` where it
did not check it, and `exact` where a review found it absent, so this profile converts nothing: every
atom declared absent stays absent, no state is given and no lane is marked as leaving the map. It only
adds the `carla` profile's aliases of assumption, intention and fact ids (for this data:
`asm.business_or_residential_district` gives `asm.inside_business_or_residential_district`, and
`fact.same_travel_group` gives `fact.travelling_in_same_organized_group`). A reading parameter whose
value is a property of the source takes the profile's value: the step bound of `headingSince`, the
largest gap between consecutive scenes it integrates across, is 50 ms in the training run's reading
(20 Hz CARLA scenes) and 110 ms for NuRec, whose scenes come every 100 ms, some 101 ms (operator,
2026-12-15); with 50 ms every rule reading it says `unknown` on NuRec data. The rules are monitored
under a copy of the package's reading with that value; the package's reading is not changed, and the
report's `intake.parameters` and its notes name the value replaced.

### 1.4 Evaluate a dataset against its labels

A dataset is a directory with one sub-directory per recording. Each recording holds:

| file | content |
|---|---|
| `trace.json` | the trace |
| `manifest.json` | optional: the manifest |
| `label.json` | optional: the law the recording is about (`law_id`) and the expected verdict (`recorded_label`: `compliant`, `violation` or `not applicable`) |
| `metadata.json` | read when there is no `label.json`, as in a delivery's `work/<set>/` folder: `law_id` and `expected_label` |

```bash
python3 evaluate_cases.py demo53 /path/to/cases --law NRS-484B-600-1e
python3 evaluate_cases.py demo53 /path/to/cases --case 'C230222-*' --explain all --out results.jsonl
```

Every selected case gets exactly one status, so the denominator never shrinks:

| status | meaning |
|---|---|
| `match` | the law's verdict equals the label |
| `mismatch` | the law's verdict is decided and differs from the label |
| `unknown` | the law's verdict is unknown (the trace does not supply what it turns on) |
| `undecided` | the deadline passed or the monitor failed |
| `no_rule` | the package holds no rule of the labelled law (one whose rules it left out is in the report's `not_covered_laws`) |
| `unlabelled` | the case has no label; its verdict is still reported |

Only `match` counts as agreement. Real output (from the earlier smoke25 package) on four recordings:

```
case                                             law                label           verdict         status
C230222-focused-600-1e-80-above                  NRS-484B-600-1e    violated        violated        match
C230222-focused-600-1e-80-at                     NRS-484B-600-1e    compliant       compliant       match
C230222-focused-600-1e-80-below                  NRS-484B-600-1e    compliant       compliant       match
C329610-600-1e-80-above                          NRS-484B-600-1e    violated        unknown         unknown
```

The last recording's manifest declares every atom absent, so the rule is unsupported and the law
is `unknown`. It is not counted as agreement. Each case's full report, with its verdicts, violated
intervals and explanations, is written as one JSON line. The output file is `--out`, by default
`evaluation_<package>.jsonl` (`evaluation_<package>_<profile>.jsonl` with `--intake`). The case directories are only read.

Options:

| option | meaning |
|---|---|
| `--manifest M` | read every recording under this manifest instead of its own (e.g. one the data producer provides again) |
| `--intake PROFILE` | take each recording in by this parser's profile first (section 1.3) |
| `--all-road-users` | judge every road user a rule can bind, not only the subject the labels judge |
| `--no-focus` | keep every intersection and carrier, not only those that concern the subject (the package README, Focus) |
| `--case GLOB` | select case directories by name |
| `--law ID`, `--rule ID` | restrict the laws or rules checked |
| `--explain none\|violations\|all` | what to explain; the default is `violations` |
| `--timeout S` | seconds per rule; the default is 600 |
| `--jobs N` | rules run at once per case; the default is 2 |

### 1.5 From Python

```python
import sys; sys.path.insert(0, "/path/to/demo53")
from traffic_verifier import verify
rep = verify("trace.json", "manifest.json", law_ids=["NRS-484B-600-1e"], timeout=600, jobs=2,
             explain="all",              # True: violations only (default); "all": every grounding; False: none
             intake=None)                # or "carla": take the data in by that profile first (section 1.3)
rep["violated_laws"]                     # ["NRS-484B-600-1e"]
rep["laws"]["NRS-484B-600-1e"]["rules"][0]["groundings"][0]["scan"]   # the explanations (with explain="all")
```

### 1.6 A package for another run

```bash
python3 ../verifier_tools/make_package.py <run> --out <dir>        # then <dir>/install.sh
python3 ../verifier_tools/make_package.py demo53-1215-1114 --pipeline /local-scratch2/sma407/demo53c-local/pipeline/traffic-spec-agent --out demo53
python3 ../verifier_tools/make_package.py nurec5-1228-2341 --pipeline /local-scratch2/sma407/nurec5-local/pipeline/traffic-spec-agent --out nurec5
```

`--pipeline` names the pipeline tree that holds the run, when the run was made in its own clone.

The package takes the run's accepted rules and concepts, its reading, the full split's Core,
the monitor and the explainer from the pipeline library, and `template/`.
`demo53/` is the builder's output, with one change after it was built: its intake and README were updated to intake v9 (278456afd, 2026-12-20).
`nurec5/` is the builder's output, unchanged.
`nurec5h/` is `nurec5/` edited by hand (its `PROVENANCE.json`, `hand_edits`); it is not rebuilt by `make_package.py`.

### 1.7 Time and memory

- **Run time depends on the rule, not only on the trace.**
  - A speed cap takes about 16 ms per observation.
  - A rule that nests quantifiers over many regions can take far longer. NRS-484A-450-2 (the rule
    of the earlier demo39 package) on a recording with 34 regions took 22 minutes for 300
    observations and 42 minutes for 408; two other recordings of it did not finish in an hour.
  - Use `--timeout`: such a rule reports `undecided`, which is not a match.
- **Memory grows with the trace.** Each rule's process holds the decoded trace: about 2 GB for
  1,600 observations, and 11 GB for 4,500. Lower `--jobs` for long traces.
- **Explaining costs more than monitoring.** An explanation is bounded by the same `--timeout`. If
  it does not finish, the report says so, and the verdict is unchanged.



## 2. Lane adjacency and lane changes (demo53)

Two laws read a lane change: NRS-484B-223-1b (with the safety gap of its move) and NRS-484B-413-2,
whose course change is a lane change or a turn at an intersection or a driveway or alley entrance.

**Which lanes are neighbours (`st.lane_adjacency`).** A neighbour recorded in the trace decides the
pair. Where none is recorded on that side, the pair is
- false where either region is observed not to be a lane;
- false where the recorded successor list of either lane holds the other: a lane ahead or behind on
  the same line is no neighbour;
- false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count;
- unknown otherwise.

**What a lane change is.** Both concepts hold at the one observation at which a road user's
footprint begins to overlap lane `m`, where `m` is the left or right neighbour of lane `l` of the
same direction, and only when its footprint overlaps no intersection there and it travels along
`l`: the cosine of the angle between its heading and `l`'s designated direction exceeds
`p.turn_heading_cos` (0.707 in the package's reading, about 45°). They differ in where the road user
must be on `l`:
- `drv.lane.entering_adjacent_lane` (read by NRS-484B-413-2): it still overlaps `l` at that
  observation;
- `drv.lane.leaving_into_adjacent_lane` (read by NRS-484B-223-1b): it overlapped `l` at the
  observation before, whether or not it still overlaps `l`.

Neither is a move into the next lane piece on the same line (a successor in `st.lane_connectivity`)
or across a junction, a turn or a crossing of the lanes, a pass through an intersection, or a move
onto a shoulder, a bicycle lane or a lane of the opposite direction. The move is judged once, not
again while the vehicle straddles the two lanes.

**What the rules then require.**
- NRS-484B-223-1b applies on a highway whose lane `l` has at least two lanes in its direction and a
  painted marking on the side of `m`. It requires the turn signal of that side (`sig.turn_indicator`
  or `sig.hand_signal`) to be on at the observation the move begins and at the one before, and the
  move to be safe until the vehicle no longer overlaps both lanes.
- NRS-484B-413-2 requires the signal of the side of the course change to be given over the last
  100 ft travelled, and the last 300 ft where the trace declares the vehicle outside a business or
  residential district. The distance is counted back from the onset: the latest observation at or
  before the lane change or turn at which the vehicle began to turn (`drv.motion.turning`, its yaw
  rate above `p.yaw_rate_resolution`) after not turning for at least `p.turning_pause_tolerance`
  (0.5 s in the package's reading), so that a shorter dip of the yaw rate within one movement starts
  no new one; or the lane change or turn itself where it has not turned.

**A known boundary of NRS-484B-223-1b.** The signal is judged where the footprint first overlaps the
next lane. A signal turned on during a slow drift toward that lane, before the footprint reaches it,
counts as given. The operator reads the move as begun when the lateral movement begins; the package
does not detect that onset. A missing signal, or one turned on at or after the observation the
footprint reaches the next lane, is a violation. The one training recording at this boundary (the
signal on 0.65 s after the drift began and 3.35 s before the footprint reached the next lane) is
judged compliant against its label `violated`.

The earlier package's limit, a vehicle already straddling two lanes that drives on into the next
piece of a lane it overlaps being read as a new lane change, has not been rechecked on recordings
for this package.

**What the trace must carry.** The rules read the data as given, so they still need, for every lane
the vehicle uses: the recorded left and right neighbours, the lane's ordinal and count, its
successor list (an omitted list is not an observed empty one), its designated direction and
markings, the intersections' regions, and the vehicle's footprint occupancy, heading and path
length. Where one of these is missing, the lane change and the rule's verdict are `unknown`, never
`compliant`.
