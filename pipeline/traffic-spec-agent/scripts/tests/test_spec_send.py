"""Development regression tests for a call sent once (`session.call_once`, `session.recover_call`):
no input token counted with the provider, one reservation at the byte bound of the request body, one
send with no retry and no resend of exactly the bytes reserved for, the answer kept on disk before its
cost is counted and priced in the tier its input falls in, an
answer whose charge cannot be priced (another service tier, none, no usage) settled at its
reservation with a stop, an answer from a model the allow-list does not name (or from none reported)
kept but stopped and left at its reservation, an answer not completed billed and marked, the HTTP
status, request id and body as far as it was read kept on either branch, a call a stopped
process left settled from its kept answer or held for the operator's reconciliation, and the exact
request body kept compressed before anything is sent, never written again and never sent again on a
resume, its loss or change an integrity stop. No network:
the transport is a fake, and the HTTP opener refuses."""
import gzip
import hashlib
import http.client
import json
import os
import tempfile
import unittest
import urllib.error
from email.message import Message
from pathlib import Path
from unittest import mock

from harness.agents import openai_runner, session
from harness.store import budget, jsonl, owner, paths
from harness.store.state import Options

REPO = Path(__file__).resolve().parents[2]
ONTO = REPO / "ontology" / "ATOMS_train.md"
PRICES = {"gpt-x": {"input_usd_per_million": 2.0, "cached_input_usd_per_million": 0.1, "output_usd_per_million": 10.0,
                   "long_context": {"threshold_input_tokens": 272000, "input_usd_per_million": 4.0,
                                    "cached_input_usd_per_million": 0.2, "output_usd_per_million": 15.0}}}
CAP = 1000
SERVED = ("gpt-x", "gpt-x-2026-01-01")
USAGE = {"input_tokens": 100, "input_tokens_details": {"cached_tokens": 0}, "output_tokens": 50}
COST = (100 * 2.0 + 50 * 10.0) / 1e6
PROMPT = "the law and its rules"


def result(text='{"ok": true}', model="gpt-x-2026-01-01", usage=USAGE, status="completed", incomplete=None, tier="default"):
    return {"type": "result", "subtype": "success", "is_error": False, "result": text, "num_turns": 1, "duration_ms": 1,
            "total_cost_usd": None, "usage": usage, "vendor": "openai", "model": model, "response_id": "resp_1",
            "status": status, "incomplete_details": incomplete, "service_tier": tier, "http_status": 200, "x_request_id": "req_1"}


class Reply:
    """A fake HTTP response: its status and `x-request-id` header, and a body that is read whole, or
    cut off after `cut` bytes (`IncompleteRead`). `on_read` runs before the body is read."""

    def __init__(self, status, body: bytes, cut: int | None = None, rid="req_1", on_read=None):
        self.status, self.code, self.body, self.cut, self.on_read = status, status, body, cut, on_read
        self.headers = Message()
        if rid:
            self.headers["x-request-id"] = rid

    def read(self):
        if self.on_read:
            self.on_read()
        if self.cut is not None:
            raise http.client.IncompleteRead(self.body[:self.cut], len(self.body) - self.cut)
        return self.body

    def close(self):
        pass


def http_error(status, body: bytes, cut: int | None = None, on_read=None):
    reply = Reply(status, body, cut, on_read=on_read)
    return urllib.error.HTTPError("https://api.invalid/v1/responses", status, "error", reply.headers, reply)


