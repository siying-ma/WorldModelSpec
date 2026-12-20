# Delivery overlays

An overlay rewrites one data delivery, deterministically and outside the pipeline, so that it
decodes under a newer ontology. It runs before `python -m recorded.dataset build`, writes a new
folder with a new source version, and is pinned to the delivery it was written for. Nothing in the
pipeline reads this folder.

The two overlays below are pinned to the r9 ontology (162298b4) and refuse any other: main has moved
on (r9 → main added `st.ramp_lane`, `dev.governs_crossing` and optional fields, all additive), so they
do not run against this tree's library. Their outputs (`<delivery>-r9-m2`) still build under main: the
builder declares the atoms they do not list absent. Their tests run against the r9 library read from
the repository's history (`tests/r9_library.py`). After them, `intake.py` applies the parser's own
post-processing under this tree's ontology.

```
python -m unittest discover -s pipeline/evaluation/overlays/tests      # from pipeline/traffic-spec-agent/; development only, not versioned
```

## `delivery_1108_to_c42.py`

```
python pipeline/evaluation/overlays/delivery_1108_to_c42.py <delivery> <out> [--library DIR] [--jobs N]
cd pipeline/traffic-spec-agent && python -m recorded.dataset build <out> <dataset>
```

**Input.** The 2026-11-08 delivery only: set scope `source_version` `5312244d…`, selection
`source_version` `d0545511…`, every manifest the one with sha256 `d87f9f1f…`
(`traffic-spec-source-capabilities-v11`), each trace with the sha256 its metadata states. Any other
delivery is refused before anything is written. The target ontology (`--library`, default this
tree's) must be the one of r9 (162298b4) the overlay is pinned to: the sha256 of its full-split
atom ids (sorted, one per line) `0d09939f…` (140 ids, c42-r4's) and of `ontology/ATOMS.md` `9cfcc93e…`
(r9's class contracts); it no
longer has `ru.tour_bus_or_limousine` or `ru.trailer_or_combination` and has every atom listed below.
Any other ontology is refused, so a later change to an atom or a contract needs this overlay
reviewed and its pins renewed before it runs again.

**What it does.**

| Where | Change |
|---|---|
| manifest | `ru.tour_bus_or_limousine` → `ru.tour_or_shuttle_bus` + `ru.limousine`; `ru.trailer_or_combination` → `ru.trailer` + `ru.vehicle_combination`, each with the removed atom's state (only `absent` is accepted) |
| manifest | `ru.tow_car`, `ru.trimobile`, `ru.unladen_mass`, `ru.disabled`, `st.railway_track`, `st.impassable_section`, `dev.governs_sidewalk`, `dev.governs_parking_space` declared `absent`: the masking makes every class unknown for every user, and blanks every sign's sidewalk and parking-space record (unknown) |
| manifest | `st.grade` and `st.curvature` declared `absent`, whatever the source declared (the old state is recorded): c42 reads both per road user at its position, and this source wrote one value per region, which is not the value where a user is |
| manifest | no `facts` key is added: the source supplies no declared fact (`fact.*`), and a fact record in a trace would be dropped and read unknown |
| manifest | `source` becomes `traffic-spec-source-capabilities-v11+c42-class-split-v5-r9`; `built_from` records the delivery path, both source_versions, the input manifest's sha256, the script's sha256, the target ontology's digests (`ATOMS.md`, atom id list) and the rulings applied |
| trace, per structure | the keys `grade` and `curvature` are removed; no road user is given `road_grade` or `road_curvature`, so both read unknown on every user (and the manifest masks them) |
| trace, per road user | a removed class in `unobserved_classes` is replaced in place by both of its parts (unknown stays unknown) |
| trace, per road user | a user with a `classes` list gets `tow_car` and `trimobile` in `unobserved_classes`: under the closed world an unlisted class reads false, and the source never measured these (operator ruling for `trimobile`: the old data does not classify trimobiles, so every road user's membership reads unknown, never false). Both this mark and the manifest's `absent` say the same; the mark keeps the trace's own reading right under any manifest |
| trace, per road user | `emergency_vehicle` listed in `classes` moves to `unobserved_classes` (operator ruling: old emergency_vehicle labels not re-confirmed under the amended contract, which declares a member only where the source confirms the required warning lamps and siren); already unobserved, or absent from the manifest, it is left so |
| `metadata.json` | `trace_sha256`, `manifest_sha256` name the rewritten files |
| everything else | copied byte for byte, including `law_split_version` (`demo-overlap-v3`), which the dataset build only records |

`OVERLAY.json` at the output's root records the inputs, the count of each change, the copied files
that still name a removed class (the source's own reports), and every recording's trace sha256 before
and after.

**When it stops.** A road user whose `classes` lists a removed class, or a removed class named
anywhere else in a scene: nothing in the delivery tells which part it is, so the overlay refuses
rather than guess. A removed class atom with a state other than `absent`, or a new atom the manifest
already lists, is refused for the same reason, and so is a road user listing `tow_car` or
`trimobile` in `classes`, classes this source predates, or carrying `road_grade` or
`road_curvature`, keys this source predates.

**What it does not do.** It is compatibility only. It adds no observation: no class, kind or
attribute becomes known, and nothing known becomes unknown except the new classes `tow_car` and
`trimobile`, a listed `emergency_vehicle`, and the per-region grade and curvature (above). The new
attributes and codes of existing atoms (`entrance_kind`, `private`, `railway_kind`, `protected`,
`unladen_mass`, `disabled`, the sign codes `lamps_on`, `parking_permitted` and
`bicycle_ebike_escooter_prohibited`, a regulatory sign's `legend_angle`, a parking space's
`angle_marking` and `axis`, `official_kind` `postal`, `human_role` `fire_official`, `obstruction_kind`
`sidewalk_elevator_or_chute`) are left as the source wrote them: absent keys, read as unknown. In
this delivery `st.parking_space` is declared `absent` (its `angle_marking` and `axis` are masked
whatever the trace holds); a regulatory sign (`dev.regulatory_sign`
`estimate:verified_physical_sign_legend`) without `legend_angle` reads its legend angle unknown, never
`"none"`, and a code the source wrote is never re-coded (a `bicycles_prohibited` stays bicycles alone). Whether the source could have seen a sign,
role or obstruction of a new code is not changed by the overlay; an atom the source declares `exact`
or `estimate:…` keeps that declaration. Observing any c42 atom needs a new export from the data
producer, which is a new delivery and is built without this overlay.

## `delivery_published_to_main.py`

```
python pipeline/evaluation/overlays/delivery_published_to_main.py <delivery> <out> [--library DIR] [--jobs N]
cd pipeline/traffic-spec-agent && python -m recorded.dataset build <out> <dataset>
```

**Input.** One of the producer's published exports (layout `canonical-recording-links-v1`: one
folder per case, `package-manifest.json`, `SHA256SUMS`, `README.md` at the root), each run on its own
into its own output, told apart by the source manifests its package names (`source_manifest_sha256`,
or the list `source_manifests`, pinned whole); the key below, the one that tells it apart, is the
scopes' `source_version`:

| delivery | package source manifest | root `SHA256SUMS` | recording manifests (contract) | earlier exports named | sets |
|---|---|---|---|---|---|
| `published39-20261117T204142Z` (39) | `5e1d041a…` | `ef85d397…` | `458078ed…` (`traffic-spec-source-capabilities`, prior) | — | none stated: all `demo-train` |
| `new26-after-original39-20261119T065524Z` (26) | `40431737…` | `044f3360…` | `458078ed…`, `d87f9f1f…` (`…-v11`), prior | `595b51ce…` | per record (`sets`, `split`) |
| `new39-after-previous65-20261120T052322Z` (39) | `2e4793ac…` (with `2fdb59c7…`, `4f0f76af…`) | `55068202…` | prior: `458078ed…`, `ef7693f6…`; per-user: `f60591a6…`, `fa29fcbd…`, `7b9b1f06…`, `134d056f…`, `513fe917…`, `809c310c…` | `595b51ce…`, `5741a329…` | per record |
| `new25-after-previous104-20261120T184314Z` (25) | `7b6ce538…` (with `2fdb59c7…`, `a8b0ce41…`) | `9430c26a…` | per-user: `f60591a6…`, `fa29fcbd…`, `7b9b1f06…`, `4e640530…`, `9f92becf…` | `595b51ce…`, `5741a329…`, `e0511df8…` | per record |
| `new29-after-previous129-20261121T181202Z` (29) | `7313aeb5…` (with `2fdb59c7…`, `ed65e2c9…`) | `4595fdb1…` | per-user: `514c8adf…` (shared, as in the 2026-11-22 package) and 26 others (`MANIFESTS_NEW29`) | `595b51ce…`, `5741a329…`, `8b5496af…`, `e0511df8…` | per record |
| `new17-and-judgment-metadata8-20261123T193455Z` (17 new cases, 15 delivered) | `source_accepted_manifest` `c138d9f2…` | `1fe39600…` | per-user: `7b9b1f06…` (shared) and 12 others (`MANIFESTS_NEW17`) | `595b51ce…`, `5741a329…`, `8b5496af…`, `d86ae5c3…`, `e0511df8…`, `9b5acaaf…` (`prior_exports`) | the pinned index's, for the recordings it lists; otherwise `demo-train` |
| `new8-and-judgment-metadata91-20261122T213323Z` (8 new cases) | `source_accepted_manifest` `4f4335db…` | `89c6c20d…` | per-user: `514c8adf…` (shared), `65621884…`, `1279c6aa…`, `9d693605…`, `47e7f6f5…`, `df40cae8…`, `e80a158e…`, `d12077f4…` | `595b51ce…`, `5741a329…`, `8b5496af…`, `e0511df8…`, `9b5acaaf…` (`prior_exports`) | the pinned index's, for the recordings it lists; otherwise `demo-train` |
| `training-only-new4-metadata94-20261125T222556Z` (4 new cases) | `b99bd423…` (with `56ffa22a…`) | `850d99a2…` | per-user: `e913920e…` (shared), `24a367d8…`, `e3331f29…`, `6e438a32…` | `09b973bd…`, `8b5496af…`, `5741a329…`, `9b5acaaf…`, `e0511df8…`, `d86ae5c3…`, `595b51ce…` (`previous_exports`) | per record (`sets`, no split) |

The 2026-11-22 package is laid out differently, and its pin says so: its case folders are under
`new-cases/` beside `judgment-metadata/` (not copied), they hold no `SHA256SUMS` (the package's
`file_sha256`, keyed `<folder>/<file>`, is the file list), the root `SHA256SUMS` also lists the ten
metadata archives, its records state no law (each recording's metadata states it) and no sets: the
sets are those `judgment-metadata/index.json` (pinned) states for the recordings it lists, the
others are `demo-train` members as in the comparison delivery, and each recording's record says
whether its sets were stated.

The package of 2026-11-25 is read the same way (file list `<folder>/<file>`, law from each metadata),
with two differences: each record states its sets but no split (the split is the sets' one), and names
no case folder (its folder is the one its file list names). It keeps its case folders under
`new-cases/`; its `metadata-updates/` archives (94 metadata-only updates of earlier recordings) are not
placed and not applied.

**Recordings left out.** Two pins leave recordings out of every output, each listed with its case, sets
and reason in `OVERLAY.json` (`built_from.left_out`), never read: the 2026-11-23 package's two case
archives that the producer's copy holds incomplete (`182-…-0002` truncated, `183-…-0003` missing; pinned
by zip name and the sha256 its `SHA256SUMS` states, every other archive still required and checked; the
two manifests only they hold are not pinned), and the 2026-11-21 export's 17 recordings whose sets name
no demo set (`full-train` only; `no_demo_set_left_out`), which no dataset reads. Its judgment metadata
(`judgment-metadata/metadata-01.zip`) is not placed; only its `index.json` is, for the sets.

The contract is pinned per recording manifest, never per delivery: a prior-contract manifest lists
the 129 atoms before c42 (the removed classes, the per-region grade and curvature); a per-user one
lists main's atoms but `sig.hand_signal`, and its road users carry `road_grade` and `road_curvature`.
Where the package states each recording's contract (`export_contract_generation`), it must be its
manifest's.

Also pinned: the root `SHA256SUMS` lists exactly the package's case archives and the index archive;
each case folder holds exactly the files its `SHA256SUMS` lists (as the package states them), each
with that sha256, beside its `README.md`; each metadata has the package's recording, case, law and
label (`label`, or `existing_signed_outcome` in the later exports), status `accepted`, a cell, and its
own manifest's sha256; each trace has the sha256 its metadata states; each package names exactly the
source manifests and earlier exports' package manifests listed above. Any other delivery is refused before anything is
written. The target ontology is checked as for the 1108 overlay.

**What it does.**

| Where | Change |
|---|---|
| per-user manifests, traces | every declaration kept, `st.grade`/`st.curvature` (`estimate:…`) included; an atom of main the manifest does not list is declared `absent`, but `sig.hand_signal` (none in these exports); a removed class atom split as below; each user's `road_grade`/`road_curvature` and class marks kept; a removed class in `unobserved_classes` split in place, in `classes` or elsewhere refused; a trace with nothing to change is placed byte for byte (hard-linked), its `trace_sha256` unchanged; `source` gets `+c42-per-user-v1-r9` |
| prior-contract manifests, traces | the migration of `delivery_1108_to_c42.py`, by its own functions (imported), applied to each recording manifest separately (one source each): the split, the unmeasured atoms (`tow_car`, `trimobile`, the new sign relations), `st.grade`/`st.curvature` declared `absent` with the structures' `grade`/`curvature` dropped, the `emergency_vehicle` ruling, the refusal rules, `sig.hand_signal` left unlisted, no `facts` key |
| manifest | `source` becomes the input source with `+c42-class-split-v5-r9`; `built_from` records the delivery, its pins, the package manifest's sha256, the input manifest's sha256, both scripts' sha256 and the target ontology's digests |
| layout | the training recordings go to `<out>`, the testing ones to `<out>-heldout` (only when the delivery holds any), each with its own index and sets, so a training delivery never lists a held-out recording; in each, `recordings.csv` lists its recordings; each case folder moves whole to `work/<its demo set>/<case folder>/`; `inputs/shared/manifest.json` is the migrated `458078ed…` manifest; for every set a recording of it belongs to, `sets/<set>/{manifest.json,scope.json,selection.json}` (the scope's `source_version` the package's source manifest sha256; each member with its set, split, all its sets and its status); the root files, which list every recording, are copied only into an output that holds every recording (their sha256 is recorded in each `OVERLAY.json`) |
| sets | the supplement's sets and split are kept as stated (`demo-train`/`full-train`, `demo-test`/`full-test`); the comparison delivery states none, and every recording is a `demo-train` (training) member, `sets_stated_by_producer` false in its scopes |
| `metadata.json` | `expected_label` and every label field (`judgment_sweep` included) kept as delivered; `trace_sha256`, `manifest_sha256` name the rewritten files; whether the label contract (`recorded.labels`) reads the label is recorded in `OVERLAY.json`, and the dataset builder decides |
| everything else | copied byte for byte; a video is hard-linked when the output is on the delivery's file system, else copied; each case folder's `SHA256SUMS` and `evidence/` keep the source's digests and labels |

`OVERLAY.json` at each output's root records the inputs and pins, the outputs written, each source's
manifest changes, the count of each change, the copied files that still name a removed class, and,
for its own recordings only, every recording's sets,
trace, manifest and metadata sha256 before and after, and the label contract's reading of its label.

**When it stops.** As the 1108 overlay for the vocabulary; also a set other than the four above, a
split that is not its sets', a recording in no demo set or in both, and a metadata label that is not
the package's. A label the label contract refuses does not stop it.

**What it does not do.** It adds no observation and no verdict, and decides no set: the dataset
builder decides what a training dataset takes (it reads only `demo-train`, and refuses a delivery
whose `recordings.csv` lists a recording of another set, which the split into `<out>-heldout` avoids). The road-user classes the source lists
(`motor_vehicle`, `bicycle`, `pedestrian`) are kept as its declaration under main's legal
classifications of those classes; whether the source's classification confirms the cited definitions
is not decided here.

### Metadata-only update

```
python pipeline/evaluation/overlays/delivery_published_to_main.py update <overlaid> <original> <update> <out>
```

**Input.** A training output this overlay wrote (`<overlaid>`, e.g. `published39-r9`), the delivery it
was built from (`<original>`), and the producer's metadata-only update (the 2026-11-22 package, pinned
as above, with the sha256 of its `package-manifest.json`, `judgment-metadata/index.json` and
`judgment-metadata/INDEX.json`). `<out>` is a new folder (`<overlaid>-m1`).

**What it does.** Every training recording of `<overlaid>` the update's index lists gets the update's
`metadata.json` (the producer's full canonical record, now with `judgment_measurements`), whose
`trace_sha256` and `manifest_sha256` are set to name the overlaid files; the label fields
(`expected_label`, `judgment_sweep`, `label_record`) are the update's, and every difference from the
overlaid record is listed by path. Every other file is placed byte for byte (traces and videos
hard-linked), so traces, videos, manifests and sets are those of `<overlaid>`; a set the update states
differently is recorded (`sets_stated_by_update`), never applied. An index entry naming a testing set
is skipped on the index alone, before its file is opened. `OVERLAY.json` is `<overlaid>`'s with a
`metadata_update` block (the pins, the counts of index entries applied, skipped and elsewhere, the
recordings updated, `partial` for the index's explicitly partial cases, unchanged, the label-field
changes, the fields added, removed or changed) and, per updated recording, its update status and the
label contract's reading of the new label.

**When it stops.** A pin that does not hold; an `<overlaid>` that is not this overlay's training
output of `<original>`; for a covered recording, an original trace sha256 the update states (index,
metadata, provenance) that is not the original delivery's (its package and its file) or the one the
overlay recorded, a manifest sha256 that is not the original's, a metadata file without the sha256
the index states, a change of `recording_id`, `case_id`, `law_id`, `cell_id`, `delivery_layout` or
`status`, or a training recording the update puts in a testing set.

**The atom-only layout (2026-11-23).** The same command reads an update laid out as
`ontology-atom-metadata-delivery-v2`: a folder of `README.md`, `index.json` and `metadata-all.zip`
(each recording's metadata at `cases/<case>/<recording>/metadata.json`), pinned by the sha256 of all
three (`ATOM_UPDATES`). Only the four fields it states are taken (`judgment_measurements`,
`judgment_measurement_windows`, `judgment_measurement_unresolved`, `provenance`); any other field the
update states otherwise than the overlaid metadata stops it. Each covered recording's metadata is read
from the archive by its one member name (its folder must hold nothing else), never by extracting the
archive, and an index entry naming a testing set is skipped before any member is read. Where
`<overlaid>` already carries a metadata update (e.g. `published39-r9-m1`), that update is superseded,
not stacked: the overlay's own record and each metadata file the earlier update replaced are rebuilt
from `<original>` and must have the sha256 the earlier update recorded, so `<out>` is
`<overlay output> + this update` (`metadata_update.base` records the output it was rebuilt from and
the update superseded).

## `intake.py`: per-parser post-processing

```
python pipeline/evaluation/overlays/intake.py --profile carla <delivery>... [--library DIR] [--jobs N] [--min_free_gb 40] [--suffix S]
cd pipeline/traffic-spec-agent && python -m recorded.dataset build <delivery>-carla <dataset>
```

**What it is.** Our own post-processing of a parser's training deliveries, decided by the operator once
per parser and never asked of the data producer. Unlike the overlays above it adds knowledge. A parser
is a named profile (`Profile` in `PROFILES`): its name (the output's suffix unless `--suffix` names
another), its version (the suffix its manifests' `source` gets), the manifest `source` strings it
accepts, its rule, the signals its drivers never give and its scene assumption aliases. A later parser (a
real-world source) gets a profile of its own; CARLA is the only one now.

**The CARLA profile** (`carla`, version `carla-intake-v9`; operator, 2026-11-24, 2026-12-01, 2026-12-09 and 2026-12-17). Post-processing follows
each recording's own manifest, with no audit of the data and no evidence pooled across recordings or
deliveries. Of the atoms a manifest declares `absent`:

| group | rule | result |
|---|---|---|
| membership atom | a road-user class (`ru.<class>`), structure kind (`st.<kind>`) or device kind (`dev.<kind>`) of this tree's ontology, not abstract | `exact`; removed from every road user's `unobserved_classes` and every structure's and device's `unobserved_kinds` in the traces read under that manifest |
| value attribute | `kin.gear`, `kin.engine_running`, `env.civil_time`, `ru.occupant_count`, `ru.unladen_mass`, `ru.rider_posture`, `st.curvature`, `st.grade`, `st.sight_distance`, `st.sight_along_way` | kept `absent`: "not modelled" gives no value |
| abstract kind | `st.travel_region` | kept |
| state not given | see below | `exact`, the value for none written |
| other | any other atom that is not a membership atom | kept, listed as beyond the lists |

A kind newer than the CARLA manifests (`UNLISTED_ABSENT`: `st.ramp_lane`) that a manifest does not list
is converted like a membership atom it declares absent, and listed apart (`converted_unlisted`). Any
other atom of this tree's ontology that the manifest does not list is not touched (the dataset builder
declares it absent, so it reads unknown) and is listed as unlisted. Our CARLA data declares what CARLA
does not produce as not present even if a later CARLA could produce it.

**States not given** (operator, 2026-12-01; `NOT_GIVEN`). A CARLA road user never gives a hand signal,
sounds a horn or a siren, applies a compression brake, opens a door or lights a warning lamp, and is
never disabled; a CARLA device governs no sidewalk, parking space or crosswalk by a record of its own.
Where a manifest declares such an atom `absent` or does not list it (no r9 manifest lists
`sig.hand_signal` or `dev.governs_crossing`), it is declared `exact` (added at the end of the atoms when
unlisted), and every road user (or device) of every scene that does not state the field is given the
ontology's value for none:

| atom | field written | value |
|---|---|---|
| `sig.hand_signal` | `users[].sig.hand_signal` | `no_signal` ("no arm signal given") |
| `sig.horn`, `sig.siren`, `sig.compression_brake` | `users[].sig.horn`, `.siren`, `.compression_brake` | `false` |
| `sig.door_open`, `sig.warning_lamp` | `users[].sig.doors_open`, `.warning_lamps` | `[]` |
| `ru.disabled` | `users[].disabled` | `false` |
| `dev.governs_sidewalk`, `dev.governs_parking_space`, `dev.governs_crossing` | `devices[].governs_sidewalk`, `.governs_parking_space`, `.governs_crossing` | `[]` |

A value the trace states is kept, and a manifest that observes the atom keeps its status and gets no
field written. The verifier's intake does the same.

**Attributes not given** (operator, 2026-12-17; `ATTRIBUTES_NOT_GIVEN`). A CARLA signal head is never
covered: every device of kind `traffic_signal`, in every scene, that does not state `uncovered` is given
`true`, whatever the manifest declares (`dev.traffic_signal` is a device kind, not a state). A value the
trace states is kept. The verifier's intake does the same.

**Assumption aliases** (operator, 2026-12-01; `ASSUMPTION_ALIASES`). The generator states a scene's
assumptions under its own catalogue ids; two of them mean, with the same polarity, what ids the rules
read mean: `asm.way_within_business_or_residential_district` is `asm.business_or_residential_district`,
and `asm.way_outside_business_district` is `asm.outside_business_district`. Every scene whose
`assumptions` list holds a generator id and not its alias gets the alias right after the generator's
entry, with the same value; the generator's entry is kept, an alias already stated is left as it is,
and a scene that does not state the generator id is not touched. A generator id may have several
aliases (operator, 2026-12-08): both district ids are also `asm.inside_business_or_residential_district`,
added after the generator's entry in table order. The verifier's intake applies the same aliases, and
its tests check that the two profiles agree.

**Intention and fact aliases** (operator, 2026-12-03; `INTENT_ALIASES`, `FACT_ALIASES`), kept with the
assumption aliases. The generator's declared intention `int.left_turn` is `int.turn_left`: in every
intent record whose `values` hold the generator id and not its alias, the alias is added right after
the generator's value, with the same value. The travel group's fact `fact.same_travel_group` is
`fact.travelling_in_same_organized_group`: after every record of it (written by the intake or stated by
the trace) whose subjects the scene states no record of the alias for, a record of the alias with the
same subjects and value is added, after the travel group is written; and every manifest whose `facts`
lists the generator id lists the alias too. The generator's entries are kept, and the verifier's intake
applies the same aliases.

**Lanes leaving the map** (operator, 2026-12-09; `OFFMAP_EXITS`). The generator writes
`enters_intersection` on the lanes that approach an intersection and leaves the key out elsewhere, and
a scene holds the map cut off at its edge. A lane whose entrance end lies at the map edge enters none of
the scene's intersections: in every scene, a structure of kind `lane` or a kind refining it whose `lane`
states a `direction` and `leads_to` `[]` and no `enters_intersection`, and which has a boundary, is given
`enters_intersection` `null` when its entrance end (the end it is travelled towards: the middle of the
strip's joining edge further along the direction, or the centre of the farthest points of any other
boundary) lies more than 20 m from every intersection polygon of the scene (or the scene has none) and
within 2 m of the box around every structure's boundary and position. A key the scene states is never
changed, a one-way roadway or other carrier is not touched, and the record lists the lanes given null per
recording. Core reads null as entering none. The verifier's intake does the same (its package's
`kinds.json` names the lane kinds).

**Travel group** (operator, 2026-12-01; `GROUP_RECORDS`, pipeline side only). The declared fact
`fact.same_travel_group` of two road users is that they are members of one organized group travelling
together (a caravan, a motorcade, a convoy). The generator records such a group in the variable
assignment `caravan_membership` (kind `world_setup`: `members` by role, `ordering_front_to_rear`,
`outsider_becomes_member`), in `evidence/accepted_case_definition.json` and in `metadata.json` (under
`published_record` or `acceptance.definition`); every copy present must agree, or nothing is written.
At the trace's first scene the road users occupying the subject's lane (a lane or a kind refining it;
the subject occupying exactly one, every road user's occupancy observed) are ordered front to rear
along the subject's heading and matched in order to the roles; the fact is written only when their
count is the record's and the subject is at the role `ego`, and otherwise the intake record names the
reason. Every scene then gets, for each ordered pair of distinct road users present,
`{"id": "fact.same_travel_group", "users": [a, b], "value": ...}`: true for two members, and, only
when the record says an outsider does not become a member, false for a member and any other road user.
A pair the scene already states is left as it is, and the recording's manifest lists the fact in its
`facts` (Core drops a fact the manifest does not list). The verifier's intake gets no metadata and does
not derive it.

**Input.** The pipeline's delivery layout as the published-delivery overlay writes its training output
(`OVERLAY.json` with split `training`), every recording an accepted `demo-train` member under
`work/demo-train/`. Every manifest's `source` must be one of the CARLA generator's capability manifests
as the overlay writes them (`traffic-spec-source-capabilities` or `traffic-spec-source-capabilities-v11`,
then `+c42-class-split-v5-r9` or `+c42-per-user-v1-r9`), or one of them with `+carla-intake-v9` (its own
output, left unchanged); any other source, a real-world one included, is refused before anything is
written. Each delivery named is processed on its own.

**What it writes.** `<delivery>-carla` (or `<delivery>-<suffix>`): every manifest (each recording's, the
shared one, each set's) converted by its own rule, `source` + `+carla-intake-v9`; every trace with the
classes and kinds its own manifest converts out of the unobserved lists, the assumption aliases added
the value for none given to every road user and device stating no state not given, and the travel
group's facts added, the lanes leaving the map given `enters_intersection` `null`, nothing else changed (numbers keep their text; written
compact); each `metadata.json` with its `trace_sha256` and `manifest_sha256` naming the written files;
videos hard-linked, every other file copied; `OVERLAY.json` the input's with an `intake` block (the
profile and its lists, the tool and its sha256, the ontology's digests, the input's `OVERLAY.json`
sha256, per manifest group the converted (unlisted ones apart), excepted and unlisted atoms and the states declared not given,
per recording its digests before and after, the entries removed from each list, the scenes given each
alias, the lanes given `enters_intersection` `null`, the entity entries given and already stating each
state not given, the travel group (its lane,
tracks by role, the road users given false, entries written and already stated, or why none), and the
totals).

**When it stops.** A profile whose lists name a membership atom or an atom the ontology lacks; a source
outside the profile; a recording outside `demo-train`; a trace or manifest whose sha256 is not its
metadata's and the input record's; a class or kind the recording's manifest converts that its trace
lists positively (a user's `classes`, a structure's or device's `kind`); an existing output; less than
`--min_free_gb` free after the estimated write. Run on its own output it changes no trace, manifest or
metadata.

It replaces `carla_sim_absent.py` (`carla-sim-absent-v1`, never on main), which read every delivery
together and kept an atom `absent` wherever another manifest observed it.
