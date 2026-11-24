"""Development regression tests for a call sent once (`session.call_once`, `session.recover_call`):
one reservation at the bound of its bytes, one send with no retry and no resend, the answer kept on
disk before its cost is counted, an answer from a model the allow-list does not name (or from none
reported) kept but stopped and left at its reservation, an answer not completed billed and marked,
and a call a stopped process left settled from its kept answer or held for the operator's
reconciliation. No network: the transport is a fake."""
import hashlib
import json
import os
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest import mock

from harness.agents import openai_runner, session
from harness.store import budget, jsonl, owner, paths
from harness.store.state import Options

REPO = Path(__file__).resolve().parents[2]
ONTO = REPO / "ontology" / "ATOMS_train.md"
PRICES = {"gpt-x": {"input_usd_per_million": 2.0, "cached_input_usd_per_million": 0.1, "output_usd_per_million": 10.0}}
CAP = 1000
SERVED = ("gpt-x", "gpt-x-2026-01-01")
USAGE = {"input_tokens": 100, "input_tokens_details": {"cached_tokens": 0}, "output_tokens": 50}
COST = (100 * 2.0 + 50 * 10.0) / 1e6


def result(text='{"ok": true}', model="gpt-x-2026-01-01", usage=USAGE, status="completed", incomplete=None):
    return {"type": "result", "subtype": "success", "is_error": False, "result": text, "num_turns": 1, "duration_ms": 1,
            "total_cost_usd": None, "usage": usage, "vendor": "openai", "model": model, "response_id": "resp_1",
            "status": status, "incomplete_details": incomplete}


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.d = Path(self.tmp.name)
        self.saved = (paths.RESULTS, openai_runner.run_openai, dict(budget._BUDGETS), owner._RECORD)
        paths.RESULTS = self.d
        (self.d / "t").mkdir()
        prices = self.d / "prices.json"
        prices.write_text(json.dumps(PRICES))
        self.opts = Options(run_id="t", laws=self.d / "l", ontology=ONTO, reading=self.d / "r", model="opus", session_retries=3,
                            retry_wait=0, model_prices=prices, openai_budget_usd=5.0)
        budget._BUDGETS.clear()
        owner.STOP.clear()
        owner._RECORD = {"nonce": "gen-1"}
        self.sends = 0
        self.call_dir = self.d / "t" / "review" / "law" / "op-1"

    def tearDown(self):
        paths.RESULTS, openai_runner.run_openai, b, owner._RECORD = self.saved
        budget._BUDGETS.clear(); budget._BUDGETS.update(b)
        self.tmp.cleanup()

    def transport(self, answer):
        """The fake transport: `answer` is (code, result, timed_out), or an exception it raises."""
        def fake(prompt, *, model, stream_path, effort, timeout_seconds, max_output_tokens):
            self.sends += 1
            stream_path.parent.mkdir(parents=True, exist_ok=True)
            stream_path.write_text(json.dumps({"type": "error", "error": "refused"}) + "\n" if not isinstance(answer, tuple)
                                   or answer[1] is None else "")
            if isinstance(answer, BaseException):
                raise answer
            return answer
        openai_runner.run_openai = fake

    def send(self, prompt="the law and its rules", call_dir=None, **kw):
        return session.call_once(prompt, call_dir or self.call_dir, self.opts, model="gpt-x", effort="high",
                                 max_output_tokens=CAP, label="/review/s_law:op-1", served_models=kw.pop("served", SERVED), **kw)

    def rows(self):
        return jsonl.read_strict(self.d / "t" / "usage.jsonl")

    def states(self):
        return [r["state"] for r in self.rows()]

    def bound(self, prompt="the law and its rules"):
        return budget.for_run(self.opts, self.d / "t").bound("gpt-x", len(prompt.encode("utf-8")), CAP)

    def restart(self):
        """A new process: the run's budget is read again from its usage file."""
        budget._BUDGETS.clear()

    def spent(self):
        return budget.Budget(self.d / "t" / "usage.jsonl", 5.0, PRICES).spent