def no_network(req, timeout):
    raise AssertionError(f"a test reached the network: {getattr(req, 'full_url', req)}")


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.d = Path(self.tmp.name)
        self.saved = (paths.RESULTS, openai_runner.send_call, openai_runner._urlopen, dict(budget._BUDGETS), owner._RECORD)
        openai_runner._urlopen = no_network
        paths.RESULTS = self.d
        (self.d / "t").mkdir()
        prices = self.d / "prices.json"
        prices.write_text(json.dumps(PRICES))
        self.opts = Options(run_id="t", laws=self.d / "l", ontology=ONTO, reading=self.d / "r", model="opus", session_retries=3,
                            retry_wait=0, model_prices=prices, openai_budget_usd=5.0)
        budget._BUDGETS.clear()
        owner.STOP.clear()
        owner._RECORD = {"nonce": "gen-1"}
        self.sends, self.sent = 0, []
        self.call_dir = self.d / "t" / "review" / "law" / "op-1"

    def tearDown(self):
        paths.RESULTS, openai_runner.send_call, openai_runner._urlopen, b, owner._RECORD = self.saved
        budget._BUDGETS.clear(); budget._BUDGETS.update(b)
        self.tmp.cleanup()

    def transport(self, answer):
        """The fake transport: `answer` is (code, result, timed_out), or an exception it raises."""
        def fake(data, *, stream_path, timeout_seconds):
            self.sends += 1
            self.sent.append(data)
            stream_path.parent.mkdir(parents=True, exist_ok=True)
            stream_path.write_text(json.dumps({"type": "error", "error": "refused"}) + "\n" if not isinstance(answer, tuple)
                                   or answer[1] is None else "")
            if isinstance(answer, BaseException):
                raise answer
            return answer
        openai_runner.send_call = fake

    def send(self, prompt=PROMPT, call_dir=None, **kw):
        return session.call_once(prompt, call_dir or self.call_dir, self.opts, model="gpt-x", effort="high",
                                 max_output_tokens=CAP, label="/review/spec_law:op-1", served_models=kw.pop("served", SERVED), **kw)

    def rows(self):
        return jsonl.read_strict(self.d / "t" / "usage.jsonl")

    def states(self):
        return [r["state"] for r in self.rows()]

    def bound(self, prompt=PROMPT):
        """The reservation of a call of `prompt`: the byte bound of its request body."""
        body = openai_runner.body_bytes(openai_runner.call_body(prompt, model="gpt-x", effort="high", max_output_tokens=CAP))
        return budget.for_run(self.opts, self.d / "t").body_bound("gpt-x", len(body), CAP)

    def restart(self):
        """A new process: the run's budget is read again from its usage file."""
        budget._BUDGETS.clear()

    def spent(self):
        return budget.Budget(self.d / "t" / "usage.jsonl", 5.0, PRICES).spent

    def assert_conservative(self, out, why):
        """Settled at its reservation, the charge unknown, never zero; an `unpriced` stop of every send."""
        self.assertEqual((out.state, out.cost_usd, out.cost_source), ("answered", None, "reservation"))
        self.assertIn(why, out.detail)
        self.assertEqual(self.states(), ["pending", "settled", "stop"])
        settled, stop = self.rows()[1], self.rows()[2]
        self.assertAlmostEqual(settled["cost_usd"], self.bound())
        self.assertEqual((settled["cost_source"], settled["actual_charge"]), ("reservation", "unknown"))
        self.assertEqual((stop["reason"], stop["request"], stop["law"]), ("unpriced", out.usage_request, "law"))
        self.assertAlmostEqual(self.spent(), self.bound())
        summary = budget.spend_summary(self.rows())
        self.assertAlmostEqual(summary["conservative"]["openai"], self.bound())
        self.assertEqual(summary["verified"]["openai"], 0.0)
        with self.assertRaises(budget.RunStopped):                        # every send of the run stops
            self.send(call_dir=self.d / "t" / "op-next")
        self.assertEqual(self.sends, 1)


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

    def test_an_answer_whose_usage_cannot_be_priced_is_settled_at_its_reservation_and_stops(self):
        self.transport((0, result(usage={"input_tokens": 100, "output_tokens": None}), False))
        out = self.send(stop_fields={"law": "law"})
        self.assert_conservative(out, "cannot be priced")

    def test_a_cost_above_the_reservation_stops_the_run(self):
        self.transport((0, result(usage={"input_tokens": 10, "output_tokens": 10 * CAP}), False))
        out = self.send()
        self.assertEqual(out.state, "answered")
        stops = budget.open_stops(self.rows())
        self.assertEqual([(x["reason"], x["request"]) for x in stops], [("bound_violated", out.usage_request)])
        with self.assertRaises(budget.RunStopped):
            self.send(call_dir=self.d / "t" / "op-2")
        self.assertEqual(self.sends, 1)


