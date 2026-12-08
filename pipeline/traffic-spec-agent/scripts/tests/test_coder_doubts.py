"""A node coding session that finishes on `OK` may leave `node_report.json` in its task directory:
each valid doubt is recorded in the run's `coder_doubts.jsonl` and shown in `TO_USER.md`, and every
defect of the report's form is its own line and row, never dropped. Only a passing gate's report is
read; it changes no verdict, record or attempt. The loop runs on the scripted world of `test_recovery`."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.agents import session
from harness.checks import gate
from harness.model.blueprint import Node
from harness.phases import code as code_phase
from harness.store import jsonl, paths
from harness.store.state import Options, Run
from scripts.tests import test_label_repair_session as lrs
from scripts.tests.test_recovery import Fixture, World, node

NID, LAW = "L_A", "L-A"


def report(d: Path, body) -> Path:
    d.mkdir(parents=True, exist_ok=True)
    f = d / code_phase.NODE_REPORT
    f.write_text(body if isinstance(body, str) else json.dumps(body), encoding="utf-8")
    return f


def doubt(span="s1", why="the span's words, the record's reading, the rule", check="whether the rule states the words"):
    return {"span": span, "why": why, "check": check}


class Reader(unittest.TestCase):
    """`code.coder_doubts` on one task directory."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        (root / "results").mkdir()
        self.patch = mock.patch.object(paths, "RESULTS", root / "results")
        self.patch.start()
        self.run_ = Run(Options(run_id="r", laws=root / "laws.jsonl", ontology=root / "o.md", reading=root / "reading.json", model="m"))
        self.run_.iteration = 2
        self.run_.dir.mkdir(parents=True)
        self.node = Node(dict(node(NID, "shall a. shall b.", LAW), segmentation=[{"id": "s1", "role": "obligation", "text": "shall a."},
                                                                               {"id": "s2", "role": "obligation", "text": "shall b."}]))
        self.task = self.run_.dir / "iter-002" / "code" / NID

    def tearDown(self):
        self.patch.stop()
        self.tmp.cleanup()

    def rows(self):
        return jsonl.read_strict(self.run_.dir / code_phase.DOUBTS)

    def test_a_valid_report_gives_one_row_and_one_line_per_doubt(self):
        f = report(self.task, {"doubts": [doubt(), doubt("s2", why="w" * 400)]})
        lines = code_phase.coder_doubts(self.run_, self.node, self.task)
        self.assertEqual([(r["iteration"], r["law"], r["node"], r["span"], r["check"], r["report"]) for r in self.rows()],
                         [(2, LAW, NID, "s1", "whether the rule states the words", paths.stored(f)),
                          (2, LAW, NID, "s2", "whether the rule states the words", paths.stored(f))])
        self.assertEqual(self.rows()[1]["why"], "w" * 400)                     # the row keeps the whole text
        self.assertEqual(len(lines), 2)
        self.assertIn(f"`{LAW}` ({NID}) coder's doubt on span s1: the span's words", lines[0])
        self.assertIn("w" * 240 + " —", lines[1]); self.assertNotIn("w" * 241, lines[1])
        self.assertTrue(all(paths.stored(f) in x for x in lines))
        code_phase.coder_doubts(self.run_, self.node, self.task)               # a resume records nothing twice
        self.assertEqual(len(self.rows()), 2)

    def test_a_report_that_is_not_json_is_one_problem_line_and_row(self):
        report(self.task, '{"doubts": [')
        lines = code_phase.coder_doubts(self.run_, self.node, self.task)
        self.assertEqual(len(lines), 1)
        self.assertIn("is defective, not recorded as a doubt", lines[0]); self.assertIn("cannot be read as JSON", lines[0])
        self.assertEqual([("problem" in r, "span" in r) for r in self.rows()], [(True, False)])

    def test_a_wrong_shape_is_reported(self):
        for body in ([doubt()], {"doubt": [doubt()]}, {"doubts": doubt()}):
            with self.subTest(body=body):
                f = report(self.task, body)
                lines = code_phase.coder_doubts(self.run_, self.node, self.task)
                self.assertEqual(len(lines), 1)
                self.assertIn("not an object with a `doubts` list", lines[0])
                f.unlink(); (self.run_.dir / code_phase.DOUBTS).unlink()

    def test_a_defective_entry_is_reported_and_the_valid_ones_kept(self):
        report(self.task, {"doubts": [doubt("s9"), "a string", doubt(why=" "), {"span": "s2", "why": "w"}, doubt("s2")]})
        lines = code_phase.coder_doubts(self.run_, self.node, self.task)
        self.assertEqual([r["span"] for r in self.rows() if "problem" not in r], ["s2"])
        problems = [r["problem"] for r in self.rows() if "problem" in r]
        self.assertEqual(len(problems), 4)
        self.assertIn("names span `s9`, which is not a span of the node", problems[0])
        self.assertIn("doubt 1 is not an object", problems[1])
        self.assertIn("doubt 2 lacks a non-empty string `why`", problems[2])
        self.assertIn("doubt 3 lacks a non-empty string `check`", problems[3])
        self.assertEqual(len(lines), 5)
        self.assertEqual(sum("coder's doubt on span s2" in x for x in lines), 1)

    def test_no_report_records_nothing(self):
        self.task.mkdir(parents=True)
        self.assertEqual(code_phase.coder_doubts(self.run_, self.node, self.task), [])
        self.assertFalse((self.run_.dir / code_phase.DOUBTS).exists())


