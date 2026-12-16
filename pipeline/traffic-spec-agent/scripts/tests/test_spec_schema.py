"""The installed output schema of the spec reviewer S: the approved file byte for byte, a valid draft 2020-12
schema whose bounds agree with the answer checks; the approved valid and rejected instances (the single-call
contract's eighteen, the occasion and order addition's eleven, with every required conduct carrying its occasion,
order and their two ratings, the behaviour difference, approval and `rated_as` cases of the precision revision, the
conduct and premise cases of its second revision, and the open premise's quote, other meaning and verdict and the
removed data conditions of its third; an anchored re-review's withdrawals and added-condition ids); and the synthetic
occasion and order cases through the answer checks."""
import copy
import hashlib
import json
import unittest

from jsonschema import Draft202012Validator

from harness.phases import spec_checks as K
from harness.phases.spec_render import entry_id

#: sha256 of the approved single-call output schema.
SCHEMA_SHA256 = "71b8ea303ac7dc113e0d2d2103399e7346eb0a0ea0297527096b9b8a534e66f0"
V = Draft202012Validator(K.schema())

LOC = {"rule": "N1", "path": "obl"}


def rating(r="full_match", loc=None, **kw):
    a = {"rating": r, "location": LOC if loc is None else loc, "reason": "why", "reading_adopted": ""}
    if r == "major_deviation":
        a["distinction_changed"] = "action"
    if r == "minor_deviation":
        a["approved_abstraction"] = {"section": entry_id(8, 1), "quote": "read through the measure"}
    if r == "cannot_rate":
        a["cannot_rate_reason"] = "undecidable"
    a.update(kw)
    return a


def time_rating(r="full_match", loc=None, **kw):
    a = rating(r, loc, **kw)
    if r == "major_deviation" and "distinction_changed" not in kw:
        a["distinction_changed"] = "time_or_order"
    return a


TERM = {"term": "driver", "atom": None, "grounding": "every person who drives", "grounding_source": "def:driver",
        "status": "grounded"}
TIME = {"occasion": {"event_quote": "entering", "each": "each", "quote": "each time"},
        "order": {"relation": "before", "anchor_quote": "entering"},
        "occasion_rating": time_rating(), "order_rating": time_rating()}


def cond(kind="subject", r=None, cid="c1", **kw):
    c = dict(r or rating(), id=cid, kind=kind, quote="A driver", quote_source="T-1", terms=[dict(TERM)])
    if kind == "required_conduct":
        c.update(copy.deepcopy(TIME))
    c.update(kw)
    return c


def answer(conds=None, comb=None, extras=None):
    ob = {"id": "o1", "quote": "A driver shall stop", "quote_source": "T-1",
          "conditions": conds if conds is not None else [cond(), cond("required_conduct", cid="c2")]}
    if comb is not False:
        ob["combination"] = comb or rating()
    return {"obligations": [ob], "rule_extra_conditions": extras if extras is not None else []}


def errors(a):
    return list(V.iter_errors(a))


def keywords(a):
    """Every schema keyword an instance fails, its sub-errors included."""
    out, todo = set(), errors(a)
    while todo:
        e = todo.pop()
        out.add(e.validator)
        todo += list(e.context or [])
    return out


class File(unittest.TestCase):
    def test_bytes_are_the_approved_file(self):
        self.assertEqual(hashlib.sha256(K.SCHEMA_PATH.read_bytes()).hexdigest(), SCHEMA_SHA256)

    def test_valid_draft_2020_12(self):
        Draft202012Validator.check_schema(K.schema())
        self.assertEqual(K.schema()["$schema"], "https://json-schema.org/draft/2020-12/schema")

    def test_condition_bound_agrees_with_the_schema(self):
        """The schema admits up to obligations × conditions per obligation; the answer check's bound lies below that,
        so it bites, and at least one condition is always required."""
        s = K.schema()
        obs = s["properties"]["obligations"]
        per = obs["items"]["properties"]["conditions"]
        self.assertEqual((obs["minItems"], per["minItems"]), (1, 1))
        self.assertLess(K.MAX_CONDITIONS, obs["maxItems"] * per["maxItems"])
        self.assertEqual((obs["maxItems"], per["maxItems"], K.MAX_CONDITIONS), (24, 40, 400))


