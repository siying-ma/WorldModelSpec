"""The review check inside a candidate (H-B), with the scripted S-shaped reviewer: only a law that
holds a credential, an exemption or a finding result is reviewed; an unchanged dependency key passes with no render,
an unchanged request is carried with no call, a changed one is reviewed once under the candidate's
operation and must not regress; an answer that fails validation is asked again from a new slot, one
infrastructure failure, and the valid answer decides; a failed, unknown, unsent or foreign-model review
keeps the candidate from committing; a resumed initiator adopts its stored answer and never resends on
another input;
two initiators reaching one reader never share a slot; a review repair's target is reviewed whole."""
import copy
import json
import unittest

from harness.phases import behaviour_review as br
from harness.phases import candidate as cand
from harness.phases import spec_checks
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import live_rows, review, rworld, script
from scripts.tests.test_candidate import Base, Txn, files, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests import test_spec_checks as samples

COMPOSES_1 = [{"span": "o1", "rule": N[1], "map": {"v": "v"}, "as": "condition"}]


def v2(k: int, mark: str = "v2", **rec) -> cand.Change:
    return cand.Change("node", N[k], node_rec(N[k], **rec), files("node", N[k], mark))


def hb(run, ledger, changes, target=None, goal=None, initiator="repair:L-9:label:1", keep=False):
    """The review check's results on a candidate of `changes`; rolled back unless `keep`."""
    plans = {e.law: list(e.nodes) for e in ledger.entries.values()}
    hook = br.review_hook(run, ledger, br.prior(run, ledger), plans, target=target, goal=goal, initiator=initiator)
    t = Txn(run, hooks=(hook,))
    with t as txn:
        txn.apply(changes)
        results = [r for r in txn.verify() if r.check == "review_non_regression"]
        rows = br.read_rows(txn.view.review_evidence_file)
        staged = {law: rows.get(((txn.view.review_states.get(law) or {}).get("last") or {}).get("row")) for law in txn.review_touched}
        if not keep:
            txn.rollback("test")
    return {r.subject: r for r in results}, staged


