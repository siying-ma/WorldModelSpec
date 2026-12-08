"""Records whose admission rests on the run's library, within one launch.

- A node reading a rule-set operator is gated against the run's library (`integrate.set_library`):
  its admission registers that library, and the iteration that accepts it does not enter its gate's
  verdict under the key of a library its session never saw (`record_admitted`).
- Once an iteration's integration changes the library, the records whose admission key changed
  with it (a reader, and what composes one) are held to today's gates in that iteration
  (`admission_preflight` after `record_admitted`): a node composing a reader is coded at the next
  iteration of the same launch, not held until a relaunch.
- What a reader's gate reports against the run's library (a witness the library leaves undecided)
  reaches the operator's file with its cause, and fences, fails and routes nothing
  (`gate.real_set_findings`, `gate.real_set_notes`).
- A node whose provider waits for the operator gets no repair session: its law is held with it,
  uncharged, on the provider's tokens (`operator_waits`, `route_unusable`).
- A stop with a law still generating says what each of its nodes waits on (`generation_waits`).

The real loop, ledgers, admission recheck and availability run on the scripted world of
`test_recovery`; only sessions and gate verdicts are scripted."""
import collections
import json
from pathlib import Path
import unittest
from unittest import mock
from types import SimpleNamespace as NS

from harness import loop
from harness.checks import gate
from harness.model import nodeid
from harness.model.blueprint import Node
from harness.model.reading import Reading
from harness.phases import integrate, plan as plan_phase
from harness.store import paths
from harness.store.ledger import ConceptLedger, Entry, NodeLedger
from harness.store.state import UNJUDGED, commit_state
from scripts.tests.test_admission_evidence import admission, codes, loaded
from scripts.tests.test_recovery import Fixture, World, node

R, P, C = "TST-50", "TST-51", "TST-53"
LAWFUL = [{"span": "s1", "op": "lawful", "scope": "every", "who": "v", "why": "names no rule"}]


def reader(nid: str, law: str) -> dict:
    return {**node(nid, "shall b lawfully.", law), "rule_sets": LAWFUL}


def library_change_world() -> World:
    """R's node reads a rule-set operator and is accepted in iteration 1; P's node fails its first gate
    and is accepted in iteration 2, after its repair: the library R reads changes then. C's node
    composes both, so it is first coded in iteration 3, when P's node is published."""
    w = World({R: "shall b lawfully.", P: "shall p.", C: "shall c."})
    w.plans = {R: [reader("TST_50", R)], P: [node("TST_51", "shall p.", P)],
               C: [node("TST_53", "shall c.", C, compositions=["TST_50", "TST_51"])]}
    w.gate[("TST_51", 1)] = "WITNESS_FAIL"
    return w