class SingleCallInstances(unittest.TestCase):
    """Six valid and twelve rejected instances of the single-call contract."""

    VALID = {
        "full match": answer(),
        "major, missing": answer([cond(), cond("required_conduct", rating("major_deviation", "missing"), cid="c2")]),
        "unsupported minor": answer([cond(r=rating("minor_deviation", approved_abstraction={"section": entry_id(8, 0),
                                                                                            "quote": "an introduction"})),
                                     cond("required_conduct", cid="c2")]),
        "minor with approval": answer([cond(r=rating("minor_deviation")), cond("required_conduct", cid="c2")]),
        "cannot rate": answer([cond(r=rating("cannot_rate", "missing")), cond("required_conduct", cid="c2")]),
        "added condition without supporting quote": answer(extras=[
            {"location": LOC, "effect": "narrows", "distinction_changed": "place", "reason": "added", "law_context": None}]),
    }

    def test_valid(self):
        for name, a in self.VALID.items():
            self.assertEqual(errors(a), [], name)
            rc = [c for ob in a["obligations"] for c in ob["conditions"] if c["kind"] == "required_conduct"]
            self.assertTrue(rc and all({"occasion", "order", "occasion_rating", "order_rating"} <= set(c) for c in rc), name)

    def rejected(self):
        a = answer()
        out = {}
        x = copy.deepcopy(a); x["note"] = 1; out["unknown field at the top"] = x
        x = copy.deepcopy(a); x["obligations"][0]["note"] = 1; out["unknown field in an obligation"] = x
        x = copy.deepcopy(a); x["obligations"][0]["conditions"][0]["note"] = 1; out["unknown field in a condition"] = x
        x = copy.deepcopy(a); x["obligations"][0]["combination"]["note"] = 1; out["unknown field in a combination"] = x
        out["no combination"] = answer(comb=False)
        x = copy.deepcopy(a); del x["obligations"][0]["conditions"][0]["reason"]; out["rating without reason"] = x
        r = rating("major_deviation"); del r["distinction_changed"]
        out["major without distinction"] = answer([cond(r=r), cond("required_conduct", cid="c2")])
        r = rating("minor_deviation"); del r["approved_abstraction"]
        out["minor without approved abstraction"] = answer([cond(r=r), cond("required_conduct", cid="c2")])
        r = rating("cannot_rate"); del r["cannot_rate_reason"]
        out["cannot rate without reason"] = answer([cond(r=r), cond("required_conduct", cid="c2")])
        out["full match located missing"] = answer([cond(r=rating(loc="missing")), cond("required_conduct", cid="c2")])
        out["minor located missing"] = answer([cond(r=rating("minor_deviation", "missing")), cond("required_conduct", cid="c2")])
        out["grounded term with empty source"] = answer([cond(terms=[dict(TERM, grounding_source="")]),
                                                         cond("required_conduct", cid="c2")])
        return out

    EXPECT = {"unknown field at the top": "additionalProperties", "unknown field in an obligation": "additionalProperties",
              "unknown field in a condition": "unevaluatedProperties", "unknown field in a combination": "unevaluatedProperties",
              "no combination": "required", "rating without reason": "required", "major without distinction": "required",
              "minor without approved abstraction": "required", "cannot rate without reason": "required",
              "full match located missing": "type", "minor located missing": "type",
              "grounded term with empty source": "minLength"}

    def test_rejected(self):
        r = self.rejected()
        self.assertEqual(sorted(r), sorted(self.EXPECT))
        for name, a in r.items():
            self.assertIn(self.EXPECT[name], keywords(a), name)


