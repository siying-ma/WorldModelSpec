"""The published-delivery overlay on synthetic deliveries against the ontology they are pinned to (r9): the pins, the
migration of each source's manifest, the labels kept, the producer's sets kept, the split of the
testing recordings into the held-out folder, and the layout the dataset builder reads. No delivery is
read.

    python -m unittest discover -s pipeline/evaluation/overlays/tests
"""
import hashlib
import json
import shutil
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import r9_library  # noqa: E402
import delivery_1108_to_c42 as o1108  # noqa: E402
import delivery_published_to_main as opub  # noqa: E402
from recorded import dataset  # noqa: E402

#: the ontology the overlays are pinned to (r9), not this tree's
LIBRARY = r9_library.library()
IDS = "splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean"


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def source_manifest(source: str) -> bytes:
    """A manifest of the published sources over the pinned (r9) ontology: every atom the overlay adds is
    missing, the two removed classes absent, `sig.hand_signal` unlisted, the rest `exact`."""
    full = o1108.atom_ids(LIBRARY / IDS)
    added = set(o1108.UNMEASURED) | {f"ru.{n}" for ns in o1108.SPLIT.values() for n in ns}
    atoms = {a: "exact" for a in full if a not in added and a not in o1108.SOURCE_UNLISTED}
    atoms |= {f"ru.{c}": "absent" for c in o1108.SPLIT}
    return (json.dumps({"source": source, "reid_gap": 0, "atoms": atoms}, indent=2) + "\n").encode()


MAN_A, MAN_B = source_manifest("src-a"), source_manifest("src-b-v11")
#: what main's ontology has and a per-user source below never listed
UNLISTED_P = "st.railway_track"


def per_user_manifest(source: str, unlisted: tuple = ()) -> bytes:
    """A manifest of main's per-user contract: every atom of the pinned (r9) ontology but `sig.hand_signal`
    and `unlisted`, `st.grade` and `st.curvature` declared by an estimate class, the rest `exact`."""
    full = o1108.atom_ids(LIBRARY / IDS)
    atoms = {a: "exact" for a in sorted(full) if a not in o1108.SOURCE_UNLISTED and a not in unlisted}
    atoms |= {"st.grade": "estimate:local_gradient", "st.curvature": "estimate:local_geometry", "ru.tow_car": "absent"}
    return (json.dumps({"source": source, "reid_gap": 0, "atoms": atoms}, indent=2) + "\n").encode()


MAN_P, MAN_P2 = per_user_manifest("src-p"), per_user_manifest("src-p", (UNLISTED_P,))
PER_USER_USERS = [{"track": 1, "classes": ["motor_vehicle"], "unobserved_classes": ["emergency_vehicle", "tow_car"],
                   "road_grade": 0.0312, "road_curvature": -0.0025},
                  {"track": 2, "classes": ["motor_vehicle", "emergency_vehicle"], "unobserved_classes": ["limousine"],
                   "road_grade": -1e-05},
                  {"track": 3, "unobserved_classes": ["pedestrian"]}]


def per_user_trace(users=PER_USER_USERS) -> bytes:
    """A per-user trace written with spacing the overlay's own serialisation would not reproduce."""
    road = {k: v for k, v in ROAD.items() if k not in ("grade", "curvature")}
    return json.dumps({"scenes": [{"t": t, "subject": 1, "users": users, "structures": [road]} for t in (0, 50)]},
                      indent=1).encode()
ROAD = {"id": 4, "kind": "roadway", "boundary": [[0, 0], [9, 0], [9, 9]], "grade": 0.05, "curvature": -0.01}


def trace_doc(classes=("motor_vehicle",)) -> bytes:
    users = [{"track": 1, "classes": list(classes), "unobserved_classes": ["tour_bus_or_limousine", "emergency_vehicle"]},
             {"track": 2, "classes": [], "unobserved_classes": ["trailer_or_combination", "pedestrian"]}]
    return json.dumps({"scenes": [{"t": t, "subject": 1, "users": users, "structures": [ROAD]} for t in (0, 50)]}).encode()


MIGRATED_USERS = [{"track": 1, "classes": ["motor_vehicle"],
                   "unobserved_classes": ["tour_or_shuttle_bus", "limousine", "emergency_vehicle", "tow_car", "trimobile"]},
                  {"track": 2, "classes": [],
                   "unobserved_classes": ["trailer", "vehicle_combination", "pedestrian", "tow_car", "trimobile"]}]

# comparison delivery: no sets stated, label key `label`
REC39 = [{"rid": "a" * 64, "case": "C1-NRS-1-x-0000", "law": "NRS-1", "label": "judgment call", "jc": True},
         {"rid": "b" * 64, "case": "C1-NRS-1-x-0001", "law": "NRS-1", "label": "violation", "jc": False},
         {"rid": "c" * 64, "case": "C2-NRS-2-y", "law": "NRS-2", "label": "compliant", "jc": False}]
# supplement: sets per record, two manifests, label key `existing_signed_outcome`
STATED = {v: k for k, v in opub.STATED_CONTRACT.items()}
REC26 = [{"rid": "d" * 64, "case": "C3-NRS-3-a", "law": "NRS-3", "label": "violation", "jc": False,
          "sets": ["demo-train", "full-train"], "split": "training"},
         {"rid": "e" * 64, "case": "C3-NRS-3-b", "law": "NRS-3", "label": "judgment call", "jc": True,
          "sets": ["demo-train", "full-train"], "split": "training", "manifest": MAN_B},
         {"rid": "f" * 64, "case": "testing__C4__NRS-4__probe", "law": "NRS-4", "label": "judgment call", "jc": True,
          "sets": ["demo-test"], "split": "testing"},
         {"rid": "9" * 64, "case": "C5-NRS-4-z", "law": "NRS-4", "label": "not applicable", "jc": False,
          "sets": ["demo-test", "full-test"], "split": "testing"}]


def make_pub(root: Path, recs, sup: bool, traces: dict | None = None, new: bool = False) -> Path:
    """A canonical-recording-links-v1 delivery of `recs`: the comparison delivery's package shape, the
    supplement's (`sup`), or that of the later exports (`new`: a list of source manifests, the earlier
    exports named, each record's contract stated); returns its root."""
    root.mkdir(parents=True)
    records = []
    for i, r in enumerate(recs, 1):
        dname = f"{r['case']}--{r['rid'][:12]}"
        d = root / dname
        (d / "evidence").mkdir(parents=True)
        tr = (traces or {}).get(r["rid"], trace_doc())
        man = r.get("manifest", MAN_A)
        files = {"trace.json": tr, "manifest.json": man, "video.webm": b"\x1aE\xdf\xa3 not a video " + bytes([i]),
                 "evidence/expected_label.json": json.dumps({"expected_label": r["label"]}).encode(),
                 "evidence/accepted_case_definition.json": b'{"definition": 1}'}
        meta = {"case_id": r["case"], "cell_id": r["case"].replace("testing__", "").split("-")[0].split("__")[0],
                "law_id": r["law"], "recording_id": r["rid"], "status": "accepted", "expected_label": r["label"],
                "judgment_sweep": r["jc"], "label_record": {"expected_label": r["label"]},
                "trace_sha256": sha(tr), "manifest_sha256": sha(man), "delivery_layout": opub.LAYOUT_IN}
        files["metadata.json"] = json.dumps(meta, indent=2).encode()
        for f, b in files.items():
            (d / f).write_bytes(b)
        sums = {f: sha(b) for f, b in files.items()}
        (d / "SHA256SUMS").write_text("".join(f"{h}  {f}\n" for f, h in sorted(sums.items())))
        (d / "README.md").write_text("case\n")
        rec = {"case_id": r["case"], "recording_id": r["rid"], "law_id": r["law"],
               "zip": f"{i:02d}-{dname}.zip", "extracted_directory": dname, "bytes": 1,
               "sha256": sha(dname.encode()), "file_sha256": sums}
        rec |= {"sets": r["sets"], "split": r["split"], "existing_signed_outcome": r["label"]} if sup else {"label": r["label"]}
        if new:
            rec["export_contract_generation"] = r.get("contract", STATED[opub.PRIOR])
        records.append(rec)
    if new:
        pkg = {"source_manifests": [{"path": "/x/v77.json", "sha256": "new-a"}, {"path": "/x/p27.json", "sha256": "new-b"}],
               "prior_export_manifests": [{"path": "/x/39.json", "sha256": "o39-sha"}, {"path": "/x/26.json", "sha256": "o26-sha"}],
               "records": records}
    else:
        pkg = {"source_manifest": "/x/work-delivery-manifest.json",
               "source_manifest_sha256": "sup-sha" if sup else "src-sha", "records": records}
    if sup and not new:
        pkg["original39_manifest_sha256"] = "o39-sha"
    (root / "package-manifest.json").write_text(json.dumps(pkg))
    index = "00-INDEX-x.zip" if sup else "00-INDEX.zip"
    (root / "SHA256SUMS").write_text(f"{sha(b'index')}  {index}\n" + "".join(f"{r['sha256']}  {r['zip']}\n" for r in records))
    (root / "README.md").write_text("delivery\n")
    if not sup:
        (root / "comparison-groups.md").write_text("groups\n")
    return root


