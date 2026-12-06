"""The training dataset folder, built from one synthetic delivery: recordings grouped into sources by
their manifest, each source's manifest projected once, the labels normalized into the index, a trace
or manifest whose sha256 is not the one its metadata states refused, a held-out recording refused
before its files are read, a dataset of an old layout (an archive-and-revision folder, or an index
with a `judgment_call` column) refused when read, a `judgment call` label read as no label, and a
data version that changes with any input."""
import contextlib
import csv
import hashlib
import io
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from recorded import dataset, labels

IDS = '"kin.speed", "st.lane"'
M1 = {"source": "gen-a", "reid_gap": 0, "atoms": {"kin.speed": "exact", "sig.reverse_lamp": "absent"}}
M2 = {"source": "gen-b", "reid_gap": 0, "atoms": {"kin.speed": "estimate:x", "st.lane": "exact"}}


def fake_library(root: Path, ids: str = IDS) -> Path:
    """A library with only the split atom lists (`full` adds one held-out atom)."""
    for split, xs in (("train", ids), ("full", ", ".join(x for x in (ids, '"sig.reverse_lamp"') if x))):
        p = root / "splits" / split / "TrafficSpec/Core/Vocab/Ontology/Ids.lean"
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(f"def atomIds : List String := [{xs}]\n")
    return root


def scenes_doc(times=(0, 50)) -> bytes:
    return json.dumps({"scenes": [{"t": t, "users": []} for t in times]}).encode()