class OccasionOrderInstances(unittest.TestCase):
    """One valid instance, nine rejected, and one valid instance with a time rating major located missing."""

    def conduct(self, **kw):
        return cond("required_conduct", cid="c2", **kw)

    def test_valid(self):
        self.assertEqual(errors(answer([cond(), self.conduct()])), [])
        a = answer([cond(), self.conduct(occasion_rating=time_rating("major_deviation", "missing"))])
        self.assertEqual(errors(a), [])

    def test_rejected(self):
        c = self.conduct()
        no_occ = {k: v for k, v in c.items() if k != "occasion"}
        no_ord_r = {k: v for k, v in c.items() if k != "order_rating"}
        r = time_rating("major_deviation"); del r["distinction_changed"]
        cases = {
            "no occasion": no_occ,
            "order rating distinction action": self.conduct(order_rating=time_rating("major_deviation", distinction_changed="action")),
            "each not open, quote empty": self.conduct(occasion={"event_quote": "entering", "each": "each", "quote": ""}),
            "relation none with anchor": self.conduct(order={"relation": "none", "anchor_quote": "entering"}),
            "time rating unknown field": self.conduct(order_rating=dict(time_rating(), note=1)),
            "time major without distinction": self.conduct(occasion_rating=r),
            "time full match located missing": self.conduct(order_rating=time_rating(loc="missing")),
            "no order rating": no_ord_r,
        }
        expect = ("required", "const", "minLength", "const", "unevaluatedProperties", "required", "type", "required", "not")
        rejected = [answer([cond(), x]) for x in cases.values()]
        rejected.append(answer([cond(occasion=copy.deepcopy(TIME["occasion"])), c]))      # a subject with an occasion
        self.assertEqual(len(rejected), 9)
        for name, a, kw in zip(list(cases) + ["subject with occasion"], rejected, expect):
            self.assertIn(kw, keywords(a), name)


CONDUCT = {"road_users": "the driver", "event": "entering the place", "observations": "the approach and the entry"}
BD = {"situation": "a driver enters without stopping", "words_verdict": "breaks", "rule_verdict": "complies",
      "rule_basis": [LOC], "parameters": [{"name": "stop_speed", "value": "0.1 m/s"}], "readings": [entry_id(8, 1)],
      "concerns": "rule", "conduct": dict(CONDUCT), "words_premises": []}
EXTRA = {"location": LOC, "effect": "narrows", "distinction_changed": "place", "reason": "added", "law_context": None}