class LibraryChange(unittest.TestCase):

    def test_a_reader_is_regated_in_the_iteration_that_changed_its_library(self):
        with Fixture(library_change_world()) as f:
            statuses = f.drive(launches=1, max_iterations=4)
            st = f.state()
            run, _led = loaded(f)
            self.assertEqual(statuses, ["complete"], st["status"])
            self.assertIn("TST_53", st["accepted_nodes"])
            self.assertEqual(f.w.calls[("code", "TST_53", 3)], 1)             # coded in the same launch, once P was published
            # admitted by the recheck after each iteration that changed the library it reads: no entry was recorded for it
            # when it was accepted (iteration 1), then P's node (iteration 2) and C's (iteration 3) joined that library
            self.assertEqual(f.w.admitted["TST_50"], 3)
            self.assertEqual(codes(run, ["TST_50", "TST_53"]), {"TST_50": "usable", "TST_53": "usable"})
            self.assertEqual(admission()["TST_50"]["verdict"], "OK")

    def test_without_the_recheck_the_composer_waits_for_a_relaunch(self):
        """The defect the recheck removes: with it disabled, P's acceptance leaves R's node without
        evidence, C's node is held on it and nothing is runnable within the launch."""
        from unittest import mock
        with Fixture(library_change_world()) as f, \
                mock.patch.object(loop, "admission_preflight", lambda *a, **k: ([], "") if "ledger" in k and len(a) == 4 else ORIG(*a, **k)):
            f.drive(launches=1, max_iterations=4)
            st = f.state()
            self.assertNotIn("TST_53", st["accepted_nodes"])
            self.assertIn("TST_53", [d["node_id"] for d in st["deferred_nodes"]])
            self.assertIn(f"`{C}`: `TST_53` held: composes or calls `TST_50` ({UNJUDGED})", st["status"][1])

    def test_a_reader_whose_gate_now_fails_is_fenced_in_the_iteration(self):
        w = library_change_world()
        w.admission["TST_50"] = "WITNESS_FAIL"                    # a defect of its own today's gate finds
        with Fixture(w) as f:
            statuses = f.drive(launches=1, max_iterations=4)
            st = f.state()
            self.assertEqual(st["fenced"]["TST_50"]["reason"], "gate")
            self.assertEqual(statuses, ["awaiting_operator"])                # an unsplit run stops on a kept node that is fenced
            self.assertIn("accepted node(s) this run keeps are fenced", st["status"][1])
            self.assertNotIn("TST_53", st["accepted_nodes"])

    def split_rejected(self, plan_attempts: int, once: bool = True):
        """The same rejection in a split run's generation stage: today's gates reject the reader at the
        recheck of iteration 1 (once, or every time)."""
        class Once(dict):
            def get(self, k, default=None):
                return self.pop(k, default)
        w = library_change_world()
        w.admission = (Once if once else dict)({"TST_50": "CHECK_FAIL"})
        w.feedback = {}                                    # iteration -> the feedback its plan session is shown
        with Fixture(w, staged=True, label_repair=True) as f:
            scripted = plan_phase.run_plan

            def run_plan(run, *a, **k):
                w.feedback[run.iteration] = run.read_notes()
                return scripted(run, *a, **k)
            with mock.patch.object(plan_phase, "run_plan", run_plan):
                statuses = f.drive(launches=1, label_deferred=True, max_iterations=5, plan_attempts=plan_attempts)
            return w, f.state(), statuses

    def test_split_generation_returns_a_rejected_own_node_to_its_planner_charged(self):
        w, st, statuses = self.split_rejected(plan_attempts=2)
        e = {x["law"]: x for x in st["ledger"]}[R]
        self.assertEqual(statuses, ["awaiting_review"], st["status"])
        self.assertFalse(any(str(g).startswith("decision:") for g in e["gaps"]), e)       # never held for the operator
        self.assertEqual((e["state"], e["attempts"]), ("planned", 1))                     # one attempt counted
        self.assertIn(("plan", R, 2), w.calls)                                           # planned again in the same launch
        self.assertIn(("code", "TST_50", 2), w.calls)                                    # and coded again under its id
        self.assertIn("TST_50", st["accepted_nodes"])
        self.assertNotIn("TST_50", st["fenced"] or {})
        self.assertIn("TST_53", st["accepted_nodes"])
        self.assertIn(f"`{R}` (attempt 1): rejected by the admission recheck — `TST_50` fenced (gate: CHECK_FAIL: scripted CHECK_FAIL); "
                      "one attempt counted", w.feedback[2])                              # the planner is shown the rejection

    def test_split_generation_closes_a_law_whose_attempts_are_spent(self):
        w, st, statuses = self.split_rejected(plan_attempts=1, once=False)
        e = {x["law"]: x for x in st["ledger"]}[R]
        self.assertEqual((e["state"], e["attempts"], e["gaps"]), ("failed", 1, []))
        self.assertIn("attempt budget (1) spent", e["reasons"][0])
        self.assertIn("rejected by the admission recheck", e["reasons"][1])
        self.assertEqual(st["fenced"]["TST_50"]["reason"], "gate")                        # a failed law keeps its node fenced
        self.assertIn("TST_50", st["accepted_nodes"])
        self.assertFalse(any(k == "plan" and R in i.split(",") and it > 1 for (k, i, it) in w.calls))

    def test_a_review_or_labels_launch_still_holds_the_law_for_the_operator(self):
        """A review or labels launch plans nothing: the rejected law is held on its own token, uncharged."""
        from harness.store.ledger import Ledger
        ledger = Ledger(Path("/nonexistent/ledger.jsonl"), [R], 2)
        ledger.mark_planned(R, ["TST_50"], 1)
        run = NS(fenced={"TST_50": {"reason": "gate", "evidence": "CHECK_FAIL: scripted"}}, opts=NS(run_id="r"),
                 all_nodes=lambda: {"TST_50": reader("TST_50", R)}, all_concepts=lambda: {})
        out = loop.split_fence_routes(run, ledger, ["TST_50"], generation=False)
        e = ledger.entries[R]
        self.assertEqual((e.state, e.attempts, e.gaps), ("blocked", 0, [f"decision:{R}"]))
        self.assertIn("held for you", out[0])

    def test_what_the_library_leaves_undecided_is_reported_and_fences_nothing(self):
        finding = {"witness": "forbid", "expected": "violated", "sets": ["#lawful:every"], "cause": "unobserved",
                   "reasons": ["absent_atom:kin.speed"]}
        with Fixture(library_change_world()) as f:
            scripted = gate.run_gate

            def reporting(n, *a, **k):
                v = scripted(n, *a, **k)
                return gate.Verdict(v.verdict, v.details, {**v.extras, gate.REAL_SET: [finding]}) if n.id == "TST_50" and v.verdict == "OK" else v
            with mock.patch.object(gate, "run_gate", reporting):
                statuses = f.drive(launches=1, max_iterations=4)
            st = f.state()
            self.assertEqual(statuses, ["complete"], st["status"])
            self.assertNotIn("TST_50", st["fenced"] or {})
            self.assertIn("TST_53", st["accepted_nodes"])
            line = gate.real_set_notes("TST_50", [finding])[0]
            self.assertIn(line, (paths.RESULTS / "r" / "TO_USER.md").read_text())
            self.assertIn("the witness cannot decide (absent_atom:kin.speed)", line)


