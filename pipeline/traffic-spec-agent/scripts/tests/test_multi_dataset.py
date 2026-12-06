"""Several training datasets read by one run, each independent: a recording is `<dataset key>:<recording
id>`, so equal ids in two datasets never collide; the label check over several datasets gives, per
dataset, the verdicts and the outcome a check on that dataset alone gives; the comparison set, the
training-data table, the launcher's handover check and the loop's routing read every dataset; and one
dataset reads exactly as before.

The monitor and Explain are the stand-in programs of the label check's own tests."""
import json
import os
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.phases import label_check, training_data
from recorded import dataset, scoring
from scripts.tests.test_label_check import FAKE_EXPLAIN, FAKE_MONITOR, make_dataset, set_label, write_exe

LAW_OF = {"R1": "L", "R2": "L"}
M_OF = {"S1": "M"}


def two(verdict1: str, verdict2: str = "not_applicable") -> dict:
    return {"R1": [[verdict1, {"x": 1}]], "R2": [[verdict2, {"x": 1}]]}


# Dataset A: law L (a match, a mismatch, an unlabelled one, a failure: L is a mismatch on A) and law M;
# dataset B: law L only (two matches and a judgment call: L is aligned on B).
RECS_A = [("a1", "L", "compliant", False, two("compliant")),
          ("a2", "L", "compliant", False, two("compliant", "violated")),
          ("a3", "L", "", False, two("compliant")),
          ("a4", "L", "violation", False, {"fail": "crash"}),
          ("m1", "M", "compliant", False, {"S1": [["compliant", {"x": 1}]]})]
RECS_B = [("b1", "L", "violation", False, two("violated")),
          ("b2", "L", "compliant", False, two("compliant")),
          ("b3", "L", "compliant", True, two("compliant"))]


def comparable(s: scoring.Scored) -> dict:
    """What a recording's score says, apart from its key."""
    d = s.to_dict()
    d.pop("recording_id")
    return d


