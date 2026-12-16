"""Answer checks, derivation and disposition of the spec reviewer S: every check (source kinds included) and every
row of the derivation table, each with a valid and a failing instance; each validity condition of a behaviour
difference; what invalidates a whole answer and what is handled where it occurs; alias resolution and the
normalisation of quotes; the stable keys of findings and holes; presentation clusters; candidate findings; the bounded
policy; the coverage of earlier findings by a new answer; the status and size checks of a received answer; the
reviewer's judge; quotes of a text that carries part marks (located only wholly inside one part). Every instance
validates against the installed output schema, and every context is built by hand.

A deviation rated here gives by default a valid behaviour difference concerning the rules (`BD`), so it is a finding
unless a test says otherwise; other modules' tests build on these helpers."""
import copy
import gzip
import json
import unittest
from pathlib import Path

from jsonschema import Draft202012Validator

from harness.phases import spec_checks as K
from harness.phases.spec_render import entry_id

VALIDATOR = Draft202012Validator(K.schema())

LAW = ("A driver shall stop before entering the crosswalk each time the signal is red.\n"
       "A driver shall stop before entering the crosswalk unless an officer directs otherwise.")
ABS = "**Observable reading.** A word with no observable counterpart is read through the conduct it refers to."
CTX = {
    "law_id": "T-1", "version": "v0",
    "sources": {"T-1": LAW,
                "def:driver": "“Driver” means every person who drives or is in actual physical control of a vehicle.",
                "def:crosswalk": "crosswalk means any marked crosswalk.",
                "atom:ev.stopped": "ev.stopped(u): the road user u is stationary.",
                "abs.observable": ABS,
                "abs.scope": "Scope reading. A signal is read from the device state the trace shows.",
                "conv.other": "Lane markings are read from the map the trace carries."},
    "kinds": {"T-1": "law", "def:driver": "definition", "def:crosswalk": "definition", "atom:ev.stopped": "atom",
              "abs.observable": "convention", "abs.scope": "convention", "conv.other": "convention"},
    "approved": {"abs.observable": ABS,
                 "abs.scope": "Scope reading. A signal is read from the device state the trace shows."},
    "index": [{"rule": "N1", "path": p} for p in ("bind[0]", "app", "obl", "obl.implies[0]", "obl.implies[1]",
                                                   "obl.implies[1].within.body", "obl.implies[1].within.length")]
             + [{"rule": "N2", "path": "obl"}],
    "closure": ["N1", "N2"],
    "aliases": [],
    "params": [{"name": "stop_speed", "shown": "0.1 m/s"}, {"name": "look_back", "shown": "30 m"}],
}
L = lambda p, r="N1": {"rule": r, "path": p}  # noqa: E731
TERM = {"term": "driver", "atom": None, "grounding": "every person who drives", "grounding_source": "def:driver",
        "status": "grounded"}
OK = {"rating": "full_match", "location": L("obl.implies[1].within.length"), "reason": "same", "reading_adopted": ""}
#: A valid behaviour difference concerning the rules: the verdicts differ, its basis is indexed, it names no parameter,
#: no reading and no premise.
BD = {"situation": "the driver enters the crosswalk on red without stopping", "words_verdict": "breaks",
      "rule_verdict": "complies", "rule_basis": [L("obl")], "parameters": [], "readings": [], "concerns": "rule",
      "conduct": {"road_users": "the driver", "event": "entering the crosswalk on red",
                  "observations": "the approach and the entry"},
      "words_premises": []}


def bd(**kw):
    return dict(copy.deepcopy(BD), **kw)


def rating(r="full_match", loc=None, scenario=BD, **kw):
    """One assessment; a major deviation names the distinction `action` and gives `scenario` (None: no behaviour
    difference)."""
    a = {"rating": r, "location": loc if loc is not None else L("obl.implies[1]"), "reason": "why", "reading_adopted": ""}
    if r == "major_deviation":
        a["distinction_changed"] = "action"
        if scenario is not None:
            a["behaviour_difference"] = copy.deepcopy(scenario)
    if r == "minor_deviation":
        a["approved_abstraction"] = {"section": "abs.observable", "quote": "read through the conduct it refers to"}
    if r == "cannot_rate":
        a["cannot_rate_reason"] = "undecidable"
    a.update(kw)
    return a


def time_rating(r="full_match", loc=None, **kw):
    a = rating(r, loc if loc is not None else L("obl.implies[1].within.length"), **kw)
    if "distinction_changed" in a:
        a["distinction_changed"] = "time_or_order"
    return a


def cond(cid, kind="subject", quote="A driver", r=None, terms=None, **kw):
    c = dict(r or rating(loc=L("bind[0]")), id=cid, kind=kind, quote=quote, quote_source="T-1",
             terms=terms or [dict(TERM)], occurrence=1)
    if kind == "required_conduct":
        c.update(occasion={"event_quote": "entering the crosswalk", "each": "each", "quote": "each time"},
                 order={"relation": "before", "anchor_quote": "entering the crosswalk"},
                 occasion_rating=time_rating(), order_rating=time_rating())
    c.update(kw)
    if c["occurrence"] is None:
        del c["occurrence"]
    return c


def conduct(cid="c2", r=None, quote="shall stop", **kw):
    return cond(cid, "required_conduct", quote, r or rating(loc=L("obl.implies[1]")),
                terms=[{"term": "stop", "atom": "ev.stopped", "grounding": "the road user u is stationary",
                        "grounding_source": "atom:ev.stopped", "status": "grounded"}], **kw)


def answer(conds=None, comb=None, extras=None):
    return {"obligations": [{"id": "o1", "quote": "A driver shall stop before entering the crosswalk", "quote_source": "T-1",
                             "occurrence": 1,
                             "conditions": conds if conds is not None else [cond("c1"), conduct()],
                             "combination": comb or rating(loc=L("obl"))}],
            "rule_extra_conditions": extras if extras is not None else []}


def extra(dist="place", lc=None, loc=None, scenario=BD, **kw):
    e = {"location": loc or L("app"), "effect": "narrows", "distinction_changed": dist, "reason": "added",
         "law_context": lc}
    if scenario is not None:
        e["behaviour_difference"] = copy.deepcopy(scenario)
    e.update(kw)
    return e


class Base(unittest.TestCase):
    def run_answer(self, a, problems=0):
        errs = sorted(VALIDATOR.iter_errors(a), key=str)
        self.assertEqual(errs, [], [e.message for e in errs])
        p = K.answer_problems(a, CTX)
        self.assertEqual(len(p), problems, p)
        d = K.derive(a, CTX)
        return p, d, K.disposition(p, d, "strict")

    def kinds(self, d):
        return sorted(f["kind"] for f in d["findings"])


class Checks(Base):
    def test_valid_clear(self):
        p, d, disp = self.run_answer(answer())
        self.assertEqual((p, d["findings"], d["holes"], disp), ([], [], [], "spec_clear"))

    def test_duplicate_ids(self):
        """A condition id repeated within its obligation, or an obligation id repeated, invalidates the answer; an
        obligation id equal to one of its condition ids does not (a condition is named by the pair)."""
        p, _d, disp = self.run_answer(answer([cond("c1"), conduct("c1")]), 1)
        self.assertEqual(p, ["obligations[0].conditions[1].id 'c1' repeats obligations[0].conditions[0]"])
        self.assertEqual(disp, "spec_failed")
        self.run_answer(answer([cond("o1"), conduct()]), 0)
        a = answer()
        a["obligations"].append(copy.deepcopy(a["obligations"][0]))
        p, _d, _ = self.run_answer(a, 1)
        self.assertEqual(p, ["obligations[1].id 'o1' repeats obligations[0]"])

    def test_quote_not_found_and_unknown_source(self):
        self.run_answer(answer([cond("c1", quote="A cyclist"), conduct()]), 1)
        p, _d, disp = self.run_answer(answer([cond("c1", quote_source="T-9"), conduct()]), 1)
        self.assertIn("not shown", p[0])
        self.assertEqual(disp, "spec_failed")

    def test_normalised_quote(self):
        c = cond("c1", quote="A  driver\nshall stop before entering the ‘crosswalk’".replace("‘", "").replace("’", ""))
        self.run_answer(answer([c, conduct()]))
        t = dict(TERM, grounding='"Driver" means  every person')
        self.run_answer(answer([cond("c1", terms=[t]), conduct()]))
        self.run_answer(answer([cond("c1"), conduct(r=rating("minor_deviation",
                        approved_abstraction={"section": "abs.observable", "quote": "Observable reading. A word"}))]))

    def test_occurrence(self):
        q = "A driver shall stop before entering the crosswalk"
        self.run_answer(answer([cond("c1", quote=q, occurrence=2), conduct()]))
        p, _d, _ = self.run_answer(answer([cond("c1", quote=q, occurrence=3), conduct()]), 1)
        self.assertIn("occurrence 3", p[0])
        p, _d, disp = self.run_answer(answer([cond("c1", quote=q, occurrence=None), conduct()]), 1)
        self.assertIn("occurs 2 times", p[0])
        self.assertEqual(disp, "spec_failed")
        self.run_answer(answer([cond("c1", quote="the signal is red", occurrence=None), conduct()]))
        ob = answer()
        del ob["obligations"][0]["occurrence"]
        self.run_answer(ob, 1)
        lc = {"quote": "A driver", "quote_source": "T-1"}
        self.run_answer(answer(extras=[extra(lc=dict(lc, occurrence=2))]))
        self.run_answer(answer(extras=[extra(lc=lc)]), 1)
        self.run_answer(answer([cond("c1"), conduct(occasion={"event_quote": "entering the crosswalk", "each": "each",
                                                              "quote": "A driver"},
                                                    order={"relation": "before", "anchor_quote": "A driver shall stop"})]))
        twice = dict(TERM, term="crosswalk", grounding="crosswalk", grounding_source="def:crosswalk")
        self.run_answer(answer([cond("c1", terms=[twice]), conduct()]))

    def test_occasion_and_order_quotes(self):
        self.run_answer(answer([cond("c1"), conduct(occasion={"event_quote": "entering the crosswalk", "each": "each",
                                                              "quote": "each time"})]))
        self.run_answer(answer([cond("c1"), conduct(occasion={"event_quote": "", "each": "open", "quote": ""},
                                                    order={"relation": "none", "anchor_quote": ""})]))
        p, _d, _ = self.run_answer(answer([cond("c1"), conduct(occasion={"event_quote": "leaving the crosswalk",
                                                                         "each": "each", "quote": "every time"})]), 2)
        self.assertTrue(all("occasion" in x for x in p))
        p, _d, _ = self.run_answer(answer([cond("c1"), conduct(order={"relation": "after", "anchor_quote": "the bridge"})]), 1)
        self.assertIn("order.anchor_quote", p[0])
        p, _d, _ = self.run_answer(answer([cond("c1"), conduct(quote_source="def:driver", quote="Driver",
                                                               occasion={"event_quote": "", "each": "open", "quote": ""},
                                                               order={"relation": "before",
                                                                      "anchor_quote": "entering the crosswalk"})]), 1)
        self.assertIn("'def:driver'", p[0])

    def test_extra_law_context_quote(self):
        self.run_answer(answer(extras=[extra(lc={"quote": "an officer directs", "quote_source": "T-1", "occurrence": 1})]))
        self.run_answer(answer(extras=[extra(lc={"quote": "an officer signals", "quote_source": "T-1"})]), 1)
        self.run_answer(answer(extras=[extra(lc={"quote": "an officer directs", "quote_source": "T-1", "occurrence": 2})]), 1)

    def test_grounding(self):
        bad = dict(TERM, grounding="every person who walks")
        p, _d, _ = self.run_answer(answer([cond("c1", terms=[bad]), conduct()]), 1)
        self.assertIn("terms[0].grounding", p[0])
        self.run_answer(answer([cond("c1", terms=[dict(TERM, grounding_source="atom:ev.stopped")]), conduct()]), 1)
        self.run_answer(answer([cond("c1", terms=[dict(TERM, grounding_source="def:none")]), conduct()]), 1)
        loose = dict(TERM, status="ungrounded", grounding="anything at all", grounding_source="nowhere")
        self.run_answer(answer([cond("c1", terms=[loose]), conduct()]))

    def test_source_kinds(self):
        """Obligations, conditions and law contexts are quoted from the law or a definition, else the answer is invalid;
        a context without kinds, or a quoted source without a kind, is a problem. A term is grounded in a definition
        or an atom contract; a grounding in a source of another kind is an `ungrounded` hole, never a problem, while
        a grounding whose words are not in its source stays a problem."""
        def_cond = cond("c1", quote="every person who drives", quote_source="def:driver")
        self.run_answer(answer([def_cond, conduct()]))                          # a definition quote is valid
        _p, d, disp = self.run_answer(answer([cond("c1"), conduct()]))          # an atom-row grounding is valid
        self.assertEqual(disp, "spec_clear")
        self.assertEqual(answer()["obligations"][0]["conditions"][1]["terms"][0]["grounding_source"], "atom:ev.stopped")
        in_law = dict(TERM, grounding="A driver", grounding_source="T-1")
        in_conv = dict(TERM, grounding="Lane markings", grounding_source="conv.other")
        for t, kind in ((in_law, "law"), (in_conv, "convention")):
            _p, d, disp = self.run_answer(answer([cond("c1", terms=[t]), conduct()]))
            h = d["holes"]
            self.assertEqual((d["findings"], len(h), h[0]["kind"], h[0]["term"], h[0]["condition"], h[0]["location"], disp),
                             ([], 1, "ungrounded", "driver", "c1", L("bind[0]"), "spec_incomplete"))
            self.assertIn(f"grounded in {t['grounding_source']!r}, a source of kind {kind!r}", h[0]["reason"])
            _p, d, disp = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]")), terms=[t]),
                                                  conduct()]))
            self.assertEqual((self.kinds(d), [x["kind"] for x in d["holes"]], disp), (["deviation"], ["ungrounded"], "spec_finding"))
        p, _d, disp = self.run_answer(answer([cond("c1", terms=[dict(in_law, grounding="A cyclist")]), conduct()]), 1)
        self.assertEqual((p, disp), (["obligations[0].conditions[0].terms[0].grounding: quote not found in 'T-1'"], "spec_failed"))
        self.run_answer(answer([cond("c1", terms=[dict(in_law, grounding_source="T-9")]), conduct()]), 1)
        from_atom = cond("c1", quote="is stationary", quote_source="atom:ev.stopped")
        p, _d, disp = self.run_answer(answer([from_atom, conduct()]), 1)
        self.assertEqual((p, disp), (["obligations[0].conditions[0].quote: source 'atom:ev.stopped' is of kind 'atom', "
                                      "not law or definition"], "spec_failed"))
        ob = answer()
        ob["obligations"][0].update(quote="Lane markings are read", quote_source="conv.other")
        p, _d, disp = self.run_answer(ob, 1)
        self.assertEqual((p, disp), (["obligations[0].quote: source 'conv.other' is of kind 'convention', not law or "
                                      "definition"], "spec_failed"))
        self.run_answer(answer(extras=[extra(lc={"quote": "every person who drives", "quote_source": "def:driver"})]))
        p, _d, _ = self.run_answer(answer(extras=[extra(lc={"quote": "Scope reading", "quote_source": "abs.scope"})]), 1)
        self.assertIn("law_context.quote: source 'abs.scope' is of kind 'convention'", p[0])
        p, _d, _ = self.run_answer(answer([cond("c1"), conduct(quote="is stationary", quote_source="atom:ev.stopped",
                                                               occasion={"event_quote": "the road user", "each": "open",
                                                                         "quote": ""},
                                                               order={"relation": "none", "anchor_quote": ""})]), 1)
        self.assertIn("conditions[1].quote: source 'atom:ev.stopped' is of kind 'atom'", p[0])
        bare = {k: v for k, v in CTX.items() if k != "kinds"}
        self.assertEqual(K.answer_problems(answer(), bare), ["the context gives no source kinds"])
        self.assertEqual(K.disposition(K.answer_problems(answer(), bare), K.derive(answer(), bare), "strict"), "spec_failed")
        unkinded = dict(CTX, kinds={k: v for k, v in CTX["kinds"].items() if k != "T-1"})
        p = K.answer_problems(answer(), unkinded)
        self.assertEqual((len(p), all("'T-1' is of kind None" in x for x in p)), (3, True))
        unkinded = dict(CTX, kinds={k: v for k, v in CTX["kinds"].items() if k != "def:driver"})
        self.assertEqual(K.answer_problems(answer(), unkinded), [])
        self.assertEqual(K.disposition([], K.derive(answer(), unkinded), "strict"), "spec_incomplete")

    def test_locations(self):
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[1]"))), conduct()]), 1)
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]", "N9"))), conduct()]), 1)
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]"), related_locations=[L("obl", "N2")])), conduct()]))
        _p, d, disp = self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]"), related_locations=[L("obl.x")])),
                                              conduct()]))                         # a related location is dropped
        self.assertEqual(([w["kind"] for w in d["warnings"]], disp), (["related_location_dropped"], "spec_clear"))
        self.run_answer(answer([cond("c1"), conduct(order_rating=time_rating(loc=L("obl.within")))]), 1)
        self.run_answer(answer(comb=rating(loc=L("nope"))), 1)
        self.run_answer(answer(comb=rating("major_deviation", loc="missing")))
        self.run_answer(answer(extras=[extra(loc=L("obl", "N3"))]), 1)
        _p, d, _ = self.run_answer(answer(extras=[dict(extra(), related_locations=[L("obl", "N2"), L("app", "N2")])]))
        self.assertEqual((d["findings"][0]["related_locations"], [w["kind"] for w in d["warnings"]]),
                         ([L("obl", "N2")], ["related_location_dropped"]))

    def test_condition_limit(self):
        def big(n_ob, n_c):
            obs = [{"id": f"o{i}", "quote": "A driver", "quote_source": "T-1", "occurrence": 1,
                    "conditions": [cond(f"c{i}_{j}") for j in range(n_c)], "combination": rating(loc=L("obl"))}
                   for i in range(n_ob)]
            return {"obligations": obs, "rule_extra_conditions": []}
        self.run_answer(big(10, 40))
        p, _d, disp = self.run_answer(big(11, 37), 1)
        self.assertIn("407 conditions", p[0])
        self.assertEqual(disp, "spec_failed")