class Reserved(Base):
    """No input token is counted with the provider: the call is reserved at the byte bound of the body
    it sends (each byte, plus the framing tokens, as an input token at the dearest tier, and the output
    cap at that tier's output price), bound to the body's digest."""

    def test_the_reservation_is_the_byte_bound_of_the_bytes_sent(self):
        self.transport((0, result(), False))
        out = self.send()
        self.assertEqual(self.sends, 1)
        sent = json.loads(self.sent[0])
        self.assertEqual((sent["service_tier"], sent["max_output_tokens"], sent["store"], sent["input"]), ("default", CAP, False, PROMPT))
        intent, pending = json.loads((self.call_dir / "call.json").read_text()), self.rows()[0]
        for rec in (intent, pending):
            self.assertEqual(rec["create_sha256"], hashlib.sha256(self.sent[0]).hexdigest())
            self.assertFalse({"count_sha256", "input_tokens_counted"} & set(rec))
        want = ((len(self.sent[0]) + budget.FRAMING_TOKENS) * 4.0 + CAP * 15.0) / 1e6     # the long tier, no cache discount
        self.assertAlmostEqual(pending["reserved_usd"], want)
        self.assertAlmostEqual(intent["reserved_usd"], want)
        self.assertEqual((intent["service_tier"], intent["request_bytes"]), ("default", len(self.sent[0])))
        self.assertEqual(sorted(x.name for x in self.call_dir.iterdir()), ["call.json", "request.json.gz", "response.json", "stream.jsonl"])
        self.assertEqual((out.cost_source, out.tier), ("provider_usage", "short"))
        self.assertNotIn("count_deviation", self.rows()[-1])

    def test_no_count_request_reaches_the_api(self):
        """Through the real transport, the one request that leaves the process is the send to `/responses`."""
        asked = []

        def opener(req, timeout):
            asked.append(req.full_url)
            return Reply(200, json.dumps({"id": "resp_1", "model": "gpt-x", "status": "completed", "service_tier": "default",
                                          "usage": USAGE, "output": [{"type": "message", "content": [
                                              {"type": "output_text", "text": "{}"}]}]}).encode())
        openai_runner.send_call = self.saved[1]
        openai_runner._urlopen = opener
        with mock.patch.dict(os.environ, {"OPENAI_API_KEY": "test", "OPENAI_BASE_URL": "https://gateway.invalid/v1"}):
            out = self.send()
        self.assertEqual((out.state, out.text), ("answered", "{}"))
        self.assertEqual(asked, ["https://gateway.invalid/v1/responses"])

    def test_a_digest_that_no_longer_matches_its_intent_is_never_sent(self):
        self.transport((0, result(), False))
        real = budget.Budget.start

        def changed_meanwhile(b, token, row):
            f = self.call_dir / "call.json"
            rec = json.loads(f.read_text()); rec["create_sha256"] = "0" * 64
            f.write_text(json.dumps(rec))
            return real(b, token, row)
        with mock.patch.object(budget.Budget, "start", changed_meanwhile):
            out = self.send()
        self.assertEqual((out.state, out.cost_usd, self.sends), ("not_executed", 0.0, 0))
        self.assertIn("nothing was sent", out.detail)
        self.assertEqual(self.states(), ["pending", "settled"])
        self.assertIn("not its intent", self.rows()[1]["not_started"])
        self.assertAlmostEqual(self.spent(), 0.0)
        self.assertEqual(session.recover_call(self.call_dir, self.opts).state, "not_executed")

    def test_a_stop_or_a_missing_price_reserves_and_sends_nothing(self):
        self.transport((0, result(), False))
        budget.write_stop(self.d / "t" / "usage.jsonl", "wrong_channel", "another session")
        with self.assertRaises(budget.RunStopped):
            self.send()
        self.assertEqual((self.sends, self.states()), (0, ["stop"]))
        self.assertFalse(self.call_dir.exists())
        with self.assertRaises(budget.BudgetPaused):
            session.call_once("p", self.d / "t" / "op-z", self.opts, model="gpt-z", effort="high", max_output_tokens=CAP, label="l",
                              served_models=SERVED)
        self.assertEqual((self.sends, self.states()), (0, ["stop"]))

    def test_the_tier_is_chosen_by_the_reported_input_and_prices_the_whole_request(self):
        self.opts = Options(**{**self.opts.__dict__, "openai_budget_usd": 50.0})
        budget._BUDGETS.clear()
        for i, (inp, cached, tier, cost) in enumerate(((272000, 0, "short", (272000 * 2.0 + 50 * 10.0) / 1e6),
                                                        (272001, 0, "long", (272001 * 4.0 + 50 * 15.0) / 1e6),
                                                        (272001, 100000, "long", (172001 * 4.0 + 100000 * 0.2 + 50 * 15.0) / 1e6))):
            with self.subTest(inp=inp, cached=cached):
                usage = {"input_tokens": inp, "input_tokens_details": {"cached_tokens": cached}, "output_tokens": 50}
                self.transport((0, result(usage=usage), False))
                out = self.send(prompt="x" * 272001, call_dir=self.d / "t" / f"op-t{i}")
                self.assertEqual((out.state, out.tier, out.cost_source), ("answered", tier, "provider_usage"))
                self.assertAlmostEqual(out.cost_usd, cost)
                self.assertEqual((self.rows()[-1]["tier"], self.rows()[-1]["state"]), (tier, "settled"))
        self.assertEqual(budget.open_stops(self.rows()), [])


