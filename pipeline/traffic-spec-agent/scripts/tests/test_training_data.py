"""The run's training-data table (`training_data`): built once from the run's fixed recording set by
the definition in force, written to `training_data.json` with the definition's name, the fixed set's
digest and its own digest, and read from that file, verified, for the run's life, never computed
again; an edited, missing or misshapen table is refused; the definition is swapped in one place.

The fixed set is the real one (`label_check.training_context` on the synthetic dataset of the label
check's tests)."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.phases import training_data
from scripts.tests.test_label_repair import L, setting


def fixed_of(laws: dict) -> dict:
    """A fixed set with the given law → [(recording, verdict)]; a verdict None is a recording whose
    label names no verdict."""
    out = {"laws": {}, "cases": {}}
    for law, recs in laws.items():
        out["laws"][law] = {"recordings": [r for r, _v in recs]}
        for r, v in recs:
            out["cases"][r] = {"law": law, "verdict": v}
    return out


class Definition(unittest.TestCase):

    def test_a_law_has_training_data_when_one_recording_names_a_verdict(self):
        fixed = fixed_of({"A": [("a1", "compliant"), ("a2", None)],
                          "B": [("b1", "violated"), ("b2", "not_applicable")],
                          "C": [("c1", None), ("c2", None)]})
        t = training_data.build(["A", "B", "C", "D"], fixed)
        self.assertEqual({k: v["has_training_data"] for k, v in t.items()}, {"A": True, "B": True, "C": False, "D": False})
        self.assertEqual(t["A"]["recordings"], ["a1", "a2"])
        self.assertEqual(t["A"]["basis"], "labels: 1 plain label(s), 2 recording(s) in the fixed set")
        self.assertEqual(t["B"]["basis"], "labels: 2 plain label(s), 2 recording(s) in the fixed set")
        self.assertEqual(t["C"]["basis"], "labels: 0 plain label(s), 2 recording(s) in the fixed set")
        self.assertEqual(t["D"]["recordings"], [])

    def test_only_the_verdict_is_read(self):
        # a case's other keys never make a recording count or not count
        fixed = {"laws": {"A": {"recordings": ["a1"]}, "B": {"recordings": ["b1"]}},
                 "cases": {"a1": {"law": "A", "verdict": None, "label": "judgment call", "extra": True},
                           "b1": {"law": "B", "verdict": "violated", "extra": True}}}
        t = training_data.build(["A", "B"], fixed)
        self.assertEqual({k: v["has_training_data"] for k, v in t.items()}, {"A": False, "B": True})

    def test_a_run_without_a_dataset_has_no_training_data(self):
        t = training_data.build(["A"], None)
        self.assertEqual(t["A"]["has_training_data"], False)

    def test_the_definition_is_swapped_in_one_place(self):
        fixed = fixed_of({"B": [("b1", None)]})
        with mock.patch.object(training_data, "DEFINITION", lambda law, entry, cases: (True, "any recording")):
            self.assertEqual(training_data.build(["B"], fixed)["B"], {"has_training_data": True, "basis": "any recording",
                                                                      "recordings": ["b1"]})


class Frozen(unittest.TestCase):

    def test_written_once_and_read_from_the_file(self):
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            fixed = fixed_of({"A": [("a1", "compliant")]})
            training_data.ensure(d, ["A", "B"], fixed)
            self.assertTrue(training_data.has_training_data(d, "A"))
            self.assertFalse(training_data.has_training_data(d, "B"))
            rec = json.loads((d / training_data.TABLE_FILE).read_text())
            self.assertEqual(rec["definition"], "harness.phases.training_data.label_definition")   # the definition that built it
            self.assertEqual(rec["fixed_set"], training_data.fixed_digest(fixed))
            self.assertEqual(training_data.identity(d), {"definition": rec["definition"], "digest": rec["digest"],
                                                         "fixed_set": rec["fixed_set"]})
            # a later launch on another definition: the file is not computed again
            with mock.patch.object(training_data, "DEFINITION", lambda *a: (True, "x")):
                again = training_data.ensure(d, ["A", "B"], fixed)
            self.assertFalse(again["B"]["has_training_data"])
            self.assertEqual(json.loads((d / training_data.TABLE_FILE).read_text()), rec)
            # a launch on another fixed set is refused: the table is the one of the set it was built from
            with self.assertRaisesRegex(training_data.TableError, "another fixed recording set"):
                training_data.ensure(d, ["A", "B"], fixed_of({}))

    def test_an_edited_table_does_not_verify(self):
        """The table is frozen: a change after it was written (even to one law's line) breaks its digest,
        and every reader refuses it; it is never read as a law without training data."""
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            training_data.ensure(d, ["A", "B"], fixed_of({"A": [("a1", "compliant")]}))
            self.assertIsNone(training_data.refusal(d))
            f = d / training_data.TABLE_FILE
            rec = json.loads(f.read_text())
            rec["laws"]["B"]["has_training_data"] = True
            f.write_text(json.dumps(rec))
            for read in (lambda: training_data.has_training_data(d, "B"), lambda: training_data.load(d), lambda: training_data.identity(d)):
                with self.assertRaisesRegex(training_data.TableError, "digest"):
                    read()
            self.assertRegex(training_data.refusal(d) or "", "changed after it was written")
            rec["definition"] = ""
            f.write_text(json.dumps(rec))
            self.assertRegex(training_data.refusal(d) or "", "no definition")

    def test_a_missing_table_a_missing_law_or_a_bad_shape_is_refused(self):
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            with self.assertRaises(training_data.TableError):
                training_data.has_training_data(d, "A")
            self.assertRegex(training_data.refusal(d) or "", "never written")
            self.assertIsNone(training_data.identity(d))
            training_data.ensure(d, ["A"], fixed_of({}))
            with self.assertRaises(training_data.TableError):
                training_data.has_training_data(d, "B")
            with self.assertRaisesRegex(training_data.TableError, "fixed without"):
                training_data.ensure(d, ["A", "B"], fixed_of({}))
            (d / training_data.TABLE_FILE).write_text(json.dumps({"A": {"has_training_data": False, "basis": "", "recordings": []}}))
            with self.assertRaisesRegex(training_data.TableError, "is not one object"):     # the shape before digests: refused
                training_data.has_training_data(d, "A")

    def test_built_from_the_runs_fixed_set(self):
        with setting() as (run, ledger, training, _t):
            t = training_data.ensure(run.dir, list(L.values()), training.fixed)
            self.assertEqual({k: t[L[k]]["has_training_data"] for k in L}, {1: True, 2: False, 3: True, 4: True, 5: True})
            self.assertEqual(t[L[5]]["recordings"], ["r5a", "r5b", "r5c"])
            self.assertTrue((run.dir / training_data.TABLE_FILE).is_file())


if __name__ == "__main__":
    unittest.main()
