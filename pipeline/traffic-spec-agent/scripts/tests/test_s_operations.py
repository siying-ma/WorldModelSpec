"""The review's operations, with the scripted S-shaped reviewer: each call has one persistent slot
bound to its request before anything is sent; a stored answer is adopted, never asked again; a slot
asked again on another input is failed and counted, never resent; an unknown outcome waits for the
operator's reconcile, which names the slot, bills it and clears no stop; an acknowledgement waits for
the reconcile; a stored answer lost or changed is an integrity stop."""
import json
from pathlib import Path
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import feedback
from harness.store import budget, jsonl
from harness.store.budget import AcknowledgeRefused
from scripts.tests.fake_reviewer import CLEAR, answer, finding
from scripts.tests.test_behaviour_review_stage import Crash, persist_of, reload, review, rewrite, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N


def events(run) -> list[dict]:
    return [r for f in br.operations_files(run) for r in jsonl.read_strict(f)]


def unknown(run, ledger, fake, persist, law=L[1]):
    """A review call of `law` whose outcome is unknown, its reservation pending in the usage file."""
    script(fake, law, "unknown")
    assert review(run, ledger, law, persist) == "unavailable"
    op = run.review_states[law]["s_op"]
    o = br.read_ops(run)[op]
    jsonl.append_atomic(br.usage_file(run), {"request": "q1", "state": "pending", "label": o["label"], "vendor": "openai",
                                             "model": "gpt-6.1-sol", "reserved_usd": 0.2})
    return op, o


class Slots(Base):

    def test_the_slot_is_bound_before_the_call(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            seen = {}

            def answering(marks):
                seen["events"] = [e["event"] for e in events(run)]
                return CLEAR
            script(fake, L[1], answering)
            review(run, ledger, L[1], persist)
            self.assertEqual(seen["events"], ["open"])
            op = run.review_states[L[1]]["s_op"]
            e = events(run)
            self.assertEqual([(x["op"], x["event"]) for x in e], [(op, "open"), (op, "outcome")])
            self.assertIn("/review/s_", e[0]["label"])
            self.assertTrue(e[0]["call_dir"].startswith("iter-"))                    # never under a rolled-back or digested tree

    def test_the_rules_and_context_are_kept_with_the_call_and_named_by_the_row(self):
        """A repair is shown the rules as S was shown them and judges coverage on the context the answer
        was judged on, both kept with the call: the law is never rendered again for them."""
        from harness.phases import review_repair
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            row = br.own_status(run, ledger, L[1])["row"]
            o = br.read_ops(run)[row["operation"]]
            self.assertEqual(row["rendered_rules"], str(Path(o["call_dir"]) / br.RULES_FILE))
            self.assertEqual(row["s_context"], str(Path(o["call_dir"]) / br.CONTEXT_FILE))
            self.assertEqual(review_repair.rendered_rules(run, row), f"### The rules of {L[1]}\n")
            self.assertEqual(json.loads((run.dir / row["s_context"]).read_text())["law"], L[1])

    def test_a_stored_answer_bound_to_another_input_is_failed_and_never_resent(self):
        with rworld(kind="review", property_attempts=2) as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR, answer(finding()))
            with mock.patch.object(br, "emit", side_effect=Crash()):
                with self.assertRaises(Crash):
                    review(run, ledger, L[1], persist)                                # answered, its row never written
            fresh = reload(run, ledger)
            first = fresh.review_states[L[1]]["s_op"]
            rewrite(N[1], "v2")                                                       # the slot's input is no longer the law's
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "s_finding")
            ops = br.read_ops(fresh)
            self.assertEqual(ops[first]["state"], "failed")
            self.assertEqual(fresh.review_states[L[1]]["property_failures"], 1)       # counted
            self.assertNotEqual(fresh.review_states[L[1]]["s_op"], first)
            self.assertEqual([s[1] for s in fake.sends], [((N[1], "v1"),), ((N[1], "v2"),)])   # the old slot never sent again


