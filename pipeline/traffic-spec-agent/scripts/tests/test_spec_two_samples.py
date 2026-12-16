"""The review of a law in two samples and the finite re-check after a repair.

- Two samples (`spec_checks.combine_samples`): the first answer's findings the second, anchored on it, flags at
  the same item and dimension (or the same added-condition id) are the review's findings; every other
  finding of either sample is a `single_sample` note naming its sample; a hole is kept only when both hold
  it (same kind on the same item, same key, or the same kind on an overlapping span); the disposition is
  computed from what is kept.
- The review stage (`behaviour_review.review_law` with a reviewer of two samples): the first sample plain,
  the second anchored on the first answer, both recorded in the row under the slots `|s0` and `|s1`; a
  second sample that fails validation or is not sent leaves the review incomplete (no row, one
  infrastructure failure) and is asked again from a new slot, the first answer adopted; both calls carry
  the reviewer's budget role, and the run's budget reserves and counts each.
- The re-check (`behaviour_review.recheck`, `after_recheck`): each listed finding resolved, reviewed or not
  assessed; a finding or hole on a changed rule part that is no listed finding a regression, but under the
  bounded policy a hole an `spec_conditional` credential may carry (a located and explained cannot_rate or
  ungrounded hole) a note; everything else a note; the repair list never grows. A finding or hole on an item
  the row already rated a deviation or a hole (a finding, a hole or a note of any sample, read by the ids the
  anchored re-check shares with the row) is pre-existing, a note, even on a changed part; one on an item the
  row rated no deviation, or new in the re-check, or of a re-check not anchored, is judged by its place.
  Beside the item's ids: an entry on the words and distinction of a difference the row rated (a listed finding
  the re-check resolves included) is pre-existing under any id; so is one on a condition a still-listed added
  condition is rated as; one in the item of a finding an earlier re-check resolved (`resolved_findings`) is
  never pre-existing. A second sample holds a new added condition only at its path.
- Changed rule parts (`spec_render.changed_parts`): a rule edit, a new path, an unchanged rule, a changed head,
  a concept body, a parameter value, a reference to a changed rule; for a re-check
  (`behaviour_review.changed_parts`) a changed head alone changes no path.
- The re-check in a repair: a finding a reader's or the target's re-check reports off the changed part is a
  note and keeps the candidate, on the label line and on the review line.
- A regression confirmed (`behaviour_review.recheck_second`, `confirm_regressions`): with a reviewer of two
  samples, a re-check whose first sample reports a regression asks a second sample of the same request under
  the slot `|s1`; a regression both hold rolls the candidate back, one only the first holds is a note and the
  candidate is kept; no regression, no second call; a resumed repair adopts the stored second answer; an
  answer of either sample that fails validation is no re-check: its slot is failed, one infrastructure
  failure counted, and the same request asked again from a new slot, the valid answer deciding as usual;
  past the infrastructure limit the repair is unavailable, uncharged, and the law held; a located cannot_rate
  or ungrounded hole on the changed part is a note and keeps the candidate, while a gap hole or a deviation
  both samples hold there rolls it back.
- A pre-existing deviation in an affected law's preservation re-check: a reader whose review kept a deviation
  on an item as a one-sample note keeps the repair when its re-check finds it again on the changed part; the
  same deviation on an item its review found clear, held by both samples, rolls the repair back.
No model, no Lean: the reviewer is the scripted stand-in (`fake_reviewer`), offering an anchored re-review
where a test needs one."""
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import label_repair, review_repair, spec_checks, spec_render
from harness.store import budget
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import labelled, live_rows, review, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_review_only_closure import anchoring, closing, repairs, spec_answer, spec_finding, without_data

LAW = "L-1"
A1, A2, A3 = [LAW, 0, 10], [LAW, 20, 30], [LAW, 40, 50]


def f(key, condition="C1", item="condition", at=A1, rule="R", path="obl", **kw):
    return {"key": key, "kind": "deviation", "item": item, "obligation": "O1", "condition": condition, "at": at,
            "location": {"rule": rule, "path": path}, "related_locations": [], "distinction_changed": "action", **kw}


def x(key, xid, rule="R", path="obl"):
    return {"key": key, "kind": "added_condition", "item": "extra", "extra": xid, "target": None, "obligation": None, "condition": None,
            "location": {"rule": rule, "path": path}, "related_locations": [], "distinction_changed": "action", "effect": "narrows"}


def h(key, condition="C2", at=A2, kind="cannot_rate", rule="R", path="obl"):
    return {"key": key, "kind": kind, "item": "condition", "obligation": "O1", "condition": condition, "at": at, "reason": "open",
            "location": {"rule": rule, "path": path}, "related_locations": []}


def ctx(sha="A0", extras=("x1",)):
    """A context anchored on the answer `sha`: its obligation O1 with conditions C1-C3 on fixed spans."""
    return {"law_id": LAW, "earlier": {"answer_sha": sha, "dropped": [], "rule_extra_conditions": [{"id": i} for i in extras],
                                       "obligations": [{"id": "O1", "at": A1, "conditions": [{"id": "C1", "at": A1}, {"id": "C2", "at": A2},
                                                                                            {"id": "C3", "at": A3}]}]}}


def answer2(ratings=None, withdrawn=(), extras=("x1",)):
    """A second answer giving O1 again with the conditions rated (`ratings`: id → rating)."""
    r = {"C1": "full_match", "C2": "full_match", "C3": "full_match", **(ratings or {})}
    return {"obligations": [{"id": "O1", "combination": {"rating": "full_match"},
                             "conditions": [{"id": c, "rating": v} for c, v in r.items() if c not in withdrawn]}],
            "rule_extra_conditions": [{"id": i} for i in extras], "withdrawn": [{"item": "condition", "obligation": "O1", "condition": c,
                                                                                "reason": "r"} for c in withdrawn]}


class Combine(unittest.TestCase):

    def first(self, findings=(), holes=()):
        return {"answer_sha": "A0", "assessed": 3, "findings": list(findings), "holes": list(holes)}

    def test_an_agreed_finding_is_kept_and_single_findings_are_notes(self):
        first = self.first([f("a", "C1"), f("b", "C2", at=A2), x("e", "x1")])
        second = {"findings": [f("a2", "C1"), x("e2", "x1"), f("z", "C3", at=A3)], "holes": []}
        got = spec_checks.combine_samples(first, second, answer2({"C1": "major_deviation", "C3": "major_deviation"}), ctx(), "bounded")
        self.assertEqual([g["key"] for g in got["findings"]], ["a", "e"])           # the first's, in its form
        self.assertEqual(sorted(got["agreed"]), ["a", "e"])
        self.assertEqual(sorted((n["key"], n["sample"], n["entry"], n["why"]) for n in got["notes"]),
                         [("b", 0, "finding", "single_sample"), ("z", 1, "finding", "single_sample")])
        self.assertEqual(got["notes"][0]["location"], {"rule": "R", "path": "obl"})  # the whole row is kept
        self.assertEqual(got["disposition"], "spec_finding")

    def test_an_item_the_second_withdraws_or_cannot_rate_agrees_with_nothing(self):
        first = self.first([f("a", "C1"), f("b", "C2", at=A2)])
        got = spec_checks.combine_samples(first, {"findings": [], "holes": []}, answer2({"C1": "cannot_rate"}, withdrawn=("C2",)),
                                       ctx(), "bounded")
        self.assertEqual((got["findings"], sorted(n["key"] for n in got["notes"])), ([], ["a", "b"]))
        self.assertEqual(got["disposition"], "spec_clear")

    def test_a_hole_is_kept_only_when_both_hold_it(self):
        first = self.first(holes=[h("h1", "C2", A2), h("h2", "C1", A1, kind="ungrounded")])
        second = {"findings": [], "holes": [h("k1", "C2", [LAW, 90, 95]), h("k3", "C3", A3)]}
        got = spec_checks.combine_samples(first, second, answer2(), ctx(), "bounded")
        self.assertEqual([g["key"] for g in got["holes"]], ["h1"])                  # same kind on the same item
        self.assertEqual(sorted((n["key"], n["sample"], n["entry"]) for n in got["notes"]), [("h2", 0, "hole"), ("k3", 1, "hole")])
        self.assertEqual(got["disposition"], "spec_conditional")
        got = spec_checks.combine_samples(first, {"findings": [], "holes": [h("k4", "C3", [LAW, 25, 35])]}, answer2(), ctx(), "bounded")
        self.assertEqual([g["key"] for g in got["holes"]], ["h1"])                  # an overlapping span of the same kind

    def test_a_second_answer_not_anchored_on_the_first_agrees_with_no_finding(self):
        first = self.first([f("a", "C1")], [h("h1")])
        second = {"findings": [f("a2", "C1")], "holes": [h("k1", at=[LAW, 90, 95])]}
        got = spec_checks.combine_samples(first, second, answer2({"C1": "major_deviation"}), {"law_id": LAW}, "bounded")
        self.assertEqual((got["findings"], got["holes"], got["disposition"]), ([], [], "spec_clear"))
        self.assertEqual(len(got["notes"]), 4)
        got = spec_checks.combine_samples(first, second, answer2(), ctx(sha="another"), "bounded")
        self.assertEqual(got["findings"], [])


