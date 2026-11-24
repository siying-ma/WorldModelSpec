"""Development regression tests for the second vendor's budget and strict, crash-safe audit files."""
import json
import tempfile
import threading
import unittest
from pathlib import Path

from harness.store import budget, jsonl
from harness.store.budget import FRAMING_TOKENS, Budget, BudgetPaused, ReconcileRefused, usage_row

PRICES = {"gpt-x": {"input_usd_per_million": 1.0, "cached_input_usd_per_million": 0.1, "output_usd_per_million": 10.0}}


class Reservation(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.f = Path(self.tmp.name) / "usage.jsonl"

    def tearDown(self):
        self.tmp.cleanup()

    def test_a_call_that_does_not_fit_is_refused(self):
        b = Budget(self.f, 1.0, PRICES)                  # bound of one call: (3000 bytes + framing) × $1/M + 64k output × $10/M ≈ $0.645
        b.reserve("gpt-x", 3000, 64000)
        with self.assertRaises(BudgetPaused):
            b.reserve("gpt-x", 3000, 64000)

    def test_settling_releases_the_reservation_and_records_the_cost(self):
        b = Budget(self.f, 1.0, PRICES)
        t = b.reserve("gpt-x", 3000, 64000)
        usage = {"input_tokens": 1000, "input_tokens_details": {"cached_tokens": 0}, "output_tokens": 1000}
        b.settle(t, usage_row("r", "openai", "gpt-x", "high", usage, b.cost("gpt-x", usage)))
        self.assertAlmostEqual(b.spent, 0.011)
        b.reserve("gpt-x", 3000, 64000)                  # fits again
        self.assertEqual([r["state"] for r in jsonl.read_strict(self.f)], ["pending", "settled", "pending"])

    def test_spending_survives_a_restart(self):
        b = Budget(self.f, 1.0, PRICES)
        b.settle(None, usage_row("r", "openai", "gpt-x", "high", {}, 0.5))
        self.assertAlmostEqual(Budget(self.f, 1.0, PRICES).spent, 0.5)

    def test_an_unsettled_request_counts_at_its_reservation(self):
        b = Budget(self.f, 10.0, PRICES)
        b.reserve("gpt-x", 3000, 64000)                  # the process ends during the call
        again = Budget(self.f, 10.0, PRICES)
        self.assertAlmostEqual(again.spent, b.bound("gpt-x", 3000, 64000))
        self.assertEqual(len(again.unresolved), 1)

    def test_a_failed_settlement_write_counts_nothing(self):
        b = Budget(self.f, 10.0, PRICES)
        t = b.reserve("gpt-x", 3000, 64000)
        saved = jsonl.append_atomic
        jsonl.append_atomic = lambda *a: (_ for _ in ()).throw(OSError("disk full"))
        try:
            with self.assertRaises(OSError):
                b.settle(t, usage_row("r", "openai", "gpt-x", "high", {}, 0.5))
        finally:
            jsonl.append_atomic = saved
        self.assertEqual(b.spent, 0)                     # and the pending row still counts it on recovery
        self.assertAlmostEqual(Budget(self.f, 10.0, PRICES).spent, b.bound("gpt-x", 3000, 64000))

    def test_workers_cannot_all_cross_the_remainder(self):
        b = Budget(self.f, 2.0, PRICES)                  # three worst cases fit, the fourth does not
        got, refused = [], []

        def worker():
            try:
                got.append(b.reserve("gpt-x", 3000, 64000))
            except BudgetPaused:
                refused.append(1)
        ts = [threading.Thread(target=worker) for _ in range(8)]
        for t in ts:
            t.start()
        for t in ts:
            t.join()
        self.assertEqual((len(got), len(refused)), (3, 5))

    def test_no_price_no_call(self):
        with self.assertRaises(BudgetPaused):
            Budget(self.f, None, {}).reserve("gpt-x", 10, 10)

    def test_claude_costs_count_under_claude_not_against_the_openai_limit(self):
        b = Budget(self.f, 0.0, PRICES)
        b.settle(None, usage_row("s", "anthropic", "claude", "high", {"input_tokens": 5}, 3.0))
        self.assertEqual((b.by_vendor["openai"], b.by_vendor["anthropic"]), (0.0, 3.0))


class Bound(unittest.TestCase):
    """An OpenAI call is reserved at a bound of its bytes, never at an estimate of its characters."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.f = Path(self.tmp.name) / "usage.jsonl"

    def tearDown(self):
        self.tmp.cleanup()

    def test_the_bound_is_bytes_and_framing_at_the_higher_input_price_plus_the_output_cap(self):
        b = Budget(self.f, None, PRICES)
        self.assertAlmostEqual(b.bound("gpt-x", 1000, 500), ((1000 + FRAMING_TOKENS) * 1.0 + 500 * 10.0) / 1e6)
        dear = {"gpt-y": {"input_usd_per_million": 1.0, "cached_input_usd_per_million": 3.0, "output_usd_per_million": 10.0}}
        self.assertAlmostEqual(Budget(self.f, None, dear).bound("gpt-y", 1000, 0), (1000 + FRAMING_TOKENS) * 3.0 / 1e6)

    def test_the_reservation_is_the_bound(self):
        b = Budget(self.f, None, PRICES)
        t = b.reserve_bound("gpt-x", 4000, 100, "r")
        self.assertAlmostEqual(b.reserved[t][1], b.bound("gpt-x", 4000, 100))
        self.assertAlmostEqual(jsonl.read_strict(self.f)[0]["reserved_usd"], b.bound("gpt-x", 4000, 100))
        self.assertIs(Budget.reserve, Budget.reserve_bound)                 # one reservation rule, under both names
        self.assertFalse(hasattr(budget, "CHARS_PER_TOKEN"))

    def test_the_bound_holds_for_the_tokens_of_any_text(self):
        """A byte-level tokenizer gives a text at most one token per byte: a non-ASCII text's bytes,
        not its characters, bound it."""
        b = Budget(self.f, None, PRICES)
        text = "Fußgänger — 行人" * 50
        self.assertGreater(b.bound("gpt-x", len(text.encode("utf-8")), 0), b.bound("gpt-x", len(text), 0))


class Cost(unittest.TestCase):
    """An answer's usage is priced only when its counts are whole: otherwise its cost is unknown, never zero."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.b = Budget(Path(self.tmp.name) / "usage.jsonl", None, PRICES)

    def tearDown(self):
        self.tmp.cleanup()

    def test_whole_counts_are_priced(self):
        self.assertAlmostEqual(self.b.cost("gpt-x", {"input_tokens": 1000, "output_tokens": 100}), (1000 + 1000) / 1e6)
        self.assertAlmostEqual(self.b.cost("gpt-x", {"input_tokens": 1000, "input_tokens_details": {"cached_tokens": 400},
                                                     "output_tokens": 0}), (600 * 1.0 + 400 * 0.1) / 1e6)
        self.assertAlmostEqual(self.b.cost("gpt-x", {"input_tokens": 10, "input_tokens_details": {"cached_tokens": None},
                                                     "output_tokens": 0}), 10 / 1e6)
        self.assertEqual(self.b.cost("gpt-x", {"input_tokens": 0, "output_tokens": 0}), 0.0)

    def test_counts_that_cannot_be_priced_give_no_cost(self):
        for usage in ({}, None, [], {"input_tokens": 10}, {"output_tokens": 10}, {"input_tokens": None, "output_tokens": 1},
                      {"input_tokens": -1, "output_tokens": 1}, {"input_tokens": 1.5, "output_tokens": 1},
                      {"input_tokens": "10", "output_tokens": 1}, {"input_tokens": True, "output_tokens": 1},
                      {"input_tokens": 10, "output_tokens": 1, "input_tokens_details": {"cached_tokens": 11}},
                      {"input_tokens": 10, "output_tokens": 1, "input_tokens_details": {"cached_tokens": -1}},
                      {"input_tokens": 10, "output_tokens": 1, "input_tokens_details": {"cached_tokens": 2.0}},
                      {"input_tokens": 10, "output_tokens": 1, "input_tokens_details": "x"}):
            with self.subTest(usage=usage):
                self.assertIsNone(self.b.cost("gpt-x", usage))

    def test_no_price_no_cost(self):
        with self.assertRaises(BudgetPaused):
            self.b.cost("gpt-z", {"input_tokens": 1, "output_tokens": 1})


class Reconciled(unittest.TestCase):
    """The operator's cost of a request whose outcome is not known settles it once, and only it."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.f = Path(self.tmp.name) / "usage.jsonl"

    def tearDown(self):
        self.tmp.cleanup()

    def unknown_request(self, b):
        t = b.reserve_bound("gpt-x", 100, 1000, "/review/s_x")
        b.unknown(t, usage_row("/review/s_x", "openai", "gpt-x", None, {}, None))
        return t

    def test_an_unknown_request_is_settled_at_the_reconciled_cost(self):
        b = Budget(self.f, 5.0, PRICES)
        t = self.unknown_request(b)
        b.settle(t, usage_row("/review/s_x", "openai", "gpt-x", None, {}, 0.004), reconciled={"executed": True, "by": "operator"})
        self.assertAlmostEqual(b.spent, 0.004)
        self.assertAlmostEqual(Budget(self.f, 5.0, PRICES).spent, 0.004)
        rows = jsonl.read_strict(self.f)
        self.assertEqual([r["state"] for r in rows], ["pending", "unknown", "settled"])
        self.assertEqual(rows[-1]["reconciled"], {"executed": True, "by": "operator"})

    def test_a_request_a_dead_process_left_pending_is_reconciled_from_a_fresh_budget(self):
        t = Budget(self.f, 5.0, PRICES).reserve_bound("gpt-x", 100, 1000, "r")     # the process ends during the call
        later = Budget(self.f, 5.0, PRICES)
        other = Budget(self.f, 5.0, PRICES)
        other.settle(t, usage_row("r", "openai", "gpt-x", None, {}, 0.0), reconciled={"executed": False})
        self.assertAlmostEqual(other.spent, 0.0)
        self.assertAlmostEqual(Budget(self.f, 5.0, PRICES).spent, 0.0)
        with self.assertRaises(ReconcileRefused):                                  # settled now, in the file: never again
            later.settle(t, usage_row("r", "openai", "gpt-x", None, {}, 0.5), reconciled={"executed": True})

    def test_what_is_refused_writes_nothing(self):
        b = Budget(self.f, 5.0, PRICES)
        t = self.unknown_request(b)
        flight = b.reserve_bound("gpt-x", 100, 1000, "r")
        done = b.reserve_bound("gpt-x", 100, 1000, "r")
        b.settle(done, usage_row("r", "openai", "gpt-x", None, {}, 0.1))
        before = self.f.read_text()
        for token, cost, rec in ((t, None, {"executed": True}), (t, -0.1, {"executed": True}), (t, float("nan"), {"executed": True}),
                                 (t, 0.2, {"executed": False}), (t, 0.1, {}), (t, 0.1, {"executed": "yes"}), (flight, 0.1, {"executed": True}),
                                 (done, 0.1, {"executed": True}), ("nope", 0.1, {"executed": True}), (None, 0.1, {"executed": True})):
            with self.subTest(token=token, cost=cost, rec=rec), self.assertRaises(ReconcileRefused):
                b.settle(token, usage_row("r", "openai", "gpt-x", None, {}, cost), reconciled=rec)
        self.assertEqual(self.f.read_text(), before)

    def test_a_request_whose_answer_a_stop_names_is_never_reconciled_not_executed(self):
        b = Budget(self.f, 5.0, PRICES)
        t = b.reserve_bound("gpt-x", 100, 1000, "r")
        b.unknown(t, usage_row("r", "openai", "gpt-x", None, {}, None),
                  stop=budget.stop_row("wrong_model", "another model", request=t, response="c/response.json", response_sha="s"))
        with self.assertRaises(ReconcileRefused):
            b.settle(t, usage_row("r", "openai", "gpt-x", None, {}, 0.0), reconciled={"executed": False})
        b.settle(t, usage_row("r", "openai", "gpt-x", None, {}, 0.01), reconciled={"executed": True})
        self.assertAlmostEqual(b.spent, 0.01)

    def test_a_reconciled_cost_above_the_reservation_stops_the_run(self):
        b = Budget(self.f, 5.0, PRICES)
        t = self.unknown_request(b)
        b.settle(t, usage_row("r", "openai", "gpt-x", None, {}, 2.0), reconciled={"executed": True})
        stops = budget.open_stops(jsonl.read_strict(self.f))
        self.assertEqual([(x["reason"], x["request"]) for x in stops], [("bound_violated", t)])
        with self.assertRaises(budget.RunStopped):
            b.reserve_bound("gpt-x", 1, 1, "r")


class StrictFiles(unittest.TestCase):
    def test_a_malformed_line_is_named(self):
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "rulings.jsonl"
            f.write_text(json.dumps({"a": 1}) + "\n" + '{"truncated": \n')
            with self.assertRaises(jsonl.DataIntegrityError) as e:
                jsonl.read_strict(f)
            self.assertEqual(e.exception.line, 2)
            with self.assertRaises(jsonl.DataIntegrityError):     # a damaged file is never extended
                jsonl.append_atomic(f, {"b": 2})
            self.assertIn("truncated", f.read_text())             # and left as it was

    def test_append_is_whole(self):
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "x.jsonl"
            for i in range(3):
                jsonl.append_atomic(f, {"i": i})
            self.assertEqual([r["i"] for r in jsonl.read_strict(f)], [0, 1, 2])
            self.assertEqual(sorted(p.name for p in Path(d).iterdir()), ["x.jsonl"])




class ScopeDigest(unittest.TestCase):
    """The files the harness writes while a coding session runs (usage, rulings, aggregates, and the
    temporary files of crash-safe writes) are outside the scope check's digest; a file of the run that
    is not the harness's stays in it."""
    def test_harness_files_are_skipped(self):
        from harness.checks import gate
        with tempfile.TemporaryDirectory() as d:
            run = Path(d) / "results" / "r"
            run.mkdir(parents=True)
            for name in ("usage.jsonl", "rulings.jsonl", "aggregate_certificates.jsonl", ".usage.jsonl.tmp-1-2", "stray.json"):
                (run / name).write_text("x")
            got = sorted(k for k in gate.repo_digest(Path(d)) if k.startswith("results/"))
            self.assertEqual(got, ["results/r/stray.json"])

    def test_offline_scratch_is_skipped_without_exempting_other_runs(self):
        from harness.checks import gate
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            for name in ("_verify", "_discarded", "_candidate", "r"):
                work = root / "results" / name
                work.mkdir(parents=True)
                (work / "witness_harness.lean").write_text("before")
            before = gate.repo_digest(root)
            for name in ("_verify", "_discarded"):
                (root / "results" / name / "witness_harness.lean").write_text("after")
            self.assertEqual(gate.repo_digest(root), before)
            for name in ("_candidate", "r"):
                self.assertIn(f"results/{name}/witness_harness.lean", before)
            (root / "results" / "r" / "witness_harness.lean").write_text("after")
            self.assertNotEqual(gate.repo_digest(root), before)

if __name__ == "__main__":
    unittest.main()
