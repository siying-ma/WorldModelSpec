"""Answer checks, derivation and disposition of the rule reviewer S: every check (source kinds included) and every
row of the derivation table, each with a valid and a failing instance; each validity condition of a behaviour
difference; what invalidates a whole answer and what is handled where it occurs; alias resolution and the
normalisation of quotes; the stable keys of findings and holes; presentation clusters; candidate findings; the bounded
policy; the coverage of earlier findings by a new answer; the status and size checks of a received answer; the
reviewer's judge. Every instance validates against the installed output schema, and every context is built by hand.

A deviation rated here gives by default a valid behaviour difference concerning the rules (`BD`), so it is a finding
unless a test says otherwise; other modules' tests build on these helpers."""
import copy
import json
import unittest

from jsonschema import Draft202012Validator

from harness.phases import s_checks as K
from harness.phases.s_render import entry_id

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
#: A valid behaviour difference concerning the rules: the verdicts differ, its basis is indexed, it names no parameter
#: and no reading.
BD = {"situation": "the driver enters the crosswalk on red without stopping", "words_verdict": "breaks",
      "rule_verdict": "complies", "rule_basis": [L("obl")], "parameters": [], "readings": [], "concerns": "rule"}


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
        return p, d, K.disposition(p, d)

    def kinds(self, d):
        return sorted(f["kind"] for f in d["findings"])


class Checks(Base):
    def test_valid_clear(self):
        p, d, disp = self.run_answer(answer())
        self.assertEqual((p, d["findings"], d["holes"], disp), ([], [], [], "s_clear"))

    def test_duplicate_ids(self):
        p, _d, disp = self.run_answer(answer([cond("c1"), conduct("c1")]), 1)
        self.assertIn("repeats", p[0])
        self.assertEqual(disp, "s_failed")
        p, _d, _ = self.run_answer(answer([cond("o1"), conduct()]), 1)
        self.assertIn("'o1' repeats obligations[0]", p[0])

    def test_quote_not_found_and_unknown_source(self):
        self.run_answer(answer([cond("c1", quote="A cyclist"), conduct()]), 1)
        p, _d, disp = self.run_answer(answer([cond("c1", quote_source="T-9"), conduct()]), 1)
        self.assertIn("not shown", p[0])
        self.assertEqual(disp, "s_failed")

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
        self.assertEqual(disp, "s_failed")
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
        self.assertEqual(disp, "s_clear")
        self.assertEqual(answer()["obligations"][0]["conditions"][1]["terms"][0]["grounding_source"], "atom:ev.stopped")
        in_law = dict(TERM, grounding="A driver", grounding_source="T-1")
        in_conv = dict(TERM, grounding="Lane markings", grounding_source="conv.other")
        for t, kind in ((in_law, "law"), (in_conv, "convention")):
            _p, d, disp = self.run_answer(answer([cond("c1", terms=[t]), conduct()]))
            h = d["holes"]
            self.assertEqual((d["findings"], len(h), h[0]["kind"], h[0]["term"], h[0]["condition"], h[0]["location"], disp),
                             ([], 1, "ungrounded", "driver", "c1", L("bind[0]"), "s_incomplete"))
            self.assertIn(f"grounded in {t['grounding_source']!r}, a source of kind {kind!r}", h[0]["reason"])
            _p, d, disp = self.run_answer(answer([cond("c1", r=rating("major_deviation", loc=L("bind[0]")), terms=[t]),
                                                  conduct()]))
            self.assertEqual((self.kinds(d), [x["kind"] for x in d["holes"]], disp), (["deviation"], ["ungrounded"], "s_finding"))
        p, _d, disp = self.run_answer(answer([cond("c1", terms=[dict(in_law, grounding="A cyclist")]), conduct()]), 1)
        self.assertEqual((p, disp), (["obligations[0].conditions[0].terms[0].grounding: quote not found in 'T-1'"], "s_failed"))
        self.run_answer(answer([cond("c1", terms=[dict(in_law, grounding_source="T-9")]), conduct()]), 1)
        from_atom = cond("c1", quote="is stationary", quote_source="atom:ev.stopped")
        p, _d, disp = self.run_answer(answer([from_atom, conduct()]), 1)
        self.assertEqual((p, disp), (["obligations[0].conditions[0].quote: source 'atom:ev.stopped' is of kind 'atom', "
                                      "not law or definition"], "s_failed"))
        ob = answer()
        ob["obligations"][0].update(quote="Lane markings are read", quote_source="conv.other")
        p, _d, disp = self.run_answer(ob, 1)
        self.assertEqual((p, disp), (["obligations[0].quote: source 'conv.other' is of kind 'convention', not law or "
                                      "definition"], "s_failed"))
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
        self.assertEqual(K.disposition(K.answer_problems(answer(), bare), K.derive(answer(), bare)), "s_failed")
        unkinded = dict(CTX, kinds={k: v for k, v in CTX["kinds"].items() if k != "T-1"})
        p = K.answer_problems(answer(), unkinded)
        self.assertEqual((len(p), all("'T-1' is of kind None" in x for x in p)), (3, True))
        unkinded = dict(CTX, kinds={k: v for k, v in CTX["kinds"].items() if k != "def:driver"})
        self.assertEqual(K.answer_problems(answer(), unkinded), [])
        self.assertEqual(K.disposition([], K.derive(answer(), unkinded)), "s_incomplete")

    def test_locations(self):
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[1]"))), conduct()]), 1)
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]", "N9"))), conduct()]), 1)
        self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]"), related_locations=[L("obl", "N2")])), conduct()]))
        _p, d, disp = self.run_answer(answer([cond("c1", r=rating(loc=L("bind[0]"), related_locations=[L("obl.x")])),
                                              conduct()]))                         # a related location is dropped
        self.assertEqual(([w["kind"] for w in d["warnings"]], disp), (["related_location_dropped"], "s_clear"))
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
        self.assertEqual(disp, "s_failed")