class Table(Base):
    def one(self, c=None, **kw):
        c = c or conduct()
        return self.run_answer(answer([cond("c1"), c] if c["kind"] == "required_conduct" else [c, conduct()], **kw))

    def test_minor_supported(self):
        _p, d, disp = self.one(cond("c1", r=rating("minor_deviation", loc=L("bind[0]"))))
        self.assertEqual((d["findings"], disp), ([], "spec_clear"))
        self.assertEqual(d["approved_minor"][0]["approved"], "abs.observable")
        for sec in ("abs.scope", "[abs.scope]"):                                 # the id exactly, or as its heading shows it
            aa = {"section": sec, "quote": "the device state the trace shows"}
            _p, d, disp = self.one(cond("c1", r=rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa)))
            self.assertEqual((disp, d["approved_minor"][0]["approved"]), ("spec_clear", "abs.scope"))

    def test_minor_unsupported(self):
        """Credited only by an approved section with its own quote: another entry's quote, a section that is not
        approved (even when the quote is found in an approved entry), an unknown section and an empty quote fail. An
        uncredited minor is warned and judged as an unapproved difference: without a behaviour difference a note, with
        a valid one (and a distinction) a finding."""
        for aa in ({"section": "conv.other", "quote": "read from the map the trace carries"},
                   {"section": "abs.observable", "quote": "the device state the trace shows"},
                   {"section": "conv.other", "quote": "the device state the trace shows"},
                   {"section": "T-1", "quote": "A driver"},
                   {"section": " abs.scope", "quote": "the device state the trace shows"},
                   {"section": "abs.scope Scope reading", "quote": "the device state the trace shows"},
                   {"section": "[abs.scope", "quote": "the device state the trace shows"},
                   {"section": "[[abs.scope]]", "quote": "the device state the trace shows"},
                   {"section": "[ abs.scope]", "quote": "the device state the trace shows"},
                   {"section": "8", "quote": "the device state the trace shows"},
                   {"section": "abs.scope", "quote": "  "},
                   {"section": "9", "quote": "is read"},
                   {"section": "9", "quote": "nowhere in any source"}):
            _p, d, disp = self.one(cond("c1", r=rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa)))
            self.assertEqual((self.kinds(d), disp, d["approved_minor"]), ([], "spec_clear", []), aa)
            self.assertEqual([(n["kind"], n["rating"], n["distinction_changed"], n["why"]) for n in d["notes"]],
                             [("deviation", "minor_deviation", "none", "no_behaviour_difference")], aa)
            self.assertEqual([w["kind"] for w in d["warnings"]], ["approval_not_credited"], aa)
            r = rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa, distinction_changed="road_users",
                       behaviour_difference=bd())
            _p, d, disp = self.one(cond("c1", r=r))
            self.assertEqual((self.kinds(d), disp, d["findings"][0]["rating"]), (["deviation"], "spec_finding", "minor_deviation"))

    def test_major(self):
        _p, d, _ = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]"))))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["quote_source"], f["obligation"], f["condition"],
                          f["distinction_changed"], f["reading_dependent"]),
                         ("deviation", L("bind[0]"), "A driver", "T-1", "o1", "c1", "action", False))
        _p, d, disp = self.one(cond("c1", r=rating("major_deviation", loc="missing")))
        self.assertEqual((self.kinds(d), disp), (["missing_condition"], "spec_finding"))

    def test_major_distinction_none(self):
        """A deviation that changes no distinction is a note even with a valid behaviour difference, a missing condition
        included."""
        for c, comb, kind in ((cond("c1", r=rating("major_deviation", loc=L("bind[0]"), distinction_changed="none")), None,
                               "deviation"),
                              (cond("c1", r=rating("major_deviation", loc="missing", distinction_changed="none")), None,
                               "missing_condition"),
                              (cond("c1"), rating("major_deviation", loc=L("obl"), distinction_changed="none"), "combination")):
            _p, d, disp = self.run_answer(answer([c, conduct()], comb=comb))
            self.assertEqual((self.kinds(d), [(n["kind"], n["why"]) for n in d["notes"]], disp),
                             ([], [(kind, "distinction_none")], "spec_clear"))

    def test_combination(self):
        _p, d, disp = self.run_answer(answer(comb=rating("major_deviation", loc=L("obl"),
                                                         related_locations=[L("obl", "N2")])))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["condition"], f["law_quote"], f["related_locations"], disp),
                         ("combination", None, "A driver shall stop before entering the crosswalk", [L("obl", "N2")],
                          "spec_finding"))
        _p, d, disp = self.run_answer(answer(comb=rating("cannot_rate", loc=L("obl"))))
        self.assertEqual((d["findings"], d["holes"][0]["item"], disp), ([], "combination", "spec_incomplete"))

    def test_cannot_rate_hole(self):
        _p, d, disp = self.one(cond("c1", r=rating("cannot_rate", loc="missing")))
        self.assertEqual((d["findings"], len(d["holes"]), d["holes"][0]["kind"], disp),
                         ([], 1, "cannot_rate", "spec_incomplete"))

    def test_occasion_major_missing(self):
        _p, d, disp = self.one(conduct(occasion_rating=time_rating("major_deviation", loc="missing")))
        f = d["findings"][0]
        self.assertEqual((self.kinds(d), f["location"], f["distinction_changed"], f["law_quote"], disp),
                         (["occasion"], "missing", "time_or_order", "entering the crosswalk", "spec_finding"))
        _p, d, _ = self.one(conduct(occasion={"event_quote": "", "each": "open", "quote": ""},
                                    occasion_rating=time_rating("major_deviation", loc="missing")))
        self.assertEqual(d["findings"][0]["law_quote"], "shall stop")

    def test_order_major(self):
        _p, d, disp = self.one(conduct(order_rating=time_rating("major_deviation", loc=L("obl.implies[1].within.length"))))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["condition"], disp),
                         ("order", L("obl.implies[1].within.length"), "entering the crosswalk", "c2", "spec_finding"))

    def test_time_minor_and_cannot_rate(self):
        _p, d, disp = self.one(conduct(order_rating=time_rating("minor_deviation")))
        self.assertEqual((disp, d["approved_minor"][0]["item"]), ("spec_clear", "order"))
        aa = {"section": "conv.other", "quote": "Lane markings"}
        _p, d, _ = self.one(conduct(occasion_rating=time_rating("minor_deviation", approved_abstraction=aa)))
        self.assertEqual((self.kinds(d), [(n["kind"], n["distinction_changed"], n["why"]) for n in d["notes"]]),
                         ([], [("occasion", "time_or_order", "no_behaviour_difference")]))
        _p, d, _ = self.one(conduct(occasion_rating=time_rating("minor_deviation", approved_abstraction=aa,
                                                                behaviour_difference=bd())))
        self.assertEqual((self.kinds(d), d["findings"][0]["distinction_changed"]), (["occasion"], "time_or_order"))
        _p, d, disp = self.one(conduct(order_rating=time_rating("cannot_rate")))
        self.assertEqual((d["holes"][0]["item"], disp), ("order", "spec_incomplete"))

    def test_main_missing_suppresses_sub_items(self):
        c = conduct(r=rating("major_deviation", loc="missing"),
                    occasion_rating=time_rating("major_deviation", loc="missing"), order_rating=time_rating("cannot_rate"))
        _p, d, disp = self.one(c)
        self.assertEqual((self.kinds(d), d["holes"], disp), (["missing_condition"], [], "spec_finding"))
        self.assertEqual(d["findings"][0]["attached"]["order_rating"]["rating"], "cannot_rate")
        c = conduct(r=rating("major_deviation", loc=L("obl.implies[1]")),
                    occasion_rating=time_rating("major_deviation", loc="missing"), order_rating=time_rating("cannot_rate"))
        _p, d, _ = self.one(c)
        self.assertEqual((self.kinds(d), len(d["holes"])), (["deviation", "occasion"], 1))
        c = conduct(r=rating("cannot_rate", loc="missing"), order_rating=time_rating("major_deviation"))
        _p, d, _ = self.one(c)
        self.assertEqual((self.kinds(d), len(d["holes"])), (["order"], 1))

    def test_terms(self):
        for st, r in (("ungrounded", rating(loc=L("bind[0]"))), ("gap", rating("minor_deviation", loc=L("bind[0]")))):
            t = dict(TERM, status=st, grounding="", grounding_source="")
            _p, d, disp = self.one(cond("c1", r=r, terms=[TERM, t]))
            self.assertEqual((d["findings"], [h["kind"] for h in d["holes"]], d["holes"][0]["term"], disp),
                             ([], [st], "driver", "spec_incomplete"))
        t = dict(TERM, status="gap", grounding="", grounding_source="")
        _p, d, disp = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]")), terms=[t]))
        self.assertEqual((self.kinds(d), len(d["holes"]), disp), (["deviation"], 1, "spec_finding"))

    def test_added_condition(self):
        _p, d, disp = self.run_answer(answer(extras=[extra("place")]))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["quote_source"], f["distinction_changed"], disp),
                         ("added_condition", L("app"), None, None, "place", "spec_finding"))
        _p, d, _ = self.run_answer(answer(extras=[extra("road_users", {"quote": "an officer directs", "quote_source": "T-1"})]))
        self.assertEqual((d["findings"][0]["law_quote"], d["findings"][0]["quote_source"]), ("an officer directs", "T-1"))
        _p, d, disp = self.run_answer(answer(extras=[extra("none")]))
        self.assertEqual((d["findings"], [(n["kind"], n["why"]) for n in d["notes"]], disp),
                         ([], [("added_condition", "distinction_none")], "spec_clear"))

    def test_occasion_and_added_condition_both_kept(self):
        a = answer([cond("c1"), conduct(occasion_rating=time_rating("major_deviation", loc=L("obl.implies[1].within.length")))],
                   extras=[extra("time_or_order", loc=L("obl.implies[1].within.length"))])
        _p, d, _ = self.run_answer(a)
        self.assertEqual(self.kinds(d), ["added_condition", "occasion"])

    def test_reading_dependent(self):
        prop = {"reading_id": "rd.x", "reading_status": "proposed", "rating": "full_match", "reason": "under it"}
        _p, d, _ = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]"), rating_under_proposed_reading=prop)))
        self.assertEqual((d["findings"][0]["reading_dependent"], d["findings"][0]["proposed_reading"]), (True, prop))
        same = dict(prop, rating="major_deviation")
        _p, d, _ = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]"), rating_under_proposed_reading=same)))
        self.assertFalse(d["findings"][0]["reading_dependent"])
        _p, d, disp = self.one(cond("c1", r=rating(loc=L("bind[0]"), rating_under_proposed_reading=dict(prop, rating="major_deviation"))))
        self.assertEqual((d["findings"], disp), ([], "spec_clear"))

    def test_disposition(self):
        empty = {"findings": [], "holes": [], "minor_under_abstraction": [], "extra_none": []}
        self.assertEqual(K.disposition([], empty, "strict"), "spec_clear")
        self.assertEqual(K.disposition(["x"], dict(empty, findings=[{}]), "strict"), "spec_failed")
        self.assertEqual(K.disposition([], None, "strict"), "spec_failed")
        self.assertEqual(K.disposition([], dict(empty, holes=[{}], findings=[{}]), "strict"), "spec_finding")
        self.assertEqual(K.disposition([], dict(empty, holes=[{}]), "strict"), "spec_incomplete")
        with self.assertRaises(ValueError):
            K.disposition([], empty, policy="lenient")

    def test_input_unchanged(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation", loc="missing"))])
        b = copy.deepcopy(a)
        K.answer_problems(a, CTX)
        K.derive(a, CTX)
        self.assertEqual(a, b)




S80, S81, S92, S97 = (entry_id(*e) for e in ((8, 0), (8, 1), (9, 2), (9, 7)))
SEC = {S80: "**Introduction.** This section states how words without an atom of their own are read.",
       S81: "**Operationalization.** A word that names a measurable notion is read through the measure the trace carries.",
       S92: "**Declared intention.** A road user's intention to turn is read from the intention the trace declares.",
       S97: "**Concepts.** A concept is a named formula over atoms with a stated contract."}
RLAW = ("Every driver approaching an intersection shall reduce speed and shall yield the right-of-way to any "
        "pedestrian lawfully within the crosswalk before turning.")
RCTX = {"law_id": "T-2", "version": "v1", "closure": ["N5_o1", "N5_o2"],
        "sources": dict(SEC, **{"T-2": RLAW, "DEF-7": "“Pedestrian” means any person afoot or in a wheelchair.",
                                "atom:ru.pedestrian": "ru.pedestrian(u): the road user u is a person on foot."}),
        "kinds": dict({k: "convention" for k in SEC}, **{"T-2": "law", "DEF-7": "definition", "atom:ru.pedestrian": "atom"}),
        "approved": {k: SEC[k] for k in (S81, S92)},
        "index": [{"rule": "N5_o1", "path": "bind[0]"}, {"rule": "N5_o1", "path": "obl"},
                  {"rule": "N5_o2", "path": "obl.implies[1]"}]}


S82G, S94G, S95G = (entry_id(*e) for e in ((8, 2), (9, 4), (9, 5)))
#: Convention sources for term grounding: two section-9 entries (only the first approved), an approved section-8
#: entry and an approved catalogue row.
GTEXT = {S94G: "**Purpose.** The words drives and operates are read through the vehicle's controlled motion.",
         S95G: "**Legal status.** A feature's legal status is read from the record of the feature.",
         S82G: "**Two kinds of rule follow.** A standard is read through the measure the rule discloses.",
         "row.limited": "| row.limited | a limitation signalled with each verdict the rule gives |"}
GCTX = dict(CTX, sources=dict(CTX["sources"], **GTEXT), kinds=dict(CTX["kinds"], **{k: "convention" for k in GTEXT}),
            approved=dict(CTX["approved"], **{k: GTEXT[k] for k in (S94G, S82G, "row.limited")}))


class SectionNineGrounding(Base):
    """A term grounded in an entry of ontology section 9 that the context shows approved for its ontology, with the
    same text there as among the sources, is grounded; an entry of section 8, a catalogue row and a section-9 entry
    not approved (or approved with other text) stay `ungrounded` holes; a grounding whose words are not in the
    entry stays a problem."""

    def run_g(self, source, grounding, ctx=GCTX):
        t = dict(TERM, grounding=grounding, grounding_source=source)
        a = answer([cond("c1", terms=[t]), conduct()])
        p = K.answer_problems(a, ctx)
        d = K.derive(a, ctx)
        return p, d, K.disposition(p, d, "strict")

    def test_an_approved_section_nine_entry_grounds_a_term(self):
        self.assertTrue(K.approved_grounding(GCTX, S94G))
        p, d, disp = self.run_g(S94G, "read through the vehicle's controlled motion")
        self.assertEqual((p, d["holes"], disp), ([], [], "spec_clear"))

    def test_other_conventions_stay_holes(self):
        changed = dict(GCTX, approved=dict(GCTX["approved"], **{S94G: GTEXT[S94G] + " Another sentence."}))
        for source, words, ctx in ((S95G, "read from the record", GCTX), (S82G, "read through the measure", GCTX),
                                   ("row.limited", "a limitation signalled", GCTX),
                                   (S94G, "read through the vehicle's controlled motion", changed)):
            p, d, disp = self.run_g(source, words, ctx)
            self.assertFalse(K.approved_grounding(ctx, source), source)
            self.assertEqual((p, [h["kind"] for h in d["holes"]], disp), ([], ["ungrounded"], "spec_incomplete"), source)
            self.assertIn(f"grounded in {source!r}, a source of kind 'convention'", d["holes"][0]["reason"])

    def test_the_grounding_must_be_in_the_entry(self):
        p, _d, disp = self.run_g(S94G, "read from the driver's licence")
        self.assertEqual((p, disp), ([f"obligations[0].conditions[0].terms[0].grounding: quote not found in {S94G!r}"],
                                     "spec_failed"))


class Rendered(unittest.TestCase):
    """A hand-built answer drawn from a context shaped as the production rendering gives it (ontology section ids,
    definition and atom-row sources, a closure of two nodes) passes the checks and is clear; the kind and section rules
    hold on that context."""

    def test_real_version(self):
        ctx, law = RCTX, "T-2"
        words = lambda text, i, n: " ".join(K.norm(text).split()[i:i + n])  # noqa: E731
        text = ctx["sources"][law]
        defn = next(k for k in ctx["sources"] if k.startswith("DEF-"))
        entry = next(iter(ctx["approved"]))
        loc0, loc1 = ctx["index"][0], ctx["index"][-1]
        term = {"term": words(text, 1, 1), "atom": None, "grounding": words(ctx["sources"][defn], 0, 6),
                "grounding_source": defn, "status": "grounded"}
        base = {"reason": "same", "reading_adopted": "", "terms": [term], "quote_source": law}
        conduct = dict(base, id="c2", kind="required_conduct", quote=words(text, 5, 3), occurrence=1,
                       rating="minor_deviation",
                       location=loc1, approved_abstraction={"section": entry, "quote": words(ctx["approved"][entry], 0, 8)},
                       occasion={"event_quote": words(text, 2, 3), "each": "open", "quote": ""},
                       order={"relation": "none", "anchor_quote": ""},
                       occasion_rating={"rating": "full_match", "location": loc1, "reason": "same", "reading_adopted": ""},
                       order_rating={"rating": "full_match", "location": loc1, "reason": "same", "reading_adopted": ""})
        a = {"obligations": [{"id": "o1", "quote": words(text, 0, 12), "quote_source": law, "occurrence": 1,
                              "conditions": [dict(base, id="c1", kind="subject", quote=words(text, 0, 2), occurrence=1,
                                                  rating="full_match", location=loc0), conduct],
                              "combination": {"rating": "full_match", "location": loc0, "reason": "same",
                                              "reading_adopted": "", "related_locations": [loc1]}}],
             "rule_extra_conditions": [{"location": loc1, "effect": "narrows", "distinction_changed": "none",
                                        "reason": "changes nothing", "law_context": None}]}
        self.assertEqual(list(VALIDATOR.iter_errors(a)), [])
        self.assertEqual(K.answer_problems(a, ctx), [])
        d = K.derive(a, ctx)
        self.assertEqual((K.disposition([], d, "strict"), d["approved_minor"][0]["approved"], [n["why"] for n in d["notes"]]),
                         ("spec_clear", entry, ["no_behaviour_difference"]))
        bad = copy.deepcopy(a)
        bad["obligations"][0]["conditions"][0]["location"] = dict(loc0, path=loc0["path"] + ".none")
        self.assertEqual(len(K.answer_problems(bad, ctx)), 1)

        kind = ctx["kinds"]
        atom = next(k for k, v in kind.items() if v == "atom")
        for src, at in ((law, 3), (S97, 0)):                                 # a term grounded in the law or a convention
            hole = copy.deepcopy(a)
            hole["obligations"][0]["conditions"][0]["terms"] = [dict(term, grounding=words(ctx["sources"][src], at, 2),
                                                                     grounding_source=src)]
            self.assertEqual(K.answer_problems(hole, ctx), [])
            d = K.derive(hole, ctx)
            self.assertEqual(([h["kind"] for h in d["holes"]], d["findings"], K.disposition([], d, "strict")),
                             (["ungrounded"], [], "spec_incomplete"), src)
        good = copy.deepcopy(a)                                                 # a term grounded in an atom row
        good["obligations"][0]["conditions"][0]["terms"][0].update(grounding=words(ctx["sources"][atom], 1, 4),
                                                                    grounding_source=atom)
        self.assertEqual(K.answer_problems(good, ctx), [])
        bad = copy.deepcopy(a)                                                  # a condition quoted from an atom row
        bad["obligations"][0]["conditions"][0].update(quote=words(ctx["sources"][atom], 1, 4), quote_source=atom)
        bad["obligations"][0]["conditions"][0].pop("occurrence")
        self.assertIn("of kind 'atom'", K.answer_problems(bad, ctx)[0])
        bad = copy.deepcopy(a)                                                  # an obligation quoted from section 8.0
        bad["obligations"][0].update(quote=words(ctx["sources"][S80], 0, 6), quote_source=S80)
        bad["obligations"][0].pop("occurrence")
        self.assertIn("of kind 'convention'", K.answer_problems(bad, ctx)[0])
        q = words(ctx["approved"][S92], 0, 8)
        self.assertEqual((K.count(ctx["sources"][S97], q) > 0, K.count(ctx["approved"][S92], q) > 0), (False, True))
        for sec, quote in ((S97, q), (S81, q), (S92, words(ctx["sources"][S97], 0, 6)), (law, words(text, 0, 4))):
            minor = copy.deepcopy(a)
            minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": sec, "quote": quote}
            self.assertEqual(K.answer_problems(minor, ctx), [])
            d = K.derive(minor, ctx)
            self.assertEqual(([f["kind"] for f in d["findings"]], [n["why"] for n in d["notes"]], K.disposition([], d, "strict")),
                             ([], ["no_behaviour_difference", "no_behaviour_difference"], "spec_clear"), sec)
            self.assertEqual([w["kind"] for w in d["warnings"]], ["approval_not_credited"], sec)
        for sec in (S92, f"[{S92}]"):
            minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": sec, "quote": q}
            self.assertEqual(K.disposition([], K.derive(minor, ctx), "strict"), "spec_clear", sec)
        q81 = words(ctx["approved"][S81], 0, 8)
        sign, number = S81[0], S81[1:]                                         # the id is the section sign and its number
        for sec in (number, f"{S81} Operationalization", f"{sign} {number}", f" {S81}", f"{S81} ", f"[{S81}] Operationalization",
                    f"({S81})"):
            minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": sec, "quote": q81}
            d = K.derive(minor, ctx)
            self.assertEqual((d["approved_minor"], [w["kind"] for w in d["warnings"]]), ([], ["approval_not_credited"]), sec)
        minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": f"[{S81}]", "quote": q81}
        self.assertEqual(K.disposition([], K.derive(minor, ctx), "strict"), "spec_clear")


def derived(a, ctx=CTX):
    return K.derive(a, ctx)


class Keys(Base):
    """Every finding and hole has a key bound by the harness: the same law words, kinds and rule location give the same
    key whatever the model's ids, reasons or order; another location, quote span or law gives another."""

    def test_every_row_keyed(self):
        a = answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))),
                    conduct(r=rating("major_deviation", loc=L("obl.implies[1]")),
                            order_rating=time_rating("major_deviation"))],
                   comb=rating("major_deviation", loc=L("obl")), extras=[extra("place")])
        _p, d, _ = self.run_answer(a)
        rows = d["findings"] + d["holes"]
        self.assertEqual(sorted(f["kind"] for f in d["findings"]), ["added_condition", "combination", "deviation", "order"])
        self.assertTrue(all(isinstance(r["key"], str) and len(r["key"]) == 64 for r in rows))
        self.assertEqual(len({r["key"] for r in rows}), len(rows))
        f = next(x for x in d["findings"] if x["kind"] == "deviation")
        self.assertEqual((f["at"], f["item"], f["target"]),
                         (["T-1", 9, 19], "condition",
                          {"of": "condition", "kind": "required_conduct", "quote": "shall stop", "quote_source": "T-1"}))
        self.assertEqual(K.norm(LAW)[9:19], "shall stop")

    def test_model_ids_reasons_and_order_do_not_change_keys(self):
        a = answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))),
                    conduct(r=rating("major_deviation", loc=L("obl.implies[1]")))])
        b = answer([conduct("zz9", r=rating("major_deviation", loc=L("obl.implies[1]"), reason="other words")),
                    cond("q", r=rating("cannot_rate", loc=L("bind[0]"), cannot_rate_reason="another reason"))])
        b["obligations"][0]["id"] = "OB"
        da, db = derived(a), derived(b)
        self.assertEqual({f["key"] for f in da["findings"]}, {f["key"] for f in db["findings"]})
        self.assertEqual({h["key"] for h in da["holes"]}, {h["key"] for h in db["holes"]})

    def test_what_changes_a_finding_key(self):
        def key(c, ctx=CTX):
            return derived(answer([cond("c1"), c]), ctx)["findings"][0]["key"]
        k0 = key(conduct(r=rating("major_deviation", loc=L("obl.implies[1]"))))
        self.assertNotEqual(k0, key(conduct(r=rating("major_deviation", loc=L("obl.implies[0]")))))   # rule location
        self.assertNotEqual(k0, key(conduct(r=rating("major_deviation", loc="missing"))))             # kind and location
        self.assertNotEqual(k0, key(conduct(r=rating("major_deviation", loc=L("obl.implies[1]")), quote="stop")))
        self.assertNotEqual(k0, key(conduct(r=rating("major_deviation", loc=L("obl.implies[1]"))), dict(CTX, law_id="T-9")))
        self.assertEqual(k0, key(conduct(r=rating("major_deviation", loc=L("obl.implies[1]"), distinction_changed="place"))))

    def test_occurrence_is_part_of_the_span(self):
        q = "A driver shall stop before entering the crosswalk"
        k = [derived(answer([cond("c1", quote=q, occurrence=n, r=rating("major_deviation", loc=L("bind[0]"))), conduct()]))
             ["findings"][0] for n in (1, 2)]
        self.assertEqual([f["at"][1] for f in k], [0, K.norm(LAW).index(q, 1)])
        self.assertNotEqual(k[0]["key"], k[1]["key"])

    def test_hole_key_names_no_rule_location(self):
        h = [derived(answer([cond("c1", r=rating("cannot_rate", loc=loc)), conduct()]))["holes"][0]["key"]
             for loc in (L("bind[0]"), L("app"), "missing")]
        self.assertEqual(len(set(h)), 1)
        t = dict(TERM, status="ungrounded", grounding="", grounding_source="")
        k1 = derived(answer([cond("c1", terms=[t]), conduct()]))["holes"][0]["key"]
        k2 = derived(answer([cond("c1", terms=[dict(t, term="Driver ")]), conduct()]))["holes"][0]["key"]
        k3 = derived(answer([cond("c1", terms=[dict(t, term="vehicle")]), conduct()]))["holes"][0]["key"]
        self.assertEqual((k1 == k2, k1 == k3), (True, False))

    def test_repeated_identity_is_suffixed(self):
        a = answer(extras=[extra("place"), extra("road_users")])
        keys = [f["key"] for f in derived(a)["findings"]]
        self.assertEqual((keys[1], keys[0] + "#2" == keys[1]), (keys[0] + "#2", True))
        self.assertIsNone(derived(a)["findings"][0]["at"])
        lc = {"quote": "an officer directs", "quote_source": "T-1"}
        self.assertEqual(derived(answer(extras=[extra("place", lc)]))["findings"][0]["at"][0], "T-1")

    def test_occasion_and_order_keyed_on_the_condition(self):
        d = derived(answer([cond("c1"), conduct(occasion_rating=time_rating("major_deviation", loc="missing"),
                                                order_rating=time_rating("major_deviation", loc="missing"))]))
        oc, od = d["findings"]
        self.assertEqual((oc["kind"], od["kind"], oc["at"], oc["at"] == od["at"], oc["key"] != od["key"]),
                         ("occasion", "order", ["T-1", 9, 19], True, True))


