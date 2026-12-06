"""Migration and layout overlay: the producer's published exports (layout
`canonical-recording-links-v1`, one folder per case) — the 39-recording comparison delivery of
2026-11-17, the 26-recording supplement of 2026-11-19, the 39- and 25-recording exports of
2026-11-20 and the 29-recording export of 2026-11-21 — each rewritten on its own so that it decodes
under main's ontology and is read by `recorded.dataset build`, with no observation added and none
removed but the grade and curvature a prior-contract source wrote per region.

    python pipeline/evaluation/overlays/delivery_published_to_main.py <delivery> <out> [--library DIR] [--jobs N]

Reason: the recordings of the prior contract name the two road-user classes c42 split and the
per-region grade and curvature main no longer reads, and every delivery is laid out one folder per
case rather than as a restored delivery, so neither main's decoder nor the dataset builder reads
them; the overlay is the one deterministic step, outside the pipeline and before `recorded.dataset
build`, that gives each a new source version in main's vocabulary and the builder's layout.

Each recording manifest is pinned with its contract, decided per manifest, never per delivery (the
exports of 2026-11-20 hold both, and state each recording's contract, which must be its manifest's):
- `per_user`, main's contract: each road user's `road_grade` and `road_curvature` and the manifest's
  `st.grade` and `st.curvature` declarations are kept as the source wrote them. Only what still
  differs from main's ontology changes: an atom main has and the manifest does not list is declared
  `absent`, but `sig.hand_signal`, which stays unlisted as the source left it; a removed class atom
  becomes its two parts with its `absent` state; in a trace, a removed class in `unobserved_classes`
  becomes both of its parts in place, and a removed class in `classes` or anywhere else in a scene
  stops the overlay. The class marks the source wrote (`tow_car`, `trimobile`, `emergency_vehicle`
  included) are its own under main's contract and are kept. A trace with nothing to change is placed
  byte for byte (hard-linked when the output shares the delivery's file system), so its metadata's
  `trace_sha256` stays the source's; `source` becomes the input source with `+c42-per-user-v1-r9`;
- `prior`, the earlier contract, migrated as follows.

What it changes, and nothing else:
- for a prior-contract manifest, the vocabulary, by the migration of `delivery_1108_to_c42.py`
  (imported, not copied), applied to each such recording manifest (one source per manifest):
  each removed class atom becomes its two parts with its `absent` state, the atoms main has and the
  source never measured are declared `absent`, `st.grade` and `st.curvature` are declared `absent`,
  `sig.hand_signal` stays unlisted as the source left it, `source` becomes the input source with
  `+<overlay id>` and `built_from` records the delivery, its pins, the input manifest's sha256 and
  contract, the rulings applied, both scripts' sha256 and the target ontology's digests; in every
  trace, per road user, a removed class in
  `unobserved_classes` becomes both of its parts in place, a classified user gets `tow_car` and
  `trimobile` in `unobserved_classes`, a listed `emergency_vehicle` moves to `unobserved_classes`, and
  each structure loses its `grade` and `curvature`; a removed or predated class in `classes`, a
  removed class anywhere else in a scene, or a road user already carrying `road_grade` or
  `road_curvature` stops the overlay;
- the layout: the training recordings go to `<out>` and the testing ones to `<out>-heldout` (written
  only when the delivery holds any), so a training delivery never lists a held-out recording. In each,
  `recordings.csv` lists its recordings; each case folder moves, whole, to
  `work/<its demo set>/<case folder>/`; `inputs/shared/manifest.json` is the migrated manifest of the
  pinned shared source; and for every set a recording of it belongs to, `sets/<set>/` holds that
  manifest, `scope.json` (the set, its split, the pinned package source manifest sha256 that tells
  the delivery apart as `source_version`) and `selection.json` (each member with its set, split, every set it belongs to,
  and the status its metadata states). The sets are the producer's: the supplement and the later
  exports state each recording's sets and split, which are kept as stated; the comparison delivery states none, and
  every recording of it is a `demo-train` (training) member, as its first overlay read it. The
  delivery's root files list every recording, so they are copied only into an output that holds every
  recording; each output's `OVERLAY.json` records their sha256 either way;
- the labels are kept as delivered, with every label field (`judgment_sweep` included): the metadata's
  `expected_label` must be the label the package states; whether the label contract
  (`recorded.labels`) reads it is recorded per recording and decided by the dataset builder, never
  here;
- every recording's `metadata.json`: `trace_sha256` and `manifest_sha256` name the written files;
- every other file is copied byte for byte (a video is hard-linked when the output shares the
  delivery's file system, otherwise copied); the case folders' own `SHA256SUMS` and evidence keep the
  source's digests and vocabulary.
`OVERLAY.json` at each output's root records the inputs and pins, the outputs written, each source's
manifest changes, the counts of each change and, for its own recordings only, every recording's sets,
digests before and after, and the label contract's reading of its label (`null`, or the reason it
refuses it).

It is pinned: the delivery is one of `DELIVERIES`, told apart by the source manifest sha256s its package names;
its root `SHA256SUMS` (whose sha256 is pinned, which lists exactly the package's case archives and its
index archive with the sha256 the package states), each case folder (exactly the files its
`SHA256SUMS` lists, as the package states them, each with that sha256, beside its `README.md`), every
recording manifest's sha256, source and contract, each recording's stated contract where the package
states one, each trace's sha256 equal to the one its metadata states, every source manifest sha256 the
package names, and the sha256 of every earlier export's package manifest it names, are checked
before anything is written. The target ontology is the one `delivery_1108_to_c42.py` is pinned to.
Each output is built once, into a new folder; the dataset builder decides what a training dataset
takes from it. The package of 2026-11-22 holds its case folders under `new-cases/` (no per-case
`SHA256SUMS`: the package's file list, keyed `<folder>/<file>`, is checked instead), states no law in
its records (each metadata states it) and no sets: a recording its pinned judgment-metadata index
lists has the sets the index states, any other is a demo-train member, and each record says which.
The package of 2026-11-25 is checked the same way, but states each record's sets with no split (the
sets' split is taken) and names no case folder (a record's is the one folder its file list names); it
holds its case folders under `new-cases/`, and its metadata archives are not placed. Where the pin
says so, a recording is left out of every output and listed with its case, sets and reason in
`OVERLAY.json`'s `built_from.left_out`: one whose case archive the pin names as incomplete (its folder
absent, every other archive still required; the 2026-11-23 package) and one stating sets of no demo set
(the 2026-11-21 export's full-train-only recordings). The root files then list recordings no output
holds, and are not copied.

    python pipeline/evaluation/overlays/delivery_published_to_main.py update <overlaid> <original> <update> <out>

The update mode applies the producer's metadata-only update to a training output this overlay wrote
from `<original>`: each recording the update's index lists gets the update's metadata, with
`trace_sha256` and `manifest_sha256` naming the overlaid files; every other file is placed byte for
byte (traces and videos hard-linked), so traces, videos, manifests and sets stay the overlaid
output's. An index entry naming a testing set is skipped before its file is opened. It is refused
unless the update's package, index and per-recording metadata hold their sha256, the original trace
sha256 the update states is the original delivery's and the one the overlay recorded, the manifest
is the original's and the identity fields are unchanged. `OVERLAY.json` records the pins, every
recording updated (the index's explicitly partial ones marked `partial`) or unchanged, each label
field's change by path (the update's version is taken), each other field added, removed or changed,
and each set the update states differently (recorded, never applied).

An update laid out as `ontology-atom-metadata-delivery-v2` (a folder of `README.md`, `index.json` and
`metadata-all.zip`, each recording's metadata at `cases/<case>/<recording>/metadata.json` in the
archive; one of `ATOM_UPDATES`, told apart by its index's sha256) is read by the same command. Only
the fields `ATOM_UPDATE_FIELDS` (the measured values, their windows, what was left unresolved and
their provenance) are the update's: any other field it states otherwise than the overlaid metadata
(`trace_sha256` and `manifest_sha256` read as the original delivery's) is refused. A recording's
metadata is read from the archive by its one member name, never by extracting the archive, and an
index entry naming a testing set is skipped before any member is read. The base is the overlaid output
as this overlay wrote it: where `<overlaid>` already carries a metadata update, that update is
superseded, not stacked: its record and each metadata file it replaced are rebuilt from the original
delivery and must have the sha256 the earlier update recorded, so the output is the overlay's output
with this update alone, and `OVERLAY.json` records how the base was obtained.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import os
import shutil
import sys
import zipfile
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import delivery_1108_to_c42 as split  # noqa: E402  (puts the pipeline on sys.path)
from recorded import labels  # noqa: E402
from recorded.dataset import CSV_FIELDS  # noqa: E402

OVERLAY_ID = split.OVERLAY_ID
LAYOUT_IN = "canonical-recording-links-v1"
PACKAGE, SUMS = "package-manifest.json", "SHA256SUMS"
CASE_EXTRA = {"README.md", SUMS}
VIDEO = "video.webm"
#: the sets a recording may belong to, and the split of each
SET_SPLIT = {"demo-train": "training", "full-train": "training", "demo-test": "testing", "full-test": "testing"}
DEMO_SETS = ("demo-train", "demo-test")
#: the suffix of the folder beside the output that receives the testing recordings
HELD_OUT_SUFFIX = "-heldout"
SOURCE_V0 = "traffic-spec-source-capabilities"
SOURCE_V11 = "traffic-spec-source-capabilities-v11"
#: a recording manifest's contract: `prior`, the per-region grade and curvature and the two removed
#: classes (migrated by `delivery_1108_to_c42.py`), or `per_user`, main's per-user `road_grade` and
#: `road_curvature` (kept as the source wrote them)
PRIOR, PER_USER = "prior", "per_user"
#: the source suffix of a migrated manifest, by its contract
SOURCE_SUFFIX = {PRIOR: OVERLAY_ID, PER_USER: "c42-per-user-v1-r9"}
#: a package record's statement of its recording's contract (`export_contract_generation`)
STATED_CONTRACT = {"prior contract: accepted as delivered; not migrated to per-user road profiles": PRIOR,
                   "current contract: per-user road_grade and road_curvature": PER_USER}
MANIFEST_V0 = "458078edb84cc4d865ff67a3817dc4954e9300f08ac62ad0f94654e9f803e7b6"
MANIFEST_V11 = "d87f9f1fc33099dc536be4941f699519622592492180d39fa1fde05387739510"
#: the prior contract, `kin.yaw_rate` declared by another estimate class
MANIFEST_V0_YAW = "ef7693f67e13e20b891d9892afc4797b32905b0f224a65505929004ac431a7d3"
#: the per-user contract: the plain manifest, then those declaring `ru.trailer` and
#: `ru.vehicle_combination` by an estimate class, and those adding a `measurement_provenance`
MANIFESTS_PER_USER = ["f60591a6beffbf8f099fe55d7b917f8f34f0ceaf87447fe0c242834b055c50d8",
                      "fa29fcbd357e445cf29a95361a6f14b40bc24f9c0b1dfacd5410ce57a0be472b",
                      "7b9b1f064bcf0ebce2d47b356abf6001b47da5185858955129450e87f1b7135f",
                      "134d056f86102d6baa1691bb6983d1e80c077029cd417ffd53b19a3ec19802d8",
                      "513fe91725f00b16fe1d74af21cc815c4eacc2d5eccc7d25a06b497a3acacdc8",
                      "809c310c4ed82af3bc03e25ac54d1ff4bb33827650780d3d1508412e3b213293",
                      "4e64053033bbc95fa8bea6ca50de600173e6e0d4d2854dbca094ae988721b16f",
                      "9f92becfdfeb00e47d2014db0b1c96b889035470d3274ce879a94c85124d9075"]
PACKAGE_39 = "595b51ceb93568072974e2d41c87da53752fe941f481cf90f7cb4574b4351461"
PACKAGE_26 = "5741a329d4174b7bce4c62ef72f474f9dc59587c3a3095a048a8413ef9ab9d2a"
PACKAGE_NEW39 = "e0511df88a50c7715c9499b433cfeb09b791fcd33cdeb3b98b685a29f3dd7da2"
PACKAGE_NEW25 = "8b5496af460ef5a8b10fbab6a8739bba0b16c8351641ccad70293fead811d447"
PACKAGE_NEW29 = "9b5acaaf2459c07b2b716054734d8fb113cc551dce10e35e1df24051119dfe42"
PACKAGE_NEW8 = "d86ae5c33e4826ec234eeb3bd39592588653c06bf80aedf4ca3b5e5d6f458928"
PACKAGE_NEW17 = "09b973bde1111f0115cfd5f7d26e992512fe709b963a0cee4675b041443d137f"
SOURCE_MANIFEST_V77 = "2fdb59c7d74e389e4845c64a4f317428608be20e5f675ac285ab98869fd4eaf6"
#: the 2026-11-22 package's eight recording manifests, each main's per-user contract
MANIFESTS_NEW8 = ["514c8adf0977134d93f4734eb5a68497547c9cdee0bfd8362aea6908b066d0d3",
                  "65621884cd00585bcabbf3030518d06bd8af85ee8acc2a9d3743b96e566ef6df",
                  "1279c6aa7f714aad5888decef34bc031c6d736e9b4d525750b351d6e3d73db80",
                  "9d693605e2fa2dbb138485240ff8abd893fbc5f32cce733ede6adccf4e1863f0",
                  "47e7f6f59c69dec9863659e6c9e0f1c6e1f733e041462bc59d36ac35c24bddf2",
                  "df40cae83cd13f3d9d774fa513eeb2d2c4f6002f7be308c28217fbeacd56c7f8",
                  "e80a158e020217ef5f668d41855a5bdfc5eedd663d474adad911a3355d2e552e",
                  "d12077f46387833cd31259f0a4c9a1865d0938a031be3dabc0ff3907f25d27ba"]
#: the 2026-11-25 package's four recording manifests, each main's per-user contract
MANIFESTS_NEW4 = ["e913920eb6781c449da89037134c4ac9bdb1844239f3cfef9c1a7457da7fbaf6",
                  "24a367d8cf8139af2beb42991ff6cdbdc36cc9034218a75928ce94af2f3d8772",
                  "e3331f2949264e6208df028060d212702fc15f33095171f679b8c9df939be91c",
                  "6e438a32f2ab55af531853a339d7544e6287b0cae781a48344b3878e8325aaca"]
#: the 2026-11-21 package's recording manifests but the one it shares with the 2026-11-22 package, each
#: main's per-user contract
MANIFESTS_NEW29 = ["0fb5b3390b7e95595d8cff866cbde2a05568f4466b1a5516b391658494f509b1",
                   "0bc6454f275487c87e912da508ce0f24d43e322a05db5c6fb2fd913ae92cc68d",
                   "f29faeecc2f97d0b27bd0dfef4ca51ce5d7f86bca43246bfa975fc14fbbb9b0c",
                   "cb10cbdc128cc2e07f1b4cdc3ab425dd819704b9b2933ac68ced1ee0fc8e4bb2",
                   "76df5107395bf7cab4a26cfdd197c1c41fcf3c6f7ee2557d40d3a46262a1e255",
                   "9b054d2ebfe8ee2dc52689e522234597b382308374ab6d5ec4247f31b08e4fda",
                   "a934547ccc64e57c4c84e428404d21bcf2fecc0af2fd3b85915f65bffd55dfa6",
                   "ab770e6a2505bb1e105f25cd839e5030f4e7c10377921c335906a99868a5aec1",
                   "d90da0df3d6222b55871e51a69ebcb5ee8b2b14d2cdeb14b4aa94809b85c8733",
                   "3d85d9a0390076c7fb56eda3bcd729a721c14ecbd6cf411ddb520df5934f3b3d",
                   "26163bf2352b18a6c1b0190ca318037ca0e33bb557aa5265dfeb457799348dd7",
                   "df3050247266fbd82d02ee4b2b3fe8edb6724fc0d6acbe017cabffc8fabe93a3",
                   "ff1be3ca52d2dc1823ae0ea034b6aac35627780843e154a1ba236aec706682dc",
                   "c4275808907a68a53eba258b08012ecee6a0b98f9ef30a91486664b0e66648ae",
                   "e07a4ac0893fbf56ed845059fa9310f1c404d50f2238a8e463574fd15a9d7216",
                   "3d87b0991d0da1bf2ec029bd58c056188791aefe2566509eb741d6cbf24612f8",
                   "17308dd6a114eaa40bbb95af25f85293d1aee5b36c40df2c549bdd21d73ac03d",
                   "16f6be7d76fd9d7e535c7dd9ed9fadef489cb0f56e9bf1a51476f608280906e6",
                   "bb64070076a270ab6dac7e452672635c71ee9d6bf5263c3937f36ebb395175fa",
                   "91c88bed81ebeaa5fa5ff5b6130f199951fc720ce1e7970871f6424976c97b9b",
                   "51372baa78f8d0e1222386ac2200d6466dc3c420bb2f624ec7e277385eba1769",
                   "ddf3439eed0787b347feb9de208189983952254b18c9be56739420e268d8d083",
                   "b1d562165a3b9a06bf67b4f84f85675a9c8a3811bab513685f24a4946c67b177",
                   "237833d254437212eb824bb6e5d98c9f371978dd770c8e5b3998b203b5fc8153",
                   "d767fbe8e7583c558d60cf67f8c3d8a43609e03fe03f16a9d696814844f9f12a",
                   "827e9049577755db431dee3e7920c74a0a3bc013ea5f5fad8ec798155e853d79"]
#: the 2026-11-23 package's recording manifests in its delivered archives but the one it shares with the
#: 2026-11-20 exports, each main's per-user contract
MANIFESTS_NEW17 = ["48f5d1bd23bd9323c1ec3d094a879c9199c14c8f38d0388efa25a787a526ec4a",
                   "f9cac526364f29643adf10b205dc096e2f40784298811d865a8b188b00169380",
                   "934478f095a3e87b53d3c6e93b1d72d41535e9e35568eb93330fec620492aedc",
                   "f12f4bf6716e595800085624cb490263693ea4e752fe8d4f187953bb0425a9ba",
                   "59ad8b33f79b8be702d6aa23ae8342019ced32aee962a97e12aebe9a88d4ef37",
                   "12853b3d58ab7c013d467456f97a25ea90f70e44d5c82693cb3726110f234521",
                   "4723106ee12cbdbd2dd509e7245b7a5d1c9e4a70cb178c728a861de0974c13f9",
                   "ea316de8a1c1972859cae743ef32591438ed00f785beb8322e280d5f6191c081",
                   "4ecddf3b6c68cb05b4428e6714aded1feca4c51634a05e460d9083990aa49da9",
                   "2341c4065871ce17c7b7f5bc62c9937a390dd7b0c79684d6d4737ef77c4a89ca",
                   "851ae64b0b2e736b89296be878b0699e032f8078faf7897888c18ff53e8355d0",
                   "e687c594abf17003958daa3ca99e8047fbe2e1351b4f2ee783cd0d135941cbb2"]
#: the 2026-11-22 package's index of its judgment-call metadata, and the one-entry list beside it
UPDATE_INDEX, UPDATE_INDEX_LIST = "judgment-metadata/index.json", "judgment-metadata/INDEX.json"
#: the label fields of a recording's metadata, compared field by field when an update replaces it
LABEL_FIELDS = ("expected_label", "judgment_sweep", "label_record")
#: the metadata fields an update must leave as they are
IDENTITY_FIELDS = ("recording_id", "case_id", "law_id", "cell_id", "delivery_layout", "status")
#: the producer's metadata-only updates in the layout `ontology-atom-metadata-delivery-v2`, keyed by
#: the sha256 of their `index.json`: every file of the folder with its sha256 and the entries the index lists
ATOM_INDEX, ATOM_ZIP = "index.json", "metadata-all.zip"
ATOM_UPDATES = {
    "0bc64e908fe4d9f367722723fc512720b4cf906a3cc0d9827d850cea89aadf31": {
        "name": "metadata-atom-only-v1-20261123", "format": "ontology-atom-metadata-delivery-v2",
        "files": {"README.md": "deaa04815dd7d13e91329d3fe10ce3f65e333a57eca1d8b7804b0613650e95d7",
                  ATOM_INDEX: "0bc64e908fe4d9f367722723fc512720b4cf906a3cc0d9827d850cea89aadf31",
                  ATOM_ZIP: "0a9c557a9d30ebf330bbd38121fae5e111b7e56a2c6de3af7d68412b5460ec05"},
        "recordings": 102},
}
#: the metadata fields an atom-only update states: the measured values, their windows, what it left
#: unresolved and their provenance
ATOM_UPDATE_FIELDS = ("judgment_measurements", "judgment_measurement_windows", "judgment_measurement_unresolved",
                      "provenance")

#: the deliveries this overlay is written for, keyed by the package source manifest sha256 that tells
#: them apart (the scopes' `source_version`). `source_manifests`: every source manifest sha256 the
#: package names, in its order (one `source_manifest_sha256`, or the list `source_manifests`);
#: `prior_exports`: the sha256 of every earlier export's package manifest it names; `manifests`: the
#: recording manifests each may hold (sha256 → (source, contract)); `shared`: the one written as the
#: shared manifest; `sets`: "record" where each package record states its sets and split, "record_sets"
#: where it states its sets alone (the split is theirs), None where the package states none (every
#: recording demo-train); `label`: the package record's label key;
#: `contract`: the package record's key stating its contract, None where the package states none;
#: `incomplete`: the case archives (zip → the sha256 the package states) whose copy is incomplete, their
#: recordings not delivered; `no_demo_set_left_out`: a recording stating sets of no demo set is left out.
#: A recording left out is not read, and `OVERLAY.json` lists it with its case, sets and reason.
DELIVERIES = {
    "5e1d041ab99cef7ebf0246a6e34d03b94de5ebc3addb2dd26179b272abf1c538": {
        "name": "published39-20261117",
        "source_manifests": ["5e1d041ab99cef7ebf0246a6e34d03b94de5ebc3addb2dd26179b272abf1c538"],
        "root_sums_sha256": "ef85d397a7893e77b2ff7ff6ddc9b2a7a5e857b68ff7441d2f0a441fad958fcd",
        "index_zip": "00-INDEX.zip", "root_files": [PACKAGE, SUMS, "README.md", "comparison-groups.md"],
        "manifests": {MANIFEST_V0: (SOURCE_V0, PRIOR)}, "shared": MANIFEST_V0, "sets": None, "label": "label",
        "contract": None, "prior_exports": []},
    "40431737732fb62fc0e45fa4072185189a1fe9d000d5d79e0da247a84b435f35": {
        "name": "new26-after-original39-20261119",
        "source_manifests": ["40431737732fb62fc0e45fa4072185189a1fe9d000d5d79e0da247a84b435f35"],
        "root_sums_sha256": "044f3360451b5fb20377cfd5ae2e10b9eeb3cf47040214adeb5b1476720e9877",
        "index_zip": "00-INDEX-new26.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "manifests": {MANIFEST_V0: (SOURCE_V0, PRIOR), MANIFEST_V11: (SOURCE_V11, PRIOR)}, "shared": MANIFEST_V0,
        "sets": "record", "label": "existing_signed_outcome", "contract": None, "prior_exports": [PACKAGE_39]},
    "2e4793ac4c7946e01ddffa81d730d30a61dfe31c42143fb81372c66516718353": {
        "name": "new39-after-previous65-20261120",
        "source_manifests": [SOURCE_MANIFEST_V77, "2e4793ac4c7946e01ddffa81d730d30a61dfe31c42143fb81372c66516718353",
                             "4f0f76af608894f703c2605b2bdd17c63308cbc3ce5aff0385df78e59b8fda9d"],
        "root_sums_sha256": "550682024fc7b4531097a8678282ad0a497c0f6299242eff603e08aed1396552",
        "index_zip": "00-INDEX-new39.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "manifests": {MANIFEST_V0: (SOURCE_V0, PRIOR), MANIFEST_V0_YAW: (SOURCE_V0, PRIOR)}
        | {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_PER_USER[:6]},
        "shared": MANIFESTS_PER_USER[0], "sets": "record", "label": "existing_signed_outcome",
        "contract": "export_contract_generation", "prior_exports": [PACKAGE_39, PACKAGE_26]},
    "7b6ce5385e73120629d0b488cebf865d25412f68a833e96466c057352a8ccf58": {
        "name": "new25-after-previous104-20261120",
        "source_manifests": [SOURCE_MANIFEST_V77, "7b6ce5385e73120629d0b488cebf865d25412f68a833e96466c057352a8ccf58",
                             "a8b0ce41ae17449f506b55df15b9f2c46cbdea478f67574fda250b3cf32caf8c"],
        "root_sums_sha256": "9430c26add9a004bc0b59a9f43f988834a75769c6ec5e4278b0c362adb3997e2",
        "index_zip": "00-INDEX-new25.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "manifests": {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_PER_USER[:3] + MANIFESTS_PER_USER[6:]},
        "shared": MANIFESTS_PER_USER[0], "sets": "record", "label": "existing_signed_outcome",
        "contract": "export_contract_generation", "prior_exports": [PACKAGE_39, PACKAGE_26, PACKAGE_NEW39]},
    "7313aeb5dac28ccb14efaf3771442f2daea66a6dffaef4e92fe04042d566486f": {
        "name": "new29-after-previous129-20261121",
        "source_manifests": [SOURCE_MANIFEST_V77, "7313aeb5dac28ccb14efaf3771442f2daea66a6dffaef4e92fe04042d566486f",
                             "ed65e2c922585b6594fb4ac6327361a2bea4ab7c209c18a10de3c89f172f2bda"],
        "root_sums_sha256": "4595fdb1b5c70a030331ca18a4b576ea2ea8ec15aa08d6507eb81c678505e220",
        "index_zip": "00-INDEX-new29.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "manifests": {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_NEW29 + MANIFESTS_NEW8[:1]},
        "shared": MANIFESTS_NEW8[0], "sets": "record", "label": "existing_signed_outcome",
        "contract": "export_contract_generation", "no_demo_set_left_out": True,
        "prior_exports": [PACKAGE_39, PACKAGE_26, PACKAGE_NEW25, PACKAGE_NEW39]},
    # the 2026-11-22 package: its case folders under `new-cases/` (no per-case SHA256SUMS, the
    # package's file list keyed `<folder>/<file>`), beside `judgment-metadata/`, which the update
    # mode reads; sets stated only by the pinned index, for the recordings it lists; its records
    # state no law, which each recording's metadata states
    "4f4335db63086202ad498b7e0dc8a0d7e490f138d428f2421834745716665f18": {
        "name": "new8-and-judgment-metadata91-20261122",
        "source_manifests": ["4f4335db63086202ad498b7e0dc8a0d7e490f138d428f2421834745716665f18"],
        "root_sums_sha256": "89c6c20df825e7e45be49ab9d138f10c50649f1960c87e806f904c4b44210e6c",
        "index_zip": "00-INDEX.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "root_dirs": ["judgment-metadata"], "cases_dir": "new-cases", "case_sums": False, "part_zips": True,
        "manifests": {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_NEW8}, "shared": MANIFESTS_NEW8[0],
        "sets": "index", "label": "expected_label", "contract": None, "law_from_metadata": True,
        "prior_exports": [PACKAGE_39, PACKAGE_26, PACKAGE_NEW25, PACKAGE_NEW39, PACKAGE_NEW29],
        "update": {"package_manifest_sha256": PACKAGE_NEW8,
                   "files": {UPDATE_INDEX: "fed95f16518bab97f65612630c1093cdc1083ac0f59ae7d9d2f385bc997ee52b",
                             UPDATE_INDEX_LIST: "a305956548ae5d48e824207f672aeadb5b817a2fa34934c8e96ca568427a39c6"}}},
    # the 2026-11-23 package, laid out as the 2026-11-22 one; the producer's copy of two of its case archives is
    # incomplete (one truncated, one missing): those recordings are not delivered, and their manifests not pinned
    "c138d9f296cc501cf0d1fc502770a0f521654d5095eb6ffe9b6c5ab8f6b1d376": {
        "name": "new17-and-judgment-metadata8-20261123",
        "source_manifests": ["c138d9f296cc501cf0d1fc502770a0f521654d5095eb6ffe9b6c5ab8f6b1d376"],
        "root_sums_sha256": "1fe3960092eb73abc90598fd912f64f0ec3080482c78a7ad0c02da953be98e3e",
        "index_zip": "00-INDEX.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "root_dirs": ["judgment-metadata"], "cases_dir": "new-cases", "case_sums": False, "part_zips": True,
        "manifests": {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_PER_USER[2:3] + MANIFESTS_NEW17},
        "shared": MANIFESTS_PER_USER[2], "sets": "index", "label": "expected_label", "contract": None,
        "law_from_metadata": True,
        "prior_exports": [PACKAGE_39, PACKAGE_26, PACKAGE_NEW25, PACKAGE_NEW8, PACKAGE_NEW39, PACKAGE_NEW29],
        "incomplete": {
            "new-cases/182-C111325-257-2-stopping-reference-v1-0002--a8592378c324.zip":
                "db7ca86cb704ffbe4df3be2184a41061f935a723633b7b9df91d0e5033cad249",
            "new-cases/183-C111325-257-2-stopping-reference-v1-0003--eb9284556c8f.zip":
                "001cd46029f799bc037efe0502b23e9ab675fd8b1ab45b4777de04db5e78365e"},
        "update": {"package_manifest_sha256": PACKAGE_NEW17,
                   "files": {UPDATE_INDEX: "e16e8b6b9b9a7ff6ae07f5bcb10625555cc01e7c1a214aba3177dafdfcad6244"}}},
    # the 2026-11-25 package: its case folders under `new-cases/` as the 2026-11-22 package's, records
    # naming no folder (the one folder of its file list), its metadata archives (`metadata-updates/`)
    # not placed; sets stated per record, without a split
    "b99bd4239053e8a24b0c6af035ebced649790be6a30d694ba642d448ce72577d": {
        "name": "training-only-new4-metadata94-20261125",
        "source_manifests": ["b99bd4239053e8a24b0c6af035ebced649790be6a30d694ba642d448ce72577d",
                             "56ffa22a5e781bcef19f42ae6453d3cd1a7970cf613a5c486c835cc36e86f9f7"],
        "root_sums_sha256": "850d99a2a8e75a341325c659e0e6ce17e50dd5de18e8cc56316495bbfab902d1",
        "index_zip": "00-INDEX.zip", "root_files": [PACKAGE, SUMS, "README.md"],
        "cases_dir": "new-cases", "case_sums": False, "part_zips": True,
        "manifests": {m: (SOURCE_V0, PER_USER) for m in MANIFESTS_NEW4}, "shared": MANIFESTS_NEW4[0],
        "sets": "record_sets", "label": "expected_label", "contract": None, "law_from_metadata": True,
        "prior_exports": [PACKAGE_NEW17, PACKAGE_NEW25, PACKAGE_26, PACKAGE_NEW29, PACKAGE_NEW39, PACKAGE_NEW8,
                          PACKAGE_39]},
}


class OverlayError(split.OverlayError):
    pass


def _sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def _file_sha(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _sums(p: Path) -> dict[str, str]:
    out = {}
    for line in p.read_text(encoding="utf-8").splitlines():
        if line.strip():
            h, name = line.split(None, 1)
            out[name.strip().lstrip("*")] = h
    return out


def package_sources(pkg: dict) -> list[str]:
    """The sha256 of every source manifest the package names, in its order."""
    if "source_manifest_sha256" in pkg:
        return [pkg["source_manifest_sha256"]]
    if "source_accepted_manifest" in pkg:
        return [(pkg["source_accepted_manifest"] or {}).get("sha256")]
    return [m.get("sha256") for m in pkg.get("source_manifests") or []]


def package_source_path(pkg: dict) -> str | None:
    """The path of the work manifest the package was exported from, as it states it."""
    return pkg.get("source_manifest") or (pkg.get("source_accepted_manifest") or {}).get("path")


def prior_exports(pkg: dict) -> list[str]:
    """The sha256 of every earlier export's package manifest the package names, in its order."""
    if "original39_manifest_sha256" in pkg:
        return [pkg["original39_manifest_sha256"]]
    return [m.get("sha256") for m in
            pkg.get("prior_export_manifests") or pkg.get("prior_exports") or pkg.get("previous_exports") or []]


