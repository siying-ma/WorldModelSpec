"""Parameters are tuned in training and frozen at delivery.

A label repair in training may change the value of any parameter of the reading under its name,
unit and convention; each change is recorded with its old value and origin, the entry stays marked
proposed until the operator reviews it, and the reviewed value it replaced stays the run's semantic
input. Every law whose rules read a changed parameter is checked again. A proposal that is not
applied is refused with its reason. The label evidence lists the parameters a law's rules read. A
delivered reading refuses every value change, and the doctor fails when a delivered value changed."""
import json
import tempfile
import unittest
from unittest import mock
from pathlib import Path

from harness.checks import validate_a
from harness.model import reading as reading_mod
from harness.model.blueprint import Node
from harness.model.reading import Reading
from harness.phases import candidate as cand
from harness.phases import label_check
from scripts.tests.test_candidate import NM, NN, NQ, Base, Txn, files, node_rec, standard, world

CONV = "the clearance kept to a halted vehicle ahead"


def prm(value=4, unit="m", convention=CONV, **kw) -> dict:
    return {"name": "p.gap", "value": value, "unit": unit, "convention": convention, "source": "s", **kw}


class ReadingTuning(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = Path(self.tmp.name) / "reading.json"
        self.path.write_text(json.dumps({"params": [prm()], "aggregates": []}))       # reviewed

    def tearDown(self):
        self.tmp.cleanup()

    def test_a_tune_changes_a_reviewed_value_and_records_it(self):
        added = Reading.add_proposals(self.path, [prm(value=6)], "r/iter-003 B_1", tune=True)
        e = Reading(self.path).params["p.gap"]
        self.assertEqual([a["value"] for a in added], [6])
        self.assertEqual((e["value"], e["proposed"]), (6, "r/iter-003 B_1"))
        self.assertEqual(e["history"], [{"from": 4, "to": 6, "unit": "m", "origin": "r/iter-003 B_1", "run": "r",
                                         "iteration": 3, "record": "B_1", "law": "B-1"}])
        self.assertEqual(e["reviewed"]["value"], 4)
        Reading.add_proposals(self.path, [prm(value=7)], "r/iter-004 C_1", tune=True)
        e = Reading(self.path).params["p.gap"]
        self.assertEqual([(h["from"], h["to"], h["law"]) for h in e["history"]], [(4, 6, "B-1"), (6, 7, "C-1")])
        self.assertEqual(e["reviewed"]["value"], 4)                       # the operator-reviewed value, not the last one

    def test_without_tune_a_reviewed_value_is_refused_with_its_reason(self):
        why = Reading.proposal_refusals(self.path, [prm(value=6)], "r/iter-003 B_1")
        self.assertEqual(len(why), 1)
        self.assertIn("reviewed", why[0])
        self.assertIn("only a label repair in training", why[0])
        before = self.path.read_bytes()
        self.assertEqual(Reading.add_proposals(self.path, [prm(value=6)], "r/iter-003 B_1"), [])
        self.assertEqual(self.path.read_bytes(), before)

    def test_a_change_of_unit_or_convention_is_refused_even_when_tuning(self):
        why = Reading.proposal_refusals(self.path, [prm(value=13, unit="ft")], "r/iter-003 B_1", tune=True)
        self.assertTrue(why and "change of unit is a change of meaning" in why[0], why)
        self.assertEqual(Reading.add_proposals(self.path, [prm(value=13, unit="ft")], "r/iter-003 B_1", tune=True), [])
        with self.assertRaises(ValueError):
            Reading.add_proposals(self.path, [prm(value=6, convention="time headway")], "r/iter-003 B_1", tune=True)

    def test_the_same_value_is_no_proposal_and_no_refusal(self):
        self.assertEqual(Reading.proposal_refusals(self.path, [prm()], "r/iter-003 B_1"), [])
        self.assertEqual(Reading.add_proposals(self.path, [prm()], "r/iter-003 B_1", tune=True), [])

    def test_a_tune_keeps_the_reviewed_values_and_fresh_init_restores_them(self):
        from harness import loop
        before = (loop.reviewed_reading(self.path), loop.reviewed_values(self.path))
        Reading.add_proposals(self.path, [prm(value=6)], "r/iter-003 B_1", tune=True)
        self.assertEqual((loop.reviewed_reading(self.path), loop.reviewed_values(self.path)), before)
        self.assertEqual(reading_mod.reviewed_form(Reading(self.path).params["p.gap"])["value"], 4)

    def test_a_stale_proposal_is_no_validator_error(self):
        Reading.add_proposals(self.path, [prm(value=6)], "r/iter-003 A_1", tune=True)
        stale = Node({"node_id": "B_1", "law_refs": ["B"], "params": ["p.gap"], "param_proposals": [prm(value=4)]})
        other = Node({"node_id": "B_2", "law_refs": ["B"], "params": ["p.gap"], "param_proposals": [prm(value=5)]})
        errs = lambda n: [e for e in validate_a.check_standards(n, Reading(self.path))[0] if "p.gap" in e]
        self.assertEqual(errs(stale), [])
        self.assertTrue(errs(other))                                          # a value it never held is still refused
        tuned = Node({"node_id": "A_1", "law_refs": ["A"], "params": ["p.gap"], "param_proposals": [prm(value=6)]})
        self.assertEqual(validate_a.proposal_conflicts_of([tuned, stale], Reading(self.path)), {})
        self.assertIn("B_2", validate_a.proposal_conflicts_of([tuned, other], Reading(self.path)))


class LoopEntry(unittest.TestCase):
    """The loop enters a node's proposals without tuning, and says why one is not entered."""

    def test_a_proposal_not_entered_is_reported(self):
        from types import SimpleNamespace
        from harness.loop import enter_proposed
        with tempfile.TemporaryDirectory() as t:
            run_file, base_file = Path(t) / "run.json", Path(t) / "base.json"
            for f in (run_file, base_file):
                f.write_text(json.dumps({"params": [prm()], "aggregates": []}))
            run, opts = SimpleNamespace(reading_file=run_file, iteration=2), SimpleNamespace(run_id="r", reading=base_file)
            n = Node({"node_id": "B_1", "law_refs": ["B-1"], "params": ["p.gap"], "param_proposals": [prm(value=6)]})
            why = enter_proposed(run, opts, n)
            self.assertEqual(len(why), 1)
            self.assertIn("reviewed by the operator", why[0])
            self.assertEqual(Reading(run_file).params["p.gap"]["value"], 4)
            self.assertEqual(enter_proposed(run, opts, n, carried=[prm(value=6)]), [])     # carried before: no new proposal


class Delivery(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = Path(self.tmp.name) / "reading.json"
        self.path.write_text(json.dumps({"params": [prm()], "aggregates": []}))

    def tearDown(self):
        self.tmp.cleanup()

    def test_delivery_refuses_unreviewed_values(self):
        self.path.write_text(json.dumps({"params": [prm(proposed="r/iter-001 A_1")], "aggregates": []}))
        with self.assertRaisesRegex(ValueError, "p.gap"):
            reading_mod.deliver(self.path, "2026-11-24")
        self.assertNotIn("frozen", json.loads(self.path.read_text()))

    def test_a_delivered_reading_refuses_every_value_change(self):
        reading_mod.deliver(self.path, "2026-11-24")
        self.assertTrue(Reading(self.path).frozen)
        why = Reading.proposal_refusals(self.path, [prm(value=6)], "r/iter-003 B_1", tune=True)
        self.assertTrue(why and "delivered" in why[0], why)
        self.assertEqual(Reading.add_proposals(self.path, [prm(value=6)], "r/iter-003 B_1", tune=True), [])
        self.assertEqual(reading_mod.frozen_changes(json.loads(self.path.read_text())), [])

    def test_the_doctor_fails_when_a_delivered_value_changed(self):
        from scripts.diagnostics.doctor import FAIL, OK, Doctor
        lib = Path(self.tmp.name) / "library"
        f = lib / "TrafficSpec" / "Readings" / "delivered.json"
        f.parent.mkdir(parents=True)
        f.write_text(self.path.read_text())
        reading_mod.deliver(f, "2026-11-24")
        doctor = Doctor(Path(self.tmp.name), lib)
        self.assertEqual(doctor.delivered_readings_unchanged().status, OK)
        d = json.loads(f.read_text())
        d["params"][0]["value"] = 5
        f.write_text(json.dumps(d))
        r = doctor.delivered_readings_unchanged()
        self.assertEqual(r.status, FAIL)
        self.assertIn("p.gap", r.detail + " ".join(r.sources if hasattr(r, "sources") else ()))


class CandidateTuning(Base):
    """A label repair's candidate tunes; other candidates refuse with the reason; readers are reached."""

    READING = {"params": [{"name": "p.cand_window", "value": 3, "unit": "s", "convention": "t", "source": "t"}], "aggregates": []}

    def world(self):
        concepts, nodes = standard()
        nodes[NM] = node_rec(NM, [], params=["p.cand_window"])
        nodes[NQ] = node_rec(NQ, [], compositions=[{"span": "o1", "rule": NM, "map": {}, "as": "exception"}])
        return concepts, nodes

    def change(self, value=5, unit="s", carried=None):
        rec = node_rec(NN, [], params=["p.cand_window"],
                       param_proposals=[{"name": "p.cand_window", "value": value, "unit": unit, "convention": "t", "source": "t"}])
        return cand.Change("node", NN, rec, files("node", NN, "v2"))

    def test_a_label_repair_candidate_tunes_and_reaches_every_reader(self):
        concepts, nodes = self.world()
        with world(concepts, nodes, reading=self.READING) as (run, _lib):
            with Txn(run) as txn:
                txn.tunable = True
                txn.apply([self.change()])
                e = txn.reading.params["p.cand_window"]
                self.assertEqual((e["value"], e["history"][0]["from"], e["history"][0]["law"]), (5, 3, "TEST-CAND-1"))
                self.assertEqual(Reading(txn.base_reading).params["p.cand_window"]["value"], 5)
                aff = txn.affected()
                self.assertTrue({NN, NM, NQ} <= set(aff.closure))          # the reader, and the rule that composes it
                self.assertEqual(set(aff.laws), {nodes[i]["law_refs"][0] for i in (NN, NM, NQ)})

    def test_a_tuned_value_in_a_draft_is_judged_with_the_reading_apply_leaves(self):
        concepts, nodes = self.world()
        # the region-kind export needs the built Core: an empty table stands in for it
        with world(concepts, nodes, reading=self.READING) as (run, _lib), \
                mock.patch("harness.lean.surface.region_argument_kinds", lambda onto: {}):
            with Txn(run, validator=cand.validate_records) as txn:
                txn.tunable = True
                rec = {**self.change().record, "applicability": "a", "obligation": "o",
                       "scenarios": [{"name": "forbid", "expected": "violated"}, {"name": "permit", "expected": "compliant"},
                                     {"name": "idle", "expected": "not_applicable"}, {"name": "blind", "expected": "unknown"}]}
                bare = cand.validate_records(txn, [Node(dict(rec))], [])
                draft = txn.validate_draft([Node(dict(rec))])
                self.assertEqual(txn.reading.params["p.cand_window"]["value"], 3)            # the draft entered nothing
                txn.apply([cand.Change("node", NN, rec, files("node", NN, "v2"))])
                applied = cand.validate_records(txn, [Node(dict(txn.view.accepted_nodes[NN]))], [])
        reasons = lambda results: [d for r in results if r.subject == NN for d in r.details]
        stale = "is already in the catalogue as 3 s; name it"
        self.assertTrue(any(stale in d for d in reasons(bare)), reasons(bare))         # judged on the reading before the tune
        self.assertEqual([(r.subject, r.status) for r in draft], [(r.subject, r.status) for r in applied])
        self.assertEqual([r.subject for r in draft], [NN])                               # the validator ran on the draft
        self.assertEqual(reasons(draft), reasons(applied))
        self.assertFalse(any(stale in d for d in reasons(draft)), reasons(draft))

    def test_another_candidate_refuses_the_value_change_with_its_reason(self):
        concepts, nodes = self.world()
        with world(concepts, nodes, reading=self.READING) as (run, _lib):
            with Txn(run) as txn:
                with self.assertRaisesRegex(cand.ChangeRefused, r"p\.cand_window.*only a label repair in training"):
                    txn.apply([self.change()])
                self.assertEqual(txn.reading.params["p.cand_window"]["value"], 3)

    def test_a_unit_change_and_two_values_are_refused(self):
        concepts, nodes = self.world()
        with world(concepts, nodes, reading=self.READING) as (run, _lib):
            with Txn(run) as txn:
                txn.tunable = True
                with self.assertRaisesRegex(cand.ChangeRefused, "change of unit"):
                    txn.apply([self.change(value=5000, unit="ms")])
                other = node_rec(NM, [], params=["p.cand_window"],
                                 param_proposals=[{"name": "p.cand_window", "value": 7, "unit": "s", "convention": "t", "source": "t"}])
                with self.assertRaisesRegex(cand.ChangeRefused, "two values"):
                    txn.apply([self.change(), cand.Change("node", NM, other, files("node", NM, "v2"))])

    def test_a_proposal_the_record_already_carried_is_not_applied_again(self):
        concepts, nodes = self.world()
        nodes[NM]["param_proposals"] = [{"name": "p.cand_window", "value": 3, "unit": "s", "convention": "t", "source": "t"}]
        with world(concepts, nodes, reading=self.READING) as (run, _lib):
            with Txn(run) as txn:
                txn.tunable = True
                txn.apply([self.change()])
                again = {**nodes[NM], "narrowings": [{"span": "o1", "why": "read as measured", "kind": "reading"}]}
                txn.apply([cand.Change("node", NM, again, files("node", NM, "v2"))])
                self.assertEqual(txn.reading.params["p.cand_window"]["value"], 5)

    def test_a_test_run_does_not_tune(self):
        concepts, nodes = self.world()
        with world(concepts, nodes, reading=self.READING) as (run, _lib):
            run.opts.mode = "test"
            with Txn(run) as txn:
                txn.tunable = True
                self.assertFalse(txn.tunes)


class Evidence(unittest.TestCase):
    def test_the_evidence_lists_the_parameters_the_rules_read(self):
        with tempfile.TemporaryDirectory() as t:
            f = Path(t) / "reading.json"
            f.write_text(json.dumps({"params": [prm(), {"name": "p.other", "value": 1, "unit": "s", "convention": "c", "source": "s",
                                                        "proposed": "r/iter-001 L_2"}], "aggregates": []}))
            nodes = {"L_1": {"node_id": "L_1", "law_refs": ["L"], "params": ["p.gap"],
                             "compositions": [{"span": "o1", "rule": "M_1", "map": {}, "as": "exception"}]},
                     "M_1": {"node_id": "M_1", "law_refs": ["M"], "params": ["p.other"]}}
            ps = label_check.law_parameters(nodes, ["L_1"], f)
            self.assertEqual([(p["name"], p["value"], p["state"], p["read_by"]) for p in ps["params"]],
                             [("p.gap", 4, "reviewed", ["L_1"]), ("p.other", 1, "proposed", ["M_1"])])
            chk = label_check.LawCheck("L", ["L_1"], "mismatch", parameters=ps)
            text = label_check.render_evidence(chk)
            self.assertIn("### Parameters the rules read", text)
            self.assertIn(f"`p.gap` = 4 m (reviewed; read by L_1): {CONV}", text)
            self.assertIn("one possible cause of a mismatch", text)
            self.assertIn("p.gap", json.dumps(chk.to_dict()))


if __name__ == "__main__":
    unittest.main()


class FreshStart(unittest.TestCase):
    """A fresh run formalizes anew: a parameter a run tuned is still proposed, so `init --fresh` archives
    it whole, with the reviewed value it replaced, and restores nothing."""

    def test_a_tuned_parameter_is_archived_whole(self):
        from unittest.mock import patch
        from harness import __main__ as cli
        from harness.store import paths
        with tempfile.TemporaryDirectory() as t:
            readings, results = Path(t) / "readings", Path(t) / "results"
            readings.mkdir()
            path = readings / "x.json"
            path.write_text(json.dumps({"params": [prm(), {**prm(), "name": "p.other"}], "aggregates": []}))
            Reading.add_proposals(path, [prm(value=6)], "r/iter-003 B_1", tune=True)
            with patch.object(paths, "READINGS", readings), patch.object(paths, "RESULTS", results):
                self.assertEqual(cli.archive_proposals("snap"), {"x.json": 1})
                kept = json.loads(path.read_text())["params"]
                archived = json.loads((results / cli.moved_name("snap") / "reading_proposals.json").read_text())["x.json"]
        self.assertEqual([p["name"] for p in kept], ["p.other"])
        self.assertEqual([(p["name"], p["value"], p["reviewed"]["value"]) for p in archived], [("p.gap", 6, 4)])
