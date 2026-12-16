"""The review's operations, with the scripted S-shaped reviewer: each call has one persistent slot
bound to its request before anything is sent; a stored answer is adopted, never asked again; a slot
asked again on another input is failed and counted, never resent; an unknown outcome waits for the
operator's reconcile, which names the slot, bills it and clears no stop; an acknowledgement waits for
the reconcile; a stored answer lost or changed is an integrity stop; a request the API rejects stops
the run's sends once, and the acknowledgement resumes them from a new slot."""
import json
from pathlib import Path
from types import SimpleNamespace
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
    op = run.review_states[law]["spec_op"]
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
            op = run.review_states[L[1]]["spec_op"]
            e = events(run)
            self.assertEqual([(x["op"], x["event"]) for x in e], [(op, "open"), (op, "outcome")])
            self.assertIn("/review/spec_", e[0]["label"])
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
            self.assertEqual(row["spec_context"], str(Path(o["call_dir"]) / br.CONTEXT_FILE))
            self.assertEqual(review_repair.rendered_rules(run, row), fake.prepare(run, None, ledger, L[1], {}).rules)
            self.assertEqual(json.loads((run.dir / row["spec_context"]).read_text())["law"], L[1])

    def test_a_stored_answer_bound_to_another_input_is_failed_and_never_resent(self):
        with rworld(kind="review", property_attempts=2) as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR, answer(finding()))
            with mock.patch.object(br, "emit", side_effect=Crash()):
                with self.assertRaises(Crash):
                    review(run, ledger, L[1], persist)                                # answered, its row never written
            fresh = reload(run, ledger)
            first = fresh.review_states[L[1]]["spec_op"]
            rewrite(N[1], "v2")                                                       # the slot's input is no longer the law's
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "spec_finding")
            ops = br.read_ops(fresh)
            self.assertEqual(ops[first]["state"], "failed")
            self.assertEqual(fresh.review_states[L[1]]["property_failures"], 1)       # counted
            self.assertNotEqual(fresh.review_states[L[1]]["spec_op"], first)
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
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")        # a new slot, never the old one
            self.assertNotEqual(run.review_states[L[1]]["spec_op"], op)

    def test_executed_bills_its_cost_and_keeps_the_stored_answer(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, o = unknown(run, ledger, fake, persist)
            with self.assertRaisesRegex(ValueError, "cost_usd"):
                br.reconcile(run, op, True, None, fake)
            d = run.dir / o["call_dir"]
            d.mkdir(parents=True, exist_ok=True)
            (d / "response.json").write_text(json.dumps(CLEAR, sort_keys=True))
            self.assertEqual(br.reconcile(run, op, True, 0.15, fake), "answered")
            spent, unresolved, _s, _v = budget.fold(jsonl.read_strict(br.usage_file(run)))
            self.assertEqual((unresolved, round(spent["openai"], 6)), ({}, 0.15))
            persist()
            sends = len(fake.sends)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")         # adopted, never sent again
            self.assertEqual(len(fake.sends), sends)
            self.assertEqual(br.own_status(run, ledger, L[1])["row"]["operation"], op)
            with self.assertRaisesRegex(ValueError, "known outcome"):
                br.reconcile(run, op, False)

    def test_a_reconciled_cost_above_the_reservation_stops_the_sends(self):
        """The record goes to the budget's reconciled settlement, which stops the run's sends when the
        cost given is above the request's reservation."""
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            self.assertEqual(br.reconcile(run, op, True, 0.3, fake), "failed")
            self.assertEqual([x.get("reason") for x in br.run_stops(run)], ["bound_violated"])

    def test_the_cost_fields_are_validated_and_nothing_is_written(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            before = br.usage_file(run).read_bytes()
            for rec, why in (({"cost_source": "guess"}, "`cost_source`"), ({"basis": "hunch"}, "`basis`"),
                             ({"actual_charge": -1}, "`actual_charge`"), ({"actual_charge": True}, "`actual_charge`"),
                             ({"actual_charge": "none"}, "`actual_charge`")):
                with self.subTest(rec=rec):
                    with self.assertRaisesRegex(ValueError, why):
                        br.reconcile(run, op, True, 0.1, fake, record={"op": op, "executed": True, **rec})
            with self.assertRaisesRegex(ValueError, "not recorded as executed"):
                br.reconcile(run, op, False, record={"op": op, "executed": False, "cost_source": "reservation"})
            with self.assertRaisesRegex(ValueError, "the record says `executed`"):
                br.reconcile(run, op, True, 0.1, fake, record={"op": op, "executed": False})
            self.assertEqual(br.usage_file(run).read_bytes(), before)
            self.assertEqual(br.read_ops(run)[op]["state"], "unknown")

    def test_the_record_is_passed_to_the_settlement_unchanged(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            rec = {"run_id": run.opts.run_id, "law": L[1], "decision": "reconcile", "op": op, "executed": True, "reason": "billed",
                   "cost_usd": 0.1, "cost_source": "provider_usage", "basis": "evidence", "actual_charge": 0.1}
            seen = []
            with mock.patch.object(budget.Budget, "settle", lambda self, token, row, stop=None, reconciled=None:
                                   seen.append((token, row["cost_usd"], reconciled))):
                self.assertEqual(br.reconcile(run, op, True, 0.1, fake, record=rec), "failed")
            self.assertEqual(seen, [("q1", 0.1, rec)])

    def test_an_unverified_cost_is_settled_conservatively_at_the_reservation(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            rec = {"op": op, "executed": True, "cost_source": "reservation", "basis": "operator_conservative", "actual_charge": "unknown"}
            self.assertEqual(br.reconcile(run, op, True, None, fake, record=rec), "failed")
            rows = jsonl.read_strict(br.usage_file(run))
            spent, unresolved, settled, _v = budget.fold(rows)
            self.assertEqual((unresolved, round(spent["openai"], 6), "q1" in settled), ({}, 0.2, True))   # it occupies the budget
            self.assertEqual([r["reconciled"] for r in rows if r.get("state") == "settled"], [rec])
            self.assertEqual(br.run_stops(run), [])

    def test_a_conservative_settlement_needs_a_reservation(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], "unknown")
            review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["spec_op"]
            with self.assertRaisesRegex(ValueError, "no reservation"):
                br.reconcile(run, op, True, None, fake, record={"op": op, "executed": True, "cost_source": "reservation"})

    def test_the_budget_alone_gives_the_conservative_amount(self):
        """Under `cost_source: reservation` the stage passes no amount of its own: the budget settles the
        request at its reservation and writes the record's fields at the row's top; the operation's
        outcome carries the amount the budget wrote, and the spend summary reports it apart from
        verified spend. An amount the stage is given that is not the reservation is refused by the
        budget, nothing written."""
        with rworld(kind="review") as (run, ledger, fake, persist):
            op, _o = unknown(run, ledger, fake, persist)
            rec = {"op": op, "executed": True, "cost_source": "reservation", "basis": "operator_conservative", "actual_charge": "unknown"}
            before = br.usage_file(run).read_bytes()
            with self.assertRaisesRegex(budget.ReconcileRefused, "is its reservation"):
                br.reconcile(run, op, True, 0.05, fake, record={**rec, "cost_usd": 0.05})
            self.assertEqual(br.usage_file(run).read_bytes(), before)
            seen = []
            real = budget.Budget.settle
            with mock.patch.object(budget.Budget, "settle", lambda self, token, row, stop=None, reconciled=None:
                                   (seen.append(row["cost_usd"]), real(self, token, row, stop, reconciled))):
                self.assertEqual(br.reconcile(run, op, True, None, fake, record=rec), "failed")
            self.assertEqual(seen, [None])
            rows = jsonl.read_strict(br.usage_file(run))
            got = [r for r in rows if r.get("state") == "settled"][0]
            self.assertEqual((got["cost_usd"], got["cost_source"], got["basis"], got["actual_charge"]),
                             (0.2, "reservation", "operator_conservative", "unknown"))
            o = br.read_ops(run)[op]
            self.assertEqual((o["state"], o["cost_usd"], o["cost_source"], o["actual_charge"]), ("failed", 0.2, "reservation", "unknown"))
            s = budget.spend_summary(rows)
            self.assertEqual((round(s["conservative"]["openai"], 6), round(s["verified"]["openai"], 6), s["conservative_requests"]),
                             (0.2, 0.0, 1))

    def test_a_call_with_no_request_is_billed_with_the_record_at_its_top(self):
        """A call with no request recorded is billed by a settled row of its own, carrying the record and
        its cost fields as a reconciled request's row does; it has no reservation to settle at."""
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], "unknown")
            review(run, ledger, L[1], persist)
            op = run.review_states[L[1]]["spec_op"]
            with self.assertRaisesRegex(ValueError, "no reservation"):
                br.reconcile(run, op, True, 0.1, fake, record={"op": op, "executed": True, "cost_source": "reservation", "cost_usd": 0.1})
            rec = {"op": op, "executed": True, "cost_usd": 0.1, "cost_source": "channel", "basis": "evidence", "actual_charge": 0.1}
            self.assertEqual(br.reconcile(run, op, True, 0.1, fake, record=rec), "failed")
            got = [r for r in jsonl.read_strict(br.usage_file(run)) if r.get("state") == "settled"]
            self.assertEqual([(r["cost_usd"], r["cost_source"], r["basis"], r["actual_charge"], r["reconciled"]) for r in got],
                             [(0.1, "channel", "evidence", 0.1, rec)])

    def test_an_executed_call_is_never_sent_again(self):
        with rworld(kind="review", property_attempts=3) as (run, ledger, fake, persist):
            op, o = unknown(run, ledger, fake, persist)
            self.assertEqual(br.reconcile(run, op, True, None, fake, record={"op": op, "executed": True, "cost_source": "reservation",
                                                                               "basis": "operator_conservative",
                                                                               "actual_charge": "unknown"}), "failed")
            persist()
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            self.assertNotEqual(run.review_states[L[1]]["spec_op"], op)
            self.assertEqual([s[2] for s in fake.sends].count(o["label"]), 1)          # sent once, before the reconcile
            self.assertEqual(br.call(run, fake, L[1], SimpleNamespace(request_sha=o["request_sha"]), o["spec_input_key"], op)[0], "failed")
            self.assertEqual([s[2] for s in fake.sends].count(o["label"]), 1)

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


class Release(Base):
    """A law the review held for a call of unknown outcome is released by the next launch once the
    operator has reconciled the call: back to planned with its plan, attempts and repair counts kept and
    its active label repair taken up again; a hold of any other kind, or one with another cause beside
    it, stays."""

    def held(self, run, ledger, fake, persist):
        op, _o = unknown(run, ledger, fake, persist)
        self.assertEqual(br.route_holds(run, ledger, []), [L[1]])
        self.assertEqual(run.review_states[L[1]]["held_calls"], [op])
        e = ledger.entries[L[1]]
        e.attempts, e.repeats, e.dependency_returns = 2, {"k": 1}, 1
        run.label_states[L[1]] = {"state": "awaiting_label_repair", "repairs": 1, "sessions": 1,
                                  "active": {"dir": "iter-001/label_repair/x/repair-02", "stage": "coding"}}
        return op

    def test_a_reconciled_hold_is_released_with_its_counters_kept(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op = self.held(run, ledger, fake, persist)
            nodes = list(ledger.entries[L[1]].nodes)
            self.assertEqual(br.release_reconciled(run, ledger, []), [])                # still unknown: held
            self.assertEqual(br.reconcile(run, op, True, 0.2, fake), "failed")
            said = []
            self.assertEqual(br.release_reconciled(run, ledger, said), [L[1]])
            e = ledger.entries[L[1]]
            self.assertEqual((e.state, e.nodes, e.gaps, e.own_gaps, e.attempts, e.repeats, e.dependency_returns),
                             ("planned", nodes, [], [], 2, {"k": 1}, 1))
            ls = run.label_states[L[1]]
            self.assertEqual((ls["repairs"], ls["sessions"], ls["active"]["dir"]), (1, 1, "iter-001/label_repair/x/repair-02"))
            st = run.review_states[L[1]]
            self.assertEqual((st["property_failures"], st.get("held"), st.get("held_calls")), (1, None, None))
            self.assertEqual(len(said), 1)
            self.assertIn(op, said[0])
            self.assertIn("taken up again", said[0])
            self.assertEqual(br.release_reconciled(run, ledger, []), [])                # once
            self.assertEqual(br.read_ops(run)[op]["state"], "failed")                   # never resent

    def test_a_hold_recorded_before_its_calls_were_kept_is_released_by_its_reason(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op = self.held(run, ledger, fake, persist)
            del run.review_states[L[1]]["held_calls"]
            br.reconcile(run, op, True, 0.2, fake)
            self.assertEqual(br.release_reconciled(run, ledger, []), [L[1]])

    def test_holds_of_other_kinds_stay(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op = self.held(run, ledger, fake, persist)
            run.review_states.setdefault(L[2], {})["infra_failures"] = 9               # its retries spent: another kind
            self.assertEqual(br.route_holds(run, ledger, []), [L[2]])
            self.assertNotIn("held_calls", run.review_states[L[2]])
            ledger.block(L[1], ["G-9"], ["a gap"])                                       # another cause beside the call
            br.reconcile(run, op, True, 0.2, fake)
            self.assertEqual(br.release_reconciled(run, ledger, []), [])
            self.assertEqual((ledger.entries[L[1]].state, ledger.entries[L[2]].state), ("blocked", "blocked"))
            self.assertIn("G-9", ledger.entries[L[1]].gaps)
            self.assertEqual(ledger.entries[L[2]].gaps, [f"decision:{L[2]}"])

    def test_a_law_another_law_waits_on_stays(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            op = self.held(run, ledger, fake, persist)
            ledger.block(L[2], [f"decision:{L[1]}"], ["waits on it"], inherited=True)
            br.reconcile(run, op, True, 0.2, fake)
            self.assertEqual(br.release_reconciled(run, ledger, []), [])
            self.assertEqual(ledger.entries[L[1]].state, "blocked")


class Integrity(Base):

    def test_a_stored_answer_changed_is_an_integrity_defect(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            o = br.read_ops(run)[run.review_states[L[1]]["spec_op"]]
            self.assertEqual(br.integrity_defects(run), [])
            (run.dir / o["response_path"]).write_text("{}")
            self.assertTrue(any("changed" in x for x in br.integrity_defects(run)))
            self.assertTrue(any(x["kind"] == "integrity" for x in feedback.active_stops(run)))


class Outcomes(Base):
    """An answer the call marks invalid is billed and `spec_failed`. A request the API rejects as such (not
    executed) stops every send of the run once, never a law's failure; the operator's acknowledgement,
    once the configuration is fixed, lets the law's next review send from a new slot, the law
    unchanged. A rejection whose execution is not known waits for the reconcile."""

    def test_an_invalid_answer_is_failed(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], {"_outcome": "invalid"})
            self.assertEqual(review(run, ledger, L[1], persist), "spec_failed")
            self.assertEqual(run.review_states[L[1]]["property_failures"], 1)
            self.assertTrue(br.read_ops(run)[run.review_states[L[1]]["spec_op"]]["invalid"])

    def rejected(self, run, ledger, fake, persist, workers: int = 1):
        """One review iteration in which the first law's request is rejected by the API, the laws
        reviewed `workers` at once (one: each law's request waits for the one before)."""
        script(fake, L[1], {"_outcome": "rejected"}, CLEAR)
        script(fake, L[2], CLEAR)
        script(fake, L[3], CLEAR)
        run.opts.workers = workers
        to_user = []
        done = br.review_iteration(run, ledger, persist, to_user)
        return done, to_user

    def test_a_rejection_among_parallel_reviews_stops_every_later_send(self):
        with rworld(kind="review", property_attempts=1) as (run, ledger, fake, persist):
            done, _ = self.rejected(run, ledger, fake, persist, workers=3)
            # the three requests were sent together: the two answered before the rejection stand
            self.assertEqual(done["reviewed"], [f"{L[1]}:stopped", f"{L[2]}:spec_clear", f"{L[3]}:spec_clear"])
            self.assertEqual(sorted(x[0] for x in fake.sends), [L[1], L[2], L[3]])
            self.assertEqual([(x["reason"], x["law"]) for x in br.run_stops(run)], [(br.REJECTED_STOP, L[1])])
            self.assertEqual({e.state for e in ledger.entries.values()}, {"planned"})
            again = br.review_iteration(run, ledger, persist, [])
            self.assertEqual((again["reviewed"], len(fake.sends)), ([], 3))        # nothing is sent until acknowledged

    def test_a_rejection_stops_every_send_of_the_run_once(self):
        with rworld(kind="review", property_attempts=1) as (run, ledger, fake, persist):
            done, to_user = self.rejected(run, ledger, fake, persist)
            self.assertEqual(done["reviewed"], [f"{L[1]}:stopped", f"{L[2]}:stopped", f"{L[3]}:stopped"])
            self.assertEqual([x[0] for x in fake.sends], [L[1]])                     # the second law is never sent
            stops = br.run_stops(run)
            self.assertEqual([(x["reason"], x["law"]) for x in stops], [(br.REJECTED_STOP, L[1])])   # one stop for the run
            op = run.review_states[L[1]]["spec_op"]
            self.assertEqual((stops[0]["op"], br.read_ops(run)[op]["state"]), (op, "rejected"))
            st = run.review_states[L[1]]
            self.assertEqual((st.get("property_failures", 0), br.infra_failures(run, L[1]), st.get("last")), (0, 0, None))
            self.assertEqual(done["held"], [])                                       # no law is held on its own account
            self.assertEqual({e.state for e in ledger.entries.values()}, {"planned"})
            self.assertTrue(any(x["kind"] == br.REJECTED_STOP and "acknowledge" in x["clears"] for x in feedback.active_stops(run)))
            self.assertIn("stopped for the whole run", br.hold_reason(run, L[2], br.own_status(run, ledger, L[2])))
            self.assertEqual(br.work(run, ledger)["review"], [])                     # nothing is sent while stopped
            self.assertTrue(any("acknowledge stop" in x for x in to_user))

    def test_the_acknowledgement_resumes_from_a_new_slot_with_no_law_edit(self):
        import tempfile
        with rworld(kind="review", property_attempts=1) as (run, ledger, fake, persist), tempfile.TemporaryDirectory() as t:
            self.rejected(run, ledger, fake, persist)
            first = run.review_states[L[1]]["spec_op"]
            sid = br.run_stops(run)[0]["stop"]
            rec = Path(t) / "ack.json"
            rec.write_text(json.dumps({"run_id": run.opts.run_id, "stop": sid, "decision": "acknowledge",
                                       "reason": "the API key's project was given access to the model"}))
            with mock.patch("harness.tools.handoff.check_on_launch", lambda run: None):
                self.assertEqual(br.acknowledge(run, sid, rec)["open"], [])
            fresh = reload(run, ledger)
            self.assertEqual(sorted(br.work(fresh, ledger)["review"]), [L[1], L[2], L[3]])
            done = br.review_iteration(fresh, ledger, persist_of(fresh, ledger), [])
            self.assertEqual(done["reviewed"], [f"{L[1]}:spec_clear", f"{L[2]}:spec_clear", f"{L[3]}:spec_clear"])
            second = fresh.review_states[L[1]]["spec_op"]
            self.assertNotEqual(second, first)                                       # a new slot, its own call directory
            ops = br.read_ops(fresh)
            self.assertNotEqual(ops[first]["call_dir"], ops[second]["call_dir"])
            self.assertEqual(ops[first]["state"], "rejected")                       # the rejected slot is never resent
            self.assertEqual(fake.sends[0][1], fake.sends[1][1])                     # the same rules: the law was not changed
            self.assertEqual(fresh.review_states[L[1]].get("property_failures", 0), 0)

    def test_a_rejection_stop_is_the_budgets_stop_row_and_gates_every_send(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            with mock.patch.object(budget, "write_stop", wraps=budget.write_stop) as write:
                row = br.stop_run(run, L[1], "rejected", br.REJECTED_STOP, call="op-1", op="op-1")
            write.assert_called_once_with(br.usage_file(run), br.REJECTED_STOP, "rejected", law=L[1], call="op-1", op="op-1")
            self.assertEqual(list(row), ["state", "stop", "reason", "why", "law", "call", "op", "at"])
            self.assertEqual((row["state"], row["reason"], row["why"], row["law"]), ("stop", br.REJECTED_STOP, "rejected", L[1]))
            self.assertRegex(row["stop"], r"^stop-[0-9a-f]{16}$")
            self.assertRegex(row["at"], r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d$")
            self.assertEqual(jsonl.read_strict(br.usage_file(run))[-1], row)
            self.assertEqual(br.run_stops(run), [row])
            with self.assertRaises(budget.RunStopped):                               # the budget's gate refuses every send
                prices = {"gpt-x": {"input_usd_per_million": 1.0, "cached_input_usd_per_million": 0.1, "output_usd_per_million": 10.0}}
                budget.Budget(br.usage_file(run), None, prices).reserve("gpt-x", 10, 10)
            with self.assertRaisesRegex(ValueError, "unknown stop reason"):
                br.stop_run(run, L[1], "why", "no_such_reason")
            self.assertEqual(br.run_stops(run), [row])                               # nothing written for an unknown reason

    def test_a_rejection_whose_execution_is_unknown_goes_to_reconcile(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], {"_outcome": "rejected_unknown"})
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            op = run.review_states[L[1]]["spec_op"]
            self.assertEqual(br.read_ops(run)[op]["state"], "unknown")
            self.assertEqual(br.run_stops(run), [])
            self.assertIn("no known outcome", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])))

    def test_an_answer_settled_at_its_reservation_is_judged_and_the_stop_holds_the_rest(self):
        """An answer whose charge could not be priced is settled at its reservation and writes the
        `unpriced` stop; the answer is judged and adopted like any other, its cost fields recorded with
        the operation; the stop refuses every later send of the run."""
        with rworld(kind="review", property_attempts=1) as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding()))
            script(fake, L[2], CLEAR)
            real = fake.send

            def unpriced(run_, rendered, call_dir, label, stop_fields=None):
                got = real(run_, rendered, call_dir, label, stop_fields)
                budget.write_stop(br.usage_file(run_), "unpriced", "the response reports no service tier", **(stop_fields or {}))
                return SimpleNamespace(**{**vars(got), "cost_usd": None, "cost_source": "reservation", "tier": None})
            with mock.patch.object(fake, "send", unpriced):
                self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
                self.assertEqual(review(run, ledger, L[2], persist), "stopped")
            self.assertEqual([x[0] for x in fake.sends], [L[1]])
            o = br.read_ops(run)[run.review_states[L[1]]["spec_op"]]
            self.assertEqual((o["state"], o["cost_usd"], o["cost_source"]), ("answered", None, "reservation"))
            self.assertNotIn("tier", o)
            self.assertEqual(br.own_status(run, ledger, L[1])["row"]["operation"], run.review_states[L[1]]["spec_op"])
            self.assertEqual([x["reason"] for x in br.run_stops(run)], ["unpriced"])
            self.assertTrue(any(x["kind"] == "unpriced" and "acknowledge" in x["clears"] for x in feedback.active_stops(run)))

    def test_a_failed_count_is_an_infrastructure_failure(self):
        """A call the transport refused before sending (its input tokens could not be counted) is not
        executed: the law's infrastructure count rises, and no finding, hole or row is written."""
        from harness.agents import session
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], session.CallRefused("x: its input tokens could not be counted, nothing was sent: HTTP 500"))
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            st = run.review_states[L[1]]
            self.assertEqual((br.read_ops(run)[st["spec_op"]]["state"], br.infra_failures(run, L[1]), st.get("property_failures", 0),
                              st.get("last")), ("not_executed", 1, 0, None))
            self.assertEqual(br.run_stops(run), [])

    def test_an_unsent_slot_asked_on_another_input_is_neither_failed_nor_counted(self):
        with rworld(kind="review", property_attempts=1) as (run, ledger, fake, persist):
            script(fake, L[1], "not_executed", CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            first = run.review_states[L[1]]["spec_op"]
            rewrite(N[1], "v2")
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            self.assertEqual(br.read_ops(run)[first]["state"], "not_executed")
            self.assertEqual(run.review_states[L[1]].get("property_failures", 0), 0)


class Judge(Base):
    """The status the kept response reports reaches the reviewer's checks; an answer the call marks
    invalid is spec_failed with the call's reason, never judged."""

    def outcome(self, **kw):
        from harness.agents import session
        return session.CallOutcome(**{"state": "answered", "text": "{}", "served_model": "m", "usage": {}, "cost_usd": 0.0,
                                      "response_path": None, "response_sha": "x", "usage_request": "q", **kw})

    def test_the_status_reaches_the_checks(self):
        seen = []

        class R:
            def judge(self, text, rendered, policy, status=None):
                seen.append(status)
                return {"problems": [], "findings": [], "holes": [], "disposition": "spec_clear"}
        br.judge_answer(R(), self.outcome(status="completed"), None, "strict")
        self.assertEqual(seen, ["completed"])

    def test_an_invalid_answer_is_failed_with_the_calls_reason(self):
        class R:
            def judge(self, *a, **k):
                raise AssertionError("an invalid answer is never judged")
        got = br.judge_answer(R(), self.outcome(status="incomplete", invalid="the response status is 'incomplete'"), None, "strict")
        self.assertEqual(got["disposition"], "spec_failed")
        self.assertIn("'incomplete'", got["problems"][0])


class Overloaded(Base):
    """A review call the API answers with a 503 saying it is overloaded did not run: through the real
    once-sent transport it ends `not_executed`, settled at zero, counted in the law's infrastructure
    count, never held for the operator's reconcile; the law's next review sends from a new slot. A 503
    that does not name the overload stays of unknown outcome and waits for the reconcile."""

    def send_through_transport(self, run, fake, reply):
        """The first call of the scripted reviewer goes through `session.call_once` and an HTTP opener
        answering `reply`; the later ones are the scripted reviewer's."""
        import dataclasses
        import os
        import tempfile
        import urllib.error
        from email.message import Message
        from harness.agents import openai_runner, session
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        prices = Path(tmp.name) / "prices.json"
        prices.write_text(json.dumps({"gpt-x": {"input_usd_per_million": 2.0, "cached_input_usd_per_million": 0.1,
                                                "output_usd_per_million": 10.0}}))
        opts = dataclasses.replace(run.opts, model_prices=prices, openai_budget_usd=5.0)
        saved = (openai_runner._urlopen, dict(budget._BUDGETS))
        budget._BUDGETS.clear()

        def restore():
            openai_runner._urlopen = saved[0]
            budget._BUDGETS.clear(); budget._BUDGETS.update(saved[1])
        self.addCleanup(restore)
        env = mock.patch.dict(os.environ, {"OPENAI_API_KEY": "test"})
        env.start()
        self.addCleanup(env.stop)
        status, body = reply

        class Body:
            def __init__(self):
                self.code, self.headers = status, Message()

            def read(self):
                return body

            def close(self):
                pass

        def opener(req, timeout):
            r = Body()
            raise urllib.error.HTTPError(req.full_url, status, "error", r.headers, r)
        openai_runner._urlopen = opener
        scripted, sent = fake.send, []

        def send(run_, rendered, call_dir, label, stop_fields=None):
            if sent:
                return scripted(run_, rendered, call_dir, label, stop_fields)
            sent.append(call_dir)
            return session.call_once(rendered.prompt, Path(call_dir), opts, model="gpt-x", effort="high", max_output_tokens=100,
                                     label=label, served_models=("gpt-x",), stop_fields=stop_fields)
        return mock.patch.object(fake, "send", send)

    OVERLOADED = json.dumps({"error": {"code": "server_is_overloaded", "message": "Our servers are currently overloaded.",
                                       "param": None, "type": "service_unavailable_error"}}).encode()

    def test_an_overloaded_answer_is_not_executed_and_the_next_review_takes_a_new_slot(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            with self.send_through_transport(run, fake, (503, self.OVERLOADED)):
                self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
                first = run.review_states[L[1]]["spec_op"]
                o = br.read_ops(run)[first]
                self.assertEqual(o["state"], "not_executed")
                self.assertIn("server_is_overloaded", o["detail"])
                self.assertEqual((br.infra_failures(run, L[1]), run.review_states[L[1]].get("property_failures", 0)), (1, 0))
                self.assertNotIn("no known outcome", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])) or "")
                self.assertEqual(br.run_stops(run), [])
                rows = [r for r in jsonl.read_strict(br.usage_file(run)) if r.get("request") == o["usage_request"]]
                self.assertEqual([(r["state"], r.get("cost_usd")) for r in rows], [("pending", None), ("settled", 0.0)])
                self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            second = run.review_states[L[1]]["spec_op"]
            self.assertNotEqual(second, first)
            self.assertEqual(br.read_ops(run)[first]["state"], "not_executed")

    def test_a_503_that_does_not_name_the_overload_waits_for_the_reconcile(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            with self.send_through_transport(run, fake, (503, b'{"error": {"message": "unavailable"}}')):
                self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            op = run.review_states[L[1]]["spec_op"]
            self.assertEqual(br.read_ops(run)[op]["state"], "unknown")
            self.assertIn("no known outcome", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])))
