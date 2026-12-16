"""The spec review's commands held to their contracts, without a model: `review_decide reconcile`
names one operation slot of the law, binds its record, settles that slot only and commits it;
`review_decide <run> - reconcile` settles one request of any role whose outcome is not known, at the
record's cost, appended once through the budget, and every such request is listed among the run's stops;
`review_decide rereview` records the operator's request for a fresh review with who and why and commits
it; the decisions not implemented are refused; the summary counts the review's standing apart; a test
stand-in `spec-test` is registered beside the production reviewer and refuses nothing."""
import contextlib
import hashlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.__main__ import Cli
from harness.phases import behaviour_review as br
from harness.store import jsonl
from scripts.tests import test_behaviour_review_stage as stage
from scripts.tests.fake_reviewer import CLEAR

L = stage.L
#: The reviewer model a run names.
M = "gpt-6.1-sol"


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
            op = run.review_states[L[1]]["spec_op"]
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
            self.assertEqual(stage.review(fresh, ledger, L[1], stage.persist_of(fresh, ledger)), "spec_clear")

    def test_an_executed_call_with_its_answer_is_kept_for_its_initiator(self):
        with stage.rworld(kind="labels") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown")
            stage.review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["spec_op"]
            d = run.dir / br.read_ops(run)[op]["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text(json.dumps(CLEAR, sort_keys=True))
            code, text = self.cli(run.opts.run_id, L[1], "reconcile", world=(run, ledger),
                                  record=self.record(run, L[1], op, executed=True, cost_usd=0.25))
            self.assertEqual(code, 0, text)
            self.assertIn("answered", text)
            fresh = stage.reload(run, ledger)
            self.assertEqual(stage.review(fresh, ledger, L[1], stage.persist_of(fresh, ledger)), "spec_clear")
            self.assertEqual(len(fake.sends), 1)

    def test_the_cost_fields_are_validated_and_the_record_reaches_the_settlement(self):
        with stage.rworld(kind="labels") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown")
            stage.review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["spec_op"]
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


class RequestReconcile(unittest.TestCase):
    """`review_decide <run> - reconcile --record <file>` settles one request of the usage file whose
    outcome is not known, of any role, through the budget's reconciled settlement, and every such
    request is an `unknown_execution` stop naming that command."""

    setUp = Reconcile.setUp
    cli = Reconcile.cli

    #: a coding session killed after it was sent: its reservation pending, then recorded unknown
    LABEL = "iter-001/code/X/session:L1"

    def lost_session(self, run, q="q9") -> None:
        f = br.usage_file(run)
        jsonl.append_atomic(f, {"request": q, "state": "pending", "label": self.LABEL, "vendor": "anthropic", "model": "claude-x",
                                "reserved_usd": 20.0})
        jsonl.append_atomic(f, {"label": self.LABEL, "vendor": "anthropic", "model": "claude-x", "cost_usd": None, "billing": "account",
                                "state": "unknown", "request": q, "reserved_usd": 20.0})

    def request_record(self, run, q, **over) -> str:
        f = Path(self.tmp.name) / f"req-{len(list(Path(self.tmp.name).iterdir()))}.json"
        f.write_text(json.dumps({"run_id": run.opts.run_id, "decision": "reconcile", "request": q, "executed": True,
                                 "cost_usd": 2.11, "reason": "killed by the session timeout; its retry cost $2.11", **over}))
        return str(f)

    def stops(self, run) -> list[dict]:
        from harness.phases import feedback
        return [x for x in feedback.active_stops(run) if x["kind"] == "unknown_execution"]

    def test_a_lost_session_is_listed_and_settled_once_at_the_stated_cost(self):
        from harness.store import budget, paths
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            self.assertEqual(paths.run_dir(run.opts.run_id), run.dir)
            self.lost_session(run)
            rid, f = run.opts.run_id, br.usage_file(run)
            self.assertEqual([(x["id"], f"review_decide {rid} - reconcile" in x["clears"], "q9" in x["clears"]) for x in self.stops(run)],
                             [("unknown-q9", True, True)])
            spent, unresolved, _s, _v = budget.fold(jsonl.read_strict(f))
            self.assertEqual((spent["anthropic"], unresolved), (20.0, {"q9": 20.0}))
            before = f.read_bytes()
            for over, why in (({"request": "q0"}, "not in the run's usage file"), ({"run_id": "other"}, "`run_id`"),
                              ({"reason": " "}, "`reason`"), ({"executed": None}, "`executed`"),
                              ({"executed": False}, "not recorded as executed"), ({"cost_usd": -1}, "non-negative"),
                              ({"basis": "a guess"}, "`basis`")):
                with self.subTest(refused=why):
                    code, text = self.cli(rid, "-", "reconcile", world=(run, ledger), record=self.request_record(run, "q9", **over))
                    self.assertEqual(code, 1, text)
                    self.assertIn(why, text)
                    self.assertEqual(f.read_bytes(), before)                       # nothing written
            rec = self.request_record(run, "q9")
            code, text = self.cli(rid, "-", "reconcile", world=(run, ledger), record=rec)
            self.assertEqual(code, 0, text)
            after = f.read_bytes()
            self.assertTrue(after.startswith(before))                              # appended: no row changed
            rows = jsonl.read_strict(f)
            row = rows[-1]
            self.assertEqual((row["state"], row["request"], row["label"], row["vendor"], row["model"], row["billing"], row["cost_usd"]),
                             ("settled", "q9", self.LABEL, "anthropic", "claude-x", "account", 2.11))
            self.assertEqual(row["reconciled"], json.loads(Path(rec).read_text()))
            spent, unresolved, settled, _v = budget.fold(rows)
            self.assertEqual((round(spent["anthropic"], 6), unresolved, "q9" in settled), (2.11, {}, True))
            self.assertEqual(self.stops(run), [])
            code, text = self.cli(rid, "-", "reconcile", world=(run, ledger), record=self.request_record(run, "q9"))
            self.assertEqual((code, "already settled" in text, f.read_bytes() == after), (1, True, True))

    def test_the_run_wide_dash_reaches_the_command_line(self):
        """`review_decide <run> - <decision>` passes `-` as the law, not as fire's separator."""
        from harness import __main__ as cli_mod
        seen = []
        with mock.patch.object(cli_mod.Cli, "review_decide", lambda self, run_id, law="-", decision="", stop="", record="":
                               seen.append((run_id, law, decision, record)) or 0), \
                mock.patch("sys.argv", ["harness", "review_decide", "r", "-", "reconcile", "--record", "f.json"]), \
                self.assertRaises(SystemExit) as e:
            cli_mod.main()
        self.assertEqual((e.exception.code, seen), (0, [("r", "-", "reconcile", "f.json")]))

    def test_a_request_not_executed_is_settled_at_zero(self):
        from harness.store import budget
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            self.lost_session(run)
            code, text = self.cli(run.opts.run_id, "-", "reconcile", world=(run, ledger),
                                  record=self.request_record(run, "q9", executed=False, cost_usd=None))
            self.assertEqual(code, 0, text)
            spent, unresolved, _s, _v = budget.fold(jsonl.read_strict(br.usage_file(run)))
            self.assertEqual((spent["anthropic"], unresolved), (0.0, {}))

    def test_a_request_of_a_review_call_of_unknown_outcome_is_reconciled_by_its_slot(self):
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            stage.script(fake, L[1], "unknown")
            self.assertEqual(stage.review(run, ledger, L[1], persist), "unavailable")
            op = run.review_states[L[1]]["spec_op"]
            o = br.read_ops(run)[op]
            jsonl.append_atomic(br.usage_file(run), {"request": "q1", "state": "pending", "label": o["label"], "vendor": "openai",
                                                     "model": M, "reserved_usd": 0.2})
            rid = run.opts.run_id
            self.assertTrue(all(f"review_decide {rid} {L[1]} reconcile" in x["clears"] for x in self.stops(run)), self.stops(run))
            before = br.usage_file(run).read_bytes()
            code, text = self.cli(rid, "-", "reconcile", world=(run, ledger), record=self.request_record(run, "q1", cost_usd=0.1))
            self.assertEqual((code, "reconcile that slot" in text), (1, True), text)
            self.assertEqual(br.usage_file(run).read_bytes(), before)


class Registry(unittest.TestCase):

    def test_spec_and_its_stand_in_are_registered(self):
        self.assertIn("spec", br.IMPLEMENTATIONS)
        self.assertTrue(br.is_test_only("spec-test"))
        self.assertFalse(br.is_test_only("spec"))
        self.assertNotEqual(br.implementation_digest("spec", model=M), br.implementation_digest("spec-test", model=M))
        self.assertIsNone(br.entry_refusal(br.config_of({}), "spec-test", model=None))
        self.assertEqual(br.config_defects(br.fix_reviewer(br.config_of({}), "spec-test", model=None)), [])

    def test_the_stand_in_reviews_a_law_with_no_call(self):
        with stage.rworld(kind="review") as (run, ledger, fake, persist):
            stage.stage(run, "review")
            run_cfg = br.fix_reviewer(br.config_of({}), "spec-test", model=br.run_model(run))
            with mock.patch.object(br, "config", lambda r: run_cfg):
                reviewer = br.IMPLEMENTATIONS["spec-test"](br.run_model(run))
                self.assertEqual(br.review_law(run, ledger, L[1], reviewer, persist, []), "spec_clear")
                self.assertEqual(br.own_status(run, ledger, L[1])["row"]["credential"], "test")


class RunModel(unittest.TestCase):
    """S is built on the run's reviewer model: the digest a run fixes is of the name the run records it
    as (the name requested, unless a copy run's aliases name its source's), so a later entry, launch or
    check on another name is refused, the hub's `GW` and the direct name included, while the aliases of a
    copy run of a direct-name source make `GW` that name; the default model's digest is the one S fixed
    before the model came from the run."""

    GW = "openai:openai/openai/gpt-6.1-sol"
    OTHER = "openai:openai/openai/gpt-7"

    def test_the_digest_is_of_the_model_and_its_allow_list(self):
        from harness.phases import review_spec
        self.assertEqual(review_spec.served_models(self.GW), ("gpt-6.1-sol", "openai/openai/gpt-6.1-sol"))
        self.assertEqual(review_spec.served_models(M), ("gpt-6.1-sol", "openai/openai/gpt-6.1-sol"))
        self.assertEqual(review_spec.served_models(self.OTHER), ("gpt-6.1-sol", "openai/openai/gpt-7"))
        self.assertEqual(review_spec.digest("openai:gpt-6.1-sol"), review_spec.digest(M))         # the prefix only names the vendor
        self.assertNotEqual(review_spec.digest(self.GW), review_spec.digest(M))                   # another name, no alias
        self.assertEqual(review_spec.digest(self.GW, {self.GW: M}), review_spec.digest(M))         # a copy run's alias to its source's name
        self.assertNotEqual(review_spec.digest(self.OTHER), review_spec.digest(M))
        self.assertEqual(review_spec.Spec(self.GW).model, "openai/openai/gpt-6.1-sol")
        old = hashlib.sha256(json.dumps({"name": "spec", "model": "gpt-6.1-sol", "effort": review_spec.EFFORT,          # as S fixed it before
                                         "max_output_tokens": review_spec.MAX_OUTPUT_TOKENS, "answer_bytes": review_spec.ANSWER_BYTES,
                                         "samples": review_spec.SAMPLES, "input_bytes": review_spec.INPUT_BYTES,
                                         "served_models": ["gpt-6.1-sol"], "label_role": review_spec.LABEL_ROLE,
                                         "files": {rel: review_spec._file_sha(rel) for rel in review_spec.SOURCES}},
                                        sort_keys=True).encode()).hexdigest()[:32]
        self.assertEqual(review_spec.digest(M), old)

    def test_spec_refuses_a_run_without_a_second_vendor_model(self):
        from harness.phases import review_spec
        for model in (None, "", "claude-opus-5"):
            with self.subTest(model=model):
                self.assertIn("second vendor's API", br.entry_refusal(br.config_of({}), "spec", model=model))
        self.assertIsNone(br.entry_refusal(br.config_of({}), "spec", model=self.GW))

    def test_the_first_entry_fixes_the_runs_model_and_another_is_refused_after(self):
        fixed = br.fix_reviewer(br.config_of({}), "spec", model=self.GW)
        from harness.phases import review_spec
        self.assertEqual(fixed["implementation"], {"spec": review_spec.digest(self.GW)})
        self.assertIsNone(br.reviewer_refusal_of(fixed, model=self.GW))
        self.assertIsNone(br.entry_refusal(fixed, "spec", model=self.GW))
        on_direct = br.fix_reviewer(br.config_of({}), "spec", model=M)
        self.assertIsNone(br.reviewer_refusal_of(on_direct, model=self.GW, aliases={self.GW: M}))   # a copy run's alias
        for other in (M, "gpt-5-2025-08-07", self.OTHER):
            with self.subTest(other=other):
                self.assertIn("another implementation than the run fixed", br.reviewer_refusal_of(fixed, model=other))
                self.assertIn("another implementation than the run fixed", br.entry_refusal(fixed, None, model=other))
        run = SimpleNamespace(opts=SimpleNamespace(reviewer_model=self.OTHER, ontology=None))
        with mock.patch.object(br, "config", lambda r: fixed):
            self.assertIn("another implementation", br.reviewer_refusal(run))
            with self.assertRaises(br.ReviewerUnavailable):
                br.reviewer_for(run)
            run.opts.reviewer_model = self.GW
            self.assertEqual(br.reviewer_for(run).requested, self.GW)

    def test_a_launch_on_another_reviewer_model_is_refused(self):
        from dataclasses import replace
        from harness import loop
        from harness.store.state import Options
        pol = {**stage.policy(), "review_config": br.fix_reviewer(br.config_of({"review_coverage": "bounded"}), "spec", model=self.GW)}
        opts = Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True, review_stage=True,
                       review_coverage="bounded", reviewer_model=self.GW)
        row = {"stage_id": "R1", "launch_kinds": ["review"], "acceptance_policy": pol}
        self.assertIsNone(loop.stage_launch_refusal(row, opts))
        self.assertRegex(loop.stage_launch_refusal(row, replace(opts, reviewer_model=self.OTHER)) or "",
                         "`review` launch needs the run's reviewer.*another implementation")
        labels = replace(opts, review_stage=False, label_stage=True, label_dataset="d", behaviour_review_budget_usd=1.0,
                         total_budget_usd=9.0)
        self.assertIsNone(loop.stage_launch_refusal({**row, "launch_kinds": ["labels"]}, labels))
        self.assertRegex(loop.stage_launch_refusal({**row, "launch_kinds": ["labels"]}, replace(labels, reviewer_model=self.OTHER)) or "",
                         "`labels` launch needs the run's reviewer.*another implementation")
        generation = replace(opts, review_stage=False, label_deferred=True)          # a generation stage after a review stage
        self.assertIsNone(loop.stage_launch_refusal({**row, "launch_kinds": ["generation"]}, generation))
        self.assertRegex(loop.stage_launch_refusal({**row, "launch_kinds": ["generation"]}, replace(generation, reviewer_model=self.OTHER)) or "",
                         "another implementation")


if __name__ == "__main__":
    unittest.main()