def _check_sets(rid: str, sets, sp, demo: bool = True) -> None:
    """Refuse sets that are not distinct known sets of one split `sp` with exactly one demo set (with
    none, where `demo` is false)."""
    if not isinstance(sets, list) or not sets or len(set(sets)) != len(sets) or any(s not in SET_SPLIT for s in sets):
        raise OverlayError(f"recording {rid}: sets {sets!r} are not distinct known sets {sorted(SET_SPLIT)}")
    if {SET_SPLIT[s] for s in sets} != {sp}:
        raise OverlayError(f"recording {rid}: split {sp!r} is not the split of its sets {sets}")
    if len([s for s in sets if s in DEMO_SETS]) != (1 if demo else 0):
        raise OverlayError(f"recording {rid}: sets {sets} name no demo set, or both")


def testing_entry(entry: dict) -> bool:
    """Whether an update index entry names a testing set (decided on the index alone, before any of
    its files is opened); a set outside the four known ones is refused."""
    sets = entry.get("sets")
    if not isinstance(sets, list) or not sets or any(s not in SET_SPLIT for s in sets):
        raise OverlayError(f"update index: recording {entry.get('recording_id')} states sets {sets!r}, not known sets "
                           f"{sorted(SET_SPLIT)}")
    return any(SET_SPLIT[s] == "testing" for s in sets)


