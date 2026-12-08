"""A model name is an identity in the run's digests, keys and recorded settings, and a route in its
requests. `session.model_identity` strips the `openai:` prefix and maps a name the operator's price
table declares `same_model_as` another to that model; an undeclared name is its own identity. The
hub's `openai:openai/openai/gpt-6.1-sol` and the direct `gpt-6.1-sol` give one record context, one
set of concept review settings, one answer digest, one aggregate admission, one S digest, input key
and allow-list; requests and prices keep the routed name. For an undeclared name every digest is the
one the harness computed before the identity existed (the pre-change formulas are restated here)."""
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

sys.path.insert(0, str(Path(__file__).resolve().parent))

from harness import loop
from harness.agents import openai_runner, session
from harness.checks import aggregates as checks
from harness.phases import aggregate, behaviour_review, review, s_review
from harness.phases import validate as validate_phase
from harness.store import budget, jsonl, paths
from harness.store.state import Options
from test_aggregate_gate import DEF, ONTO, TABLE, AID, FakeRun, Verifier, record
from test_s_send import Base, PROMPT, result

DIRECT, HUB = "gpt-6.1-sol", "openai:openai/openai/gpt-6.1-sol"
SEM = {"core": "c", "ontology": "o"}


def opts(**kw):
    return Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), **kw)


# the formulas of the identity points before the identity existed: the routed name as given
def old_context_base(o, semantic):
    return {"core": semantic["core"], "ontology": semantic["ontology"],
            "review": [getattr(o, k) for k in loop.CONTEXT_REVIEW_SETTINGS]}


def old_review_opts(o):
    return {k: getattr(o, k, None) for k in review.CONCEPT_REVIEW_SETTINGS}


