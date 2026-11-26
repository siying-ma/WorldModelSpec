"""One `CHECK_FAIL` line repeated across laws and sessions pauses the run (`paused_defect`): a line counts
with the node's own id replaced, whether it names the node, another rule or none, unless it is a note the
gate adds whatever the candidate (its deadline, an uncounted run), once per law, with the session that
wrote the failing record, over the run's iterations; at the third law written by a second session the node
stage submits no further session and the run stops once the running ones end. The nodes of one session
share its mistake and never pause the run alone. The gates are charged as any gate is, so laws that made
the same fixable mistake keep their counts; the pause is recorded with the raw lines, the nodes, the
sessions and the spend; the resume takes up what the iteration left and the same line never pauses the
run again."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import test_recovery as R                                  # noqa: E402

from harness import loop                                   # noqa: E402
from harness.checks import gate                            # noqa: E402
from harness.phases import code as code_phase              # noqa: E402
from harness.store import paths, shared_failures          # noqa: E402
from harness.store.shared_failures import PAUSES, SharedFailures, signature   # noqa: E402

LAWS = ["L-1", "L-2", "L-3", "L-4"]


def line(nid: str) -> str:
    return f"{nid}: aggregate `DEF-X::vehicle` lists `ru.mass`, which is not a road-user class"


def repeated() -> R.World:
    """Four laws, one node each, each planned by its own session; every gate of every iteration fails on the
    same check."""
    w = R.World({law: "shall stop." for law in LAWS})
    w.plans = {law: [R.node(law.replace("-", "_"), "shall stop.", law)] for law in LAWS}
    for law in LAWS:
        nid = law.replace("-", "_")
        for it in (1, 2, 3):
            w.gate[(nid, it)] = ("CHECK_FAIL", [line(nid)])
    return w


repeated.opts = {"plan_batch": 1}


def one_session(failing_iterations) -> R.World:
    """Four laws, one node each, planned by one session; every gate of `failing_iterations` fails on the
    same check, every other one passes."""
    w = repeated()
    w.gate = {k: v for k, v in w.gate.items() if k[1] in failing_iterations}
    return w


def failed(sf: SharedFailures, law: str, nid: str, lines: list[str], session: str | None = None, verdict="CHECK_FAIL") -> None:
    """A node's gate outcome, its record written by `session` (by default its law's own plan session)."""
    sf.record(law, nid, verdict, lines, sf.dir / (session or f"iter-001/plan/batch-{law}"), sf.dir / "iter-001" / "code" / nid)


class Signatures(unittest.TestCase):

    def test_only_the_nodes_own_id_is_replaced(self):
        self.assertEqual(signature("N_1", "N_1: x"), "<node>: x")
        self.assertEqual(signature("N_1", "N_1 binder `v`: x"), "<node> binder `v`: x")
        self.assertEqual(signature("N_1", "N_1_o2: x"), "N_1_o2: x")                   # a sibling node keeps its id
        self.assertEqual(signature("N_1", "composes N_10: x"), "composes N_10: x")   # another node keeps its id
        self.assertEqual(signature("N_1", "M_N_1: x"), "M_N_1: x")

    def test_counting(self):
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            note = "the evaluation was stopped at its deadline; the rows printed before it decide this verdict"
            sig = signature("L_1", line("L_1"))
            failed(sf, "L-1", "L_1", [line("L_1"), note])
            failed(sf, "L-1", "L_1_o2", [line("L_1_o2")])                  # a second node of the same law
            failed(sf, "L-2", "L_2", [line("L_2")], verdict="WITNESS_FAIL")  # only CHECK_FAIL counts
            failed(sf, "L-2", "L_2", [line("L_2")])
            self.assertEqual(sf.due(), [])
            failed(sf, "L-3", "L_3", [line("L_3")])
            self.assertEqual(sf.due(), [sig])
            self.assertNotIn(note, sf.seen)                                 # the gate's deadline note
            self.assertEqual(SharedFailures(Path(t), sf.seen).due(), [sig])  # a resume of the iteration finds it
            sf.pause([sig], 1)
            self.assertEqual(sf.due(), [])
            self.assertEqual(SharedFailures(Path(t), sf.seen).due(), [])     # once paused, never again


def three_laws(sf: SharedFailures, lines, laws=("L-1", "L-2", "L-3")) -> None:
    """Each law's node fails its gate with `lines(node id)`."""
    for law in laws:
        nid = law.replace("-", "_")
        failed(sf, law, nid, lines(nid))