def pins(dl: Path, **over) -> dict:
    """The pin table with the synthetic deliveries' digests in place of the real ones."""
    sums = sha((dl / "SHA256SUMS").read_bytes())
    p39 = {"name": "c39", "root_sums_sha256": sums, "index_zip": "00-INDEX.zip",
           "root_files": [opub.PACKAGE, opub.SUMS, "README.md", "comparison-groups.md"],
           "manifests": {sha(MAN_A): ("src-a", opub.PRIOR)}, "shared": sha(MAN_A), "sets": None, "label": "label",
           "contract": None, "prior_exports": [], "source_manifests": ["src-sha"]}
    p26 = {"name": "s26", "root_sums_sha256": sums, "index_zip": "00-INDEX-x.zip",
           "root_files": [opub.PACKAGE, opub.SUMS, "README.md"],
           "manifests": {sha(MAN_A): ("src-a", opub.PRIOR), sha(MAN_B): ("src-b-v11", opub.PRIOR)},
           "shared": sha(MAN_A), "sets": "record", "label": "existing_signed_outcome", "contract": None,
           "prior_exports": ["o39-sha"], "source_manifests": ["sup-sha"]}
    pnew = p26 | {"name": "n39", "source_manifests": ["new-a", "new-b"], "prior_exports": ["o39-sha", "o26-sha"],
                  "manifests": {sha(MAN_A): ("src-a", opub.PRIOR), sha(MAN_P): ("src-p", opub.PER_USER),
                                sha(MAN_P2): ("src-p", opub.PER_USER)},
                  "shared": sha(MAN_P), "contract": "export_contract_generation"}
    return {"src-sha": p39 | over, "sup-sha": p26 | over, "new-b": pnew | over}