def label_contract(meta: dict) -> str | None:
    """Why the label contract refuses the recording's label, or None where it reads it (a report: the
    label is copied either way, and the dataset builder decides)."""
    try:
        labels.from_metadata(meta)
    except labels.LabelError as e:
        return str(e)
    return None


def sets_of(record: dict, pin: dict) -> tuple[list[str], str]:
    """The sets a package record belongs to and their split, as the package states them; a delivery
    whose package states none puts every recording in demo-train, and one stating sets alone (`sets`
    "record_sets") has their split. Where the pin reads them from the
    package's index (`sets` "index"), a recording the index lists has the sets it states, and one it
    does not list is a demo-train member, as in a delivery that states none."""
    rid = record["recording_id"]
    if pin["sets"] in (None, "index"):
        if "sets" in record or "split" in record:
            raise OverlayError(f"recording {rid}: the package states sets this delivery's pin says it does not")
        stated = pin.get("index_sets", {}).get(rid) if pin["sets"] == "index" else None
        if stated is None:
            return ["demo-train"], SET_SPLIT["demo-train"]
        sp = SET_SPLIT.get(stated[0]) if isinstance(stated, list) and stated else None
        _check_sets(rid, stated, sp)
        return list(stated), sp
    sets, sp = record.get("sets"), record.get("split")
    if pin["sets"] == "record_sets":
        if "split" in record:
            raise OverlayError(f"recording {rid}: the package states a split this delivery's pin says it does not")
        sp = SET_SPLIT.get(sets[0]) if isinstance(sets, list) and sets else None
    _check_sets(rid, sets, sp)
    return list(sets), sp


