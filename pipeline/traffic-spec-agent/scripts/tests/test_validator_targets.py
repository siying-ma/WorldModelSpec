"""What a plan may compose, as the validator sees it in the run (`validate_a_for_run`): the other
planned laws' active plan records (held, or under a node repair) are known targets, so a law may be
planned on a node not yet published and coded once it is; a published node its law's current plan no
longer lists is superseded, and `check_compositions` refuses it as it refuses a fenced one."""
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
from scripts.tests.test_candidate import Base, node_rec, world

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


if __name__ == "__main__":
    unittest.main()