def two_samples(fake) -> list:
    """The stand-in as a reviewer of two samples offering the anchored re-review; it counts its assessments."""
    seen = anchoring(fake)
    fake.samples = 2
    judge = fake.judge
    fake.judge = lambda text, rendered, policy, status=None: {**judge(text, rendered, policy, status), "assessed": 1}
    return seen


def spec_hole(law, key, condition="C1"):
    return {**hole(key), "obligation": "O1", "condition": condition, "item": "condition", "at": [law, 0, 14]}


class Stage(Base):

    def test_two_samples_the_second_anchored_both_recorded(self):
        with rworld() as (run, ledger, fake, persist):
            seen = two_samples(fake)
            script(fake, L[1], spec_answer(L[1], spec_finding(L[1], "f1")), spec_answer(L[1], spec_finding(L[1], "g1")))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual([x["key"] for x in row["findings"]], ["f1"])
            self.assertEqual([s["sample"] for s in row["samples"]], [0, 1])
            ops = [s["operation"] for s in row["samples"]]
            self.assertEqual((ops[0].endswith(f"|{L[1]}|s0"), ops[1], row["operation"]), (True, br.second_op(ops[0]), ops[0]))
            self.assertEqual(seen, [(L[1], None), (L[1], row["answer_sha"])])     # the second anchored on the first answer
            self.assertEqual(row["samples"][1]["findings"], 1)
            self.assertEqual(len(fake.sends), 2)
            self.assertTrue(all(budget.ROLE_BEHAVIOUR_REVIEW in label and op in label for (_l, _m, label), op in zip(fake.sends, ops)))

    def test_a_finding_of_one_sample_is_a_note_and_a_hole_needs_both(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            first = {**spec_answer(L[1], spec_finding(L[1], "f1")), "holes": [spec_hole(L[1], "h1")]}
            script(fake, L[1], first, {**spec_answer(L[1]), "holes": [spec_hole(L[1], "h2")]})
            self.assertEqual(review(run, ledger, L[1], persist), "spec_conditional")
            row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual((row["findings"], [x["key"] for x in row["holes"]]), ([], ["h1"]))
            self.assertEqual([(n["key"], n["sample"]) for n in row["notes"] if n.get("why") == spec_checks.SINGLE_SAMPLE], [("f1", 0)])

    def test_an_invalid_second_sample_leaves_the_review_incomplete_and_is_asked_again(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            script(fake, L[1], spec_answer(L[1], spec_finding(L[1], "f1")), answer(problems=["a quote is not in the law"]))
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "not_run")    # no credential, nothing of the first alone
            self.assertEqual(br.infra_failures(run, L[1]), 1)
            ops = br.read_ops(run)
            s1 = next(op for op in ops if op.endswith("|s1"))
            self.assertEqual(ops[s1]["state"], "failed")
            self.assertIn(L[1], br.work(run, ledger)["review"])
            sent = len(fake.sends)
            script(fake, L[1], spec_answer(L[1], spec_finding(L[1], "g1")))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            self.assertEqual(len(fake.sends), sent + 1)                            # the first answer adopted, never sent again
            row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual(row["samples"][1]["operation"], s1 + "|r1")

    def test_a_second_sample_not_sent_or_unknown(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            script(fake, L[1], spec_answer(L[1]), "not_executed")
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(br.infra_failures(run, L[1]), 1)
            script(fake, L[1], "unknown")
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(review(run, ledger, L[1], persist), "unreconciled")   # the operator reconciles it; never resent

    def test_an_invalid_first_sample_is_the_reviews_failure_with_no_second(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            script(fake, L[1], answer(problems=["not JSON"]))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_failed")
            self.assertEqual(len(fake.sends), 1)

    def test_a_reviewer_of_one_sample_sends_once(self):
        with rworld() as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding("f1")))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            self.assertEqual((len(fake.sends), "samples" in br.own_status(run, ledger, L[1])["row"]), (1, False))

    def test_the_production_reviewer_takes_two(self):
        from harness.phases import review_spec
        self.assertEqual((review_spec.SAMPLES, review_spec.Spec.samples, review_spec.SpecTest.samples), (2, 2, 1))
        self.assertEqual(br.samples_of(review_spec.Spec()), 2)


class Budget(unittest.TestCase):
    """Both calls of a review carry the reviewer's role in their label, so the run's budget reserves each and
    counts both against the reviewer's limit."""

    def test_both_calls_are_reserved_and_counted_under_the_role(self):
        from scripts.tests import test_spec_send as T
        case = T.Base()
        case.setUp()
        try:
            case.opts.behaviour_review_budget_usd = 1.0
            case.transport((0, T.result(), False))
            labels = [f"t{budget.ROLE_BEHAVIOUR_REVIEW}law:stage:R0:law:1|law|s{k}" for k in (0, 1)]
            for k, label in enumerate(labels):
                T.session.call_once("the law", case.d / "t" / "calls" / f"s{k}", case.opts, model="gpt-x", effort="high",
                                    max_output_tokens=T.CAP, label=label, served_models=T.SERVED)
            rows = case.rows()
            self.assertEqual(sorted({r["label"] for r in rows}), labels)
            self.assertEqual([r["state"] for r in rows].count("pending"), 2)       # one reservation each
            b = budget.for_run(case.opts, case.d / "t")
            self.assertAlmostEqual(b._role_spend(budget.ROLE_BEHAVIOUR_REVIEW), 2 * T.COST)
            case.restart()
            case.opts.behaviour_review_budget_usd = 2 * T.COST + 1e-9           # room for the two settled calls and no reservation more
            with self.assertRaises(budget.BudgetPaused):
                T.session.call_once("the law", case.d / "t" / "calls" / "s2", case.opts, model="gpt-x", effort="high",
                                    max_output_tokens=T.CAP, label=labels[0] + "|r1", served_models=T.SERVED)
        finally:
            case.tearDown()


class Recheck(unittest.TestCase):

    def listed(self, findings=(), holes=()):
        return {"answer_sha": "A0", "assessed": 3, "findings": list(findings), "holes": list(holes), "disposition": "spec_finding",
                "policy": "bounded", "notes": [{"why": "verdicts_equal", "key": "n0"}]}

    def fresh(self, findings=(), holes=(), notes=()):
        return {"operation": "repair:L:review:1|L|s0", "findings": list(findings), "holes": list(holes), "notes": list(notes),
                "disposition": "spec_finding" if findings else "spec_clear"}

    def test_listed_findings_resolved_reviewed_or_not_assessed(self):
        old = self.listed([f("a", "C1"), f("b", "C2", at=A2), f("c", "C3", at=A3)])
        a2 = answer2({"C2": "major_deviation", "C3": "cannot_rate"})
        rc, notes = br.recheck(old, self.fresh([f("b2", "C2", at=A2)]), a2, ctx(), {"R": ["obl"]}, "bounded")
        self.assertEqual((rc["resolved"], rc["reviewed"], rc["uncovered"], rc["pending"]), (["a"], ["b"], ["c"], []))
        self.assertEqual((rc["regressions"], notes), ([], []))
        self.assertTrue(rc["anchored"])

    def test_a_regression_only_on_a_changed_part_and_notes_elsewhere(self):
        old = self.listed([f("a", "C1")], [h("h1", "C2", A2)])
        a2 = answer2({"C3": "major_deviation"})
        fresh = self.fresh([f("z", "C3", at=A3, rule="R", path="obl"), f("y", "C3", at=A3, rule="Q", path="obl")],
                           [h("k1", "C2", [LAW, 90, 95]), h("k2", "C3", A3, rule="Q"), h("k3", "C3", A3, kind="gap", rule="R")],
                           [{"why": "verdicts_equal", "key": "n9"}])
        changed = {"R": ["obl"]}
        rc, notes = br.recheck(old, fresh, a2, ctx(), changed, "bounded")
        self.assertEqual(sorted((r["entry"], r["key"]) for r in rc["regressions"]), [("finding", "z"), ("hole", "k3")])
        self.assertEqual(sorted((n["key"], n["why"]) for n in notes), [("k2", br.RECHECK_NOTE), ("n9", "verdicts_equal"), ("y", br.RECHECK_NOTE)])
        self.assertTrue(all(n["recheck"] == fresh["operation"] for n in notes))
        # an entry placed at no rule path (a missing condition) lies on a changed part whenever any part changed
        self.assertTrue(br.on_changed({"location": "missing", "related_locations": []}, changed))
        self.assertFalse(br.on_changed({"location": "missing", "related_locations": []}, {}))
        self.assertFalse(br.on_changed({"location": "missing", "related_locations": []}, {"R": []}))
        self.assertTrue(br.on_changed({"location": "missing", "related_locations": [{"rule": "R", "path": "obl"}]}, changed))
        self.assertFalse(br.on_changed({"location": "missing", "related_locations": [{"rule": "Q", "path": "obl"}]}, changed))
        self.assertTrue(br.on_changed({"location": "missing"}, {"*": ["*"]}))

    def test_a_hole_the_conditional_credential_may_carry_is_a_note_under_bounded(self):
        old = self.listed([f("a", "C1")])
        changed = {"R": ["obl"]}
        carried = [h("k1", "C3", A3), h("k2", "C3", A3, kind="ungrounded")]
        not_carried = [h("k3", "C3", A3, kind="gap"), h("k4", "C3", None), {**h("k5", "C3", A3), "reason": " "}]
        rc, notes = br.recheck(old, self.fresh(holes=carried + not_carried), answer2(), ctx(), changed, "bounded")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["k3", "k4", "k5"])     # a gap, unlocated, unexplained
        self.assertEqual(sorted((n["key"], n["why"]) for n in notes), [("k1", br.RECHECK_NOTE), ("k2", br.RECHECK_NOTE)])
        rc, notes = br.recheck(old, self.fresh(holes=carried), answer2(), ctx(), changed, "strict")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["k1", "k2"])             # strict carries no hole

    def test_an_item_the_review_rated_a_deviation_is_pre_existing_on_a_changed_part(self):
        changed = {"R": ["obl"]}
        one = lambda x, k: {**x, "why": spec_checks.SINGLE_SAMPLE, "sample": k, "entry": "finding"}
        old = {**self.listed([f("a", "C1")]),
               "notes": [one(f("n2", "C2", at=A2), 0), {**x("n3", "x1"), "why": "no_behaviour_difference"},
                         one(f("n9", "C9", at=[LAW, 60, 70]), 1)]}             # C9: an item of the second sample only, not shown
        fresh = self.fresh([f("o1", "C1", item="occasion"),                   # the listed finding's item, another dimension
                            f("d2", "C2", at=A2),                             # a one-sample note's item
                            x("e1", "x1"),                                    # an added condition the review kept as a note
                            f("d3", "C3", at=A3),                             # an item the review rated no deviation
                            f("d9", "C9", at=[LAW, 60, 70]),                  # not shown again, but the words and distinction of n9
                            f("d8", "C8", at=[LAW, 60, 70], distinction_changed="place")])   # the same words, another distinction
        rc, notes = br.recheck(old, fresh, answer2(), ctx(), changed, "bounded")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["d3", "d8"])
        self.assertEqual(sorted((n["key"], n["why"]) for n in notes),
                         [("d2", br.RECHECK_RATED), ("d9", br.RECHECK_RATED), ("e1", br.RECHECK_RATED), ("o1", br.RECHECK_RATED)])
        self.assertEqual(spec_checks.rated_items(old, ctx()), {("condition", "O1", "C1"), ("condition", "O1", "C2"), ("extra", "x1")})
        # a re-check not anchored on the row reads no item: its place alone decides, as before
        rc, notes = br.recheck(old, fresh, answer2(), ctx(sha="B0"), changed, "bounded")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["d2", "d3", "d8", "d9", "e1", "o1"])
        self.assertEqual(spec_checks.rated_items(old, ctx(sha="B0")), set())

    def test_a_hole_on_an_item_the_review_rated_is_pre_existing_and_elsewhere_a_regression(self):
        changed = {"R": ["obl"]}
        old = {**self.listed([], [h("h1", "C1", A1, kind="gap")]),
               "notes": [{**h("n2", "C2", A2, kind="gap"), "why": spec_checks.SINGLE_SAMPLE, "sample": 0, "entry": "hole"},
                         {**f("n3", "C3", at=A3), "why": "no_behaviour_difference"}]}
        fresh = self.fresh(holes=[h("k1", "C1", [LAW, 90, 95], kind="cannot_rate"),   # a review hole's item, another kind
                                  h("k2", "C2", A2, kind="gap"),                      # a one-sample hole's item
                                  h("k3", "C3", A3, kind="gap")])                     # an item the review rated a deviation
        rc, notes = br.recheck(old, fresh, answer2(), ctx(), changed, "strict")
        self.assertEqual(rc["regressions"], [])
        self.assertEqual(sorted((n["key"], n["why"]) for n in notes), [("k1", br.RECHECK_RATED), ("k2", br.RECHECK_RATED),
                                                                       ("k3", br.RECHECK_RATED)])
        clean = {**self.listed(), "notes": []}                                       # the review rated none of them
        rc, notes = br.recheck(clean, fresh, answer2(), ctx(), changed, "strict")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["k1", "k2", "k3"])

    def test_the_row_after_keeps_the_list_minus_the_resolved_and_never_grows(self):
        old = {**self.listed([f("a", "C1"), f("b", "C2", at=A2)], [h("h1", "C3", A3)]), "operation": "stage:R0:L:1|L|s0",
               "samples": [{"sample": 0}, {"sample": 1}], "rendered_rules": "x/rules.md", "spec_context": "x/spec_context.json"}
        fresh = {**self.fresh([f("b2", "C2", at=A2), f("y", None, item="combination", rule="Q", at=[LAW, 60, 70])]), "check_key": "ck2", "spec_input_key": "k",
                 "plain_input_key": "p", "rendered_rules": "y/rules.md", "spec_context": "y/spec_context.json"}
        run = SimpleNamespace(dir=Path(tempfile.mkdtemp(prefix="spec_rc_")))
        (run.dir / "x").mkdir()
        (run.dir / "x" / "rules.md").write_text("#### Rule R\n\n```text\nobl  A\n```\n")
        (run.dir / "x" / "spec_context.json").write_text("{}")
        rendered = SimpleNamespace(context=ctx(), rules="#### Rule R\n\n```text\nobl  A\n```\n\n#### Rule Q\n\n```text\nobl  B\n```\n")
        row = br.after_recheck(run, old, fresh, answer2({"C2": "major_deviation", "C3": "major_deviation"}), rendered, "bounded")
        self.assertEqual([x["key"] for x in row["findings"]], ["b"])               # "a" resolved: off the list; "y" a note only
        self.assertEqual([(x["key"], x["resolved_by"]) for x in row["resolved_findings"]], [("a", fresh["operation"])])  # kept as history
        self.assertEqual(row["recheck"]["changed"], {"Q": ["obl"]})
        self.assertEqual([x["key"] for x in row["holes"]], ["h1"])
        self.assertEqual((row["operation"], row["samples"], row["rendered_rules"], row["spec_context"]),
                         (old["operation"], old["samples"], "x/rules.md", "x/spec_context.json"))   # the review's anchor kept
        self.assertEqual((row["current_rules"], row["current_context"], row["check_key"], row["plain_input_key"]),
                         ("y/rules.md", "y/spec_context.json", "ck2", "p"))
        self.assertEqual([n["key"] for n in row["notes"]], ["n0"])                   # "y" lies on Q, which changed: a regression
        self.assertEqual([r["key"] for r in row["recheck"]["regressions"]], ["y"])
        self.assertEqual(row["disposition"], "spec_finding")
        self.assertFalse(br.repair_goal({"row": old}, row)[0])

    def test_an_old_difference_rated_again_under_a_new_id_is_pre_existing(self):
        changed = {"R": ["obl"]}
        old = {**self.listed([f("a", "C1"), x("b", "x1") | {"at": A2}]),
               "notes": [{**f("n3", "C3", at=A3, distinction_changed="place"), "why": "no_behaviour_difference"}]}
        fresh = self.fresh([x("e5", "x5") | {"at": A1},                                  # the words and distinction of "a", resolved here
                            x("e6", "x6") | {"at": A2},                                  # those of "b", the listed added condition
                            f("d2", "C2", at=A3, distinction_changed="place"),           # those of the note n3, on another item
                            x("e7", "x7") | {"at": A1, "distinction_changed": "place"},  # the words of "a", another distinction
                            f("d9", "C9", at=[LAW, 60, 70])])                            # words the review rated nothing on
        rc, notes = br.recheck(old, fresh, answer2(), ctx(), changed, "bounded")
        self.assertEqual(rc["resolved"], ["a", "b"])
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["d9", "e7"])
        self.assertEqual(sorted((n["key"], n["why"]) for n in notes), [("d2", br.RECHECK_RATED), ("e5", br.RECHECK_RATED),
                                                                       ("e6", br.RECHECK_RATED)])
        self.assertEqual(spec_checks.rated_places(old, ctx(sha="B0")), set())             # a re-check not anchored reads no place
        hole = h("k1", "C9", A3, kind="gap")                                             # a hole: by its kind on the same words
        self.assertEqual(spec_checks.rating_place(hole), (tuple(A3), None, "gap"))
        rc, _ = br.recheck({**old, "holes": [h("h1", "C3", A3, kind="cannot_rate")]}, self.fresh(holes=[hole]), answer2(), ctx(),
                           changed, "strict")
        self.assertEqual([r["key"] for r in rc["regressions"]], ["k1"])
        rc, _ = br.recheck({**old, "notes": [{**h("n1", "C3", A3, kind="gap"), "why": spec_checks.SINGLE_SAMPLE}]},
                           self.fresh(holes=[hole]), answer2(), ctx(), changed, "strict")
        self.assertEqual(rc["regressions"], [])

    def test_a_condition_a_still_listed_added_condition_is_rated_as_is_pre_existing(self):
        changed = {"R": ["obl"]}
        old = self.listed([x("b", "x1")])
        rated_as = {**x("b2", "x1"), "rated_as": {"obligation": "O1", "condition": "C3"}}
        d3 = f("d3", "C3", at=A3)                                                        # an item the review rated no deviation
        rc, notes = br.recheck(old, self.fresh([rated_as, d3]), answer2(), ctx(), changed, "bounded")
        self.assertEqual((rc["reviewed"], rc["regressions"]), (["b"], []))
        self.assertEqual([(n["key"], n["why"]) for n in notes], [("d3", br.RECHECK_RATED)])
        self.assertEqual(spec_checks.rated_as_items(old, self.fresh([rated_as]), ["b"], ctx()), {("condition", "O1", "C3")})
        # the added condition resolved (no longer flagged): nothing of the row stands on C3
        rc, notes = br.recheck(old, self.fresh([d3]), answer2(), ctx(), changed, "bounded")
        self.assertEqual((rc["resolved"], [r["key"] for r in rc["regressions"]]), (["b"], ["d3"]))
        # a new added condition rated as a condition names no difference of the row
        new_x = {**x("e9", "x9"), "rated_as": {"obligation": "O1", "condition": "C3"}}
        rc, notes = br.recheck(old, self.fresh([rated_as | {"key": "b3"}, new_x]), answer2(), ctx(), changed, "bounded")
        self.assertEqual([r["key"] for r in rc["regressions"]], ["e9"])

    def test_a_finding_an_earlier_recheck_resolved_flagged_again_is_a_regression(self):
        changed = {"R": ["obl"]}
        one = {**f("n1", "C1"), "why": spec_checks.SINGLE_SAMPLE, "sample": 1, "entry": "finding"}
        old = {**self.listed([f("a", "C1"), x("b", "x1") | {"at": A2}, f("c", "C2", at=A2)]), "notes": [one],
               "rendered_rules": "x/rules.md", "spec_context": "x/spec_context.json"}
        run = SimpleNamespace(dir=Path(tempfile.mkdtemp(prefix="spec_rc_")))
        (run.dir / "x").mkdir()
        (run.dir / "x" / "rules.md").write_text("#### Rule R\n\n```text\nobl  A\n```\n")
        rendered = SimpleNamespace(context=ctx(), rules="#### Rule R\n\n```text\nobl  B\n```\n")
        first = br.after_recheck(run, old, {**self.fresh([f("c2", "C2", at=A2)]), "rendered_rules": "x/rules.md"},
                                 answer2({"C2": "major_deviation"}), rendered, "bounded")
        self.assertEqual(([g["key"] for g in first["findings"]], [g["key"] for g in first["resolved_findings"]]), (["c"], ["a", "b"]))
        self.assertIn("resolved_findings", br.CARRIED_FIELDS)                           # a carried row keeps the history
        again = self.fresh([f("c3", "C2", at=A2), f("a2", "C1"), x("b2", "x1") | {"at": A2},   # both resolved items flagged again
                            f("o2", "C1", item="occasion", distinction_changed="time_or_order")])  # C1 in another item kind
        rc, notes = br.recheck(first, again, answer2({"C2": "major_deviation"}), ctx(), changed, "bounded")
        self.assertEqual(sorted(r["key"] for r in rc["regressions"]), ["a2", "b2"])    # rated before (note n1, span of c): come back
        self.assertEqual([(n["key"], n["why"]) for n in notes], [("o2", br.RECHECK_RATED)])
        self.assertEqual(spec_checks.resolved_items(first, ctx()), {(("condition", "O1", "C1"), "condition"), (("extra", "x1"), "extra")})
        self.assertEqual(spec_checks.resolved_items(first, ctx(sha="B0")), set())

    def test_the_second_sample_holds_a_new_added_condition_only_at_its_path(self):
        reg = {**x("e9", "x9", path="obl.and[0]"), "entry": "finding"}             # x9: an id of the first sample's own
        row = {"recheck": {"operation": "op", "regressions": [reg]}, "notes": [], "why": "", "policy": "bounded"}
        first = self.fresh([x("e9", "x9", path="obl.and[0]")])

        def second(path):
            return {"findings": [x("g", "x7", path=path)], "holes": []}
        got = br.confirm_regressions(row, first, second("obl.and[1]"), answer2(extras=("x1", "x7")), ctx())
        self.assertEqual((got["recheck"]["regressions"], [r["key"] for r in got["recheck"]["single_sample_regressions"]]), ([], ["e9"]))
        got = br.confirm_regressions(row, first, second("obl.and[0]"), answer2(extras=("x1", "x7")), ctx())
        self.assertEqual([r["key"] for r in got["recheck"]["regressions"]], ["e9"])
        shared = {**x("e1", "x1", path="obl.and[0]"), "entry": "finding"}         # an earlier added condition: by its id, wherever
        got = br.confirm_regressions({**row, "recheck": {"operation": "op", "regressions": [shared]}}, first,
                                     {"findings": [x("g", "x1", path="obl.and[3]")], "holes": []}, answer2(), ctx())
        self.assertEqual([r["key"] for r in got["recheck"]["regressions"]], ["e1"])

    def test_the_goal_is_every_listed_finding_resolved_and_no_regression(self):
        old = self.listed([f("a", "C1")], [h("h1", "C3", A3)])
        row = {**old, "findings": [], "disposition": "spec_conditional", "recheck": {"regressions": []}}
        self.assertEqual(br.repair_goal({"row": old}, row), (True, "the finding is cleared: spec_conditional"))
        self.assertFalse(br.repair_goal({"row": old}, {**row, "findings": [f("a")]})[0])
        self.assertFalse(br.repair_goal({"row": old}, {**row, "recheck": {"regressions": [{"entry": "hole", **h("k")}]}})[0])
        self.assertTrue(br.non_regression({"ok": True, "class": "spec_clear"}, {**row, "disposition": "spec_clear"})[0])
        self.assertFalse(br.non_regression({"ok": True, "class": "spec_clear"},
                                           {**row, "disposition": "spec_clear", "recheck": {"regressions": [{"entry": "finding", **f("z")}]}})[0])
        self.assertTrue(br.non_regression({"ok": True, "class": "spec_clear"}, {**row, "disposition": "spec_clear", "recheck": None,
                                                                          "kind": "carried"})[0])        # unchanged rules: carried
        self.assertFalse(br.non_regression({"ok": True, "class": "spec_clear"}, {"kind": "review", "disposition": "spec_incomplete",
                                                                           "findings": [], "holes": []})[0])   # no request sent
        p = review_repair.spec_progress(old, {"kind": "review", "disposition": "spec_incomplete", "findings": [], "holes": []})
        self.assertEqual((p.uncovered, p.improved), (["a"], False))