ORIG = loop.admission_preflight


class Selection(unittest.TestCase):

    def run_of(self, nodes: dict, fenced: dict | None = None):
        return NS(all_nodes=lambda: nodes, all_concepts=lambda: {"TST_c": {"concept_id": "TST_c"}}, fenced=fenced or {})

    def test_a_reader_registers_the_runs_library_and_every_concept(self):
        nodes = {"TST_50": reader("TST_50", R), "TST_51": node("TST_51", "p", P), "TST_52": node("TST_52", "q", "TST-52")}
        sel = integrate.admission_selection(self.run_of(nodes, {"TST_52": {"reason": "gate"}}), "node", "TST_50")
        self.assertEqual(sel["nodes"], ["TST_50", "TST_51"])                  # a fenced record is no member
        self.assertEqual(sel["concepts"], ["TST_c"])

    def test_another_node_registers_its_closure_only(self):
        nodes = {"TST_50": reader("TST_50", R), "TST_51": node("TST_51", "p", P),
                 "TST_53": node("TST_53", "c", C, compositions=["TST_50"])}
        sel = integrate.admission_selection(self.run_of(nodes), "node", "TST_53")
        self.assertEqual(sel["nodes"], ["TST_50", "TST_53"])
        self.assertEqual(sel["concepts"], [])


class RealSetRows(unittest.TestCase):

    def test_an_unknown_witness_and_another_decided_tag_are_reported_with_the_library(self):
        n = Node(reader("TST_50", R))
        scen = [["forbid", "violated", "violated", "ok"], ["permit", "compliant", "compliant", "ok"],
                ["blind", "unknown", "unknown", "ok"], ["idle", "not_applicable", "not_applicable", "ok"],
                ["branch_1", "compliant", "compliant", "ok"], ["branch_2", "violated", "violated", "ok"],
                ["branch_3", "violated", "violated", "ok"], ["same", "compliant", "compliant", "ok"]]
        rows = [["forbid", "violated", "unknown", "forbid: expected violated, got unknown [composition_unknown:#lawful:every]"],
                ["permit", "compliant", "violated", ""],
                ["same", "compliant", "compliant", ""],
                ["branch_1", "compliant", "unknown", "branch_1: expected compliant, got unknown [absent_atom:kin.speed, fact_missing:fact.x]"],
                ["branch_2", "violated", "unknown",
                 "branch_2: expected violated, got unknown [absent_atom:kin.speed, composition_unknown:#lawful:every]"],
                ["branch_3", "violated", "unknown", "branch_3: #lawful:every: the scope holds no rule of the library"]]
        out = gate.real_set_findings(n, scen, rows, library="library abc")
        self.assertEqual([(f["witness"], f["cause"]) for f in out],
                         [("forbid", "set_member"), ("permit", "decided_other"), ("branch_1", "unobserved"), ("branch_2", "mixed"),
                          ("branch_3", "no_member"), ("idle", "not_run")])
        self.assertEqual((out[1]["expected"], out[1]["got"]), ("compliant", "violated"))
        self.assertTrue(all(f["library"] == "library abc" for f in out))
        self.assertEqual(out[2]["reasons"], ["absent_atom:kin.speed", "fact_missing:fact.x"])
        self.assertEqual(out[0]["sets"], ["#lawful:every"])
        cut = gate.real_set_findings(n, scen, rows, cut="stopped at the gate's deadline", library="library abc")
        self.assertEqual(cut[:5], out[:5])                                     # a stopped phase reports its missing rows, with why
        self.assertEqual((cut[5]["witness"], cut[5]["cause"], cut[5]["reasons"]), ("idle", "not_run", ["stopped at the gate's deadline"]))
        notes = gate.real_set_notes("TST_50", out)
        self.assertEqual(len(notes), 6)
        self.assertTrue(notes[0].startswith("`TST_50` (rule-set reader, reported only): witness `forbid` expects violated with its own "
                                            "set members; with the run's library library abc as the members of #lawful:every it is not "
                                            "decided — a member of the set is unknown on the witness"), notes[0])
        self.assertIn("it is violated — the run's library decides it otherwise", notes[1])

    def test_the_library_version_follows_the_rule_and_concept_files(self):
        import tempfile
        with tempfile.TemporaryDirectory() as t:
            lib = Path(t)
            (lib / "TrafficSpec" / "Rules" / "B").mkdir(parents=True)
            (lib / "TrafficSpec" / "Rules" / "B" / "R.lean").write_text("a")
            v = gate.library_version(lib)
            self.assertEqual(v, gate.library_version(lib))
            (lib / "TrafficSpec" / "Rules" / "B" / "R.lean").write_text("b")
            self.assertNotEqual(v, gate.library_version(lib))