class Walls(unittest.TestCase):
    """The report is the coder's to write and the run's record the harness's: the session may write its task
    directory, never the run's record, and the record the loop writes while sessions run is no scope change."""

    def test_the_session_writes_the_report_not_the_record(self):
        task = paths.RESULTS / "r" / "iter-001" / "code" / NID
        self.assertIn(f"Write({session._abs(task)}/**)", session.code_allow([], task, "gate"))
        self.assertIn(f"Write(//{str(paths.REPO.resolve()).lstrip('/')}/results/*/{code_phase.DOUBTS})", session.deny_rules("code", "r"))

    def test_the_record_is_outside_the_scope_digest(self):
        with tempfile.TemporaryDirectory() as d:
            run = Path(d) / "results" / "r"
            report(run / "iter-001" / "code" / NID, {"doubts": []})
            (run / code_phase.DOUBTS).write_text("{}\n")
            self.assertEqual([k for k in gate.repo_digest(Path(d)) if k.startswith("results/")], [])


class Loop(unittest.TestCase):
    """The node stage of the real loop: a passing gate's report reaches the record and `TO_USER.md`, a failing one's does not."""

    def drive(self, gates: dict, reports: dict):
        w = World({LAW: "shall a."})
        w.plans = {LAW: [node(NID, "shall a.", LAW)]}
        w.gate.update(gates)
        with Fixture(w) as f:
            scripted = session.run

            def run(prompt, cwd=None, out_dir=None, **kw):
                out = scripted(prompt, cwd=cwd, out_dir=out_dir, **kw)
                it = int(Path(out_dir).parent.parent.name.split("-")[1])
                if Path(out_dir).name == NID and it in reports:
                    report(Path(out_dir), reports[it])
                return out
            with mock.patch.object(session, "run", run):
                status = f.drive(1)
            st = f.state()
            rows = jsonl.read_strict(paths.RESULTS / "r" / code_phase.DOUBTS)
        return status, st, rows

    def test_a_passing_gate_records_and_shows_each_doubt(self):
        status, st, rows = self.drive({}, {1: {"doubts": [doubt(), doubt("s7")]}})
        self.assertEqual(status, ["complete"])
        self.assertIn(NID, st["accepted_nodes"])
        self.assertNotIn("doubts", json.dumps(st["accepted_nodes"][NID]))         # the record's schema is unchanged
        self.assertEqual([(r["iteration"], r["node"], r.get("span"), "problem" in r) for r in rows], [(1, NID, "s1", False), (1, NID, None, True)])
        self.assertEqual(len([x for x in st["to_user"] if "coder's doubt on span s1" in x and code_phase.NODE_REPORT in x]), 1)
        self.assertEqual(len([x for x in st["to_user"] if "span `s7`, which is not a span of the node" in x]), 1)

    def test_a_failing_gate_reads_no_report(self):
        status, st, rows = self.drive({(NID, 1): "CHECK_FAIL"}, {1: {"doubts": [doubt()]}})
        self.assertEqual(rows, [])
        self.assertFalse([x for x in st["to_user"] if "doubt" in x or code_phase.NODE_REPORT in x])


class Candidate(lrs.Base):
    """A node coded in a label repair's candidate: a passing gate's report is recorded in the run's own record
    and its lines join the repair's lines for the operator."""
    scoped, repairs = lrs.CandidateScope.scoped, lrs.CandidateScope.repairs

    def test_a_passing_gate_in_a_candidate_records_the_doubt(self):
        with self.scoped(verdict="OK") as (run, ledger):
            coding, spans = code_phase.run_code, []

            def with_report(view, n, reading, registry=None, saved=None, prior=None):
                v = coding(view, n, reading, registry, prior=prior)
                spans.append(next(iter(n.spans()), "none"))
                report(code_phase.node_dir(view, n.id), {"doubts": [doubt(spans[-1])]})
                return v
            with mock.patch.object(code_phase, "run_code", with_report):
                self.repairs()
            rows = jsonl.read_strict(run.dir / code_phase.DOUBTS)
            to_user = self.args[-1]
        self.assertTrue(spans)
        self.assertEqual({(r["law"], r.get("span"), r["iteration"]) for r in rows}, {(lrs.L[5], spans[0], run.iteration)})
        self.assertTrue(any(code_phase.NODE_REPORT in x and f"({lrs.N[5]})" in x for x in to_user))


if __name__ == "__main__":
    unittest.main()