class Bounded(Base):
    """Under bounded, an answer with no finding whose every hole is located, explained and of kind cannot_rate or
    ungrounded, with one assessment rated, is spec_conditional; a gap, an invalid answer or no rated assessment is not."""

    def disp(self, a, policy="bounded"):
        p = K.answer_problems(a, CTX)
        return K.disposition(p, None if p else K.derive(a, CTX), policy)

    def test_cannot_rate_and_ungrounded_are_conditional(self):
        t = dict(TERM, status="ungrounded", grounding="", grounding_source="")
        for a in (answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))), conduct()]),
                  answer([cond("c1", terms=[t]), conduct()]),
                  answer([cond("c1", terms=[dict(TERM, grounding="A driver", grounding_source="T-1")]), conduct()]),
                  answer([cond("c1"), conduct(order_rating=time_rating("cannot_rate"))]),
                  answer(comb=rating("cannot_rate", loc=L("obl")))):
            self.assertEqual((self.disp(a, "strict"), self.disp(a)), ("spec_incomplete", "spec_conditional"))

    def test_clear_and_finding_unchanged(self):
        self.assertEqual(self.disp(answer()), "spec_clear")
        a = answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))), conduct(r=rating("major_deviation", loc="missing"))])
        self.assertEqual(self.disp(a), "spec_finding")

    def test_gap_is_never_bounded(self):
        t = dict(TERM, status="gap", grounding="", grounding_source="")
        self.assertEqual(self.disp(answer([cond("c1", terms=[t]), conduct()])), "spec_incomplete")

    def test_nothing_rated_is_not_bounded(self):
        cr = rating("cannot_rate", loc="missing")
        a = answer([cond("c1", r=cr), conduct(r=cr, occasion_rating=time_rating("cannot_rate", loc="missing"),
                                              order_rating=time_rating("cannot_rate", loc="missing"))], comb=cr)
        d = K.derive(a, CTX)
        self.assertEqual((d["assessed"], self.disp(a)), (0, "spec_incomplete"))
        a["obligations"][0]["combination"] = rating(loc=L("obl"))
        self.assertEqual((K.derive(a, CTX)["assessed"], self.disp(a)), (1, "spec_conditional"))

    def test_unlocated_or_unexplained_hole_is_not_bounded(self):
        hole = {"kind": "cannot_rate", "at": ["T-1", 0, 8], "reason": "why"}
        base = {"findings": [], "holes": [hole], "assessed": 1}
        self.assertEqual(K.disposition([], base, "bounded"), "spec_conditional")
        for h in (dict(hole, at=None), dict(hole, reason="  "), dict(hole, reason=None), dict(hole, kind="gap")):
            self.assertEqual(K.disposition([], dict(base, holes=[h]), "bounded"), "spec_incomplete", h)

    def test_invalid_is_failed_under_both(self):
        a = answer([cond("c1", quote="A cyclist", r=rating("cannot_rate", loc=L("bind[0]"))), conduct()])
        self.assertEqual((self.disp(a, "strict"), self.disp(a)), ("spec_failed", "spec_failed"))
        self.assertEqual(K.disposition(["the response status is 'incomplete'"], None, "bounded"), "spec_failed")

    def test_names(self):
        self.assertEqual(K.POLICIES, ("strict", "bounded"))
        from harness.phases import behaviour_review as br
        self.assertEqual(set(br.CERTIFIED), {"spec_clear", "spec_conditional", "not_applicable_permission"})
        self.assertTrue(set(br.CERTIFIED) < set(br.DISPOSITIONS))
        self.assertEqual(len(br.DISPOSITIONS), 6)


class Covers(Base):
    """Earlier targets must remain wholly covered at the same source occurrence and assessed."""

    def old(self, a, ctx=CTX):
        return {"law_id": ctx["law_id"], "findings": K.derive(a, ctx)["findings"]}

    def test_same_decomposition_covers(self):
        old = self.old(answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl.implies[1]")))]))
        c = K.covers(old, answer(), CTX)
        self.assertTrue(c)
        self.assertEqual((c.uncovered, list(c.partners.values())),
                         ((), [{"of": "condition", "obligation": "o1", "condition": "c2"}]))

    def test_redecomposed_quote_still_pairs(self):
        old = self.old(answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl.implies[1]")))]))
        new = answer([cond("x1"), conduct("x2", quote="shall stop before entering")])
        self.assertTrue(K.covers(old, new, CTX))

    def test_dropped_condition_is_uncovered(self):
        old = self.old(answer([cond("c1", r=rating("major_deviation", loc="missing")), conduct()]))
        new = answer([conduct()])
        c = K.covers(old, new, CTX)
        self.assertFalse(c)
        self.assertEqual(c.uncovered, (old["findings"][0]["key"],))

    def test_kind_and_source_must_agree(self):
        old = self.old(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"))), conduct()]))
        self.assertFalse(K.covers(old, answer([cond("c1", kind="precondition"), conduct()]), CTX))
        new = answer([cond("c1", quote="every person who drives", quote_source="def:driver"), conduct()])
        self.assertFalse(K.covers(old, new, CTX))

    def test_low_overlap_is_uncovered(self):
        old = self.old(answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl.implies[1]")))]))
        new = answer([cond("c1"), conduct(quote="the signal is red")])
        self.assertFalse(K.covers(old, new, CTX))

    def test_a_shared_phrase_cannot_hide_a_dropped_qualifier(self):
        old_answer = answer([cond("c1"), conduct(quote="shall stop before entering the crosswalk",
                                               order_rating=time_rating("major_deviation"))])
        new = answer([cond("c1"), conduct(quote="shall stop")])
        # Both are valid; the old half-word-overlap rule accepted this shortened quote,
        # although it no longer covers the timing qualifier behind the old finding.
        self.run_answer(old_answer)
        self.run_answer(new)
        old = self.old(old_answer)
        c = K.covers(old, new, CTX)
        self.assertFalse(c)
        self.assertEqual((c.pending, c.uncovered), ((old["findings"][0]["key"],), ()))   # a split, never covered

    def test_unassessed_partner_is_uncovered(self):
        old = self.old(answer([cond("c1"), conduct(order_rating=time_rating("major_deviation"))]))
        self.assertTrue(K.covers(old, answer(), CTX))
        self.assertFalse(K.covers(old, answer([cond("c1"), conduct(order_rating=time_rating("cannot_rate"))]), CTX))
        self.assertTrue(K.covers(old, answer([cond("c1"), conduct(occasion_rating=time_rating("cannot_rate"))]), CTX))
        old = self.old(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"))), conduct()]))
        self.assertFalse(K.covers(old, answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))), conduct()]), CTX))

    def test_combination_pairs_the_obligation(self):
        old = self.old(answer(comb=rating("major_deviation", loc=L("obl"))))
        self.assertTrue(K.covers(old, answer(), CTX))
        self.assertFalse(K.covers(old, answer(comb=rating("cannot_rate", loc=L("obl"))), CTX))
        new = answer()
        new["obligations"][0].update(quote="unless an officer directs otherwise", occurrence=None)
        del new["obligations"][0]["occurrence"]
        self.assertFalse(K.covers(old, new, CTX))

    def test_one_to_one(self):
        """Two old findings on two conditions with the same words need two partners."""
        a = answer([cond("c1"), conduct("c2", r=rating("major_deviation", loc=L("obl.implies[1]"))),
                    conduct("c3", r=rating("major_deviation", loc=L("obl.implies[0]")), occurrence=2)])
        old = self.old(a)
        self.assertEqual(len(old["findings"]), 2)
        new = answer([cond("c1"), conduct("c2"), conduct("c3", quote="shall stop before", occurrence=2)])
        self.assertTrue(K.covers(old, new, CTX))
        self.assertFalse(K.covers(old, answer([cond("c1"), conduct("c2")]), CTX))

    def test_identical_words_at_another_occurrence_do_not_cover(self):
        old = self.old(answer([cond("c1"), conduct(occurrence=2, r=rating("major_deviation"))]))
        self.assertFalse(K.covers(old, answer(), CTX))
        self.assertTrue(K.covers(old, answer([cond("c1"), conduct(occurrence=2)]), CTX))

    def test_added_condition_and_targetless(self):
        old = self.old(answer(extras=[extra("place")]))
        self.assertTrue(K.covers(old, answer(), CTX))
        f = dict(old["findings"][0], kind="deviation", target=None)
        self.assertEqual(K.covers({"findings": [f]}, answer(), CTX).uncovered, (f["key"],))
        self.assertTrue(K.covers({"findings": []}, answer(), CTX))

    def test_other_law_refused(self):
        with self.assertRaises(ValueError):
            K.covers({"law_id": "T-9", "findings": []}, answer(), CTX)

    def test_truth_value(self):
        self.assertIs(bool(K.Coverage(False, ("k",))), False)
        self.assertIs(bool(K.Coverage(True)), True)


CTX_AND = dict(CTX, index=CTX["index"] + [{"rule": "N1", "path": p} for p in ("obl.and[0]", "obl.and[1]", "obl.and[2]")])


