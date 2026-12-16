"""Anchored re-review of the spec reviewer S, the harness side (`spec_checks`): the ids of added conditions, the earlier
items an answer is asked to assess again and how they are located on a new context, the checks that every earlier
item is given again on the same words or withdrawn, and the comparison of an anchored answer with the row it is
anchored on by id (covered, uncovered, reviewed, resolved, new), with the fallback to the span correspondence for an
answer anchored on another row. Every context is built by hand on the helpers of `test_spec_checks`; nothing renders,
nothing is sent."""
import copy
import unittest

from jsonschema import Draft202012Validator

from harness.phases import spec_checks as K
from scripts.tests.test_spec_checks import CTX, L, answer, cond, conduct, extra, rating

SHA = "a" * 64


def earlier_answer(c1=None, extras=None):
    """The earlier answer: o1 with c1 (a subject; a major deviation by default, a finding) and c2 (a required
    conduct), and one added condition at `app` (a finding)."""
    return answer(conds=[cond("c1", r=c1 or rating("major_deviation", loc=L("bind[0]"))), conduct()],
                  extras=[extra()] if extras is None else extras)


def row_of(a, ctx=CTX, sha=SHA):
    d = K.derive(a, ctx)
    return {"law_id": "T-1", "answer_sha": sha, "findings": d["findings"], "holes": d["holes"], "disposition": "spec_finding"}


def anchored_ctx(a, ctx=CTX, sha=SHA):
    return dict(copy.deepcopy(CTX), earlier={**K.locate_earlier(K.earlier_items(a, ctx), CTX), "answer_sha": sha})


def again(a, ids=("x1",)):
    """`a` given again as an anchored answer: every added condition under the earlier id."""
    b = copy.deepcopy(a)
    for e, i in zip(b["rule_extra_conditions"], ids):
        e["id"] = i
    return b


class ExtraIds(unittest.TestCase):
    def test_given_assigned_and_taken(self):
        a = answer(extras=[extra(), extra(id="x1"), extra(), extra(id="n9")])
        self.assertEqual(K.extra_ids(a), ["x2", "x1", "x3", "n9"])
        self.assertEqual(K.extra_ids(a, taken=["x2"]), ["x3", "x1", "x4", "n9"])

    def test_rows_carry_the_id(self):
        d = K.derive(answer(extras=[extra(), extra(id="k")]), CTX)
        self.assertEqual([f["extra"] for f in d["findings"]], ["x1", "k"])

    def test_assigned_ids_skip_the_earlier_ones_shown(self):
        ctx = anchored_ctx(earlier_answer())
        d = K.derive(answer(extras=[extra(id="x1"), extra()]), ctx)
        self.assertEqual([f["extra"] for f in d["findings"]], ["x1", "x2"])


class EarlierItems(unittest.TestCase):
    def test_items_carry_no_rating(self):
        items = K.earlier_items(earlier_answer(), CTX)
        ob = items["obligations"][0]
        self.assertEqual(set(ob), {"id", "quote", "quote_source", "occurrence", "conditions"})
        self.assertEqual([set(c) for c in ob["conditions"]], [{"id", "kind", "quote", "quote_source", "occurrence"}] * 2)
        self.assertEqual([(c["id"], c["kind"]) for c in ob["conditions"]], [("c1", "subject"), ("c2", "required_conduct")])
        self.assertEqual(items["rule_extra_conditions"], [{"id": "x1", "location": L("app")}])

    def test_located_and_dropped(self):
        located = K.locate_earlier(K.earlier_items(earlier_answer(), CTX), CTX)
        ob = located["obligations"][0]
        self.assertEqual(ob["at"], K.span(CTX, "T-1", ob["quote"], 1))
        self.assertEqual([c["at"] for c in ob["conditions"]], [K.span(CTX, "T-1", "A driver", 1), K.span(CTX, "T-1", "shall stop", 1)])
        self.assertEqual(located["dropped"], [])
        ctx = copy.deepcopy(CTX)
        ctx["sources"]["T-1"] = "A driver shall halt."
        located = K.locate_earlier(K.earlier_items(earlier_answer(), CTX), ctx)
        self.assertEqual(located["obligations"], [])
        self.assertEqual([d["item"] for d in located["dropped"]], ["obligation"])
        self.assertEqual(located["rule_extra_conditions"], [{"id": "x1", "location": L("app")}])

    def test_shown_items_have_no_span(self):
        shown = K.shown_items(K.locate_earlier(K.earlier_items(earlier_answer(), CTX), CTX))
        self.assertNotIn("at", shown["obligations"][0])
        self.assertTrue(all("at" not in c for c in shown["obligations"][0]["conditions"]))