class Unpriced(Base):
    """An answer whose charge the table cannot give is settled at its reservation, never at zero, and stops every send."""

    def test_another_service_tier_or_none_is_settled_at_the_reservation(self):
        for tier in ("flex", "priority", None):
            with self.subTest(tier=tier):
                self.restart()
                (self.d / "t" / "usage.jsonl").unlink(missing_ok=True)
                self.sends = 0
                self.transport((0, result(tier=tier), False))
                out = self.send(call_dir=self.d / "t" / f"op-{tier}", stop_fields={"law": "law"})
                self.assert_conservative(out, "service tier")

    def test_missing_usage_is_never_zero(self):
        for usage in ({}, None):
            with self.subTest(usage=usage):
                self.restart()
                (self.d / "t" / "usage.jsonl").unlink(missing_ok=True)
                self.sends = 0
                self.transport((0, result(usage=usage), False))
                out = self.send(call_dir=self.d / "t" / f"op-{usage}", stop_fields={"law": "law"})
                self.assert_conservative(out, "no usage")

    def test_a_model_the_table_lost_since_the_reservation_is_settled_at_it(self):
        self.transport((0, result(), False))
        with mock.patch.object(session, "_settle_answer", side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                self.send(stop_fields={"law": "law"})
        self.restart()
        (self.d / "prices.json").write_text(json.dumps({"gpt-other": PRICES["gpt-x"]}))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.cost_source), ("answered", "reservation"))
        self.assertIn("no price", out.detail)
        self.assertEqual([r["state"] for r in self.rows()], ["pending", "settled", "stop"])
        self.assertGreater(self.rows()[1]["cost_usd"], 0)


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
        """`send_call` passes on the model a response reports, None when it reports none."""
        openai_runner.send_call = self.saved[1]
        body = json.dumps({"id": "resp_1", "status": "completed", "service_tier": "default", "usage": USAGE,
                           "output": [{"type": "message", "content": [{"type": "output_text", "text": '{"a": 1}'}]}]}).encode()
        with mock.patch.object(openai_runner, "_urlopen", lambda req, timeout: Reply(200, body)), \
                mock.patch.dict(os.environ, {"OPENAI_API_KEY": "test"}):
            code, res, _t = openai_runner.send_call(b"{}", stream_path=self.d / "s.jsonl", timeout_seconds=1)
            self.assertEqual((code, res["model"], res["result"]), (0, None, '{"a": 1}'))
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