class Correspondence(Base):
    """One correspondence of old targets to the new answer's items, read by `covers` and `finding_changes`
    alike: covered, pending or uncovered, never decided by length or order; a new finding is the old one
    only on the covered partner, with the same kind, item and distinction changed, one to one; an added
    condition corresponds by its node."""

    def row(self, a, ctx=CTX):
        self.run_answer(a) if ctx is CTX else None
        return {"law_id": ctx["law_id"], "findings": K.derive(a, ctx)["findings"]}

    def changes(self, old_a, new_a, ctx=CTX):
        return K.finding_changes(self.row(old_a, ctx), self.row(new_a, ctx), new_a, ctx)

    def states(self, old_a, new_a, ctx=CTX):
        return sorted(m.state for m in K.correspond(self.row(old_a, ctx), new_a, ctx).values())

    def test_equal_count_swap_is_a_regression(self):
        old = answer([cond("c1"), conduct(r=rating("major_deviation"))])
        new = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"))), conduct()])
        ch = self.changes(old, new)
        self.assertEqual((len(ch.resolved), len(ch.new), ch.reviewed, ch.pending, ch.uncovered), (1, 1, (), (), ()))
        self.assertEqual(ch.resolved, (self.row(old)["findings"][0]["key"],))

    def test_a_deleted_key_qualifier_is_not_covered(self):
        old = answer([cond("c1"), conduct(quote="shall stop before entering the crosswalk", r=rating("major_deviation"))])
        new = answer([cond("c1"), conduct(quote="stop")])
        self.run_answer(new)
        c = K.covers(self.row(old), new, CTX)
        self.assertFalse(c)
        self.assertEqual(self.states(old, new), ["pending"])
        ch = self.changes(old, new)
        self.assertEqual((ch.resolved, ch.reviewed), ((), ()))                       # never counted as fixed

    def test_a_broad_quote_holding_two_old_targets_is_pending(self):
        old = answer([cond("c1"), conduct("c2", quote="shall stop", r=rating("major_deviation")),
                      conduct("c3", quote="entering the crosswalk", r=rating("major_deviation"))])
        new = answer([cond("c1"), conduct("c4", quote="shall stop before entering the crosswalk")])
        self.assertEqual(self.states(old, new), ["pending", "pending"])
        new_bad = answer([cond("c1"), conduct("c4", quote="shall stop before entering the crosswalk", r=rating("major_deviation"))])
        ch = self.changes(old, new_bad)
        self.assertEqual((len(ch.pending), ch.new, len(ch.held), ch.resolved), (2, (), 1, ()))   # held, neither same nor new

    def test_a_broad_quote_goes_to_the_one_target_whose_findings_name_it(self):
        old = answer([cond("c1"), conduct("c2", quote="shall stop", r=rating("major_deviation")),
                      conduct("c3", quote="entering the crosswalk", r=rating("major_deviation"))])
        new = answer([cond("c1"), conduct("c2", quote="shall stop before entering the crosswalk")])
        row = self.row(old)
        named = {f["key"]: f["condition"] for f in row["findings"]}
        got = {named[m.findings[0]]: (m.state, (m.partner or {}).get("condition")) for m in K.correspond(row, new, CTX).values()}
        self.assertEqual(got, {"c2": ("covered", "c2"), "c3": ("pending", None)})
        new_bad = answer([cond("c1"), conduct("c2", quote="shall stop before entering the crosswalk", r=rating("major_deviation"))])
        ch = self.changes(old, new_bad)
        self.assertEqual((len(ch.pending), len(ch.reviewed), ch.new, len(ch.held), ch.resolved), (1, 1, (), 1, ()))

    def test_two_candidates_are_pending_whatever_their_length_or_order(self):
        """Neither candidate is at the place the old finding names, nor on its span exactly."""
        old = answer([cond("c1"), conduct("c2", quote="shall stop", r=rating("major_deviation"))])
        short, long_ = (conduct("c4", quote="shall stop before"),
                        conduct("c3", quote="A driver shall stop before entering the crosswalk"))
        for conds in ([cond("c1"), short, long_], [cond("c1"), long_, short]):
            new = answer(conds)
            self.run_answer(new)
            got = K.correspond(self.row(old), new, CTX)
            self.assertEqual([m.state for m in got.values()], ["pending"])
            self.assertEqual(sorted(p["condition"] for p in next(iter(got.values())).involved), ["c3", "c4"])
            self.assertFalse(K.covers(self.row(old), new, CTX))

    def test_an_answer_compared_with_itself_is_the_identity(self):
        """Two conditions quoting the same words: the old finding's own ids choose its partner."""
        a = answer([cond("c1"), conduct("c2", r=rating("major_deviation")), conduct("c3")])
        self.run_answer(a)
        ch = self.changes(a, a)
        key = self.row(a)["findings"][0]["key"]
        self.assertEqual((ch.reviewed, ch.new, ch.resolved, ch.pending, ch.uncovered, ch.held), ((key,), (), (), (), (), ()))
        got = K.correspond(self.row(a), a, CTX)
        self.assertEqual([m.partner["condition"] for m in got.values()], ["c2"])
        moved = answer([cond("c1"), conduct("c3"), conduct("c2")])                     # the order plays no part
        self.assertEqual([m.partner["condition"] for m in K.correspond(self.row(a), moved, CTX).values()], ["c2"])
        unrated = answer([cond("c1"), conduct("c2", r=rating("cannot_rate")), conduct("c3")])
        self.assertEqual(self.states(a, unrated), ["uncovered"])                       # the chosen one must still rate it

    def test_the_exact_span_is_chosen_over_a_wider_one(self):
        old = answer([cond("c1"), conduct("c2", r=rating("major_deviation"))])
        new = answer([cond("c1"), conduct("c4", quote="A driver shall stop before entering the crosswalk"), conduct("c5")])
        self.run_answer(new)
        got = K.correspond(self.row(old), new, CTX)
        self.assertEqual([(m.state, m.partner["condition"]) for m in got.values()], [("covered", "c5")])
        new = answer([cond("c1"), conduct("c2", quote="A driver shall stop before entering the crosswalk"), conduct("c5")])
        self.assertEqual([m.partner["condition"] for m in K.correspond(self.row(old), new, CTX).values()], ["c2"])  # ids first

    def test_ids_and_spans_both_ambiguous_are_pending(self):
        old = answer([cond("c1"), conduct("c2", r=rating("major_deviation"))])
        renumbered = answer([cond("c1"), conduct("c4"), conduct("c5")])                # same span, neither id named
        self.run_answer(renumbered)
        self.assertEqual(self.states(old, renumbered), ["pending"])
        both = answer([cond("c1"), conduct("c2", r=rating("major_deviation")), conduct("c3", r=rating("major_deviation"))])
        self.run_answer(both)
        self.assertEqual(len(self.row(both)["findings"]), 2)                           # one target, two places named
        self.assertEqual(self.states(both, both), ["pending"])

    def test_a_split_is_pending_and_no_overlap_is_uncovered(self):
        old = answer([cond("c1"), conduct(quote="shall stop before entering", r=rating("major_deviation"))])
        split = answer([cond("c1"), conduct("c2", quote="shall stop"), conduct("c3", quote="before entering the crosswalk")])
        self.run_answer(split)
        self.assertEqual(self.states(old, split), ["pending"])
        away = answer([cond("c1"), conduct(quote="the signal is red")])
        self.assertEqual(self.states(old, away), ["uncovered"])
        c = K.covers(self.row(old), away, CTX)
        self.assertEqual((len(c.uncovered), c.pending), (1, ()))

    def test_a_shifted_path_keeps_an_unfixed_finding_the_same(self):
        a_bad = rating("major_deviation", loc=L("bind[0]"))
        old = answer([cond("c1", r=a_bad), conduct(r=rating("major_deviation", loc=L("obl.and[2]")))])
        new = answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl.and[1]")))])
        o, n = self.row(old, CTX_AND), self.row(new, CTX_AND)
        self.assertNotEqual(o["findings"][1]["key"], n["findings"][0]["key"])        # the record's key keeps the location
        ch = K.finding_changes(o, n, new, CTX_AND)
        self.assertEqual((ch.new, ch.resolved, ch.reviewed), ((), (o["findings"][0]["key"],), (o["findings"][1]["key"],)))

    def test_another_distinction_on_the_same_span_is_a_new_finding(self):
        old = answer([cond("c1"), conduct(r=rating("major_deviation"))])
        new = answer([cond("c1"), conduct(r=rating("major_deviation", distinction_changed="place"))])
        ch = self.changes(old, new)
        self.assertEqual((len(ch.new), len(ch.resolved), ch.reviewed), (1, 1, ()))

    def test_added_condition_corresponds_by_node(self):
        place = extra("place", loc=L("app"))
        none = answer(extras=[])
        ch = self.changes(answer(extras=[place]), none)                              # deleted: fixed, nothing waits
        self.assertEqual((len(ch.resolved), ch.new, ch.pending, ch.uncovered), (1, (), (), ()))
        self.assertTrue(K.covers(self.row(answer(extras=[place])), none, CTX))
        moved = answer(extras=[extra("place", loc=L("obl.implies[1]"))])
        ch = self.changes(answer(extras=[place]), moved)                             # same node, another path: not fixed
        self.assertEqual((len(ch.reviewed), ch.resolved, ch.new), (1, (), ()))
        ch = self.changes(answer(extras=[place]), answer(extras=[extra("road_users", loc=L("app"))]))
        self.assertEqual((len(ch.new), len(ch.resolved), ch.reviewed), (1, 1, ()))   # another distinction: new
        other_node = answer(extras=[extra("place", loc=L("obl", "N2"))])
        self.assertEqual(len(self.changes(answer(extras=[place]), other_node).new), 1)
        two = answer(extras=[place, extra("place", loc=L("obl"))])
        ch = self.changes(two, answer(extras=[place]))
        self.assertEqual((len(ch.reviewed), len(ch.resolved), ch.new), (1, 1, ()))
        ch = self.changes(answer(extras=[place]), two)
        self.assertEqual((len(ch.reviewed), ch.resolved, len(ch.new)), (1, (), 1))

    def test_a_carried_row_is_the_old_review(self):
        old = self.row(answer([cond("c1"), conduct(r=rating("major_deviation"))]))
        ch = K.finding_changes(old, dict(old), None, None)
        self.assertEqual((ch.reviewed, ch.new, ch.uncovered), ((old["findings"][0]["key"],), (), ()))
        self.assertEqual(K.finding_changes(old, {"findings": []}, None, None).uncovered, (old["findings"][0]["key"],))


class Received(unittest.TestCase):
    """A received answer is read only with status completed, within the byte cap, as one JSON object valid against
    the schema and the answer checks; otherwise it is invalid as a whole."""

    def test_valid(self):
        raw = json.dumps(answer(), ensure_ascii=False)
        a, p = K.check_answer(raw, "completed", CTX)
        self.assertEqual((p, a), ([], answer()))
        a, p = K.check_answer(raw.encode("utf-8"), "completed", CTX)
        self.assertEqual(p, [])

    def test_status(self):
        raw = json.dumps(answer())
        for st in ("incomplete", "failed", None, "Completed"):
            a, p = K.check_answer(raw, st, CTX)
            self.assertEqual((a, len(p)), (None, 1), st)
            self.assertIn("not 'completed'", p[0])
            self.assertEqual(K.disposition(p, None, "bounded"), "spec_failed")

    def test_size(self):
        cap = K.answer_bytes()
        self.assertEqual(K.response_problems("a" * cap, "completed"), [])
        self.assertEqual(len(K.response_problems("a" * (cap + 1), "completed")), 1)
        self.assertEqual(len(K.response_problems("é" * (cap // 2 + 1), "completed")), 1)  # bytes, not chars
        self.assertEqual(len(K.response_problems(b"a" * (cap + 1), "incomplete")), 2)
        big = json.dumps(answer()) + " " * cap
        a, p = K.check_answer(big, "completed", CTX)
        self.assertEqual(a, None)
        self.assertIn("-byte cap", p[0])

    def test_not_json_or_schema_invalid(self):
        for raw in ("```json\n{}\n```", "[1]", "", b"\xff"):
            a, p = K.check_answer(raw, "completed", CTX)
            self.assertEqual((a, len(p)), (None, 1), raw)
        bad = answer()
        bad["extra"] = 1
        a, p = K.check_answer(json.dumps(bad), "completed", CTX)
        self.assertEqual(a, None)
        self.assertIn("Additional properties", p[0])

    def test_answer_problem(self):
        a, p = K.check_answer(json.dumps(answer([cond("c1", quote="A cyclist"), conduct()])), "completed", CTX)
        self.assertEqual((a, len(p)), (None, 1))
        self.assertIn("quote not found", p[0])


def lists(d):
    """The number of rows in each list `derive` gives."""
    return {k: len(d[k]) for k in ("findings", "approved_minor", "notes", "parameter_disputes", "corpus_questions", "holes",
                                   "warnings")}


NOTHING = {"findings": 0, "approved_minor": 0, "notes": 0, "parameter_disputes": 0, "corpus_questions": 0, "holes": 0,
           "warnings": 0}


class DerivationTable(Base):
    """One test per row of the derivation table: what each rating gives, by its approval and its behaviour
    difference."""

    def main(self, r):
        return self.run_answer(answer([cond("c1", r=r), conduct()]))

    def test_full_match_gives_nothing(self):
        _p, d, disp = self.main(rating(loc=L("bind[0]")))
        self.assertEqual((lists(d), d["clusters"], disp), (NOTHING, [], "spec_clear"))

    def test_credited_minor_is_an_approved_minor(self):
        """Kept with its difference and its approval, and no finding even where the difference changes a verdict."""
        r = rating("minor_deviation", loc=L("bind[0]"), behaviour_difference=bd())
        _p, d, disp = self.main(r)
        m = d["approved_minor"][0]
        self.assertEqual((lists(d), disp), (dict(NOTHING, approved_minor=1), "spec_clear"))
        self.assertEqual((m["approved"], m["quote"], m["reason"], m["behaviour_difference"], m["item"], m["condition"]),
                         ("abs.observable", "read through the conduct it refers to", "why", BD, "condition", "c1"))

    def test_uncredited_minor_is_warned_and_judged_as_unapproved(self):
        aa = {"section": "conv.other", "quote": "read from the map the trace carries"}
        _p, d, disp = self.main(rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa,
                                       distinction_changed="place", behaviour_difference=bd()))
        self.assertEqual((lists(d), disp), (dict(NOTHING, findings=1, warnings=1), "spec_finding"))
        w = d["warnings"][0]
        self.assertEqual((w["kind"], w["item"], w["condition"], w["location"]),
                         ("approval_not_credited", "condition", "c1", L("bind[0]")))
        _p, d, disp = self.main(rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa))
        self.assertEqual((lists(d), d["notes"][0]["why"], disp), (dict(NOTHING, notes=1, warnings=1),
                                                                   "no_behaviour_difference", "spec_clear"))

    def test_valid_rule_difference_is_a_finding(self):
        _p, d, disp = self.main(rating("major_deviation", loc=L("bind[0]")))
        f = d["findings"][0]
        self.assertEqual((lists(d), disp), (dict(NOTHING, findings=1), "spec_finding"))
        self.assertEqual((f["kind"], f["rating"], f["behaviour_difference"], f["distinction_changed"]),
                         ("deviation", "major_deviation", BD, "action"))

    def test_valid_parameter_value_difference_is_a_parameter_dispute(self):
        s = bd(parameters=[{"name": "stop_speed", "value": "0.1 m/s"}], concerns="parameter_value")
        _p, d, disp = self.main(rating("major_deviation", loc=L("bind[0]"), scenario=s))
        self.assertEqual((lists(d), disp), (dict(NOTHING, parameter_disputes=1), "spec_clear"))
        self.assertEqual((d["parameter_disputes"][0]["kind"], d["parameter_disputes"][0]["behaviour_difference"]),
                         ("deviation", s))

    def test_valid_corpus_difference_is_a_corpus_question(self):
        s = bd(concerns="corpus", corpus_source="def:driver")
        _p, d, disp = self.main(rating("major_deviation", loc=L("bind[0]"), scenario=s))
        self.assertEqual((lists(d), disp, d["corpus_questions"][0]["corpus_source"]),
                         (dict(NOTHING, corpus_questions=1), "spec_clear", "def:driver"))

    def test_unapproved_difference_without_a_valid_scenario_is_a_note(self):
        for r, why in ((rating("major_deviation", loc=L("bind[0]"), scenario=None), "no_behaviour_difference"),
                       (rating("major_deviation", loc=L("bind[0]"), scenario=bd(rule_verdict="breaks")), "verdicts_equal"),
                       (rating("major_deviation", loc=L("bind[0]"), distinction_changed="none"), "distinction_none")):
            _p, d, disp = self.main(r)
            n = d["notes"][0]
            self.assertEqual((lists(d), disp), (dict(NOTHING, notes=1), "spec_clear"), why)
            self.assertEqual((n["kind"], n["item"], n["location"], n["law_quote"], n["reason"], n["rating"], n["why"]),
                             ("deviation", "condition", L("bind[0]"), "A driver", "why", "major_deviation", why))

    def test_holes(self):
        _p, d, disp = self.main(rating("cannot_rate", loc=L("bind[0]")))
        self.assertEqual((lists(d), d["holes"][0]["kind"], disp), (dict(NOTHING, holes=1), "cannot_rate", "spec_incomplete"))
        for t, kind in ((dict(TERM, status="ungrounded", grounding="", grounding_source=""), "ungrounded"),
                        (dict(TERM, status="gap", grounding="", grounding_source=""), "gap"),
                        (dict(TERM, grounding="Lane markings", grounding_source="conv.other"), "ungrounded")):
            _p, d, disp = self.run_answer(answer([cond("c1", terms=[t]), conduct()]))
            self.assertEqual((lists(d), d["holes"][0]["kind"], disp), (dict(NOTHING, holes=1), kind, "spec_incomplete"))

    def test_a_note_never_replaces_a_hole(self):
        t = dict(TERM, status="gap", grounding="", grounding_source="")
        _p, d, disp = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=None),
                                                   terms=[t]), conduct()]))
        self.assertEqual((lists(d), disp), (dict(NOTHING, notes=1, holes=1), "spec_incomplete"))

    def test_credited_extra_is_an_approved_minor(self):
        aa = {"section": "abs.scope", "quote": "read from the device state"}
        _p, d, disp = self.run_answer(answer(extras=[extra("place", approved_abstraction=aa)]))
        m = d["approved_minor"][0]
        self.assertEqual((lists(d), disp, m["item"], m["approved"], m["behaviour_difference"]),
                         (dict(NOTHING, approved_minor=1), "spec_clear", "extra", "abs.scope", BD))

    def test_other_extras_follow_the_unapproved_rows(self):
        aa = {"section": "conv.other", "quote": "Lane markings"}
        for e, want in ((extra("place"), dict(NOTHING, findings=1)),
                        (extra("place", approved_abstraction=aa), dict(NOTHING, findings=1, warnings=1)),
                        (extra("place", scenario=bd(parameters=[{"name": "look_back", "value": "30 m"}],
                                                    concerns="parameter_value")), dict(NOTHING, parameter_disputes=1)),
                        (extra("place", scenario=bd(concerns="corpus", corpus_source="atom:ev.stopped")),
                         dict(NOTHING, corpus_questions=1)),
                        (extra("place", scenario=None), dict(NOTHING, notes=1)),
                        (extra("none"), dict(NOTHING, notes=1))):
            _p, d, disp = self.run_answer(answer(extras=[e]))
            self.assertEqual(lists(d), want, e)
            self.assertEqual(disp, "spec_finding" if want["findings"] else "spec_clear", e)
            rows = d["findings"] + d["parameter_disputes"] + d["corpus_questions"] + d["notes"]
            self.assertEqual((rows[0]["kind"], rows[0]["item"], rows[0]["effect"]), ("added_condition", "extra", "narrows"))

    def test_every_assessment_takes_a_behaviour_difference(self):
        for a, kind in ((answer([cond("c1"), conduct(occasion_rating=time_rating("major_deviation", loc="missing"))]),
                         "occasion"),
                        (answer([cond("c1"), conduct(order_rating=time_rating("major_deviation"))]), "order"),
                        (answer(comb=rating("major_deviation", loc=L("obl"))), "combination")):
            _p, d, _ = self.run_answer(a)
            self.assertEqual(self.kinds(d), [kind])
            b = copy.deepcopy(a)
            for x in [b["obligations"][0]["combination"]] + [c.get(k) for c in b["obligations"][0]["conditions"]
                                                             for k in ("occasion_rating", "order_rating")]:
                if isinstance(x, dict):
                    x.pop("behaviour_difference", None)
            _p, d, _ = self.run_answer(b)
            self.assertEqual(([n["kind"] for n in d["notes"]], d["findings"]), ([kind], []))

    def test_missing_main_note_does_not_suppress_time_ratings(self):
        """The time ratings of a conduct whose main rating is a missing-condition finding are attached to it; when the
        main rating is only a note, they are judged on their own, so no hole is hidden."""
        c = conduct(r=rating("major_deviation", loc="missing", scenario=None), order_rating=time_rating("cannot_rate"))
        _p, d, _ = self.run_answer(answer([cond("c1"), c]))
        self.assertEqual(([n["kind"] for n in d["notes"]], [h["item"] for h in d["holes"]]), (["missing_condition"], ["order"]))

    def test_disposition_reads_only_findings_and_holes(self):
        derived = K.empty()
        for k in ("approved_minor", "notes", "parameter_disputes", "corpus_questions", "warnings"):
            derived[k] = [{"kind": "x"}]
        derived["clusters"] = [["a", "b"]]
        self.assertEqual(K.disposition([], derived, "strict"), "spec_clear")
        self.assertEqual(K.disposition([], dict(derived, holes=[{"kind": "gap"}]), "strict"), "spec_incomplete")
        self.assertEqual(K.disposition([], dict(derived, findings=[{}]), "strict"), "spec_finding")