class Answered(Base):
    def test_an_answer_is_kept_then_settled_at_its_cost(self):
        self.transport((0, result(), False))
        out = self.send()
        self.assertEqual((out.state, out.invalid, out.served_model, out.text, out.status),
                         ("answered", None, "gpt-x-2026-01-01", '{"ok": true}', "completed"))
        self.assertAlmostEqual(out.cost_usd, COST)
        self.assertEqual(self.sends, 1)
        self.assertEqual(self.states(), ["pending", "settled"])
        self.assertEqual(self.rows()[0]["request"], out.usage_request)
        self.assertAlmostEqual(self.rows()[0]["reserved_usd"], self.bound())
        kept = self.call_dir / "response.json"
        self.assertEqual(out.response_path, kept)
        self.assertEqual(out.response_sha, hashlib.sha256(kept.read_bytes()).hexdigest())
        rec = json.loads(kept.read_text())
        self.assertEqual((rec["text"], rec["text_sha256"], rec["served_model"], rec["status"], rec["usage"], rec["request"]),
                         ('{"ok": true}', hashlib.sha256(b'{"ok": true}').hexdigest(), "gpt-x-2026-01-01", "completed", USAGE,
                          out.usage_request))
        intent = json.loads((self.call_dir / "call.json").read_text())
        self.assertEqual((intent["request"], intent["served_models"]), (out.usage_request, sorted(SERVED)))
        self.assertAlmostEqual(self.spent(), COST)

    def test_a_directory_that_holds_a_call_is_never_sent_again(self):
        self.transport((0, result(), False))
        self.send()
        before = self.rows()
        with self.assertRaises(session.CallRefused):
            self.send()
        self.assertEqual((self.sends, self.rows()), (1, before))

    def test_a_failed_send_is_never_retried(self):
        self.transport((openai_runner.LOST, None, True))
        out = self.send()
        self.assertEqual((out.state, self.sends), ("unknown", 1))      # session_retries=3 is not used: one send only

    def test_an_answer_not_completed_or_cut_off_is_billed_and_marked(self):
        for status, incomplete in (("incomplete", {"reason": "max_output_tokens"}), ("failed", None), (None, None),
                                   ("completed", {"reason": "max_output_tokens"})):
            with self.subTest(status=status, incomplete=incomplete):
                d = self.d / "t" / f"op-{status}-{bool(incomplete)}"
                self.transport((0, result(status=status, incomplete=incomplete), False))
                out = self.send(call_dir=d)
                self.assertEqual((out.state, out.status), ("answered", status))
                self.assertTrue(out.invalid)
                self.assertAlmostEqual(out.cost_usd, COST)
                self.assertEqual(self.rows()[-1]["state"], "settled")

    def test_an_answer_whose_usage_cannot_be_priced_is_counted_at_its_reservation(self):
        self.transport((0, result(usage={"input_tokens": 100, "output_tokens": None}), False))
        out = self.send()
        self.assertEqual((out.state, out.cost_usd), ("answered", None))
        self.assertEqual(self.states(), ["pending", "unknown"])
        self.assertAlmostEqual(self.spent(), self.bound())

    def test_a_cost_above_the_reservation_stops_the_run(self):
        self.transport((0, result(usage={"input_tokens": 10, "output_tokens": 10 * CAP}), False))
        out = self.send()
        self.assertEqual(out.state, "answered")
        stops = budget.open_stops(self.rows())
        self.assertEqual([(x["reason"], x["request"]) for x in stops], [("bound_violated", out.usage_request)])
        with self.assertRaises(budget.RunStopped):
            self.send(call_dir=self.d / "t" / "op-2")
        self.assertEqual(self.sends, 1)