class ReaderTimeouts(unittest.TestCase):
    """A reader's admission timeouts are counted under its own context (`integrate.timeout_key`):
    the library its operator ranges over may change between them, as it does at every integration,
    and two timeouts still pause its recheck."""

    def test_two_timeouts_while_the_library_changes_pause_the_recheck(self):
        from scripts.tests.test_admission_evidence import recheck
        with Fixture(library_change_world()) as f:
            self.assertEqual(f.drive(launches=1, max_iterations=4), ["complete"])
            f.w.admission["TST_50"] = "GATE_TIMEOUT"
            gated = f.w.admitted["TST_50"]
            member = paths.LIBRARY / nodeid.rule_path("TST_51")
            run, _led = loaded(f)
            sem = loop.semantic_inputs(run.opts)
            base, reading = {"core": sem["core"], "ontology": sem["ontology"]}, Reading(run.reading_file)
            keys = []
            for k in (1, 2, 3):
                member.write_text(f"the member as it is at the {k}th integration\n")      # the library the reader ranges over changes
                run, _led = loaded(f)
                keys.append((integrate.admission_key(run, "node", "TST_50", reading, base),
                             integrate.timeout_key(run, "node", "TST_50", reading, base)))
                out = recheck(f)
            self.assertEqual(len({a for a, _t in keys}), 3)                      # a new admission key each time
            self.assertEqual(len({t for _a, t in keys}), 1)                      # one timeout key
            self.assertEqual(f.w.admitted["TST_50"] - gated, 2)                  # gated twice, then paused
            e = admission()["TST_50"]
            self.assertEqual((e["key"], e["timeouts"], "verdict" in e), (keys[0][1], 2, False))
            self.assertTrue(any("`TST_50`: not rechecked" in x and "operational pause" in x for x in out["unjudged"]), out["unjudged"])
            self.assertEqual(sorted(loop.admission_paused_records(out["run"], [("node", "TST_50")])), ["TST_50"])
            self.assertNotIn("TST_50", out["run"].fenced)

    def test_the_timeout_key_of_a_record_reaching_no_operator_is_its_admission_key(self):
        with Fixture(library_change_world()) as f:
            f.drive(launches=1, max_iterations=4)
            run, _led = loaded(f)
            sem = loop.semantic_inputs(run.opts)
            base, reading = {"core": sem["core"], "ontology": sem["ontology"]}, Reading(run.reading_file)
            self.assertEqual(integrate.timeout_key(run, "node", "TST_51", reading, base), integrate.admission_key(run, "node", "TST_51", reading, base))
            for i in ("TST_50", "TST_53"):                                       # the reader, and what composes it
                self.assertNotEqual(integrate.timeout_key(run, "node", i, reading, base), integrate.admission_key(run, "node", i, reading, base))