def old_answer_digest(run, prompt, model=None, effort=None):
    return hashlib.sha256(json.dumps({"prompt": prompt, "model": model or run.opts.model, "effort": effort or run.opts.judge_effort},
                                     sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()


def old_s_digest(model):
    name = model.split(":", 1)[1] if model and model.startswith("openai:") else model or None
    served = sorted(set(s_review.SERVED_MODELS) | ({name} if name else set()))
    return hashlib.sha256(json.dumps({"name": s_review.NAME, "model": name, "effort": s_review.EFFORT,
                                      "max_output_tokens": s_review.MAX_OUTPUT_TOKENS, "answer_bytes": s_review.ANSWER_BYTES,
                                      "samples": s_review.SAMPLES, "input_bytes": s_review.INPUT_BYTES, "served_models": served,
                                      "label_role": s_review.LABEL_ROLE,
                                      "files": {rel: s_review._file_sha(rel) for rel in s_review.SOURCES}},
                                     sort_keys=True).encode()).hexdigest()[:32]


def old_input_key(request_sha, reviewer, impl, base):
    return behaviour_review._sha({"request": request_sha, "model": reviewer.model, "effort": reviewer.effort,
                                  "max_output_tokens": reviewer.max_output_tokens, "impl": impl, "core": base.get("core"),
                                  "ontology": base.get("ontology")})[:32]


class Identity(unittest.TestCase):
    def table(self, rows: dict) -> Path:
        f = Path(self.tmp.name) / "prices.json"
        f.write_text(json.dumps({"_note": "n", **rows}))
        return f

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()

    def tearDown(self):
        self.tmp.cleanup()

    def test_the_prefix_is_stripped_and_a_declared_name_is_its_model(self):
        t = self.table({"a": {}, "hub/a": {"same_model_as": "a"}, "hub/b": {"same_model_as": ""}})
        for name, want in (("a", "a"), ("openai:a", "a"), ("hub/a", "a"), ("openai:hub/a", "a"), ("hub/b", "hub/b"),
                           ("other", "other"), ("openai:other", "other"), ("claude-opus-5-5[1m]", "claude-opus-5-5[1m]"),
                           (None, None), ("", "")):
            with self.subTest(name=name):
                self.assertEqual(session.model_identity(name, t), want)
        self.assertEqual(session.same_models("a", t), ["hub/a"])
        self.assertEqual(session.same_models("other", t), [])
        self.assertEqual(session.same_models(None, t), [])

    def test_without_a_table_a_name_is_itself_less_its_prefix(self):
        missing = Path(self.tmp.name) / "none.json"
        self.assertEqual(session.model_identity("openai:openai/openai/gpt-6.1-sol", missing), "openai/openai/gpt-6.1-sol")

    def test_the_operator_table_declares_the_hub_name_the_direct_model(self):
        self.assertEqual(session.model_identity(HUB), DIRECT)
        self.assertEqual(session.model_identity("openai/openai/gpt-6.1-sol"), DIRECT)
        self.assertEqual(session.model_identity(DIRECT), DIRECT)
        self.assertEqual(session.same_models(DIRECT), ["openai/openai/gpt-6.1-sol"])
        self.assertEqual(budget.price_table(), budget.price_table(budget.DEFAULT_PRICES))

    def test_the_declared_row_prices_as_its_model_does(self):
        prices = budget.price_table()
        b = budget.Budget(Path(self.tmp.name) / "usage.jsonl", None, prices)
        for usage in ({"input_tokens": 1000, "output_tokens": 500}, {"input_tokens": 300000, "output_tokens": 10,
                                                                     "input_tokens_details": {"cached_tokens": 1000}}):
            self.assertEqual(b.priced("openai/openai/gpt-6.1-sol", usage), b.priced(DIRECT, usage))
        self.assertEqual(b.body_bound("openai/openai/gpt-6.1-sol", 5000, 64000), b.body_bound(DIRECT, 5000, 64000))
        self.assertEqual(b.bound("openai/openai/gpt-6.1-sol", 5000, 64000), b.bound(DIRECT, 5000, 64000))


class OneModelTwoNames(unittest.TestCase):
    """The direct and the hub name give the same value at every identity point."""

    def test_record_context(self):
        self.assertEqual(loop.context_base(opts(reviewer_model=HUB), SEM), loop.context_base(opts(reviewer_model=DIRECT), SEM))
        self.assertEqual(loop.context_base(opts(reviewer_model=HUB), SEM)["review"][0], DIRECT)

    def test_concept_review_settings(self):
        def settings(m):
            return review.review_settings(SimpleNamespace(opts=opts(reviewer_model=m), iteration=2), review.CONCEPT_REVIEW_PROMPTS,
                                          review.CONCEPT_REVIEW_SETTINGS)
        self.assertEqual(settings(HUB), settings(DIRECT))

    def test_answer_digest(self):
        run = SimpleNamespace(opts=opts(model="claude-x"))
        self.assertEqual(validate_phase.answer_digest(run, "p", HUB, "high"), validate_phase.answer_digest(run, "p", DIRECT, "high"))

    def test_s_digest_input_key_and_allow_list(self):
        self.assertEqual(s_review.digest(HUB), s_review.digest(DIRECT))
        self.assertEqual(s_review.S(HUB).digest(), s_review.S(DIRECT).digest())
        self.assertEqual(s_review.STest(HUB).digest(), s_review.STest(DIRECT).digest())
        self.assertEqual(s_review.served_models(HUB), s_review.served_models(DIRECT))
        self.assertEqual(s_review.served_models(DIRECT), (DIRECT, "openai/openai/gpt-6.1-sol"))
        rendered = SimpleNamespace(request_sha="r")
        self.assertEqual(behaviour_review.s_input_key(rendered, s_review.S(HUB), "i", SEM),
                         behaviour_review.s_input_key(rendered, s_review.S(DIRECT), "i", SEM))

    def test_a_run_fixed_on_one_name_continues_on_the_other(self):
        for fixed, now in ((DIRECT, HUB), (HUB, DIRECT)):
            cfg = behaviour_review.fix_reviewer({"coverage": "bounded"}, "s", model=fixed)
            self.assertIsNone(behaviour_review.reviewer_refusal_of(cfg, model=now))
        cfg = behaviour_review.fix_reviewer({"coverage": "bounded"}, "s", model=DIRECT)
        self.assertIn("another implementation", behaviour_review.reviewer_refusal_of(cfg, model="gpt-5-2025-08-07"))


class Unchanged(unittest.TestCase):
    """An undeclared name gives every digest the harness gave before the identity existed."""
    NAMES = (DIRECT, "gpt-5-2025-08-07", "gpt-x", None)

    def test_record_context(self):
        for m in self.NAMES:
            o = opts(reviewer_model=m, review_effort="high", judge_effort="medium")
            self.assertEqual(loop.context_base(o, SEM), old_context_base(o, SEM), m)
        self.assertEqual(loop.context_base(opts(reviewer_model=DIRECT), SEM)["review"], [DIRECT, "high", "medium"])

    def test_concept_review_settings(self):
        for m in self.NAMES:
            o = opts(model="claude-opus-5-5[1m]", reviewer_model=m)
            got = review.review_settings(SimpleNamespace(opts=o, iteration=2), (), review.CONCEPT_REVIEW_SETTINGS)
            self.assertEqual(got, {"iteration": 2, "prompts": {}, "opts": old_review_opts(o)}, m)

    def test_answer_digest(self):
        run = SimpleNamespace(opts=opts(model="claude-opus-5-5[1m]", judge_effort="medium"))
        for m in self.NAMES:
            for args in (("p", m, "high"), ("p", m), ("p",)):
                self.assertEqual(validate_phase.answer_digest(run, *args), old_answer_digest(run, *args), (m, args))
        run = SimpleNamespace(opts=opts(reviewer_model=DIRECT))         # the value recorded before the identity existed
        self.assertEqual(validate_phase.answer_digest(run, "P", DIRECT, "high"),
                         "86f8a6bb775572fab8d1ca650edfe65442f163d007101003dafea36b69c0d6b7")

    def test_s_digest_and_input_key(self):
        for m in self.NAMES:
            self.assertEqual(s_review.digest(m), old_s_digest(m), m)
            reviewer = s_review.S(m)
            self.assertEqual(behaviour_review.s_input_key(SimpleNamespace(request_sha="r"), reviewer, "i", SEM),
                             old_input_key("r", reviewer, "i", SEM), m)
        self.assertEqual(s_review.served_models("gpt-x"), ("gpt-6.1-sol", "gpt-x"))


class Aggregates(unittest.TestCase):
    """An admission's inputs and its certificate name the model; the verifier's request the route."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.run = FakeRun(Path(self.tmp.name))
        (Path(self.tmp.name) / "definition_resolution.json").write_text(json.dumps(TABLE))
        aggregate.save_selection(self.run, {(DEF["id"], "wagon"): {"definition": DEF["id"], "term": "wagon", "representation": "aggregate",
                                                                  "target": AID, "quote": "x", "reason": "y"}})
        self.saved = validate_phase._session
        self.asked = []

        def verifier(run, out_dir, label, prompt, check=None, model=None, effort=None):
            self.asked.append(model)
            return Verifier({"*": "supported"})(run, out_dir, label, prompt, check, model, effort)
        validate_phase._session = verifier

    def tearDown(self):
        validate_phase._session = self.saved
        self.tmp.cleanup()

    def name(self, m):
        self.run.opts = Options(**{**self.run.opts.__dict__, "reviewer_model": m, "aggregate_verifier_model": m})

    def models(self):
        return aggregate.inputs_of(self.run, {"aggregate_id": AID, "definition": DEF["id"]}, TABLE, {DEF["id"]: DEF}, ONTO, {})["models"]

    def test_the_inputs_are_the_old_ones_for_an_undeclared_name(self):
        for m in (DIRECT, "gpt-x"):
            self.name(m)
            self.assertEqual(self.models(), checks.digest({"planner": "m", "plan_effort": "high", "verifier": m, "review_effort": None}))

    def test_admitted_on_the_direct_name_taken_on_the_hub_name(self):
        self.name(DIRECT)
        direct = self.models()
        aggregate.admit(self.run, [record()], TABLE, [DEF], ONTO, Path(self.tmp.name))
        self.name(HUB)
        self.assertEqual(self.models(), direct)
        notes, stop = aggregate.check_admissions(self.run, {}, [DEF], ONTO, {})
        self.assertEqual((notes, stop), ([], []))                     # unchanged: nothing stale
        self.assertEqual(len(json.loads(self.run.reading_file.read_text())["aggregates"]), 1)

    def test_the_certificate_names_the_model_and_the_request_the_route(self):
        self.name(HUB)
        _entry, cert = aggregate.gate(self.run, record(), {DEF["id"]: DEF["text"]}, ONTO, Path(self.tmp.name), lambda *a: None,
                                      {"definition_digest": "d"})
        self.assertEqual(self.asked, [HUB])                            # the session is launched on the route
        self.assertEqual(cert["model"], DIRECT)
        self.name(DIRECT)
        _entry, direct = aggregate.gate(self.run, record(), {DEF["id"]: DEF["text"]}, ONTO, Path(self.tmp.name), lambda *a: None,
                                        {"definition_digest": "d"})
        self.assertEqual(cert["exchanges"][0]["request_digest"], direct["exchanges"][0]["request_digest"])


class Requests(Base):
    """S's request names the route, is priced under it, and accepts an answer reporting either name."""

    def setUp(self):
        super().setUp()
        (self.d / "prices.json").write_text(json.dumps(budget.price_table()))
        self.opts = Options(**{**self.opts.__dict__, "openai_budget_usd": 50.0})
        budget._BUDGETS.clear()

    def s_send(self, model, call_dir):
        return s_review.S(model).send(SimpleNamespace(opts=self.opts), SimpleNamespace(prompt=PROMPT), call_dir, "/review/s_law:op-1",
                                      stop_fields={"law": "law"})

    def test_each_name_sends_its_route(self):
        for model, route, served in ((HUB, "openai/openai/gpt-6.1-sol", DIRECT), (DIRECT, DIRECT, "openai/openai/gpt-6.1-sol")):
            self.transport((0, result(model=served), False))
            d = self.d / "t" / route.replace("/", "_")
            out = self.s_send(model, d)
            self.assertEqual(out.state, "answered")
            self.assertEqual(json.loads(self.sent[-1])["model"], route)
            intent = json.loads((d / "call.json").read_text())
            self.assertEqual((intent["model"], intent["served_models"]), (route, [DIRECT, "openai/openai/gpt-6.1-sol"]))
            self.assertEqual(jsonl.read_strict(self.d / "t" / "usage.jsonl")[-1]["model"], route)
        body = openai_runner.call_body("p", model=HUB, effort="high", max_output_tokens=10)
        self.assertEqual(body["model"], "openai/openai/gpt-6.1-sol")


if __name__ == "__main__":
    unittest.main()
