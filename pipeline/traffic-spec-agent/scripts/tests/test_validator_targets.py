"""What a plan may compose, as the validator sees it in the run (`validate_a_for_run`): the other
planned laws' active plan records (held, or under a node repair) are known targets, so a law may be
planned on a node not yet published and coded once it is; a published node its law's current plan no
longer lists is superseded, and `check_compositions` refuses it as it refuses a fenced one.

A candidate transaction validates its affected records through the same call, on its own view of the
run: its records, its reading, its mapping index and its own copy of the law ledger, with the run's
definitions table; so a repair the loop would refuse is refused there too."""
import copy
import json
import tempfile
import unittest
from contextlib import ExitStack
from pathlib import Path
from unittest import mock

from harness.checks import validate_a
from harness.model.blueprint import Node
from harness.phases import validate as validate_phase
from harness.store.ledger import Ledger
from harness.model import corpus, nodeid
from harness.model.reading import Reading
from harness.phases import candidate as cand
from scripts.tests.test_candidate import Base, Txn, files, node_rec, world

P1, P2, Q1, C1 = "TEST_VT_1_o1", "TEST_VT_1_o2", "TEST_VT_2", "TEST_VT_3"
LP, LQ, LC = "TEST-VT-1", "TEST-VT-2", "TEST-VT-3"


def comp(nid, *rules):
    return node_rec(nid, compositions=[{"span": "o1", "rule": r, "as": "condition", "map": {"v": "v"}} for r in rules])


class Targets(Base):

    def run_with(self):
        return world({}, {P1: comp(P1)})

    def ledger(self, run) -> Ledger:
        led = Ledger(run.ledger_file, [LP, LQ, LC], 2)
        led.mark_planned(LP, [P1, P2], 1)
        led.mark_planned(LQ, [Q1], 1); led.return_law(LQ, ["r"], 1)
        run.law_entries = led.entries
        run.deferred_nodes = [comp(P2), comp(Q1)]                  # P2 held in P's plan; Q1 held, its law returned
        return led

    def captured(self, run, plan_nodes):
        seen = {}

        def validate(nodes, laws, onto, reading, index, accepted, accepted_concepts, plan_concepts, known_nodes=None, **k):
            seen["known"] = sorted(n.id for n in known_nodes or [])
            seen["accepted"] = {i: bool(n.get("superseded")) for i, n in accepted.items()}
            return []
        with tempfile.TemporaryDirectory() as t, mock.patch.object(validate_a, "validate", validate), \
                mock.patch.object(validate_a, "validate_concepts", lambda *a, **k: []):
            (Path(t) / "blueprint.jsonl").write_text("".join(json.dumps(n) + "\n" for n in plan_nodes))
            (Path(t) / "aggregates.jsonl").write_text("")
            validate_phase.validate_a_for_run(run, Path(t), {}, None, [])
        return seen

    def test_other_planned_laws_active_plan_records_are_known(self):
        with self.run_with() as (run, _lib):
            self.ledger(run)
            seen = self.captured(run, [comp(C1, P2)])
        self.assertEqual(seen["known"], [P2])                   # P's held node; never Q's (its law is planned again)
        self.assertEqual(seen["accepted"], {P1: False})

    def test_a_published_node_left_out_of_its_laws_plan_is_superseded(self):
        with self.run_with() as (run, _lib):
            led = self.ledger(run)
            led.entries[LP].nodes = [P2]
            seen = self.captured(run, [comp(C1, P1)])
        self.assertEqual(seen["accepted"], {P1: True})

    def test_check_compositions_refuses_a_superseded_target(self):
        c = Node(comp(C1, P1))
        ok = validate_a.check_compositions(c, {P1: Node(comp(P1))})
        bad = validate_a.check_compositions(c, {P1: Node({**comp(P1), "superseded": True})})
        self.assertFalse([e for e in ok if "superseded" in e])
        self.assertTrue(any("superseded" in e for e in bad), bad)