class ReaderRecheckByRelevance(unittest.TestCase):
    """A reader's judged verdict is kept under its timeout key (`judged_key`): when only the library
    its operators range over changed, its recheck runs only what reads that library (`judged` false);
    a change to its own files runs the whole gate."""

    def keys(self, f):
        run, _led = loaded(f)
        sem = loop.semantic_inputs(run.opts)
        base, reading = {"core": sem["core"], "ontology": sem["ontology"]}, Reading(run.reading_file)
        return (integrate.admission_key(run, "node", "TST_50", reading, base), integrate.timeout_key(run, "node", "TST_50", reading, base))

    def test_a_members_only_change_reruns_only_what_reads_the_library(self):
        from scripts.tests.test_admission_evidence import recheck
        with Fixture(library_change_world()) as f:
            self.assertEqual(f.drive(launches=1, max_iterations=4), ["complete"])
            # entered with its judged verdict when accepted (iteration 1), then held to each library P's and C's nodes made
            self.assertEqual((f.w.admitted["TST_50"], f.w.library_only["TST_50"]), (3, 3))
            key, tkey = self.keys(f)
            e = admission()["TST_50"]
            self.assertEqual((e["key"], e["judged_key"], e["verdict"]), (key, tkey, "OK"))
            self.assertEqual(e["details"], ["accepted by the run's own gate in iteration 1"])      # the judged verdict's own details
            (paths.LIBRARY / nodeid.rule_path("TST_51")).write_text("an unrelated member changed\n")
            out = recheck(f)
            self.assertEqual((f.w.admitted["TST_50"], f.w.library_only["TST_50"]), (4, 4))
            key2, tkey2 = self.keys(f)
            self.assertNotEqual(key2, key)
            self.assertEqual(tkey2, tkey)
            e = admission()["TST_50"]
            self.assertEqual((e["key"], e["judged_key"], e["verdict"], e["details"]),
                             (key2, tkey, "OK", ["accepted by the run's own gate in iteration 1"]))
            self.assertTrue(any("`TST_50`: only the library its rule-set operators range over changed" in x for x in out["notes"]), out["notes"])
            self.assertEqual(codes(out["run"], ["TST_50", "TST_53"]), {"TST_50": "usable", "TST_53": "usable"})

    def test_a_change_of_its_own_files_runs_the_whole_gate(self):
        from scripts.tests.test_admission_evidence import recheck
        with Fixture(library_change_world()) as f:
            f.drive(launches=1, max_iterations=4)
            gated, library_only = f.w.admitted["TST_50"], f.w.library_only["TST_50"]
            (paths.LIBRARY / nodeid.witness_path("TST_50")).write_text("its own witnesses changed\n")
            recheck(f)
            self.assertEqual((f.w.admitted["TST_50"] - gated, f.w.library_only["TST_50"] - library_only), (1, 0))
            key, tkey = self.keys(f)
            e = admission()["TST_50"]
            self.assertEqual((e["key"], e["judged_key"], e["verdict"], e["details"]), (key, tkey, "OK", []))

    def test_a_library_recheck_that_fails_fences_and_the_next_change_runs_the_whole_gate(self):
        from scripts.tests.test_admission_evidence import recheck
        with Fixture(library_change_world()) as f:
            f.drive(launches=1, max_iterations=4)
            f.w.admission["TST_50"] = "CHECK_FAIL"                    # the static check over the library now fails
            (paths.LIBRARY / nodeid.rule_path("TST_51")).write_text("a member now reads an intention\n")
            library_only = f.w.library_only["TST_50"]
            out = recheck(f)
            self.assertEqual(f.w.library_only["TST_50"] - library_only, 1)
            self.assertEqual(out["run"].fenced["TST_50"]["reason"], "gate")
            self.assertNotIn("judged_key", admission()["TST_50"])
            f.w.admission["TST_50"] = "OK"
            (paths.LIBRARY / nodeid.rule_path("TST_51")).write_text("the member changed again\n")
            gated = f.w.admitted["TST_50"]
            out = recheck(f)
            # the whole gate; then, once the node composing it has its dependency fence lifted (its fence is part of the
            # library the reader ranges over), only what reads the library, in the same recheck
            self.assertEqual((f.w.admitted["TST_50"] - gated, f.w.library_only["TST_50"] - library_only), (2, 2))
            self.assertNotIn("TST_50", out["run"].fenced)


F1, F2, RD, PL = "TST-80", "TST-81", "TST-82", "TST-83"


def readers_world() -> World:
    """Three nodes reading a rule-set operator (TST_80, TST_81, TST_82) and one plain node (TST_83),
    each of its own law, composing nothing: every node is a member of the readers' library."""
    w = World({F1: "shall a lawfully.", F2: "shall b lawfully.", RD: "shall c lawfully.", PL: "shall p."})
    w.plans = {F1: [reader("TST_80", F1)], F2: [reader("TST_81", F2)], RD: [reader("TST_82", RD)],
               PL: [node("TST_83", "shall p.", PL)]}
    return w