class Table(Base):
    def one(self, c=None, **kw):
        c = c or conduct()
        return self.run_answer(answer([cond("c1"), c] if c["kind"] == "required_conduct" else [c, conduct()], **kw))

    def test_minor_supported(self):
        _p, d, disp = self.one(cond("c1", r=rating("minor_deviation", loc=L("bind[0]"))))
        self.assertEqual((d["findings"], disp), ([], "s_clear"))
        self.assertEqual(d["approved_minor"][0]["approved"], "abs.observable")
        for sec in ("abs.scope", "[abs.scope]"):                                 # the id exactly, or as its heading shows it
            aa = {"section": sec, "quote": "the device state the trace shows"}
            _p, d, disp = self.one(cond("c1", r=rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa)))
            self.assertEqual((disp, d["approved_minor"][0]["approved"]), ("s_clear", "abs.scope"))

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
            self.assertEqual((self.kinds(d), disp, d["approved_minor"]), ([], "s_clear", []), aa)
            self.assertEqual([(n["kind"], n["rating"], n["distinction_changed"], n["why"]) for n in d["notes"]],
                             [("deviation", "minor_deviation", "none", "no_behaviour_difference")], aa)
            self.assertEqual([w["kind"] for w in d["warnings"]], ["approval_not_credited"], aa)
            r = rating("minor_deviation", loc=L("bind[0]"), approved_abstraction=aa, distinction_changed="road_users",
                       behaviour_difference=bd())
            _p, d, disp = self.one(cond("c1", r=r))
            self.assertEqual((self.kinds(d), disp, d["findings"][0]["rating"]), (["deviation"], "s_finding", "minor_deviation"))

    def test_major(self):
        _p, d, _ = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]"))))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["quote_source"], f["obligation"], f["condition"],
                          f["distinction_changed"], f["reading_dependent"]),
                         ("deviation", L("bind[0]"), "A driver", "T-1", "o1", "c1", "action", False))
        _p, d, disp = self.one(cond("c1", r=rating("major_deviation", loc="missing")))
        self.assertEqual((self.kinds(d), disp), (["missing_condition"], "s_finding"))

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
                             ([], [(kind, "distinction_none")], "s_clear"))

    def test_combination(self):
        _p, d, disp = self.run_answer(answer(comb=rating("major_deviation", loc=L("obl"),
                                                         related_locations=[L("obl", "N2")])))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["condition"], f["law_quote"], f["related_locations"], disp),
                         ("combination", None, "A driver shall stop before entering the crosswalk", [L("obl", "N2")],
                          "s_finding"))
        _p, d, disp = self.run_answer(answer(comb=rating("cannot_rate", loc=L("obl"))))
        self.assertEqual((d["findings"], d["holes"][0]["item"], disp), ([], "combination", "s_incomplete"))

    def test_cannot_rate_hole(self):
        _p, d, disp = self.one(cond("c1", r=rating("cannot_rate", loc="missing")))
        self.assertEqual((d["findings"], len(d["holes"]), d["holes"][0]["kind"], disp),
                         ([], 1, "cannot_rate", "s_incomplete"))

    def test_occasion_major_missing(self):
        _p, d, disp = self.one(conduct(occasion_rating=time_rating("major_deviation", loc="missing")))
        f = d["findings"][0]
        self.assertEqual((self.kinds(d), f["location"], f["distinction_changed"], f["law_quote"], disp),
                         (["occasion"], "missing", "time_or_order", "entering the crosswalk", "s_finding"))
        _p, d, _ = self.one(conduct(occasion={"event_quote": "", "each": "open", "quote": ""},
                                    occasion_rating=time_rating("major_deviation", loc="missing")))
        self.assertEqual(d["findings"][0]["law_quote"], "shall stop")

    def test_order_major(self):
        _p, d, disp = self.one(conduct(order_rating=time_rating("major_deviation", loc=L("obl.implies[1].within.length"))))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["condition"], disp),
                         ("order", L("obl.implies[1].within.length"), "entering the crosswalk", "c2", "s_finding"))

    def test_time_minor_and_cannot_rate(self):
        _p, d, disp = self.one(conduct(order_rating=time_rating("minor_deviation")))
        self.assertEqual((disp, d["approved_minor"][0]["item"]), ("s_clear", "order"))
        aa = {"section": "conv.other", "quote": "Lane markings"}
        _p, d, _ = self.one(conduct(occasion_rating=time_rating("minor_deviation", approved_abstraction=aa)))
        self.assertEqual((self.kinds(d), [(n["kind"], n["distinction_changed"], n["why"]) for n in d["notes"]]),
                         ([], [("occasion", "time_or_order", "no_behaviour_difference")]))
        _p, d, _ = self.one(conduct(occasion_rating=time_rating("minor_deviation", approved_abstraction=aa,
                                                                behaviour_difference=bd())))
        self.assertEqual((self.kinds(d), d["findings"][0]["distinction_changed"]), (["occasion"], "time_or_order"))
        _p, d, disp = self.one(conduct(order_rating=time_rating("cannot_rate")))
        self.assertEqual((d["holes"][0]["item"], disp), ("order", "s_incomplete"))

    def test_main_missing_suppresses_sub_items(self):
        c = conduct(r=rating("major_deviation", loc="missing"),
                    occasion_rating=time_rating("major_deviation", loc="missing"), order_rating=time_rating("cannot_rate"))
        _p, d, disp = self.one(c)
        self.assertEqual((self.kinds(d), d["holes"], disp), (["missing_condition"], [], "s_finding"))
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
                             ([], [st], "driver", "s_incomplete"))
        t = dict(TERM, status="gap", grounding="", grounding_source="")
        _p, d, disp = self.one(cond("c1", r=rating("major_deviation", loc=L("bind[0]")), terms=[t]))
        self.assertEqual((self.kinds(d), len(d["holes"]), disp), (["deviation"], 1, "s_finding"))

    def test_added_condition(self):
        _p, d, disp = self.run_answer(answer(extras=[extra("place")]))
        f = d["findings"][0]
        self.assertEqual((f["kind"], f["location"], f["law_quote"], f["quote_source"], f["distinction_changed"], disp),
                         ("added_condition", L("app"), None, None, "place", "s_finding"))
        _p, d, _ = self.run_answer(answer(extras=[extra("road_users", {"quote": "an officer directs", "quote_source": "T-1"})]))
        self.assertEqual((d["findings"][0]["law_quote"], d["findings"][0]["quote_source"]), ("an officer directs", "T-1"))
        _p, d, disp = self.run_answer(answer(extras=[extra("none")]))
        self.assertEqual((d["findings"], [(n["kind"], n["why"]) for n in d["notes"]], disp),
                         ([], [("added_condition", "distinction_none")], "s_clear"))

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
        self.assertEqual((d["findings"], disp), ([], "s_clear"))

    def test_disposition(self):
        empty = {"findings": [], "holes": [], "minor_under_abstraction": [], "extra_none": []}
        self.assertEqual(K.disposition([], empty), "s_clear")
        self.assertEqual(K.disposition(["x"], dict(empty, findings=[{}])), "s_failed")
        self.assertEqual(K.disposition([], None), "s_failed")
        self.assertEqual(K.disposition([], dict(empty, holes=[{}], findings=[{}])), "s_finding")
        self.assertEqual(K.disposition([], dict(empty, holes=[{}])), "s_incomplete")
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
        self.assertEqual((K.disposition([], d), d["approved_minor"][0]["approved"], [n["why"] for n in d["notes"]]),
                         ("s_clear", entry, ["no_behaviour_difference"]))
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
            self.assertEqual(([h["kind"] for h in d["holes"]], d["findings"], K.disposition([], d)),
                             (["ungrounded"], [], "s_incomplete"), src)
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
            self.assertEqual(([f["kind"] for f in d["findings"]], [n["why"] for n in d["notes"]], K.disposition([], d)),
                             ([], ["no_behaviour_difference", "no_behaviour_difference"], "s_clear"), sec)
            self.assertEqual([w["kind"] for w in d["warnings"]], ["approval_not_credited"], sec)
        for sec in (S92, f"[{S92}]"):
            minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": sec, "quote": q}
            self.assertEqual(K.disposition([], K.derive(minor, ctx)), "s_clear", sec)
        q81 = words(ctx["approved"][S81], 0, 8)
        sign, number = S81[0], S81[1:]                                         # the id is the section sign and its number
        for sec in (number, f"{S81} Operationalization", f"{sign} {number}", f" {S81}", f"{S81} ", f"[{S81}] Operationalization",
                    f"({S81})"):
            minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": sec, "quote": q81}
            d = K.derive(minor, ctx)
            self.assertEqual((d["approved_minor"], [w["kind"] for w in d["warnings"]]), ([], ["approval_not_credited"]), sec)
        minor["obligations"][0]["conditions"][1]["approved_abstraction"] = {"section": f"[{S81}]", "quote": q81}
        self.assertEqual(K.disposition([], K.derive(minor, ctx)), "s_clear")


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
    ungrounded, with one assessment rated, is s_conditional; a gap, an invalid answer or no rated assessment is not."""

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
            self.assertEqual((self.disp(a, "strict"), self.disp(a)), ("s_incomplete", "s_conditional"))

    def test_clear_and_finding_unchanged(self):
        self.assertEqual(self.disp(answer()), "s_clear")
        a = answer([cond("c1", r=rating("cannot_rate", loc=L("bind[0]"))), conduct(r=rating("major_deviation", loc="missing"))])
        self.assertEqual(self.disp(a), "s_finding")

    def test_gap_is_never_bounded(self):
        t = dict(TERM, status="gap", grounding="", grounding_source="")
        self.assertEqual(self.disp(answer([cond("c1", terms=[t]), conduct()])), "s_incomplete")

    def test_nothing_rated_is_not_bounded(self):
        cr = rating("cannot_rate", loc="missing")
        a = answer([cond("c1", r=cr), conduct(r=cr, occasion_rating=time_rating("cannot_rate", loc="missing"),
                                              order_rating=time_rating("cannot_rate", loc="missing"))], comb=cr)
        d = K.derive(a, CTX)
        self.assertEqual((d["assessed"], self.disp(a)), (0, "s_incomplete"))
        a["obligations"][0]["combination"] = rating(loc=L("obl"))
        self.assertEqual((K.derive(a, CTX)["assessed"], self.disp(a)), (1, "s_conditional"))

    def test_unlocated_or_unexplained_hole_is_not_bounded(self):
        hole = {"kind": "cannot_rate", "at": ["T-1", 0, 8], "reason": "why"}
        base = {"findings": [], "holes": [hole], "assessed": 1}
        self.assertEqual(K.disposition([], base, "bounded"), "s_conditional")
        for h in (dict(hole, at=None), dict(hole, reason="  "), dict(hole, reason=None), dict(hole, kind="gap")):
            self.assertEqual(K.disposition([], dict(base, holes=[h]), "bounded"), "s_incomplete", h)

    def test_invalid_is_failed_under_both(self):
        a = answer([cond("c1", quote="A cyclist", r=rating("cannot_rate", loc=L("bind[0]"))), conduct()])
        self.assertEqual((self.disp(a, "strict"), self.disp(a)), ("s_failed", "s_failed"))
        self.assertEqual(K.disposition(["the response status is 'incomplete'"], None, "bounded"), "s_failed")

    def test_names(self):
        self.assertEqual(K.POLICIES, ("strict", "bounded"))
        self.assertEqual(set(K.CERTIFIED), {"s_clear", "s_conditional", "not_applicable_permission"})
        self.assertTrue(set(K.CERTIFIED) < set(K.DISPOSITIONS))
        self.assertEqual(len(K.DISPOSITIONS), 6)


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
        new = answer([cond("c1"), conduct("c2", quote="shall stop before entering the crosswalk")])
        self.assertEqual(self.states(old, new), ["pending", "pending"])
        new_bad = answer([cond("c1"), conduct("c2", quote="shall stop before entering the crosswalk", r=rating("major_deviation"))])
        ch = self.changes(old, new_bad)
        self.assertEqual((len(ch.pending), ch.new, len(ch.held), ch.resolved), (2, (), 1, ()))   # held, neither same nor new

    def test_two_candidates_are_pending_whatever_their_length_or_order(self):
        old = answer([cond("c1"), conduct("c2", quote="shall stop", r=rating("major_deviation"))])
        short, long_ = conduct("c2", quote="shall stop"), conduct("c3", quote="A driver shall stop before entering the crosswalk")
        for conds in ([cond("c1"), short, long_], [cond("c1"), long_, short]):
            new = answer(conds)
            self.run_answer(new)
            got = K.correspond(self.row(old), new, CTX)
            self.assertEqual([m.state for m in got.values()], ["pending"])
            self.assertEqual(sorted(p["condition"] for p in next(iter(got.values())).involved), ["c2", "c3"])
            self.assertFalse(K.covers(self.row(old), new, CTX))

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
            self.assertEqual(K.disposition(p, None, "bounded"), "s_failed")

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