class Scope(Base):

    def test_only_credentialed_laws_are_reviewed(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2], compositions=COMPOSES_1), N[3]: node_rec(N[3], compositions=COMPOSES_1)}
        with rworld(nodes, kind="labels") as (run, ledger, fake, persist):
            for k in (1, 2):
                script(fake, L[k], CLEAR)
                review(run, ledger, L[k], persist)
            sent = len(fake.sends)
            script(fake, L[1], CLEAR); script(fake, L[2], CLEAR)
            res, _ = hb(run, ledger, [v2(1)])
            self.assertEqual({k: r.status for k, r in res.items()}, {L[1]: "pass", L[2]: "pass", L[3]: "pass"})
            self.assertIn("no review credential before", res[L[3]].details[0])
            self.assertEqual(sorted(s[0] for s in fake.sends[sent:]), [L[1], L[2]])      # L-3 was never reviewed: no call

    def test_an_unchanged_dependency_key_passes_with_no_render(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            for k in (1, 3):
                script(fake, L[k], CLEAR)
                review(run, ledger, L[k], persist)
            renders = len(fake.renders)
            script(fake, L[1], CLEAR)
            res, _ = hb(run, ledger, [v2(1)], target=L[3])
            self.assertEqual(res[L[3]].status, "pass")
            self.assertIn("unchanged", res[L[3]].details[0])
            self.assertEqual([r[0] for r in fake.renders[renders:]], [L[1]])

    def test_an_unchanged_request_is_carried_with_no_call(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            sent = len(fake.sends)
            change = cand.Change("node", N[1], node_rec(N[1], narrowings=[{"span": "o1", "why": "w", "kind": "reading"}]),
                                 files("node", N[1], "v1"))       # the record changes, the rendered rules do not
            res, staged = hb(run, ledger, [change])
            self.assertEqual(res[L[1]].status, "pass")
            self.assertEqual(len(fake.sends), sent)
            row = staged[L[1]]
            self.assertEqual((row["kind"], row["disposition"]), ("carried", "spec_clear"))


class NonRegression(Base):

    def test_a_finding_laws_unassessed_targets_stay_listed_and_do_not_fail_it(self):
        """An affected law's review is preserved when its re-check finds nothing new on a changed rule part: a
        listed finding its re-check cannot confirm as assessed stays on the law's repair list."""
        for narrowed, want in ((False, "pass"), (True, "pass")):
            with self.subTest(narrowed=narrowed), rworld(kind="labels") as (run, ledger, fake, persist):
                original_prepare = fake.prepare

                def prepare(view, reading, ledger_, law, base):
                    rendered = original_prepare(view, reading, ledger_, law, base)
                    rendered.context.update(copy.deepcopy(samples.CTX), law_id=law)
                    return rendered

                def judge(text, rendered, policy, status=None):
                    a = json.loads(text)
                    problems = spec_checks.schema_problems(a) + spec_checks.answer_problems(a, rendered.context)
                    derived = spec_checks.derive(a, rendered.context)
                    return {**derived, "problems": problems,
                            "disposition": spec_checks.disposition(problems, derived, policy)}

                fake.prepare, fake.judge = prepare, judge
                old = samples.answer([samples.cond("c1"), samples.conduct(
                    quote="shall stop before entering the crosswalk", r=samples.rating("major_deviation"))])
                new = samples.answer([samples.cond("c1"), samples.conduct(
                    quote="shall stop" if narrowed else "shall stop before entering the crosswalk")])
                script(fake, L[1], old)
                self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
                script(fake, L[1], new)
                was = br.own_status(run, ledger, L[1])["row"]
                res, staged = hb(run, ledger, [v2(1)])
                self.assertEqual(res[L[1]].status, want, res[L[1]].details)
                row, keys = staged[L[1]], [f["key"] for f in was["findings"]]
                if narrowed:                      # the narrowed condition only overlaps the old span: not confirmed, kept
                    self.assertEqual((row["recheck"]["pending"], [f["key"] for f in row["findings"]]), (keys, keys))
                else:                             # rated full_match on the same words: resolved, off the list
                    self.assertEqual((row["recheck"]["resolved"], row["findings"]), (keys, []))

    def test_an_affected_finding_law_cannot_swap_findings_at_equal_count(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding("old")))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            before, sent = live_rows(run), len(fake.sends)
            script(fake, L[1], answer(finding("new")))
            # No repair target: another affected law used to be skipped because spec_finding
            # is not an acceptance credential. Its new finding must now roll back too.
            res, _ = hb(run, ledger, [v2(1)])
            self.assertEqual(res[L[1]].status, "fail")
            self.assertIn("new findings", res[L[1]].details[0])
            self.assertEqual(len(fake.sends), sent + 1)
            self.assertEqual(live_rows(run), before)

    def test_each_regression_fails_and_nothing_is_published(self):
        cases = {"clear to finding": ("strict", CLEAR, answer(finding()), "fail"),
                 "clear to incomplete": ("strict", CLEAR, answer(holes=[hole()]), "fail"),
                 "clear stays clear": ("strict", CLEAR, CLEAR, "pass"),
                 "conditional gains a hole": ("bounded", answer(holes=[hole("h1")]), answer(holes=[hole("h1"), hole("h2")]), "fail"),
                 "conditional keeps its holes": ("bounded", answer(holes=[hole("h1")]), answer(holes=[hole("h1")]), "pass"),
                 "conditional to clear": ("bounded", answer(holes=[hole("h1")]), CLEAR, "pass"),
                 "a failed answer asked again, then clear": ("bounded", CLEAR, (answer(problems=["a quote is not in the law"]), CLEAR),
                                                             "pass"),
                 "a failed answer asked again, then a finding": ("bounded", CLEAR, (answer(problems=["a quote is not in the law"]),
                                                                                    answer(finding())), "fail")}
        for why, (cov, before, after, want) in cases.items():
            with self.subTest(why), rworld(kind="labels", coverage=cov) as (run, ledger, fake, persist):
                script(fake, L[1], before)
                review(run, ledger, L[1], persist)
                rows = live_rows(run)
                script(fake, L[1], *(after if isinstance(after, tuple) else (after,)))
                res, _ = hb(run, ledger, [v2(1)])
                self.assertEqual(res[L[1]].status, want, res[L[1]].details)
                self.assertEqual(live_rows(run), rows)

    def test_an_exemption_must_stay(self):
        nodes = {N[1]: node_rec(N[1], permission=True)}
        with rworld(nodes, kind="labels") as (run, ledger, fake, persist):
            br.exempt_law(run, ledger, L[1], fake, persist, [])
            res, _ = hb(run, ledger, [v2(1, permission=True)])
            self.assertEqual(res[L[1]].status, "pass")
            res, _ = hb(run, ledger, [v2(1)])                                           # no longer a permission
            self.assertEqual(res[L[1]].status, "fail")

    def test_a_review_that_did_not_run_never_commits(self):
        for state in ("unknown", "not_executed", "wrong_model"):
            with self.subTest(state), rworld(kind="labels") as (run, ledger, fake, persist):
                script(fake, L[1], CLEAR)
                review(run, ledger, L[1], persist)
                script(fake, L[1], state)
                res, _ = hb(run, ledger, [v2(1)])
                self.assertEqual(res[L[1]].status, "unavailable")
                ops = {o: x for o, x in br.read_ops(run).items() if o.startswith("repair:")}
                self.assertEqual([x["state"] for x in ops.values()], [state])
                self.assertEqual(bool(br.run_stops(run)), state == "wrong_model")
                if state == "unknown":
                    self.assertIn("no known outcome", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])))


