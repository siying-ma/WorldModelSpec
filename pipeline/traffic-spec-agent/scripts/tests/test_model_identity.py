"""A model name is an identity in the run's digests, keys and recorded settings, and a route in its
requests. The identity follows the run's lineage (`session.model_identity` under `session.model_aliases`):
- a run that copied nothing records every name as given: at the record context, the concept review
  settings, the answer digest and the aggregate admission inputs and certificate the option string
  with any `openai:` prefix, and in S's digest, allow-list and input key the name the request names.
  Every digest is the one the harness computed before the identity existed (the formulas are restated
  here), the hub's `openai:openai/openai/gpt-6.1-sol` included;
- a copy run maps each of its names to the name its source recorded for the same role, where the two
  are spelled differently and the operator's price table declares them the same model
  (`same_model_as`, either way). A hub-name copy of a direct-name source therefore gives the source's
  digests at every point (as the identity of 2026-12-07 gave them); a hub-name copy of a hub-name
  source has no alias and gives the source's digests too. The source's names are read from the run's
  `copy.json` when entry recorded them, else from the source's saved options.
Requests and prices keep the routed name."""
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

from harness import loop
from harness.agents import openai_runner, session
from harness.checks import aggregates as checks
from harness.phases import aggregate, behaviour_review, review, review_spec
from harness.phases import validate as validate_phase
from harness.store import budget, jsonl, paths
from harness.store.state import Options
from harness.tools import stage as stage_tool
from test_aggregate_gate import DEF, ONTO, TABLE, AID, FakeRun, Verifier, record
from test_spec_send import Base, PROMPT, result

DIRECT, HUB = "gpt-6.1-sol", "openai:openai/openai/gpt-6.1-sol"
PLANNER = "claude-opus-5-5[1m]"
SEM = {"core": "c", "ontology": "o"}


def opts(**kw):
    return Options(**{"run_id": "t", "laws": Path("l"), "ontology": Path("o"), "reading": Path("r"), "model": PLANNER,
                      "judge_effort": "medium", "review_effort": "high", **kw})


# the formulas of the identity points before the identity existed: the name as given
def old_context_base(o, semantic):
    return {"core": semantic["core"], "ontology": semantic["ontology"],
            "review": [getattr(o, k) for k in loop.CONTEXT_REVIEW_SETTINGS]}


def old_review_opts(o):
    return {k: getattr(o, k, None) for k in review.CONCEPT_REVIEW_SETTINGS}


