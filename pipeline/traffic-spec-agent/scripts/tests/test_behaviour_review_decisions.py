"""The operator's decisions on the spec review's deterministic part, with the scripted S-shaped
reviewer (no model, no Lean):

- the run-wide send gate in the usage file and `review_decide acknowledge`: one persisted stop
  confirmed at a time, bound to its record, idempotent, refused while a call's outcome is unknown or
  kept evidence is lost, changing nothing else, followed by the launch checks;
- a reached exemption carries no review condition, is listed per reader, and invalidates the reader
  when it no longer holds; an `spec_conditional` is carried;
- a finding is repaired before the labels, and spent repairs are reported with both sides;
- the Core digest names Core's files by their fixed logical names, so every copy of one Core keys alike."""
import hashlib
import json
import shutil
import tempfile
import threading
import time
from dataclasses import replace
from pathlib import Path
from unittest import mock

from harness import loop
from harness.__main__ import Cli
from harness.model import nodeid
from harness.phases import behaviour_review as br
from harness.phases import candidate as cand
from harness.phases import label_repair, review_repair
from harness.store.gaps import GapLedger
from harness.store import budget, jsonl, paths
from harness.store.budget import AcknowledgeRefused, BudgetPaused, RunStopped
from harness.tools import handoff
from scripts.tests import fake_reviewer
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import CODE, labelled, review, rworld, script
from scripts.tests.test_candidate import Base, files, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import set_verdict


def usage(run) -> Path:
    return run.dir / "usage.jsonl"


def usage_bytes(run) -> bytes:
    return usage(run).read_bytes() if usage(run).exists() else b""


def record(tmp: Path, run, stop_id: str, **over) -> Path:
    f = tmp / f"ack-{stop_id}-{len(list(tmp.iterdir()))}.json"
    f.write_text(json.dumps({"run_id": run.opts.run_id, "stop": stop_id, "decision": "acknowledge",
                             "reason": "the run's reviewer configuration and the call's spend were checked", **over}))
    return f


def a_budget(run, **limits) -> budget.Budget:
    """Another holder of the run's budget (another process's, as far as the run's lock is concerned)."""
    return budget.Budget(usage(run), limits.get("openai"), {"m": {"input_usd_per_million": 1.0, "cached_input_usd_per_million": 0.0,
                                                                  "output_usd_per_million": 1.0}},
                         claude_limit_usd=limits.get("claude"), total_limit_usd=limits.get("total"))