def generic_notes(tmp: Path) -> list[str]:
    """The notes the gate adds whatever the candidate, as their producers write them."""
    stopped = gate.Cut("TIMEOUT: the witness phase\nMANIFEST\tw_1\t\nMANIFEST\tw_2\t\nSCEN\tw_1\tviolated\tviolated\tok").note()
    whole = gate.Cut("TIMEOUT: the witness phase\nMANIFEST\tw_1\t\nSCEN\tw_1\tviolated\tviolated\tok").note()
    (tmp / code_phase.SKELETON).write_text(json.dumps({"digest": "d"}))
    uncounted = code_phase._uncounted(tmp, "d", 0, 2)
    return stopped + whole + [uncounted]


class Lines(unittest.TestCase):
    """Which lines are compared: every line of a `CHECK_FAIL` gate but the gate's notes on how it ran."""

    def test_a_line_citing_another_rule_counts(self):
        cited = "the obligation reads rule_applies `R_9_o1` map {'subject': 'subject'}, where its holding can only bring a violation"
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            three_laws(sf, lambda nid: [cited])
            self.assertEqual(sf.due(), [cited])
            self.assertEqual(sorted(sf.seen[cited]), ["L-1", "L-2", "L-3"])

    def test_a_line_naming_no_rule_counts(self):
        reading = "parameter `p.clearance` has no reviewed value in the reading"
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            three_laws(sf, lambda nid: [reading])
            self.assertEqual(sf.due(), [reading])

    def test_the_gates_generic_notes_never_count(self):
        with tempfile.TemporaryDirectory() as t:
            notes = generic_notes(Path(t))
            self.assertEqual(len(notes), 3)
            self.assertIn("not run, never counted as passed: w_2", notes[0])
            sf = SharedFailures(Path(t), {})
            three_laws(sf, lambda nid: notes + [f"  {notes[0]}  "])
            self.assertEqual((sf.due(), sf.seen), ([], {}))

    def test_several_nodes_of_one_law_count_once(self):
        cited = "no formula of the rule reads `R_9_o1` as unless"
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            for nid in ("L_1", "L_1_o2", "L_1_o3"):
                failed(sf, "L-1", nid, [cited])
            failed(sf, "L-2", "L_2", [cited])
            self.assertEqual(sf.due(), [])
            self.assertEqual(sorted(sf.seen[cited]["L-1"]), ["L_1", "L_1_o2", "L_1_o3"])
            failed(sf, "L-3", "L_3", [cited])
            self.assertEqual(sf.due(), [cited])