class ScenarioValidity(Base):
    """Each condition a behaviour difference must meet, with the `why` of the note it gives when it fails, and its
    passing control."""

    def why(self, s, dist="action"):
        _p, d, _ = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=s,
                                                                distinction_changed=dist)), conduct()]))
        rows = d["findings"] + d["parameter_disputes"] + d["corpus_questions"]
        return d["notes"][0]["why"] if d["notes"] else ("valid", len(rows))

    def test_no_behaviour_difference(self):
        self.assertEqual(self.why(None), "no_behaviour_difference")

    def test_verdicts_differ(self):
        for w, r in (("breaks", "breaks"), ("complies", "complies")):
            self.assertEqual(self.why(bd(words_verdict=w, rule_verdict=r)), "verdicts_equal")
        for w, r in (("breaks", "unknown"), ("complies", "breaks"), ("complies", "unknown")):
            self.assertEqual(self.why(bd(words_verdict=w, rule_verdict=r)), ("valid", 1))

    def test_rule_basis_indexed(self):
        self.assertEqual(self.why(bd(rule_basis=[L("obl"), L("obl.nope")])), "rule_basis_not_indexed")
        self.assertEqual(self.why(bd(rule_basis=[L("obl", "N9")])), "rule_basis_not_indexed")
        self.assertEqual(self.why(bd(rule_basis=[L("obl"), L("obl", "N2")])), ("valid", 1))

    def test_parameters_shown_with_an_equal_value(self):
        self.assertEqual(self.why(bd(parameters=[{"name": "speed_cap", "value": "0.1 m/s"}])), "parameter_not_shown")
        self.assertEqual(self.why(bd(parameters=[{"name": "stop_speed", "value": "0.2 m/s"}])), "parameter_value_mismatch")
        self.assertEqual(self.why(bd(parameters=[{"name": "stop_speed", "value": "0.1m/s"}])), "parameter_value_mismatch")
        for v in ("0.1 m/s", "0.1  m/s", " 0.1 m/s", "`0.1 m/s`", "`0.1` m/s"):
            self.assertEqual(self.why(bd(parameters=[{"name": "stop_speed", "value": v}])), ("valid", 1), v)
        bare = dict(CTX, params=[])
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"),
                                        scenario=bd(parameters=[{"name": "stop_speed", "value": "0.1 m/s"}]))), conduct()])
        self.assertEqual(K.derive(a, bare)["notes"][0]["why"], "parameter_not_shown")
        no_key = {k: v for k, v in CTX.items() if k != "params"}
        self.assertEqual(K.derive(a, no_key)["notes"][0]["why"], "parameter_not_shown")

    def test_readings_are_approved_entries(self):
        for r in (["conv.other"], ["abs.scope", "T-1"], ["abs.scope "]):
            self.assertEqual(self.why(bd(readings=r)), "reading_not_approved", r)
        for r in (["abs.scope"], ["[abs.observable]", "abs.scope"]):
            self.assertEqual(self.why(bd(readings=r)), ("valid", 1), r)

    def test_parameter_value_needs_a_parameter(self):
        self.assertEqual(self.why(bd(concerns="parameter_value")), "parameter_value_without_parameter")
        self.assertEqual(self.why(bd(concerns="parameter_value", parameters=[{"name": "stop_speed", "value": "0.1 m/s"}])),
                         ("valid", 1))

    def test_corpus_source_is_a_shown_definition_or_atom(self):
        for src in ("T-1", "conv.other", "abs.scope", "def:nowhere"):
            self.assertEqual(self.why(bd(concerns="corpus", corpus_source=src)), "corpus_source_invalid", src)
        for src in ("def:driver", "atom:ev.stopped"):
            self.assertEqual(self.why(bd(concerns="corpus", corpus_source=src)), ("valid", 1), src)

    def test_distinction_not_none(self):
        self.assertEqual(self.why(bd(), dist="none"), "distinction_none")
        for dist in ("action", "place", "time_or_order", "road_users", "feasibility"):
            self.assertEqual(self.why(bd(), dist=dist), ("valid", 1), dist)

    def test_first_failed_condition_is_the_why(self):
        s = bd(rule_verdict="breaks", rule_basis=[L("nope")], readings=["conv.other"])
        self.assertEqual(self.why(s, dist="none"), "verdicts_equal")
        self.assertEqual(self.why(bd(rule_basis=[L("nope")], readings=["conv.other"]), dist="none"),
                         "rule_basis_not_indexed")
        self.assertEqual(tuple(K.NOTE_WHY), ("no_behaviour_difference", "verdicts_equal", "rule_basis_not_indexed",
                                             "parameter_not_shown", "parameter_value_mismatch", "reading_not_approved",
                                             "premise_quote", "premise_approval", "open_premise_inconsistent",
                                             "parameter_value_without_parameter", "corpus_source_invalid",
                                             "distinction_none"))


class WholeAndLocal(unittest.TestCase):
    """What makes the whole answer invalid (its review incomplete, its findings only candidates), and what is handled
    where it occurs, the answer staying valid."""

    def invalid(self, a=None, raw=None, status="completed"):
        raw = raw if raw is not None else json.dumps(a)
        got, problems = K.check_answer(raw, status, CTX)
        self.assertIsNone(got)
        self.assertTrue(problems)
        return problems

    def test_schema_invalid(self):
        a = answer()
        a["obligations"][0]["conditions"][0]["behaviour_difference"] = copy.deepcopy(BD)   # on a full match
        self.assertIn("behaviour_difference", " ".join(self.invalid(a)))

    def test_over_the_byte_bound_or_cut_off(self):
        raw = json.dumps(answer())
        self.invalid(raw=raw + " " * (K.answer_bytes() - len(raw) + 1))
        self.assertEqual(K.check_answer(raw + " " * (K.answer_bytes() - len(raw)), "completed", CTX)[1], [])
        self.assertIn("'incomplete'", self.invalid(raw=raw, status="incomplete")[0])

    def test_a_necessary_quote_not_found_or_repeated_without_occurrence(self):
        q2 = "A driver shall stop before entering the crosswalk"               # occurs twice in the law
        bad_ob = answer()
        del bad_ob["obligations"][0]["occurrence"]
        cases = {
            "obligation repeated": bad_ob,
            "condition not found": answer([cond("c1", quote="A cyclist"), conduct()]),
            "condition repeated": answer([cond("c1", quote=q2, occurrence=None), conduct()]),
            "occasion not found": answer([cond("c1"), conduct(occasion={"event_quote": "leaving", "each": "each",
                                                                        "quote": "each time"})]),
            "order not found": answer([cond("c1"), conduct(order={"relation": "before", "anchor_quote": "the bridge"})]),
            "grounding not found": answer([cond("c1", terms=[dict(TERM, grounding="every person who walks")]), conduct()]),
            "law context not found": answer(extras=[extra(lc={"quote": "an officer signals", "quote_source": "T-1"})]),
            "law context repeated": answer(extras=[extra(lc={"quote": "A driver", "quote_source": "T-1"})]),
        }
        for name, a in cases.items():
            self.assertEqual(list(VALIDATOR.iter_errors(a)), [], name)
            self.invalid(a)

    def test_a_main_location_not_indexed(self):
        for a in (answer([cond("c1", r=rating(loc=L("bind[9]"))), conduct()]),
                  answer([cond("c1"), conduct(occasion_rating=time_rating(loc=L("obl.within")))]),
                  answer(comb=rating("major_deviation", loc=L("obl", "N9"))),
                  answer(extras=[extra(loc=L("obl", "N3"))])):
            self.assertIn("is not a rendered location", " ".join(self.invalid(a)))

    def valid(self, a):
        self.assertEqual(list(VALIDATOR.iter_errors(a)), [])
        got, problems = K.check_answer(json.dumps(a), "completed", CTX)
        self.assertEqual(problems, [])
        return K.derive(got, CTX)

    def test_a_related_location_is_dropped(self):
        d = self.valid(answer(comb=rating("major_deviation", loc=L("obl"), related_locations=[L("obl.x"), L("obl", "N2")])))
        self.assertEqual((d["findings"][0]["related_locations"], [(w["kind"], w["item"]) for w in d["warnings"]]),
                         ([L("obl", "N2")], [("related_location_dropped", "combination")]))

    def test_an_uncredited_approval_is_warned(self):
        aa = {"section": "abs.scope", "quote": "not in the entry"}
        d = self.valid(answer([cond("c1", r=rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa)), conduct()]))
        self.assertEqual(([w["kind"] for w in d["warnings"]], d["approved_minor"]), (["approval_not_credited"], []))

    def test_a_failed_scenario_is_a_note(self):
        d = self.valid(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=bd(rule_basis=[L("x")]))),
                               conduct()]))
        self.assertEqual(([n["why"] for n in d["notes"]], d["findings"]), (["rule_basis_not_indexed"], []))

    def test_an_invalid_rated_as_drops_only_the_link(self):
        d = self.valid(answer(extras=[extra(rated_as={"obligation": "o1", "condition": "c9"})]))
        self.assertEqual((len(d["findings"]), "rated_as" in d["findings"][0], [w["kind"] for w in d["warnings"]]),
                         (1, False, ["rated_as_dropped"]))


ALIAS_CTX = dict(CTX, index=CTX["index"] + [L("obl.implies[1].not")],
                 aliases=[{"rule": "N1", "alias": "bind[0].forall(vehicle v)", "path": "bind[0]"},
                          {"rule": "N1", "alias": "obl.implies[1].within(30 m)", "path": "obl.implies[1].within.body"},
                          {"rule": "N1", "alias": "obl.exists(pedestrian p)", "path": "obl.implies[0]"},
                          {"rule": "N1", "alias": "obl.exists(pedestrian p)", "path": "obl.implies[1]"},
                          {"rule": "N1", "alias": "obl.implies[1].not", "path": "obl.implies[1]"},
                          {"rule": "N1", "alias": "obl.always(t)", "path": "obl.nowhere"}])


class Aliases(Base):
    """A location S writes by its alias is the node's indexed location before anything reads it; an ambiguous alias
    resolves to nothing; a path such as `.not` that is itself indexed is kept as written."""

    def derive(self, a):
        self.assertEqual(list(VALIDATOR.iter_errors(a)), [])
        self.assertEqual(K.answer_problems(a, ALIAS_CTX), [])
        return K.derive(a, ALIAS_CTX)

    def test_table(self):
        self.assertEqual(K.aliases(ALIAS_CTX), {("N1", "bind[0].forall(vehicle v)"): "bind[0]",
                                                ("N1", "obl.implies[1].within(30 m)"): "obl.implies[1].within.body"})
        self.assertEqual(K.aliases(CTX), {})
        self.assertEqual(K.aliases({k: v for k, v in CTX.items() if k != "aliases"}), {})

    def test_a_resolved_alias(self):
        alias, canon = L("bind[0].forall(vehicle v)"), L("bind[0]")
        a = answer([cond("c1", r=rating("major_deviation", loc=alias, related_locations=[L("obl.implies[1].within(30 m)")],
                                        scenario=bd(rule_basis=[alias]))), conduct()])
        before = copy.deepcopy(a)
        d = self.derive(a)
        self.assertEqual(a, before)                                              # the answer is not changed
        f = d["findings"][0]
        self.assertEqual((f["location"], f["related_locations"], f["behaviour_difference"]["rule_basis"], d["warnings"]),
                         (canon, [L("obl.implies[1].within.body")], [canon], []))
        same = K.derive(answer([cond("c1", r=rating("major_deviation", loc=canon)), conduct()]), ALIAS_CTX)
        self.assertEqual(f["key"], same["findings"][0]["key"])                   # keyed on the indexed location
        self.assertEqual(K.answer_problems(a, CTX), [f"obligations[0].conditions[0].location {alias!r} is not a rendered "
                                                     "location"])               # without the alias the answer fails

    def test_an_ambiguous_alias_is_absent(self):
        amb = L("obl.exists(pedestrian p)")
        a = answer(comb=rating("major_deviation", loc=amb))
        self.assertEqual(len(K.answer_problems(a, ALIAS_CTX)), 1)
        d = self.derive(answer(comb=rating("major_deviation", loc=L("obl"), related_locations=[amb], scenario=bd(rule_basis=[amb]))))
        self.assertEqual(([w["kind"] for w in d["warnings"]], [n["why"] for n in d["notes"]]),
                         (["related_location_dropped"], ["rule_basis_not_indexed"]))
        self.assertEqual(len(K.answer_problems(answer(comb=rating(loc=L("obl.always(t)"))), ALIAS_CTX)), 1)  # target not indexed

    def test_not_is_not_aliased(self):
        nt = L("obl.implies[1].not")
        d = self.derive(answer([cond("c1"), conduct(r=rating("major_deviation", loc=nt, scenario=bd(rule_basis=[nt])))]))
        f = d["findings"][0]
        self.assertEqual((f["location"], f["behaviour_difference"]["rule_basis"]), (nt, [nt]))
        self.assertNotIn(("N1", "obl.implies[1].not"), K.aliases(ALIAS_CTX))


class Norm(Base):
    """Typographic backticks are removed before quotes, spans, counts and parameter values are compared."""

    def test_norm(self):
        self.assertEqual(K.norm("the `limit  line`\n and **it**"), "the limit line and it")
        self.assertEqual(K.norm("``x``"), "x")

    def test_quotes_and_spans_under_backticks(self):
        ctx = dict(CTX, sources=dict(CTX["sources"], **{"T-1": "A driver shall stop at the `limit line` each time.\n"
                                                                "A driver shall stop before entering the crosswalk."}))
        q = "shall stop at the limit line"
        self.assertEqual((K.count(ctx["sources"]["T-1"], q), K.count(ctx["sources"]["T-1"], "the `limit line` each")), (1, 1))
        self.assertEqual(K.span(ctx, "T-1", "`limit line`"), ["T-1", 27, 37])
        self.assertEqual(K.norm(ctx["sources"]["T-1"])[27:37], "limit line")
        a = answer([cond("c1", quote="A driver", occurrence=1), conduct(quote="shall stop at the `limit line`",
                                                                        occasion={"event_quote": "", "each": "open", "quote": ""},
                                                                        order={"relation": "none", "anchor_quote": ""})])
        a["obligations"][0]["quote"] = "A `driver` shall stop at the limit line"
        self.assertEqual(K.answer_problems(a, ctx), [])


class ConditionalRating(Base):
    """A rating under an unapproved reading is attached to the row of the main rating and never adds, removes or moves
    a row."""

    PROP = {"reading_id": "rd.x", "reading_status": "proposed", "rating": "full_match", "reason": "under it"}

    def test_it_never_removes_a_main_finding(self):
        for prop in (self.PROP, dict(self.PROP, rating="cannot_rate"), dict(self.PROP, rating="minor_deviation")):
            _p, d, disp = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"),
                                                                       rating_under_proposed_reading=prop)), conduct()]))
            f = d["findings"][0]
            self.assertEqual((lists(d), disp, f["reading_dependent"], f["proposed_reading"]),
                             (dict(NOTHING, findings=1), "spec_finding", True, prop))

    def test_it_never_adds_a_row(self):
        prop = dict(self.PROP, rating="major_deviation")
        _p, d, disp = self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]"), rating_under_proposed_reading=prop)),
                                              conduct()]))
        self.assertEqual((lists(d), disp), (NOTHING, "spec_clear"))
        _p, d, _ = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=None,
                                                                rating_under_proposed_reading=self.PROP)), conduct()]))
        self.assertEqual((lists(d), d["notes"][0]["reading_dependent"]), (dict(NOTHING, notes=1), True))


class RatedAs(Base):
    """`rated_as` is kept only when it names a condition of the answer rated as a deviation; otherwise only the link is
    dropped, with a warning, and the row is otherwise the same."""

    def test_kept(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation"))], extras=[extra(rated_as={"obligation": "o1",
                                                                                               "condition": "c2"})])
        _p, d, _ = self.run_answer(a)
        f = next(x for x in d["findings"] if x["kind"] == "added_condition")
        self.assertEqual((f["rated_as"], d["warnings"]), ({"obligation": "o1", "condition": "c2"}, []))
        m = answer([cond("c1", r=rating("minor_deviation", loc=L("bind[0]")))], extras=[extra(rated_as={"obligation": "o1",
                                                                                                        "condition": "c1"})])
        self.assertEqual(self.run_answer(m)[1]["warnings"], [])                 # a credited minor is a deviation too

    def test_invalid_drops_only_the_link(self):
        plain = self.run_answer(answer(extras=[extra()]))[1]["findings"]
        for ra in ({"obligation": "o9", "condition": "c2"}, {"obligation": "o1", "condition": "c9"},
                   {"obligation": "o1", "condition": "c1"}, {"obligation": "c2", "condition": "o1"}):
            a = answer([cond("c1"), conduct(r=rating("major_deviation"))], extras=[extra(rated_as=ra)])
            _p, d, disp = self.run_answer(a)
            f = next(x for x in d["findings"] if x["kind"] == "added_condition")
            self.assertNotIn("rated_as", f, ra)
            self.assertEqual(([w["kind"] for w in d["warnings"]], len(d["findings"]), disp),
                             (["rated_as_dropped"], 2, "spec_finding"), ra)
            self.assertEqual(f["key"], plain[0]["key"], ra)
        cr = answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))), conduct()],
                    extras=[extra("none", rated_as={"obligation": "o1", "condition": "c1"})])
        _p, d, _ = self.run_answer(cr)
        self.assertEqual(("rated_as" in d["notes"][0], [w["kind"] for w in d["warnings"]]), (False, ["rated_as_dropped"]))


class Clusters(Base):
    """Clusters list finding keys for presentation; they never change a list or a count."""

    def test_same_place_distinction_and_verdicts(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl")))], comb=rating("major_deviation", loc=L("obl")))
        _p, d, disp = self.run_answer(a)
        self.assertEqual((len(d["findings"]), disp), (2, "spec_finding"))
        self.assertEqual(d["clusters"], [[f["key"] for f in d["findings"]]])
        for other in (dict(distinction_changed="place"), dict(scenario=bd(rule_verdict="unknown"))):
            b = answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl")))],
                       comb=rating("major_deviation", loc=L("obl"), **other))
            self.assertEqual(self.run_answer(b)[1]["clusters"], [], other)

    def test_missing_never_clusters_and_rated_as_does(self):
        a = answer([cond("c1", r=rating("major_deviation", loc="missing")), conduct(r=rating("major_deviation", loc="missing"))])
        self.assertEqual(self.run_answer(a)[1]["clusters"], [])
        a = answer([cond("c1"), conduct(r=rating("major_deviation", loc="missing"))],
                   extras=[extra(rated_as={"obligation": "o1", "condition": "c2"})])
        _p, d, _ = self.run_answer(a)
        self.assertEqual(d["clusters"], [[f["key"] for f in d["findings"]]])

    def test_counts_unchanged(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation", loc=L("obl")))], comb=rating("major_deviation", loc=L("obl")),
                   extras=[extra(loc=L("obl"), rated_as={"obligation": "o1", "condition": "c2"}), extra(loc=L("obl"))])
        _p, d, _ = self.run_answer(a)
        keys = [f["key"] for f in d["findings"]]
        self.assertEqual((len(keys), len(set(keys))), (4, 4))
        self.assertEqual(sorted(k for c in d["clusters"] for k in c), sorted(keys))
        self.assertEqual(len(d["clusters"]), 1)
        d2 = K.derive(a, CTX)
        d2["clusters"] = []
        self.assertEqual({k: v for k, v in d.items() if k != "clusters"}, {k: v for k, v in d2.items() if k != "clusters"})