class ParallelReaderKeys(unittest.TestCase):
    """A rule-set reader's admission key digests every other node's record, files and fence, so a
    recheck run side by side must not compute it on a library a record has left only while its own
    gate runs, and must end with every reader's entry under its current key:
    - a `gate` fence whose key changed stands until that record's gate returns;
    - a reader's recheck begins once every record reaching no reader has ended (`recheck_reach`);
    - after the pass, the readers whose entry names another key are held to their recheck again, to
      a fixed point within `READER_RECHECK_ROUNDS` rounds, the readers still left being reported."""

    def recheck(self, f, workers: int = 4, verdict=None, hold: float = 0.2) -> tuple[dict, list]:
        """One admission recheck with `workers` gates side by side, each held open `hold` seconds;
        `verdict(id, registry)` overrides the scripted verdict of a gate given its registry."""
        import threading
        import time
        scripted, spans, lock = gate.run_gate, [], threading.Lock()

        def timed(n, reading, baseline, d, *a, **k):
            t0 = time.monotonic()
            time.sleep(hold)
            if verdict is not None:
                reg = json.loads((Path(d) / "registry.json").read_text())
                f.w.admission[n.id] = verdict(n.id, reg)
            v = scripted(n, reading, baseline, d, *a, **k)
            with lock:
                spans.append((n.id, t0, time.monotonic(), k.get("judged", True)))
            return v
        run, led = loaded(f)
        sem = loop.semantic_inputs(run.opts)
        unjudged, notes = [], []
        with mock.patch.object(gate, "run_gate", timed):
            failed = integrate.admission_recheck(run, Reading(run.reading_file), {"core": sem["core"], "ontology": sem["ontology"]},
                                                 unjudged, notes, workers=workers)
        commit_state(run, led, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2))
        return {"failed": failed, "unjudged": unjudged, "notes": notes, "run": run, "ledger": led}, spans

    def stale(self, run) -> list[str]:
        """The readers whose entry (a pass, or a `gate` fence) names another key than their current one."""
        sem = loop.semantic_inputs(run.opts)
        base, reading, cache = {"core": sem["core"], "ontology": sem["ontology"]}, Reading(run.reading_file), admission()
        out = []
        for i in ("TST_80", "TST_81", "TST_82"):
            stored = run.fenced[i]["key"] if i in run.fenced else cache[i].get("key")
            if stored != integrate.admission_key(run, "node", i, reading, base):
                out.append(i)
        return out

    def fenced_pair(self, f):
        """TST_80 and TST_81 rejected by today's gates under their keys, TST_82 passing."""
        self.assertEqual(f.drive(1), ["complete"])
        f.w.admission.update({"TST_80": "CHECK_FAIL", "TST_81": "CHECK_FAIL"})
        self.change_member()
        for _ in range(2):                                     # one gate at a time, until each fence names its current key
            out, _ = self.recheck(f, workers=1, hold=0)
        self.assertEqual(sorted(out["run"].fenced), ["TST_80", "TST_81"])
        self.assertEqual(self.stale(out["run"]), [])

    def change_member(self, text: str = "the plain member changed\n") -> None:
        """A change of the plain node's files: the library every reader ranges over changes."""
        p = paths.LIBRARY / nodeid.rule_path("TST_83")
        p.write_text(p.read_text() + text)

    def test_two_fences_lifted_and_imposed_again_leave_no_reader_stale(self):
        """The race: both fenced readers' keys change, so both are gated again under their new keys
        while the third reader's recheck runs beside them. Their fences stand while their gates run,
        so the third reader's key is computed on the library as it is again once they return."""
        with Fixture(readers_world()) as f:
            self.fenced_pair(f)
            self.change_member()
            before = collections.Counter(f.w.admitted)
            out, spans = self.recheck(f)
            run = out["run"]
            self.assertEqual(sorted(run.fenced), ["TST_80", "TST_81"])
            self.assertEqual(self.stale(run), [])
            self.assertEqual(sorted((collections.Counter(f.w.admitted) - before).elements()),
                             ["TST_80", "TST_81", "TST_82", "TST_83"])     # each gated once: no further round was needed
            at = {i: (s, e) for i, s, e, _j in spans}
            self.assertLess(max(at[i][0] for i in ("TST_80", "TST_81", "TST_82")),
                            min(at[i][1] for i in ("TST_80", "TST_81", "TST_82")))   # the readers' gates ran side by side
            self.assertLessEqual(at["TST_83"][1], min(at[i][0] for i in ("TST_80", "TST_81", "TST_82")))   # after the plain node's
            self.assertEqual(codes(run, ["TST_82"]), {"TST_82": "usable"})
            lifted = {h["id"] for h in run.fence_history if h.get("lifted", "").startswith("its admission key changed")}
            self.assertEqual(lifted, {"TST_80", "TST_81"})                    # their earlier rejections went to history
            self.assertEqual(out["unjudged"], [])

    def test_a_reader_newly_fenced_beside_another_is_followed_by_its_library_recheck(self):
        """TST_80 is rejected for the first time while TST_82's recheck runs beside it: TST_82's key
        was computed with TST_80 a member, so it is held to the library again, in the same recheck,
        running only what reads the library."""
        with Fixture(readers_world()) as f:
            self.assertEqual(f.drive(1), ["complete"])
            self.change_member()
            f.w.admission["TST_80"] = "CHECK_FAIL"
            only = collections.Counter(f.w.library_only)
            out, spans = self.recheck(f)
            run = out["run"]
            self.assertEqual(sorted(run.fenced), ["TST_80"])
            self.assertEqual(self.stale(run), [])
            self.assertEqual((f.w.library_only - only)["TST_82"], 2)        # the pass, then one round on the library TST_80 left
            self.assertEqual(codes(run, ["TST_81", "TST_82"]), {"TST_81": "usable", "TST_82": "usable"})
            self.assertEqual(out["unjudged"], [])

    def test_readers_that_change_each_others_library_are_reported_at_the_bound(self):
        """TST_80 is rejected whenever TST_81 is a member of its library, and TST_81 whenever TST_80 is:
        side by side their verdicts alternate round after round; at the bound each is reported, and
        left without evidence under its current key for the next launch."""
        with Fixture(readers_world()) as f:
            self.assertEqual(f.drive(1), ["complete"])
            self.change_member()
            other = {"TST_80": "TST_81", "TST_81": "TST_80"}
            pick = lambda i, reg: ("CHECK_FAIL" if other[i] in reg["nodes"] else "OK") if i in other else "OK"
            before = collections.Counter(f.w.admitted)
            out, _ = self.recheck(f, verdict=pick, hold=0.05)
            run = out["run"]
            rounds = integrate.READER_RECHECK_ROUNDS
            self.assertEqual((collections.Counter(f.w.admitted) - before)["TST_80"], 1 + rounds)
            # the third reader's library holds the pair's last fences too
            self.assertEqual(sorted(self.stale(run)), ["TST_80", "TST_81", "TST_82"])
            self.assertEqual(sorted(x.split("`")[1] for x in out["unjudged"] if "still changed after" in x),
                             ["TST_80", "TST_81", "TST_82"])
            self.assertEqual(codes(run, ["TST_82"]), {"TST_82": UNJUDGED})