class Pause(unittest.TestCase):

    def test_three_laws_pause_the_run_charged_as_usual(self):
        w = repeated()
        with R.Fixture(w, **repeated.opts) as f:
            first = f.drive(launches=1)
            st = f.state()
            pauses = [json.loads(x) for x in (paths.RESULTS / "r" / PAUSES).read_text().splitlines()]
            summary = json.loads((paths.RESULTS / "r" / "summary.json").read_text())
        self.assertEqual(first, ["paused_defect"])
        self.assertEqual(summary["status"], "paused_defect")
        self.assertIn("charged as usual", summary["stop_reason"])
        self.assertEqual([w.calls[("code", n, 1)] for n in ("L_1", "L_2", "L_3", "L_4")], [1, 1, 1, 0])   # nothing submitted after it
        self.assertEqual(len(pauses), 1)
        sig = signature("L_1", line("L_1"))
        occ = pauses[0]["occurrences"][sig]
        self.assertEqual(sorted(occ), ["L-1", "L-2", "L-3"])
        self.assertEqual(pauses[0]["sessions"][sig], {f"iter-001/plan/batch-0{k}": [f"L-{k}"] for k in (1, 2, 3)})
        self.assertEqual(occ["L-2"]["L_2"]["iter-001/plan/batch-02"], {"lines": [line("L_2")], "task": "iter-001/code/L_2"})
        self.assertIn("anthropic", pauses[0]["spent_usd"])
        nodes = {e["node"]: e for e in st["node_ledger"]}
        self.assertEqual({n: (nodes[n]["state"], nodes[n]["attempts"]) for n in ("L_1", "L_2", "L_3")},
                         {n: ("returned", 1) for n in ("L_1", "L_2", "L_3")})                   # as any CHECK_FAIL: sent to repair

    def test_the_same_failure_without_the_pause_is_charged_the_same(self):
        """The pause changes when sessions start, never what a gate costs a law: every law ends with the
        counts it has when nothing pauses."""
        w = repeated()
        with R.Fixture(w, **repeated.opts) as f:
            for _ in range(3):                                # a pause ends a launch: the operator resumes
                f.drive(launches=1)
            paused = f.state()
        w = repeated()
        with mock.patch.object(shared_failures, "SHARED_FAILURE_LAWS", 99), R.Fixture(w, **repeated.opts) as f:
            f.drive(launches=1)
            plain = f.state()
        for k in ("ledger", "node_ledger"):
            strip = lambda rows: sorted((json.dumps({x: v for x, v in r.items() if x not in ("reasons", "last_task")}, sort_keys=True)
                                         for r in rows), key=str)
            self.assertEqual(strip(paused[k]), strip(plain[k]), k)

    def test_the_resume_takes_up_the_iteration_and_the_line_never_pauses_again(self):
        w = repeated()
        with R.Fixture(w, **repeated.opts) as f:
            statuses = f.drive(launches=1) + f.drive(launches=1)
            rows = [json.loads(x) for x in (paths.RESULTS / "r" / PAUSES).read_text().splitlines()]
            st = f.state()
        self.assertEqual(statuses[0], "paused_defect")
        self.assertNotEqual(statuses[1], "paused_defect")
        self.assertEqual(w.calls[("code", "L_4", 1)], 1)                                         # coded in the resumed iteration
        self.assertEqual([w.calls[("code", n, 1)] for n in ("L_1", "L_2", "L_3")], [1, 1, 1])   # never coded again
        self.assertEqual(len([r for r in rows if "signatures" in r]), 1)
        self.assertEqual([r["answered"] for r in rows if "answered" in r], [1])                  # the resume answered it, once
        self.assertGreaterEqual(st["iteration"], 2)