class WrongModel(Base):
    def assert_stopped(self, out, served):
        self.assertEqual((out.state, out.cost_usd, out.served_model), ("wrong_model", None, served))
        self.assertEqual(out.text, '{"ok": true}')                        # kept, never used
        self.assertEqual(self.states(), ["pending", "unknown", "stop"])
        self.assertAlmostEqual(self.spent(), self.bound())                # at its reservation
        stop = self.rows()[-1]
        self.assertEqual((stop["reason"], stop["request"], stop["law"]), ("wrong_model", out.usage_request, "law"))
        self.assertEqual(stop["response_sha"], hashlib.sha256((self.d / "t" / stop["response"]).read_bytes()).hexdigest())
        with self.assertRaises(budget.RunStopped):                        # every send of the run stops
            budget.for_run(self.opts, self.d / "t").reserve_session("opus", 1.0, "iter-001/plan/batch:L1")

    def test_a_model_the_allow_list_does_not_name_stops_the_run(self):
        self.transport((0, result(model="gpt-y"), False))
        self.assert_stopped(self.send(stop_fields={"law": "law"}), "gpt-y")

    def test_the_allow_list_is_exact(self):
        self.transport((0, result(model="gpt-x-2026-02-02"), False))
        self.assert_stopped(self.send(stop_fields={"law": "law"}), "gpt-x-2026-02-02")

    def test_a_response_that_reports_no_model_is_never_taken_as_the_requested_one(self):
        self.transport((0, result(model=None), False))
        self.assert_stopped(self.send(stop_fields={"law": "law"}), None)

    def test_the_runner_never_fills_in_a_missing_model(self):
        """`run_openai` passes on the model a response reports, None when it reports none."""
        resp = types.SimpleNamespace(output_text='{"a": 1}', usage=None, id="resp_1", status="completed", incomplete_details=None,
                                     model_dump=lambda: {"id": "resp_1"})

        class Client:
            def __init__(self, **kw):
                self.responses = types.SimpleNamespace(create=lambda **k: resp)

        class APIError(Exception):
            pass
        fake = types.SimpleNamespace(OpenAI=Client, APIError=APIError, APITimeoutError=type("APITimeoutError", (APIError,), {}),
                                     RateLimitError=type("RateLimitError", (APIError,), {}))
        openai_runner.run_openai = self.saved[1]
        with mock.patch.dict(sys.modules, {"openai": fake}), mock.patch.dict(os.environ, {"OPENAI_API_KEY": "test"}):
            code, res, _t = openai_runner.run_openai("p", model="gpt-x", stream_path=self.d / "s.jsonl", effort="high",
                                                     timeout_seconds=1, max_output_tokens=10)
            self.assertEqual((code, res["model"]), (0, None))
            out = self.send(stop_fields={"law": "law"})
        self.assertEqual(out.state, "wrong_model")


class NotSent(Base):
    def test_a_call_refused_before_execution_costs_nothing(self):
        for code, rejected in ((1, False), (openai_runner.BAD_REQUEST, True)):
            with self.subTest(code=code):
                self.transport((code, None, False))
                out = self.send(call_dir=self.d / "t" / f"op-{code}")
                self.assertEqual((out.state, out.cost_usd, out.rejected, out.response_path), ("not_executed", 0.0, rejected, None))
                self.assertEqual(self.rows()[-1]["state"], "settled")
        self.assertAlmostEqual(self.spent(), 0.0)

    def test_an_exhausted_quota_pauses_and_costs_nothing(self):
        self.transport(budget.BudgetPaused("quota"))
        with self.assertRaises(budget.BudgetPaused):
            self.send()
        self.restart()
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "not_executed")
        self.assertAlmostEqual(self.spent(), 0.0)

    def test_a_stop_before_the_transport_starts_sends_nothing(self):
        self.transport((0, result(), False))
        real = budget.Budget.start

        def stopped_meanwhile(b, token, row):
            budget.write_stop(b.file, "wrong_channel", "another session")
            return real(b, token, row)
        with mock.patch.object(budget.Budget, "start", stopped_meanwhile):
            with self.assertRaises(budget.RunStopped):
                self.send()
        self.assertEqual(self.sends, 0)
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "not_executed")

    def test_no_allow_list_no_call(self):
        self.transport((0, result(), False))
        for served in ((), None, ("",)):
            with self.subTest(served=served), self.assertRaises(session.CallRefused):
                self.send(served=served)
        self.assertEqual((self.sends, self.rows()), (0, []))

    def test_a_call_that_does_not_fit_is_not_sent(self):
        self.opts.openai_budget_usd = 0.001
        self.transport((0, result(), False))
        with self.assertRaises(budget.BudgetPaused):
            self.send()
        self.assertEqual((self.sends, self.rows()), (0, []))
        self.assertFalse((self.call_dir / "call.json").exists())