class _Tmp(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def build(self, dl: Path, **over) -> dict:
        with mock.patch.object(opub, "DELIVERIES", pins(dl, **over)):
            return opub.build(dl, self.root / "out", LIBRARY, jobs=1)

    def refused(self, dl: Path, pattern: str, **over):
        with self.assertRaisesRegex(o1108.OverlayError, pattern):
            self.build(dl, **over)
        for name in ("out", "out.partial", "out-heldout", "out-heldout.partial"):
            self.assertFalse((self.root / name).exists(), name)


class Comparison39(_Tmp):
    def test_layout_labels_and_migration(self):
        dl = make_pub(self.root / "dl", REC39, sup=False)
        recs = self.build(dl)
        self.assertEqual(list(recs), ["training"])
        self.assertFalse((self.root / "out-heldout").exists())
        rec = recs["training"]
        out = self.root / "out"
        rows, shared, selection = dataset.read_delivery(out)
        self.assertEqual([r["recording_id"] for r in rows], [r["rid"] for r in REC39])
        self.assertTrue(all(dataset.held_out(r, selection) is None for r in rows))
        for r, x in zip(rows, REC39):
            d = out / Path(r["trace"]).parent
            src = dl / f"{x['case']}--{x['rid'][:12]}"
            self.assertEqual(Path(r["trace"]).parts[:3], ("work", "demo-train", src.name))
            meta_in, meta = json.loads((src / "metadata.json").read_text()), json.loads((d / "metadata.json").read_text())
            self.assertEqual({k for k in meta_in if meta_in[k] != meta[k]}, {"trace_sha256", "manifest_sha256"})
            self.assertEqual(meta["trace_sha256"], sha((d / "trace.json").read_bytes()))
            self.assertEqual(meta["manifest_sha256"], sha((d / "manifest.json").read_bytes()))
            for f in ("video.webm", "README.md", "SHA256SUMS", "evidence/expected_label.json",
                      "evidence/accepted_case_definition.json"):
                self.assertEqual((d / f).read_bytes(), (src / f).read_bytes(), f)
            scenes = json.loads((d / "trace.json").read_text())["scenes"]
            self.assertEqual(scenes[0]["users"], MIGRATED_USERS)
            self.assertEqual(scenes[0]["structures"], [{k: v for k, v in ROAD.items() if k not in ("grade", "curvature")}])
        for f in ("package-manifest.json", "SHA256SUMS", "README.md", "comparison-groups.md"):
            self.assertEqual((out / f).read_bytes(), (dl / f).read_bytes())
        self.assertTrue(rec["root_files"]["copied"])
        man = json.loads(shared["inputs/shared/manifest.json"])
        self.assertEqual(man["source"], f"src-a+{o1108.OVERLAY_ID}")
        for a in ("st.grade", "st.curvature", "ru.trimobile", "ru.tow_car", "dev.governs_sidewalk",
                  "dev.governs_parking_space"):
            self.assertEqual(man["atoms"][a], "absent", a)
        self.assertNotIn("facts", man)
        self.assertEqual(sorted(set(o1108.atom_ids(LIBRARY / IDS)) - set(man["atoms"])), sorted(o1108.SOURCE_UNLISTED))
        self.assertEqual(shared["sets/demo-train/manifest.json"], shared["inputs/shared/manifest.json"])
        self.assertEqual(sorted(p.name for p in (out / "sets").iterdir()), ["demo-train"])
        self.assertFalse(json.loads(shared["sets/demo-train/scope.json"])["sets_stated_by_producer"])
        self.assertEqual(rec["labels"], {"kept": {"judgment call": 1, "violation": 1, "compliant": 1}, "rewritten_count": 0,
                                         "refused_by_label_contract": []})
        self.assertEqual(rec["files"]["videos_hardlinked"] + rec["files"]["videos_copied"], 3)
        self.assertEqual(rec["trace_changes"]["unobserved trimobile added (classified user)"], 12)
        self.assertEqual(rec["trace_changes"]["structure grade dropped"], 6)
        # the dataset builder accepts the result
        meta = dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        self.assertEqual((meta["counts"]["recordings"], meta["counts"]["labelled"], meta["counts"]["unlabelled"]),
                         (3, 2, 1))
        idx = {r["recording_id"]: r for r in dataset.Dataset(self.root / "ds").rows}
        self.assertEqual((idx["a" * 64]["verdict"], idx["a" * 64]["recorded_label"]), ("", "judgment call"))

    def test_wrong_recording_manifest_refused(self):
        self.refused(make_pub(self.root / "dl", REC39, sup=False), "none of the pinned", manifests={"0" * 64: ("src-a", opub.PRIOR)})

    def test_unknown_delivery_refused(self):
        dl = make_pub(self.root / "dl", REC39, sup=False)
        with self.assertRaisesRegex(o1108.OverlayError, r"package source manifests \['src-sha'\]; this overlay is pinned"):
            opub.build(dl, self.root / "out", LIBRARY, jobs=1)

    def test_wrong_root_sums_refused(self):
        self.refused(make_pub(self.root / "dl", REC39, sup=False), "SHA256SUMS: not the pinned", root_sums_sha256="0" * 64)

    def test_trace_not_the_metadata_sha_refused(self):
        dl = make_pub(self.root / "dl", REC39, sup=False)
        d = next(dl.glob("C2-*"))
        (d / "trace.json").write_bytes(trace_doc() + b" ")
        self.refused(dl, "does not have the sha256")

    def test_removed_or_predated_class_in_classes_refused(self):
        for cls in ("trailer_or_combination", "trimobile"):
            with self.subTest(cls=cls):
                dl = make_pub(self.root / cls, REC39, sup=False, traces={"c" * 64: trace_doc(("motor_vehicle", cls))})
                self.refused(dl, rf"classified \['{cls}'\]")

    def test_stray_file_refused(self):
        dl = make_pub(self.root / "dl", REC39, sup=False)
        (next(dl.glob("C2-*")) / "extra.json").write_text("{}")
        self.refused(dl, "not the files its SHA256SUMS lists")

    def test_out_written_once(self):
        dl = make_pub(self.root / "dl", REC39, sup=False)
        for name in ("out", "out-heldout"):
            with self.subTest(name=name):
                (self.root / name).mkdir()
                with mock.patch.object(opub, "DELIVERIES", pins(dl)), \
                        self.assertRaisesRegex(o1108.OverlayError, "written once"):
                    opub.build(dl, self.root / "out", LIBRARY, jobs=1)
                (self.root / name).rmdir()


class Supplement26(_Tmp):
    def test_test_recordings_split_off_two_sources_and_the_builder_reads_training(self):
        dl = make_pub(self.root / "dl", REC26, sup=True)
        recs = self.build(dl)
        self.assertEqual(list(recs), ["training", "testing"])
        out, held = self.root / "out", self.root / "out-heldout"
        want = {out: (["d", "e"], "demo-train", ["demo-train", "full-train"]),
                held: (["f", "9"], "demo-test", ["demo-test", "full-test"])}
        for o, (ids, home, sets) in want.items():
            text = (o / "recordings.csv").read_text()
            listed = [line.split(",")[0][0] for line in text.splitlines()[1:]]
            self.assertEqual(listed, ids, o.name)
            self.assertEqual(sorted(p.name for p in (o / "work").iterdir()), [home])
            self.assertEqual(sorted(p.name for p in (o / "sets").iterdir()), sorted(sets))
            # no output names a recording it does not hold
            others = {x["rid"] for x in REC26} - {x["rid"] for x in REC26 if x["rid"][0] in ids}
            for p in o.rglob("*"):
                if p.is_file() and p.suffix in (".csv", ".json", ".md", "") and p.name != "video.webm":
                    body = p.read_bytes()
                    self.assertFalse(any(rid.encode() in body or rid[:12].encode() in body for rid in others), p)
            self.assertFalse((o / "package-manifest.json").exists())
            self.assertFalse(recs["training" if o == out else "testing"]["root_files"]["copied"])
        self.assertEqual(recs["training"]["built_from"]["outputs"], {"training": "out", "testing": "out-heldout"})
        for s, want_ids in (("demo-train", ["d", "e"]), ("full-train", ["d", "e"]), ("demo-test", ["f", "9"]),
                            ("full-test", ["9"])):
            o = out if opub.SET_SPLIT[s] == "training" else held
            sel = json.loads((o / "sets" / s / "selection.json").read_text())
            self.assertEqual([m["recording_id"][0] for m in sel["members"]], want_ids, s)
            self.assertTrue(all(m["set"] == s and m["split"] == opub.SET_SPLIT[s] for m in sel["members"]))
            self.assertTrue(json.loads((o / "sets" / s / "scope.json").read_text())["sets_stated_by_producer"])
        rows, shared, selection = dataset.read_delivery(out)
        self.assertTrue(all(dataset.held_out(r, selection) is None for r in rows))
        # one migrated manifest per source; the shared one is the pinned source's
        mans = {json.loads((out / Path(r["trace"]).parent / "manifest.json").read_text())["source"] for r in rows}
        self.assertEqual(mans, {f"src-a+{o1108.OVERLAY_ID}", f"src-b-v11+{o1108.OVERLAY_ID}"})
        self.assertEqual(json.loads(shared["inputs/shared/manifest.json"])["source"], f"src-a+{o1108.OVERLAY_ID}")
        self.assertEqual(sorted(v["recordings"] for v in recs["training"]["sources"].values()), [1, 1])
        self.assertEqual(sorted(v["recordings"] for v in recs["testing"]["sources"].values()), [0, 2])
        self.assertEqual(json.loads((out / "sets/demo-train/scope.json").read_text())["source_version"], "sup-sha")
        self.assertEqual(recs["training"]["labels"]["kept"], {"violation": 1, "judgment call": 1})
        for r in rows:
            self.assertEqual(json.loads((out / r["trace"]).read_text())["scenes"][0]["users"], MIGRATED_USERS)
        # the builder reads the training output whole
        meta = dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        self.assertEqual(meta["counts"]["recordings"], 2)

    def test_a_delivery_of_testing_recordings_only_writes_the_held_out_folder(self):
        recs = self.build(make_pub(self.root / "dl", REC26[2:], sup=True))
        self.assertEqual(list(recs), ["testing"])
        self.assertFalse((self.root / "out").exists())
        self.assertTrue(recs["testing"]["root_files"]["copied"])

    def test_sets_and_split_must_agree(self):
        bad = [dict(REC26[0], split="testing")]
        self.refused(make_pub(self.root / "a", bad, sup=True), "is not the split of its sets")
        bad = [dict(REC26[0], sets=["full-train"])]
        self.refused(make_pub(self.root / "b", bad, sup=True), "name no demo set")
        bad = [dict(REC26[0], sets=["demo-validation"])]
        self.refused(make_pub(self.root / "c", bad, sup=True), "not distinct known sets")

    def test_label_must_be_the_package_s(self):
        dl = make_pub(self.root / "dl", REC26, sup=True)
        pkg = json.loads((dl / "package-manifest.json").read_text())
        pkg["records"][0]["existing_signed_outcome"] = "compliant"
        (dl / "package-manifest.json").write_text(json.dumps(pkg))
        self.refused(dl, "label is not the package's")

    def test_labels_are_copied_and_the_label_contract_only_reported(self):
        recs = [REC26[0], dict(REC26[1], jc=False), dict(REC26[2], label="maybe")]
        dl = make_pub(self.root / "dl", recs, sup=True)
        built = self.build(dl)
        rec = built["training"] | {"recordings": built["training"]["recordings"] | built["testing"]["recordings"],
                                   "labels": {"refused_by_label_contract": sorted(
                                       built["training"]["labels"]["refused_by_label_contract"]
                                       + built["testing"]["labels"]["refused_by_label_contract"])}}
        for x in recs:
            o = "out" if x["split"] == "training" else "out-heldout"
            d = self.root / o / rec["recordings"][x["rid"]]["directory"]
            meta = json.loads((d / "metadata.json").read_text())
            self.assertEqual((meta["expected_label"], meta["judgment_sweep"]), (x["label"], x["jc"]))
        self.assertEqual(rec["labels"]["refused_by_label_contract"], [recs[2]["rid"]])
        self.assertIsNone(rec["recordings"][recs[1]["rid"]]["label_contract"])      # the sweep flag is not read
        self.assertIsNone(rec["recordings"][recs[0]["rid"]]["label_contract"])

    def test_named_comparison_package_pinned(self):
        self.refused(make_pub(self.root / "dl", REC26, sup=True), "names the earlier exports' packages",
                     prior_exports=["0" * 64])


# later exports: each record states its contract; prior-contract and per-user manifests side by side
RECNEW = [{"rid": "1" * 64, "case": "C6-NRS-5-a", "law": "NRS-5", "label": "judgment call", "jc": True,
           "sets": ["demo-train", "full-train"], "split": "training", "manifest": MAN_P, "contract": STATED[opub.PER_USER]},
          {"rid": "2" * 64, "case": "C6-NRS-5-b", "law": "NRS-5", "label": "violation", "jc": False,
           "sets": ["demo-train", "full-train"], "split": "training", "manifest": MAN_P2,
           "contract": STATED[opub.PER_USER]},
          {"rid": "3" * 64, "case": "C7-NRS-6-a", "law": "NRS-6", "label": "compliant", "jc": False,
           "sets": ["demo-train", "full-train"], "split": "training", "manifest": MAN_A, "contract": STATED[opub.PRIOR]}]
PER_USER_TRACES = {"1" * 64: per_user_trace(), "2" * 64: per_user_trace()}


class PerUserContract(_Tmp):
    def test_per_user_values_pass_through_and_only_the_missing_atoms_are_declared(self):
        dl = make_pub(self.root / "dl", RECNEW[:2], sup=True, new=True, traces=PER_USER_TRACES)
        rec = self.build(dl)["training"]
        out = self.root / "out"
        rows, shared, _sel = dataset.read_delivery(out)
        for r, x in zip(rows, RECNEW[:2]):
            d, src = out / Path(r["trace"]).parent, dl / f"{x['case']}--{x['rid'][:12]}"
            # the trace is the source's, byte for byte, and the metadata still names it
            self.assertEqual((d / "trace.json").read_bytes(), (src / "trace.json").read_bytes())
            meta = json.loads((d / "metadata.json").read_text())
            self.assertEqual(meta["trace_sha256"], json.loads((src / "metadata.json").read_text())["trace_sha256"])
            self.assertEqual(meta["manifest_sha256"], sha((d / "manifest.json").read_bytes()))
            man_in, man = json.loads(x["manifest"]), json.loads((d / "manifest.json").read_text())
            added = {a: v for a, v in man["atoms"].items() if man_in["atoms"].get(a) != v}
            self.assertEqual(added, {UNLISTED_P: "absent"} if x["manifest"] == MAN_P2 else {})
            self.assertEqual({a: man_in["atoms"][a] for a in man_in["atoms"]}, {a: man["atoms"][a] for a in man_in["atoms"]})
            self.assertEqual(sorted(set(o1108.atom_ids(LIBRARY / IDS)) - set(man["atoms"])), sorted(o1108.SOURCE_UNLISTED))
            self.assertEqual(man["source"], "src-p+c42-per-user-v1-r9")
            self.assertEqual((man["built_from"]["contract"], man["built_from"]["rulings"]), (opub.PER_USER, []))
        self.assertEqual(rec["files"]["traces_rewritten"], 0)
        self.assertEqual(rec["files"]["traces_hardlinked_unchanged"] + rec["files"]["traces_copied_unchanged"], 2)
        self.assertEqual(rec["trace_changes"]["users with road_grade"], 8)
        self.assertEqual(rec["trace_changes"]["users with road_curvature"], 4)
        changes = {v["changes"]["declared_absent"].__len__() for v in rec["sources"].values()}
        self.assertEqual(changes, {0, 1})
        for v in rec["sources"].values():
            self.assertEqual(v["changes"]["per_user_kept"],
                             {"st.grade": "estimate:local_gradient", "st.curvature": "estimate:local_geometry"})
        self.assertEqual(json.loads(shared["inputs/shared/manifest.json"])["atoms"]["st.grade"], "estimate:local_gradient")
        # the builder reads it and the projected traces keep every user's grade and curvature
        meta = dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        self.assertEqual(meta["counts"]["recordings"], 2)
        ds = dataset.Dataset(self.root / "ds")
        for r in ds.rows:
            users = json.loads(ds.files(r["recording_id"])["trace"].read_text())["scenes"][0]["users"]
            self.assertEqual([(u.get("road_grade"), u.get("road_curvature")) for u in users],
                             [(0.0312, -0.0025), (-1e-05, None), (None, None)])
            self.assertEqual([u.get("classes") for u in users], [u.get("classes") for u in PER_USER_USERS])

    def test_mixed_delivery_migrates_each_manifest_by_its_contract(self):
        dl = make_pub(self.root / "dl", RECNEW, sup=True, new=True, traces=PER_USER_TRACES)
        rec = self.build(dl)["training"]
        out = self.root / "out"
        self.assertEqual({v["source"]: v["contract"] for v in rec["sources"].values()},
                         {"src-p+c42-per-user-v1-r9": opub.PER_USER, f"src-a+{o1108.OVERLAY_ID}": opub.PRIOR})
        self.assertEqual(rec["files"]["traces_rewritten"], 1)
        rows, _shared, _sel = dataset.read_delivery(out)
        by = {r["recording_id"]: out / Path(r["trace"]).parent for r in rows}
        prior = json.loads((by["3" * 64] / "manifest.json").read_text())
        self.assertEqual((prior["atoms"]["st.grade"], prior["atoms"]["ru.trimobile"]), ("absent", "absent"))
        self.assertEqual(prior["built_from"]["rulings"], o1108.RULINGS)
        self.assertEqual(json.loads((by["3" * 64] / "trace.json").read_text())["scenes"][0]["users"], MIGRATED_USERS)
        for rid in ("1" * 64, "2" * 64):
            self.assertEqual((by[rid] / "trace.json").read_bytes(), PER_USER_TRACES[rid])
        self.assertEqual(json.loads((out / "sets/demo-train/scope.json").read_text())["source_version"], "new-b")
        self.assertEqual(rec["built_from"]["prior_export_manifest_sha256s"], ["o39-sha", "o26-sha"])
        self.assertEqual(rec["labels"]["kept"], {"judgment call": 1, "violation": 1, "compliant": 1})
        self.assertFalse((self.root / "out-heldout").exists())
        meta = dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        self.assertEqual((meta["counts"]["recordings"], meta["counts"]["sources"]), (3, 3))

    def test_stated_contract_must_be_the_manifest_s(self):
        bad = [dict(RECNEW[2], contract=STATED[opub.PER_USER])]
        self.refused(make_pub(self.root / "a", bad, sup=True, new=True), "states its contract")
        bad = [dict(RECNEW[0], contract="current contract: something else")]
        self.refused(make_pub(self.root / "b", bad, sup=True, new=True, traces=PER_USER_TRACES), "states its contract")

    def test_removed_classes_in_a_per_user_trace(self):
        users = [dict(PER_USER_USERS[0], unobserved_classes=["tour_bus_or_limousine", "tow_car"])]
        dl = make_pub(self.root / "a", RECNEW[:1], sup=True, new=True, traces={"1" * 64: per_user_trace(users)})
        rec = self.build(dl)["training"]
        self.assertEqual(rec["files"]["traces_rewritten"], 1)
        self.assertEqual(rec["trace_changes"]["unobserved tour_bus_or_limousine -> tour_or_shuttle_bus + limousine"], 2)
        d = self.root / "out" / rec["recordings"]["1" * 64]["directory"]
        u = json.loads((d / "trace.json").read_text())["scenes"][0]["users"][0]
        self.assertEqual((u["unobserved_classes"], u["road_grade"]), (["tour_or_shuttle_bus", "limousine", "tow_car"], 0.0312))
        self.assertEqual(json.loads((d / "metadata.json").read_text())["trace_sha256"], sha((d / "trace.json").read_bytes()))
        shutil.rmtree(self.root / "out")
        users = [dict(PER_USER_USERS[0], classes=["trailer_or_combination"])]
        dl = make_pub(self.root / "b", RECNEW[:1], sup=True, new=True, traces={"1" * 64: per_user_trace(users)})
        self.refused(dl, r"classified \['trailer_or_combination'\]")

    def test_unknown_source_manifest_list_refused(self):
        dl = make_pub(self.root / "dl", RECNEW, sup=True, new=True, traces=PER_USER_TRACES)
        with mock.patch.object(opub, "DELIVERIES", pins(dl, source_manifests=["new-a"])), \
                self.assertRaisesRegex(o1108.OverlayError, "this overlay is pinned"):
            opub.build(dl, self.root / "out", LIBRARY, jobs=1)


def make_update(root: Path, entries: list[dict], cases: list[dict] = (), traces: dict | None = None) -> Path:
    """A package of the 2026-11-22 shape: `entries` (recording id, case, sets, status, the metadata
    document or None for a file never written, and optional overrides of the index's metadata or trace
    sha256) under `judgment-metadata/` with its index, and `cases` (as `make_pub`'s records, with no
    law in the package's records) as full case folders under `new-cases/`; returns its root."""
    root.mkdir(parents=True)
    jm = root / "judgment-metadata"
    jm.mkdir()
    done, part = [], []
    for x in entries:
        d = jm / x["case"] / x["rid"]
        d.mkdir(parents=True)
        body = b"" if x["meta"] is None else json.dumps(x["meta"], indent=2).encode()
        if x["meta"] is not None:
            (d / "metadata.json").write_bytes(body)
        trace = x.get("trace_sha256") or (x["meta"] or {}).get("trace_sha256", "0" * 64)
        e = {"recording_id": x["rid"], "case_id": x["case"], "sets": x["sets"], "status": x["status"],
             "metadata_path": f"{x['case']}/{x['rid']}/metadata.json",
             "metadata_sha256": x.get("metadata_sha256") or sha(body),
             "judgment_measurement_provenance": {"trace_sha256": trace}}
        (part if x["status"] == "partial" else done).append(e)
    ix = {"metadata_recordings": len(entries), "complete": len(done), "explicitly_partial": len(part),
          "completed_cases": done, "incomplete_cases": part}
    (jm / "index.json").write_text(json.dumps(ix))
    (jm / "INDEX.json").write_text(json.dumps(part[-1:]))
    records = []
    if cases:
        tmp = make_pub(root / "staging", list(cases), sup=True, traces=traces)
        (root / "new-cases").mkdir()
        for r in json.loads((tmp / "package-manifest.json").read_text())["records"]:
            dname = r["extracted_directory"]
            (tmp / dname / "SHA256SUMS").unlink()
            shutil.move(str(tmp / dname), str(root / "new-cases" / dname))
            records.append({"recording_id": r["recording_id"], "case_id": r["case_id"], "zip": "new-cases/" + r["zip"],
                            "extracted_directory": dname, "sha256": r["sha256"], "bytes": 1,
                            "file_sha256": {f"{dname}/{f}": h for f, h in r["file_sha256"].items()},
                            "expected_label": r["existing_signed_outcome"]})
        shutil.rmtree(tmp)
    parts = [{"zip": "judgment-metadata/metadata-01.zip", "recordings": len(entries), "sha256": sha(b"part1")}]
    pkg = {"scope": "update", "source_accepted_manifest": {"path": "/x/current.json", "sha256": "upd-sha"},
           "prior_exports": [{"path": "/x/39.json", "sha256": "o39-sha"}], "records": records, "metadata_parts": parts}
    (root / "package-manifest.json").write_text(json.dumps(pkg))
    (root / "SHA256SUMS").write_text(f"{sha(b'index')}  00-INDEX.zip\n"
                                     + "".join(f"{p['sha256']}  {p['zip']}\n" for p in parts)
                                     + "".join(f"{r['sha256']}  {r['zip']}\n" for r in records))
    (root / "README.md").write_text("update\n")
    return root


def update_pin(up: Path, **over) -> dict:
    """The pin of a synthetic update package, as the real 2026-11-22 package's."""
    real = opub.DELIVERIES["4f4335db63086202ad498b7e0dc8a0d7e490f138d428f2421834745716665f18"]
    mans = {}
    for m in (up / "new-cases").glob("*/manifest.json") if (up / "new-cases").exists() else []:
        mans[sha(m.read_bytes())] = ("src-p", opub.PER_USER)
    files = {f: sha((up / f).read_bytes()) for f in (opub.UPDATE_INDEX, opub.UPDATE_INDEX_LIST)}
    pin = real | {"name": "upd", "source_manifests": ["upd-sha"], "root_sums_sha256": sha((up / "SHA256SUMS").read_bytes()),
                  "prior_exports": ["o39-sha"], "manifests": mans, "shared": next(iter(mans), None),
                  "update": {"package_manifest_sha256": sha((up / "package-manifest.json").read_bytes()), "files": files}}
    return {"upd-sha": pin | over}


def entry(dl: Path, rec: dict, status="complete", sets=None, **meta_over) -> dict:
    """An update entry for a recording of the synthetic delivery `dl`: its delivered metadata with
    measured values added and `meta_over` applied."""
    meta = json.loads((dl / f"{rec['case']}--{rec['rid'][:12]}" / "metadata.json").read_text())
    meta |= {"judgment_measurements": [{"quantity": "kin.speed", "road_user": "subject", "value": 1.0}],
             "provenance": {"judgment_measurements": {"trace_sha256": meta["trace_sha256"]}}} | meta_over
    return {"rid": rec["rid"], "case": rec["case"], "sets": sets or rec["sets"], "status": status, "meta": meta}


class MetadataUpdate(_Tmp):
    def setUp(self):
        super().setUp()
        self.dl = make_pub(self.root / "dl", REC26, sup=True)
        self.build(self.dl)
        self.out = self.root / "out"

    def entries(self) -> list[dict]:
        lr = {"expected_label": "judgment call", "note": "revised"}
        return [entry(self.dl, REC26[0]), entry(self.dl, REC26[1], status="partial", label_record=lr),
                # a testing recording: its metadata file is never written, so opening it would fail
                {"rid": REC26[2]["rid"], "case": REC26[2]["case"], "sets": ["demo-test"], "status": "complete",
                 "meta": None, "metadata_sha256": "0" * 64}]

    def update(self, up: Path, pin_over: dict | None = None) -> dict:
        with mock.patch.object(opub, "DELIVERIES", pins(self.dl) | update_pin(up, **(pin_over or {}))):
            return opub.build_update(self.out, self.dl, up, self.root / "out-m1")

    def refused_update(self, up: Path, pattern: str, **pin_over):
        with self.assertRaisesRegex(o1108.OverlayError, pattern):
            self.update(up, pin_over)
        self.assertFalse((self.root / "out-m1").exists())
        self.assertFalse((self.root / "out-m1.partial").exists())

    def test_update_applied_partial_marked_label_changes_listed_rest_byte_identical(self):
        ents = self.entries()
        rec = self.update(make_update(self.root / "up", ents))
        m1, mu = self.root / "out-m1", rec["metadata_update"]
        self.assertEqual((mu["recordings_updated"], mu["partial"], mu["unchanged"]), (2, [REC26[1]["rid"]], []))
        self.assertEqual(mu["index_entries"], {"total": 3, "applied_here": 2, "testing_skipped_unopened": 1,
                                               "training_not_in_this_output": 0})
        self.assertEqual(list(mu["label_field_changes"]), [REC26[1]["rid"]])
        self.assertEqual(mu["label_field_changes"][REC26[1]["rid"]],
                         [{"path": "label_record.note", "change": "added", "after": "revised"}])
        self.assertEqual(mu["fields_added"], {"judgment_measurements": 2, "provenance": 2})
        self.assertEqual(rec["recordings"][REC26[1]["rid"]]["metadata_update"]["status"], "partial")
        old = json.loads((self.out / "OVERLAY.json").read_text())
        for x, e in zip(REC26[:2], ents):
            v = rec["recordings"][x["rid"]]
            meta = json.loads((m1 / v["directory"] / "metadata.json").read_text())
            want = dict(e["meta"]) | {"trace_sha256": old["recordings"][x["rid"]]["trace_sha256"],
                                      "manifest_sha256": old["recordings"][x["rid"]]["manifest_sha256"]}
            self.assertEqual(meta, want)
            self.assertEqual(list(meta), list(e["meta"]))
            self.assertNotEqual(meta["trace_sha256"], e["meta"]["trace_sha256"])  # a migrated prior-contract trace
            self.assertEqual(meta["trace_sha256"], sha((m1 / v["directory"] / "trace.json").read_bytes()))
            self.assertEqual(sha((m1 / v["directory"] / "metadata.json").read_bytes()), v["metadata_sha256"])
        files = sorted(str(p.relative_to(self.out)) for p in self.out.rglob("*") if p.is_file())
        self.assertEqual(files, sorted(str(p.relative_to(m1)) for p in m1.rglob("*") if p.is_file()))
        changed = {f for f in files if (self.out / f).read_bytes() != (m1 / f).read_bytes()}
        self.assertEqual(changed, {"OVERLAY.json"} | {str(Path(rec["recordings"][x["rid"]]["directory"]) / "metadata.json")
                                                      for x in REC26[:2]})
        # the training output still names no testing recording, and the builder reads it
        body = (m1 / "OVERLAY.json").read_bytes()
        self.assertFalse(REC26[2]["rid"].encode() in body or REC26[3]["rid"].encode() in body)
        self.assertEqual(dataset.build(m1, self.root / "ds", LIBRARY, jobs=1)["counts"]["recordings"], 2)

    def test_uncovered_recordings_copied_unchanged(self):
        rec = self.update(make_update(self.root / "up", self.entries()[:1]))
        self.assertEqual(rec["metadata_update"]["unchanged"], [REC26[1]["rid"]])
        d = rec["recordings"][REC26[1]["rid"]]["directory"]
        self.assertEqual((self.root / "out-m1" / d / "metadata.json").read_bytes(), (self.out / d / "metadata.json").read_bytes())
        self.assertNotIn("metadata_update", rec["recordings"][REC26[1]["rid"]])

    def test_stated_original_trace_sha_must_be_the_delivery_s(self):
        ents = self.entries()
        ents[0]["trace_sha256"] = "1" * 64
        self.refused_update(make_update(self.root / "a", ents), "states the original trace sha256")
        ents = self.entries()
        ents[0]["meta"]["trace_sha256"] = "1" * 64
        ents[0]["trace_sha256"] = json.loads((self.dl / f"{REC26[0]['case']}--{REC26[0]['rid'][:12]}" /
                                              "metadata.json").read_text())["trace_sha256"]
        self.refused_update(make_update(self.root / "b", ents), "metadata states the trace sha256")

    def test_metadata_sha_must_be_the_index_s(self):
        ents = self.entries()
        ents[1]["metadata_sha256"] = "2" * 64
        self.refused_update(make_update(self.root / "a", ents), "not the sha256 .* its index states")

    def test_update_pins_hold(self):
        up = make_update(self.root / "a", self.entries())
        self.refused_update(up, "index.json: missing, or not the pinned",
                            update={"package_manifest_sha256": sha((up / "package-manifest.json").read_bytes()),
                                    "files": {opub.UPDATE_INDEX: "3" * 64}})
        self.refused_update(up, "SHA256SUMS: not the pinned", root_sums_sha256="4" * 64)

    def test_a_training_recording_the_update_puts_in_a_testing_set_is_refused(self):
        ents = self.entries()[:1]
        ents[0]["sets"] = ["demo-test"]
        self.refused_update(make_update(self.root / "a", ents), "puts in a testing set")

    def test_identity_fields_must_not_change(self):
        ents = self.entries()[:1]
        ents[0]["meta"]["law_id"] = "NRS-9"
        self.refused_update(make_update(self.root / "a", ents), r"changes \['law_id'\]")


def make_atom_update(root: Path, entries: list[dict], extra_members: dict | None = None) -> tuple[Path, dict]:
    """An update of the 2026-11-23 layout (`ontology-atom-metadata-delivery-v2`): `entries` (recording id,
    case, sets, `complete`, the metadata document or None for a member never written) in
    `metadata-all.zip` under `cases/<case>/<recording>/`, with `extra_members` (name -> bytes) beside
    them, and the index; returns its root and the pin table for it."""
    root.mkdir(parents=True)
    listed = []
    with zipfile.ZipFile(root / opub.ATOM_ZIP, "w") as z:
        for x in entries:
            name = f"cases/{x['case']}/{x['rid']}/metadata.json"
            body = b"" if x["meta"] is None else json.dumps(x["meta"], indent=1).encode()
            if x["meta"] is not None:
                z.writestr(name, body)
            listed.append({"recording_id": x["rid"], "case_id": x["case"], "sets": x["sets"], "complete": x["complete"],
                           "metadata_path": name, "metadata_sha256": x.get("metadata_sha256") or sha(body),
                           "atom_only_update_validated": True})
        for name, body in (extra_members or {}).items():
            z.writestr(name, body)
    ix = {"format": "ontology-atom-metadata-delivery-v2", "created_utc": "2026-11-23T00:00:00+00:00",
          "metadata_files_updated": len(listed), "updated_cases": listed,
          "completed_cases": [e for e in listed if e["complete"]], "incomplete_cases": [e for e in listed if not e["complete"]]}
    (root / opub.ATOM_INDEX).write_text(json.dumps(ix))
    (root / "README.md").write_text("atom-only update\n")
    files = {f: sha((root / f).read_bytes()) for f in ("README.md", opub.ATOM_INDEX, opub.ATOM_ZIP)}
    return root, {files[opub.ATOM_INDEX]: {"name": "atoms", "format": ix["format"], "files": files,
                                           "recordings": len(listed)}}


def atom_entry(dl: Path, rec: dict, complete=False, sets=None, **meta_over) -> dict:
    """An atom-only update entry for a recording of the synthetic delivery `dl`: its delivered metadata
    with per-scene measured values, their windows, what was left unresolved and their provenance."""
    meta = json.loads((dl / f"{rec['case']}--{rec['rid'][:12]}" / "metadata.json").read_text())
    meta |= {"judgment_measurements": [{"quantity": "kin.speed", "road_user": "subject", "value": 2.0, "unit": "m/s",
                                        "error": {"kind": "unknown"}, "statistic": "instant", "window": "recording@scene-0",
                                        "phrase": "p", "source": "trace"}],
             "judgment_measurement_windows": {"recording": {"start_scene": 0, "end_scene": 1},
                                              "recording@scene-0": {"scene_index": 0, "trace_t": 0}},
             "judgment_measurement_unresolved": [{"authored_observable": "x", "reason": "no_equivalent_ontology_atom"}],
             "provenance": {"judgment_measurements": {"method": "atoms-v2", "trace_sha256": meta["trace_sha256"]}}} | meta_over
    return {"rid": rec["rid"], "case": rec["case"], "sets": sets or rec["sets"], "complete": complete, "meta": meta}


class AtomUpdate(_Tmp):
    """The 2026-11-23 layout: only the update's four fields taken; an earlier update superseded, its base
    rebuilt and checked; testing entries never read."""
    def setUp(self):
        super().setUp()
        self.dl = make_pub(self.root / "dl", REC26, sup=True)
        self.build(self.dl)
        self.out = self.root / "out"

    def entries(self) -> list[dict]:
        return [atom_entry(self.dl, REC26[0], complete=True), atom_entry(self.dl, REC26[1]),
                # a testing recording: no member is written, so reading it would fail
                {"rid": REC26[2]["rid"], "case": REC26[2]["case"], "sets": ["demo-test"], "complete": False,
                 "meta": None, "metadata_sha256": "0" * 64}]

    def atoms(self, overlaid: Path, up: Path, pin: dict, out: str = "out-m2") -> dict:
        with mock.patch.object(opub, "DELIVERIES", pins(self.dl)), mock.patch.object(opub, "ATOM_UPDATES", pin):
            return opub.build_update_atoms(overlaid, self.dl, up, self.root / out)

    def refused_atoms(self, overlaid: Path, up: Path, pin: dict, pattern: str):
        with self.assertRaisesRegex(o1108.OverlayError, pattern):
            self.atoms(overlaid, up, pin)
        self.assertFalse((self.root / "out-m2").exists())
        self.assertFalse((self.root / "out-m2.partial").exists())

    def m1(self) -> Path:
        lr = {"expected_label": "judgment call", "note": "revised"}
        up = make_update(self.root / "up22", [entry(self.dl, REC26[0]), entry(self.dl, REC26[1], status="partial",
                                                                               label_record=lr)])
        with mock.patch.object(opub, "DELIVERIES", pins(self.dl) | update_pin(up)):
            opub.build_update(self.out, self.dl, up, self.root / "out-m1")
        return self.root / "out-m1"

    def test_only_the_update_fields_taken_rest_byte_identical(self):
        ents = self.entries()
        up, pin = make_atom_update(self.root / "up", ents)
        rec = self.atoms(self.out, up, pin)
        m2, mu = self.root / "out-m2", rec["metadata_update"]
        self.assertEqual((mu["recordings_updated"], mu["partial"], mu["unchanged"]), (2, [REC26[1]["rid"]], []))
        self.assertEqual(mu["index_entries"], {"total": 3, "applied_here": 2, "testing_skipped_unopened": 1,
                                               "training_not_in_this_output": 0})
        self.assertEqual(mu["fields_added"], {k: 2 for k in opub.ATOM_UPDATE_FIELDS})
        self.assertNotIn("base", mu)
        self.assertEqual(mu["update_files"], pin[next(iter(pin))]["files"])
        old = json.loads((self.out / "OVERLAY.json").read_text())
        self.assertEqual(mu["overlaid_record_sha256"], sha((self.out / "OVERLAY.json").read_bytes()))
        for x, e in zip(REC26[:2], ents):
            v = rec["recordings"][x["rid"]]
            meta = json.loads((m2 / v["directory"] / "metadata.json").read_text())
            self.assertEqual(meta, dict(e["meta"]) | {"trace_sha256": old["recordings"][x["rid"]]["trace_sha256"],
                                                      "manifest_sha256": old["recordings"][x["rid"]]["manifest_sha256"]})
            self.assertEqual(sha((m2 / v["directory"] / "metadata.json").read_bytes()), v["metadata_sha256"])
        files = sorted(str(p.relative_to(self.out)) for p in self.out.rglob("*") if p.is_file())
        self.assertEqual(files, sorted(str(p.relative_to(m2)) for p in m2.rglob("*") if p.is_file()))
        changed = {f for f in files if (self.out / f).read_bytes() != (m2 / f).read_bytes()}
        self.assertEqual(changed, {"OVERLAY.json"} | {str(Path(rec["recordings"][x["rid"]]["directory"]) / "metadata.json")
                                                      for x in REC26[:2]})
        self.assertEqual(dataset.build(m2, self.root / "ds", LIBRARY, jobs=1)["counts"]["recordings"], 2)

    def test_an_earlier_update_is_superseded_not_stacked(self):
        m1 = self.m1()
        up, pin = make_atom_update(self.root / "up", self.entries())
        direct = self.atoms(self.out, up, pin, "direct")
        rec = self.atoms(m1, up, pin)
        m2, d = self.root / "out-m2", self.root / "direct"
        files = sorted(str(p.relative_to(d)) for p in d.rglob("*") if p.is_file())
        self.assertEqual(files, sorted(str(p.relative_to(m2)) for p in m2.rglob("*") if p.is_file()))
        self.assertEqual([f for f in files if (d / f).read_bytes() != (m2 / f).read_bytes()], ["OVERLAY.json"])
        base = rec["metadata_update"].pop("base")
        self.assertEqual(base["superseded_update"]["record_sha256"], sha((m1 / "OVERLAY.json").read_bytes()))
        self.assertEqual(base["superseded_update"]["metadata_rebuilt"], 2)
        self.assertEqual(rec["metadata_update"].pop("overlaid"), str(m1.resolve()))
        direct["metadata_update"].pop("overlaid")
        self.assertEqual(rec, direct)
        # the label change the earlier update made is gone with it
        meta = json.loads((m2 / rec["recordings"][REC26[1]["rid"]]["directory"] / "metadata.json").read_text())
        self.assertNotIn("note", meta["label_record"])

    def test_a_base_metadata_that_does_not_rebuild_is_refused(self):
        m1 = self.m1()
        d = json.loads((m1 / "OVERLAY.json").read_text())["recordings"][REC26[0]["rid"]]["directory"]
        p = m1 / d / "metadata.json"
        p.write_bytes(p.read_bytes() + b" ")
        up, pin = make_atom_update(self.root / "up", self.entries())
        self.refused_atoms(m1, up, pin, "overlaid metadata is not the sha256")

    def test_a_field_outside_the_update_fields_is_refused(self):
        ents = self.entries()
        ents[0]["meta"]["expected_label"] = "compliant"
        up, pin = make_atom_update(self.root / "a", ents)
        self.refused_atoms(self.out, up, pin, r"changes \['expected_label'\]")
        ents = self.entries()
        ents[1]["meta"]["extra"] = 1
        up, pin = make_atom_update(self.root / "b", ents)
        self.refused_atoms(self.out, up, pin, r"changes \['extra'\]")

    def test_pins_and_archive_folders_hold(self):
        up, pin = make_atom_update(self.root / "a", self.entries())
        self.refused_atoms(self.out, up, {}, "no pinned atom-only update")
        (up / "stray.json").write_text("{}")
        self.refused_atoms(self.out, up, pin, "does not hold exactly")
        up, pin = make_atom_update(self.root / "b", self.entries(),
                                   {f"cases/{REC26[0]['case']}/{REC26[0]['rid']}/other.json": b"{}"})
        self.refused_atoms(self.out, up, pin, "holds files other than metadata.json")
        ents = self.entries()
        ents[1]["metadata_sha256"] = "2" * 64
        up, pin = make_atom_update(self.root / "c", ents)
        self.refused_atoms(self.out, up, pin, "not the sha256 .* its index states")

    def test_stated_trace_must_be_the_original_s(self):
        ents = self.entries()
        ents[0]["meta"]["provenance"]["judgment_measurements"]["trace_sha256"] = "1" * 64
        up, pin = make_atom_update(self.root / "a", ents)
        self.refused_atoms(self.out, up, pin, "metadata states the trace sha256")

    def test_a_training_recording_the_update_puts_in_a_testing_set_is_refused(self):
        ents = self.entries()[:1]
        ents[0]["sets"] = ["demo-test"]
        up, pin = make_atom_update(self.root / "a", ents)
        self.refused_atoms(self.out, up, pin, "puts in a testing set")


class NewCases22(_Tmp):
    """The 2026-11-22 package's new cases: folders under `new-cases/`, no per-case SHA256SUMS, no law in
    the records, sets stated only by the index for the recordings it lists."""
    def test_layout_and_sets_from_the_index(self):
        cases = [dict(RECNEW[0], rid="7" * 64, case="C8-NRS-7-a", law="NRS-7"),
                 dict(RECNEW[1], rid="8" * 64, case="C8-NRS-7-b", law="NRS-7")]
        up = make_update(self.root / "up", [], cases, {"7" * 64: per_user_trace(), "8" * 64: per_user_trace()})
        meta = json.loads((up / "new-cases" / f"C8-NRS-7-a--{'7' * 12}" / "metadata.json").read_text())
        ix = json.loads((up / opub.UPDATE_INDEX).read_text())
        ix["completed_cases"] = [{"recording_id": "7" * 64, "case_id": "C8-NRS-7-a", "sets": ["demo-train", "full-train"],
                                  "status": "complete", "metadata_path": f"C8-NRS-7-a/{'7' * 64}/metadata.json",
                                  "metadata_sha256": sha((up / "new-cases" / f"C8-NRS-7-a--{'7' * 12}" /
                                                          "metadata.json").read_bytes()),
                                  "judgment_measurement_provenance": {"trace_sha256": meta["trace_sha256"]}}]
        ix["complete"] = ix["metadata_recordings"] = 1
        (up / opub.UPDATE_INDEX).write_text(json.dumps(ix))
        with mock.patch.object(opub, "DELIVERIES", update_pin(up)):
            rec = opub.build(up, self.root / "out", LIBRARY, jobs=1)["training"]
        out = self.root / "out"
        self.assertEqual({r: (v["sets"], v["sets_stated"]) for r, v in rec["recordings"].items()},
                         {"7" * 64: (["demo-train", "full-train"], True), "8" * 64: (["demo-train"], False)})
        self.assertEqual(rec["layout"]["sets"], {"demo-train": 2, "full-train": 1})
        self.assertFalse(json.loads((out / "sets/demo-train/scope.json").read_text())["sets_stated_by_producer"])
        self.assertTrue(json.loads((out / "sets/full-train/scope.json").read_text())["sets_stated_by_producer"])
        self.assertEqual(sorted(p.name for p in out.iterdir()),
                         sorted(["OVERLAY.json", "inputs", "package-manifest.json", "README.md", "recordings.csv", "sets",
                                 "SHA256SUMS", "work"]))
        rows, _shared, _sel = dataset.read_delivery(out)
        self.assertEqual({r["law_id"] for r in rows}, {"NRS-7"})
        self.assertEqual(dataset.build(out, self.root / "ds", LIBRARY, jobs=1)["counts"]["recordings"], 2)

    def test_stray_file_refused(self):
        up = make_update(self.root / "up", [], [dict(RECNEW[0], rid="7" * 64, case="C8-NRS-7-a", law="NRS-7")],
                         {"7" * 64: per_user_trace()})
        (next((up / "new-cases").iterdir()) / "extra.json").write_text("{}")
        with mock.patch.object(opub, "DELIVERIES", update_pin(up)), \
                self.assertRaisesRegex(o1108.OverlayError, "not the files the package lists"):
            opub.build(up, self.root / "out", LIBRARY, jobs=1)


class LeftOut(_Tmp):
    """Recordings a pin leaves out: those whose case archive it names as incomplete (the 2026-11-23 package),
    and those stating sets of no demo set (the 2026-11-21 export)."""
    def test_an_incomplete_archive_is_left_out_and_every_other_still_required(self):
        cases = [dict(RECNEW[0], rid="7" * 64, case="C8-NRS-7-a", law="NRS-7"),
                 dict(RECNEW[1], rid="8" * 64, case="C8-NRS-7-b", law="NRS-7")]
        up = make_update(self.root / "up", [], cases, {"7" * 64: per_user_trace(), "8" * 64: per_user_trace()})
        gone = json.loads((up / "package-manifest.json").read_text())["records"][1]
        shutil.rmtree(up / "new-cases" / gone["extracted_directory"])
        incomplete = {gone["zip"]: gone["sha256"]}
        with mock.patch.object(opub, "DELIVERIES", update_pin(up, incomplete=incomplete)):
            rec = opub.build(up, self.root / "out", LIBRARY, jobs=1)["training"]
        out = self.root / "out"
        self.assertEqual(list(rec["recordings"]), ["7" * 64])
        self.assertEqual(rec["built_from"]["left_out"],
                         {"8" * 64: {"case_id": "C8-NRS-7-b", "zip": gone["zip"], "sets": None,
                                     "reason": "not delivered: its case archive is incomplete"}})
        self.assertFalse(rec["root_files"]["copied"])
        self.assertFalse((out / "package-manifest.json").exists())
        self.assertEqual(dataset.build(out, self.root / "ds", LIBRARY, jobs=1)["counts"]["recordings"], 1)
        shutil.rmtree(out)
        for over, pattern in (({gone["zip"]: "0" * 64}, "pinned incomplete archive"),
                              ({"new-cases/99-x.zip": gone["sha256"]}, "pinned incomplete archive"),
                              ({}, "does not hold exactly the package.s case folders")):
            with mock.patch.object(opub, "DELIVERIES", update_pin(up, incomplete=over)), \
                    self.assertRaisesRegex(o1108.OverlayError, pattern):
                opub.build(up, self.root / "out", LIBRARY, jobs=1)
            self.assertFalse(out.exists())

    def test_a_recording_of_no_demo_set_is_left_out_where_the_pin_says_so(self):
        full = dict(RECNEW[1], sets=["full-train"])
        dl = make_pub(self.root / "dl", [RECNEW[0], full], sup=True, new=True, traces=PER_USER_TRACES)
        self.refused(dl, "name no demo set")
        rec = self.build(dl, no_demo_set_left_out=True)["training"]
        self.assertEqual(list(rec["recordings"]), ["1" * 64])
        self.assertEqual(rec["built_from"]["left_out"],
                         {"2" * 64: {"case_id": "C6-NRS-5-b", "zip": f"02-C6-NRS-5-b--{'2' * 12}.zip",
                                     "sets": ["full-train"], "reason": "in no demo set"}})
        self.assertEqual(rec["layout"]["sets"], {"demo-train": 1, "full-train": 1})
        self.assertNotIn("2" * 64, (self.root / "out" / "recordings.csv").read_text())
        self.assertFalse(rec["root_files"]["copied"])
        shutil.rmtree(self.root / "out")
        self.refused(make_pub(self.root / "b", [RECNEW[0], dict(full, split="testing")], sup=True, new=True,
                              traces=PER_USER_TRACES), "is not the split of its sets", no_demo_set_left_out=True)


def make_sets_only(root: Path, recs, traces: dict, parts: int = 0) -> Path:
    """A package of the 2026-11-25 shape: case folders under `new-cases/`, `parts` metadata archives that are
    not placed, its source manifests and earlier exports listed, records stating sets with no split, no law
    and no case folder, each file list keyed `<folder>/<file>`; returns its root."""
    tmp = make_pub(root.with_name(root.name + "-staging"), recs, sup=True, traces=traces)
    base = root / "new-cases"
    base.mkdir(parents=True)
    records = []
    for r in json.loads((tmp / "package-manifest.json").read_text())["records"]:
        dname = r["extracted_directory"]
        (tmp / dname / "SHA256SUMS").unlink()
        shutil.move(str(tmp / dname), str(base / dname))
        records.append({"recording_id": r["recording_id"], "case_id": r["case_id"], "sets": r["sets"],
                        "expected_label": r["existing_signed_outcome"], "zip": f"new-cases/{r['zip']}",
                        "sha256": r["sha256"], "bytes": 1,
                        "file_sha256": {f"{dname}/{f}": h for f, h in r["file_sha256"].items()}})
    shutil.rmtree(tmp)
    ps = [{"zip": f"metadata-updates/metadata-updates-{i:02d}.zip", "recordings": 1, "sha256": sha(bytes([i]))}
          for i in range(1, parts + 1)]
    pkg = {"source_manifests": [{"path": "/x/current.json", "sha256": "n4-a"}, {"path": "/x/prior.json", "sha256": "n4-b"}],
           "previous_exports": [{"path": "/x/17.json", "sha256": "o17-sha"}, {"path": "/x/39.json", "sha256": "o39-sha"}],
           "records": records, "metadata_zip_parts": ps}
    (root / "package-manifest.json").write_text(json.dumps(pkg))
    (root / "SHA256SUMS").write_text(f"{sha(b'index')}  00-INDEX.zip\n" + "".join(f"{p['sha256']}  {p['zip']}\n" for p in ps)
                                     + "".join(f"{r['sha256']}  {r['zip']}\n" for r in records))
    (root / "README.md").write_text("export\n")
    return root


NEW4_KEY = "b99bd4239053e8a24b0c6af035ebced649790be6a30d694ba642d448ce72577d"
NEW29_KEY = "7313aeb5dac28ccb14efaf3771442f2daea66a6dffaef4e92fe04042d566486f"


class SetsOnly25(_Tmp):
    """The package of 2026-11-25: sets stated per record with no split, no law and no case folder in the
    records; case folders under `new-cases/`, with metadata archives that are not placed."""
    def build_pinned(self, dl: Path) -> dict:
        pkg = json.loads((dl / "package-manifest.json").read_text())
        mans = [sha((dl / "new-cases" / next(iter(r["file_sha256"])).split("/")[0] / "manifest.json").read_bytes())
                for r in pkg["records"]]
        pin = opub.DELIVERIES[NEW4_KEY] | {
            "name": "n4-a", "source_manifests": opub.package_sources(pkg), "prior_exports": opub.prior_exports(pkg),
            "root_sums_sha256": sha((dl / "SHA256SUMS").read_bytes()),
            "manifests": {m: ("src-p", opub.PER_USER) for m in mans}, "shared": mans[0]}
        with mock.patch.object(opub, "DELIVERIES", {"n4-a": pin}):
            return opub.build(dl, self.root / "out", LIBRARY, jobs=1)

    def test_new_cases_with_sets_alone(self):
        recs = [dict(RECNEW[0], rid="4" * 64, case="C9-NRS-8-a", law="NRS-8"),
                dict(RECNEW[1], rid="5" * 64, case="C9-NRS-8-b", law="NRS-8", sets=["demo-train"])]
        dl = make_sets_only(self.root / "dl", recs, {"4" * 64: per_user_trace(), "5" * 64: per_user_trace()}, parts=2)
        rec = self.build_pinned(dl)["training"]
        out = self.root / "out"
        self.assertEqual({r: (v["sets"], v["split"], v["sets_stated"]) for r, v in rec["recordings"].items()},
                         {"4" * 64: (["demo-train", "full-train"], "training", True),
                          "5" * 64: (["demo-train"], "training", True)})
        self.assertEqual(rec["built_from"]["prior_export_manifest_sha256s"], ["o17-sha", "o39-sha"])
        self.assertEqual(json.loads((out / "sets/demo-train/scope.json").read_text())["source_version"], "n4-a")
        self.assertEqual(rec["files"]["traces_rewritten"], 0)
        rows, _shared, _sel = dataset.read_delivery(out)
        self.assertEqual({r["law_id"] for r in rows}, {"NRS-8"})
        self.assertEqual(dataset.build(out, self.root / "ds", LIBRARY, jobs=1)["counts"]["recordings"], 2)

    def test_a_testing_set_goes_to_the_held_out_folder(self):
        recs = [dict(RECNEW[0], rid="4" * 64, case="C9-NRS-8-a", law="NRS-8"),
                dict(RECNEW[1], rid="5" * 64, case="C9-NRS-8-b", law="NRS-8", sets=["demo-test", "full-test"])]
        dl = make_sets_only(self.root / "dl", recs, {"4" * 64: per_user_trace(), "5" * 64: per_user_trace()})
        recs_out = self.build_pinned(dl)
        self.assertEqual({sp: sorted(r["recordings"]) for sp, r in recs_out.items()},
                         {"training": ["4" * 64], "testing": ["5" * 64]})

    def test_a_stated_split_mixed_sets_or_a_folderless_record_refused(self):
        recs = [dict(RECNEW[0], rid="4" * 64, case="C9-NRS-8-a", law="NRS-8")]
        dl = make_sets_only(self.root / "a", recs, {"4" * 64: per_user_trace()})
        pkg = json.loads((dl / "package-manifest.json").read_text())
        pkg["records"][0]["split"] = "training"
        (dl / "package-manifest.json").write_text(json.dumps(pkg))
        with self.assertRaisesRegex(o1108.OverlayError, "states a split"):
            self.build_pinned(dl)
        dl = make_sets_only(self.root / "b", [dict(recs[0], sets=["demo-train", "full-test"])], {"4" * 64: per_user_trace()})
        with self.assertRaisesRegex(o1108.OverlayError, "is not the split of its sets"):
            self.build_pinned(dl)
        dl = make_sets_only(self.root / "c", recs, {"4" * 64: per_user_trace()})
        pkg = json.loads((dl / "package-manifest.json").read_text())
        pkg["records"][0]["file_sha256"]["elsewhere/x.json"] = "0" * 64
        (dl / "package-manifest.json").write_text(json.dumps(pkg))
        with self.assertRaisesRegex(o1108.OverlayError, "names no case folder"):
            self.build_pinned(dl)
        self.assertFalse((self.root / "out").exists())


class Pins(unittest.TestCase):
    def test_pins_are_the_real_deliveries(self):
        self.assertEqual({p["name"] for p in opub.DELIVERIES.values()},
                         {"published39-20261117", "new26-after-original39-20261119", "new39-after-previous65-20261120",
                          "new25-after-previous104-20261120", "new29-after-previous129-20261121",
                          "new8-and-judgment-metadata91-20261122", "new17-and-judgment-metadata8-20261123",
                          "training-only-new4-metadata94-20261125"})
        for k, p in opub.DELIVERIES.items():
            self.assertIn(p["shared"], p["manifests"])
            self.assertIn(k, p["source_manifests"])
            self.assertTrue(all(c in (opub.PRIOR, opub.PER_USER) for _s, c in p["manifests"].values()))
        self.assertEqual(o1108.target_ontology(LIBRARY)["atoms_md_sha256"], o1108.PIN_ONTOLOGY_ATOMS_MD_SHA256)

    def test_a_manifest_two_deliveries_pin_has_one_source_and_contract(self):
        seen = {}
        for p in opub.DELIVERIES.values():
            for m, sc in p["manifests"].items():
                self.assertEqual(seen.setdefault(m, sc), sc, m)
        self.assertIn(opub.MANIFESTS_NEW8[0], opub.DELIVERIES[NEW29_KEY]["manifests"])


if __name__ == "__main__":
    unittest.main()