R1, R2 = "TEST_VT_5", "TEST_VT_6"
LR = "TEST-VT-5"
REFERRING = "A driver shall proceed slowly, except as otherwise provided in [TEST-VT-6]."


def referring_record() -> dict:
    """A node whose reference span names another law of the corpus and is carried by a residue."""
    return {**node_rec(R1), "segmentation": [{"id": "o1", "role": "obligation", "text": "A driver shall proceed slowly,"},
                                             {"id": "r1", "role": "reference", "text": "except as otherwise provided in [TEST-VT-6]."}],
            "residues": [{"span": "r1", "why": "borrowed words"}], "applicability": "a", "obligation": "o",
            "scenarios": [{"name": "forbid", "expected": "violated", "narrative": "n"}]}


class RepairValidation(Base):
    """A node repair's record is validated by the iteration's validator (`validate_a_for_run`): the
    run's whole corpus, its definitions table and its other plans, so what the iteration would return
    the repair session is told of, and re-asked on, in its own session."""

    def repaired(self, run, rec: dict, **patches):
        from harness.model import corpus, ontology
        from harness.model.reading import Reading
        from harness.phases import plan as plan_phase
        with open(run.opts.laws, "a") as fh:
            fh.write(json.dumps({"id": LR, "title": LR, "text": REFERRING, "source": "test"}) + "\n")
        law = next(l for l in corpus.load_laws(run.opts.laws) if l.id == LR)
        last = run.dir / "last"; last.mkdir()
        run.iter.mkdir(parents=True, exist_ok=True)
        run.opts.dry_run = False

        def session_run(prompt, cwd=None, out_dir=None, label="session", **_k):
            (Path(cwd) / "record.jsonl").write_text(json.dumps({k: v for k, v in rec.items() if k not in ("node_id", "law_refs", "segmentation")}))
            (Path(out_dir) / f"{label}_result.json").write_text(json.dumps({"attempt": 1, "result": {}, "failure": None, "stopped": False}))
            return {}
        with ExitStack() as st:
            st.enter_context(mock.patch.object(plan_phase.session, "run", session_run))
            st.enter_context(mock.patch.object(plan_phase.render, "render", lambda *a, **k: "prompt"))
            st.enter_context(mock.patch.object(plan_phase, "definitions_for", lambda *a: []))
            st.enter_context(mock.patch.object(validate_a, "check_region_places", lambda *a: []))   # reads Core's built tables
            for name, value in patches.items():
                st.enter_context(mock.patch.object(validate_a, name, value))
            d = plan_phase.run_node_repair(run, Node(rec), ["r"], last, law, [], [], Reading(run.reading_file), ontology.load(run.opts.ontology))
        return d

    def test_a_residue_naming_a_corpus_law_is_reported_in_the_session(self):
        with world({}, {R2: node_rec(R2)}) as (run, _lib):
            d = self.repaired(run, referring_record())
            got, again = (d / "validation.txt").read_text(), (d / "prompt_again.md").exists()
        self.assertIn(f"{R1}: reference span r1 names ['TEST-VT-6'], law(s) of this corpus, and is carried by a residue", got)
        self.assertTrue(again)                                              # the session was asked again on it

    def test_the_repair_sees_the_corpus_and_the_definitions_table(self):
        from harness.model import definitions as definitions_mod
        seen = {}

        def validate(nodes, laws, *a, resolved_terms=None, known_nodes=None, **k):
            seen.update(laws=sorted(laws), terms=resolved_terms, known=sorted(n.id for n in known_nodes or []))
            return []
        table = {"laws": {LR: [{"term": "vehicle", "status": "resolved", "definition": "DEF-T"}]}}
        with world({}, {R2: node_rec(R2)}) as (run, _lib), mock.patch.object(definitions_mod, "load_table", lambda *_a, **_k: table):
            led = Ledger(run.ledger_file, [LR, "TEST-VT-6", LC], 2)
            led.mark_planned(LC, [C1], 1)
            run.law_entries = led.entries
            run.deferred_nodes = [comp(C1)]                                    # another law's held plan record
            self.repaired(run, referring_record(), validate=validate)
        self.assertEqual(seen["laws"], [LR, "TEST-VT-6"])
        self.assertEqual(seen["terms"], table["laws"])
        self.assertEqual(seen["known"], [C1])