def left_out(record: dict, pin: dict) -> str | None:
    """Why a package record is left out of every output, or None: its case archive is one the pin
    names as incomplete (`incomplete`), so it was not delivered; or the pin leaves out a recording of
    no demo set (`no_demo_set_left_out`) and the record states sets of one split, none of them a demo set."""
    if record["zip"] in pin.get("incomplete", {}):
        return "not delivered: its case archive is incomplete"
    sets = record.get("sets")
    if pin.get("no_demo_set_left_out") and isinstance(sets, list) and not set(sets) & set(DEMO_SETS):
        _check_sets(record["recording_id"], sets, record.get("split"), demo=False)
        return "in no demo set"
    return None


def sets_stated(record: dict, pin: dict) -> bool:
    """Whether the producer stated the record's sets (in the package or its pinned index)."""
    if pin["sets"] == "index":
        return record["recording_id"] in pin.get("index_sets", {})
    return pin["sets"] is not None


def load_update_index(root: Path, pin: dict) -> dict:
    """The package's pinned judgment-metadata index, refused unless every file the pin names has its
    sha256 and the index is consistent (counts, statuses, one entry per recording, each metadata path
    `<case>/<recording>/metadata.json`). Reads no recording's metadata."""
    up = pin.get("update")
    if not up:
        raise OverlayError(f"{root}: the delivery {pin['name']} carries no pinned metadata update")
    if _file_sha(root / PACKAGE) != up["package_manifest_sha256"]:
        raise OverlayError(f"{root}/{PACKAGE}: not the pinned {up['package_manifest_sha256']}")
    for f, h in up["files"].items():
        if not (root / f).is_file() or _file_sha(root / f) != h:
            raise OverlayError(f"{root}/{f}: missing, or not the pinned {h}")
    ix = json.loads((root / UPDATE_INDEX).read_bytes())
    done, part = ix.get("completed_cases") or [], ix.get("incomplete_cases") or []
    entries = done + part
    if any(e.get("status") != "complete" for e in done) or any(e.get("status") != "partial" for e in part):
        raise OverlayError(f"{root}/{UPDATE_INDEX}: a completed case is not `complete` or an incomplete one not `partial`")
    if (len(done), len(part), len(entries)) != (ix.get("complete"), ix.get("explicitly_partial"),
                                               ix.get("metadata_recordings")):
        raise OverlayError(f"{root}/{UPDATE_INDEX}: its counts do not match its entries")
    ids = [e.get("recording_id") for e in entries]
    if len(set(ids)) != len(ids):
        raise OverlayError(f"{root}/{UPDATE_INDEX}: a recording is listed twice")
    for e in entries:
        if e.get("metadata_path") != f"{e.get('case_id')}/{e.get('recording_id')}/metadata.json":
            raise OverlayError(f"{root}/{UPDATE_INDEX}: recording {e.get('recording_id')}: metadata path "
                               f"{e.get('metadata_path')!r} is not <case>/<recording>/metadata.json")
        testing_entry(e)
    return ix


def check_package(delivery: Path) -> tuple[dict, dict]:
    """The delivery's pin (with its key) and its package manifest, refused unless the package is one of
    `DELIVERIES`, its root `SHA256SUMS` is the pinned one and lists exactly the package's archives (its
    case archives, its index archive and, where the pin says so, its metadata archives) with the sha256
    the package states, and it names the pinned earlier exports. A record naming no case folder, in a
    package whose file list is keyed `<folder>/<file>`, has the one folder of its file list. Reads no
    recording."""
    pkg = json.loads((delivery / PACKAGE).read_bytes())
    srcs = package_sources(pkg)
    keys = [k for k, p in DELIVERIES.items() if p["source_manifests"] == srcs]
    if len(keys) != 1:
        raise OverlayError(f"{delivery}: package source manifests {srcs}; this overlay is pinned to "
                           f"{[p['source_manifests'] for p in DELIVERIES.values()]}")
    pin = DELIVERIES[keys[0]] | {"key": keys[0]}
    if _file_sha(delivery / SUMS) != pin["root_sums_sha256"]:
        raise OverlayError(f"{delivery}/{SUMS}: not the pinned {pin['root_sums_sha256']}")
    if prior_exports(pkg) != pin["prior_exports"]:
        raise OverlayError(f"{delivery}: names the earlier exports' packages {prior_exports(pkg)}, not the pinned "
                           f"{pin['prior_exports']}")
    records = pkg.get("records") or []
    parts = pkg.get("metadata_parts") or pkg.get("metadata_zip_parts") or [] if pin.get("part_zips") else []
    root = _sums(delivery / SUMS)
    want = {r["zip"]: r["sha256"] for r in records} | {p["zip"]: p["sha256"] for p in parts} \
        | {pin["index_zip"]: root.get(pin["index_zip"])}
    if root != want or len(want) != len(records) + len(parts) + 1:
        raise OverlayError(f"{delivery}/{SUMS}: does not list exactly the package's archives with their sha256")
    for z, h in pin.get("incomplete", {}).items():
        if z not in {r["zip"] for r in records} or want[z] != h:
            raise OverlayError(f"{delivery}: the pinned incomplete archive {z} is not a case archive the package "
                               f"lists with {h}")
    for r in records if not pin.get("case_sums", True) else []:
        if "extracted_directory" not in r:
            tops = {k.split("/", 1)[0] for k in r.get("file_sha256") or {}}
            if len(tops) != 1:
                raise OverlayError(f"recording {r.get('recording_id')}: names no case folder, and its file list names "
                                   f"{sorted(tops)}")
            r["extracted_directory"] = tops.pop()
    return pin, pkg


def check_pins(delivery: Path) -> tuple[dict, dict, list[dict], dict[str, dict]]:
    """The delivery's pin, its package manifest, the package's records and each recording's metadata,
    refused unless every pin holds; nothing is written. The records `left_out` leaves out are set
    aside (in `pin["left_out"]`) and not read; the folders of all but the undelivered ones must be present."""
    pin, pkg = check_package(delivery)
    every = pkg.get("records") or []
    dirs = [r["extracted_directory"] for r in every]
    ids = [r["recording_id"] for r in every]
    if len(set(dirs)) != len(dirs) or len(set(ids)) != len(ids):
        raise OverlayError(f"{delivery}: a case folder or recording is listed twice")
    dirs = [r["extracted_directory"] for r in every if r["zip"] not in pin.get("incomplete", {})]
    cases_dir = pin.get("cases_dir")
    base = delivery / cases_dir if cases_dir else delivery
    top = set(pin["root_files"]) | set(pin.get("root_dirs", [])) | ({cases_dir} if cases_dir else set(dirs))
    present = sorted(p.name for p in delivery.iterdir())
    if present != sorted(top):
        raise OverlayError(f"{delivery}: holds {sorted(set(present) - top)} the package does not list, or lacks "
                           f"{sorted(top - set(present))}")
    if cases_dir and sorted(p.name for p in base.iterdir()) != sorted(dirs):
        raise OverlayError(f"{base}: does not hold exactly the package's case folders")
    index_entries = {}
    if pin["sets"] == "index":
        ix = load_update_index(delivery, pin)
        index_entries = {e["recording_id"]: e for e in ix["completed_cases"] + ix["incomplete_cases"]}
        pin["index_sets"] = {rid: index_entries[rid]["sets"] for rid in ids if rid in index_entries}
    pin["left_out"] = {r["recording_id"]: {"case_id": r["case_id"], "zip": r["zip"], "reason": why,
                                           "sets": r.get("sets") or pin.get("index_sets", {}).get(r["recording_id"])}
                       for r in every if (why := left_out(r, pin))}
    records = [r for r in every if r["recording_id"] not in pin["left_out"]]
    metas = {}
    for r in records:
        d, rid = base / r["extracted_directory"], r["recording_id"]
        sets_of(r, pin)
        if pin.get("case_sums", True):
            sums = _sums(d / SUMS)
            if sums != r["file_sha256"]:
                raise OverlayError(f"recording {rid}: its {SUMS} is not the file list the package states")
            extra = CASE_EXTRA
        else:
            pre = r["extracted_directory"] + "/"
            if any(not k.startswith(pre) for k in r["file_sha256"]):
                raise OverlayError(f"recording {rid}: the package lists a file outside its folder")
            sums, extra = {k[len(pre):]: h for k, h in r["file_sha256"].items()}, {"README.md"}
        files = sorted(str(p.relative_to(d)) for p in d.rglob("*") if p.is_file())
        if files != sorted(set(sums) | extra):
            lister = f"its {SUMS}" if pin.get("case_sums", True) else "the package"
            raise OverlayError(f"recording {rid}: its folder holds {files}, not the files {lister} lists")
        for f, h in sums.items():
            if _file_sha(d / f) != h:
                raise OverlayError(f"recording {rid}: {f} does not have the sha256 its {SUMS} states")
        man = (d / "manifest.json").read_bytes()
        msha = _sha(man)
        if msha not in pin["manifests"] or json.loads(man).get("source") != pin["manifests"][msha][0]:
            raise OverlayError(f"recording {rid}: its manifest is none of the pinned {sorted(pin['manifests'])}")
        stated = STATED_CONTRACT.get(r.get(pin["contract"])) if pin["contract"] else None
        if (pin["contract"] is None) != ("export_contract_generation" not in r) or \
                (pin["contract"] and stated != pin["manifests"][msha][1]):
            raise OverlayError(f"recording {rid}: the package states its contract as {r.get('export_contract_generation')!r}"
                               f"; its manifest's pinned contract is {pin['manifests'][msha][1]!r}")
        meta = json.loads((d / "metadata.json").read_bytes())
        if pin.get("law_from_metadata"):
            if "law_id" in r or not isinstance(meta.get("law_id"), str):
                raise OverlayError(f"recording {rid}: the pin takes its law from its metadata, which states "
                                   f"{meta.get('law_id')!r} (the package {r.get('law_id')!r})")
            r["law_id"] = meta["law_id"]
        for k in ("recording_id", "case_id", "law_id"):
            if meta.get(k) != r[k]:
                raise OverlayError(f"recording {rid}: its metadata's {k} {meta.get(k)!r} is not the package's {r[k]!r}")
        if meta.get("manifest_sha256") != msha:
            raise OverlayError(f"recording {rid}: its metadata does not name its manifest")
        if meta.get("trace_sha256") != sums["trace.json"]:
            raise OverlayError(f"recording {rid}: its trace's sha256 {sums['trace.json']} is not the "
                               f"{meta.get('trace_sha256')} its metadata states")
        if meta.get("delivery_layout") != LAYOUT_IN or meta.get("status") != "accepted" or not meta.get("cell_id"):
            raise OverlayError(f"recording {rid}: layout {meta.get('delivery_layout')!r}, status {meta.get('status')!r}, "
                               f"cell {meta.get('cell_id')!r}; expected {LAYOUT_IN!r}, 'accepted' and a cell")
        if meta.get("expected_label") != r.get(pin["label"]):
            raise OverlayError(f"recording {rid}: its metadata's label is not the package's")
        e = index_entries.get(rid)
        if e is not None and (e.get("metadata_sha256") != sums["metadata.json"]
                              or (e.get("judgment_measurement_provenance") or {}).get("trace_sha256") != sums["trace.json"]):
            raise OverlayError(f"recording {rid}: the package's index states another metadata or trace sha256")
        metas[rid] = meta
    if pin["shared"] not in {m["manifest_sha256"] for m in metas.values()}:
        raise OverlayError(f"{delivery}: no recording holds the pinned shared manifest {pin['shared']}")
    return pin, pkg, records, metas