def make_delivery(root: Path, recs: list[dict], shared: dict = M1, split_of: dict | None = None) -> Path:
    """A restored delivery. Each rec: `rid`, `law`, `label` (str or None), and optionally `jc` (the
    delivery's `judgment_sweep` field, which is not read), `manifest` (dict, default `shared`), `trace`
    (bytes), `meta` (fields overriding the metadata)."""
    rows = []
    members = []
    for r in recs:
        rid, law = r["rid"], r["law"]
        d = root / "work" / dataset.SET / f"C1--{law}" / f"case-{rid}--{rid[:12]}"
        d.mkdir(parents=True)
        trace = r.get("trace", scenes_doc())
        man = (json.dumps(r.get("manifest", shared), indent=2) + "\n").encode()
        (d / "trace.json").write_bytes(trace)
        (d / "manifest.json").write_bytes(man)
        meta = {"recording_id": rid, "case_id": f"case-{rid}", "law_id": law, "expected_label": r["label"],
                "judgment_sweep": r.get("jc", False), "manifest_sha256": hashlib.sha256(man).hexdigest(),
                "trace_sha256": hashlib.sha256(trace).hexdigest(), "status": "accepted", "schema": "final-review-recording-v1",
                **r.get("meta", {})}
        (d / "metadata.json").write_text(json.dumps(meta, indent=2))
        rel = d.relative_to(root)
        rows.append({"recording_id": rid, "case_id": f"case-{rid}", "cell_id": "C1", "law_id": law,
                     "video": str(rel / "video.webm"), "trace": str(rel / "trace.json"), "metadata": str(rel / "metadata.json")})
        members.append({"recording_id": rid, "case_id": f"case-{rid}", "law_id": law, "status": "accepted",
                        "split": (split_of or {}).get(rid, "training")})
    with (root / "recordings.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, dataset.CSV_FIELDS)
        w.writeheader()
        w.writerows(rows)
    (root / "inputs/shared").mkdir(parents=True)
    (root / "inputs/shared/manifest.json").write_text(json.dumps(shared, indent=2) + "\n")
    (root / "inputs/shared/reading.json").write_text("{}")
    s = root / "sets" / dataset.SET
    s.mkdir(parents=True)
    (s / "manifest.json").write_text(json.dumps(shared, indent=2) + "\n")
    (s / "scope.json").write_text(json.dumps({"set_id": dataset.SET, "split": "training", "source_version": "sv"}))
    (s / "selection.json").write_text(json.dumps({"members": members}))
    return root


RECS = [{"rid": "aaa111", "law": "NRS-1", "label": "violation", "jc": True},             # a sweep member: plain
        {"rid": "bbb222", "law": "NRS-1", "label": "compliant", "jc": False},
        {"rid": "ccc333", "law": "NRS-2", "label": "judgment call", "jc": True, "manifest": M2},
        {"rid": "ddd444", "law": "NRS-2", "label": "non_compliant", "jc": False, "manifest": M2}]


class _Fixture(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.lib = fake_library(self.root / "lib")

    def tearDown(self):
        self.tmp.cleanup()

    def delivery(self, recs=RECS, name="dl", **kw) -> Path:
        return make_delivery(self.root / name, recs, **kw)

    def build(self, dl: Path, name="ds", **kw) -> dict:
        return dataset.build(dl, self.root / name, self.lib, jobs=kw.pop("jobs", 1), **kw)

    def labels_file(self, rows, name="human.csv", header=dataset.LABEL_FIELDS) -> Path:
        f = self.root / name
        with f.open("w", newline="") as fh:
            w = csv.writer(fh)
            w.writerow(header)
            w.writerows(rows)
        return f


class Build(_Fixture):

    def test_two_sources_each_manifest_projected_once(self):
        meta = self.build(self.delivery(), jobs=2)
        ds = dataset.Dataset(self.root / "ds")
        s1, s2 = (hashlib.sha256((json.dumps(m, indent=2) + "\n").encode()).hexdigest() for m in (M1, M2))
        self.assertEqual(set(ds.sources), {s1, s2})
        self.assertEqual(sorted(p.name for p in (self.root / "ds/sources").iterdir()), sorted([s1, s2]))
        self.assertEqual({r["recording_id"]: r["source"] for r in ds.rows},
                         {"aaa111": s1, "bbb222": s1, "ccc333": s2, "ddd444": s2})
        self.assertEqual((ds.sources[s1]["recordings"], ds.sources[s1]["shared_manifest"], ds.sources[s2]["shared_manifest"]),
                         (2, True, False))
        # the source's manifest is the one every recording of it reads, projected onto the split
        self.assertEqual(ds.files("aaa111")["manifest"], ds.files("bbb222")["manifest"])
        m = json.loads(ds.files("aaa111")["manifest"].read_text())
        self.assertEqual(m["atoms"], {"kin.speed": "exact", "st.lane": "absent"})
        self.assertEqual(m["source"], "gen-a")
        prj = json.loads((self.root / "ds/sources" / s1 / "projection.json").read_text())
        self.assertEqual((prj["excluded_kind"], prj["added_absent"], prj["input_sha256"]),
                         ({"sig.reverse_lamp": "held_out"}, ["st.lane"], s1))
        self.assertEqual(ds.expected_sha256("aaa111")["manifest"], hashlib.sha256(ds.files("aaa111")["manifest"].read_bytes()).hexdigest())
        # no manifest per recording; a small record per recording
        self.assertEqual(sorted(p.name for p in (self.root / "ds/recordings/aaa111").iterdir()), ["record.json", "trace.json"])
        rec = json.loads(ds.files("aaa111")["record"].read_text())
        self.assertEqual((rec["source"], rec["trace_projection"]["scenes"]), (s1, 2))
        self.assertEqual(rec["trace_projection"]["output_sha256"], ds.row("aaa111")["trace_sha256"])
        self.assertEqual(meta["counts"], {"recordings": 4, "sources": 2, "labelled": 3, "unlabelled": 1, "scenes": 8})
        self.assertEqual(meta["layout"], dataset.LAYOUT)
        self.assertEqual(meta["label_contract"], labels.CONTRACT)
        self.assertEqual(meta["delivery"]["path"], str((self.root / "dl").resolve()))
        self.assertEqual(len(meta["delivery"]["identity"]), 64)

    def test_labels_are_normalized_into_the_index(self):
        self.build(self.delivery())
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual(list(ds.rows[0]), dataset.INDEX_FIELDS)
        got = {r["recording_id"]: (r["verdict"], r["recorded_label"]) for r in ds.rows}
        self.assertEqual(got, {"aaa111": ("violated", "violation"), "bbb222": ("compliant", "compliant"),
                               "ccc333": ("", "judgment call"), "ddd444": ("violated", "non_compliant")})
        self.assertEqual(ds.label("aaa111").verdict, "violated")
        self.assertEqual((ds.label("ccc333").verdict, ds.label("ccc333").recorded_label), (None, "judgment call"))

    def test_an_unknown_label_string_is_refused(self):
        dl = self.delivery([{**RECS[0], "label": "probably fine"}])
        with self.assertRaisesRegex(dataset.DatasetError, "unrecognized label 'probably fine'"):
            self.build(dl)
        self.assertFalse((self.root / "ds").exists())
        self.assertFalse((self.root / "ds.partial").exists())

    def test_a_label_under_another_contract_is_refused_and_the_sweep_flag_is_not_read(self):
        with self.assertRaisesRegex(dataset.DatasetError, "label contract 'v2' is refused"):
            self.build(self.delivery([{**RECS[1], "meta": {"label_contract": "v2"}}]))
        shutil.rmtree(self.root / "dl", ignore_errors=True)
        self.build(self.delivery([{**RECS[1], "meta": {"judgment_sweep": None}}]))
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual(ds.label("bbb222").verdict, "compliant")

    def test_a_trace_or_manifest_sha_mismatch_is_refused(self):
        for which in ("trace", "manifest"):
            with self.subTest(which=which):
                shutil.rmtree(self.root / "dl", ignore_errors=True)
                dl = self.delivery()
                f = next((dl / "work").rglob(f"*bbb222/{which}.json"))
                f.write_bytes(f.read_bytes().replace(b"0", b"1", 1))
                with self.assertRaisesRegex(dataset.DatasetError, f"bbb222: its {which}'s sha256 .* its metadata states"):
                    self.build(dl, jobs=2)
                self.assertFalse((self.root / "ds").exists())
                self.assertFalse((self.root / "ds.partial").exists())

    def test_a_demo_test_recording_is_refused_and_never_read(self):
        dl = self.delivery(split_of={"ddd444": "testing"})
        held = next((dl / "work").rglob("*ddd444"))
        for f in held.iterdir():
            f.write_text("held out: must not be read")
        with self.assertRaisesRegex(dataset.DatasetError, "ddd444: the selection marks it 'testing'"):
            self.build(dl)
        # a recording filed under another set's folder is refused on its path alone
        shutil.rmtree(dl)
        dl = self.delivery()
        moved = dl / "work/demo-test"
        (dl / "work" / dataset.SET).rename(moved)
        text = (dl / "recordings.csv").read_text().replace("work/demo-train/", "work/demo-test/")
        (dl / "recordings.csv").write_text(text)
        with self.assertRaisesRegex(dataset.DatasetError, "outside work/demo-train/"):
            self.build(dl)
        # a recording the selection does not list is refused too
        shutil.rmtree(dl)
        dl = self.delivery()
        sel = dl / "sets" / dataset.SET / "selection.json"
        sel.write_text(json.dumps({"members": json.loads(sel.read_text())["members"][1:]}))
        with self.assertRaisesRegex(dataset.DatasetError, "aaa111: the demo-train selection does not list it"):
            self.build(dl)

    def test_another_set_is_refused(self):
        dl = self.delivery()
        (dl / "sets" / dataset.SET / "scope.json").write_text(json.dumps({"set_id": "demo-test", "split": "testing"}))
        with self.assertRaisesRegex(dataset.DatasetError, "only the demo-train set"):
            self.build(dl)

    def test_exclusions_are_kept_with_their_reasons_and_not_read(self):
        dl = self.delivery()
        next((dl / "work").rglob("*ddd444/trace.json")).write_text("broken")
        meta = self.build(dl, exclude={"ddd444": "operator: trace pending"})
        self.assertEqual(meta["excluded"], {"ddd444": "operator: trace pending"})
        self.assertEqual({r["recording_id"] for r in dataset.Dataset(self.root / "ds").rows}, {"aaa111", "bbb222", "ccc333"})
        with self.assertRaisesRegex(dataset.DatasetError, "does not list"):
            self.build(dl, name="ds2", exclude={"zzz": "x"})

    def test_a_dataset_with_every_recording_excluded_opens_empty(self):
        dl = self.delivery()
        meta = self.build(dl, exclude={r["rid"]: "operator: no training data in this run" for r in RECS})
        self.assertEqual((meta["counts"]["recordings"], meta["sources"]), (0, {}))
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual((ds.rows, ds.data_version), ([], meta["data_version"]))

    def test_a_dataset_is_built_once(self):
        dl = self.delivery()
        self.build(dl)
        with self.assertRaisesRegex(dataset.DatasetError, "exists"):
            self.build(dl)

    def test_the_command_line_builds_and_refuses_an_existing_folder(self):
        dl = self.delivery()
        argv = ["build", str(dl), str(self.root / "ds"), "--library", str(self.lib), "--jobs", "1"]
        with contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(dataset.main(argv), 0)
        self.assertEqual(json.loads(out.getvalue())["counts"]["recordings"], 4)
        with contextlib.redirect_stderr(io.StringIO()) as err:
            self.assertEqual(dataset.main(argv), 2)
        self.assertIn("exists", err.getvalue())


class DataVersion(_Fixture):

    def version(self, recs, name, **kw) -> str:
        return self.build(self.delivery(recs, name=name + ".dl", **kw), name=name)["data_version"]

    def test_the_same_inputs_give_the_same_version(self):
        self.assertEqual(self.version(RECS, "a"), self.version(RECS, "b"))

    def test_a_changed_label_changes_the_version(self):
        base = self.version(RECS, "a")
        self.assertNotEqual(base, self.version([{**RECS[0], "label": "compliant"}] + RECS[1:], "b"))
        self.assertNotEqual(base, self.version([{**RECS[0], "label": "violated"}] + RECS[1:], "d"))   # the raw label too
        self.assertNotEqual(base, self.version([{**RECS[0], "label": "judgment call"}] + RECS[1:], "e"))

    def test_a_changed_manifest_or_trace_changes_the_version(self):
        base = self.version(RECS, "a")
        m3 = {**M2, "atoms": {**M2["atoms"], "st.lane": "estimate:y"}}
        self.assertNotEqual(base, self.version(RECS[:2] + [{**r, "manifest": m3} for r in RECS[2:]], "b"))
        self.assertNotEqual(base, self.version([{**RECS[0], "trace": scenes_doc((0, 50, 100))}] + RECS[1:], "c"))

    def test_another_split_changes_the_version(self):
        dl = self.delivery()
        a = self.build(dl, name="a")["data_version"]
        fake_library(self.lib, IDS + ', "kin.yaw_rate"')
        self.assertNotEqual(a, self.build(dl, name="b")["data_version"])


class Reader(_Fixture):

    def test_the_old_layout_is_refused(self):
        old = self.root / "old"
        (old / "recordings" / "r1").mkdir(parents=True)
        for f in ("trace.json", "manifest.json", "label.json", "projection.json", "source.json"):
            (old / "recordings" / "r1" / f).write_text("{}")
        with (old / "INDEX.csv").open("w", newline="") as f:
            w = csv.writer(f)
            w.writerow(["recording_id", "case_id", "law_id", "verdict", "recorded_label", "judgment_call", "revision",
                        "scenes", "trace_sha256", "manifest_sha256"])
            w.writerow(["r1", "c", "NRS-1", "compliant", "compliant", "False", "", "1", "", ""])
        (old / "DATASET.json").write_text(json.dumps({"data_version": "x", "archive": "a.zip", "revisions": []}))
        with self.assertRaisesRegex(dataset.DatasetError, "rebuild the dataset from one delivery"):
            dataset.Dataset(old)

    def test_an_index_with_a_judgment_call_column_is_refused_as_the_old_layout(self):
        self.build(self.delivery())
        idx, meta_f = self.root / "ds/INDEX.csv", self.root / "ds/DATASET.json"
        rows = list(csv.DictReader(idx.open()))
        old_fields = dataset.INDEX_FIELDS[:6] + ["judgment_call"] + dataset.INDEX_FIELDS[6:]
        with idx.open("w", newline="") as fh:
            w = csv.DictWriter(fh, old_fields)
            w.writeheader()
            w.writerows([{**r, "judgment_call": str(r["recorded_label"] == "judgment call")} for r in rows])
        meta = json.loads(meta_f.read_text())
        for layout in (dataset.LAYOUT, "one-delivery-v1"):
            meta_f.write_text(json.dumps({**meta, "layout": layout}))
            with self.subTest(layout=layout), self.assertRaisesRegex(dataset.DatasetError, "not a dataset of the current layout"):
                dataset.Dataset(self.root / "ds")
        with idx.open("w", newline="") as fh:
            w = csv.DictWriter(fh, dataset.INDEX_FIELDS)
            w.writeheader()
            w.writerows(rows)
        meta_f.write_text(json.dumps({**meta, "layout": "one-delivery-v1"}))
        with self.assertRaisesRegex(dataset.DatasetError, "not a dataset of the current layout"):
            dataset.Dataset(self.root / "ds")

    def test_an_index_row_whose_verdict_its_label_does_not_give_is_refused(self):
        self.build(self.delivery())
        idx = self.root / "ds/INDEX.csv"
        idx.write_text(idx.read_text().replace("violated,violation", "compliant,violation"))
        with self.assertRaisesRegex(dataset.DatasetError, "is not the 'violated' its recorded label gives"):
            dataset.Dataset(self.root / "ds").label("aaa111")

    def test_a_dataset_stating_another_contract_is_refused(self):
        self.build(self.delivery())
        f = self.root / "ds/DATASET.json"
        meta = json.loads(f.read_text())
        for ok in ("v1", labels.CONTRACT):
            f.write_text(json.dumps({**meta, "label_contract": ok}))
            dataset.Dataset(self.root / "ds")
        for bad in ("v2", {"version": "v2", "subject": "ego", "scope": "scoring interval"}):
            f.write_text(json.dumps({**meta, "label_contract": bad}))
            with self.subTest(bad=bad), self.assertRaisesRegex(dataset.DatasetError, "is refused"):
                dataset.Dataset(self.root / "ds")


J1, J2, P1 = "1" * 64, "2" * 64, "3" * 64
HRECS = [{"rid": J1, "law": "NRS-1", "label": "judgment call"},
         {"rid": J2, "law": "NRS-1", "label": "Judgment_Call"},
         {"rid": P1, "law": "NRS-1", "label": "violation"}]


class HumanLabels(_Fixture):
    """The human study's labels replace a delivery's judgment calls and count as plain labels."""

    def test_a_judgment_call_takes_the_human_label_and_counts_as_plain(self):
        f = self.labels_file([[J1, "compliant", "operator 2026-12-02"]])
        meta = self.build(self.delivery(HRECS), human_labels=f)
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual((ds.label(J1).verdict, ds.label(J1).recorded_label), ("compliant", "human study: compliant"))
        self.assertEqual((ds.label(J2).verdict, ds.label(P1).verdict), (None, "violated"))
        self.assertEqual((meta["counts"]["labelled"], meta["counts"]["unlabelled"]), (2, 1))
        self.assertEqual(meta["human_labels"]["file_sha256"], hashlib.sha256(f.read_bytes()).hexdigest())
        self.assertEqual(meta["human_labels"]["recordings"],
                         {J1: {"delivery_label": "judgment call", "verdict": "compliant", "basis": "operator 2026-12-02"}})
        rec = json.loads(ds.files(J1)["record"].read_text())
        self.assertEqual(rec["human_label"]["delivery_label"], "judgment call")
        self.assertNotIn("human_label", json.loads(ds.files(J2)["record"].read_text()))

    def test_a_build_without_human_labels_is_unchanged(self):
        meta = self.build(self.delivery(HRECS))
        self.assertNotIn("human_labels", meta)
        self.assertEqual(dataset.Dataset(self.root / "ds").label(J1).verdict, None)

    def test_the_human_labels_and_their_basis_enter_the_data_version(self):
        dl = self.delivery(HRECS)
        plain = self.build(dl, name="a")["data_version"]
        c = self.build(dl, name="b", human_labels=self.labels_file([[J1, "compliant", "x"]], "c.csv"))["data_version"]
        v = self.build(dl, name="c", human_labels=self.labels_file([[J1, "violated", "x"]], "v.csv"))["data_version"]
        y = self.build(dl, name="d", human_labels=self.labels_file([[J1, "compliant", "y"]], "y.csv"))["data_version"]
        self.assertEqual(len({plain, c, v, y}), 4)

    def test_refused_rows(self):
        dl = self.delivery(HRECS)
        cases = {"a plain label": ([[P1, "compliant", "x"]], "replaces only a judgment call"),
                 "a recording not listed": ([["4" * 64, "compliant", "x"]], "does not include"),
                 "a short id": ([[J1[:12], "compliant", "x"]], "not a full recording id"),
                 "twice": ([[J1, "compliant", "x"], [J1, "compliant", "y"]], "listed twice"),
                 "another verdict": ([[J1, "not_applicable", "x"]], "is not one of"),
                 "no basis": ([[J1, "compliant", " "]], "no basis"),
                 "no row": ([], "lists no recording")}
        for i, (what, (rows, msg)) in enumerate(cases.items()):
            with self.subTest(what), self.assertRaisesRegex(dataset.DatasetError, msg):
                self.build(dl, name=f"r{i}", human_labels=self.labels_file(rows, f"r{i}.csv"))
            self.assertFalse((self.root / f"r{i}").exists())
        with self.assertRaisesRegex(dataset.DatasetError, "does not include"):
            self.build(dl, name="x", exclude={J1: "left out"}, human_labels=self.labels_file([[J1, "compliant", "x"]], "x.csv"))
        with self.assertRaisesRegex(dataset.DatasetError, "columns"):
            self.build(dl, name="h", human_labels=self.labels_file([[J1, "compliant"]], "h.csv", header=["recording_id", "verdict"]))
        with self.assertRaisesRegex(dataset.DatasetError, "cannot be read"):
            self.build(dl, name="m", human_labels=self.root / "missing.csv")

    def test_the_command_line_takes_human_labels(self):
        f = self.labels_file([[J1, "violated", "survey t-x"]])
        argv = ["build", str(self.delivery(HRECS)), str(self.root / "ds"), "--library", str(self.lib), "--jobs", "1",
                "--human_labels", str(f)]
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(dataset.main(argv), 0)
        self.assertEqual(dataset.Dataset(self.root / "ds").label(J1).verdict, "violated")


OPRECS = [*HRECS, {"rid": P1[:-1] + "4", "law": "NRS-1", "label": "compliant"}]
C1 = P1[:-1] + "4"


class OperatorLabels(_Fixture):
    """The operator's rulings replace a delivery's label, whatever it is, and count as plain labels."""

    def test_a_plain_compliant_label_is_replaced_by_not_applicable(self):
        f = self.labels_file([[C1, "not_applicable", "operator ruling 2026-12-06: never arose"]], "op.csv")
        meta = self.build(self.delivery(OPRECS), operator_labels=f)
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual((ds.label(C1).verdict, ds.label(C1).recorded_label),
                         ("not_applicable", "operator ruling: not_applicable"))
        self.assertEqual((ds.label(P1).verdict, ds.label(J1).verdict), ("violated", None))
        self.assertEqual((meta["counts"]["labelled"], meta["counts"]["unlabelled"]), (2, 2))
        want = {"delivery_label": "compliant", "verdict": "not_applicable", "basis": "operator ruling 2026-12-06: never arose"}
        self.assertEqual(meta["operator_labels"], {"file_sha256": hashlib.sha256(f.read_bytes()).hexdigest(),
                                                   "recordings": {C1: want}})
        self.assertNotIn("human_labels", meta)
        self.assertEqual(json.loads(ds.files(C1)["record"].read_text())["operator_label"], want)
        self.assertNotIn("operator_label", json.loads(ds.files(P1)["record"].read_text()))

    def test_a_judgment_call_is_replaced_beside_a_human_label(self):
        meta = self.build(self.delivery(OPRECS), human_labels=self.labels_file([[J1, "compliant", "survey"]]),
                          operator_labels=self.labels_file([[J2, "violated", "ruling"]], "op.csv"))
        ds = dataset.Dataset(self.root / "ds")
        self.assertEqual(ds.label(J2).recorded_label, "operator ruling: violated")
        self.assertEqual(ds.label(J1).recorded_label, "human study: compliant")
        self.assertEqual(meta["operator_labels"]["recordings"][J2]["delivery_label"], "Judgment_Call")
        self.assertEqual(list(meta["human_labels"]["recordings"]), [J1])

    def test_the_operator_labels_enter_the_data_version_only_when_given(self):
        dl = self.delivery(OPRECS)
        plain = self.build(dl, name="a")["data_version"]
        a = self.build(dl, name="b", operator_labels=self.labels_file([[C1, "not_applicable", "x"]], "a.csv"))["data_version"]
        b = self.build(dl, name="c", operator_labels=self.labels_file([[C1, "not_applicable", "y"]], "b.csv"))["data_version"]
        c = self.build(dl, name="d", operator_labels=self.labels_file([[C1, "compliant", "x"]], "c.csv"))["data_version"]
        self.assertEqual(len({plain, a, b, c}), 4)
        # without operator labels the version is the one the builder gave before they existed
        self.assertEqual(plain, "a0c5b10af2426a6d4a42aa5f44b61e85c507a0686718d850fe7389c7becb5b75")

    def test_refused_rows(self):
        dl = self.delivery(OPRECS)
        cases = {"a verdict the operator does not give": ([[C1, "unknown", "x"]], "is not one of"),
                 "a recording not listed": ([["5" * 64, "compliant", "x"]], "does not include"),
                 "a short id": ([[C1[:12], "compliant", "x"]], "not a full recording id"),
                 "twice": ([[C1, "compliant", "x"], [C1, "violated", "y"]], "listed twice"),
                 "no basis": ([[C1, "compliant", ""]], "no basis"),
                 "no row": ([], "lists no recording")}
        for i, (what, (rows, msg)) in enumerate(cases.items()):
            with self.subTest(what), self.assertRaisesRegex(dataset.DatasetError, msg):
                self.build(dl, name=f"r{i}", operator_labels=self.labels_file(rows, f"r{i}.csv"))
            self.assertFalse((self.root / f"r{i}").exists())
        with self.assertRaisesRegex(dataset.DatasetError, "does not include"):
            self.build(dl, name="x", exclude={C1: "left out"},
                       operator_labels=self.labels_file([[C1, "compliant", "x"]], "x.csv"))
        with self.assertRaisesRegex(dataset.DatasetError, "both the human and the operator"):
            self.build(dl, name="y", human_labels=self.labels_file([[J1, "compliant", "survey"]], "h.csv"),
                       operator_labels=self.labels_file([[J1, "not_applicable", "ruling"]], "o.csv"))
        self.assertFalse((self.root / "x").exists() or (self.root / "y").exists())

    def test_the_command_line_takes_operator_labels(self):
        f = self.labels_file([[C1, "not_applicable", "ruling"]], "op.csv")
        argv = ["build", str(self.delivery(OPRECS)), str(self.root / "ds"), "--library", str(self.lib), "--jobs", "1",
                "--operator_labels", str(f)]
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(dataset.main(argv), 0)
        self.assertEqual(dataset.Dataset(self.root / "ds").label(C1).verdict, "not_applicable")


class Labels(unittest.TestCase):

    def test_the_normalization_table(self):
        table = {"violation": "violated", "violated": "violated", "non_compliant": "violated", "Non_Compliant ": "violated",
                 "compliant": "compliant", "not applicable": "not_applicable", "not_applicable": "not_applicable",
                 None: None, "": None, "unknown": None, "inconclusive": None, "Unresolved (no label assigned)": None,
                 "Unresolved (judgment call)": None, "judgment call": None, "Judgment_Call": None}
        for raw, want in table.items():
            with self.subTest(raw=raw):
                self.assertEqual(labels.verdict_of(raw), want)
        for raw, want in (("human study: compliant", "compliant"), ("Human Study: violated", "violated")):
            with self.subTest(raw=raw):
                self.assertEqual(labels.verdict_of(raw), want)
        for raw, want in (("operator ruling: not_applicable", "not_applicable"), ("Operator Ruling: compliant", "compliant"),
                          ("operator ruling: violated", "violated")):
            with self.subTest(raw=raw):
                self.assertEqual(labels.verdict_of(raw), want)
        for bad in ("noncompliant", "maybe", "violation?", "human study: not_applicable", "human study:",
                    "operator ruling: unknown", "operator ruling:"):
            with self.subTest(bad=bad), self.assertRaisesRegex(labels.LabelError, "unrecognized label"):
                labels.verdict_of(bad)

    def test_a_judgment_call_label_names_no_verdict_and_the_sweep_flag_is_not_read(self):
        lab = labels.from_metadata({"law_id": "NRS-1", "expected_label": "violation", "judgment_sweep": True})
        self.assertEqual((lab.verdict, lab.recorded_label), ("violated", "violation"))
        lab = labels.from_metadata({"law_id": "NRS-1", "expected_label": None, "judgment_sweep": True})
        self.assertEqual((lab.verdict, lab.recorded_label), (None, ""))
        for label in ("judgment call", "Judgment_Call"):
            for flag in (True, False, None):
                lab = labels.from_metadata({"law_id": "NRS-1", "expected_label": label, "judgment_sweep": flag})
                self.assertEqual((lab.verdict, lab.recorded_label), (None, label))
        self.assertEqual(sorted(labels.Label.__dataclass_fields__),
                         ["law_id", "provisional", "recorded_label", "scope", "subject", "verdict"])

    def test_delivery_metadata_never_states_a_human_label(self):
        with self.assertRaisesRegex(labels.LabelError, "only through the dataset build"):
            labels.from_metadata({"law_id": "L", "expected_label": "human study: compliant"})
        with self.assertRaisesRegex(labels.LabelError, "only through the dataset build"):
            labels.from_metadata({"law_id": "L", "expected_label": "operator ruling: not_applicable"})
        self.assertEqual(labels.operator("not_applicable"), "operator ruling: not_applicable")
        with self.assertRaisesRegex(labels.LabelError, "is not one of"):
            labels.operator("unknown")
        self.assertTrue(labels.is_judgment_call(" Judgment Call"))
        self.assertFalse(labels.is_judgment_call("unknown"))

    def test_a_label_stating_another_contract_is_refused(self):
        base = {"law_id": "L", "expected_label": "compliant", "judgment_sweep": False}
        for ok in (base, {**base, "label_contract": "v1"}, {**base, "label_contract": labels.CONTRACT}):
            self.assertEqual(labels.from_metadata(ok).verdict, "compliant")
        for bad in ("v2", None, "", {"scope": "the part we like"}, {**labels.CONTRACT, "scope": "scoring interval"}):
            with self.subTest(bad=bad), self.assertRaisesRegex(ValueError, "label contract .* is refused"):
                labels.from_metadata({**base, "label_contract": bad, "scoring_interval": {"start_ms": 0, "end_ms": 1}})


if __name__ == "__main__":
    unittest.main()