class Problems(unittest.TestCase):
    def setUp(self):
        self.a = earlier_answer()
        self.ctx = anchored_ctx(self.a)

    def problems(self, b):
        return K.answer_problems(b, self.ctx)

    def test_given_again_whole_is_valid(self):
        self.assertEqual(self.problems(again(self.a)), [])

    def test_new_items_with_new_ids_are_valid(self):
        b = again(self.a)
        b["obligations"][0]["conditions"].append(cond("c3", "precondition", "the signal is red"))
        b["rule_extra_conditions"].append(extra(id="x2", loc=L("obl")))
        self.assertEqual(self.problems(b), [])

    def test_an_item_neither_given_nor_withdrawn(self):
        b = again(self.a)
        del b["obligations"][0]["conditions"][0]
        self.assertEqual(len(self.problems(b)), 1)
        b = again(self.a)
        b["rule_extra_conditions"] = []
        self.assertIn("'x1' is neither given again nor withdrawn", self.problems(b)[0])
        b = again(self.a)
        b["obligations"][0]["id"] = "o9"
        self.assertIn("'o1' is neither given again nor withdrawn", self.problems(b)[0])

    def test_withdrawn_with_a_reason_is_valid(self):
        b = again(self.a)
        del b["obligations"][0]["conditions"][0]
        b["rule_extra_conditions"] = []
        b["withdrawn"] = [{"item": "condition", "obligation": "o1", "condition": "c1", "reason": "r"},
                          {"item": "extra", "extra": "x1", "reason": "r"}]
        self.assertEqual(self.problems(b), [])

    def test_a_withdrawn_obligation_withdraws_its_conditions(self):
        b = again(self.a)
        b["obligations"] = [dict(b["obligations"][0], id="o2", quote="A driver shall stop before entering the crosswalk unless")]
        b["withdrawn"] = [{"item": "obligation", "obligation": "o1", "reason": "r"}]
        self.assertEqual(self.problems(b), [])

    def test_given_and_withdrawn(self):
        b = again(self.a)
        b["withdrawn"] = [{"item": "condition", "obligation": "o1", "condition": "c2", "reason": "r"}]
        self.assertIn("both given again and withdrawn", self.problems(b)[0])

    def test_withdrawal_of_no_earlier_item(self):
        b = again(self.a)
        b["withdrawn"] = [{"item": "extra", "extra": "x7", "reason": "r"},
                          {"item": "condition", "obligation": "o1", "condition": "c9", "reason": "r"}]
        self.assertEqual(len(self.problems(b)), 2)

    def test_kind_or_words_changed(self):
        b = again(self.a)
        b["obligations"][0]["conditions"][0]["kind"] = "precondition"
        self.assertIn("given again as 'precondition'", self.problems(b)[0])
        b = again(self.a)
        b["obligations"][0]["conditions"][1]["quote"] = "shall stop before"
        self.assertIn("other words", self.problems(b)[0])
        b = again(self.a)
        b["obligations"][0]["conditions"][0]["occurrence"] = 2
        self.assertIn("other words", self.problems(b)[0])

    def test_condition_moved_to_another_obligation(self):
        b = again(self.a)
        moved = b["obligations"][0]["conditions"].pop(0)
        b["obligations"].append({"id": "o2", "quote": "unless an officer directs otherwise", "quote_source": "T-1",
                                 "conditions": [moved], "combination": rating(loc=L("obl"))})
        self.assertEqual(len(self.problems(b)), 1)

    def test_first_review_takes_no_withdrawal_and_unique_extra_ids(self):
        b = answer(extras=[extra(id="k"), extra(id="k")])
        b["withdrawn"] = [{"item": "extra", "extra": "k", "reason": "r"}]
        p = K.answer_problems(b, CTX)
        self.assertEqual(len(p), 2, p)