class PrecisionInstances(unittest.TestCase):
    """The behaviour difference: allowed on a minor or major rating of a condition, an occasion, an order and a
    combination and on an extra condition, never on a full match or cannot_rate; its verdicts, basis, concerns and
    corpus source; an extra condition's approval and `rated_as`; a condition without terms."""

    def with_main(self, r):
        return answer([cond(r=r), cond("required_conduct", cid="c2")])

    def test_valid(self):
        corpus = dict(copy.deepcopy(BD), concerns="corpus", corpus_source="def:driver")
        cases = {
            "major with a scenario": self.with_main(rating("major_deviation", behaviour_difference=copy.deepcopy(BD))),
            "minor with a scenario": self.with_main(rating("minor_deviation", behaviour_difference=copy.deepcopy(BD))),
            "corpus with its source": self.with_main(rating("major_deviation", behaviour_difference=corpus)),
            "unknown rule verdict, no parameter or reading": self.with_main(rating("major_deviation", behaviour_difference=dict(
                copy.deepcopy(BD), rule_verdict="unknown", parameters=[], readings=[]))),
            "time rating with a scenario": answer([cond(), cond("required_conduct", cid="c2", order_rating=time_rating(
                "major_deviation", behaviour_difference=copy.deepcopy(BD)))]),
            "combination with a scenario": answer(comb=rating("major_deviation", behaviour_difference=copy.deepcopy(BD))),
            "extra with approval, scenario and rated_as": answer(extras=[dict(EXTRA, approved_abstraction={
                "section": entry_id(9, 1), "quote": "q"}, behaviour_difference=copy.deepcopy(BD),
                rated_as={"obligation": "o1", "condition": "c1"})]),
            "condition without terms": answer([cond(terms=[]), cond("required_conduct", cid="c2")]),
        }
        for name, a in cases.items():
            self.assertEqual(errors(a), [], name)

    def test_rejected(self):
        def bd(**kw):
            return dict(copy.deepcopy(BD), **kw)
        no_cs = bd(concerns="corpus")
        no_basis = bd()
        no_basis.pop("rule_basis")
        cases = {
            "full match with a scenario": (self.with_main(rating(behaviour_difference=bd())), "not"),
            "cannot rate with a scenario": (self.with_main(rating("cannot_rate", behaviour_difference=bd())), "not"),
            "corpus without its source": (self.with_main(rating("major_deviation", behaviour_difference=no_cs)), "required"),
            "a source without corpus": (self.with_main(rating("major_deviation", behaviour_difference=bd(corpus_source="d"))),
                                        "not"),
            "empty rule basis": (self.with_main(rating("major_deviation", behaviour_difference=bd(rule_basis=[]))), "minItems"),
            "no rule basis": (self.with_main(rating("major_deviation", behaviour_difference=no_basis)), "required"),
            "words verdict unknown": (self.with_main(rating("major_deviation", behaviour_difference=bd(words_verdict="unknown"))),
                                      "enum"),
            "unknown concern": (self.with_main(rating("major_deviation", behaviour_difference=bd(concerns="law"))), "enum"),
            "scenario unknown field": (self.with_main(rating("major_deviation", behaviour_difference=bd(note=1))),
                                       "additionalProperties"),
            "parameter without value": (self.with_main(rating("major_deviation", behaviour_difference=bd(
                parameters=[{"name": "stop_speed"}]))), "required"),
            "rated_as without condition": (answer(extras=[dict(EXTRA, rated_as={"obligation": "o1"})]), "required"),
            "rated_as id too long": (answer(extras=[dict(EXTRA, rated_as={"obligation": "o" * 33, "condition": "c1"})]),
                                     "maxLength"),
            "extra approval without quote": (answer(extras=[dict(EXTRA, approved_abstraction={"section": "s"})]), "required"),
            "extra scenario with an unknown verdict": (answer(extras=[dict(EXTRA, behaviour_difference=bd(rule_verdict="x"))]),
                                                    "enum"),
        }
        for name, (a, kw) in cases.items():
            self.assertIn(kw, keywords(a), name)


EXPLICIT = {"basis": "explicit", "premise": "the duty attaches to each entry", "quote": "each time", "quote_source": "T-1"}
APPROVED = {"basis": "approved", "premise": "a signal is read from its state", "entry": "OR-0001", "quote": "read"}
OPEN = {"basis": "open", "premise": "the place is the near side", "quote": "the place", "quote_source": "T-1",
        "question": "whether the place is the near or the far side of the junction",
        "alternative_meaning": "the far side of the junction", "verdict_under_alternative": "complies"}
DATA = {"property": "region_drawn", "condition": "the place is drawn as one region"}