class Gate(Base):
    """The send gate is the usage file's, under the run's lock, for every role."""

    def test_a_wrong_model_stops_every_role_until_acknowledged(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], "wrong_model")
            self.assertEqual(review(run, ledger, L[1], persist), "stopped")
            stops = br.run_stops(run)
            self.assertEqual([(s["reason"], s["law"]) for s in stops], [("wrong_model", L[1])])
            op = run.review_states[L[1]]["spec_op"]
            self.assertEqual((stops[0]["call"], br.read_ops(run)[op]["state"]), (op, "wrong_model"))
            b = a_budget(run)
            for label in ("iter-001/plan/batch:L1", "iter-001/code/node:L1", "/aggregates/verify_x:L1", "/review/spec_L1:x"):
                with self.subTest(role=label), self.assertRaisesRegex(RunStopped, stops[0]["stop"]):
                    b.reserve_session("m", 1.0, label)
            with self.assertRaises(RunStopped):
                b.reserve("m", 30, 10, "/review/spec_L1:y")
            self.assertTrue(issubclass(RunStopped, budget.RunPaused))         # the run pauses, as at a spent limit,
            self.assertFalse(issubclass(RunStopped, BudgetPaused))           # and is never reported as one
            self.assertEqual(budget.fold(jsonl.read_strict(usage(run)))[0], {"openai": 0.0, "anthropic": 0.0})   # a stop is no spend

    def test_a_settlement_and_its_stop_are_one_step_for_every_other_holder(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            mine, other = a_budget(run), a_budget(run)
            token = mine.reserve_session("m", 1.0, "/review/spec_L1:x")
            real = jsonl.append_atomic
            wrote, seen = threading.Event(), {}

            def slow(path, row):
                real(path, row)
                if row.get("state") == "settled":
                    wrote.set()
                    time.sleep(0.4)                                     # the stop row comes after, inside the same hold

            def reserve_meanwhile():
                wrote.wait(5)
                try:
                    other.reserve_session("m", 1.0, "iter-001/plan/batch:L1")
                    seen["got"] = "reserved"
                except RunStopped:
                    seen["got"] = "stopped"
            t = threading.Thread(target=reserve_meanwhile)
            t.start()
            with mock.patch.object(budget.jsonl, "append_atomic", slow):
                mine.settle(token, budget.usage_row("/review/spec_L1:x", "anthropic", "m", None, {}, 0.5),
                            stop=budget.stop_row("wrong_channel", "the session ran on another channel", law=L[1]))
            t.join(5)
            self.assertEqual(seen.get("got"), "stopped")
            rows = jsonl.read_strict(usage(run))
            self.assertEqual([r["state"] for r in rows], ["pending", "settled", "stop"])


class Acknowledge(Base):
    """`review_decide acknowledge` confirms one persisted stop, and nothing else."""

    def setUp(self):
        super().setUp()
        self.tmp = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.tmp)
        p = mock.patch.object(handoff, "code_digest", lambda: CODE["code"])
        p.start()
        self.addCleanup(p.stop)

    def stopped(self, run, ledger, fake, persist, law=L[1]):
        """A review call of `law` answered by another model (its answer kept in the call's directory)."""
        script(fake, law, "wrong_model")
        self.assertEqual(review(run, ledger, law, persist), "stopped")
        return br.run_stops(run)[-1]["stop"]

    def test_the_record_binds_the_run_the_stop_and_the_decision(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            sid = self.stopped(run, ledger, fake, persist)
            before = usage_bytes(run)
            for over in ({"run_id": "another"}, {"stop": "stop-other"}, {"decision": "redraft"}, {"reason": ""}):
                with self.subTest(over), self.assertRaisesRegex(AcknowledgeRefused, "does not bind"):
                    br.acknowledge(run, sid, record(self.tmp, run, sid, **over))
            with self.assertRaisesRegex(AcknowledgeRefused, "holds no stop"):
                br.acknowledge(run, "stop-nonesuch", record(self.tmp, run, "stop-nonesuch"))
            bad = self.tmp / "bad.json"; bad.write_text("[1]")
            with self.assertRaisesRegex(ValueError, "not a JSON object"):
                br.acknowledge(run, sid, bad)
            self.assertEqual(usage_bytes(run), before)                       # nothing written

    def test_idempotent_on_its_record_and_refused_on_another(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            sid = self.stopped(run, ledger, fake, persist)
            rec = record(self.tmp, run, sid)
            first = br.acknowledge(run, sid, rec)
            self.assertEqual((first["again"], first["open"]), (False, []))
            after = usage_bytes(run)
            again = br.acknowledge(run, sid, rec)
            self.assertTrue(again["again"])
            self.assertEqual(usage_bytes(run), after)                        # the same record changes nothing
            with self.assertRaisesRegex(AcknowledgeRefused, "another record"):
                br.acknowledge(run, sid, record(self.tmp, run, sid, reason="a different account of it"))
            self.assertEqual(usage_bytes(run), after)
            rows = jsonl.read_strict(usage(run))
            self.assertEqual([r["state"] for r in rows if r.get("stop") == sid], ["stop", "acknowledged"])   # the stop is kept

    def test_an_unknown_outcome_is_reconciled_first(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[2], "unknown")
            self.assertEqual(review(run, ledger, L[2], persist), "unavailable")
            op = run.review_states[L[2]]["spec_op"]
            sid = self.stopped(run, ledger, fake, persist)
            before = usage_bytes(run)
            with self.assertRaisesRegex(AcknowledgeRefused, "reconcile first"):
                br.acknowledge(run, sid, record(self.tmp, run, sid))
            self.assertEqual(usage_bytes(run), before)                       # nothing released or known
            jsonl.append_atomic(usage(run), {"request": "q1", "state": "pending", "label": "/review/spec_other:z", "vendor": "openai",
                                             "model": "m", "reserved_usd": 1.0})
            self.assertEqual(br.reconcile(run, op, False), "not_executed")
            persist()
            with self.assertRaisesRegex(AcknowledgeRefused, r"request q1 .*no known outcome"):
                br.acknowledge(run, sid, record(self.tmp, run, sid))     # another reviewer request still unknown
            jsonl.append_atomic(usage(run), {"request": "q1", "state": "settled", "label": "/review/spec_other:z", "vendor": "openai",
                                             "cost_usd": 0.4})
            self.assertFalse(br.acknowledge(run, sid, record(self.tmp, run, sid))["again"])

    def test_one_stop_at_a_time_and_nothing_else_changes(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            first = self.stopped(run, ledger, fake, persist, L[1])
            second = br.stop_run(run, L[2], "a cost beyond its reservation", "bound_violated")["stop"]
            st_before = json.dumps(run.review_states, sort_keys=True)
            spend = budget.fold(jsonl.read_strict(usage(run)))[0]
            cfg = br.config(run)
            out = br.acknowledge(run, first, record(self.tmp, run, first))
            self.assertEqual(out["open"], [second])
            self.assertTrue(any(second in c for c in out["checks"]))         # the other stop is reported, and still stops
            with self.assertRaisesRegex(RunStopped, second):
                a_budget(run).reserve_session("m", 1.0, "iter-001/plan/batch:L1")
            self.assertEqual(review(run, ledger, L[1], persist), "stopped")
            self.assertEqual((json.dumps(run.review_states, sort_keys=True), budget.fold(jsonl.read_strict(usage(run)))[0], br.config(run)),
                             (st_before, spend, cfg))                        # no count, spend, limit, model or reviewer changed
            br.acknowledge(run, second, record(self.tmp, run, second))
            a_budget(run).reserve_session("m", 1.0, "iter-001/plan/batch:L1")
            stopped_op = run.review_states[L[1]]["spec_op"]
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")  # a new slot, never the stopped one again
            self.assertEqual((len(fake.sends), run.review_states[L[1]]["spec_calls"]), (2, 2))
            self.assertEqual(br.read_ops(run)[stopped_op]["state"], "wrong_model")   # settled, unused

    def test_a_lost_answer_needs_a_real_recovery(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            kept = run.dir / br.read_ops(run)[run.review_states[L[1]]["spec_op"]]["response_path"]
            sid = self.stopped(run, ledger, fake, persist, L[2])
            saved = kept.read_bytes()
            kept.unlink()
            with self.assertRaisesRegex(AcknowledgeRefused, "real recovery"):
                br.acknowledge(run, sid, record(self.tmp, run, sid))
            kept.write_bytes(saved)
            br.acknowledge(run, sid, record(self.tmp, run, sid))
        with rworld(kind="review") as (run, ledger, fake, persist):
            f = run.dir / "review" / "answer.json"; f.parent.mkdir(parents=True, exist_ok=True); f.write_text("{}")
            sha = hashlib.sha256(b"{}").hexdigest()
            f.write_text("{\"changed\": 1}")
            sid = br.stop_run(run, L[1], "its kept answer does not match its digest", "response_missing",
                              response="review/answer.json", response_sha=sha)["stop"]
            with self.assertRaisesRegex(AcknowledgeRefused, "not the one recorded"):
                br.acknowledge(run, sid, record(self.tmp, run, sid))
            f.write_text("{}")
            self.assertEqual(br.acknowledge(run, sid, record(self.tmp, run, sid))["checks"], [])

    def test_the_launch_checks_run_again_and_a_spent_limit_stays_spent(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            sid = self.stopped(run, ledger, fake, persist)
            jsonl.append_atomic(usage(run), {"label": "iter-001/plan/batch:L1", "vendor": "anthropic", "state": "settled", "cost_usd": 5.0})
            run.opts = replace(run.opts, total_budget_usd=5.0)
            fake_reviewer.install("fake-v2")                                 # another implementation than the run fixed
            out = br.acknowledge(run, sid, record(self.tmp, run, sid))
            self.assertTrue(any("raises no limit" in c for c in out["checks"]), out["checks"])
            self.assertTrue(any(c.startswith("reviewer:") and "another implementation" in c for c in out["checks"]))
            with self.assertRaises(BudgetPaused) as e:
                a_budget(run, total=5.0).reserve_session("m", 1.0, "iter-001/plan/batch:L1")
            self.assertNotIsInstance(e.exception, RunStopped)               # the stop is confirmed; the limit is not raised

    def test_the_acknowledgement_reports_every_other_stop_still_active(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            sid = self.stopped(run, ledger, fake, persist)
            pauses = run.dir / "shared_failure_pauses.jsonl"
            jsonl.append_atomic(pauses, {"iteration": 1, "signatures": ["<node>: a check failed"], "occurrences": {}, "spent_usd": {}})
            before = pauses.read_bytes()
            out = br.acknowledge(run, sid, record(self.tmp, run, sid))
            self.assertEqual(out["open"], [])                                # its own stop is confirmed
            self.assertTrue(any(c.startswith("stop `defect-1` (paused_defect) is still active") for c in out["checks"]), out["checks"])
            self.assertEqual(pauses.read_bytes(), before)                    # the pause is not answered by it

    def test_a_transition_waits_for_the_acknowledgement(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            sid = self.stopped(run, ledger, fake, persist)
            self.assertTrue(any(sid in x for x in br.transition_refusals({}, run.dir)))
            br.acknowledge(run, sid, record(self.tmp, run, sid))
            self.assertEqual(br.transition_refusals({}, run.dir), [])

    def test_the_command_refuses_what_it_does_not_decide(self):
        self.assertEqual(Cli().review_decide("r", "-", "limits", stop="s", record="f"), 1)
        self.assertEqual(Cli().review_decide("r", "L-1", "acknowledge", stop="s", record="f"), 1)
        self.assertEqual(Cli().review_decide("r", "-", "acknowledge", stop="", record="f"), 1)


class Dependencies(Base):
    """A reached exemption carries no condition and is listed; it holds its reader when it lapses."""

    def nodes(self):
        on = lambda *ks: [{"span": f"o{k}", "rule": N[k], "map": {"v": "v"}, "as": "condition"} for k in ks]
        return {N[1]: node_rec(N[1]), N[2]: node_rec(N[2], permission=True), N[3]: node_rec(N[3]),
                N[4]: node_rec(N[4], compositions=on(1, 2, 3)), N[5]: node_rec(N[5], compositions=on(1, 2))}

    def test_no_condition_listed_per_reader_and_real_conditions_still_carried(self):
        with rworld(self.nodes(), kind="review", coverage="bounded") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            br.exempt_law(run, ledger, L[2], fake, persist, [])
            script(fake, L[3], answer(holes=[hole()]))
            self.assertEqual(review(run, ledger, L[3], persist), "spec_conditional")
            for k in (4, 5):
                script(fake, L[k], CLEAR)
                self.assertEqual(review(run, ledger, L[k], persist), "spec_clear")
            s4, s5 = br.status(run, ledger, L[4]), br.status(run, ledger, L[5])
            self.assertEqual((s4["ok"], s4["strict"], s4["inherited_from"]), (True, False, [L[3]]))
            self.assertEqual((s5["ok"], s5["strict"], s5["inherited_from"]), (True, True, []))
            want = {(L[2], "not_applicable_permission", run.review_states[L[2]]["certificate"]["row"])}
            for x in (s4, s5):
                self.assertEqual({(d["law"], d["type"], d["credential"]) for d in x["exemption_dependencies"]}, want)
            loop.accept_ready(run, replace(run.opts, label_repair=False), ledger, None, [])
            self.assertNotIn("review_condition", run.review_states[L[5]])
            self.assertEqual(run.review_states[L[4]]["review_condition"], {"inherited_from": [L[3]]})
            self.assertTrue({N[1], N[2]} <= set(br.own_status(run, ledger, L[5])["row"]["closure"]))

    def test_a_lapsed_exemption_holds_its_reader(self):
        with rworld(self.nodes(), kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            br.exempt_law(run, ledger, L[2], fake, persist, [])
            script(fake, L[5], CLEAR, CLEAR)
            review(run, ledger, L[5], persist)
            self.assertTrue(br.status(run, ledger, L[5])["ok"])
            rel = nodeid.rule_path(N[2])
            (paths.LIBRARY / rel).write_text(files("node", N[2], "v2")[rel])        # the exempt law's rule changes
            self.assertEqual(br.status(run, ledger, L[5])["class"], "stale")
            self.assertEqual(br.own_status(run, ledger, L[2])["class"], "stale")
            self.assertEqual(review(run, ledger, L[5], persist), "spec_clear")         # its own review made again
            s = br.status(run, ledger, L[5])
            self.assertEqual((s["ok"], s["class"], s["waits"]), (False, "dependency_unreviewed", L[2]))


class Order(Base):
    """One repair per law, on one counter, on the line the run's training-data table fixes: a law with
    training data has its finding repaired together with its labels (the joint line); spent, the law
    is held for the operator."""

    def test_a_finding_is_repaired_with_the_labels(self):
        with labelled(first={L[5]: answer(finding())}) as (run, ledger, training, by_id, fake, persist):
            self.assertEqual(br.own_status(run, ledger, L[5])["class"], "spec_finding")
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "joint")
            self.assertIn(L[5], label_repair.awaiting(run, ledger))
            self.assertEqual(br.work(run, ledger)["repair"], [L[5]])
            from harness.phases import feedback
            self.assertIn(L[5], feedback.pending_lists(run, ledger)["review_repair"])

    def test_a_law_without_training_data_is_never_label_checked(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            self.assertIsNone(review_repair.line_of(run, ledger, L[2]))              # no repair line: accepted on its review
            self.assertNotIn(L[2], loop.label_ready(run, ledger))

    def test_spent_repairs_hold_the_law(self):
        with labelled(first={L[5]: answer(finding())}) as (run, ledger, training, by_id, fake, persist):
            run.label_states[L[5]]["repairs"] = review_repair.attempt_limit(run, L[5])
            sends, to_user = len(fake.sends), []
            label_repair.run_repairs(run, ledger, training, by_id, [], label_repair.ontology.load(run.opts.ontology),
                                     GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user)
            self.assertEqual((ledger.entries[L[5]].state, ledger.entries[L[5]].gaps), ("blocked", [f"decision:{L[5]}"]))
            self.assertTrue(any(x.startswith(f"`{L[5]}`: its repairs are spent") for x in to_user), to_user)
            self.assertEqual(len(fake.sends), sends)                                   # nothing asked

    def test_spent_repairs_hold_the_law_after_one_the_run_wide_count_no_longer_funds(self):
        """The run's repair count spent at an earlier law's turn ends no pass: a later law whose own
        attempts are spent is still held, so it is no label work that keeps the stage from stopping."""
        with labelled(first={L[5]: answer(finding())}) as (run, ledger, training, by_id, fake, persist):
            run.label_states[L[5]]["repairs"] = review_repair.attempt_limit(run, L[5])
            awaits = label_repair.awaits
            to_user = []
            with mock.patch.object(run.opts, "label_repair_budget", 0), \
                    mock.patch.object(label_repair, "awaits", lambda run_, led, law, scope: law == L[3] or awaits(run_, led, law, scope)):
                label_repair.run_repairs(run, ledger, training, by_id, [], label_repair.ontology.load(run.opts.ontology),
                                         GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user)
                self.assertNotIn(L[5], loop.label_work(run, replace(run.opts, label_repair=True), ledger))
            self.assertTrue(any(x.startswith(f"`{L[3]}`: the run's label repair budget (0) is spent") for x in to_user), to_user)
            self.assertEqual(ledger.entries[L[5]].state, "blocked")

    def test_a_law_waiting_for_its_review_is_not_checked_again_until_the_review_allows_it(self):
        """A law routed to wait for its review is label-checked again only once its review lets it be
        accepted: before that, a check on the same nodes could only route it there again."""
        with labelled(first={L[5]: answer(finding())}) as (run, ledger, training, by_id, fake, persist):
            set_verdict(training, "r5a", N[5], "compliant"); set_verdict(training, "r5b", N[5], "violated")
            run.label_states.pop(L[5], None)
            self.assertEqual(loop.label_route(run, ledger, training, [])[L[5]], "awaiting_review")
            self.assertNotIn(L[5], loop.label_ready(run, ledger))
            self.assertNotIn(L[5], loop.label_route(run, ledger, training, []))
            ready = br.ready
            with mock.patch.object(br, "ready", lambda run_, led, law: law == L[5] or ready(run_, led, law)):   # its review now allows it
                self.assertIn(L[5], loop.label_ready(run, ledger))


class CoreDigest(Base):
    """Core is named by its logical names, wherever the library lies."""

    def old(self, core: Path) -> str:
        h = hashlib.sha256()
        for p in sorted(core.rglob("*.lean")):
            if p.is_file():
                h.update(str(p.relative_to(paths.REPO) if p.is_relative_to(paths.REPO) else p).encode()); h.update(p.read_bytes())
        return h.hexdigest()[:24]

    def test_production_candidate_and_moved_copies_key_alike(self):
        prod = paths.CORE
        self.assertEqual(loop.core_digest(), self.old(prod))                       # the production value is unchanged
        with tempfile.TemporaryDirectory() as t:
            cand_core = Path(t) / "results" / "r" / "iter-001" / "candidate" / "x" / "tree" / "library" / "TrafficSpec" / "Core"
            moved = Path(t) / "elsewhere" / "checkout" / "library" / "TrafficSpec" / "Core"
            for d in (cand_core, moved):
                shutil.copytree(prod, d)
            want = loop.core_digest(prod)
            self.assertNotEqual(self.old(cand_core), want)                           # the defect: the location entered the key
            self.assertEqual((loop.core_digest(cand_core), loop.core_digest(moved)), (want, want))
            with paths.at_library(cand_core.parent.parent):
                self.assertEqual(loop.core_digest(), want)
            f = sorted(moved.rglob("*.lean"))[0]
            text = f.read_bytes()
            f.write_bytes(text + b"\n-- changed\n")
            self.assertNotEqual(loop.core_digest(moved), want)                        # content
            f.write_bytes(text)
            self.assertEqual(loop.core_digest(moved), want)
            extra = moved / "Extra.lean"
            extra.write_text("-- added\n")
            self.assertNotEqual(loop.core_digest(moved), want)                        # a file added
            extra.unlink()
            self.assertEqual(loop.core_digest(moved), want)
            f.unlink()
            self.assertNotEqual(loop.core_digest(moved), want)                        # a file deleted
            f.write_bytes(text)
            renamed = f.with_name("Renamed_" + f.name)
            f.rename(renamed)
            self.assertNotEqual(loop.core_digest(moved), want)                        # a file renamed
            renamed.rename(f)
            self.assertEqual(loop.core_digest(moved), want)                           # restored: the same key

    def test_a_review_key_is_the_same_inside_a_candidate(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            want = br.own_status(run, ledger, L[1])["row"]["check_key"]
            with cand.SCHEDULING.pause(timeout=60):
                txn = cand.Candidate.open(run, hooks=())
                try:
                    self.assertFalse(hasattr(txn.view, "review_base"))
                    production = paths.CORE
                    with txn.inside():
                        self.assertNotEqual(paths.CORE, production)                  # the candidate's copy is in force
                        s = br.own_status(txn.view, txn.ledger, L[1])
                        self.assertEqual(loop.semantic_inputs(txn.view.opts)["core"], loop.semantic_inputs(run.opts)["core"])
                finally:
                    txn.close("test")
            self.assertEqual((s["ok"], s["row"]["check_key"]), (True, want))