class Candidates(unittest.TestCase):
    """The findings of a schema-valid answer that failed another check, marked as candidates; [] for anything else; it
    never raises."""

    def test_not_a_json_object_or_schema_invalid(self):
        for raw in ("not json", "```json\n{}\n```", "[1]", "", "{}", b"\xff", None, 7, json.dumps({"obligations": []})):
            self.assertEqual(K.candidates(raw, CTX), [], raw)
        self.assertEqual(K.candidates("{", None), [])

    def test_a_failed_answer_gives_candidates(self):
        a = answer([cond("c1", quote="A driver shall stop before entering the crosswalk", occurrence=None,
                         r=rating("major_deviation", loc=L("bind[0]"))), conduct()])
        self.assertTrue(K.answer_problems(a, CTX))
        got = K.candidates(json.dumps(a), CTX)
        self.assertEqual([(f["kind"], f["candidate"]) for f in got], [("deviation", True)])
        self.assertEqual(K.candidates(a, CTX), got)
        self.assertEqual(K.candidates(json.dumps(a).encode(), CTX), got)

    def test_never_raises(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation"))])
        for ctx in (None, {}, {"index": None}, {"sources": None, "aliases": [1, None, {"rule": 1}]}, "ctx"):
            self.assertIsInstance(K.candidates(json.dumps(a), ctx), list, ctx)


class Bound(unittest.TestCase):
    """One answer-byte constant of 262,144, kept by the reviewer and read by the checks; an output bound of 64,000."""

    def test_constants(self):
        from harness.phases import review_spec
        self.assertEqual((review_spec.ANSWER_BYTES, review_spec.MAX_OUTPUT_TOKENS, K.answer_bytes()), (262144, 64000, 262144))
        self.assertFalse(hasattr(K, "MAX_ANSWER_BYTES"))

    def test_at_and_over_the_bound(self):
        self.assertEqual(K.response_problems("a" * 262144, "completed"), [])
        self.assertEqual(K.response_problems(b"a" * 262145, "completed"), ["the answer is 262145 bytes, over the 262144-byte cap"])

    def test_one_constant(self):
        from unittest import mock
        from harness.phases import review_spec
        d0 = review_spec.digest("gpt-6.1-sol")
        with mock.patch.object(review_spec, "ANSWER_BYTES", 10):
            self.assertEqual(len(K.response_problems("a" * 11, "completed")), 1)
            self.assertNotEqual(review_spec.digest("gpt-6.1-sol"), d0)
        with mock.patch.object(review_spec, "MAX_OUTPUT_TOKENS", 1):
            self.assertNotEqual(review_spec.digest("gpt-6.1-sol"), d0)


class Judge(unittest.TestCase):
    """The reviewer's judge returns what the stage reads: problems, findings, holes and disposition, the rows beside
    them, and candidate findings only for an invalid answer."""

    KEYS = {"problems", "findings", "holes", "disposition", "reading_dependent", "notes",
            "approved_minor", "parameter_disputes", "corpus_questions", "warnings", "clusters", "candidate_findings", "assessed"}

    def judge(self, text, status="completed", policy="strict"):
        from types import SimpleNamespace
        from harness.phases import review_spec
        return review_spec.Spec().judge(text, SimpleNamespace(context=CTX), policy, status=status)

    def test_valid(self):
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=None)), conduct(r=rating("major_deviation"))],
                   extras=[extra("none")])
        j = self.judge(json.dumps(a))
        self.assertEqual(set(j), self.KEYS)
        self.assertEqual((j["problems"], len(j["findings"]), len(j["notes"]), j["candidate_findings"], j["disposition"]),
                         ([], 1, 2, [], "spec_finding"))
        self.assertEqual(self.judge(json.dumps(answer()))["disposition"], "spec_clear")

    def test_invalid(self):
        a = answer([cond("c1", quote="A cyclist"), conduct(r=rating("major_deviation"))])
        j = self.judge(json.dumps(a))
        self.assertEqual(set(j), self.KEYS)
        self.assertEqual((len(j["problems"]), j["findings"], j["holes"], j["notes"], j["disposition"]),
                         (1, [], [], [], "spec_failed"))
        self.assertEqual([(f["kind"], f["candidate"]) for f in j["candidate_findings"]], [("deviation", True)])
        for text, status in (("{", "completed"), (json.dumps(answer()), "incomplete")):
            j = self.judge(text, status)
            self.assertEqual((j["disposition"], bool(j["problems"])), ("spec_failed", True))
        self.assertEqual(self.judge(json.dumps(a), status="incomplete")["candidate_findings"][0]["candidate"], True)

    def test_stand_in(self):
        from types import SimpleNamespace
        from harness.phases import review_spec
        t = review_spec.SpecTest()
        self.assertEqual(set(t.judge(t.ANSWER, SimpleNamespace(context={}), "strict")), self.KEYS)



# ---------------------------------------------------------------------------------------------
# Revision two and three: declarations as grounding sources, premises and conditional rows
# ---------------------------------------------------------------------------------------------
DECL = "asm.district"
#: CTX with a displayed declaration (its shown meaning as its text) and the operator's entries for the law.
CTX2 = dict(copy.deepcopy(CTX),
            sources=dict(CTX["sources"], **{DECL: "The place the subject travels is declared to lie within a district."}),
            kinds=dict(CTX["kinds"], **{DECL: "declaration"}),
            operator_entries={"OR-0001": {"status": "approved", "text": "A steady signal governs every lane it faces.",
                                          "law": "T-1", "quote": "the signal is red"},
                              "OR-0002": {"status": "pending",
                                          "text": "Whether the crosswalk is the near or the far one of the junction.",
                                          "law": "T-1", "quote": "the crosswalk"}})
EXPLICIT = {"basis": "explicit", "premise": "each red phase is an occasion", "quote": "each time the signal is red",
            "quote_source": "T-1"}
APPROVED = {"basis": "approved", "premise": "the signal governs the lane", "entry": "OR-0001",
            "quote": "governs every lane it faces"}
#: A load-bearing open premise: under its other meaning the words' verdict (complies) differs from BD's (breaks).
OPEN = {"basis": "open", "premise": "the near crosswalk", "quote": "the crosswalk", "quote_source": "T-1", "occurrence": 1,
        "question": "whether the crosswalk is the near or the far one", "alternative_meaning": "the far crosswalk",
        "verdict_under_alternative": "complies"}
#: An open premise whose other meaning gives BD's own words' verdict: a contradiction inside the answer.
SAME = dict(OPEN, verdict_under_alternative="breaks")


def major(scenario, loc=None, **kw):
    """A condition c1 rated a major deviation with `scenario`, and the default conduct."""
    return answer([cond("c1", r=rating("major_deviation", loc=loc or L("bind[0]"), scenario=scenario, **kw)), conduct()])


class RevisionTwo(Base):
    def run2(self, a, ctx=CTX2, policy="strict"):
        errs = sorted(VALIDATOR.iter_errors(a), key=str)
        self.assertEqual(errs, [], [e.message for e in errs])
        p = K.answer_problems(a, ctx)
        self.assertEqual(p, [])
        d = K.derive(a, ctx)
        return d, K.disposition(p, d, policy)

    def where(self, d):
        """How many rows each list holds, and the notes' whys."""
        return {"findings": len(d["findings"]), "reading": len(d["reading_dependent"]),
                "notes": [n["why"] for n in d["notes"]], "disputes": len(d["parameter_disputes"]),
                "questions": len(d["corpus_questions"])}

    def placed(self, d):
        """The one list the single unapproved row went to, or ("note", why)."""
        w = self.where(d)
        if w["notes"]:
            return "note", w["notes"][0]
        return next(k for k in ("findings", "reading", "disputes", "questions") if w[k])


class DeclarationGrounding(RevisionTwo):
    """A term may be grounded in a displayed declaration, its quote found in the declaration's shown meaning."""

    TERM_D = {"term": "district", "atom": None, "grounding": "declared to lie within a district",
              "grounding_source": DECL, "status": "grounded"}

    def test_a_declaration_grounds_a_term(self):
        d, disp = self.run2(answer([cond("c1", terms=[dict(self.TERM_D)]), conduct()]))
        self.assertEqual((d["holes"], disp), ([], "spec_clear"))

    def test_the_quote_must_occur_in_the_shown_meaning(self):
        a = answer([cond("c1", terms=[dict(self.TERM_D, grounding="declared to lie within a city")]), conduct()])
        self.assertEqual(K.answer_problems(a, CTX2),
                         [f"obligations[0].conditions[0].terms[0].grounding: quote not found in {DECL!r}"])

    def test_a_declaration_not_shown_is_a_problem(self):
        a = answer([cond("c1", terms=[dict(self.TERM_D)]), conduct()])
        self.assertEqual(K.answer_problems(a, CTX),
                         [f"obligations[0].conditions[0].terms[0].grounding: source {DECL!r} is not shown"])

    def test_a_declaration_is_never_a_corpus_source(self):
        self.assertEqual(K.GROUNDING_KINDS, ("definition", "atom", "declaration"))
        self.assertEqual(K.CORPUS_KINDS, ("definition", "atom"))
        d, _ = self.run2(major(bd(concerns="corpus", corpus_source=DECL)))
        self.assertEqual(self.placed(d), ("note", "corpus_source_invalid"))


class Premises(RevisionTwo):
    """Each premise basis: explicit, approved and open, its valid and its failing instances; a failing premise
    invalidates only its behaviour difference."""

    def test_explicit(self):
        twice = dict(EXPLICIT, quote="A driver shall stop before entering the crosswalk")
        for p in (EXPLICIT, dict(EXPLICIT, occurrence=1), dict(twice, occurrence=1), dict(twice, occurrence=2),
                  dict(EXPLICIT, quote="every person who drives", quote_source="def:driver")):
            self.assertEqual(self.placed(self.run2(major(bd(words_premises=[p])))[0]), "findings", p)
        for p in (twice, dict(twice, occurrence=3), dict(EXPLICIT, occurrence=2), dict(EXPLICIT, quote="each time it is green"),
                  dict(EXPLICIT, quote_source="T-9"), dict(EXPLICIT, quote="declared to lie", quote_source=DECL),
                  dict(EXPLICIT, quote="read from the device state", quote_source="abs.scope"),
                  dict(EXPLICIT, quote="the road user u is stationary", quote_source="atom:ev.stopped")):
            self.assertEqual(self.placed(self.run2(major(bd(words_premises=[p])))[0]), ("note", "premise_quote"), p)

    def test_explicit_missing_occurrence_is_a_note_not_an_invalid_answer(self):
        twice = dict(EXPLICIT, quote="A driver shall stop before entering the crosswalk")
        a = major(bd(words_premises=[twice]))
        got, problems = K.check_answer(json.dumps(a), "completed", CTX2)
        self.assertEqual((problems, got is not None), ([], True))
        d = K.derive(got, CTX2)
        self.assertEqual((self.where(d)["notes"], d["findings"], K.disposition(problems, d, "strict")),
                         (["premise_quote"], [], "spec_clear"))
        self.assertEqual(d["notes"][0]["behaviour_difference"]["words_premises"], [twice])

    def test_approved(self):
        for p in (APPROVED, dict(APPROVED, entry="[OR-0001]"),
                  dict(APPROVED, entry="abs.scope", quote="read from the device state"),
                  dict(APPROVED, entry="[abs.observable]", quote="read through the conduct")):
            self.assertEqual(self.placed(self.run2(major(bd(words_premises=[p])))[0]), "findings", p)
        for p in (dict(APPROVED, entry="OR-0002", quote="the near or the far one"),          # a pending entry
                  dict(APPROVED, entry="OR-0009"), dict(APPROVED, quote="every road it faces"),
                  dict(APPROVED, entry="conv.other", quote="Lane markings"),                    # not an approved entry
                  dict(APPROVED, entry="abs.scope", quote="governs every lane it faces"),       # another entry's words
                  dict(APPROVED, entry="T-1", quote="A driver"), dict(APPROVED, entry=DECL, quote="declared")):
            self.assertEqual(self.placed(self.run2(major(bd(words_premises=[p])))[0]), ("note", "premise_approval"), p)
        no_ops = {k: v for k, v in CTX2.items() if k != "operator_entries"}
        self.assertEqual(self.placed(self.run2(major(bd(words_premises=[APPROVED])), no_ops)[0]),
                         ("note", "premise_approval"))

    def test_premise_order_and_first_failure(self):
        bad_explicit, bad_approved = dict(EXPLICIT, quote="nowhere"), dict(APPROVED, entry="OR-0009")
        d, _ = self.run2(major(bd(words_premises=[bad_approved, bad_explicit])))
        self.assertEqual(self.where(d)["notes"], ["premise_quote"])
        d, _ = self.run2(major(bd(words_premises=[bad_approved], readings=["conv.other"])))
        self.assertEqual(self.where(d)["notes"], ["reading_not_approved"])
        d, _ = self.run2(major(bd(words_premises=[bad_approved], concerns="parameter_value")))
        self.assertEqual(self.where(d)["notes"], ["premise_approval"])

    def test_open_with_a_pending_entry_or_none(self):
        """A named pending entry is kept as that entry's id, given plainly or in square brackets."""
        for p in (OPEN, dict(OPEN, entry="OR-0002"), dict(OPEN, entry="[OR-0002]")):
            d, _ = self.run2(major(bd(words_premises=[p])))
            self.assertEqual((self.placed(d), d["warnings"]), ("reading", []), p)
            want = dict(p, entry="OR-0002") if "entry" in p else p
            self.assertEqual(d["reading_dependent"][0]["behaviour_difference"]["words_premises"], [want])

    def test_open_with_an_unknown_entry_is_dropped_and_warned(self):
        for entry in ("OR-0009", "OR-0001", "abs.scope", "Q-1"):
            a = major(bd(words_premises=[dict(OPEN, entry=entry), dict(EXPLICIT)]))
            before = copy.deepcopy(a)
            d, _ = self.run2(a)
            self.assertEqual(a, before)
            row = d["reading_dependent"][0]
            self.assertEqual(row["behaviour_difference"]["words_premises"], [dict(OPEN), dict(EXPLICIT)], entry)
            self.assertEqual([(w["kind"], w["obligation"], w["condition"]) for w in d["warnings"]],
                             [("open_entry_unknown", "o1", "c1")], entry)
            self.assertIn(entry, d["warnings"][0]["detail"])
        self.assertIn("open_entry_unknown", K.WARNINGS)

    def test_an_open_entry_is_checked_on_a_note_too(self):
        d, _ = self.run2(major(bd(words_premises=[dict(OPEN, entry="OR-0009")], rule_verdict="breaks")))
        self.assertEqual((self.where(d)["notes"], [w["kind"] for w in d["warnings"]]),
                         (["verdicts_equal"], ["open_entry_unknown"]))
        self.assertEqual(d["notes"][0]["behaviour_difference"]["words_premises"], [dict(OPEN)])

    def test_open_quote_is_checked_as_an_explicit_one(self):
        """An open premise quotes a law or definition source in which its quote is found, with its occurrence where it
        recurs and none beyond the matches; any other is the note premise_quote, never an invalid answer."""
        once = dict(OPEN, quote="each time the signal is red")
        once.pop("occurrence")
        for p in (OPEN, dict(OPEN, occurrence=2), once, dict(OPEN, quote="every person who drives",
                                                               quote_source="def:driver", occurrence=1)):
            self.assertEqual(self.placed(self.run2(major(bd(words_premises=[p])))[0]), "reading", p)
        recurring = dict(OPEN)
        recurring.pop("occurrence")
        for p in (recurring, dict(OPEN, occurrence=3), dict(OPEN, quote="the far crosswalk"), dict(OPEN, quote_source="T-9"),
                  dict(OPEN, quote="declared to lie", quote_source=DECL),
                  dict(OPEN, quote="the road user u is stationary", quote_source="atom:ev.stopped"),
                  dict(OPEN, quote="read from the device state", quote_source="abs.scope")):
            a = major(bd(words_premises=[p]))
            got, problems = K.check_answer(json.dumps(a), "completed", CTX2)
            self.assertEqual((problems, got is not None), ([], True), p)
            self.assertEqual(self.placed(self.run2(a)[0]), ("note", "premise_quote"), p)

    def test_inconsistency_follows_premise_approval(self):
        """An open premise whose other meaning gives the words' verdict is checked after the premises' quotes and
        approvals, and before the conditions of what the difference concerns."""
        for premises, other, why in (([SAME, dict(EXPLICIT, quote="nowhere")], {}, "premise_quote"),
                                     ([dict(SAME, quote="nowhere")], {}, "premise_quote"),
                                     ([SAME, dict(APPROVED, entry="OR-0009")], {}, "premise_approval"),
                                     ([OPEN, SAME], {}, "open_premise_inconsistent"),
                                     ([SAME], {"concerns": "parameter_value"}, "open_premise_inconsistent"),
                                     ([SAME], {"concerns": "corpus", "corpus_source": DECL}, "open_premise_inconsistent")):
            d, _ = self.run2(major(bd(words_premises=premises, **other)))
            self.assertEqual(self.where(d)["notes"], [why], (premises, other))
        self.assertEqual(K.NOTE_WHY.index("open_premise_inconsistent"), K.NOTE_WHY.index("premise_approval") + 1)
        d, _ = self.run2(major(bd(words_premises=[dict(OPEN, verdict_under_alternative="breaks")], words_verdict="complies",
                                  rule_verdict="breaks")))
        self.assertEqual(self.placed(d), "reading")


class Routing(RevisionTwo):
    """A valid behaviour difference concerning the rules: a finding with no open premise; else a conditional row in
    reading_dependent. parameter_value and corpus are routed as before. An open premise whose other meaning gives the
    words' own verdict makes its difference a note and adds a hole."""

    def test_no_open_premise_is_a_finding(self):
        d, disp = self.run2(major(bd(words_premises=[EXPLICIT, APPROVED])))
        self.assertEqual((self.where(d), disp), ({"findings": 1, "reading": 0, "notes": [], "disputes": 0,
                                                  "questions": 0}, "spec_finding"))
        self.assertNotIn("both", d["findings"][0])

    def test_open_premise_is_reading_dependent(self):
        d, _ = self.run2(major(bd(words_premises=[EXPLICIT, OPEN])))
        w = self.where(d)
        self.assertEqual((w["findings"], w["reading"]), (0, 1))
        self.assertNotIn("both", d["reading_dependent"][0])
        self.assertEqual([(h["kind"], h["reason"]) for h in d["holes"]],
                         [("conditional_difference", "the difference the words and the rules give rests on an open reading "
                                                     "premise")])

    def test_an_inconsistent_open_premise_is_a_note_with_a_hole(self):
        a = major(bd(words_premises=[SAME]))
        for policy in ("strict", "bounded"):
            d, disp = self.run2(a, policy=policy)
            self.assertEqual((self.where(d)["notes"], d["findings"], d["reading_dependent"], disp),
                             (["open_premise_inconsistent"], [], [], "spec_incomplete"), policy)
        note, (hole,) = d["notes"][0], d["holes"]
        self.assertEqual((hole["kind"], hole["key"], hole["bound_to"]),
                         ("open_premise_inconsistent", note["key"], {"obligation": "o1", "condition": "c1"}))
        self.assertEqual(note["key"], K._sha(K._finding_identity(note, "T-1")))
        self.assertIn("\u201cwhether the crosswalk is the near or the far one\u201d", hole["reason"])
        self.assertFalse(K.bounded_hole(hole))
        self.assertNotIn("open_premise_inconsistent", K.BOUNDED_HOLES)

    def test_parameter_value_and_corpus_unchanged(self):
        pv = bd(concerns="parameter_value", parameters=[{"name": "stop_speed", "value": "0.1 m/s"}], words_premises=[OPEN])
        d, disp = self.run2(major(pv))
        self.assertEqual((self.placed(d), d["holes"], disp), ("disputes", [], "spec_clear"))
        d, disp = self.run2(major(bd(concerns="corpus", corpus_source="def:driver", words_premises=[OPEN])))
        self.assertEqual((self.placed(d), d["holes"], disp), ("questions", [], "spec_clear"))

    def test_kinds_items_and_extras(self):
        cnd = bd(words_premises=[OPEN])
        a = answer([cond("c1", r=rating("major_deviation", loc="missing", scenario=cnd)),
                    conduct(order_rating=time_rating("major_deviation", scenario=cnd))],
                   comb=rating("major_deviation", loc=L("obl"), scenario=cnd), extras=[extra(scenario=cnd)])
        d, _ = self.run2(a)
        self.assertEqual([(r["kind"], r["item"]) for r in d["reading_dependent"]],
                         [("missing_condition", "condition"), ("order", "order"), ("combination", "combination"),
                          ("added_condition", "extra")])
        self.assertEqual(d["findings"], [])

    def test_a_conditional_missing_main_does_not_suppress_its_time_ratings(self):
        a = answer([cond("c1"), conduct(r=rating("major_deviation", loc="missing", scenario=bd(words_premises=[OPEN])),
                                        occasion_rating=time_rating("major_deviation"))])
        d, _ = self.run2(a)
        self.assertEqual(([r["kind"] for r in d["reading_dependent"]], [f["kind"] for f in d["findings"]]),
                         (["missing_condition"], ["occasion"]))
        self.assertNotIn("attached", d["reading_dependent"][0])


