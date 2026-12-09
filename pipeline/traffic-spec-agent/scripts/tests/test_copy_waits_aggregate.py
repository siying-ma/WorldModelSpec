"""A copied record whose gate reads an aggregate the subset run has still to admit waits for it.

A subset run copies its source's records; a source aggregate admission whose inputs changed is not
taken at entry (`aggregate.import_from`), so the run's own aggregate phase selects and admits it
again in its first iteration. Until then today's reading does not declare it, and a gate on that
reading rejects every record that reads it for that alone. Such a record is not held to its gate at
the launch's admission recheck: it waits, unjudged and not fenced, and is held to today's gates by
the recheck right after the aggregate phase, before any repair or plan session of that iteration:
- the aggregate admitted and the gate passing: the record stays copied, its law is not planned;
- the aggregate admitted and the gate failing for another reason: its law joins the subset in
  that iteration, uncharged;
- the aggregate refused (the selection makes the pair no aggregate): the gate rejects it on the
  undeclared aggregate, and its law joins the subset in that iteration, uncharged, as any copied
  record failing today's gates;
- a record composing one that waits waits too, and stays copied with it;
- a record that waits and fails for another reason too is judged only once the aggregate is
  admitted (its gate on a reading without the aggregate stops before its witnesses), and joins then,
  in the same iteration, before any plan session;
- a waiting record's modules are built at the launch all the same (no gate, no verdict), so a
  program importing the whole view (a concept's replay) finds them; one whose own files do not build
  is fenced at the launch and its law joins the subset then;
- the launch's context check leaves a waiting record out (an upheld challenge replayed on a reading
  without the aggregate decides nothing about it), and the recheck after the aggregate phase checks
  it on its context with the aggregate;
- the aggregate held (its selection stayed defective; the pair is asked again next iteration): the
  record keeps waiting, unjudged and not fenced, out of the operational library, so no integration
  evaluates it without the aggregate; its law is held, and stays copied.
A record that reads no awaited aggregate is held to today's gates at the launch, as before. The
fixtures are those of `test_copy_runs` (the scripted world of `test_recovery`)."""
import json
import unittest
from unittest import mock

from harness import loop
from harness.lean import index_sync, lean
from harness.model import definitions as definitions_mod, nodeid
from harness.model.reading import Reading
from harness.phases import aggregate as aggregate_phase, integrate, review
from harness.store import paths
from scripts.tests.test_copy_runs import A, B, C, D, OPT, copy_laws, copy_state, launch_copy, source, world
from scripts.tests.test_recovery import Fixture, node

DEF, TERM = "DEF-T-1", "vehicle"
AID = f"{DEF}::{TERM}"
CLAIM = f"ru.aggregate={AID}"
TABLE = {"laws": {C: [{"status": "resolved", "definition": DEF, "term": TERM}]}}


def claiming(rec: dict) -> dict:
    """The record with its subject's class read through the aggregate."""
    out = json.loads(json.dumps(rec))
    out["subject"]["class_elements"] = [CLAIM]
    out["binders"][0]["class_elements"] = [CLAIM]
    return out


def declared() -> bool:
    return Reading(paths.run_dir("N") / "reading.json").aggregate(AID) is not None


class Gate(dict):
    """Today's admission gate on the copy run: a record reading the aggregate is rejected on it while
    the run's reading does not declare it (`CHECK_FAIL`); once it does, its scripted verdict (`after`),
    else OK. `other` gives a record a failure of its own whatever the reading."""

    def __init__(self, readers, after=None, other=None):
        super().__init__()
        self.readers, self.after, self.other = set(readers), dict(after or {}), dict(other or {})
        self.asked: list[tuple[str, bool]] = []

    def of(self, ident: str) -> list[tuple[str, bool]]:
        return [x for x in self.asked if x[0] == ident]

    def get(self, k, default=None):
        self.asked.append((k, declared()))
        if k in self.other:
            return self.other[k]
        if k in self.readers and not declared():
            return "CHECK_FAIL"
        return self.after.get(k, default)


def admitting(w, admit=True):
    """The aggregate phase of the copy run: it selects the pair, and admits the aggregate (`admit`) or
    makes the pair no aggregate."""
    def prepare(run, laws, defs, onto, out_dir):
        w.call("aggregate_prepare", "-", run.iteration)
        rows = aggregate_phase.load_selection(run)
        rows[(DEF, TERM)] = {"definition": DEF, "term": TERM, "representation": "aggregate" if admit else "not_aggregate",
                             "target": AID if admit else None, "quote": "q", "reason": "r"}
        aggregate_phase.save_selection(run, rows)
        if admit:
            aggregate_phase._set_reading(run, {"id": AID, "included": ["ru.motor_vehicle"], "unresolved": [], "certificate": "c1"})
        return [], [], {}, None
    return prepare