def migrate_manifest_per_user(doc: dict, ontology: dict, built_from: dict) -> tuple[dict, dict]:
    """A manifest of main's per-user contract in main's vocabulary, and the changes made. Every atom it
    declares keeps its declaration, `st.grade` and `st.curvature` included; a removed class atom becomes
    the classes it was split into, each with its state, which must be `absent`; every atom of main's
    ontology it leaves unlisted is declared `absent`, but the atoms the source leaves unlisted
    (`sig.hand_signal`); an atom outside the ontology is refused."""
    atoms, changes = {}, {"split": {}, "declared_absent": [], "per_user_kept": {}}
    for k, v in doc["atoms"].items():
        cls = k[3:] if k.startswith("ru.") else None
        if cls in split.SPLIT:
            parts = [f"ru.{n}" for n in split.SPLIT[cls]]
            if v != "absent" or any(n in doc["atoms"] for n in parts):
                raise OverlayError(f"manifest: {k} is {v!r} beside {[n for n in parts if n in doc['atoms']]}; a split "
                                   "class can be carried over only when absent and its parts unlisted")
            atoms |= {n: v for n in parts}
            changes["split"][k] = parts
        else:
            atoms[k] = v
    full = set(ontology["atom_ids"])
    if set(atoms) - full:
        raise OverlayError(f"manifest: lists {sorted(set(atoms) - full)} outside the ontology")
    for a in sorted(full - set(atoms) - split.SOURCE_UNLISTED):
        atoms[a] = "absent"
        changes["declared_absent"].append(a)
    changes["per_user_kept"] = {a: atoms.get(a) for a in split.PER_USER}
    out = {k: v for k, v in doc.items() if k != "atoms"}
    out["atoms"] = atoms
    out["built_from"] = built_from
    return out, changes


def migrate_trace(args: tuple) -> dict:
    """Rewrite one trace by its manifest's contract (in a worker process); its record. `unchanged` is
    False for a rewritten trace, else how the unchanged trace was placed ("linked" or "copied")."""
    contract, *rest = args
    if contract == PRIOR:
        return split.migrate_trace(tuple(rest)) | {"unchanged": False}
    return migrate_trace_per_user(tuple(rest))


def _per_user_users(scene: dict, where: str, counts: dict) -> None:
    """One scene of a per-user trace in main's vocabulary (in place): each road user's `road_grade` and
    `road_curvature` kept; a removed class in `unobserved_classes` becomes, in place, both classes it was
    split into; a removed class in `classes`, or named anywhere else in the scene, is refused."""
    for u in scene.get("users", []):
        counts["users"] += 1
        for k in split.PER_USER_KEYS:
            counts[f"users with {k}"] += k in u
        if set(u.get("classes") or []) & set(split.SPLIT):
            raise OverlayError(f"{where} track {u.get('track')}: classified {sorted(set(u['classes']) & set(split.SPLIT))}, "
                               "a removed class: no information tells which class it was split into")
        unobs = u.get("unobserved_classes")
        if unobs is not None and set(unobs) & set(split.SPLIT):
            out: list[str] = []
            for c in unobs:
                for n in split.SPLIT.get(c, [c]):
                    if n not in out:
                        out.append(n)
                if c in split.SPLIT:
                    counts[f"unobserved {c} -> {' + '.join(split.SPLIT[c])}"] += 1
            u["unobserved_classes"] = out
    if any(t in json.dumps(scene, separators=(",", ":"), allow_nan=False) for t in split.REMOVED_TOKENS):
        raise OverlayError(f"{where}: a removed class is named outside the road users' class marks; no mapping is "
                           "known for it")


def migrate_trace_per_user(args: tuple) -> dict:
    """One trace of main's per-user contract: read whole and checked; rewritten only where a removed class
    is marked unobserved, otherwise placed byte for byte (hard-linked, or copied)."""
    rid, src, dst, want_sha = args
    keys = [f"unobserved {c} -> {' + '.join(n)}" for c, n in split.SPLIT.items()]
    counts = {k: 0 for k in keys} | {"scenes": 0, "users": 0} | {f"users with {k}": 0 for k in split.PER_USER_KEYS}

    def scenes(f):
        for scene in split.iter_scenes(f):
            _per_user_users(scene, f"recording {rid} t={scene.get('t')}", counts)
            counts["scenes"] += 1
            yield scene

    h = hashlib.sha256()

    class _Tee:
        def __init__(self, f):
            self.f = f

        def read(self, n=-1):
            b = self.f.read(n)
            h.update(b)
            return b
    with open(src, "rb") as fin:
        for _ in scenes(_Tee(fin)):
            pass
    if h.hexdigest() != want_sha:
        raise OverlayError(f"recording {rid}: its trace's sha256 {h.hexdigest()} is not the {want_sha} its metadata "
                           "states")
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    if not any(counts[k] for k in keys):
        placed = "linked" if _link_or_copy(Path(src), Path(dst)) else "copied"
        return {"recording_id": rid, "trace_sha256_before": want_sha, "trace_sha256": want_sha, "counts": counts,
                "unchanged": placed}
    counts = {k: 0 for k in counts}
    out_hash = hashlib.sha256()
    with open(src, "rb") as fin, open(dst, "wb") as fout:
        def w(s: str) -> None:
            b = s.encode("utf-8")
            out_hash.update(b)
            fout.write(b)
        w('{"scenes":[')
        for i, scene in enumerate(scenes(fin)):
            w(("," if i else "") + json.dumps(scene, separators=(",", ":"), allow_nan=False))
        w("]}")
    return {"recording_id": rid, "trace_sha256_before": want_sha, "trace_sha256": out_hash.hexdigest(),
            "counts": counts, "unchanged": False}


def _link_or_copy(src: Path, dst: Path) -> bool:
    """Hard-link `src` to `dst` (True), or copy it when the file system refuses a link (False)."""
    try:
        os.link(src, dst)
        return True
    except OSError:
        shutil.copyfile(src, dst)
        return False


def case_base(delivery: Path, pin: dict) -> Path:
    """The folder that holds the delivery's case folders."""
    return delivery / pin["cases_dir"] if pin.get("cases_dir") else delivery


def held_out_path(out: str | Path) -> Path:
    """The folder that receives a delivery's testing recordings, beside the training output `out`."""
    out = Path(out)
    return out.with_name(out.name + HELD_OUT_SUFFIX)


def build(delivery: str | Path, out: str | Path, library: str | Path, jobs: int = 8) -> dict[str, dict]:
    """Write the delivery's training recordings to `out` and its testing recordings to
    `held_out_path(out)` (only when it holds any); returns each output's record by split."""
    delivery, out, library = Path(delivery).resolve(), Path(out), Path(library).resolve()
    outs = {"training": out, "testing": held_out_path(out)}
    for o in outs.values():
        if o.exists():
            raise OverlayError(f"{o} exists: the overlay is written once, into a new folder")
    ontology = split.target_ontology(library)
    pin, pkg, records, metas = check_pins(delivery)
    script, shared_script = Path(__file__).resolve(), Path(split.__file__).resolve()
    common = {"overlay": OVERLAY_ID, "script": "pipeline/evaluation/overlays/" + script.name,
              "script_sha256": _sha(script.read_bytes()),
              "migration_script": "pipeline/evaluation/overlays/" + shared_script.name,
              "migration_script_sha256": _sha(shared_script.read_bytes()), "delivery": str(delivery),
              "delivery_name": pin["name"], "delivery_layout": LAYOUT_IN, "source_manifest": package_source_path(pkg),
              "source_version": pin["key"], "source_manifests": pkg.get("source_manifests"),
              "source_manifest_sha256s": pin["source_manifests"], "root_sums_sha256": pin["root_sums_sha256"],
              "package_manifest_sha256": _file_sha(delivery / PACKAGE),
              "ontology": {k: ontology[k] for k in ("atoms_md_sha256", "atom_ids_sha256")}}
    if pin["prior_exports"]:
        common["prior_export_manifest_sha256s"] = pin["prior_exports"]
    if pin["left_out"]:
        common["left_out"] = pin["left_out"]
    migrated, sources = {}, {}
    for msha in sorted({m["manifest_sha256"] for m in metas.values()}):
        rid = next(rid for rid, m in metas.items() if m["manifest_sha256"] == msha)
        d = next(r["extracted_directory"] for r in records if r["recording_id"] == rid)
        doc = json.loads((case_base(delivery, pin) / d / "manifest.json").read_bytes())
        source, contract = pin["manifests"][msha]
        rulings = split.RULINGS if contract == PRIOR else []
        built_from = common | {"manifest_sha256": msha, "manifest_source": source, "contract": contract,
                               "rulings": rulings}
        new, changes = (split.migrate_manifest if contract == PRIOR else migrate_manifest_per_user)(doc, ontology,
                                                                                                    built_from)
        new["source"] = f"{source}+{SOURCE_SUFFIX[contract]}"
        migrated[msha] = (json.dumps(new, indent=2) + "\n").encode("utf-8")
        sources[msha] = {"source_before": source, "source": new["source"], "contract": contract, "rulings": rulings,
                         "manifest_sha256": _sha(migrated[msha]), "changes": changes}
    groups: dict[str, list[tuple[dict, list[str]]]] = {}
    for r in records:
        sets, sp = sets_of(r, pin)
        groups.setdefault(sp, []).append((r, sets))
    written = {sp: outs[sp] for sp in outs if sp in groups}
    common["outputs"] = {sp: o.name for sp, o in written.items()}
    done_outs: list[Path] = []
    try:
        result = {}
        for sp, o in written.items():
            whole = len(groups[sp]) == len(pkg["records"])
            result[sp] = _write_output(o, sp, groups[sp], whole, delivery, pin, pkg, metas, migrated, sources, common,
                                       jobs)
        for o in written.values():
            o.with_name(o.name + ".partial").rename(o)
            done_outs.append(o)
    except BaseException:
        for o in written.values():
            shutil.rmtree(o.with_name(o.name + ".partial"), ignore_errors=True)
        for o in done_outs:
            shutil.rmtree(o, ignore_errors=True)
        raise
    return result