class Evidence(Base):
    """The HTTP status and the request id are written before the body is read, and the body as far as
    it was read, on the success and on the error branch alike; nothing reaches the network."""

    def setUp(self):
        super().setUp()
        openai_runner.send_call = self.saved[1]
        self.env = mock.patch.dict(os.environ, {"OPENAI_API_KEY": "test"})
        self.env.start()
        self.addCleanup(self.env.stop)
        self.stream = self.call_dir / "stream.jsonl"

    def lines(self):
        return [json.loads(x) for x in self.stream.read_text().splitlines()]

    def opener(self, reply):
        def fake(req, timeout):
            self.sends += 1
            self.assertTrue(req.full_url.endswith("/responses"))
            if isinstance(reply, BaseException):
                raise reply
            return reply
        openai_runner._urlopen = fake

    def seen_before_read(self, status):
        """Run before the body is read: the status and the request id are on disk already."""
        def check():
            http_ = [x for x in self.lines() if x["type"] == "http"]
            self.assertEqual([(x["status"], x["x_request_id"]) for x in http_], [(status, "req_1")])
            self.assertFalse([x for x in self.lines() if x["type"] == "body"])
        return check

    def test_a_body_cut_off_after_a_success_status_keeps_its_evidence_and_its_reservation(self):
        body = json.dumps({"id": "resp_1", "status": "completed", "output": []}).encode()
        self.opener(Reply(200, body, cut=9, on_read=self.seen_before_read(200)))
        out = self.send()
        self.assertEqual((out.state, out.cost_usd, self.sends), ("unknown", None, 1))
        lines = self.lines()
        self.assertEqual([x["type"] for x in lines], ["request", "http", "body", "error"])
        self.assertEqual((lines[1]["branch"], lines[1]["status"], lines[1]["x_request_id"]), ("success", 200, "req_1"))
        self.assertEqual((lines[2]["complete"], lines[2]["body"], lines[2]["bytes"]), (False, body[:9].decode(), 9))
        self.assertIn("IncompleteRead", lines[2]["cut"])
        self.assertEqual(self.states(), ["pending", "unknown"])
        self.assertAlmostEqual(self.spent(), self.bound())
        self.assertEqual(lines[0]["sha256"], json.loads((self.call_dir / "call.json").read_text())["create_sha256"])

    def test_a_body_cut_off_on_the_error_branch_keeps_its_evidence(self):
        body = b'{"error": {"message": "server error", "type": "server_error"}}'
        self.opener(http_error(500, body, cut=12, on_read=self.seen_before_read(500)))
        out = self.send()
        self.assertEqual(out.state, "unknown")                          # a 5xx may have run
        lines = self.lines()
        self.assertEqual([x["type"] for x in lines], ["request", "http", "body", "error"])
        self.assertEqual((lines[1]["branch"], lines[1]["status"], lines[1]["x_request_id"]), ("error", 500, "req_1"))
        self.assertEqual((lines[2]["complete"], lines[2]["body"]), (False, body[:12].decode()))
        self.assertIn("HTTP 500", out.detail)
        self.assertAlmostEqual(self.spent(), self.bound())

    def test_an_error_status_read_whole_is_classified_by_its_status(self):
        for status, state in ((400, "not_executed"), (429, "not_executed"), (503, "unknown")):
            with self.subTest(status=status):
                self.opener(http_error(status, b'{"error": {"message": "no"}}', on_read=self.seen_before_read(status)))
                self.stream = self.d / "t" / f"op-{status}" / "stream.jsonl"
                out = self.send(call_dir=self.d / "t" / f"op-{status}")
                self.assertEqual(out.state, state)
                self.assertEqual(out.rejected, status == 400)
                self.assertEqual([x["type"] for x in self.lines()], ["request", "http", "body", "error"])

    def test_an_overloaded_server_did_not_execute_the_call(self):
        """A 503 whose error code says the API is overloaded is a call not executed: settled at zero, its
        reservation released, never rejected; a 503 without that code, or one whose body was cut off before
        its code could be read, stays unknown."""
        overloaded = json.dumps({"error": {"code": openai_runner.OVERLOADED, "message": "Our servers are currently overloaded.",
                                           "param": None, "type": "service_unavailable_error"}}).encode()
        for name, reply, state in (("overloaded", http_error(503, overloaded), "not_executed"),
                                   ("other", http_error(503, b'{"error": {"code": "upstream_error", "message": "no"}}'), "unknown"),
                                   ("cut", http_error(503, overloaded, cut=20), "unknown"),
                                   ("not-503", http_error(500, overloaded), "unknown")):
            with self.subTest(name):
                self.restart()
                (self.d / "t" / "usage.jsonl").unlink(missing_ok=True)
                self.opener(reply)
                d = self.d / "t" / f"op-{name}"
                self.stream = d / "stream.jsonl"
                out = self.send(call_dir=d)
                self.assertEqual((out.state, out.rejected), (state, False))
                self.assertIn("HTTP 50", out.detail)
                if state == "not_executed":
                    self.assertEqual((out.cost_usd, self.states()), (0.0, ["pending", "settled"]))
                    self.assertAlmostEqual(self.spent(), 0.0)
                else:
                    self.assertEqual(self.states(), ["pending", "unknown"])
                    self.assertAlmostEqual(self.spent(), self.bound())

    def test_an_exhausted_quota_pauses_with_its_evidence(self):
        self.opener(http_error(429, b'{"error": {"code": "insufficient_quota"}}'))
        with self.assertRaises(budget.BudgetPaused):
            self.send()
        self.assertEqual([x["type"] for x in self.lines()], ["request", "http", "body", "error"])
        self.assertAlmostEqual(self.spent(), 0.0)

    def test_an_answer_read_whole_is_kept_with_its_status_request_id_and_tier(self):
        body = json.dumps({"id": "resp_1", "status": "completed", "model": "gpt-x-2026-01-01", "service_tier": "default", "usage": USAGE,
                           "output": [{"type": "reasoning", "summary": []},
                                      {"type": "message", "content": [{"type": "output_text", "text": '{"ok": '},
                                                                      {"type": "output_text", "text": 'true}'}]}]}).encode()
        self.opener(Reply(200, body, on_read=self.seen_before_read(200)))
        out = self.send()
        self.assertEqual((out.state, out.text, out.tier), ("answered", '{"ok": true}', "short"))
        self.assertAlmostEqual(out.cost_usd, COST)
        kept = json.loads((self.call_dir / "response.json").read_text())
        self.assertEqual((kept["http_status"], kept["x_request_id"], kept["service_tier"]), (200, "req_1", "default"))
        self.assertEqual(self.lines()[2]["body"], body.decode())
        self.assertEqual(self.lines()[2]["complete"], True)

    def test_a_connection_refused_costs_nothing_and_a_timeout_is_lost(self):
        for i, (exc, state) in enumerate(((urllib.error.URLError(ConnectionRefusedError(111, "Connection refused")), "not_executed"),
                                          (urllib.error.URLError(TimeoutError("timed out")), "unknown"),
                                          (TimeoutError("timed out"), "unknown"))):
            with self.subTest(exc=exc):
                self.opener(exc)
                self.stream = self.d / "t" / f"op-n{i}" / "stream.jsonl"
                out = self.send(call_dir=self.d / "t" / f"op-n{i}")
                self.assertEqual(out.state, state)
                self.assertEqual([x["type"] for x in self.lines()], ["request", "error"])

    def test_the_kept_request_is_the_body_sent_without_its_headers(self):
        seen = []

        def fake(req, timeout):
            seen.append((req.data, dict(req.header_items())))
            raise urllib.error.URLError(TimeoutError("timed out"))
        openai_runner._urlopen = fake
        with mock.patch.dict(os.environ, {"OPENAI_API_KEY": "sk-secret-key-123", "OPENAI_ORG_ID": "org-secret-456"}):
            out = self.send()
        self.assertEqual(out.state, "unknown")
        (data, headers), = seen
        self.assertIn("Bearer sk-secret-key-123", headers.values())
        kept = (self.call_dir / session.REQUEST_FILE).read_bytes()
        self.assertEqual(gzip.decompress(kept), data)
        for secret in (b"sk-secret-key-123", b"org-secret-456", b"Bearer", b"Authorization"):
            self.assertNotIn(secret, gzip.decompress(kept))
            self.assertNotIn(secret, kept)