class OwnUnjudged(unittest.TestCase):
    """A law whose own published node has no admission evidence under its current key: the generation
    report lists that node as `unjudged`, the stop reason names it, and it is work for the next launch
    (its admission recheck runs before any session) until its recheck is paused after its timeouts."""

    def stale_reader(self, f):
        self.assertEqual(f.drive(1), ["complete"])
        cache = admission()
        cache["TST_82"]["key"] = "an older library"
        (paths.RESULTS / "r" / "admission.json").write_text(json.dumps(cache))
        return loaded(f)

    def test_listed_as_unjudged_and_work_for_the_next_launch(self):
        from harness.phases import feedback
        with Fixture(readers_world()) as f:
            run, led = self.stale_reader(f)
            led.entries[RD].state = "planned"                              # its law not yet accepted
            g = feedback.generation_report(run, led)
            self.assertIn(["TST_82", "TST_82", UNJUDGED], g["laws"]["waiting_provider"][RD])
            self.assertNotIn(RD, g["laws"]["generating"])
            waits = loop.generation_waits(run, led)
            self.assertEqual(waits[RD], ["`TST_82` is published without admission evidence under its current key: the admission "
                                         "recheck at the next launch judges it"])
            work = loop.runnable_work(run, run.opts, led, ConceptLedger(run.concept_ledger_file, 3),
                                      NodeLedger(run.node_ledger_file, 2), {})
            self.assertEqual(work["unjudged"], ["TST_82"])
            cache = admission()                                            # its recheck paused after its timeouts
            sem = loop.semantic_inputs(run.opts)
            cache["TST_82"] = {"key": integrate.timeout_key(run, "node", "TST_82", Reading(run.reading_file),
                                                            {"core": sem["core"], "ontology": sem["ontology"]}),
                               "timeouts": integrate.ADMISSION_TIMEOUT_BOUND, "timeout_seconds": 1.0}
            (paths.RESULTS / "r" / "admission.json").write_text(json.dumps(cache))
            run, _l = loaded(f)
            run.law_entries = led.entries
            work = loop.runnable_work(run, run.opts, led, ConceptLedger(run.concept_ledger_file, 3),
                                      NodeLedger(run.node_ledger_file, 2), {})
            self.assertEqual(work["unjudged"], [])
            self.assertIn(f"--laws {RD} --admission", loop.generation_waits(run, led)[RD][0])

    def test_a_launch_whose_only_work_is_an_unjudged_node_stops_for_the_next_launch(self):
        with Fixture(readers_world()) as f:
            self.stale_reader(f)
            real = integrate.admission_recheck
            with mock.patch.object(integrate, "admission_recheck", lambda *a, **k: {}):   # this launch's recheck judges nothing
                statuses = f.drive(1, max_iterations=5)
            st = f.state()
            self.assertEqual(statuses, ["incomplete"], st)
            self.assertIn("1 published node(s) have no admission evidence under their current key", st["status"][1])
            self.assertIn("['TST_82']", st["status"][1])
            f.drive(1, max_iterations=5)                                   # the next launch's recheck judges it
            self.assertIs(real, integrate.admission_recheck)
            self.assertNotIn("no admission evidence", f.state()["status"][1])
            run, _led = loaded(f)
            self.assertEqual(codes(run, ["TST_82"]), {"TST_82": "usable"})