def _write_output(out: Path, sp: str, group: list[tuple[dict, list[str]]], whole: bool, delivery: Path, pin: dict,
                  pkg: dict, metas: dict, migrated: dict, sources: dict, common: dict, jobs: int) -> dict:
    """Write the recordings of one split into `out`.partial and return its record. The delivery's root
    files list every recording, so they are copied only into an output that holds every recording."""
    shared = migrated[pin["shared"]]
    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    tmp.mkdir(parents=True)
    copied, linked, video_copied, old_names = 0, 0, 0, []
    root_files = {name: _file_sha(delivery / name) for name in pin["root_files"]}
    if whole:
        for name in pin["root_files"]:
            shutil.copyfile(delivery / name, tmp / name)
            copied += 1
            if any(t.encode() in (delivery / name).read_bytes() for t in split.REMOVED_TOKENS):
                old_names.append(name)
    rows, members, work, placed = [], {}, [], {}
    for r, sets in group:
        rid, src = r["recording_id"], case_base(delivery, pin) / r["extracted_directory"]
        meta = metas[rid]
        home = next(s for s in sets if s in DEMO_SETS)
        rel = Path("work") / home / r["extracted_directory"]
        dst = tmp / rel
        for p in sorted(src.rglob("*")):
            if not p.is_file():
                continue
            f = str(p.relative_to(src))
            (dst / f).parent.mkdir(parents=True, exist_ok=True)
            if f in ("trace.json", "metadata.json"):
                continue
            if f == "manifest.json":
                (dst / f).write_bytes(migrated[meta["manifest_sha256"]])
            elif f == VIDEO:
                if _link_or_copy(p, dst / f):
                    linked += 1
                else:
                    video_copied += 1
            else:
                shutil.copyfile(p, dst / f)
                copied += 1
                if any(t.encode() in p.read_bytes() for t in split.REMOVED_TOKENS):
                    old_names.append(str(rel / f))
        rows.append({"recording_id": rid, "case_id": r["case_id"], "cell_id": meta["cell_id"], "law_id": r["law_id"],
                     "video": str(rel / VIDEO), "trace": str(rel / "trace.json"),
                     "metadata": str(rel / "metadata.json")})
        for s in sets:
            members.setdefault(s, []).append({"recording_id": rid, "case_id": r["case_id"], "cell_id": meta["cell_id"],
                                              "law_id": r["law_id"], "set": s, "split": sp, "sets": sets,
                                              "status": meta["status"]})
        placed[rid] = {"directory": str(rel), "sets": sets, "split": sp, "sets_stated": sets_stated(r, pin)}
        work.append((pin["manifests"][meta["manifest_sha256"]][1], rid, str(src / "trace.json"), str(dst / "trace.json"),
                     meta["trace_sha256"]))
    if jobs <= 1:
        done = [migrate_trace(w) for w in work]
    else:
        with ProcessPoolExecutor(min(jobs, len(work))) as pool:
            done = list(pool.map(migrate_trace, work))

    recs, kept = {}, {}
    for (r, _sets), row, d in zip(group, rows, done):
        rid = r["recording_id"]
        meta = dict(metas[rid])
        kept[meta.get("expected_label")] = kept.get(meta.get("expected_label"), 0) + 1
        msha_in = meta["manifest_sha256"]
        meta["trace_sha256"], meta["manifest_sha256"] = d["trace_sha256"], _sha(migrated[msha_in])
        mtext = (json.dumps(meta, indent=2) + "\n").encode("utf-8")
        (tmp / row["metadata"]).write_bytes(mtext)
        recs[rid] = placed[rid] | {
            "trace_sha256_before": d["trace_sha256_before"], "trace_sha256": d["trace_sha256"],
            "manifest_sha256_before": msha_in, "manifest_sha256": meta["manifest_sha256"],
            "metadata_sha256_before": _record_files(r, pin)["metadata.json"], "metadata_sha256": _sha(mtext),
            "label_contract": label_contract(meta), "counts": d["counts"]}

    buf = io.StringIO()
    w = csv.DictWriter(buf, CSV_FIELDS, lineterminator="\n")
    w.writeheader()
    w.writerows(rows)
    (tmp / "recordings.csv").write_text(buf.getvalue(), encoding="utf-8")
    (tmp / "inputs/shared").mkdir(parents=True)
    (tmp / "inputs/shared/manifest.json").write_bytes(shared)
    layout_written = ["recordings.csv", "inputs/shared/manifest.json"]
    for s in sorted(members, key=list(SET_SPLIT).index):
        sd = tmp / "sets" / s
        sd.mkdir(parents=True)
        (sd / "manifest.json").write_bytes(shared)
        scope = {"set_id": s, "split": SET_SPLIT[s], "source_version": pin["key"],
                 "source_manifest": package_source_path(pkg), "delivery_layout": LAYOUT_IN,
                 "sets_stated_by_producer": all(placed[m["recording_id"]]["sets_stated"] for m in members[s])}
        (sd / "scope.json").write_text(json.dumps(scope, indent=2) + "\n", encoding="utf-8")
        selection = {"set_id": s, "source_version": pin["key"], "members": members[s]}
        (sd / "selection.json").write_text(json.dumps(selection, indent=2) + "\n", encoding="utf-8")
        layout_written += [f"sets/{s}/manifest.json", f"sets/{s}/scope.json", f"sets/{s}/selection.json"]

    totals: dict[str, int] = {}
    for d in done:
        for k, v in d["counts"].items():
            totals[k] = totals.get(k, 0) + v
    here = {msha: v | {"recordings": sum(1 for x in recs.values() if x["manifest_sha256_before"] == msha)}
            for msha, v in sources.items()}
    record = {"overlay": OVERLAY_ID, "built_from": common, "split": sp, "shared_manifest_sha256": _sha(shared),
              "shared_manifest_from": pin["shared"], "sources": here,
              "root_files": {"copied": whole, "sha256": root_files},
              "layout": {"from": LAYOUT_IN, "written": layout_written,
                         "sets": {s: len(m) for s, m in members.items()},
                         "sets_stated_by_producer": all(v["sets_stated"] for v in placed.values())},
              "files": {"manifests_rewritten": len(group) + 1 + len(members),
                        "traces_rewritten": sum(1 for d in done if not d["unchanged"]),
                        "traces_hardlinked_unchanged": sum(1 for d in done if d["unchanged"] == "linked"),
                        "traces_copied_unchanged": sum(1 for d in done if d["unchanged"] == "copied"),
                        "metadata_rewritten": len(group), "copied_unchanged": copied,
                        "videos_hardlinked": linked, "videos_copied": video_copied,
                        "copied_naming_removed_classes": old_names},
              "labels": {"kept": kept, "rewritten_count": 0,
                         "refused_by_label_contract": sorted(r for r, v in recs.items() if v["label_contract"])},
              "trace_changes": totals, "recordings": recs}
    (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
    return record


def _record_files(r: dict, pin: dict) -> dict[str, str]:
    """A package record's files (path inside its case folder → sha256), as the package states them."""
    if pin.get("case_sums", True):
        return dict(r["file_sha256"])
    pre = r["extracted_directory"] + "/"
    return {k[len(pre):]: h for k, h in r["file_sha256"].items() if k.startswith(pre)}


def json_diff(a, b, path: str = "") -> list[dict]:
    """Every difference between two JSON values, one entry per path: `added`, `removed` or `changed`,
    with the value before and after."""
    if isinstance(a, dict) and isinstance(b, dict):
        out = []
        for k in list(a) + [k for k in b if k not in a]:
            p = f"{path}.{k}" if path else str(k)
            if k not in b:
                out.append({"path": p, "change": "removed", "before": a[k]})
            elif k not in a:
                out.append({"path": p, "change": "added", "after": b[k]})
            else:
                out += json_diff(a[k], b[k], p)
        return out
    if isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        return [d for i, (x, y) in enumerate(zip(a, b)) for d in json_diff(x, y, f"{path}[{i}]")]
    if a == b and type(a) is type(b):
        return []
    return [{"path": path, "change": "changed", "before": a, "after": b}]


def build_update(overlaid: str | Path, original: str | Path, update: str | Path, out: str | Path) -> dict:
    """Write `out`: the overlaid training output `overlaid` (built by this overlay from the delivery
    `original`) with the metadata of every recording the producer's metadata-only `update` covers
    replaced by the update's, whose `trace_sha256` and `manifest_sha256` are set to name the overlaid
    files; every other file placed byte for byte (traces and videos hard-linked where the file system
    allows) and `OVERLAY.json` extended with the update's pins and every change. An index entry naming
    a testing set is skipped before its metadata is opened. Refused, with nothing written, unless the
    update and the original delivery hold their pins, the overlaid output is this overlay's training
    output of `original`, and for each covered recording the trace sha256 the update states (index,
    metadata and its provenance) is the original delivery's (package and file) and the one the overlay
    recorded before rewriting, its manifest sha256 the original's, its identity fields the overlaid
    metadata's, and its metadata file the sha256 the index states. Returns the output's record."""
    overlaid, original, update, out = Path(overlaid).resolve(), Path(original).resolve(), Path(update).resolve(), Path(out)
    if out.exists():
        raise OverlayError(f"{out} exists: the overlay is written once, into a new folder")
    upin, _upkg = check_package(update)
    ix = load_update_index(update, upin)
    ov_bytes = (overlaid / "OVERLAY.json").read_bytes()
    ov = json.loads(ov_bytes)
    bf = ov.get("built_from") or {}
    if ov.get("overlay") != OVERLAY_ID or ov.get("split") != "training" or "metadata_update" in ov:
        raise OverlayError(f"{overlaid}: not a training output of this overlay ({OVERLAY_ID}) without a metadata update")
    if Path(bf.get("delivery", "")).resolve() != original:
        raise OverlayError(f"{overlaid}: built from {bf.get('delivery')!r}, not {original}")
    opin, opkg = check_package(original)
    if opin["key"] != bf.get("source_version") or _file_sha(original / PACKAGE) != bf.get("package_manifest_sha256"):
        raise OverlayError(f"{overlaid}: its record names another package than {original}'s")
    recs = ov["recordings"]
    if any(v.get("split") != "training" for v in recs.values()):
        raise OverlayError(f"{overlaid}: holds a recording outside the training split")
    orec = {r["recording_id"]: r for r in opkg.get("records") or []}
    entries = ix["completed_cases"] + ix["incomplete_cases"]
    applied, testing, elsewhere = [], 0, 0
    for e in entries:
        if testing_entry(e):
            if e["recording_id"] in recs:
                raise OverlayError(f"{overlaid}: holds recording {e['recording_id']}, which the update puts in a testing set")
            testing += 1
            continue
        if e["recording_id"] not in recs:
            elsewhere += 1
            continue
        applied.append(e)
    meta_root = update / UPDATE_INDEX.split("/")[0]
    replaced, changes = {}, {}
    for e in applied:
        rid, r9 = e["recording_id"], recs[e["recording_id"]]
        r = orec.get(rid)
        if r is None:
            raise OverlayError(f"recording {rid}: not a record of {original}")
        ofiles = _record_files(r, opin)
        o_trace, o_man = ofiles["trace.json"], ofiles["manifest.json"]
        if _file_sha(case_base(original, opin) / r["extracted_directory"] / "trace.json") != o_trace:
            raise OverlayError(f"recording {rid}: the original delivery's trace is not the sha256 its package states")
        if (r9["trace_sha256_before"], r9["manifest_sha256_before"]) != (o_trace, o_man):
            raise OverlayError(f"recording {rid}: the overlay recorded another original trace or manifest than the delivery's")
        stated = (e.get("judgment_measurement_provenance") or {}).get("trace_sha256")
        if stated != o_trace:
            raise OverlayError(f"recording {rid}: the update states the original trace sha256 {stated}, the original "
                               f"delivery's is {o_trace}")
        folder = meta_root / e["case_id"] / rid
        if folder.resolve().parent.parent != meta_root.resolve():
            raise OverlayError(f"recording {rid}: its metadata path leaves {meta_root}")
        if sorted(p.name for p in folder.iterdir()) != ["metadata.json"]:
            raise OverlayError(f"{folder}: holds files other than metadata.json")
        nbytes = (folder / "metadata.json").read_bytes()
        if _sha(nbytes) != e["metadata_sha256"]:
            raise OverlayError(f"recording {rid}: the update's metadata is not the sha256 {e['metadata_sha256']} its index "
                               "states")
        new = json.loads(nbytes)
        prov = ((new.get("provenance") or {}).get("judgment_measurements") or {}).get("trace_sha256", o_trace)
        if new.get("trace_sha256") != o_trace or prov != o_trace:
            raise OverlayError(f"recording {rid}: the update's metadata states the trace sha256 {new.get('trace_sha256')} "
                               f"(provenance {prov}), the original delivery's is {o_trace}")
        if new.get("manifest_sha256") != o_man:
            raise OverlayError(f"recording {rid}: the update's metadata names the manifest {new.get('manifest_sha256')}, "
                               f"the original delivery's is {o_man}")
        rel = Path(r9["directory"]) / "metadata.json"
        obytes = (overlaid / rel).read_bytes()
        if _sha(obytes) != r9["metadata_sha256"]:
            raise OverlayError(f"recording {rid}: the overlaid metadata is not the sha256 its record states")
        old = json.loads(obytes)
        if (old.get("trace_sha256"), old.get("manifest_sha256")) != (r9["trace_sha256"], r9["manifest_sha256"]):
            raise OverlayError(f"recording {rid}: the overlaid metadata does not name the overlaid files")
        bad = [k for k in IDENTITY_FIELDS if new.get(k) != old.get(k)]
        if bad:
            raise OverlayError(f"recording {rid}: the update changes {bad}")
        before = old | {"trace_sha256": o_trace, "manifest_sha256": o_man}
        meta = dict(new)
        meta["trace_sha256"], meta["manifest_sha256"] = old["trace_sha256"], old["manifest_sha256"]
        mtext = (json.dumps(meta, indent=2) + "\n").encode("utf-8")
        replaced[str(rel)] = mtext
        status = "partial" if e["status"] == "partial" else "complete"
        changes[rid] = {
            "status": status, "metadata_sha256_update": e["metadata_sha256"], "metadata_sha256_overlaid": r9["metadata_sha256"],
            "metadata_sha256": _sha(mtext),
            "fields_added": [k for k in new if k not in before],
            "fields_removed": [k for k in before if k not in new],
            "fields_changed": [k for k in new if k in before and k not in LABEL_FIELDS and new[k] != before[k]],
            "label_changes": json_diff({k: before.get(k) for k in LABEL_FIELDS}, {k: new.get(k) for k in LABEL_FIELDS}),
            "label_contract": label_contract(meta)}
        if e["sets"] != r9["sets"]:
            changes[rid]["sets_stated_by_update"] = e["sets"]

    script, shared_script = Path(__file__).resolve(), Path(split.__file__).resolve()
    record = json.loads(ov_bytes)
    for rid, c in changes.items():
        record["recordings"][rid] |= {"metadata_sha256_overlaid": c["metadata_sha256_overlaid"],
                                      "metadata_sha256": c["metadata_sha256"], "label_contract": c["label_contract"],
                                      "metadata_update": {k: v for k, v in c.items() if k not in
                                                          ("metadata_sha256", "metadata_sha256_overlaid", "label_contract")}}
    record["labels"]["refused_by_label_contract"] = sorted(r for r, v in record["recordings"].items() if v["label_contract"])
    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    counts = {"metadata_replaced": 0, "traces_hardlinked": 0, "traces_copied": 0, "videos_hardlinked": 0,
              "videos_copied": 0, "copied_unchanged": 0}
    try:
        tmp.mkdir(parents=True)
        for p in sorted(overlaid.rglob("*")):
            rel = str(p.relative_to(overlaid))
            if p.is_dir() or rel == "OVERLAY.json":
                continue
            dst = tmp / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            if rel in replaced:
                dst.write_bytes(replaced[rel])
                counts["metadata_replaced"] += 1
            elif p.name in (VIDEO, "trace.json"):
                kind = "videos" if p.name == VIDEO else "traces"
                counts[f"{kind}_{'hardlinked' if _link_or_copy(p, dst) else 'copied'}"] += 1
            else:
                shutil.copyfile(p, dst)
                counts["copied_unchanged"] += 1
        if counts["metadata_replaced"] != len(replaced):
            raise OverlayError(f"{overlaid}: a covered recording's metadata is not in the output's tree")
        record["metadata_update"] = {
            "script": "pipeline/evaluation/overlays/" + script.name, "script_sha256": _sha(script.read_bytes()),
            "migration_script_sha256": _sha(shared_script.read_bytes()),
            "overlaid": str(overlaid), "overlaid_record_sha256": _sha(ov_bytes), "original": str(original),
            "update": str(update), "update_name": upin["name"], "update_source_version": upin["key"],
            "update_root_sums_sha256": upin["root_sums_sha256"],
            "update_package_manifest_sha256": upin["update"]["package_manifest_sha256"],
            "update_files": upin["update"]["files"], "update_index_created_utc": ix.get("created_utc"),
            "index_entries": {"total": len(entries), "applied_here": len(applied), "testing_skipped_unopened": testing,
                              "training_not_in_this_output": elsewhere},
            "recordings_updated": len(changes), "partial": sorted(r for r, c in changes.items() if c["status"] == "partial"),
            "unchanged": sorted(set(recs) - set(changes)),
            "label_field_changes": {r: c["label_changes"] for r, c in changes.items() if c["label_changes"]},
            "fields_added": {k: sum(k in c["fields_added"] for c in changes.values())
                             for k in sorted({k for c in changes.values() for k in c["fields_added"]})},
            "fields_removed": {r: c["fields_removed"] for r, c in changes.items() if c["fields_removed"]},
            "fields_changed": {r: c["fields_changed"] for r, c in changes.items() if c["fields_changed"]},
            "sets_stated_by_update": {r: c["sets_stated_by_update"] for r, c in changes.items()
                                      if "sets_stated_by_update" in c},
            "files": counts}
        (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return record


def load_atom_update(root: Path) -> tuple[dict, dict]:
    """An `ontology-atom-metadata-delivery-v2` update's pin and index, refused unless the folder holds
    exactly the pinned files with their sha256, the index states the pinned format and lists each
    recording once (as many as pinned, its completed and incomplete lists partitioning them as each
    entry's `complete` says), each entry's metadata at `cases/<case>/<recording>/metadata.json`, its
    sets known and its atom-only update validated. Reads no recording's metadata."""
    pin = ATOM_UPDATES.get(_file_sha(root / ATOM_INDEX)) if (root / ATOM_INDEX).is_file() else None
    if pin is None:
        raise OverlayError(f"{root}: no pinned atom-only update has this {ATOM_INDEX}")
    if sorted(p.name for p in root.iterdir()) != sorted(pin["files"]):
        raise OverlayError(f"{root}: does not hold exactly {sorted(pin['files'])}")
    for f, h in pin["files"].items():
        if _file_sha(root / f) != h:
            raise OverlayError(f"{root}/{f}: not the pinned {h}")
    ix = json.loads((root / ATOM_INDEX).read_bytes())
    entries = ix.get("updated_cases") or []
    ids = [e.get("recording_id") for e in entries]
    if ix.get("format") != pin["format"] or len(set(ids)) != len(ids) or len(ids) != pin["recordings"] \
            or ix.get("metadata_files_updated") != len(ids):
        raise OverlayError(f"{root}/{ATOM_INDEX}: not the format {pin['format']} with {pin['recordings']} recordings, "
                           "each listed once")
    done = [e.get("recording_id") for e in ix.get("completed_cases") or []]
    part = [e.get("recording_id") for e in ix.get("incomplete_cases") or []]
    if sorted(done + part) != sorted(ids) or any((e.get("complete") is True) != (e["recording_id"] in done)
                                                 for e in entries):
        raise OverlayError(f"{root}/{ATOM_INDEX}: its completed and incomplete cases do not partition its entries")
    for e in entries:
        if e.get("metadata_path") != f"cases/{e.get('case_id')}/{e.get('recording_id')}/metadata.json":
            raise OverlayError(f"{root}/{ATOM_INDEX}: recording {e.get('recording_id')}: metadata path "
                               f"{e.get('metadata_path')!r} is not cases/<case>/<recording>/metadata.json")
        testing_entry(e)
        if e.get("atom_only_update_validated") is not True:
            raise OverlayError(f"{root}/{ATOM_INDEX}: recording {e['recording_id']}: its atom-only update is not validated")
    return pin, ix


def update_base(overlaid: Path, original: Path, opin: dict, opkg: dict) -> tuple[bytes, dict[str, bytes], dict | None]:
    """The overlaid output as this overlay wrote it from `original`, before any metadata update: its
    record's bytes, the metadata file (by path in the output) of each recording an earlier update
    replaced, and what was superseded (None where the output carries no update, which is then its own
    base). The record and each such file are rebuilt from the earlier update's record and the original
    delivery's metadata (with `trace_sha256` and `manifest_sha256` naming the overlaid files) and must
    have the sha256 the earlier update recorded; refused otherwise, or when the earlier update itself
    superseded one."""
    ov_bytes = (overlaid / "OVERLAY.json").read_bytes()
    ov = json.loads(ov_bytes)
    mu = ov.get("metadata_update")
    if mu is None:
        return ov_bytes, {}, None
    if "base" in mu:
        raise OverlayError(f"{overlaid}: its update already superseded another; take that update's base instead")
    if Path(mu.get("original", "")).resolve() != original:
        raise OverlayError(f"{overlaid}: its update was applied to an output of {mu.get('original')!r}, not {original}")
    rec = json.loads(ov_bytes)
    del rec["metadata_update"]
    orec = {r["recording_id"]: r for r in opkg.get("records") or []}
    metas = {}
    for rid, r in rec["recordings"].items():
        if "metadata_update" not in r:
            continue
        rel = str(Path(r["directory"]) / "metadata.json")
        if _file_sha(overlaid / rel) != r["metadata_sha256"]:
            raise OverlayError(f"recording {rid}: the overlaid metadata is not the sha256 its record states")
        r["metadata_sha256"] = r.pop("metadata_sha256_overlaid")
        del r["metadata_update"]
        o = orec.get(rid)
        if o is None:
            raise OverlayError(f"recording {rid}: not a record of {original}")
        obytes = (case_base(original, opin) / o["extracted_directory"] / "metadata.json").read_bytes()
        if _sha(obytes) != _record_files(o, opin)["metadata.json"]:
            raise OverlayError(f"recording {rid}: the original delivery's metadata is not the sha256 its package states")
        meta = json.loads(obytes)
        meta["trace_sha256"], meta["manifest_sha256"] = r["trace_sha256"], r["manifest_sha256"]
        mtext = (json.dumps(meta, indent=2) + "\n").encode("utf-8")
        if _sha(mtext) != r["metadata_sha256"]:
            raise OverlayError(f"recording {rid}: the metadata rebuilt from {original} is not the sha256 the overlay recorded")
        r["label_contract"] = label_contract(meta)
        metas[rel] = mtext
    rec["labels"]["refused_by_label_contract"] = sorted(x for x, v in rec["recordings"].items() if v["label_contract"])
    base = (json.dumps(rec, indent=1) + "\n").encode("utf-8")
    if _sha(base) != mu.get("overlaid_record_sha256"):
        raise OverlayError(f"{overlaid}: the record rebuilt without its update is not the sha256 the update recorded")
    superseded = {"output": str(overlaid), "record_sha256": _sha(ov_bytes), "update_name": mu.get("update_name"),
                  "update": mu.get("update"), "update_index_created_utc": mu.get("update_index_created_utc"),
                  "base_as_built": mu.get("overlaid"), "metadata_rebuilt": len(metas)}
    return base, metas, superseded


def build_update_atoms(overlaid: str | Path, original: str | Path, update: str | Path, out: str | Path) -> dict:
    """Write `out`: the overlay's training output of `original` (the base `update_base` gives of
    `overlaid`) with the fields `ATOM_UPDATE_FIELDS` of every training recording the atom-only `update`
    lists taken from the update's metadata (`trace_sha256` and `manifest_sha256` naming the overlaid
    files); every other file placed byte for byte (traces and videos hard-linked where the file system
    allows) and `OVERLAY.json` the base's record extended with the update's pins and every change. An
    index entry naming a testing set is skipped before any member of the archive is read; a recording's
    metadata is read by its one member name. Refused, with nothing written, unless the update and the
    original delivery hold their pins, the base is this overlay's training output of `original`, and for
    each covered recording its archive folder holds only `metadata.json`, of the sha256 the index states,
    whose trace sha256 (and that of its provenance) is the original delivery's (package and file) and the
    one the overlay recorded, whose manifest is the original's, and which states every field outside
    `ATOM_UPDATE_FIELDS` as the base's metadata does. Returns the output's record."""
    overlaid, original, update, out = Path(overlaid).resolve(), Path(original).resolve(), Path(update).resolve(), Path(out)
    if out.exists():
        raise OverlayError(f"{out} exists: the overlay is written once, into a new folder")
    upin, ix = load_atom_update(update)
    opin, opkg = check_package(original)
    base_bytes, base_metas, superseded = update_base(overlaid, original, opin, opkg)
    ov = json.loads(base_bytes)
    bf = ov.get("built_from") or {}
    if ov.get("overlay") != OVERLAY_ID or ov.get("split") != "training":
        raise OverlayError(f"{overlaid}: not a training output of this overlay ({OVERLAY_ID})")
    if Path(bf.get("delivery", "")).resolve() != original:
        raise OverlayError(f"{overlaid}: built from {bf.get('delivery')!r}, not {original}")
    if opin["key"] != bf.get("source_version") or _file_sha(original / PACKAGE) != bf.get("package_manifest_sha256"):
        raise OverlayError(f"{overlaid}: its record names another package than {original}'s")
    recs = ov["recordings"]
    if any(v.get("split") != "training" for v in recs.values()):
        raise OverlayError(f"{overlaid}: holds a recording outside the training split")
    orec = {r["recording_id"]: r for r in opkg.get("records") or []}
    entries = ix["updated_cases"]
    applied, testing, elsewhere = [], 0, 0
    for e in entries:
        if testing_entry(e):
            if e["recording_id"] in recs:
                raise OverlayError(f"{overlaid}: holds recording {e['recording_id']}, which the update puts in a testing set")
            testing += 1
            continue
        if e["recording_id"] not in recs:
            elsewhere += 1
            continue
        applied.append(e)
    replaced, changes = {}, {}
    with zipfile.ZipFile(update / ATOM_ZIP) as z:
        names = z.namelist()
        for e in applied:
            rid, r9 = e["recording_id"], recs[e["recording_id"]]
            r = orec.get(rid)
            if r is None:
                raise OverlayError(f"recording {rid}: not a record of {original}")
            ofiles = _record_files(r, opin)
            o_trace, o_man = ofiles["trace.json"], ofiles["manifest.json"]
            if _file_sha(case_base(original, opin) / r["extracted_directory"] / "trace.json") != o_trace:
                raise OverlayError(f"recording {rid}: the original delivery's trace is not the sha256 its package states")
            if (r9["trace_sha256_before"], r9["manifest_sha256_before"]) != (o_trace, o_man):
                raise OverlayError(f"recording {rid}: the overlay recorded another original trace or manifest than the delivery's")
            folder = f"cases/{e['case_id']}/{rid}/"
            if [n for n in names if n.startswith(folder) and not n.endswith("/")] != [folder + "metadata.json"]:
                raise OverlayError(f"{update / ATOM_ZIP}: {folder} holds files other than metadata.json, or none")
            nbytes = z.read(folder + "metadata.json")
            if _sha(nbytes) != e["metadata_sha256"]:
                raise OverlayError(f"recording {rid}: the update's metadata is not the sha256 {e['metadata_sha256']} its "
                                   "index states")
            new = json.loads(nbytes)
            prov = ((new.get("provenance") or {}).get("judgment_measurements") or {}).get("trace_sha256")
            if new.get("trace_sha256") != o_trace or prov != o_trace:
                raise OverlayError(f"recording {rid}: the update's metadata states the trace sha256 "
                                   f"{new.get('trace_sha256')} (provenance {prov}), the original delivery's is {o_trace}")
            if new.get("manifest_sha256") != o_man:
                raise OverlayError(f"recording {rid}: the update's metadata names the manifest {new.get('manifest_sha256')}, "
                                   f"the original delivery's is {o_man}")
            rel = str(Path(r9["directory"]) / "metadata.json")
            obytes = base_metas[rel] if rel in base_metas else (overlaid / rel).read_bytes()
            if _sha(obytes) != r9["metadata_sha256"]:
                raise OverlayError(f"recording {rid}: the overlaid metadata is not the sha256 its record states")
            old = json.loads(obytes)
            if (old.get("trace_sha256"), old.get("manifest_sha256")) != (r9["trace_sha256"], r9["manifest_sha256"]):
                raise OverlayError(f"recording {rid}: the overlaid metadata does not name the overlaid files")
            before = old | {"trace_sha256": o_trace, "manifest_sha256": o_man}
            other = [k for k in dict.fromkeys(list(before) + list(new)) if k not in ATOM_UPDATE_FIELDS
                     and (k not in new or k not in before or json_diff(before[k], new[k]))]
            if other:
                raise OverlayError(f"recording {rid}: the update changes {other}, outside the fields it states "
                                   f"{list(ATOM_UPDATE_FIELDS)}")
            meta = dict(new)
            meta["trace_sha256"], meta["manifest_sha256"] = old["trace_sha256"], old["manifest_sha256"]
            mtext = (json.dumps(meta, indent=2) + "\n").encode("utf-8")
            replaced[rel] = mtext
            changes[rid] = {
                "status": "complete" if e["complete"] else "partial", "metadata_sha256_update": e["metadata_sha256"],
                "metadata_sha256_overlaid": r9["metadata_sha256"], "metadata_sha256": _sha(mtext),
                "fields_added": [k for k in new if k not in before],
                "fields_removed": [k for k in before if k not in new],
                "fields_changed": [k for k in new if k in before and new[k] != before[k]],
                "label_contract": label_contract(meta)}
            if e["sets"] != r9["sets"]:
                changes[rid]["sets_stated_by_update"] = e["sets"]

    script, shared_script = Path(__file__).resolve(), Path(split.__file__).resolve()
    record = json.loads(base_bytes)
    for rid, c in changes.items():
        record["recordings"][rid] |= {"metadata_sha256_overlaid": c["metadata_sha256_overlaid"],
                                      "metadata_sha256": c["metadata_sha256"], "label_contract": c["label_contract"],
                                      "metadata_update": {k: v for k, v in c.items() if k not in
                                                          ("metadata_sha256", "metadata_sha256_overlaid", "label_contract")}}
    record["labels"]["refused_by_label_contract"] = sorted(r for r, v in record["recordings"].items() if v["label_contract"])
    placed = base_metas | replaced
    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    counts = {"metadata_replaced": 0, "metadata_restored_to_base": 0, "traces_hardlinked": 0, "traces_copied": 0,
              "videos_hardlinked": 0, "videos_copied": 0, "copied_unchanged": 0}
    try:
        tmp.mkdir(parents=True)
        for p in sorted(overlaid.rglob("*")):
            rel = str(p.relative_to(overlaid))
            if p.is_dir() or rel == "OVERLAY.json":
                continue
            dst = tmp / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            if rel in placed:
                dst.write_bytes(placed[rel])
                counts["metadata_replaced" if rel in replaced else "metadata_restored_to_base"] += 1
            elif p.name in (VIDEO, "trace.json"):
                kind = "videos" if p.name == VIDEO else "traces"
                counts[f"{kind}_{'hardlinked' if _link_or_copy(p, dst) else 'copied'}"] += 1
            else:
                shutil.copyfile(p, dst)
                counts["copied_unchanged"] += 1
        if counts["metadata_replaced"] + counts["metadata_restored_to_base"] != len(placed):
            raise OverlayError(f"{overlaid}: a covered recording's metadata is not in the output's tree")
        record["metadata_update"] = {
            "script": "pipeline/evaluation/overlays/" + script.name, "script_sha256": _sha(script.read_bytes()),
            "migration_script_sha256": _sha(shared_script.read_bytes()),
            "overlaid": str(overlaid), "overlaid_record_sha256": _sha(base_bytes), "original": str(original),
            **({"base": {"rebuilt_from": superseded["output"], "superseded_update": superseded}} if superseded else {}),
            "update": str(update), "update_name": upin["name"], "update_format": upin["format"],
            "update_files": upin["files"], "update_index_created_utc": ix.get("created_utc"),
            "update_fields": list(ATOM_UPDATE_FIELDS),
            "index_entries": {"total": len(entries), "applied_here": len(applied), "testing_skipped_unopened": testing,
                              "training_not_in_this_output": elsewhere},
            "recordings_updated": len(changes), "partial": sorted(r for r, c in changes.items() if c["status"] == "partial"),
            "unchanged": sorted(set(recs) - set(changes)),
            "label_field_changes": {},
            "fields_added": {k: sum(k in c["fields_added"] for c in changes.values())
                             for k in sorted({k for c in changes.values() for k in c["fields_added"]})},
            "fields_removed": {r: c["fields_removed"] for r, c in changes.items() if c["fields_removed"]},
            "fields_changed": {r: c["fields_changed"] for r, c in changes.items() if c["fields_changed"]},
            "sets_stated_by_update": {r: c["sets_stated_by_update"] for r, c in changes.items()
                                      if "sets_stated_by_update" in c},
            "files": counts}
        (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return record


def main(argv: list[str]) -> int:
    if argv[:1] == ["update"]:
        return main_update(argv[1:])
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("delivery")
    p.add_argument("out")
    p.add_argument("--library", default=str(split.PIPELINE / "library"))
    p.add_argument("--jobs", type=int, default=8)
    a = p.parse_args(argv)
    try:
        recs = build(a.delivery, a.out, a.library, a.jobs)
    except split.OverlayError as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    rec = recs.get("training")
    summary = {}
    if rec is not None:
        summary["training"] = ({k: rec[k] for k in ("shared_manifest_sha256", "files", "trace_changes")}
                               | {"folder": a.out,
                                  "sources": {s: {k: v[k] for k in ("source", "manifest_sha256", "recordings")}
                                              for s, v in rec["sources"].items()},
                                  "sets": rec["layout"]["sets"], "labels": rec["labels"]})
    if "testing" in recs:  # the held-out side: where it is and how many, nothing about its recordings
        summary["testing"] = {"folder": str(held_out_path(a.out)), "sets": recs["testing"]["layout"]["sets"]}
    print(json.dumps(summary, indent=1))
    return 0


def main_update(argv: list[str]) -> int:
    p = argparse.ArgumentParser(prog="delivery_published_to_main.py update",
                                description="apply the producer's metadata-only update to an overlaid training output")
    p.add_argument("overlaid")
    p.add_argument("original")
    p.add_argument("update")
    p.add_argument("out")
    a = p.parse_args(argv)
    atoms = (Path(a.update) / ATOM_INDEX).is_file() and not (Path(a.update) / PACKAGE).exists()
    try:
        rec = (build_update_atoms if atoms else build_update)(a.overlaid, a.original, a.update, a.out)
    except split.OverlayError as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    mu = rec["metadata_update"]
    print(json.dumps({"folder": a.out, "recordings": len(rec["recordings"]), "updated": mu["recordings_updated"],
                      "partial": mu["partial"], "unchanged": len(mu["unchanged"]), "index_entries": mu["index_entries"],
                      "label_field_changes": mu["label_field_changes"], "fields_added": mu["fields_added"],
                      "fields_removed": mu["fields_removed"], "fields_changed": mu["fields_changed"],
                      "sets_stated_by_update": len(mu["sets_stated_by_update"]), "files": mu["files"],
                      "refused_by_label_contract": rec["labels"]["refused_by_label_contract"]}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