def block(*rules, extra=""):
    """A rules block as `spec_render.rules_block` writes it: each rule (id, head lines, tree lines)."""
    out = [spec_render.RULES_HEAD, ""]
    for rid, head, tree in rules:
        out += ["", f"#### Rule {rid}", "", *head, "", "```text", f"Rule {rid}", *tree, "```", ""]
    return "\n".join(out) + extra + "\n\n#### Grounding retrieved for the rules\n\nAtom contracts of every name the formula uses:\n"


TREE = ["Binders (the first is the subject):", "- v:", "  bind[0]  ru.vehicle(v)", "", "Applicability (...):", "app  TRUE",
        "", "Obligation (...):", "obl  and", "  obl.and[0]  st.stopped(v)", "  obl.and[1]  not",
        "    obl.and[1].not  kin.speed(v) > param<p.limit>"]


class ChangedParts(unittest.TestCase):

    def test_unchanged_rules_change_nothing(self):
        b = block(("R1", ["(root)"], TREE))
        self.assertEqual(spec_render.changed_parts(b, b, {}, {}), {})
        parts = spec_render.rule_parts(b)
        self.assertEqual([p for p, _t in parts["R1"]["tree"]], ["bind[0]", "app", "obl", "obl.and[0]", "obl.and[1]", "obl.and[1].not"])

    def test_a_rule_edit_changes_its_line_and_every_path_above(self):
        new = [l.replace("st.stopped(v)", "st.halted(v)") for l in TREE]
        got = spec_render.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", ["(root)"], new)))
        self.assertEqual(got, {"R1": ["obl", "obl.and[0]"]})

    def test_a_new_path_and_a_new_rule(self):
        new = TREE + ["  obl.and[2]  st.signal(v)"]
        got = spec_render.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", ["(root)"], new), ("R2", ["(composed)"], ["obl  TRUE"])))
        self.assertEqual(got, {"R1": ["obl", "obl.and[2]"], "R2": ["obl"]})

    def test_a_changed_head_changes_every_path_of_its_rule(self):
        got = spec_render.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", ["(root)", "declared facts read: fact.x"], TREE)))
        self.assertEqual(got, {"R1": ["app", "bind[0]", "obl", "obl.and[0]", "obl.and[1]", "obl.and[1].not"]})

    def test_a_recheck_counts_a_path_changed_only_when_its_subtree_differs(self):
        head = ["(root)", "declared facts read: fact.x"]
        self.assertEqual(br.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", head, TREE))), {})   # a head alone
        new = [l.replace("st.stopped(v)", "st.halted(v)") for l in TREE]
        self.assertEqual(br.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", head, new))), {"R1": ["obl", "obl.and[0]"]})
        got = br.changed_parts(block(("R1", ["(root)"], TREE)), block(("R1", head, TREE), ("R2", ["(composed)"], ["obl  TRUE"])))
        self.assertEqual(got, {"R2": ["obl"]})                                       # a new rule: every path
        b = block(("R1", ["(root)"], TREE))
        self.assertEqual(br.changed_parts(b, block(("R1", head, TREE)), {"params": [{"name": "p.limit", "shown": "1 m/s"}]},
                                          {"params": [{"name": "p.limit", "shown": "2 m/s"}]}),
                         {"R1": ["obl", "obl.and[1]", "obl.and[1].not"]})            # a shown value still changes its paths
        reader = ["obl  rule set #lawful:every: v complies with every member engaged for it"]
        rs = ["(root)", "Rule sets this rule reads:", "- `#lawful:every`: every rule. Members: R2"]
        old = block(("R1", rs, reader), ("R2", ["(member)"], ["obl  st.a(v)"]))
        new = block(("R1", rs + ["purposes: none"], reader), ("R2", ["(member)"], ["obl  st.b(v)"]))
        self.assertEqual(br.changed_parts(old, new), {"R1": ["obl"], "R2": ["obl"]})  # a reference still reaches the reader

    def test_a_changed_concept_body_changes_every_path_of_each_rule_reading_it(self):
        tree = TREE[:-1] + ["    obl.and[1].not  kin.speed(v) > param<p.limit>  [body of concept c.fast]"]
        other = ["obl  st.stopped(v)"]
        old = block(("R1", ["(root)"], tree), ("R2", ["(composed)"], other))
        got = spec_render.changed_parts(old, old, {"concepts": {"c.fast": "a"}}, {"concepts": {"c.fast": "b"}})
        self.assertEqual(sorted(got), ["R1"])
        self.assertEqual(len(got["R1"]), 6)
        self.assertEqual(spec_render.changed_parts(old, old, {"concepts": {"c.fast": "a"}}, {"concepts": {"c.fast": "a"}}), {})

    def test_a_changed_parameter_value_changes_the_paths_naming_it(self):
        b = block(("R1", ["(root)"], TREE))
        got = spec_render.changed_parts(b, b, {"params": [{"name": "p.limit", "shown": "1 m/s"}]},
                                     {"params": [{"name": "p.limit", "shown": "2 m/s"}]})
        self.assertEqual(got, {"R1": ["obl", "obl.and[1]", "obl.and[1].not"]})

    def test_a_reference_to_a_changed_rule_is_changed(self):
        reader = ["obl  and", "  obl.and[0]  rule R2 is complied with (its binder v is v); a rule not engaged counts as complied with",
                  "  obl.and[1]  st.stopped(v)"]
        old = block(("R1", ["(root)"], reader), ("R2", ["(composed)"], ["obl  st.a(v)"]))
        new = block(("R1", ["(root)"], reader), ("R2", ["(composed)"], ["obl  st.b(v)"]))
        self.assertEqual(spec_render.changed_parts(old, new), {"R1": ["obl", "obl.and[0]"], "R2": ["obl"]})

    def test_a_rule_set_member_change_reaches_the_reader(self):
        reader = ["obl  rule set #lawful:every: v complies with every member engaged for it"]
        head = ["(root)", "Rule sets this rule reads:", "- `#lawful:every`: every rule. Members: R2"]
        old = block(("R1", head, reader), ("R2", ["(member)"], ["obl  st.a(v)"]))
        new = block(("R1", head, reader), ("R2", ["(member)"], ["obl  st.b(v)"]))
        self.assertEqual(spec_render.changed_parts(old, new), {"R1": ["obl"], "R2": ["obl"]})


class InARepair(Base):

    def test_a_readers_finding_off_the_changed_part_is_a_note_and_the_label_repair_is_kept(self):
        from scripts.tests.test_label_repair_review_hook import fix_labels, repair, with_reader
        with labelled() as (run, ledger, training, by_id, fake, persist):
            with_reader(run, ledger, fake, persist)
            script(fake, L[5], CLEAR)
            script(fake, L[1], answer({**finding("y1"), "location": {"rule": N[1], "path": "obl"}}))   # N-1 is not changed
            fix_labels(training)
            self.assertEqual(repair(run, ledger, training, by_id), "committed")
            row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual((row["disposition"], row["findings"]), ("spec_clear", []))
            self.assertEqual([(n["key"], n["why"]) for n in row["notes"]], [("y1", br.RECHECK_NOTE)])
            self.assertEqual(row["recheck"]["changed"], {N[5]: ["obl"]})

    def test_a_readers_finding_on_the_changed_part_rolls_the_label_repair_back(self):
        from scripts.tests.test_label_repair_review_hook import fix_labels, repair, with_reader
        with labelled() as (run, ledger, training, by_id, fake, persist):
            with_reader(run, ledger, fake, persist)
            rows = live_rows(run)
            script(fake, L[5], CLEAR)
            script(fake, L[1], answer({**finding("y1"), "location": {"rule": N[5], "path": "obl"}}))
            fix_labels(training)
            self.assertEqual(repair(run, ledger, training, by_id), "rolled_back")
            self.assertEqual(live_rows(run), rows)

    def test_an_invalid_re_check_answer_on_the_label_line_is_asked_again_and_the_repair_is_kept(self):
        from scripts.tests.test_label_repair_review_hook import fix_labels, repair
        with labelled() as (run, ledger, training, by_id, fake, persist):
            script(fake, L[5], answer(problems=["obligations[0].conditions[14].terms[2].grounding: source 'Definitions' is not shown"]), CLEAR)
            fix_labels(training)
            self.assertEqual(repair(run, ledger, training, by_id), "committed")
            op = br.op_id(f"repair:{L[5]}:label:1", L[5])
            ops = br.read_ops(run)
            self.assertEqual((ops[op]["state"], ops[op + "|r1"]["state"], br.infra_failures(run, L[5])), ("failed", "answered", 1))
            self.assertEqual(br.own_status(run, ledger, L[5])["row"]["disposition"], "spec_clear")

    def test_the_review_line_keeps_a_target_whose_new_finding_is_off_the_changed_part(self):
        with closing({L[2]: spec_answer(L[2], spec_finding(L[2], "f1"))}) as (run, ledger, training, by_id, fake, seen, persist):
            without_data(run, ledger, L[2])
            elsewhere = {**other(L[2], "y1", condition="C2"), "location": {"rule": N[2], "path": "app"}}
            script(fake, L[2], spec_answer(L[2], elsewhere))
            out = repairs(run, ledger, training, by_id, [])
            self.assertEqual(out, {L[2]: ["committed"]})
            st = run.label_states[L[2]]
            self.assertEqual((st["state"], ledger.entries[L[2]].state), (review_repair.WITHOUT_DATA, "accepted"))
            row = br.own_status(run, ledger, L[2])["row"]
            self.assertEqual((row["disposition"], row["findings"], row["recheck"]["resolved"]), ("spec_clear", [], ["f1"]))
            self.assertIn(("y1", br.RECHECK_NOTE), [(n["key"], n["why"]) for n in row["notes"]])


def other(law: str, key: str, condition: str = "C1") -> dict:
    """A deviation on the stand-in's span in another distinction (place) than `spec_finding`'s: no difference a
    review of `spec_finding`s rated, rated again under another id."""
    return {**spec_finding(law, key, condition), "distinction_changed": "place"}


def two_conditions(law: str, *findings) -> dict:
    """An S-shaped answer: the law's one obligation with two conditions on the stand-in's span, and `findings`."""
    from scripts.tests.test_review_only_closure import QUOTE
    return {"obligations": [{"id": "O1", "quote": QUOTE, "quote_source": law,
                             "conditions": [{"id": c, "kind": "required_conduct", "quote": QUOTE, "quote_source": law,
                                             "rating": "match"} for c in ("C1", "C2")]}],
            "rule_extra_conditions": [], "findings": list(findings), "holes": [], "problems": []}


class RegressionConfirmed(Base):
    """The review line's repair of L-2 (no training data, listed finding f1 on C1): its candidate's re-check
    resolves f1 and reports r1 on C2, a part the candidate changed."""

    @staticmethod
    def world():
        from scripts.tests.test_review_only_closure import closing, spec_finding, without_data
        cm = closing({L[2]: two_conditions(L[2], spec_finding(L[2], "f1"))}, repair_attempts=1)
        run, ledger, training, by_id, fake, seen, persist = cm.__enter__()
        without_data(run, ledger, L[2])
        fake.samples = 2
        return cm, (run, ledger, training, by_id, fake, spec_finding)

    def run_world(self, first, second, **kw):
        from scripts.tests.test_review_only_closure import repairs
        cm, (run, ledger, training, by_id, fake, spec_finding) = self.world()
        self.addCleanup(cm.__exit__, None, None, None)
        script(fake, L[2], *[a for a in (first, second) if a is not None])
        sent = len(fake.sends)
        to_user = []
        out = repairs(run, ledger, training, by_id, to_user)
        return run, ledger, fake, out, fake.sends[sent:], to_user

    def regress(self):
        from scripts.tests.test_review_only_closure import spec_finding
        return two_conditions(L[2], other(L[2], "r1", condition="C2"))

    def ops(self, run):
        mine = br.op_id(f"repair:{L[2]}:review:1", L[2])
        return {op: o for op, o in br.read_ops(run).items() if op.startswith(mine[:-len("|s0")])}

    def test_a_regression_both_samples_hold_rolls_the_candidate_back(self):
        from scripts.tests.test_review_only_closure import spec_finding
        run, ledger, fake, out, sends, _ = self.run_world(self.regress(), two_conditions(L[2], spec_finding(L[2], "g1", condition="C2")))
        self.assertEqual(out, {L[2]: ["rolled_back"]})
        self.assertEqual(len(sends), 2)
        first = br.op_id(f"repair:{L[2]}:review:1", L[2])
        self.assertEqual(sorted(self.ops(run)), [first, br.second_op(first)])
        self.assertEqual({o["request_sha"] for o in self.ops(run).values()}.__len__(), 1)       # the same request, two calls
        outcome = run.label_states[L[2]]["last_repair"]["outcome"]
        self.assertIn("held by both re-check samples", outcome)
        self.assertLess(outcome.index("regressed"), outcome.index("resolved"))                 # the regression is said first
        self.assertEqual(br.own_status(run, ledger, L[2])["row"]["findings"][0]["key"], "f1")  # nothing published

    def test_a_regression_of_the_first_sample_only_is_a_note_and_the_candidate_is_kept(self):
        run, ledger, fake, out, sends, _ = self.run_world(self.regress(), two_conditions(L[2]))
        self.assertEqual(out, {L[2]: ["committed"]})
        self.assertEqual(len(sends), 2)
        row = br.own_status(run, ledger, L[2])["row"]
        rc = row["recheck"]
        self.assertEqual((rc["resolved"], rc["regressions"], [x["key"] for x in rc["single_sample_regressions"]]), (["f1"], [], ["r1"]))
        self.assertEqual([s["sample"] for s in rc["samples"]], [0, 1])
        self.assertEqual(rc["samples"][1]["operation"], br.second_op(rc["operation"]))
        self.assertIn(("r1", spec_checks.SINGLE_SAMPLE, 0), [(n["key"], n["why"], n.get("sample")) for n in row["notes"]])
        self.assertEqual((row["disposition"], row["findings"]), ("spec_clear", []))

    def test_no_regression_asks_no_second_sample(self):
        run, ledger, fake, out, sends, _ = self.run_world(two_conditions(L[2]), None)
        self.assertEqual(out, {L[2]: ["committed"]})
        self.assertEqual(len(sends), 1)
        self.assertEqual(len(self.ops(run)), 1)
        self.assertNotIn("samples", br.own_status(run, ledger, L[2])["row"]["recheck"])

    def test_a_resumed_repair_adopts_the_stored_second_answer(self):
        from scripts.tests.test_review_only_closure import repairs
        cm, (run, ledger, training, by_id, fake, spec_finding) = self.world()
        self.addCleanup(cm.__exit__, None, None, None)
        script(fake, L[2], self.regress(), two_conditions(L[2]))
        sent, real, calls = len(fake.sends), br.confirm_regressions, []

        def stop_once(*a, **kw):
            calls.append(1)
            if len(calls) == 1:
                raise KeyboardInterrupt("stopped after the second answer was stored")
            return real(*a, **kw)
        with mock.patch.object(br, "confirm_regressions", stop_once):
            with self.assertRaises(KeyboardInterrupt):
                repairs(run, ledger, training, by_id, [])
            self.assertEqual(len(fake.sends), sent + 2)
            self.assertEqual({o["state"] for o in self.ops(run).values()}, {"answered"})
            out = repairs(run, ledger, training, by_id, [])
        self.assertEqual(out, {L[2]: ["committed"]})
        self.assertEqual(len(fake.sends), sent + 2)                                          # neither answer asked again
        rc = br.own_status(run, ledger, L[2])["row"]["recheck"]
        self.assertEqual((rc["samples"][1]["operation"], [x["key"] for x in rc["single_sample_regressions"]]),
                         (br.second_op(rc["operation"]), ["r1"]))

    #: Answers that fail validation, shaped as the recorded ones (schema, source, grounding, rule location).
    INVALID = (answer(problems=["obligations/0/conditions/10: Unevaluated properties are not allowed ('rating' was unexpected)"]),
               answer(problems=["obligations[0].conditions[14].terms[2].grounding: source 'Definitions' is not shown"]),
               answer(problems=["obligations[1].conditions[7].terms[0].grounding: quote not found in 'Definitions'"]),
               answer(problems=["obligations[0].conditions[8].location {'rule': 'R', 'path': 'obl.x'} is not a rendered location"]))

    def run_answers(self, *answers):
        from scripts.tests.test_review_only_closure import repairs
        cm, (run, ledger, training, by_id, fake, spec_finding) = self.world()
        self.addCleanup(cm.__exit__, None, None, None)
        script(fake, L[2], *answers)
        sent, to_user = len(fake.sends), []
        out = repairs(run, ledger, training, by_id, to_user)
        return run, ledger, out, fake.sends[sent:], to_user

    def test_an_invalid_first_sample_is_asked_again_from_a_new_slot_and_the_valid_answer_decides(self):
        run, ledger, out, sends, to_user = self.run_answers(self.INVALID[0], two_conditions(L[2]))
        self.assertEqual(out, {L[2]: ["committed"]}, to_user)                                 # kept on the valid answer
        self.assertEqual(len(sends), 2)
        first = br.op_id(f"repair:{L[2]}:review:1", L[2])
        ops = self.ops(run)
        self.assertEqual({op: o["state"] for op, o in ops.items()}, {first: "failed", first + "|r1": "answered"})
        self.assertEqual(ops[first]["request_sha"], ops[first + "|r1"]["request_sha"])         # the same request
        self.assertEqual(br.infra_failures(run, L[2]), 1)
        self.assertEqual([e["cause"] for e in br.infra_events(run, L[2])], ["invalid_answer"])
        rc = br.own_status(run, ledger, L[2])["row"]["recheck"]
        self.assertEqual((rc["operation"], rc["resolved"], rc["regressions"]), (first + "|r1", ["f1"], []))

    def test_a_valid_resent_answer_that_regresses_rolls_the_candidate_back_as_usual(self):
        from scripts.tests.test_review_only_closure import spec_finding
        run, ledger, out, sends, _ = self.run_answers(self.INVALID[1], self.regress(),
                                                      two_conditions(L[2], spec_finding(L[2], "g1", condition="C2")))
        self.assertEqual(out, {L[2]: ["rolled_back"]})
        self.assertEqual(len(sends), 3)
        first = br.op_id(f"repair:{L[2]}:review:1", L[2])
        self.assertEqual(sorted(self.ops(run)), [first, first + "|r1", br.second_op(first + "|r1")])
        self.assertIn("held by both re-check samples", run.label_states[L[2]]["last_repair"]["outcome"])
        self.assertEqual(br.infra_failures(run, L[2]), 1)

    def test_an_invalid_second_sample_is_asked_again_from_a_new_slot(self):
        run, ledger, out, sends, to_user = self.run_answers(self.regress(), self.INVALID[1], two_conditions(L[2]))
        self.assertEqual(out, {L[2]: ["committed"]}, to_user)
        self.assertEqual(len(sends), 3)
        first = br.op_id(f"repair:{L[2]}:review:1", L[2])
        s1 = br.second_op(first)
        self.assertEqual({op: o["state"] for op, o in self.ops(run).items()}, {first: "answered", s1: "failed", s1 + "|r1": "answered"})
        self.assertEqual(br.infra_failures(run, L[2]), 1)
        rc = br.own_status(run, ledger, L[2])["row"]["recheck"]
        self.assertEqual(([s["operation"] for s in rc["samples"]], rc["regressions"]), ([first, s1 + "|r1"], []))
        self.assertEqual([x["key"] for x in rc["single_sample_regressions"]], ["r1"])

    def test_invalid_answers_past_the_infrastructure_limit_leave_the_repair_uncharged_and_hold_the_law(self):
        run, ledger, out, sends, to_user = self.run_answers(*self.INVALID)                     # the limit: 3 beyond the first
        self.assertEqual(out, {L[2]: ["review_unavailable"]}, to_user)
        self.assertEqual(len(sends), 4)
        self.assertEqual(br.infra_failures(run, L[2]), 4)
        st = run.label_states[L[2]]
        self.assertEqual((st.get("repairs", 0), "last_repair" in st), (0, False))             # no repair attempt charged
        self.assertTrue(any("retries are spent" in x and "nothing charged" in x for x in to_user), to_user)
        self.assertEqual(br.own_status(run, ledger, L[2])["row"]["findings"][0]["key"], "f1")  # nothing published
        self.assertIn("retries are spent", br.hold_reason(run, L[2], br.own_status(run, ledger, L[2])))

    @staticmethod
    def with_holes(answer_, *holes):
        return {**answer_, "holes": list(holes)}

    @staticmethod
    def c2_hole(key, kind):
        """A hole on C2, located at the law's quoted words and explained; the stand-in places it on the changed rule part."""
        from scripts.tests.test_review_only_closure import at
        return {"key": key, "kind": kind, "item": "condition", "obligation": "O1", "condition": "C2", "at": at(L[2]),
                "reason": "the words leave it open"}

    def test_a_located_hole_the_conditional_credential_may_carry_is_a_note_and_the_candidate_is_kept(self):
        for kind in ("cannot_rate", "ungrounded"):
            with self.subTest(kind=kind):
                run, ledger, fake, out, sends, _ = self.run_world(self.with_holes(two_conditions(L[2]), self.c2_hole("k1", kind)), None)
                self.assertEqual(out, {L[2]: ["committed"]})
                self.assertEqual(len(sends), 1)                                                    # no regression: no second sample
                row = br.own_status(run, ledger, L[2])["row"]
                self.assertEqual((row["recheck"]["resolved"], row["recheck"]["regressions"]), (["f1"], []))
                self.assertIn(("k1", br.RECHECK_NOTE), [(n["key"], n["why"]) for n in row["notes"]])

    def test_a_gap_hole_on_a_changed_part_both_samples_hold_rolls_the_candidate_back(self):
        gap = self.c2_hole("k1", "gap")
        run, ledger, fake, out, sends, _ = self.run_world(self.with_holes(two_conditions(L[2]), gap),
                                                          self.with_holes(two_conditions(L[2]), gap))
        self.assertEqual(out, {L[2]: ["rolled_back"]})
        self.assertEqual(len(sends), 2)
        self.assertIn("held by both re-check samples", run.label_states[L[2]]["last_repair"]["outcome"])
        self.assertEqual(br.own_status(run, ledger, L[2])["row"]["findings"][0]["key"], "f1")  # nothing published

    def test_a_deviation_both_samples_hold_rolls_back_beside_a_carried_hole(self):
        from scripts.tests.test_review_only_closure import spec_finding
        run, ledger, fake, out, sends, _ = self.run_world(self.with_holes(self.regress(), self.c2_hole("k1", "cannot_rate")),
                                                          two_conditions(L[2], spec_finding(L[2], "g1", condition="C2")))
        self.assertEqual(out, {L[2]: ["rolled_back"]})
        self.assertEqual(len(sends), 2)
        outcome = run.label_states[L[2]]["last_repair"]["outcome"]
        self.assertIn("finding deviation", outcome)
        self.assertNotIn("hole cannot_rate", outcome)
        self.assertEqual(br.own_status(run, ledger, L[2])["row"]["findings"][0]["key"], "f1")  # nothing published

class PreExisting(Base):
    """The review line's repair of L-2 (no training data, listed finding f1 on C1) changes N-2, which L-1 composes;
    L-1's re-check, anchored on its own review, reports r1 on its C2, which lies on the changed part."""

    def run_world(self, l1_review: tuple, l1_recheck: tuple):
        from scripts.tests.test_review_only_closure import closing, repairs, spec_finding, without_data
        cm = closing({L[2]: two_conditions(L[2], spec_finding(L[2], "f1"))}, repair_attempts=1)
        run, ledger, training, by_id, fake, seen, persist = cm.__enter__()
        self.addCleanup(cm.__exit__, None, None, None)
        without_data(run, ledger, L[2])
        fake.samples = 2
        run.accepted_nodes[N[1]]["compositions"] = [{"span": "o1", "rule": N[2], "map": {"v": "v"}, "as": "condition"}]
        persist()
        script(fake, L[1], *l1_review)
        review(run, ledger, L[1], persist)
        was = br.own_status(run, ledger, L[1])
        self.assertEqual(was["class"], "spec_clear")
        script(fake, L[2], two_conditions(L[2]))
        script(fake, L[1], *l1_recheck)
        sent = len(fake.sends)
        out = repairs(run, ledger, training, by_id, [])
        return run, ledger, out, [x for x in fake.sends[sent:] if x[0] == L[1]], was["row"]

    def test_a_readers_deviation_on_an_item_its_review_kept_as_a_note_is_no_regression(self):
        from scripts.tests.test_review_only_closure import spec_finding
        r1 = two_conditions(L[1], spec_finding(L[1], "r1", condition="C2"))
        run, ledger, out, sends, was = self.run_world((r1, two_conditions(L[1])), (r1,))   # the review: C2 one sample's finding
        self.assertIn(("C2", spec_checks.SINGLE_SAMPLE), [(n.get("condition"), n["why"]) for n in was["notes"]])
        self.assertEqual(out, {L[2]: ["committed"]})
        self.assertEqual(len(sends), 1)                                                  # no regression: no second sample
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual((row["recheck"]["regressions"], row["recheck"]["changed"].keys() >= {N[2]}), ([], True))
        self.assertIn(("r1", br.RECHECK_RATED), [(n["key"], n["why"]) for n in row["notes"]])
        self.assertEqual(row["disposition"], "spec_clear")

    def test_a_readers_deviation_on_an_item_its_review_found_clear_rolls_the_repair_back(self):
        from scripts.tests.test_review_only_closure import spec_finding
        r1 = two_conditions(L[1], spec_finding(L[1], "r1", condition="C2"))
        run, ledger, out, sends, was = self.run_world((two_conditions(L[1]), two_conditions(L[1])),
                                                      (r1, two_conditions(L[1], spec_finding(L[1], "g1", condition="C2"))))
        self.assertEqual(out, {L[2]: ["rolled_back"]})
        self.assertEqual(len(sends), 2)                                                  # held by both re-check samples
        self.assertEqual(br.own_status(run, ledger, L[1])["row"], was)                   # nothing published


if __name__ == "__main__":
    unittest.main()