class Body(unittest.TestCase):
    def test_the_body_is_canonical_and_names_the_model_less_its_prefix(self):
        body = openai_runner.call_body("p", model="openai:gpt-x", effort="xhigh", max_output_tokens=64000)
        self.assertEqual(body, {"model": "gpt-x", "input": "p", "store": False, "text": {"format": {"type": "json_object"}},
                                "service_tier": "default", "reasoning": {"effort": "high"}, "max_output_tokens": 64000})
        self.assertEqual(openai_runner.body_bytes(body), openai_runner.body_bytes(dict(reversed(list(body.items())))))
        self.assertFalse(hasattr(openai_runner, "count_input_tokens"))


class Gateway(Base):
    """S sends to the run's reviewer model: a gateway's model written `openai:<name>` is sent as `<name>`
    and priced under it; an answer may report that name or `gpt-6.1-sol`, compared exactly, and any
    other name stops the run's sends with a `wrong_model` stop naming it."""

    GW = "openai:openai/openai/gpt-6.1-sol"

    def setUp(self):
        super().setUp()
        table = json.loads((REPO / "config" / "model_prices.json").read_text())
        (self.d / "prices.json").write_text(json.dumps({k: v for k, v in table.items() if not k.startswith("_")}))
        self.opts = Options(**{**self.opts.__dict__, "reviewer_model": self.GW, "openai_budget_usd": 50.0})
        budget._BUDGETS.clear()

    def spec_send(self, call_dir=None):
        from types import SimpleNamespace
        from harness.phases import review_spec
        reviewer = review_spec.Spec(self.opts.reviewer_model)
        return reviewer.send(SimpleNamespace(opts=self.opts), SimpleNamespace(prompt=PROMPT), call_dir or self.call_dir,
                             "/review/spec_law:op-1", stop_fields={"law": "law"})

    def test_the_gateway_name_is_what_s_sends_and_prices(self):
        self.transport((0, result(model="openai/openai/gpt-6.1-sol"), False))
        out = self.spec_send()
        self.assertEqual((out.state, out.served_model), ("answered", "openai/openai/gpt-6.1-sol"))
        sent = json.loads(self.sent[0])
        self.assertEqual((sent["model"], sent["max_output_tokens"], sent["reasoning"]), ("openai/openai/gpt-6.1-sol", 64000, {"effort": "high"}))
        intent = json.loads((self.call_dir / "call.json").read_text())
        self.assertEqual((intent["model"], intent["served_models"]), ("openai/openai/gpt-6.1-sol", ["gpt-6.1-sol", "openai/openai/gpt-6.1-sol"]))
        want = ((len(self.sent[0]) + budget.FRAMING_TOKENS) * 4.0 + 64000 * 15.0) / 1e6
        self.assertAlmostEqual(self.rows()[0]["reserved_usd"], want)
        self.assertEqual(self.rows()[0]["model"], "openai/openai/gpt-6.1-sol")

    def test_the_base_name_is_accepted_and_any_other_stops_naming_it(self):
        self.transport((0, result(model="gpt-6.1-sol"), False))
        self.assertEqual(self.spec_send(self.d / "t" / "op-base").state, "answered")
        self.transport((0, result(model="gpt-6.1-sol-2026-11-01"), False))
        out = self.spec_send(self.d / "t" / "op-dated")
        self.assertEqual(out.state, "wrong_model")
        stop, = budget.open_stops(self.rows())
        self.assertEqual((stop["reason"], stop["served_model"], stop["law"]), ("wrong_model", "gpt-6.1-sol-2026-11-01", "law"))
        self.assertIn("gpt-6.1-sol-2026-11-01", stop["why"])
        with self.assertRaises(budget.RunStopped):
            self.spec_send(self.d / "t" / "op-next")