class Changes(unittest.TestCase):
    def setUp(self):
        self.a = earlier_answer()
        self.old = row_of(self.a)
        self.ctx = anchored_ctx(self.a)

    def changes(self, b):
        self.assertEqual(K.answer_problems(b, self.ctx), [])
        return K.finding_changes(self.old, row_of(b, self.ctx, "b" * 64), b, self.ctx)

    def test_old_findings(self):
        self.assertEqual(sorted(f["kind"] for f in self.old["findings"]), ["added_condition", "deviation"])

    def test_the_same_answer_is_all_reviewed(self):
        ch = self.changes(again(self.a))
        self.assertEqual((ch.new, ch.resolved, ch.pending, ch.uncovered, ch.held), ((), (), (), (), ()))
        self.assertEqual(len(ch.reviewed), 2)
        self.assertTrue(K.covers(self.old, again(self.a), self.ctx))

    def test_a_relabelled_distinction_is_the_same_finding(self):
        b = again(self.a)
        b["obligations"][0]["conditions"][0]["distinction_changed"] = "road_users"
        b["rule_extra_conditions"][0].update(distinction_changed="action", effect="widens")
        ch = self.changes(b)
        self.assertEqual((ch.new, ch.resolved, len(ch.reviewed)), ((), (), 2))

    def test_resolved_and_new(self):
        b = again(self.a)
        b["obligations"][0]["conditions"][0] = cond("c1")
        b["obligations"][0]["conditions"][1] = conduct(r=rating("major_deviation"))
        b["rule_extra_conditions"] = [extra(id="x2", loc=L("obl"))]
        b["withdrawn"] = [{"item": "extra", "extra": "x1", "reason": "the rules no longer impose it"}]
        ch = self.changes(b)
        self.assertEqual((len(ch.resolved), len(ch.new), ch.reviewed, ch.uncovered), (2, 2, (), ()))

    def test_withdrawn_or_unrated_item_is_uncovered(self):
        b = again(self.a)
        del b["obligations"][0]["conditions"][0]
        b["withdrawn"] = [{"item": "condition", "obligation": "o1", "condition": "c1", "reason": "not a condition"}]
        ch = self.changes(b)
        self.assertEqual(len(ch.uncovered), 1)
        self.assertIn("not a condition", ch.evidence()[0]["reason"])
        b = again(self.a)
        b["obligations"][0]["conditions"][0] = cond("c1", r=rating("cannot_rate", loc=L("bind[0]")))
        self.assertEqual(len(self.changes(b).uncovered), 1)
        self.assertFalse(K.covers(self.old, b, self.ctx))

    def test_dropped_item_is_uncovered(self):
        ctx = copy.deepcopy(self.ctx)
        ctx["earlier"]["obligations"] = []
        ctx["earlier"]["dropped"] = [{"item": "obligation", "obligation": "o1", "condition": None, "why": "w"}]
        b = again(self.a)
        b["obligations"][0]["id"] = "o2"
        ch = K.finding_changes(self.old, row_of(b, ctx), b, ctx)
        self.assertEqual(len(ch.uncovered), 1)
        self.assertEqual(ch.pending, ())

    def test_old_added_condition_without_id_matched_by_node(self):
        old = copy.deepcopy(self.old)
        for f in old["findings"]:
            f.pop("extra", None)
        b = again(self.a)
        b["rule_extra_conditions"][0]["id"] = "x5"
        ch = K.finding_changes(old, row_of(b, self.ctx), b, self.ctx)
        self.assertEqual((ch.new, ch.resolved), ((), ()))

    def test_anchored_on_another_row_falls_back_to_spans(self):
        old = dict(self.old, answer_sha="c" * 64)
        self.assertFalse(K.anchored_on(old, self.ctx))
        b = again(self.a)
        ch = K.finding_changes(old, row_of(b, self.ctx), b, self.ctx)
        self.assertEqual(K.finding_changes(old, row_of(b, self.ctx), b, dict(self.ctx, earlier=None)).targets.keys(),
                         ch.targets.keys())


@unittest.skipUnless("withdrawn" in K.schema().get("properties", {}), "the installed schema admits no anchored answer")
class Schema(unittest.TestCase):
    """The installed schema admits an anchored answer's withdrawals and added-condition ids, and nothing more."""

    def test_valid(self):
        v = Draft202012Validator(K.schema())
        b = again(earlier_answer())
        b["withdrawn"] = [{"item": "obligation", "obligation": "o2", "reason": "r"},
                          {"item": "condition", "obligation": "o1", "condition": "c3", "reason": "r"},
                          {"item": "extra", "extra": "x2", "reason": "r"}]
        self.assertEqual([e.message for e in v.iter_errors(b)], [])
        self.assertEqual([e.message for e in v.iter_errors(earlier_answer())], [])

    def test_rejected(self):
        v = Draft202012Validator(K.schema())
        for w in ({"item": "condition", "obligation": "o1", "reason": "r"}, {"item": "extra", "extra": "x1"},
                  {"item": "obligation", "obligation": "o1", "reason": ""}, {"item": "rule", "extra": "x1", "reason": "r"},
                  {"item": "extra", "extra": "x1", "obligation": "o1", "reason": "r"}):
            b = dict(again(earlier_answer()), withdrawn=[w])
            self.assertTrue(list(v.iter_errors(b)), w)
        b = again(earlier_answer(), ids=("",))
        self.assertTrue(list(v.iter_errors(b)))


if __name__ == "__main__":
    unittest.main()