class RevisionTwoInstances(unittest.TestCase):
    """The behaviour difference's conduct and premises, and its data conditions, which revision three removed: six valid
    and fourteen rejected instances."""

    def with_bd(self, **kw):
        b = dict(copy.deepcopy(BD), **kw)
        for k in [k for k, v in kw.items() if v is None]:
            b.pop(k)
        return answer([cond(r=rating("major_deviation", behaviour_difference=b)), cond("required_conduct", cid="c2")])

    def test_valid(self):
        cases = {
            "no premise": self.with_bd(),
            "explicit with occurrence": self.with_bd(words_premises=[dict(EXPLICIT, occurrence=2)]),
            "approved": self.with_bd(words_premises=[dict(APPROVED)]),
            "open without an entry": self.with_bd(words_premises=[dict(OPEN)]),
            "open with an entry and an occurrence": self.with_bd(words_premises=[dict(OPEN, entry="OR-0002", occurrence=2)]),
            "open whose other verdict is the words' own": self.with_bd(words_premises=[dict(OPEN,
                                                                                          verdict_under_alternative="breaks")]),
        }
        for name, a in cases.items():
            self.assertEqual(errors(a), [], name)

    def test_rejected(self):
        no_quote = dict(EXPLICIT)
        no_quote.pop("quote")
        no_entry = dict(APPROVED)
        no_entry.pop("entry")
        def open_without(field):
            p = dict(OPEN)
            p.pop(field)
            return self.with_bd(words_premises=[p])
        cases = {
            "no conduct": (self.with_bd(conduct=None), "required"),
            "explicit without quote": (self.with_bd(words_premises=[no_quote]), "oneOf"),
            "approved without entry": (self.with_bd(words_premises=[no_entry]), "oneOf"),
            **{f"open without {f}": (open_without(f), "oneOf")
               for f in ("premise", "quote", "quote_source", "question", "alternative_meaning", "verdict_under_alternative")},
            "open with an unknown verdict": (self.with_bd(words_premises=[dict(OPEN, verdict_under_alternative="unknown")]),
                                             "oneOf"),
            "open with occurrence 0": (self.with_bd(words_premises=[dict(OPEN, occurrence=0)]), "oneOf"),
            "open with an unknown field": (self.with_bd(words_premises=[dict(OPEN, data_conditions=[])]), "oneOf"),
            "a data condition": (self.with_bd(data_conditions=[dict(DATA)]), "additionalProperties"),
            "no data condition, but the field": (self.with_bd(data_conditions=[]), "additionalProperties"),
        }
        for name, (a, kw) in cases.items():
            self.assertIn(kw, keywords(a), name)


LAW = "A driver shall stop before entering the place each time the driver enters it."
CTX = {"law_id": "T-1", "version": "v0", "closure": ["A", "B"],
       "sources": {"T-1": LAW, "def:driver": "Driver means every person who drives a vehicle."},
       "kinds": {"T-1": "law", "def:driver": "definition"},
       "approved": {},
       "index": [{"rule": r, "path": p} for r, p in (("A", "obl"), ("A", "obl.trigger"), ("A", "obl.since.bound"),
                                                     ("B", "obl"), ("B", "obl.trigger"), ("B", "obl.within.length"))]}


def scenario(rule, path="obl"):
    """A behaviour difference the checks accept on CTX: the verdicts differ and its basis is indexed."""
    return {"situation": "the driver stops for an earlier entry only", "words_verdict": "breaks", "rule_verdict": "complies",
            "rule_basis": [{"rule": rule, "path": path}], "parameters": [], "readings": [], "concerns": "rule",
            "conduct": dict(CONDUCT), "words_premises": []}