class ConditionalDisposition(RevisionTwo):
    """Each conditional row adds one hole of kind conditional_difference keyed by its finding identity: spec_incomplete
    under strict, spec_conditional under bounded; never clear, never a finding, never a candidate for repair."""

    def test_one_hole_per_row_keyed_as_the_row(self):
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=bd(words_premises=[OPEN]))),
                    conduct(r=rating("major_deviation", scenario=bd(words_premises=[OPEN])))],
                   extras=[extra(scenario=bd(words_premises=[OPEN]))])
        d, _ = self.run2(a)
        rows = d["reading_dependent"]
        holes = [h for h in d["holes"] if h["kind"] == "conditional_difference"]
        self.assertEqual((len(rows), len(d["holes"])), (3, 3))
        self.assertEqual([h["key"] for h in holes], [r["key"] for r in rows])
        for r, h in zip(rows, holes):
            self.assertEqual(r["key"], K._sha(K._finding_identity(r, "T-1")))
            self.assertEqual({k: h[k] for k in ("item", "obligation", "condition", "location", "at", "law_quote")},
                             {k: r[k] for k in ("item", "obligation", "condition", "location", "at", "law_quote")})
        self.assertEqual({h["reason"] for h in holes}, {"the difference the words and the rules give rests on an open "
                                                        "reading premise"})
        self.assertIsNone(holes[2]["at"])
        self.assertEqual([h["bound_to"] for h in holes], [{"obligation": "o1", "condition": "c1"},
                                                          {"obligation": "o1", "condition": "c2"}, None])

    def test_strict_and_bounded(self):
        for s in (bd(words_premises=[OPEN]), bd(words_premises=[EXPLICIT, OPEN, dict(OPEN, entry="OR-0002")])):
            a = major(s)
            self.assertEqual(self.run2(a)[1], "spec_incomplete")
            self.assertEqual(self.run2(a, policy="bounded")[1], "spec_conditional")
        hole = {"kind": "conditional_difference", "at": None, "reason": "r", "key": "k", "bound_to": None}
        self.assertEqual(K.disposition([], {"findings": [], "holes": [hole], "assessed": 1}, "bounded"), "spec_incomplete")
        bound = dict(hole, bound_to={"obligation": "o1", "condition": None})
        self.assertEqual(K.disposition([], {"findings": [], "holes": [bound], "assessed": 1}, "bounded"), "spec_conditional")
        self.assertEqual(K.disposition([], {"findings": [], "holes": [dict(bound, reason=" ")], "assessed": 1}, "bounded"),
                         "spec_incomplete")

    def test_a_finding_beside_a_conditional_row_is_a_finding(self):
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=bd(words_premises=[OPEN]))),
                    conduct(r=rating("major_deviation"))])
        self.assertEqual(self.run2(a, policy="bounded")[1], "spec_finding")

    def test_never_clear_never_repair_never_a_candidate(self):
        a = major(bd(words_premises=[OPEN]))
        d, disp = self.run2(a)
        self.assertEqual((d["findings"], disp), ([], "spec_incomplete"))
        self.assertEqual(K.candidates(json.dumps(a), CTX2), [])
        bad = copy.deepcopy(a)
        bad["obligations"][0]["conditions"][0]["quote"] = "A cyclist"
        self.assertTrue(K.answer_problems(bad, CTX2))
        self.assertEqual(K.candidates(json.dumps(bad), CTX2), [])

    def test_joint_keys_with_findings(self):
        """A finding and a conditional row of the same identity get distinct keys, in answer order."""
        same = {"quote": "A driver", "occurrence": 1}
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=bd(words_premises=[OPEN])), **same),
                    cond("c3", r=rating("major_deviation", loc=L("bind[0]")), **same), conduct()])
        d, _ = self.run2(a)
        k = K._sha(K._finding_identity(d["findings"][0], "T-1"))
        self.assertEqual((d["reading_dependent"][0]["key"], d["findings"][0]["key"]), (k, k + "#2"))

    def test_candidates_never_raise_on_odd_entries(self):
        a = major(bd(words_premises=[dict(OPEN, entry="OR-0002"), APPROVED]))
        for ops in (None, [], "x", {"OR-0001": None}, {"OR-0001": {"status": "approved"}}, {"OR-0002": []}):
            self.assertIsInstance(K.candidates(json.dumps(a), dict(CTX2, operator_entries=ops)), list, ops)

    def test_judge_returns_the_list(self):
        from types import SimpleNamespace
        from harness.phases import review_spec
        a = answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]"), scenario=bd(words_premises=[OPEN]))),
                    conduct(r=rating("major_deviation", scenario=bd(words_premises=[OPEN])))])
        j = review_spec.Spec().judge(json.dumps(a), SimpleNamespace(context=CTX2), "bounded", status="completed")
        self.assertEqual((len(j["reading_dependent"]), j["findings"], j["disposition"]), (2, [], "spec_conditional"))
        self.assertNotIn("data_conditional", j)
        self.assertEqual(sorted(h["kind"] for h in j["holes"]), ["conditional_difference"] * 2)
        j = review_spec.Spec().judge("{", SimpleNamespace(context=CTX2), "bounded", status="completed")
        self.assertEqual((j["reading_dependent"], j["disposition"]), ([], "spec_failed"))


# ---------------------------------------------------------------------------------------------
# Recorded answers of the smoke34 spec review, round 3, with the contexts they were rendered with
# ---------------------------------------------------------------------------------------------
R3 = Path(__file__).resolve().parent / "fixtures" / "s" / "r3"
#: The recorded calls by what they test (`occurrence`: the repeated quotes each leaves unlocated; `declaration`: the
#: problems each keeps that are not about a declaration), each with its law, and each law's displayed declarations
#: with their meanings as the recorded prompt showed them.
R3_CASES = json.loads((R3 / "cases.json").read_text(encoding="utf-8"))


def r3(cid, law):
    """(raw answer text, context) of one recorded call. The answers predate the conduct and premise fields of a
    behaviour difference; `current_form` adds them for the schema check."""
    return (gzip.decompress((R3 / f"{cid}.answer.json.gz").read_bytes()).decode("utf-8"),
            json.loads(gzip.decompress((R3 / f"{law}.context.json.gz").read_bytes())))


def current_form(answer_):
    """The answer with every behaviour difference given a conduct and no premise: no judgment is added to it."""
    a = copy.deepcopy(answer_)

    def fix(x):
        if isinstance(x, dict) and isinstance(x.get("behaviour_difference"), dict):
            x["behaviour_difference"].update(conduct={"road_users": "r", "event": "e", "observations": "o"},
                                             words_premises=[])
    for ob in a["obligations"]:
        fix(ob.get("combination"))
        for c in ob["conditions"]:
            for x in (c, c.get("occasion_rating"), c.get("order_rating")):
                fix(x)
    for e in a["rule_extra_conditions"]:
        fix(e)
    return a


def with_declarations(ctx, law, kind="declaration"):
    """The context as the current render gives it for the law's displayed declarations: each one a source of `kind`
    whose text is its meaning as the recorded prompt showed it."""
    decls = R3_CASES["declarations"][law]
    return dict(ctx, sources=dict(ctx["sources"], **decls), kinds=dict(ctx["kinds"], **{i: kind for i in decls}))


class R3Occurrence(unittest.TestCase):
    """The three recorded answers that quote a repeated condition or law-context quote without its occurrence stay
    invalid as a whole: no occurrence is assumed. Given the occurrence, or a quote long enough to occur once, the
    same answer is valid."""

    CASES = R3_CASES["occurrence"]

    @staticmethod
    def quoted(a, where):
        """The object that carries the quote at `where`."""
        x = a
        for part in where.split(".")[:-1]:
            name, _, i = part.partition("[")
            x = x[name][int(i[:-1])] if i else x[name]
        return x

    def test_three_cases(self):
        self.assertEqual(len(self.CASES), 3)

    def test_still_invalid_with_no_default_occurrence(self):
        for cid, case in self.CASES.items():
            raw, ctx = r3(cid, case["law"])
            a = current_form(json.loads(raw))
            self.assertEqual(list(VALIDATOR.iter_errors(a)), [], cid)
            got, problems = K.check_answer(json.dumps(a), "completed", ctx)
            self.assertIsNone(got, cid)
            self.assertEqual([p.split(":")[0] for p in problems], case["unlocated"], cid)
            self.assertTrue(all("gives no occurrence" in p for p in problems), cid)
            self.assertEqual(K.disposition(problems, None, "strict"), "spec_failed")
            self.assertEqual(K.answer_problems(json.loads(raw), ctx), problems, cid)

    def test_valid_with_the_occurrence(self):
        for cid, case in self.CASES.items():
            raw, ctx = r3(cid, case["law"])
            a = current_form(json.loads(raw))
            for w in case["unlocated"]:
                self.assertIsNone(self.quoted(a, w).get("occurrence"), (cid, w))
                self.quoted(a, w)["occurrence"] = 1
            got, problems = K.check_answer(json.dumps(a), "completed", ctx)
            self.assertEqual((problems, got is not None), ([], True), cid)

    def test_valid_with_a_quote_that_occurs_once(self):
        for cid, case in self.CASES.items():
            raw, ctx = r3(cid, case["law"])
            a = current_form(json.loads(raw))
            for w in case["unlocated"]:
                x = self.quoted(a, w)
                text, q = K.norm(ctx["sources"][x["quote_source"]]), K.norm(x["quote"])
                start = text.find(q)
                end = start + len(q)
                while K.count(text, text[start:end]) > 1:
                    end += 1
                x["quote"] = text[start:end]
            got, problems = K.check_answer(json.dumps(a), "completed", ctx)
            self.assertEqual((problems, got is not None), ([], True), cid)


class R3Declarations(unittest.TestCase):
    """The four recorded answers that ground a term in a displayed declaration: their declaration problems go once the
    context lists the declaration as a source of kind declaration; what else an answer gets wrong stays."""

    CASES = R3_CASES["declaration"]

    def test_four_cases(self):
        self.assertEqual(len(self.CASES), 4)

    def test_declaration_problems_go(self):
        """All four answers are valid with the declarations shown: 587-2a p1 numbers its conditions per obligation, and
        587-2a p2 quotes an atom contract's words with their first letter capitalised."""
        self.assertEqual([c["other_problems"] for c in self.CASES.values()], [[]] * 4)
        for cid, case in self.CASES.items():
            raw, ctx = r3(cid, case["law"])
            a = current_form(json.loads(raw))
            self.assertEqual(list(VALIDATOR.iter_errors(a)), [], cid)
            before = K.answer_problems(a, ctx)
            gone = [p for p in before if "is not shown" in p]
            self.assertTrue(gone and all(".grounding: source '" in p for p in gone), cid)
            after = K.answer_problems(a, with_declarations(ctx, case["law"]))
            self.assertEqual(after, case["other_problems"], cid)
            self.assertEqual([p for p in before if p not in gone], after, cid)

    def test_valid_answers_ground_without_a_hole(self):
        valid = {cid: c for cid, c in self.CASES.items() if not c["other_problems"]}
        self.assertEqual(len(valid), 4)
        for cid, case in valid.items():
            raw, ctx = r3(cid, case["law"])
            decls = list(R3_CASES["declarations"][case["law"]])
            ctx2 = with_declarations(ctx, case["law"])
            got, problems = K.check_answer(json.dumps(current_form(json.loads(raw))), "completed", ctx2)
            self.assertEqual((problems, got is not None), ([], True), cid)

            def on_declarations(c):
                return [h for h in K.derive(got, c)["holes"] if any(i in str(h.get("reason")) for i in decls)]
            self.assertEqual(on_declarations(ctx2), [], cid)
            self.assertTrue(on_declarations(with_declarations(ctx, case["law"], "convention")), cid)


class ConditionPairs(Base):
    """A condition is named by (obligation id, condition id): two obligations may number their conditions alike, and
    every reference to a condition reads the pair."""

    def two(self, second_c1=None, extras=None):
        a = answer([cond("c1"), conduct()], extras=extras)
        ob2 = {"id": "o2", "quote": "A driver shall stop before entering the crosswalk", "quote_source": "T-1",
               "occurrence": 2, "conditions": [second_c1 or cond("c1"), conduct()], "combination": rating(loc=L("obl"))}
        a["obligations"].append(ob2)
        return a

    def test_same_condition_ids_in_two_obligations_are_valid(self):
        p, d, disp = self.run_answer(self.two())
        self.assertEqual((p, disp), ([], "spec_clear"))

    def test_rows_rated_as_and_clusters_read_the_pair(self):
        dev = cond("c1", r=rating("major_deviation", loc=L("bind[0]")))
        a = self.two(second_c1=dev, extras=[extra(rated_as={"obligation": "o2", "condition": "c1"})])
        _p, d, _ = self.run_answer(a)
        f = [x for x in d["findings"] if x["item"] == "condition"]
        self.assertEqual([(x["obligation"], x["condition"]) for x in f], [("o2", "c1")])
        added = next(x for x in d["findings"] if x["item"] == "extra")
        self.assertEqual(added["rated_as"], {"obligation": "o2", "condition": "c1"})
        self.assertIn(sorted([f[0]["key"], added["key"]]), [sorted(c) for c in d["clusters"]])
        # o1's c1 is a full match: a rated_as naming it is dropped, though o2's c1 deviates
        a = self.two(second_c1=dev, extras=[extra(rated_as={"obligation": "o1", "condition": "c1"})])
        _p, d, _ = self.run_answer(a)
        self.assertEqual([w["kind"] for w in d["warnings"]], ["rated_as_dropped"])

    def test_occasion_and_order_rows_carry_the_pair(self):
        a = self.two()
        a["obligations"][1]["conditions"][1]["order_rating"] = time_rating("major_deviation")
        _p, d, _ = self.run_answer(a)
        self.assertEqual([(x["item"], x["obligation"], x["condition"]) for x in d["findings"]], [("order", "o2", "c2")])

    def test_correspondence_partners_read_the_pair(self):
        dev = cond("c1", r=rating("major_deviation", loc=L("bind[0]")), quote="A driver", occurrence=2)
        old = self.two(second_c1=dev)
        _p, d, _ = self.run_answer(old)
        row = {"law_id": "T-1", "findings": d["findings"]}
        self.assertEqual(K.covers(row, old, CTX).partners, {d["findings"][0]["key"]: {"of": "condition",
                                                                                     "obligation": "o2",
                                                                                     "condition": "c1"}})
        self.assertEqual(K.finding_changes(row, {"findings": d["findings"]}, old, CTX).reviewed, (d["findings"][0]["key"],))

    def test_candidates_read_the_pair(self):
        dev = cond("c1", r=rating("major_deviation", loc=L("bind[0]")))
        bad = self.two(second_c1=dev)
        bad["obligations"][1]["conditions"].append(cond("c1"))
        self.assertEqual(K.answer_problems(bad, CTX), ["obligations[1].conditions[2].id 'c1' repeats obligations[1].conditions[0]"])
        self.assertEqual([(f["obligation"], f["condition"], f["candidate"]) for f in K.candidates(json.dumps(bad), CTX)],
                         [("o2", "c1", True)])


class FirstLetterCase(Base):
    """A quote with no exact match matches with its first character in the other case, wherever a quote is located;
    any other difference of case fails, and a quote that matched before keeps its occurrences."""

    def test_every_located_quote(self):
        cases = {
            "obligation": answer(),
            "condition": answer([cond("c1", quote="a driver", occurrence=2), conduct()]),
            "grounding": answer([cond("c1", terms=[dict(TERM, grounding="Every person who drives")]), conduct()]),
            "occasion and order": answer([cond("c1"), conduct(occasion={"event_quote": "Entering the crosswalk",
                                                                        "each": "each", "quote": "Each time"},
                                                              order={"relation": "before",
                                                                     "anchor_quote": "Entering the crosswalk"})]),
            "law context": answer(extras=[extra(lc={"quote": "Unless an officer directs otherwise", "quote_source": "T-1"})]),
        }
        cases["obligation"]["obligations"][0]["quote"] = "a driver shall stop before entering the crosswalk"
        for name, a in cases.items():
            self.assertEqual(K.answer_problems(a, CTX), [], name)
        bad = {
            "condition": answer([cond("c1", quote="A Driver", occurrence=None), conduct()]),
            "grounding": answer([cond("c1", terms=[dict(TERM, grounding="every Person who drives")]), conduct()]),
            "law context": answer(extras=[extra(lc={"quote": "UNLESS an officer", "quote_source": "T-1"})]),
        }
        for name, a in bad.items():
            self.assertEqual(len(K.answer_problems(a, CTX)), 1, name)
            self.assertIn("quote not found", K.answer_problems(a, CTX)[0], name)

    def test_approval_and_premises(self):
        minor = rating("minor_deviation", loc=L("bind[0]"))
        minor["approved_abstraction"] = {"section": "abs.observable", "quote": "Read through the conduct"}
        _p, d, _ = self.run_answer(answer([cond("c1", r=minor), conduct()]))
        self.assertEqual(len(d["approved_minor"]), 1)
        minor["approved_abstraction"]["quote"] = "read Through the conduct"
        _p, d, _ = self.run_answer(answer([cond("c1", r=minor), conduct()]))
        self.assertEqual((d["approved_minor"], [w["kind"] for w in d["warnings"]]), ([], ["approval_not_credited"]))
        for p, where in ((dict(EXPLICIT, quote="Each time the signal is red"), "findings"),
                         (dict(APPROVED, quote="Governs every lane it faces"), "findings"),
                         (dict(EXPLICIT, quote="each Time the signal is red"), ("note", "premise_quote")),
                         (dict(APPROVED, quote="governs Every lane it faces"), ("note", "premise_approval"))):
            d = K.derive(major(bd(words_premises=[p])), CTX2)
            got = ("note", d["notes"][0]["why"]) if d["notes"] else "findings" if d["findings"] else None
            self.assertEqual(got, where, p)

    def test_an_exact_match_keeps_its_occurrences(self):
        text = "An officer may stop traffic. A driver yields to an officer."
        self.assertEqual((K.count(text, "An officer"), K.count(text, "an officer"), K.count(text, "AN officer")), (1, 1, 0))
        self.assertEqual(K.span({"sources": {"s": text}}, "s", "an officer"), ["s", 48, 58])
        folded_only = "an officer waves. Then an officer signals."
        self.assertEqual(K.count(folded_only, "An officer"), 2)
        self.assertEqual(K.span({"sources": {"s": folded_only}}, "s", "An officer", 2), ["s", 23, 33])
        self.assertEqual(K.count("ßtraße", "SStraße"), 0)

    def test_r3_occurrences_unchanged(self):
        """On every recorded answer, each quote that matched exactly keeps its count; only quotes that had no exact
        match gain one."""
        def exact(h, n):
            h, n = K.norm(h), K.norm(n)
            return len(K._find_all(h, n)) if n else 0
        gained = []
        for kind in ("occurrence", "declaration"):
            for cid, case in R3_CASES[kind].items():
                raw, ctx = r3(cid, case["law"])
                if case["law"] in R3_CASES["declarations"]:
                    ctx = with_declarations(ctx, case["law"])
                a, src = json.loads(raw), ctx["sources"]
                qs = []
                for ob in a["obligations"]:
                    qs.append((ob["quote_source"], ob["quote"]))
                    for c in ob["conditions"]:
                        qs.append((c["quote_source"], c["quote"]))
                        qs += [(t["grounding_source"], t["grounding"]) for t in c.get("terms", []) if t["status"] == "grounded"]
                        qs += [(c["quote_source"], q) for q in ((c.get("occasion") or {}).get("event_quote"),
                                                                (c.get("occasion") or {}).get("quote"),
                                                                (c.get("order") or {}).get("anchor_quote")) if q]
                qs += [(e["law_context"]["quote_source"], e["law_context"]["quote"])
                       for e in a["rule_extra_conditions"] if e.get("law_context")]
                for s_, q in qs:
                    if s_ in src:
                        before, now = exact(src[s_], q), K.count(src[s_], q)
                        if before:
                            self.assertEqual(now, before, (cid, q))
                        elif now:
                            gained.append((cid, s_, now))
        self.assertEqual(gained, [("S_NRS_484B_587_2a_p2", "ru.emergency_vehicle", 1)])