def old_answer_digest(run, prompt, model=None, effort=None):
    return hashlib.sha256(json.dumps({"prompt": prompt, "model": model or run.opts.model, "effort": effort or run.opts.judge_effort},
                                     sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()


def requested(model):
    return model.split(":", 1)[1] if model and model.startswith("openai:") else model or None


def old_s_digest(model):
    name = requested(model)
    served = sorted(set(review_spec.SERVED_MODELS) | ({name} if name else set()))
    return hashlib.sha256(json.dumps({"name": review_spec.NAME, "model": name, "effort": review_spec.EFFORT,
                                      "max_output_tokens": review_spec.MAX_OUTPUT_TOKENS, "answer_bytes": review_spec.ANSWER_BYTES,
                                      "samples": review_spec.SAMPLES, "input_bytes": review_spec.INPUT_BYTES, "served_models": served,
                                      "label_role": review_spec.LABEL_ROLE,
                                      "files": {rel: review_spec._file_sha(rel) for rel in review_spec.SOURCES}},
                                     sort_keys=True).encode()).hexdigest()[:32]


def old_input_key(request_sha, model, impl, base):
    return behaviour_review._sha({"request": request_sha, "model": requested(model), "effort": review_spec.EFFORT,
                                  "max_output_tokens": review_spec.MAX_OUTPUT_TOKENS, "impl": impl, "core": base.get("core"),
                                  "ontology": base.get("ontology")})[:32]


def points(o) -> dict:
    """Every identity point a run's options decide, outside the aggregates (`Aggregates`)."""
    run = SimpleNamespace(opts=o, iteration=2)
    aliases = session.model_aliases(o)
    reviewer = review_spec.Spec(o.reviewer_model, aliases)
    impl = behaviour_review.implementation_digest("spec", model=o.reviewer_model, aliases=aliases)
    return {"context_base": loop.context_base(o, SEM),
            "review_settings": review.review_settings(run, (), review.CONCEPT_REVIEW_SETTINGS)["opts"],
            "answer_reviewer": validate_phase.answer_digest(run, "p", o.reviewer_model, "high"),
            "answer_planner": validate_phase.answer_digest(run, "p"),
            "spec_digest": impl["spec"],
            "spec_input_key": behaviour_review.spec_input_key(SimpleNamespace(request_sha="r"), reviewer, impl["spec"], SEM)}


def old_points(o) -> dict:
    """`points` by the formulas before the identity existed, on the names `o` gives."""
    run = SimpleNamespace(opts=o, iteration=2)
    d = old_s_digest(o.reviewer_model)
    return {"context_base": old_context_base(o, SEM), "review_settings": old_review_opts(o),
            "answer_reviewer": old_answer_digest(run, "p", o.reviewer_model, "high"), "answer_planner": old_answer_digest(run, "p"),
            "spec_digest": d, "spec_input_key": old_input_key("r", o.reviewer_model, d, SEM)}


class Runs(unittest.TestCase):
    """Runs and their sources in a scratch results directory."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        p = mock.patch.object(paths, "RESULTS", self.root / "results")
        p.start()
        self.addCleanup(p.stop)

    def tearDown(self):
        self.tmp.cleanup()

    def saved(self, run_id, name, copy_from=None, record=None):
        """A run's saved options naming `name` for the reviewer and the verifier, and its copy record."""
        rd = paths.run_dir(run_id)
        rd.mkdir(parents=True, exist_ok=True)
        (rd / "options.json").write_text(json.dumps({"run_id": run_id, "model": PLANNER, "reviewer_model": name,
                                                     "aggregate_verifier_model": name, "copy_from": copy_from}))
        if record is not None:
            (rd / "copy.json").write_text(json.dumps(record))

    def copy(self, source, name, **kw):
        return opts(run_id="c", copy_from=source, reviewer_model=name, aggregate_verifier_model=name, **kw)


class Table(Runs):
    def test_declared_same_either_way_on_the_names_without_the_prefix(self):
        t = {"a": {}, "hub/a": {"same_model_as": "a"}, "hub/b": {"same_model_as": ""}}
        for x, y, want in (("hub/a", "a", True), ("a", "hub/a", True), ("openai:hub/a", "openai:a", True), ("hub/b", "b", False),
                           ("a", "b", False), ("openai:a", "a", False)):
            with self.subTest(x=x, y=y):
                self.assertEqual(session.declared_same(x, y, t), want)
        self.assertTrue(session.declared_same(HUB, DIRECT, budget.price_table()))
        self.assertEqual(session.same_models(DIRECT), ["openai/openai/gpt-6.1-sol"])

    def test_a_name_without_aliases_is_itself(self):
        for name in (DIRECT, HUB, "openai:gpt-6.1-sol", PLANNER, None, ""):
            with self.subTest(name=name):
                self.assertEqual(session.model_identity(name), name)
                self.assertEqual(session.model_identity(name, {}), name)
                self.assertEqual(session.model_identity(name, opts(reviewer_model=name)), name)
        self.assertEqual(session.model_identity(HUB, {HUB: DIRECT}), DIRECT)
        self.assertEqual(session.model_identity(DIRECT, {HUB: DIRECT}), DIRECT)

    def test_the_declared_row_prices_as_its_model_does(self):
        prices = budget.price_table()
        b = budget.Budget(self.root / "usage.jsonl", None, prices)
        for usage in ({"input_tokens": 1000, "output_tokens": 500}, {"input_tokens": 300000, "output_tokens": 10,
                                                                     "input_tokens_details": {"cached_tokens": 1000}}):
            self.assertEqual(b.priced("openai/openai/gpt-6.1-sol", usage), b.priced(DIRECT, usage))
        self.assertEqual(b.bound("openai/openai/gpt-6.1-sol", 5000, 64000), b.bound(DIRECT, 5000, 64000))


class FreshRuns(Runs):
    """(1) and (4): a run that copied nothing gives the digests of before the identity, the hub's name
    included, and the two names are two identities."""

    def test_every_point_is_the_old_one(self):
        for m in (HUB, DIRECT, "openai:gpt-6.1-sol", "gpt-5-2025-08-07", None):
            with self.subTest(model=m):
                o = opts(reviewer_model=m, aggregate_verifier_model=m)
                self.assertEqual(session.model_aliases(o), {})
                self.assertEqual(points(o), old_points(o))
        self.assertEqual(loop.context_base(opts(reviewer_model=HUB), SEM)["review"][0], HUB)
        self.assertNotEqual(points(opts(reviewer_model=HUB)), points(opts(reviewer_model=DIRECT)))

    def test_the_recorded_values(self):
        run = SimpleNamespace(opts=opts(reviewer_model=DIRECT))         # values recorded before the identity existed
        self.assertEqual(validate_phase.answer_digest(run, "P", DIRECT, "high"),
                         "86f8a6bb775572fab8d1ca650edfe65442f163d007101003dafea36b69c0d6b7")

    def test_the_allow_list(self):
        self.assertEqual(review_spec.served_models(HUB), (DIRECT, "openai/openai/gpt-6.1-sol"))
        self.assertEqual(review_spec.served_models(DIRECT), (DIRECT, "openai/openai/gpt-6.1-sol"))
        self.assertEqual(review_spec.served_models("gpt-x"), (DIRECT, "gpt-x"))

    def test_a_copy_on_the_same_names_has_no_alias(self):
        for name in (DIRECT, HUB):
            with self.subTest(name=name):
                self.saved("src", name)
                o = self.copy("src", name)
                self.assertEqual(session.model_aliases(o), {})
                self.assertEqual(points(o), old_points(o))


class CopyAcrossNames(Runs):
    """(2) and (3): a copy run's identities are its source's."""

    def test_a_hub_copy_of_a_direct_source_gives_the_sources_digests(self):
        self.saved("src", DIRECT)
        o = self.copy("src", HUB)
        self.assertEqual(session.model_aliases(o), {HUB: DIRECT})
        self.assertEqual(session.model_identities(o), {"model": PLANNER, "reviewer_model": DIRECT, "aggregate_verifier_model": DIRECT})
        source = opts(reviewer_model=DIRECT, aggregate_verifier_model=DIRECT)
        self.assertEqual(points(o), old_points(source))
        self.assertEqual(review_spec.Spec(HUB, session.model_aliases(o)).model, "openai/openai/gpt-6.1-sol")   # the request names the route
        self.assertEqual(review_spec.served_models(HUB, session.model_aliases(o)), (DIRECT, "openai/openai/gpt-6.1-sol"))

    def test_a_hub_copy_of_a_hub_source_has_no_alias(self):
        self.saved("src", HUB)
        o = self.copy("src", HUB)
        self.assertEqual(session.model_aliases(o), {})
        self.assertEqual(points(o), old_points(opts(reviewer_model=HUB, aggregate_verifier_model=HUB)))

    def test_a_direct_copy_of_a_hub_source_takes_the_hub_name(self):
        self.saved("src", HUB)
        o = self.copy("src", DIRECT)
        self.assertEqual(session.model_aliases(o), {DIRECT: HUB})
        self.assertEqual(points(o), old_points(opts(reviewer_model=HUB, aggregate_verifier_model=HUB)))

    def test_an_undeclared_name_takes_no_alias(self):
        self.saved("src", DIRECT)
        for name in ("openai:gpt-6.1-sol", "gpt-5-2025-08-07", "openai:openai/openai/gpt-7"):
            with self.subTest(name=name):
                self.assertEqual(session.model_aliases(self.copy("src", name)), {})
        self.assertEqual(session.model_aliases(self.copy("src", HUB, model_prices=self.root / "none.json")), {})

    def test_the_recorded_source_names_are_read_back(self):
        record = {"source": {"run_id": "src", "models": {"model": PLANNER, "reviewer_model": DIRECT,
                                                         "aggregate_verifier_model": DIRECT}}}
        self.saved("c", HUB, copy_from="src", record=record)            # the source's directory is gone
        o = self.copy("src", HUB)
        self.assertEqual(session.model_aliases(o), {HUB: DIRECT})
        (paths.run_dir("c") / "copy.json").write_text(json.dumps({"source": {"run_id": "src"}}))   # recorded by no entry
        with self.assertRaisesRegex(ValueError, "no readable options.json"):
            session.model_aliases(o)

    def test_a_copy_of_a_copy_takes_the_names_its_source_records(self):
        self.saved("a", DIRECT)
        self.saved("b", HUB, copy_from="a")                              # entered before entry recorded the names
        self.assertEqual(session.source_identities("b")["reviewer_model"], DIRECT)
        self.assertEqual(session.model_aliases(self.copy("b", HUB)), {HUB: DIRECT})
        (paths.run_dir("a") / "options.json").unlink()                 # the source's source gone: its names as given
        self.assertEqual(session.source_identities("b")["reviewer_model"], HUB)

    def test_the_first_review_entry_reads_the_saved_options(self):
        self.saved("src", DIRECT)
        self.saved("c", HUB, copy_from="src")
        got = stage_tool._reviewer_model("c")
        self.assertEqual(got, {"model": HUB, "aliases": {HUB: DIRECT}})
        fixed = behaviour_review.fix_reviewer(behaviour_review.config_of({}), "spec", **got)
        self.assertEqual(fixed["implementation"], {"spec": old_s_digest(DIRECT)})
        self.assertIsNone(behaviour_review.reviewer_refusal_of(fixed, **got))
        self.assertIn("another implementation", behaviour_review.reviewer_refusal_of(fixed, model=HUB))
        self.assertEqual(stage_tool._reviewer_model("missing"), {"model": None, "aliases": {}})

    def test_the_launch_refusal_reads_the_aliases(self):
        self.saved("src", DIRECT)
        o = self.copy("src", HUB, label_repair=True, review_stage=True, review_coverage="bounded")
        fixed = behaviour_review.fix_reviewer(behaviour_review.config_of({"review_coverage": "bounded"}), "spec", model=DIRECT)
        from scripts.tests import test_behaviour_review_stage as stage_t
        row = {"stage_id": "R1", "launch_kinds": ["review"], "acceptance_policy": {**stage_t.policy(), "review_config": fixed}}
        self.assertIsNone(loop.stage_launch_refusal(row, o))
        self.assertRegex(loop.stage_launch_refusal(row, opts(reviewer_model=HUB, label_repair=True, review_stage=True,
                                                             review_coverage="bounded")) or "", "another implementation")


class Aggregates(unittest.TestCase):
    """An admission's inputs and its certificate name the model as the run records it; the verifier's
    request the route."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        p = mock.patch.object(paths, "RESULTS", root / "results")
        p.start()
        self.addCleanup(p.stop)
        self.run = FakeRun(root)
        (root / "definition_resolution.json").write_text(json.dumps(TABLE))
        aggregate.save_selection(self.run, {(DEF["id"], "wagon"): {"definition": DEF["id"], "term": "wagon", "representation": "aggregate",
                                                                  "target": AID, "quote": "x", "reason": "y"}})
        src = paths.run_dir("src")
        src.mkdir(parents=True)
        (src / "options.json").write_text(json.dumps({"run_id": "src", "model": "m", "reviewer_model": DIRECT,
                                                      "aggregate_verifier_model": DIRECT}))
        self.saved = validate_phase._session
        self.asked = []

        def verifier(run, out_dir, label, prompt, check=None, model=None, effort=None):
            self.asked.append(model)
            return Verifier({"*": "supported"})(run, out_dir, label, prompt, check, model, effort)
        validate_phase._session = verifier

    def tearDown(self):
        validate_phase._session = self.saved
        self.tmp.cleanup()

    def name(self, m, copy_from=None):
        self.run.opts = Options(**{**self.run.opts.__dict__, "reviewer_model": m, "aggregate_verifier_model": m, "copy_from": copy_from})

    def models(self):
        return aggregate.inputs_of(self.run, {"aggregate_id": AID, "definition": DEF["id"]}, TABLE, {DEF["id"]: DEF}, ONTO, {})["models"]

    def old(self, m):
        return checks.digest({"planner": "m", "plan_effort": "high", "verifier": m, "review_effort": None})

    def test_the_inputs_are_the_old_ones_for_a_run_that_copied_nothing(self):
        for m in (DIRECT, HUB, "gpt-x"):
            self.name(m)
            self.assertEqual(self.models(), self.old(m))

    def test_admitted_on_the_direct_name_taken_by_a_hub_copy(self):
        self.name(DIRECT)
        direct = self.models()
        aggregate.admit(self.run, [record()], TABLE, [DEF], ONTO, Path(self.tmp.name))
        self.name(HUB, copy_from="src")
        self.assertEqual(self.models(), direct)
        notes, stop = aggregate.check_admissions(self.run, {}, [DEF], ONTO, {})
        self.assertEqual((notes, stop), ([], []))                     # unchanged: nothing stale
        self.name(HUB)                                                  # a run of its own on the hub's name: another input
        self.assertNotEqual(self.models(), direct)

    def test_the_certificate_names_the_recorded_model_and_the_request_the_route(self):
        def gate():
            return aggregate.gate(self.run, record(), {DEF["id"]: DEF["text"]}, ONTO, Path(self.tmp.name), lambda *a: None,
                                  {"definition_digest": "d"})[1]
        self.name(HUB, copy_from="src")
        cert = gate()
        self.assertEqual(self.asked, [HUB])                            # the session is launched on the route
        self.assertEqual(cert["model"], DIRECT)
        self.name(DIRECT)
        direct = gate()
        self.assertEqual(cert["exchanges"][0]["request_digest"], direct["exchanges"][0]["request_digest"])
        self.name(HUB)
        self.assertEqual(gate()["model"], HUB)


class Requests(Base):
    """S's request names the route, is priced under it, and accepts an answer reporting either name."""

    def setUp(self):
        super().setUp()
        (self.d / "prices.json").write_text(json.dumps(budget.price_table()))
        self.opts = Options(**{**self.opts.__dict__, "openai_budget_usd": 50.0})
        budget._BUDGETS.clear()

    def spec_send(self, model, call_dir, aliases=None):
        return review_spec.Spec(model, aliases).send(SimpleNamespace(opts=self.opts), SimpleNamespace(prompt=PROMPT), call_dir,
                                               "/review/spec_law:op-1", stop_fields={"law": "law"})

    def test_each_name_sends_its_route(self):
        for model, aliases, route, served in ((HUB, None, "openai/openai/gpt-6.1-sol", DIRECT),
                                              (HUB, {HUB: DIRECT}, "openai/openai/gpt-6.1-sol", "openai/openai/gpt-6.1-sol"),
                                              (DIRECT, None, DIRECT, "openai/openai/gpt-6.1-sol")):
            self.transport((0, result(model=served), False))
            d = self.d / "t" / (route.replace("/", "_") + ("_alias" if aliases else ""))
            out = self.spec_send(model, d, aliases)
            self.assertEqual(out.state, "answered")
            self.assertEqual(json.loads(self.sent[-1])["model"], route)
            intent = json.loads((d / "call.json").read_text())
            self.assertEqual((intent["model"], intent["served_models"]), (route, [DIRECT, "openai/openai/gpt-6.1-sol"]))
            self.assertEqual(jsonl.read_strict(self.d / "t" / "usage.jsonl")[-1]["model"], route)
        body = openai_runner.call_body("p", model=HUB, effort="high", max_output_tokens=10)
        self.assertEqual(body["model"], "openai/openai/gpt-6.1-sol")


if __name__ == "__main__":
    unittest.main()