class Sessions(unittest.TestCase):
    """The failing records of one session are one mistake; a second session repeating it, in this iteration
    or a later one, is the evidence of a shared input."""

    def test_the_nodes_of_one_session_never_pause_alone(self):
        cited = "the record composes `R_9` as exception, read as a condition"
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            for law, nid in (("L-1", "L_1"), ("L-2", "L_2"), ("L-2", "L_2_o2"), ("L-3", "L_3"), ("L-3", "L_3_o2")):
                failed(sf, law, nid, [cited], "iter-004/plan")
            self.assertEqual(sf.due(), [])
            self.assertEqual(shared_failures.sessions_of(sf.seen[cited]), {"iter-004/plan": ["L-1", "L-2", "L-3"]})
            later = SharedFailures(Path(t), shared_failures.carried(Path(t), sf.seen))     # its repairs pass: nothing recorded
            self.assertEqual(later.due(), [])

    def test_a_second_session_repeating_it_pauses(self):
        cited = "lemma `Core.window_le` fails on the reading's `p.window`"
        with tempfile.TemporaryDirectory() as t:
            sf = SharedFailures(Path(t), {})
            for law in ("L-1", "L-2", "L-3"):                                     # one plan session wrote all three
                failed(sf, law, law.replace("-", "_"), [cited], "iter-004/plan")
            self.assertEqual(sf.due(), [])
            later = SharedFailures(Path(t), shared_failures.carried(Path(t), sf.seen))
            failed(later, "L-1", "L_1", [cited], "iter-005/repair/L_1")
            self.assertEqual(later.due(), [cited])
            with mock.patch.object(shared_failures, "SHARED_FAILURE_ACROSS_ITERATIONS", False):
                alone = SharedFailures(Path(t), shared_failures.carried(Path(t), sf.seen))
                failed(alone, "L-1", "L_1", [cited], "iter-005/repair/L_1")
                self.assertEqual(alone.due(), [])
            later.pause([cited], 5)
            self.assertEqual(shared_failures.carried(Path(t), later.seen), {})     # a paused signature is not carried

    def test_the_next_iteration_keeps_a_held_nodes_session_and_the_open_signatures(self):
        with tempfile.TemporaryDirectory() as t:
            run = SimpleNamespace(deferred_nodes=[{"node_id": "L_1"}], deferred_concepts=[], dir=Path(t))
            open_ = {"a check": {"L-2": {"L_2": {"iter-001/plan/batch-02": {"lines": ["a check"], "task": "iter-001/code/L_2"}}}}}
            before = {"origins": {"L_1": "iter-001/plan/batch-01", "L_2": "iter-001/plan/batch-02"}, shared_failures.PROGRESS: open_}
            prog = loop.new_progress(run, before)
            self.assertEqual(prog["origins"], {"L_1": "iter-001/plan/batch-01"})       # only the held node's
            self.assertEqual(prog[shared_failures.PROGRESS], open_)


class OneSession(unittest.TestCase):
    """Four laws planned by one session fail the same check."""

    def test_node_repair_answers_one_sessions_mistake_without_a_pause(self):
        w = one_session({1})
        with R.Fixture(w) as f:
            statuses = f.drive(launches=1)
            pauses = paths.RESULTS / "r" / PAUSES
            self.assertFalse(pauses.exists() and pauses.read_text().strip())
        self.assertNotIn("paused_defect", statuses)
        self.assertEqual([w.calls[("code", n, 1)] for n in ("L_1", "L_2", "L_3", "L_4")], [1, 1, 1, 1])
        self.assertEqual([w.calls[("node_repair", n, 2)] for n in ("L_1", "L_2", "L_3", "L_4")], [1, 1, 1, 1])

    def test_a_failure_the_repairs_repeat_pauses_the_next_iteration(self):
        w = one_session({1, 2, 3})
        with R.Fixture(w) as f:
            statuses = f.drive(launches=1)
            pauses = [json.loads(x) for x in (paths.RESULTS / "r" / PAUSES).read_text().splitlines()]
        self.assertEqual(statuses, ["paused_defect"])
        self.assertEqual([w.calls[("code", n, 1)] for n in ("L_1", "L_2", "L_3", "L_4")], [1, 1, 1, 1])   # one session: no pause
        self.assertEqual([w.calls[("code", n, 2)] for n in ("L_1", "L_2", "L_3", "L_4")], [1, 0, 0, 0])   # its first repair repeats it
        sig = signature("L_1", line("L_1"))
        self.assertEqual((len(pauses), pauses[0]["iteration"]), (1, 2))
        self.assertEqual(pauses[0]["sessions"][sig], {"iter-001/plan": ["L-1", "L-2", "L-3", "L-4"], "iter-002/repair/L_1": ["L-1"]})
        self.assertEqual(pauses[0]["occurrences"][sig]["L-1"]["L_1"]["iter-002/repair/L_1"]["task"], "iter-002/code/L_1")



class Interrupted(R.Interruptions, unittest.TestCase):

    def test_a_stop_anywhere_resumes_to_the_same_pause(self):
        """The count lives in the iteration's committed progress: a stop at any point before the pause
        resumes to the same pause, with the same ledgers."""
        self.interrupt_everywhere(repeated)

if __name__ == "__main__":
    unittest.main()
