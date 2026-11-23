"""A coding session's gate run on files identical to the skeletons the harness wrote, or to the
candidate of its previous gate run, is not counted against the budget, up to as many such runs as
the budget allows; after that, and once the budget is spent, every run counts as before."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import test_recovery as R                                  # noqa: E402

from harness.agents import session                         # noqa: E402
from harness.checks import gate                            # noqa: E402
from harness.model import nodeid                           # noqa: E402
from harness.phases import code as code_phase              # noqa: E402
from harness.store import paths                            # noqa: E402
from harness.store.state import RUN_VERSION                # noqa: E402

NID, CID = "TST_1", "drv.tst.rest"


class Counting(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.lib = root / "library"
        self.run = root / "results" / "r"
        self.budget = 2
        (self.run).mkdir(parents=True)
        (self.run / "options.json").write_text(json.dumps({"reading": str(root / "reading.json"), "gate_budget": self.budget,
                                                           "semantic": {"run_version": RUN_VERSION}}))
        (root / "reading.json").write_text(json.dumps({"params": [], "aggregates": []}))
        self.seen = []
        record = lambda used: self.seen.append(used) or gate.Verdict("BUDGET_EXHAUSTED" if used >= self.budget else "WITNESS_FAIL", ["x"])
        self.patches = [mock.patch.object(paths, "RESULTS", root / "results"), mock.patch.object(paths, "LIBRARY", self.lib),
                        mock.patch.object(code_phase, "cli_catalogue", lambda run_id: {}),
                        mock.patch.object(code_phase, "ConceptRecord", lambda d: d),
                        mock.patch.object(gate, "run_gate", lambda node, rd, base, d, used, budget, **k: record(used)),
                        mock.patch.object(gate, "run_concept_gate", lambda rec, rd, base, d, used, budget, **k: record(used))]
        for p in self.patches:
            p.start()

    def tearDown(self):
        for p in reversed(self.patches):
            p.stop()
        self.tmp.cleanup()

    def task(self, ident):
        concept = nodeid.is_concept_id(ident)
        d = self.run / "iter-001" / "code" / (code_phase.concept_dirname(ident) if concept else ident)
        d.mkdir(parents=True)
        (d / "baseline.json").write_text("{}"); (d / "gate_runs.txt").write_text("0")
        if concept:
            (d / "concept.json").write_text(json.dumps(R.concept(ident)))
            rels = (nodeid.concept_path(ident), nodeid.concept_witness_path(ident))
        else:
            (d / "node.json").write_text(json.dumps(R.node(ident, "shall creep.", "TST-1")))
            rels = (nodeid.rule_path(ident), nodeid.witness_path(ident))
        self.write(rels, "skeleton")
        code_phase._record_skeleton(d, rels)
        return d, rels

    def write(self, rels, text):
        for rel in rels:
            p = self.lib / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(f"{text} {rel}")

    def gate(self, ident, d):
        v = code_phase.gate_from_cli("r", ident)
        return (int((d / "gate_runs.txt").read_text()), int((d / code_phase.UNCOUNTED).read_text()) if (d / code_phase.UNCOUNTED).exists() else 0,
                any("not counted" in x for x in v.details))

    def test_skeleton_and_repeat_runs_go_uncounted_until_the_budget_of_them_is_spent(self):
        d, rels = self.task(NID)
        self.assertEqual(self.gate(NID, d), (0, 1, True))            # the untouched skeletons
        self.write(rels, "first")
        self.assertEqual(self.gate(NID, d), (1, 1, False))           # a changed candidate counts
        self.assertEqual(self.gate(NID, d), (1, 2, True))            # the same candidate again
        self.assertEqual(self.gate(NID, d), (2, 2, False))           # no uncounted run left: it counts
        self.assertEqual(self.seen, [0, 0, 1, 1])
        self.assertEqual(json.loads((d / "last_gate.json").read_text())["candidate"], code_phase._files_digest(rels))

    def test_a_spent_budget_is_exhausted_whatever_the_files(self):
        d, rels = self.task(NID)
        (d / "gate_runs.txt").write_text(str(self.budget))
        self.assertEqual(self.gate(NID, d), (self.budget + 1, 0, False))
        self.assertEqual(json.loads((d / "last_gate.json").read_text())["verdict"], "BUDGET_EXHAUSTED")

    def test_a_missing_file_counts(self):
        d, rels = self.task(NID)
        (self.lib / rels[1]).unlink()
        self.assertEqual(self.gate(NID, d), (1, 0, False))

    def test_a_concepts_gate_reads_its_own_two_files(self):
        d, rels = self.task(CID)
        self.assertEqual(self.gate(CID, d), (0, 1, True))
        self.write(rels[:1], "body")
        self.assertEqual(self.gate(CID, d), (1, 1, False))


class Skeleton(unittest.TestCase):
    def test_the_coding_phase_records_the_skeletons_it_wrote(self):
        w = R.World({"TST-1": "shall creep."})
        w.plans["TST-1"] = [R.node("TST_1", "shall creep.", "TST-1")]
        seen = []

        def session_run(prompt, cwd=None, out_dir=None, **kw):
            rels = (nodeid.rule_path("TST_1"), nodeid.witness_path("TST_1"))
            seen.append(json.loads((cwd / code_phase.SKELETON).read_text())["digest"] == code_phase._files_digest(rels))
            return {}
        with R.Fixture(w, max_iterations=1) as f:
            with mock.patch.object(session, "run", session_run):
                f.drive(launches=1)
        self.assertEqual(seen, [True])


if __name__ == "__main__":
    unittest.main()