A1, B1, B2, X1 = "TEST_VT_4", "TEST_VT_5_o1", "TEST_VT_5_o2", "TEST_VT_6"
LA, LB, LX = "TEST-VT-4", "TEST-VT-5", "TEST-VT-6"
AGG = "DEF-VT-1::vehicle"
READING = {"params": [], "aggregates": [{"id": AGG, "definition": "DEF-VT-1", "term": "vehicle"}]}


SCENARIOS = [{"name": k, "expected": v} for k, v in (("forbid", "violated"), ("permit", "compliant"), ("idle", "not_applicable"), ("blind", "unknown"))]
SCENARIOS[3]["masked"] = ["kin.speed"]
DUTY = "shall proceed slowly."


def rule(nid, subject="The driver", atoms=("ru.subject",), composes=None):
    """A whole record of the law "[In compliance with subsection 1 [<law of composes>],] <subject>
    shall proceed slowly.": its subject span carried by `atoms`, its duty by `kin.speed`, and the
    reference, when given, by a composition of the node `composes`."""
    seg = [{"id": "s1", "text": subject, "role": "subject"}, {"id": "o1", "text": DUTY, "role": "obligation"}]
    comps = []
    if composes:
        seg = [{"id": "r1", "text": reference(composes), "role": "reference"}] + seg
        comps = [{"span": "r1", "as": "compliance", "rule": composes, "map": {"v": "v"}}]
    return {"node_id": nid, "law_refs": [nodeid.law_of(nid)[0]], "segmentation": seg,
            "elements": [{"span": "s1", "atoms": list(atoms)}, {"span": "o1", "atoms": ["kin.speed"]}],
            "compositions": comps, "binders": [{"name": "v"}], "applicability": "a", "obligation": "o",
            "scenarios": copy.deepcopy(SCENARIOS)}


def reference(nid):
    return f"In compliance with subsection 1 [{nodeid.law_of(nid)[0]}],"


def post(run, recs):
    """The run's corpus: each record's law with the words the record segments."""
    Path(run.opts.laws).write_text("".join(json.dumps({"id": r["law_refs"][0], "title": "t", "source": "test",
                                                       "text": " ".join(x["text"] for x in r["segmentation"])}) + "\n" for r in recs))