class SyntheticOccasionOrder(unittest.TestCase):
    """A duty to stop before entering a place, attached to each entry. Rule A bounds its look-back by the previous exit;
    rule B looks back a fixed length; a variant of A has no trigger for the entry."""

    def run_answer(self, rule, occ=None, order=None, main=None):
        L = lambda p: {"rule": rule, "path": p}  # noqa: E731
        subject = {"id": "c1", "kind": "subject", "quote": "A driver", "quote_source": "T-1", "occurrence": 1,
                   "terms": [{"term": "driver", "atom": None, "grounding": "every person who drives",
                              "grounding_source": "def:driver", "status": "grounded"}],
                   "rating": "full_match", "location": L("obl"), "reason": "same", "reading_adopted": ""}
        conduct = dict(main or {"rating": "full_match", "location": L("obl"), "reason": "same", "reading_adopted": ""},
                       id="c2", kind="required_conduct", quote="shall stop", quote_source="T-1",
                       terms=[{"term": "stop", "atom": None, "grounding": "", "grounding_source": "", "status": "ungrounded"}],
                       occasion={"event_quote": "entering the place", "each": "each", "quote": "each time"},
                       order={"relation": "before", "anchor_quote": "entering the place"},
                       occasion_rating=occ or {"rating": "full_match", "location": L("obl.trigger"), "reason": "each entry",
                                               "reading_adopted": ""},
                       order_rating=order or {"rating": "full_match", "location": L("obl.since.bound" if rule == "A"
                                                                                    else "obl.within.length"),
                                              "reason": "bounded by the previous exit", "reading_adopted": ""})
        a = {"obligations": [{"id": "o1", "quote": "A driver shall stop before entering the place", "quote_source": "T-1",
                              "conditions": [subject, conduct],
                              "combination": {"rating": "full_match", "location": L("obl"), "reason": "same",
                                              "reading_adopted": ""}}],
             "rule_extra_conditions": []}
        self.assertEqual(errors(a), [])
        p = K.answer_problems(a, CTX)
        self.assertEqual(p, [])
        d = K.derive(a, CTX)
        return a, d, sorted(f["kind"] for f in d["findings"])

    def test_rule_a_no_finding(self):
        _a, d, kinds = self.run_answer("A")
        self.assertEqual((kinds, [h["kind"] for h in d["holes"]]), ([], ["ungrounded"]))

    def test_rule_b_order_finding_on_the_look_back(self):
        _a, d, kinds = self.run_answer("B", order={"rating": "major_deviation", "location": {"rule": "B", "path": "obl.within.length"},
                                                   "distinction_changed": "time_or_order", "reason": "fixed length",
                                                   "reading_adopted": "", "behaviour_difference": scenario("B", "obl.within.length")})
        f = d["findings"][0]
        self.assertEqual((kinds, f["location"], f["distinction_changed"], f["law_quote"]),
                         (["order"], {"rule": "B", "path": "obl.within.length"}, "time_or_order", "entering the place"))

    def test_rule_a_without_trigger_occasion_finding(self):
        _a, d, kinds = self.run_answer("A", occ={"rating": "major_deviation", "location": "missing",
                                                 "distinction_changed": "time_or_order", "reason": "no trigger",
                                                 "reading_adopted": "", "behaviour_difference": scenario("A")})
        self.assertEqual((kinds, d["findings"][0]["location"]), (["occasion"], "missing"))

    def test_main_missing_gives_no_sub_findings(self):
        _a, d, kinds = self.run_answer("A", main={"rating": "major_deviation", "location": "missing",
                                                  "distinction_changed": "action", "reason": "absent",
                                                  "reading_adopted": "", "behaviour_difference": scenario("A")},
                                       occ={"rating": "major_deviation", "location": "missing",
                                            "distinction_changed": "time_or_order", "reason": "no trigger",
                                            "reading_adopted": ""})
        self.assertEqual(kinds, ["missing_condition"])
        self.assertEqual(d["findings"][0]["attached"]["occasion_rating"]["rating"], "major_deviation")

    def test_schema_invalid_variants(self):
        a, _d, _k = self.run_answer("A")
        x = copy.deepcopy(a)
        del x["obligations"][0]["conditions"][1]["order_rating"]
        self.assertNotEqual(errors(x), [])
        x = copy.deepcopy(a)
        x["obligations"][0]["conditions"][0]["occasion"] = {"event_quote": "", "each": "open", "quote": ""}
        self.assertNotEqual(errors(x), [])
        got, p = K.check_answer(json.dumps(x), "completed", CTX)
        self.assertEqual((got, K.disposition(p, None, "strict")), (None, "spec_failed"))


if __name__ == "__main__":
    unittest.main()