class BoundedConditional(RevisionTwo):
    """Under bounded, a conditional row is bounded only where the scope of the unfinished review is known: an
    assessment through its obligation, an added condition through its law context's words or a kept rated_as."""

    def disp(self, a):
        return self.run2(a, policy="bounded")[1]

    def test_assessment_rows_are_bound_through_their_obligation(self):
        cnd = bd(words_premises=[OPEN])
        for a in (major(cnd), answer([cond("c1"), conduct(order_rating=time_rating("major_deviation", scenario=cnd))]),
                  answer(comb=rating("major_deviation", loc=L("obl"), scenario=cnd))):
            self.assertEqual(self.disp(a), "spec_conditional")

    def test_an_added_condition_bound_by_rated_as_or_law_context(self):
        cnd = bd(words_premises=[OPEN])
        dev = rating("major_deviation", loc=L("bind[0]"), scenario=bd(words_premises=[OPEN]))
        a = answer([cond("c1", r=dev), conduct()], extras=[extra(scenario=cnd, rated_as={"obligation": "o1",
                                                                                         "condition": "c1"})])
        d, disp = self.run2(a, policy="bounded")
        self.assertEqual((disp, [h["bound_to"] for h in d["holes"]]),
                         ("spec_conditional", [{"obligation": "o1", "condition": "c1"}] * 2))
        lc = answer(extras=[extra(scenario=cnd, lc={"quote": "unless an officer directs otherwise", "quote_source": "T-1"})])
        self.assertEqual(self.disp(lc), "spec_conditional")

    def test_an_unbound_added_condition_is_incomplete(self):
        cnd = bd(words_premises=[OPEN])
        self.assertEqual(self.disp(answer(extras=[extra(scenario=cnd)])), "spec_incomplete")
        dropped = answer(extras=[extra(scenario=cnd, rated_as={"obligation": "o1", "condition": "c1"})])  # c1 matches
        d, disp = self.run2(dropped, policy="bounded")
        self.assertEqual(([w["kind"] for w in d["warnings"]], d["holes"][0]["bound_to"], disp),
                         (["rated_as_dropped"], None, "spec_incomplete"))


# ---------------------------------------------------------------------------------------------
# Part marks: a quote lies wholly in one part of its source and takes in no display mark
# ---------------------------------------------------------------------------------------------
ITEM_MARK, SUPP_MARK = "[item: NRS 100X.200(1)(a)]", "[supplementary: NRS 100X.200(4)]"
#: CTX2's law written as the corpus writes a line that joins two posted parts: the item with its lead-in, then a
#: supplementary part. "A driver shall stop before entering the crosswalk" occurs once in each part.
MARKED = (f"{ITEM_MARK} 1. A driver shall stop before entering the crosswalk each time the signal is red; and "
          f"{SUPP_MARK} 4. A driver shall stop before entering the crosswalk unless an officer directs otherwise.")
CTX_M = dict(copy.deepcopy(CTX2), sources=dict(CTX2["sources"], **{"T-1": MARKED}))
#: Quotes that are no words of one part: across the boundary of the two parts, partly over a mark (its head, its tail,
#: and the words beside it), and a mark itself.
ACROSS = "the signal is red; and [supplementary: NRS 100X.200(4)] 4. A driver"
OVER = ("[supplementary: NRS 100X.200(4)] 4. A driver", "NRS 100X.200(4)] 4. A driver", "and [supplementary:",
        "[item: NRS 100X.200(1)(a)] 1. A driver", "item: NRS")
MARKS = (ITEM_MARK, SUPP_MARK)


class PartMarks(RevisionTwo):
    """A quote is located only at a match that lies wholly in one part of its source (`corpus.in_one_part`): one that
    crosses parts or takes in a mark, wholly or partly, is located nowhere, under the rule for a quote not found;
    occurrences keep the whole text's numbering; a text without marks is one part, its quotes located as before."""

    def test_count_and_span(self):
        for q in (ACROSS,) + OVER + MARKS:
            self.assertGreater(len(K._find_all(K.norm(MARKED), K.norm(q))), 0, q)   # the characters are there
            self.assertEqual((K.count(MARKED, q), K.span(CTX_M, "T-1", q)), (0, None), q)
            self.assertTrue(K.unparted(MARKED, q), q)
        self.assertEqual(K.count(MARKED, "each time the signal is red; and"), 1)
        self.assertFalse(K.unparted(MARKED, "a cyclist"))
        self.assertFalse(K.unparted(MARKED, "the signal is red"))

    def test_a_quote_across_parts_or_over_a_mark_invalidates_the_answer(self):
        for q in (ACROSS,) + OVER + MARKS:
            cases = {
                "obligation": answer(),
                "condition": answer([cond("c1", quote=q), conduct()]),
                "law context": answer(extras=[extra(lc={"quote": q, "quote_source": "T-1", "occurrence": 1})]),
                "occasion": answer([cond("c1"), conduct(occasion={"event_quote": q, "each": "each", "quote": "each time"})]),
                "order": answer([cond("c1"), conduct(order={"relation": "before", "anchor_quote": q})]),
            }
            cases["obligation"]["obligations"][0]["quote"] = q
            for name, a in cases.items():
                got, problems = K.check_answer(json.dumps(a), "completed", CTX_M)
                self.assertIsNone(got, (name, q))
                self.assertEqual([p for p in problems if "not within one part of 'T-1'" in p] != [], True, (name, q, problems))

    def test_an_in_part_quote_passes(self):
        a = answer([cond("c1", quote="A driver", occurrence=1),
                    conduct(occasion={"event_quote": "entering the crosswalk", "each": "each", "quote": "each time"},
                            order={"relation": "before", "anchor_quote": "unless an officer directs otherwise"})],
                   extras=[extra(lc={"quote": "an officer directs otherwise", "quote_source": "T-1"})])
        got, problems = K.check_answer(json.dumps(a), "completed", CTX_M)
        self.assertEqual((problems, got is not None), ([], True))
        self.assertEqual(K.disposition(problems, K.derive(got, CTX_M), "strict"), "spec_finding")

    def test_a_repeated_quote_keeps_the_whole_texts_occurrences(self):
        q = "A driver shall stop before entering the crosswalk"
        n = K.norm(MARKED)
        self.assertEqual(K.count(MARKED, q), 2)
        first, second = K.span(CTX_M, "T-1", q, 1), K.span(CTX_M, "T-1", q, 2)
        self.assertEqual((first[1], second[1]), (n.index(q), n.rindex(q)))     # whole-text offsets, in order
        self.assertGreater(second[1], n.index(SUPP_MARK))
        self.assertIsNone(K.span(CTX_M, "T-1", q, 3))
        for occ, ok in ((1, True), (2, True), (3, False), (None, False)):
            a = answer([cond("c1", quote=q, occurrence=occ), conduct()])
            self.assertEqual(K.answer_problems(a, CTX_M) == [], ok, occ)

    def test_an_explicit_premise_across_parts_is_a_note(self):
        for q in (ACROSS, OVER[0], SUPP_MARK):
            d = self.run2(major(bd(words_premises=[dict(EXPLICIT, quote=q, occurrence=1)])), CTX_M)[0]
            self.assertEqual(self.placed(d), ("note", "premise_quote"), q)
        d = self.run2(major(bd(words_premises=[dict(EXPLICIT, quote="unless an officer directs otherwise")])), CTX_M)[0]
        self.assertEqual(self.placed(d), "findings")

    def test_a_grounding_over_a_mark_invalidates_the_answer(self):
        ctx = dict(copy.deepcopy(CTX_M), sources=dict(CTX_M["sources"], **{
            "def:driver": "[item: NRS 100X.080(1)] 1. “Driver” means every person who drives a vehicle."}))
        ok = answer([cond("c1", terms=[dict(TERM, grounding="every person who drives")]), conduct()])
        bad = answer([cond("c1", terms=[dict(TERM, grounding="NRS 100X.080(1)] 1. “Driver” means")]), conduct()])
        self.assertEqual(K.answer_problems(ok, ctx), [])
        self.assertEqual(K.answer_problems(bad, ctx),
                         ["obligations[0].conditions[0].terms[0].grounding: quote not within one part of 'def:driver': "
                          "it crosses a part boundary or takes in a display mark"])

    def test_only_the_two_marks_part_a_text(self):
        text = "A driver shall stop [(3) appended below] at the line [T-2]; and [note: x] then go."
        for q in ("stop [(3) appended below] at the line [T-2]; and [note: x] then", "[note: x]"):
            self.assertEqual(K.count(text, q), 1, q)

    def test_an_unmarked_text_as_before(self):
        """CTX's law has no mark: every check of this module's other tests runs on it, and its counts and spans are
        those of a plain search."""
        law = CTX["sources"]["T-1"]
        for q in ("A driver", "A driver shall stop before entering the crosswalk", "the crosswalk", "a driver",
                  "red.\nA driver"):
            self.assertEqual(K._starts(law, q), K._find_all(K.norm(law), K.norm(q)) or
                             sorted({i for f in K._first_folded(K.norm(q)) for i in K._find_all(K.norm(law), f)}), q)
            self.assertFalse(K.unparted(law, q))
        self.assertEqual(K.count(law, "A driver shall stop before entering the crosswalk"), 2)
        p, _d, disp = Base.run_answer(self, answer())
        self.assertEqual((p, disp), ([], "spec_clear"))


# ---------------------------------------------------------------------------------------------
# Routing of revision three, on fixed synthetic answers: one test per branch
# ---------------------------------------------------------------------------------------------
ROUTING = Path(__file__).resolve().parent / "fixtures" / "s" / "routing"
#: What each fixed answer tests, and its provenance: every answer and the context were written for the test; none is
#: a model's answer.
ROUTING_CASES = json.loads((ROUTING / "cases.json").read_text(encoding="utf-8"))


class RoutingFixtures(unittest.TestCase):
    """Each routing branch of a behaviour difference on a fixed synthetic answer, judged as received under both
    coverage policies: a formal finding; a load-bearing open premise; an open premise contradicting its own difference,
    alone and beside a finding; an open premise's quote that fails; parameter_value and corpus; data_conditions."""

    CTX = json.loads((ROUTING / "context.json").read_text(encoding="utf-8"))
    NONE = {"findings": 0, "reading_dependent": 0, "notes": 0, "parameter_disputes": 0, "corpus_questions": 0}

    def judge(self, name):
        """(problems, derived or None, {policy: disposition}) of the fixed answer `name`."""
        raw = (ROUTING / f"synthetic_{name}.answer.json").read_text(encoding="utf-8")
        got, problems = K.check_answer(raw, "completed", self.CTX)
        d = K.derive(got, self.CTX) if got is not None else None
        return problems, d, {p: K.disposition(problems, d, p) for p in K.POLICIES}

    def lists(self, d):
        return {k: len(d[k]) for k in self.NONE}

    def test_every_fixture_is_synthetic_and_listed(self):
        self.assertTrue(ROUTING_CASES["provenance"].startswith("synthetic"))
        self.assertEqual(sorted(ROUTING_CASES["answers"]), sorted(f.name for f in ROUTING.glob("synthetic_*.answer.json")))

    def test_formal_finding(self):
        p, d, disp = self.judge("formal_finding")
        self.assertEqual((p, self.lists(d), d["holes"], disp),
                         ([], dict(self.NONE, findings=1), [], {"strict": "spec_finding", "bounded": "spec_finding"}))
        self.assertNotIn("both", d["findings"][0])

    def test_load_bearing_open_premise(self):
        p, d, disp = self.judge("reading_dependent")
        self.assertEqual((p, self.lists(d), disp),
                         ([], dict(self.NONE, reading_dependent=1), {"strict": "spec_incomplete", "bounded": "spec_conditional"}))
        row, (hole,) = d["reading_dependent"][0], d["holes"]
        self.assertEqual((hole["kind"], hole["key"], hole["bound_to"], hole["reason"]),
                         ("conditional_difference", row["key"], {"obligation": "o1", "condition": "c1"},
                          "the difference the words and the rules give rests on an open reading premise"))
        self.assertEqual([x.get("entry") for x in row["behaviour_difference"]["words_premises"]], [None, "OR-0002"])
        self.assertNotIn("both", row)

    def test_open_premise_contradicting_its_difference(self):
        p, d, disp = self.judge("open_premise_inconsistent")
        self.assertEqual((p, self.lists(d), [n["why"] for n in d["notes"]], disp),
                         ([], dict(self.NONE, notes=1), ["open_premise_inconsistent"],
                          {"strict": "spec_incomplete", "bounded": "spec_incomplete"}))
        note, (hole,) = d["notes"][0], d["holes"]
        self.assertEqual((hole["kind"], hole["key"], hole["bound_to"], hole["at"]),
                         ("open_premise_inconsistent", note["key"], {"obligation": "o1", "condition": "c1"}, note["at"]))
        self.assertIn("whether the crosswalk is the near or the far one", hole["reason"])

    def test_open_premise_contradicting_its_difference_beside_a_finding(self):
        p, d, disp = self.judge("open_premise_inconsistent_with_finding")
        self.assertEqual((p, self.lists(d), [h["kind"] for h in d["holes"]], disp),
                         ([], dict(self.NONE, findings=1, notes=1), ["open_premise_inconsistent"],
                          {"strict": "spec_finding", "bounded": "spec_finding"}))
        self.assertEqual((d["findings"][0]["condition"], d["notes"][0]["condition"]), ("c2", "c1"))

    def mutated(self, name, change):
        """(problems, derived, {policy: disposition}) of the fixed answer `name` after `change(answer)` in memory: a
        synthetic combination written for the test, no recorded answer changed."""
        raw = json.loads((ROUTING / f"synthetic_{name}.answer.json").read_text(encoding="utf-8"))
        change(raw)
        got, problems = K.check_answer(json.dumps(raw), "completed", self.CTX)
        d = K.derive(got, self.CTX) if got is not None else None
        return problems, d, {p: K.disposition(problems, d, p) for p in K.POLICIES}

    #: Each other condition of a valid behaviour difference that may fail before the contradiction is tested, as a
    #: change to the contradicted difference of c1 and the note's `why` it gives.
    EARLIER_FAILURES = {
        "verdicts_equal": lambda bd: bd.update(rule_verdict=bd["words_verdict"]),
        "rule_basis_not_indexed": lambda bd: bd.update(rule_basis=[{"rule": "N1", "path": "nowhere"}]),
        "parameter_not_shown": lambda bd: bd.update(parameters=[{"name": "no_such", "value": "1 m"}]),
        "parameter_value_mismatch": lambda bd: bd.update(parameters=[{"name": "stop_speed", "value": "9 m/s"}]),
        "reading_not_approved": lambda bd: bd.update(readings=["abs.unknown"]),
        "premise_quote": lambda bd: bd["words_premises"][0].update(quote="words not in the law"),
        "premise_approval": lambda bd: bd["words_premises"].append(
            {"basis": "approved", "premise": "p", "entry": "abs.unknown", "quote": "q"}),
    }

    def test_open_premise_contradiction_survives_every_earlier_failure(self):
        """The contradiction's hole is decided apart from the note's first failed condition: no other defect of the
        row hides it, under either policy."""
        for why, change in self.EARLIER_FAILURES.items():
            p, d, disp = self.mutated("open_premise_inconsistent",
                                      lambda a: change(a["obligations"][0]["conditions"][0]["behaviour_difference"]))
            note = d["notes"][0]
            self.assertEqual((p, self.lists(d), note["why"], note.get("open_premise_inconsistent"),
                              [(h["kind"], h["key"]) for h in d["holes"]], disp),
                             ([], dict(self.NONE, notes=1), why, True, [("open_premise_inconsistent", note["key"])],
                              {"strict": "spec_incomplete", "bounded": "spec_incomplete"}), why)

    def test_open_premise_contradiction_with_an_invalid_quote_beside_a_finding(self):
        def change(a):
            c1 = next(c for c in a["obligations"][0]["conditions"] if c["id"] == "c1")
            c1["behaviour_difference"]["words_premises"][0].update(quote="words not in the law")
        p, d, disp = self.mutated("open_premise_inconsistent_with_finding", change)
        self.assertEqual((p, self.lists(d), [n["why"] for n in d["notes"]], [h["kind"] for h in d["holes"]], disp),
                         ([], dict(self.NONE, findings=1, notes=1), ["premise_quote"], ["open_premise_inconsistent"],
                          {"strict": "spec_finding", "bounded": "spec_finding"}))
        self.assertEqual((d["findings"][0]["condition"], d["notes"][0]["condition"]), ("c2", "c1"))

    def test_a_consistent_open_premise_with_an_invalid_quote_adds_no_hole(self):
        p, d, disp = self.mutated("reading_dependent", lambda a: a["obligations"][0]["conditions"][0][
            "behaviour_difference"]["words_premises"][-1].update(quote="words not in the law"))
        self.assertEqual(([n["why"] for n in d["notes"]], d["notes"][0].get("open_premise_inconsistent"), d["holes"], disp),
                         (["premise_quote"], None, [], {"strict": "spec_clear", "bounded": "spec_clear"}))

    def test_open_premise_quote_fails(self):
        for name in ("premise_quote_not_found", "premise_quote_recurring_without_occurrence",
                     "premise_quote_occurrence_too_large", "premise_quote_declaration_source", "premise_quote_atom_source"):
            p, d, disp = self.judge(name)
            self.assertEqual((p, self.lists(d), [n["why"] for n in d["notes"]], d["holes"], disp),
                             ([], dict(self.NONE, notes=1), ["premise_quote"], [], {"strict": "spec_clear", "bounded": "spec_clear"}),
                             name)

    def test_parameter_value_and_corpus_routes_unchanged(self):
        for name, where in (("parameter_value", "parameter_disputes"), ("corpus", "corpus_questions")):
            p, d, disp = self.judge(name)
            self.assertEqual((p, self.lists(d), d["holes"], disp),
                             ([], dict(self.NONE, **{where: 1}), [], {"strict": "spec_clear", "bounded": "spec_clear"}), name)

    def test_data_conditions_are_invalid_against_the_schema(self):
        p, d, disp = self.judge("data_conditions")
        self.assertIsNone(d)
        self.assertEqual(disp, {"strict": "spec_failed", "bounded": "spec_failed"})
        self.assertIn("obligations/0/conditions/0/behaviour_difference: Additional properties are not allowed "
                      "('data_conditions' was unexpected)", p)
        self.assertNotIn("data_condition", K.schema()["$defs"])