class Slots(Base):

    def test_a_resumed_initiator_adopts_its_answer_and_never_resends(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            script(fake, L[1], CLEAR)
            hb(run, ledger, [v2(1)], initiator="repair:L-5:label:1")                     # answered, then rolled back
            sent = len(fake.sends)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-5:label:1")            # the same attempt resumed
            self.assertEqual((res[L[1]].status, len(fake.sends)), ("pass", sent))
            res, _ = hb(run, ledger, [v2(1, "v3")], initiator="repair:L-5:label:1")       # its input changed
            self.assertEqual(res[L[1]].status, "fail")
            self.assertIn("never resent", res[L[1]].details[0])
            self.assertEqual(len(fake.sends), sent)
            op = br.op_id("repair:L-5:label:1", L[1])
            self.assertEqual(br.read_ops(run)[op]["state"], "failed")

    def test_a_resumed_initiator_adopts_the_valid_answer_asked_after_an_invalid_one(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            script(fake, L[1], answer(problems=["a quote is not in the law"]), CLEAR)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-5:label:1")
            op = br.op_id("repair:L-5:label:1", L[1])
            self.assertEqual((res[L[1]].status, br.read_ops(run)[op]["state"], br.infra_failures(run, L[1])), ("pass", "failed", 1))
            sent = len(fake.sends)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-5:label:1")            # the same attempt resumed
            self.assertEqual((res[L[1]].status, len(fake.sends), br.infra_failures(run, L[1])), ("pass", sent, 1))
            self.assertEqual(br.read_ops(run)[op + "|r1"]["state"], "answered")

    def test_two_initiators_reaching_one_reader_never_collide(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            script(fake, L[1], CLEAR, CLEAR)
            hb(run, ledger, [v2(1)], initiator="repair:L-2:label:1")
            res, _ = hb(run, ledger, [v2(1, "v3")], initiator="repair:L-3:review:1")
            self.assertEqual(res[L[1]].status, "pass")
            ops = sorted(o for o in br.read_ops(run) if o.startswith("repair:"))
            self.assertEqual(ops, [br.op_id("repair:L-2:label:1", L[1]), br.op_id("repair:L-3:review:1", L[1])])
            self.assertEqual({br.read_ops(run)[o]["state"] for o in ops}, {"answered"})


class Target(Base):
    """A review repair's target: reviewed whole, its goal a fresh review with no finding."""

    def test_the_goal(self):
        """The target's re-check is anchored on its review's items: the listed finding resolved and nothing new on the
        changed rule part is the goal; the finding still flagged, or a new hole on the changed part, is not."""
        from scripts.tests.test_review_only_closure import anchoring, spec_answer, spec_finding
        cases = {"cleared": ("strict", spec_answer(L[1]), "pass"), "still a finding": ("strict", spec_answer(L[1], spec_finding(L[1], "f2")), "fail"),
                 "bounded, a new hole": ("bounded", {**spec_answer(L[1]), "holes": [hole("h1")]}, "fail"),
                 "strict, a hole": ("strict", {**spec_answer(L[1]), "holes": [hole("h1")]}, "fail")}
        for why, (cov, after, want) in cases.items():
            with self.subTest(why), rworld(kind="labels", coverage=cov) as (run, ledger, fake, persist):
                anchoring(fake)
                script(fake, L[1], spec_answer(L[1], spec_finding(L[1], "f1")))
                self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
                script(fake, L[1], after)
                res, _ = hb(run, ledger, [v2(1)], target=L[1], goal="finding", initiator="repair:L-1:review:1")
                self.assertEqual(res[L[1]].status, want, res[L[1]].details)

    def test_an_unchanged_request_never_clears_a_finding(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding()))
            review(run, ledger, L[1], persist)
            sent = len(fake.sends)
            change = cand.Change("node", N[1], node_rec(N[1], narrowings=[{"span": "o1", "why": "w", "kind": "reading"}]),
                                 files("node", N[1], "v1"))
            res, _ = hb(run, ledger, [change], target=L[1], goal="finding", initiator="repair:L-1:review:1")
            self.assertEqual((res[L[1]].status, len(fake.sends)), ("fail", sent))

    def test_the_initiator_names_the_operations(self):
        """A repair names its attempt (`review_repair.initiator`); without one the candidate does."""
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding()))
            review(run, ledger, L[1], persist)
            script(fake, L[1], CLEAR, CLEAR)
            hb(run, ledger, [v2(1)], target=L[1], goal="finding", initiator=f"repair:{L[1]}:label:1")
            self.assertIn(br.op_id(f"repair:{L[1]}:label:1", L[1]), br.read_ops(run))
            hb(run, ledger, [v2(1)], target=L[1], goal="finding", initiator=None)
            self.assertTrue(any(op.startswith("candidate:") for op in br.read_ops(run)), sorted(br.read_ops(run)))


if __name__ == "__main__":
    unittest.main()