class Archive(Base):
    """The request body is kept, compressed, before anything of it leaves the process; it is the bytes
    sent, bound to the intent's `create_sha256`; a resume never writes it again and never sends again;
    a kept body that is not the request's is an integrity stop."""

    def kept(self, d=None):
        return (d or self.call_dir) / session.REQUEST_FILE

    def test_the_body_is_kept_before_the_reservation_and_the_send_and_survives_a_failed_send(self):
        seen = {}
        reserving = budget.Budget.reserve_body

        def reserve(b, *a, **k):
            seen["at_reserve"] = gzip.decompress(self.kept().read_bytes())
            return reserving(b, *a, **k)

        def send(data, *, stream_path, timeout_seconds):
            self.sends += 1
            seen["at_send"] = gzip.decompress(self.kept().read_bytes())
            seen["sent"] = data
            raise ConnectionResetError("the connection dropped after the request was written")
        openai_runner.send_call = send
        with mock.patch.object(budget.Budget, "reserve_body", reserve), self.assertRaises(ConnectionResetError):
            self.send()
        intent = json.loads((self.call_dir / "call.json").read_text())
        body = gzip.decompress(self.kept().read_bytes())
        self.assertEqual(seen["at_reserve"], body)
        self.assertEqual(seen["at_send"], body)
        self.assertEqual(seen["sent"], body)                                         # the bytes sent are the kept bytes
        self.assertEqual(hashlib.sha256(body).hexdigest(), intent["create_sha256"])
        self.assertEqual(json.loads(body)["input"], "the law and its rules")
        self.assertEqual((self.sends, self.states()), (1, ["pending", "unknown"]))

    def test_the_kept_body_is_compressed_and_its_digest_is_the_intents(self):
        self.transport((0, result(), False))
        out = self.send(prompt="x" * 200000)
        self.assertEqual(out.state, "answered")
        raw = self.kept().read_bytes()
        body = gzip.decompress(raw)
        self.assertEqual(hashlib.sha256(body).hexdigest(), json.loads((self.call_dir / "call.json").read_text())["create_sha256"])
        self.assertEqual(body, self.sent[0])
        self.assertLess(len(raw), len(body) // 10)
        self.assertEqual(raw, gzip.compress(body, mtime=0))                          # the same body gives the same file

    def test_a_resume_after_the_call_neither_rewrites_the_body_nor_sends_again(self):
        self.transport((0, result(), False))
        self.send()
        before = (self.kept().read_bytes(), self.kept().stat().st_mtime_ns, self.kept().stat().st_ino)
        self.restart()
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual(out.state, "answered")
        with self.assertRaises(session.CallRefused):
            self.send()
        self.assertEqual((self.kept().read_bytes(), self.kept().stat().st_mtime_ns, self.kept().stat().st_ino), before)
        self.assertEqual(self.sends, 1)

    def test_a_resume_after_a_stop_during_the_reservation_reuses_the_kept_body(self):
        def interrupted(b, *a, **k):
            raise KeyboardInterrupt()
        with mock.patch.object(budget.Budget, "reserve_body", interrupted), self.assertRaises(KeyboardInterrupt):
            self.send()
        self.assertFalse((self.call_dir / "call.json").exists())
        before = (self.kept().read_bytes(), self.kept().stat().st_mtime_ns, self.kept().stat().st_ino)
        self.restart()
        self.transport((0, result(), False))
        out = self.send()
        self.assertEqual((out.state, self.sends), ("answered", 1))
        self.assertEqual((self.kept().read_bytes(), self.kept().stat().st_mtime_ns, self.kept().stat().st_ino), before)
        self.assertEqual(gzip.decompress(before[0]), self.sent[0])

    def test_a_kept_body_that_is_not_the_request_stops_and_is_never_overwritten(self):
        self.transport((0, result(), False))
        self.call_dir.mkdir(parents=True)
        for content in (gzip.compress(b'{"input": "another request"}', mtime=0), b"not gzip", gzip.compress(b"{}")[:10]):
            with self.subTest(content=content[:12]):
                self.kept().write_bytes(content)
                with self.assertRaises(jsonl.DataIntegrityError):
                    self.send()
                self.assertEqual(self.kept().read_bytes(), content)
                self.assertEqual((self.sends, self.rows()), (0, []))
                self.assertFalse((self.call_dir / "call.json").exists())

    def test_a_kept_body_lost_or_changed_before_the_send_stops_with_nothing_sent(self):
        self.transport((0, result(), False))
        real = budget.Budget.start
        for i, damage in enumerate((lambda f: f.unlink(), lambda f: f.write_bytes(gzip.compress(b'{"input": "other"}')),
                                    lambda f: f.write_bytes(b"garbage"))):
            with self.subTest(i=i):
                d = self.d / "t" / f"op-damaged-{i}"

                def damaged_meanwhile(b, token, row):
                    damage(self.kept(d))
                    return real(b, token, row)
                with mock.patch.object(budget.Budget, "start", damaged_meanwhile), self.assertRaises(jsonl.DataIntegrityError):
                    self.send(call_dir=d)
                self.assertEqual(self.sends, 0)
                self.assertEqual(self.rows()[-1]["state"], "settled")
                self.assertIn("kept request body", self.rows()[-1]["not_started"])
                self.assertEqual(session.recover_call(d, self.opts).state, "not_executed")
        self.assertAlmostEqual(self.spent(), 0.0)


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
        token = b.reserve_bound("gpt-x", 100, CAP, "/review/spec_law:op-1")
        jsonl.write_atomic(self.call_dir / "call.json", json.dumps({"request": token, "label": "/review/spec_law:op-1", "model": "gpt-x",
                                                                   "served_models": list(SERVED), "reserved_usd": b.reserved[token][1]}))
        out = session.recover_call(self.call_dir, self.opts)
        self.assertEqual((out.state, out.cost_usd, out.usage_request), ("unknown", None, token))
        led = budget.for_run(self.opts, self.d / "t")
        led.settle(token, budget.usage_row("/review/spec_law:op-1", "openai", "gpt-x", None, {}, 0.01),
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