def operator_wait_world() -> World:
    """A's node is accepted in iteration 1; B's node composes it, so it is first coded in iteration 2,
    and fails that gate."""
    w = World({"TST-60": "shall a.", "TST-61": "shall b."})
    w.plans = {"TST-60": [node("TST_60", "shall a.", "TST-60")],
               "TST-61": [node("TST_61", "shall b.", "TST-61", compositions=["TST_60"])]}
    w.gate[("TST_61", 2)] = "WITNESS_FAIL"
    return w


class RepairOnHeldProvider(unittest.TestCase):

    def test_no_repair_session_for_a_node_whose_provider_waits_for_the_operator(self):
        with Fixture(operator_wait_world()) as f:
            f.drive(launches=1, max_iterations=2)
            run, led = loaded(f)
            self.assertEqual(NodeLedger(run.node_ledger_file, 2).entries["TST_61"].state, "returned")
            led.revoke("TST-60", ["test: the operator's decision is pending"])
            led.block("TST-60", ["G-TST-1"], ["test: a gap of its own"])
            commit_state(run, led, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2))
            f.drive(launches=1, max_iterations=4)
            st = f.state()
            self.assertEqual(f.w.calls[("node_repair", "TST_61", 3)], 0)
            b = next(e for e in st["ledger"] if e["law"] == "TST-61")
            self.assertEqual((b["state"], b["gaps"], b["waits_on"]), ("blocked", ["G-TST-1"], ["TST-60"]))
            self.assertTrue(any("composes ['TST_60'], whose law(s) wait for the operator" in r for r in b["reasons"]), b["reasons"])

    def test_a_usable_provider_gets_its_repair(self):
        with Fixture(operator_wait_world()) as f:
            f.drive(launches=1, max_iterations=4)
            self.assertEqual(f.w.calls[("node_repair", "TST_61", 3)], 1)
            self.assertIn("TST_61", f.state()["accepted_nodes"])


class GenerationWaits(unittest.TestCase):

    def test_a_law_without_its_nodes_names_each_and_a_complete_one_nothing(self):
        e1, e2 = Entry("TST-70"), Entry("TST-71")
        e1.state, e1.nodes, e2.state, e2.nodes = "planned", ["TST_70", "TST_70_o2"], "planned", ["TST_71"]
        run = NS(all_nodes=lambda: {"TST_71": {}}, deferred_nodes=[], all_concepts=lambda: {}, fenced={}, law_entries=None,
                 gated_ids=("TST_71",))
        out = loop.generation_waits(run, NS(entries={"TST-70": e1, "TST-71": e2}))
        self.assertEqual(out, {"TST-70": ["`TST_70` is neither published nor held", "`TST_70_o2` is neither published nor held"]})


if __name__ == "__main__":
    unittest.main()