def holding(w):
    """The aggregate phase of the copy run when the pair's selection stays defective: no row is
    written, the aggregate is not admitted, and the laws that use the pair are held this iteration."""
    def prepare(run, laws, defs, onto, out_dir):
        w.call("aggregate_prepare", "-", run.iteration)
        return [], [], {C: "the representation stayed defective; held, uncharged, and asked again next iteration"}, None
    return prepare


class CopyWaitsForAggregate(unittest.TestCase):

    def launch(self, w, f, gate, admit=True, broken=(), prepare=None):
        """The copy run's first launch; `broken`: records whose own files do not build."""
        laws = copy_laws(f, D)
        w.admission = gate
        w.calls.clear()
        self.mark = len(w.log)
        self.built: list[list[str]] = []

        def lake_build(lib, targets=None, timeout=0):
            self.built.append(list(targets or []))
            w.tick("build", *(targets or []))
            bad = [i for i in broken if nodeid.rule_module(i) in (targets or [])]
            return (1, "".join(f"error: {nodeid.rule_path(i)}:3:0: unknown identifier 'x'\n" for i in bad)) if bad else (0, "")
        with mock.patch.object(integrate, "gate_digest", lambda: "the gate changed since the source"), \
                mock.patch.object(definitions_mod, "load_table", lambda *a, **k: TABLE), \
                mock.patch.object(aggregate_phase, "prepare", prepare or admitting(w, admit)), \
                mock.patch.object(lean, "lake_build", lake_build):
            return launch_copy(f, laws)

    @staticmethod
    def planned(w) -> list[str]:
        return sorted({law for (kind, k, it) in w.calls if kind == "plan" for law in k.split(",")})

    def joined(self, law: str) -> None:
        e = {x["law"]: x for x in copy_state()["ledger"]}[law]
        self.assertEqual(e["attempts"], 0, e)                         # uncharged
        self.assertFalse(e.get("inherited"), e)
        self.assertIn("fails today's gates: joins the subset", json.dumps(e))
        self.assertFalse(any(str(g).startswith("decision:") for g in e["gaps"]), e)

    def kept(self, law: str) -> None:
        e = {x["law"]: x for x in copy_state()["ledger"]}[law]
        self.assertEqual((e.get("inherited") or {}).get("from"), "S", e)

    def test_waits_then_passes_and_stays_copied(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            self.assertEqual(gate.asked.count(("L_22", False)), 0)      # never gated on a reading without the aggregate
            self.assertGreaterEqual(gate.asked.count(("L_22", True)), 1)  # held to today's gates once it is admitted
            self.assertEqual(self.planned(w), [D])                      # only the listed law is planned
            self.kept(C)
            self.assertNotIn("L_22", copy_state()["fenced"])
            self.assertIn("L_22", copy_state()["accepted_nodes"])
            first_plan = min(it for (kind, _k, it) in w.calls if kind == "plan")
            prep = min(it for (kind, _k, it) in w.calls if kind == "aggregate_prepare")
            self.assertEqual((prep, first_plan), (1, 1))
            log = [x for x in w.log[self.mark:] if x[:2] in (("call", "aggregate_prepare"), ("admission", "L_22"), ("call", "plan"))]
            self.assertEqual([x[1] for x in log][:3], ["aggregate_prepare", "L_22", "plan"], log)   # phase, recheck, plan
            notes = (paths.run_dir("N") / "TO_USER.md").read_text() if (paths.run_dir("N") / "TO_USER.md").exists() else ""
            self.assertIn("this run's aggregate phase has still to admit", json.dumps(copy_state()) + notes)

    def test_waits_then_fails_for_another_reason_and_joins(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        w.plans[(C, 1)] = [{**claiming(w.plans[C][0]), "applicability": "a, re-planned"}]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"}, after={"L_22": "WITNESS_FAIL"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            self.assertEqual(gate.asked.count(("L_22", False)), 0)
            self.assertEqual(self.planned(w), [C, D])                   # it joins in this launch's first iteration
            self.assertEqual(min(it for (kind, k, it) in w.calls if kind == "plan" and C in k.split(",")), 1)
            self.joined(C)

    def test_a_refused_aggregate_joins_as_a_copied_record_failing_todays_gates(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        w.plans[(C, 1)] = [{**node("L_22", "shall keep right.", C, derived=["drv.motion.slow"]), "applicability": "a, re-planned"}]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            statuses = self.launch(w, f, gate, admit=False)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            self.assertEqual(gate.of("L_22")[:1], [("L_22", False)])    # gated once the phase decided, on the undeclared aggregate
            self.assertNotIn(("L_22", True), gate.asked)
            self.assertEqual(self.planned(w), [C, D])
            self.assertEqual(min(it for (kind, k, it) in w.calls if kind == "plan" and C in k.split(",")), 1)
            self.joined(C)

    def test_a_held_aggregate_keeps_its_records_waiting_out_of_the_library(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            w.broken = {"L_22"}                                         # its witnesses cannot hold on a reading without the aggregate
            statuses = self.launch(w, f, gate, prepare=holding(w))
            self.assertNotIn("baseline_broken", statuses)               # out of every integration while it waits
            self.assertNotIn(("L_22", False), gate.asked)               # never gated on a reading without the aggregate
            self.assertIn("L_22", index_sync.inactive())
            self.assertNotIn("L_22", copy_state()["fenced"])
            self.assertIn("L_22", copy_state()["accepted_nodes"])
            self.assertNotIn(C, self.planned(w))                        # held, not planned again
            self.kept(C)

    def test_a_record_composing_a_waiting_record_waits_with_it(self):
        w = world()
        w.plans[A] = [w.plans[A][0], claiming(w.plans[A][1]), w.plans[A][2]]   # L_20_o1 reads the aggregate; L_21 composes it
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_20_o1", "L_21"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            for ident in ("L_20_o1", "L_21"):
                with self.subTest(ident=ident):
                    self.assertNotIn((ident, False), gate.asked)
                    self.assertIn((ident, True), gate.asked)
            self.assertEqual(self.planned(w), [D])
            for law in (A, B):
                self.kept(law)
            self.assertEqual(copy_state()["fenced"], {})

    def test_a_waiting_record_failing_for_another_reason_too_is_judged_after_the_phase_and_joins_before_any_plan(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        w.plans[(C, 1)] = [{**claiming(w.plans[C][0]), "applicability": "a, re-planned"}]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"}, other={"L_22": "UNSOUND"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            self.assertEqual(gate.of("L_22")[:1], [("L_22", True)])     # judged first after the phase
            self.assertEqual(self.planned(w), [C, D])
            self.assertEqual(min(it for (kind, k, it) in w.calls if kind == "plan" and C in k.split(",")), 1)
            self.joined(C)

    def test_a_record_reading_no_awaited_aggregate_is_held_to_todays_gates_at_the_launch(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            first = [k for k, _d in gate.asked]
            self.assertIn("L_20_o1", first[:first.index("L_22")])        # the others ran at the launch, before L_22

    def test_a_waiting_record_is_built_at_the_launch_before_the_aggregate_phase(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            log = w.log[self.mark:]
            built = next(i for i, x in enumerate(log) if x[0] == "build" and nodeid.rule_module("L_22") in x)
            phase = next(i for i, x in enumerate(log) if x[:2] == ("call", "aggregate_prepare"))
            self.assertLess(built, phase)                               # compiled at the launch, before any session
            self.assertIn(nodeid.witness_module("L_22"), log[built])
            self.assertEqual(gate.asked.count(("L_22", False)), 0)      # and never gated there
            self.kept(C)

    def test_a_waiting_record_whose_files_do_not_build_joins_at_the_launch(self):
        w = world()
        w.plans[C] = [claiming(w.plans[C][0])]
        w.plans[(C, 1)] = [{**claiming(w.plans[C][0]), "applicability": "a, re-planned"}]
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"L_22"})
            statuses = self.launch(w, f, gate, broken={"L_22"})
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            self.assertEqual(gate.of("L_22"), [])                       # no gate: its own build failed
            self.assertEqual(self.planned(w), [C, D])
            self.assertEqual(min(it for (kind, k, it) in w.calls if kind == "plan" and C in k.split(",")), 1)
            self.joined(C)
            e = {x["law"]: x for x in copy_state()["ledger"]}[C]
            self.assertIn("BUILD_FAIL", json.dumps(e))

    def test_the_context_check_waits_with_the_record_and_runs_after_the_phase(self):
        """A copied concept that reads the aggregate, with an upheld challenge its replay would confirm
        on a reading without the aggregate: the launch's context check leaves it out (no `context`
        fence), and the recheck after the phase checks it on its context with the aggregate."""
        real = integrate.recheck_contexts
        w = world()
        w.plans[A] = [{**w.plans[A][0], "elements": [{"atoms": ["kin.speed", CLAIM], "concepts": []}]}, *w.plans[A][1:]]
        replays: list[bool] = []
        calls: list[tuple[bool, list[str]]] = []

        def divergences(*a, **k):                                       # a confirmed divergence only without the aggregate
            replays.append(declared())
            return ([{"case_id": "kept", "line": "the body decides it the other way"}] if not declared() else []), [], [], []

        def recheck(run, reading, base, laws, only=None, waiting=frozenset()):
            if run.opts.run_id == "N" and not any(r.get("case_id") == "kept" for r in review._all_rows(run)):
                review.append_ruling(run, {"subject": "drv.motion.slow", "key": "concept:drv.motion.slow",
                                           "schema": review.CONCEPT_CASE_SCHEMA, "case_id": "kept", "ruling": "upheld",
                                           "obligation": "satisfied", "iteration": 1, "kind": "fails_wrongly",
                                           "contract_words": "drv.motion.slow holds", "contract_verdict": "holds",
                                           "grounding": {"v": 1}, "instance": {}, "at": 0,
                                           "trace": {"scenes": [{"t": 0, "users": [{"track": 1}]}]}})
            calls.append((declared() if run.opts.run_id == "N" else None, sorted(waiting)))
            with mock.patch.object(review, "execute_concept_divergences", divergences):
                return real(run, reading, base, laws, only, waiting)
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            gate = Gate({"drv.motion.slow", "L_20_o2", "L_22"})
            with mock.patch.object(integrate, "recheck_contexts", recheck):
                statuses = self.launch(w, f, gate)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            mine = [c for c in calls if c[0] is not None]
            self.assertIn((False, ["L_20_o2", "L_22", "drv.motion.slow"]), mine)   # at the launch: the waiting records left out
            self.assertIn((True, []), mine)                                        # after the phase: nothing waits
            self.assertNotIn(False, replays)                            # never replayed on a reading without the aggregate
            self.assertIn(True, replays)                                # replayed once it is admitted
            self.assertEqual(copy_state()["fenced"], {})
            self.assertEqual(self.planned(w), [D])
            for law in (A, C):
                self.kept(law)


class PendingAggregates(unittest.TestCase):
    """`loop.pending_aggregates`: what the launch's aggregate phase has still to admit."""

    def run_with(self, rows, reading_aggs, **opts):
        run = mock.Mock()
        run.reading_file = self.tmp / "reading.json"
        run.reading_file.write_text(json.dumps({"params": [], "aggregates": reading_aggs}))
        o = mock.Mock(label_stage=False, review_stage=False)
        for k, v in opts.items():
            setattr(o, k, v)
        with mock.patch.object(definitions_mod, "load_table", lambda *a, **k: TABLE), \
                mock.patch.object(aggregate_phase, "load_selection", lambda r: rows):
            return loop.pending_aggregates(run, o)

    def setUp(self):
        import tempfile
        from pathlib import Path
        self._d = tempfile.TemporaryDirectory()
        self.tmp = Path(self._d.name)

    def tearDown(self):
        self._d.cleanup()

    def test_cases(self):
        sel = lambda rep: {(DEF, TERM): {"definition": DEF, "term": TERM, "representation": rep, "target": AID if rep == "aggregate" else None}}
        self.assertEqual(self.run_with({}, []), {AID})                               # not selected yet
        self.assertEqual(self.run_with(sel("aggregate"), []), {AID})                 # selected, its admission cut
        self.assertEqual(self.run_with(sel("aggregate"), [{"id": AID, "included": [], "unresolved": []}]), set())   # admitted
        self.assertEqual(self.run_with(sel("not_aggregate"), []), set())             # refused
        self.assertEqual(self.run_with(sel("gap"), []), set())
        self.assertEqual(self.run_with({}, [], review_stage=True), set())            # no aggregate phase in this launch
        self.assertEqual(self.run_with({}, [], label_stage=True), set())


if __name__ == "__main__":
    unittest.main()