class InATransaction(Base):
    """The transaction's validator is the loop's: the definitions table, the superseded marks and the
    other plans are read, each from the candidate's own view. The region-kind and mask-dependency tables
    are exported by Lean from a built library, which this small world lacks; no record here claims a
    region atom or masks an atom Core computes from others."""

    def setUp(self):
        super().setUp()
        for target, stand_in in (("region_argument_kinds", lambda onto: {}), ("mask_dependencies", lambda: {})):
            patch = mock.patch(f"harness.lean.surface.{target}", stand_in)
            patch.start()
            self.addCleanup(patch.stop)

    @staticmethod
    def admitted(run, *laws):
        """The run's reading admits the aggregate of "vehicle", and its definitions table resolves the
        term for each of `laws`."""
        table = {"precedence": {}, "laws": {law: [{"term": "vehicle", "status": "resolved", "definition": "DEF-VT-1"}] for law in laws}}
        (run.dir / "definition_resolution.json").write_text(json.dumps(table))

    @staticmethod
    def validated(results, ident):
        return next(r for r in results if r.check == "validate" and r.subject == ident)

    def verified(self, run, changes, plans=None):
        before = {"ledger": {k: (e.state, list(e.nodes)) for k, e in (run.law_entries or {}).items()}}
        with Txn(run, validator=cand.validate_records) as txn:
            txn.apply(changes, plans=plans)
            results = txn.verify()
        self.assertEqual({k: (e.state, list(e.nodes)) for k, e in (run.law_entries or {}).items()}, before["ledger"])  # production untouched
        return results

    def test_replacing_an_admitted_aggregate_by_a_class_atom_is_refused(self):
        kept, replaced = rule(A1, "A vehicle", [f"ru.aggregate={AGG}"]), rule(A1, "A vehicle", ["ru.motor_vehicle"])
        with world({}, {A1: kept}, reading=READING) as (run, _lib):
            post(run, [kept])
            self.admitted(run, LA)
            ok = self.validated(self.verified(run, [cand.Change("node", A1, kept, files("node", A1, "v2"))]), A1)
            bad = self.validated(self.verified(run, [cand.Change("node", A1, replaced, files("node", A1, "v2"))]), A1)
        self.assertEqual((ok.status, ok.details), ("pass", []))
        self.assertEqual(bad.status, "fail")
        self.assertTrue(len(bad.details) == 1 and f"the admitted aggregate `{AGG}`" in bad.details[0], bad.details)

    def superseding(self, run, plan_of_b):
        """The run's ledger: A planned on A1, B planned on `plan_of_b`."""
        led = Ledger(run.ledger_file, [LA, LB], 2)
        led.mark_planned(LA, [A1], 1)
        led.mark_planned(LB, plan_of_b, 1)
        run.law_entries = led.entries

    def test_composing_a_superseded_node_is_refused(self):
        b1, b2, a1 = rule(B1), rule(B2), rule(A1, composes=B1)
        with world({}, {A1: rule(A1), B1: b1}) as (run, _lib):
            post(run, [a1, b1])
            self.superseding(run, [B1])
            ok = self.validated(self.verified(run, [cand.Change("node", A1, a1, files("node", A1, "v2"))]), A1)
            self.superseding(run, [B2])                         # B's current plan no longer lists the published B1
            bad = self.validated(self.verified(run, [cand.Change("node", A1, a1, files("node", A1, "v2"))]), A1)
        self.assertEqual((ok.status, ok.details), ("pass", []))
        self.assertEqual(bad.status, "fail")
        self.assertEqual(bad.details, [f"{A1}: composes `{B1}`, which its law's current plan no longer lists (superseded): compose a node of that plan"])

    def test_superseded_is_judged_on_the_transactions_own_ledger(self):
        b1, b2, a1 = rule(B1), rule(B2), rule(A1, composes=B1)
        with world({}, {A1: rule(A1), B1: b1}) as (run, _lib):
            post(run, [a1, b1])
            self.superseding(run, [B1])                          # production's plan of B still lists B1
            # the transaction re-plans B on a new node, and composes the node its own plan of B drops
            r = self.validated(self.verified(run, [cand.Change("node", B2, b2, files("node", B2, "v1")),
                                                   cand.Change("node", A1, a1, files("node", A1, "v2"))], plans={LB: [B2]}), A1)
        self.assertTrue(any(f"composes `{B1}`" in d and "superseded" in d for d in r.details), r.details)

    def test_a_transaction_and_the_loop_give_the_same_reasons_for_the_same_record(self):
        rec = rule(X1, "A vehicle", ["ru.motor_vehicle"])
        with world({}, {A1: rule(A1)}, reading=READING) as (run, _lib):
            post(run, [rule(A1), rec])
            self.admitted(run, LX)
            laws = {l.id: l for l in corpus.load_laws(run.opts.laws)}
            with tempfile.TemporaryDirectory() as t:
                (Path(t) / "blueprint.jsonl").write_text(json.dumps(rec) + "\n")
                _n, _c, outcomes, _co = validate_phase.validate_a_for_run(run, Path(t), laws, Reading(run.reading_file),
                                                                          corpus.load_definitions(run.opts.laws))
            loop_reasons = next(o.reasons for o in outcomes if o.node.id == X1)
            txn_reasons = self.validated(self.verified(run, [cand.Change("node", X1, rec, files("node", X1, "v1"))]), X1).details
        self.assertTrue(any(f"the admitted aggregate `{AGG}`" in d for d in loop_reasons), loop_reasons)
        self.assertEqual(txn_reasons, loop_reasons)


if __name__ == "__main__":
    unittest.main()