class Reconcile(Base):

    def test_not_executed_is_refused_while_the_call_left_an_answer(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, o = unknown(run, ledger, fake, persist)
            d = run.dir / o["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "stream.jsonl").write_text("{}")
            with self.assertRaisesRegex(ValueError, "cannot be recorded as not executed"):
                br.reconcile(run, op, False)
            (d / "stream.jsonl").unlink()
            self.assertEqual(br.reconcile(run, op, False), "not_executed")
            rows = jsonl.read_strict(br.usage_file(run))
            self.assertEqual(budget.fold(rows)[1], {})                                 # settled at zero
            self.assertEqual(run.review_states[L[1]]["infra_failures"], 2)
            persist()
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "s_clear")        # a new slot, never the old one
            self.assertNotEqual(run.review_states[L[1]]["s_op"], op)

    def test_executed_bills_its_cost_and_keeps_the_stored_answer(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, o = unknown(run, ledger, fake, persist)
            with self.assertRaisesRegex(ValueError, "cost_usd"):
                br.reconcile(run, op, True, None, fake)
            d = run.dir / o["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text(json.dumps(CLEAR, sort_keys=True))
            self.assertEqual(br.reconcile(run, op, True, 0.3, fake), "answered")
            spent, unresolved, _s, _v = budget.fold(jsonl.read_strict(br.usage_file(run)))
            self.assertEqual((unresolved, round(spent["openai"], 6)), ({}, 0.3))
            persist()
            sends = len(fake.sends)
            self.assertEqual(review(run, ledger, L[1], persist), "s_clear")         # adopted, never sent again
            self.assertEqual(len(fake.sends), sends)
            self.assertEqual(br.own_status(run, ledger, L[1])["row"]["operation"], op)
            with self.assertRaisesRegex(ValueError, "known outcome"):
                br.reconcile(run, op, False)

    def test_executed_without_an_answer_ends_failed_and_counts(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            self.assertEqual(br.reconcile(run, op, True, 0.2, fake), "failed")
            self.assertEqual(run.review_states[L[1]]["property_failures"], 1)

    def test_a_slot_a_stop_names_is_never_adopted_and_no_stop_is_cleared(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, o = unknown(run, ledger, fake, persist)
            br.stop_run(run, L[1], "its answer reports another model", "wrong_model", call=op)
            d = run.dir / o["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text(json.dumps(CLEAR, sort_keys=True))
            self.assertEqual(br.reconcile(run, op, True, 0.2, fake), "wrong_model")
            self.assertTrue(br.run_stops(run))

    def test_an_acknowledgement_waits_for_the_reconcile(self):
        import tempfile
        with rworld(kind="review") as (run, ledger, fake, persist), tempfile.TemporaryDirectory() as t:
            op, _o = unknown(run, ledger, fake, persist)
            sid = br.stop_run(run, L[2], "a cost beyond its reservation", "bound_violated")["stop"]
            rec = Path(t) / "ack.json"
            rec.write_text(json.dumps({"run_id": run.opts.run_id, "stop": sid, "decision": "acknowledge", "reason": "checked"}))
            with mock.patch("harness.tools.handoff.check_on_launch", lambda run: None):
                with self.assertRaisesRegex(AcknowledgeRefused, "reconcile first"):
                    br.acknowledge(run, sid, rec)
                stops = feedback.active_stops(run)
                self.assertTrue(any(x["kind"] == "unknown_execution" and op in x["clears"] for x in stops), stops)
                br.reconcile(run, op, False)
                persist()
                jsonl.append_atomic(br.usage_file(run), {"request": "q1", "state": "settled", "label": "x", "vendor": "openai",
                                                         "cost_usd": 0.0})
                self.assertEqual(br.acknowledge(run, sid, rec)["open"], [])


class Integrity(Base):

    def test_a_stored_answer_changed_is_an_integrity_defect(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            o = br.read_ops(run)[run.review_states[L[1]]["s_op"]]
            self.assertEqual(br.integrity_defects(run), [])
            (run.dir / o["response_path"]).write_text("{}")
            self.assertTrue(any("changed" in x for x in br.integrity_defects(run)))
            self.assertTrue(any(x["kind"] == "integrity" for x in feedback.active_stops(run)))


class Outcomes(Base):
    """An answer the call marks invalid is billed and `s_failed`; a request the API rejects is never
    sent again unchanged."""

    def test_an_invalid_answer_is_failed(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], {"_outcome": "invalid"})
            self.assertEqual(review(run, ledger, L[1], persist), "s_failed")
            self.assertEqual(run.review_states[L[1]]["property_failures"], 1)
            self.assertTrue(br.read_ops(run)[run.review_states[L[1]]["s_op"]]["invalid"])

    def test_a_rejected_request_is_never_resent_unchanged(self):
        with rworld(kind="review", property_attempts=3) as (run, ledger, fake, persist):
            script(fake, L[1], {"_outcome": "rejected"}, CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "s_failed")
            self.assertIn("refused its review request", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])))
            self.assertNotIn(L[1], br.work(run, ledger)["review"])
            self.assertEqual(review(run, ledger, L[1], persist), "held")
            self.assertEqual(len(fake.sends), 1)
            rewrite(N[1], "v2")                                                       # another request: sent
            self.assertEqual(review(run, ledger, L[1], persist), "s_clear")
            self.assertEqual(len(fake.sends), 2)


class Judge(Base):
    """The status the kept response reports reaches the reviewer's checks; an answer the call marks
    invalid is s_failed with the call's reason, never judged."""

    def outcome(self, **kw):
        from harness.agents import session
        return session.CallOutcome(**{"state": "answered", "text": "{}", "served_model": "m", "usage": {}, "cost_usd": 0.0,
                                      "response_path": None, "response_sha": "x", "usage_request": "q", **kw})

    def test_the_status_reaches_the_checks(self):
        seen = []

        class R:
            def judge(self, text, rendered, policy, status=None):
                seen.append(status)
                return {"problems": [], "findings": [], "holes": [], "disposition": "s_clear"}
        br.judge_answer(R(), self.outcome(status="completed"), None, "strict")
        self.assertEqual(seen, ["completed"])

    def test_an_invalid_answer_is_failed_with_the_calls_reason(self):
        class R:
            def judge(self, *a, **k):
                raise AssertionError("an invalid answer is never judged")
        got = br.judge_answer(R(), self.outcome(status="incomplete", invalid="the response status is 'incomplete'"), None, "strict")
        self.assertEqual(got["disposition"], "s_failed")
        self.assertIn("'incomplete'", got["problems"][0])