class Recovery(Base):
    def crash_after_the_answer_is_kept(self, answer):
        """The process ends after `response.json` is written and before the settlement."""
        self.transport(answer)
        with mock.patch.object(session, "_settle_answer", side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                self.send(stop_fields={"law": "law"})
        self.assertEqual(self.states(), ["pending"])
        self.restart()

    def test_a_kept_answer_is_settled_from_its_usage_and_adopted(self):
        self.crash_after_the_answer_is_kept((0, result(), False))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.text, out.status), ("answered", '{"ok": true}', "completed"))
        self.assertAlmostEqual(out.cost_usd, COST)
        self.assertEqual(self.states(), ["pending", "settled"])
        self.assertTrue(self.rows()[-1]["recovered"])
        again = session.recover_call(self.call_dir, self.opts)          # recovering again changes nothing
        self.assertEqual((again.state, again.cost_usd, again.response_sha), (out.state, out.cost_usd, out.response_sha))
        self.assertEqual(self.states(), ["pending", "settled"])
        self.assertEqual(self.sends, 1)

    def test_a_kept_answer_of_another_model_is_stopped_once(self):
        self.crash_after_the_answer_is_kept((0, result(model="gpt-y"), False))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.cost_usd), ("wrong_model", None))
        session.recover_call(self.call_dir, self.opts)
        self.assertEqual(self.states(), ["pending", "stop"])
        self.assertAlmostEqual(self.spent(), self.bound())

    def test_a_damaged_answer_is_never_adopted(self):
        self.crash_after_the_answer_is_kept((0, result(), False))
        kept = self.call_dir / "response.json"
        rec = json.loads(kept.read_text()); rec["text"] = '{"ok": false}'
        kept.write_text(json.dumps(rec))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.text, out.cost_usd), ("unknown", None, None))
        kept.write_text("{not json")
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "unknown")
        self.assertEqual(self.states(), ["pending"])

    def test_a_call_without_a_kept_answer_is_held_then_reconciled(self):
        b = budget.Budget(self.d / "t" / "usage.jsonl", 5.0, PRICES)          # a process that ended during the call
        token = b.reserve_bound("gpt-x", 100, CAP, "/review/s_law:op-1")
        jsonl.write_atomic(self.call_dir / "call.json", json.dumps({"request": token, "label": "/review/s_law:op-1", "model": "gpt-x",
                                                                   "served_models": list(SERVED), "reserved_usd": b.reserved[token][1]}))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.cost_usd, out.usage_request), ("unknown", None, token))
        led = budget.for_run(self.opts, self.d / "t")
        led.settle(token, budget.usage_row("/review/s_law:op-1", "openai", "gpt-x", None, {}, 0.01),
                   reconciled={"executed": True, "by": "operator"})
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual(out.state, "unknown")
        self.assertAlmostEqual(out.cost_usd, 0.01)
        self.assertAlmostEqual(self.spent(), 0.01)

    def test_a_lost_answer_is_held_at_its_reservation(self):
        self.transport((openai_runner.LOST, None, False))
        out = self.send()
        self.assertEqual((out.state, out.cost_usd), ("unknown", None))
        self.assertEqual(self.states(), ["pending", "unknown"])
        self.restart()
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "unknown")
        self.assertAlmostEqual(self.spent(), self.bound())

    def test_a_process_stopped_during_the_call_leaves_it_unknown(self):
        self.transport(KeyboardInterrupt())
        with self.assertRaises(KeyboardInterrupt):
            self.send()
        self.assertEqual(self.states(), ["pending", "unknown"])
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "unknown")

    def test_a_directory_without_a_call_has_nothing_to_recover(self):
        self.assertIsNone(session.recover_call(self.d / "t" / "nothing", self.opts))


if __name__ == "__main__":
    unittest.main()