class _Fixture(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(dir=os.environ.get("TMPDIR"))
        self.root = Path(self.tmp.name)
        self.mon = write_exe(self.root / "monitor", FAKE_MONITOR)
        self.exp = write_exe(self.root / "explain", FAKE_EXPLAIN)
        self.reading = self.root / "reading.json"
        self.reading.write_text("{}")
        self.lim = label_check.Limits(deadline_s=3, memory_gb=4, explain_s=5, jobs=2)

    def tearDown(self):
        self.tmp.cleanup()

    def pair(self, a=RECS_A, b=RECS_B):
        return make_dataset(self.root / "A", a), make_dataset(self.root / "B", b)

    def key(self, ds, rid):
        return f"{ds.data_version[:dataset.KEY_DIGITS]}:{rid}"


class Spec(unittest.TestCase):
    def test_one_or_several_locations(self):
        self.assertEqual(dataset.dataset_paths("/x/a"), ["/x/a"])
        self.assertEqual(dataset.dataset_paths(Path("/x/a")), ["/x/a"])
        self.assertEqual(dataset.dataset_paths("/x/a, /x/b"), ["/x/a", "/x/b"])
        self.assertEqual(dataset.dataset_paths(("a", "b")), ["a", "b"])            # what the command line parser makes of `a,b`
        for bad in ("a,a", "a,,b", ""):
            with self.assertRaises(dataset.DatasetError):
                dataset.dataset_paths(bad)

    def test_the_command_resolves_each_location(self):
        from harness import __main__ as cli
        from harness.store import paths
        self.assertEqual(cli._datasets("d1"), str(paths.REPO / "d1"))
        self.assertEqual(cli._datasets(("d1", "/abs/d2")), f"{paths.REPO / 'd1'},/abs/d2")
        with self.assertRaises(SystemExit):
            cli._datasets("d1,d1")


class OneDataset(_Fixture):
    """One location opens the plain `Dataset`, and the comparison set it fixes has exactly the shape
    and values it had before several datasets existed."""

    def test_one_dataset_is_read_as_before(self):
        a = make_dataset(self.root / "A", RECS_A)
        ds = dataset.open_datasets(str(a.path))
        self.assertIs(type(ds), dataset.Dataset)
        fixed = label_check.comparison_set(ds, {"L", "M"}, self.lim)
        self.assertEqual(list(fixed), ["data_version", "dataset", "label_contract", "scoring", "index", "split",
                                       "library_split", "limits", "laws", "cases"])
        self.assertEqual(fixed["dataset"], str(a.path))
        self.assertEqual(fixed["data_version"], a.data_version)
        self.assertEqual(fixed["index"], label_check._file_sha(a.path / "INDEX.csv"))
        self.assertEqual(sorted(fixed["cases"]), ["a1", "a2", "a3", "a4", "m1"])
        self.assertEqual(fixed["laws"]["L"], {"recordings": ["a1", "a2", "a3", "a4"], "eligible": ["a1", "a2", "a4"]})

    def test_a_single_dataset_check_names_recordings_by_their_id(self):
        a = make_dataset(self.root / "A", RECS_A)
        chk = label_check.check_law("L", ["R1", "R2"], LAW_OF, a, self.mon, self.exp, self.reading, self.lim, self.root / "art")
        self.assertEqual(sorted(s.recording_id for s in chk.scored), ["a1", "a2", "a3", "a4"])
        self.assertEqual({e.recording_id for e in chk.evidence}, {"a2"})
        self.assertEqual(label_check.per_dataset(chk), {})
        self.assertIn("### Recording a2:", label_check.render_evidence(chk))


class Equivalence(_Fixture):
    """Per dataset, the check over several datasets gives each recording the score, and the dataset the
    outcome and coverage, that a check on that dataset alone gives (what the operator compared by
    running `label_check --dataset` once per dataset)."""

    def test_each_dataset_scores_as_it_does_alone(self):
        a, b = self.pair()
        both = dataset.open_datasets(f"{a.path},{b.path}")
        self.assertIsInstance(both, dataset.Datasets)
        for law, rules, law_of in (("L", ["R1", "R2"], LAW_OF), ("M", ["S1"], M_OF)):
            multi = label_check.check_law(law, rules, law_of, both, self.mon, self.exp, self.reading, self.lim, self.root / "art_m")
            by = label_check.per_dataset(multi)
            for ds in (a, b):
                alone = label_check.check_law(law, rules, law_of, ds, self.mon, self.exp, self.reading, self.lim, self.root / "art_1")
                k = ds.data_version[:dataset.KEY_DIGITS]
                mine = {s.recording_id.partition(":")[2]: s for s in multi.scored if s.recording_id.startswith(k + ":")}
                self.assertEqual(sorted(mine), sorted(s.recording_id for s in alone.scored))
                for s in alone.scored:
                    self.assertEqual(comparable(mine[s.recording_id]), comparable(s), (law, s.recording_id))
                if alone.scored:
                    self.assertEqual(by[k]["outcome"], alone.outcome, (law, k))
                    self.assertEqual(by[k]["coverage"], alone.coverage, (law, k))
                    self.assertEqual(by[k]["counts"], alone.summary["counts"], (law, k))
                else:
                    self.assertNotIn(k, by)
                self.assertEqual(sorted(e.recording_id for e in multi.evidence if e.recording_id.startswith(k + ":")),
                                 sorted(self.key(ds, e.recording_id) for e in alone.evidence))
        multi_l = label_check.check_law("L", ["R1", "R2"], LAW_OF, both, self.mon, self.exp, self.reading, self.lim)
        self.assertEqual(multi_l.outcome, "mismatch")
        self.assertEqual(multi_l.coverage, {"eligible": 5, "matched": 3})
        self.assertEqual({k: v["outcome"] for k, v in label_check.per_dataset(multi_l).items()},
                         {a.data_version[:dataset.KEY_DIGITS]: "mismatch", b.data_version[:dataset.KEY_DIGITS]: "aligned"})


class Collision(_Fixture):
    """Equal recording ids in two datasets are two recordings, each with its own label, score, evidence
    and kept report."""

    def test_equal_ids_never_collide(self):
        a, b = self.pair([("same", "L", "compliant", False, two("compliant"))],
                         [("same", "L", "violation", False, two("compliant")), ("other", "L", "compliant", False, two("compliant"))])
        both = dataset.Datasets([a.path, b.path])
        ka, kb = self.key(a, "same"), self.key(b, "same")
        self.assertEqual(both.label(ka).verdict, "compliant")
        self.assertEqual(both.label(kb).verdict, "violated")
        self.assertEqual(both.files(ka)["trace"], a.path / "recordings" / "same" / "trace.json")
        self.assertEqual(both.files(kb)["manifest"].parent.parent.parent, b.path)
        art = self.root / "art"
        chk = label_check.check_law("L", ["R1", "R2"], LAW_OF, both, self.mon, self.exp, self.reading, self.lim, art)
        st = {s.recording_id: s.status for s in chk.scored}
        self.assertEqual(st[ka], "match")
        self.assertEqual(st[kb], "mismatch")
        self.assertEqual({e.recording_id for e in chk.evidence}, {kb})
        self.assertTrue(all(Path(e.artifact).name.startswith(kb + "__") for e in chk.evidence))
        text = label_check.render_evidence(chk)
        self.assertIn(f"### Recording {label_check.short_id(kb)}:", text)
        self.assertNotIn(f"### Recording {label_check.short_id(ka)}:", text)
        fixed = label_check.comparison_set(both, {"L"}, self.lim)
        self.assertEqual(sorted(fixed["laws"]["L"]["eligible"]), sorted([ka, kb, self.key(b, "other")]))
        self.assertNotEqual(fixed["cases"][ka]["label"], fixed["cases"][kb]["label"])

    def test_short_id(self):
        self.assertEqual(label_check.short_id("0123456789abcdef"), "0123456789ab")
        self.assertEqual(label_check.short_id("aaaaaaaaaaaa:0123456789abcdef"), "aaaaaaaaaaaa:0123456789ab")


class Refusals(_Fixture):

    def test_a_dataset_given_twice_is_refused(self):
        a, _b = self.pair()
        (self.root / "A2").symlink_to(a.path)
        with self.assertRaisesRegex(dataset.DatasetError, "same data version"):
            dataset.open_datasets(f"{a.path},{self.root / 'A2'}")

    def test_one_delivery_built_twice_is_refused(self):
        a = make_dataset(self.root / "A", RECS_A)
        again = dataset.build(self.root / "A.delivery", self.root / "A_again", self.root / "A.lib", jobs=1, exclude={"a3": "test"})
        self.assertNotEqual(again["data_version"], a.data_version)
        with self.assertRaisesRegex(dataset.DatasetError, "the same recordings"):
            dataset.open_datasets(f"{a.path},{self.root / 'A_again'}")

    def test_datasets_of_different_splits_are_refused(self):
        a, b = self.pair()
        meta = json.loads((b.path / "DATASET.json").read_text())
        (b.path / "DATASET.json").write_text(json.dumps({**meta, "split": "full"}))
        with self.assertRaisesRegex(dataset.DatasetError, "different splits"):
            dataset.open_datasets(f"{a.path},{b.path}")


class FixedSet(_Fixture):
    """The run's comparison set over several datasets: each dataset's version and index recorded,
    resumed in any order and from moved folders, refused when one dataset changes; the training-data
    table built from it lists the qualified recordings and verifies."""

    def test_the_set_and_the_table(self):
        a, b = self.pair()
        run_dir = self.root / "run"
        run_dir.mkdir()
        laws = ["L", "M", "N"]
        tr = label_check.training_context(run_dir, laws, f"{a.path},{b.path}", self.lim)
        fixed = json.loads((run_dir / "comparison_set.json").read_text())
        ka, kb = a.data_version[:dataset.KEY_DIGITS], b.data_version[:dataset.KEY_DIGITS]
        self.assertEqual(sorted(fixed["datasets"]), sorted([ka, kb]))
        self.assertEqual(fixed["datasets"][ka], {"data_version": a.data_version, "index": a.index_sha256(), "split": "train"})
        self.assertEqual(sorted(fixed["dataset"]), sorted([str(a.path), str(b.path)]))
        self.assertEqual(fixed["data_version"], tr.dataset.data_version)
        self.assertEqual(sorted(fixed["laws"]["L"]["eligible"]), sorted([f"{ka}:a1", f"{ka}:a2", f"{ka}:a4", f"{kb}:b1", f"{kb}:b2"]))
        self.assertEqual(fixed["laws"]["M"]["recordings"], [f"{ka}:m1"])
        self.assertEqual(set(json.loads((run_dir / "source_check.json").read_text())["recordings"]), set(fixed["cases"]))
        self.assertEqual(set(tr.sources), set(fixed["cases"]))
        self.assertTrue(all(not (r or {}).get("error") for r in tr.sources.values()))
        tr.check_inputs(fixed["laws"]["L"]["recordings"])
        table = training_data.ensure(run_dir, laws, tr.fixed)
        self.assertEqual(table["L"]["recordings"], fixed["laws"]["L"]["recordings"])
        self.assertTrue(table["L"]["has_training_data"])
        self.assertFalse(table["N"]["has_training_data"])
        saved = (run_dir / "comparison_set.json").read_bytes()
        again = label_check.training_context(run_dir, laws, (str(b.path), str(a.path)), self.lim)       # another order resumes
        training_data.ensure(run_dir, laws, again.fixed)
        moved = self.root / "moved"
        moved.mkdir()
        shutil.move(str(a.path), moved / "A")                                                        # a moved folder resumes
        tr = label_check.training_context(run_dir, laws, f"{moved / 'A'},{b.path}", self.lim)
        with self.assertRaisesRegex(SystemExit, "changed"):
            label_check.training_context(run_dir, laws, str(moved / "A"), self.lim)                  # one of the two alone
        set_label(b, "b2", "violation")
        with self.assertRaisesRegex(ValueError, "index"):
            tr.check_inputs([f"{kb}:b2"])
        with self.assertRaisesRegex(SystemExit, "datasets|index|laws"):
            label_check.training_context(run_dir, laws, f"{moved / 'A'},{b.path}", self.lim)
        self.assertEqual((run_dir / "comparison_set.json").read_bytes(), saved)

    def test_the_launchers_handover_reads_every_dataset(self):
        from harness.tools import stage
        a, b = self.pair()
        rd = self.root / "rd"
        rd.mkdir()
        spec = f"{a.path},{b.path}"
        self.assertEqual(stage._ready("r", rd, {}, "labels", spec), [])
        label_check.training_context(rd, ["L", "M"], spec, self.lim)
        self.assertEqual(stage._ready("r", rd, {}, "labels", f"{b.path},{a.path}"), [])
        self.assertTrue(any("data version" in x for x in stage._ready("r", rd, {}, "labels", str(a.path))))
        set_label(a, "a1", "violation")
        self.assertTrue(any("another index" in x for x in stage._ready("r", rd, {}, "labels", spec)))


class Routing(unittest.TestCase):
    """The loop's label route on a run whose training context reads two datasets: each law is checked
    on its recordings of both, and the evidence names each recording by its dataset key."""

    def test_laws_are_routed_on_both_datasets(self):
        from harness import loop
        from harness.store.ledger import Ledger
        from scripts.tests.test_candidate import node_rec, world
        n = {1: "TEST_MDS_1", 2: "TEST_MDS_2"}
        law = {1: "TEST-MDS-1", 2: "TEST-MDS-2"}
        recs_a = [("x1", law[1], "compliant", False, {n[1]: [["compliant", {"x": 1}]]}),
                  ("x2", law[2], "compliant", False, {n[2]: [["compliant", {"x": 1}]]})]
        recs_b = [("x1", law[1], "compliant", False, {n[1]: [["compliant", {"x": 1}]]}),
                  ("y2", law[2], "compliant", False, {n[2]: [["violated", {"x": 1}]]})]
        with world({}, {n[k]: node_rec(n[k]) for k in n}) as (run, _lib), tempfile.TemporaryDirectory() as t:
            t = Path(t)
            a, b = make_dataset(t / "A", recs_a), make_dataset(t / "B", recs_b)
            mon, exp = write_exe(t / "monitor", FAKE_MONITOR), write_exe(t / "explain", FAKE_EXPLAIN)
            ledger = Ledger(run.ledger_file, list(law.values()), 2)
            ledger.attempt = 1
            for k in n:
                ledger.mark_planned(law[k], [n[k]], 1)
            training = label_check.training_context(run.dir, list(law.values()), f"{a.path},{b.path}",
                                                    label_check.Limits(deadline_s=5, memory_gb=4, explain_s=5, jobs=2))
            with mock.patch.object(label_check, "build_tools", lambda lib_: (mon, exp)):
                routed = loop.label_route(run, ledger, training, [])
            self.assertEqual(routed, {law[1]: "accepted", law[2]: "awaiting_label_repair"})
            self.assertEqual(run.label_states[law[1]]["coverage"], {"eligible": 2, "matched": 2})      # x1 of A and x1 of B
            evidence = (run.dir / run.label_states[law[2]]["evidence"]).read_text()
            self.assertIn(f"### Recording {b.data_version[:dataset.KEY_DIGITS]}:y2", evidence)
            check = json.loads((run.dir / run.label_states[law[2]]["check"]).read_text())
            self.assertEqual(check["versions"]["data"], training.fixed["data_version"])


if __name__ == "__main__":
    unittest.main()
