"""The rule review's commands held to their contracts, without a model: `review_decide reconcile`
names one operation slot of the law, binds its record, settles that slot only and commits it;
`review_decide rereview` records the operator's request for a fresh review with who and why and commits
it; the decisions not implemented are refused; the summary counts the review's standing apart; a test
stand-in `s-test` is registered beside the production reviewer and refuses nothing."""
import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.__main__ import Cli
from harness.phases import behaviour_review as br
from harness.store import jsonl
from scripts.tests import test_behaviour_review_stage as stage
from scripts.tests.fake_reviewer import CLEAR

L = stage.L


class Reconcile(unittest.TestCase):
    """`review_decide <run> <law> reconcile --record <file>` settles one slot whose outcome is unknown."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

    def record(self, run, of, slot, **over) -> str:
        f = Path(self.tmp.name) / f"rec-{len(list(Path(self.tmp.name).iterdir()))}.json"
        f.write_text(json.dumps({"run_id": run.opts.run_id, "law": of, "decision": "reconcile", "op": slot, "executed": False,
                                 "reason": "the provider shows no request", **over}))
        return str(f)

    def cli(self, *args, world=None, **kw) -> tuple[int, str]:
        """The command, on the run of `world` (`(run, ledger)`) as `Run.load` would give it from its
        committed snapshot; the test world keeps no `options.json`, so the stored-run refusal is stood in for."""
        out = io.StringIO()
        with contextlib.ExitStack() as s:
            s.enter_context(contextlib.redirect_stdout(out))
            s.enter_context(mock.patch("harness.store.owner.acquire_for_command", lambda name: None))
            if world is not None:
                s.enter_context(mock.patch("harness.__main__._refuse_stored_run", lambda run_id, what: None))
                s.enter_context(mock.patch("harness.store.state.Run.load", lambda run_id: stage.reload(*world)))
            code = Cli().review_decide(*args, **kw)
        return code, out.getvalue()

    def test_the_command_settles_the_slot_and_commits_it(self):
        with stage.rworld(kind="labels") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown", CLEAR)
            self.assertEqual(stage.review(run, ledger, L[1], persist), "unavailable")
            op = run.review_states[L[1]]["s_op"]
            rid = run.opts.run_id
            for over, why in (({"op": "stage:R1:other|x|s0"}, "names no operation"), ({"law": L[2]}, f"not `{L[2]}`"),
                              ({"executed": "no"}, "`executed`"), ({"reason": ""}, "`reason`"),
                              ({"cost_usd": 0.1}, "not recorded as executed")):
                with self.subTest(refused=why):
                    code, text = self.cli(rid, over.get("law", L[1]), "reconcile", world=(run, ledger),
                                          record=self.record(run, L[1], op, **over))
                    self.assertEqual(code, 1)
                    self.assertIn(why, text)
            d = run.dir / br.read_ops(run)[op]["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text("{}")
            code, text = self.cli(rid, L[1], "reconcile", world=(run, ledger), record=self.record(run, L[1], op))
            self.assertEqual((code, "cannot be recorded as not executed" in text), (1, True))
            (d / "response.json").unlink()
            code, text = self.cli(rid, L[1], "reconcile", world=(run, ledger), record=self.record(run, L[1], op))
            self.assertEqual(code, 0, text)
            self.assertIn("not_executed", text)
            fresh = stage.reload(run, ledger)
            self.assertEqual(br.read_ops(fresh)[op]["state"], "not_executed")
            self.assertEqual(jsonl.read_json(run.state_file, {})["review_states"][L[1]]["infra_failures"], 2)   # committed
            self.assertEqual(stage.review(fresh, ledger, L[1], stage.persist_of(fresh, ledger)), "s_clear")

    def test_an_executed_call_with_its_answer_is_kept_for_its_initiator(self):
        with stage.rworld(kind="labels") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown")
            stage.review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["s_op"]
            d = run.dir / br.read_ops(run)[op]["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text(json.dumps(CLEAR, sort_keys=True))
            code, text = self.cli(run.opts.run_id, L[1], "reconcile", world=(run, ledger),
                                  record=self.record(run, L[1], op, executed=True, cost_usd=0.25))
            self.assertEqual(code, 0, text)
            self.assertIn("answered", text)
            fresh = stage.reload(run, ledger)
            self.assertEqual(stage.review(fresh, ledger, L[1], stage.persist_of(fresh, ledger)), "s_clear")
            self.assertEqual(len(fake.sends), 1)

    def test_the_cost_fields_are_validated_and_the_record_reaches_the_settlement(self):
        with stage.rworld(kind="labels") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown")
            stage.review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["s_op"]
            o = br.read_ops(run)[op]
            jsonl.append_atomic(br.usage_file(run), {"request": "q1", "state": "pending", "label": o["label"], "vendor": "openai",
                                                     "model": "gpt-6.1-sol", "reserved_usd": 0.2})
            rid = run.opts.run_id
            for over, why in (({"executed": True, "cost_source": "estimate"}, "`cost_source`"),
                              ({"executed": True, "cost_source": "reservation", "basis": "guess"}, "`basis`"),
                              ({"executed": True, "cost_usd": 0.1, "actual_charge": "?"}, "`actual_charge`"),
                              ({"cost_source": "reservation"}, "not recorded as executed")):
                with self.subTest(refused=why):
                    code, text = self.cli(rid, L[1], "reconcile", world=(run, ledger), record=self.record(run, L[1], op, **over))
                    self.assertEqual(code, 1)
                    self.assertIn(why, text)
            self.assertEqual(br.read_ops(run)[op]["state"], "unknown")
            conservative = {"executed": True, "cost_source": "reservation", "basis": "operator_conservative", "actual_charge": "unknown"}
            f = self.record(run, L[1], op, **conservative)
            code, text = self.cli(rid, L[1], "reconcile", world=(run, ledger), record=f)
            self.assertEqual(code, 0, text)
            settled = [r for r in jsonl.read_strict(br.usage_file(run)) if r.get("state") == "settled"]
            self.assertEqual([(r["request"], r["cost_usd"], r["reconciled"]) for r in settled], [("q1", 0.2, json.loads(Path(f).read_text()))])

    def test_rereview_is_recorded_with_who_and_why_and_committed(self):
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            stage.script(fake, L[1], CLEAR)
            stage.review(run, ledger, L[1], persist)
            rid = run.opts.run_id
            f = Path(self.tmp.name) / "rereview.json"
            f.write_text(json.dumps({"run_id": rid, "law": L[1], "decision": "rereview", "by": "operator", "reason": "look again"}))
            code, text = self.cli(rid, L[1], "rereview", world=(run, ledger))
            self.assertEqual(code, 1)
            self.assertIn("names a law and a record", text)
            code, text = self.cli(rid, L[2], "rereview", world=(run, ledger), record=str(f))
            self.assertEqual(code, 1)
            self.assertIn("refused, nothing written", text)
            code, text = self.cli(rid, L[1], "rereview", world=(run, ledger), record=str(f))
            self.assertEqual(code, 0, text)
            self.assertIn("its next review sends a fresh call", text)
            req = jsonl.read_json(run.state_file, {})["review_states"][L[1]]["rereview"]      # committed
            self.assertEqual((req["by"], req["reason"]), ("operator", "look again"))
            code, text = self.cli(rid, L[1], "rereview", world=(run, ledger), record=str(f))
            self.assertEqual(code, 0, text)
            self.assertIn("already recorded", text)

    def test_the_decisions_not_implemented_are_refused(self):
        for decision in ("finding", "redraft", "limits", ""):
            with self.subTest(decision=decision):
                code, text = self.cli("r", "L-1", decision, record="f")
                self.assertEqual(code, 1)
                self.assertIn("unknown or unimplemented decision", text)


class Registry(unittest.TestCase):

    def test_s_and_its_stand_in_are_registered(self):
        self.assertIn("s", br.IMPLEMENTATIONS)
        self.assertTrue(br.is_test_only("s-test"))
        self.assertFalse(br.is_test_only("s"))
        self.assertNotEqual(br.implementation_digest("s"), br.implementation_digest("s-test"))
        self.assertIsNone(br.entry_refusal(br.config_of({}), "s-test"))
        self.assertEqual(br.config_defects(br.fix_reviewer(br.config_of({}), "s-test")), [])

    def test_the_stand_in_reviews_a_law_with_no_call(self):
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            stage.stage(run, "review")
            run_cfg = br.fix_reviewer(br.config_of({}), "s-test")
            with mock.patch.object(br, "config", lambda r: run_cfg):
                reviewer = br.IMPLEMENTATIONS["s-test"]()
                self.assertEqual(br.review_law(run, ledger, L[1], reviewer, persist, []), "s_clear")
                self.assertEqual(br.own_status(run, ledger, L[1])["row"]["credential"], "test")


if __name__ == "__main__":
    unittest.main()
