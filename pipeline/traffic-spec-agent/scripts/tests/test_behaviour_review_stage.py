"""The review stage of a run whose policy is `review: required`, with a scripted reviewer shaped as S
registered as a test stand-in (no model, no Lean; its rows carry the test credential, which a
production run refuses): the G → R → L order and the transitions, the rows and their keys, the two
acceptance conditions decided together, a carried review on an unchanged input, the review check
inside every candidate a label repair opens, coverage and permissions, the persistent limits, and a
run with `review: none` left as it was.

The library, the candidate, the snapshot, the journal, the ledger, the routing and the label check
are the real ones; the gate's toolchain step, the whole-library build and the validator are stood in
for as in the candidate's own tests; the label check's monitor is its own tests' stand-in program."""
import copy
import json
import unittest
from contextlib import ExitStack, contextmanager
from dataclasses import replace
from pathlib import Path
from unittest import mock

from harness import loop
from harness.agents import session
from harness.checks import gate
from harness.lean import lean
from harness.model import nodeid
from harness.phases import behaviour_review as br
from harness.phases import candidate as cand
from harness.phases import feedback, integrate, label_repair, training_data
from harness.store import jsonl, paths, stages
from harness.store.budget import BudgetPaused
from harness.store.gaps import GapLedger
from harness.store.ledger import ConceptLedger, Ledger, NodeLedger
from harness.store.state import DEPENDENCY_POLICY, Options, Run, commit_state, stage_policy_refusal
from scripts.tests import fake_reviewer
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.s24_helpers import close_row, open_row, write_stages
from scripts.tests.test_candidate import Base, Gates, files, node_rec, passing, world
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import DIFF5, repairing, set_verdict

CODE = {"source_commit": None, "code": {"files": {}, "digest": "x"}}
COMPOSES_5 = [{"span": "o1", "rule": N[5], "map": {"v": "v"}, "as": "condition"}]
passes = CLEAR
finds = answer(finding())


class Crash(BaseException):
    pass


def policy(review: str = "required", **cfg) -> dict:
    p = {"label_repair": True, "dependency": DEPENDENCY_POLICY, "review": review}
    if review == "required":
        p["review_config"] = {**br.fix_reviewer(br.config_of({}), fake_reviewer.NAME, model=None), **cfg}   # the reviewer already fixed
    return p


def stage(run, kind: str = "review", review: str = "required", **cfg) -> None:
    """The run's stage record: G0 with the policy, then the stage of `kind` entered from it."""
    pol = policy(review, **cfg)
    rows = [open_row("G0", run_id=run.opts.run_id, kind="generation", acceptance_policy=pol, semantic={}, effects={}, code_baseline=CODE)]
    if kind != "generation":
        sid = {"review": "R1", "labels": "L1"}[kind]
        rows += [close_row("G0", "t1"), open_row(sid, run_id=run.opts.run_id, kind=kind, prev="G0", transition="t1",
                                                  acceptance_policy=pol, semantic={}, effects={}, code_baseline=CODE)]
    write_stages(run.dir, *rows)


def law_of(i: str) -> str:
    return nodeid.law_of(i)[0]


@contextmanager
def tools():
    """The gate's toolchain, the build and the validator stood in for; no model session may start."""
    def no_session(*a, **k):
        raise AssertionError("a model session started")
    with ExitStack() as s:
        s.enter_context(mock.patch.object(gate, "_toolchain", Gates()))
        s.enter_context(mock.patch.object(integrate, "verify_library", lambda *a, **k: ("verified", [], set())))
        s.enter_context(mock.patch.object(lean, "lake_build", lambda *a, **k: (0, "")))
        s.enter_context(mock.patch.object(cand, "validate_records", passing))
        s.enter_context(mock.patch.object(session, "run", no_session))
        yield


def persist_of(run, ledger):
    return lambda: commit_state(run, ledger, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2))


def reload(run, ledger):
    fresh = Run(run.opts); fresh.restore_state(); fresh.load_accepted()
    fresh.law_entries = ledger.entries
    return fresh


@contextmanager
def rworld(nodes: dict | None = None, kind: str = "review", review: str = "required", **cfg):
    """A run of laws L-1.. (one node each unless `nodes` says otherwise), every law planned and its
    nodes accepted, in a stage of `kind` under `review`, the scripted reviewer registered."""
    fake = fake_reviewer.install()
    nodes = nodes or {N[k]: node_rec(N[k]) for k in (1, 2, 3)}
    with world({}, nodes) as (run, lib), tools():
        laws = sorted({law_of(i) for i in nodes})
        ledger = Ledger(run.ledger_file, laws, 2)
        ledger.attempt = 1
        for law in laws:
            ledger.mark_planned(law, sorted(i for i in nodes if law_of(i) == law), 1)
        run.law_entries = ledger.entries
        stage(run, kind, review, **cfg)
        persist = persist_of(run, ledger)
        persist()
        yield run, ledger, fake, persist


def on_mark(rule: str, before, after):
    """An answer that depends on the mark of `rule` in the request."""
    return lambda marks: before if marks.get(rule) == "v1" else after


def script(fake, law, *answers):
    fake.answers[law] = list(answers)


def both():
    return CLEAR


def review(run, ledger, law, persist):
    return br.review_law(run, ledger, law, fake_reviewer.FAKE, persist, [])


def live_rows(run):
    return br.read_rows(run.dir / br.EVIDENCE_FILE)


def rewrite(rule: str, mark: str) -> None:
    rel = nodeid.rule_path(rule)
    (paths.LIBRARY / rel).write_text(files("node", rule, mark)[rel])


class Policy(Base):
    """A new run requires the review; a test run and an old run do not; the configuration is fixed."""

    def test_a_new_run_requires_the_review_and_a_test_run_does_not(self):
        fake_reviewer.install()
        with world({}, {N[1]: node_rec(N[1])}) as (run, _lib), mock.patch("harness.tools.handoff.code_digest", lambda: CODE["code"]):
            opts = replace(run.opts, label_repair=True, label_deferred=True, review_coverage="bounded")
            g0 = loop.first_stage(run, opts, {})
            cfg = g0["acceptance_policy"]["review_config"]                           # G0 fixes no reviewer
            self.assertEqual((g0["acceptance_policy"]["review"], cfg["reviewer"], cfg["implementation"], cfg["coverage"],
                              cfg["test_only"]), ("required", None, None, "bounded", False))
            self.assertEqual(br.config_defects(cfg), [])
            fixed = br.fix_reviewer(cfg, "fake", model=None)                          # what the first review entry writes
            self.assertEqual((fixed["reviewer"], fixed["implementation"], fixed["test_only"]),
                             ("fake", {"spec": fake_reviewer.FAKE.digest()}, True))
            self.assertEqual(br.config_defects(fixed), [])
            self.assertTrue(br.config_defects({**fixed, "implementation": {"properties": "a", "check": "b"}}))   # the earlier shape
            t0 = loop.first_stage(run, replace(opts, mode="test", base_run="b"), {"base_run": "d"})
            self.assertEqual(t0["acceptance_policy"]["review"], "none")

    def test_launch_options(self):
        base = dict(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True)
        self.assertRegex(loop.check_options(Options(**base, review_stage=True, label_deferred=True)) or "", "three stages")
        self.assertIsNone(loop.check_options(Options(**base, review_stage=True)))
        for name in ("nobody", "fake"):                                              # no launch that generates names a reviewer
            self.assertRegex(loop.launch_refusal(Options(**base, label_deferred=True, behaviour_reviewer=name, dry_run=True)) or "",
                             "fixed when the run enters its review stage")
        fake_reviewer.install()
        full = dict(reviewer_model="x", aggregate_verifier_model="y", allow_same_vendor=True)
        self.assertRegex(loop.launch_refusal(Options(**base, review_stage=True, behaviour_reviewer="fake", **full)) or "",
                         "behaviour_review_budget_usd")
        labels = Options(**base, label_stage=True, label_dataset="d", **full)           # a run's review policy is its stage's
        self.assertNotRegex(loop.launch_refusal(labels) or "", "labels launch")

    def test_a_repairing_labels_launch_under_review_names_the_budgets(self):
        """Decision 12: under `review: required` a labels launch that repairs names the reviewer's and the
        total budgets; under `review: none` it does not need them."""
        fake_reviewer.install()
        labels = Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True, label_stage=True,
                         label_dataset="d", review_coverage="bounded")
        row = {"stage_id": "L1", "launch_kinds": ["labels"], "acceptance_policy": policy()}
        self.assertRegex(loop.stage_launch_refusal(row, labels) or "", "labels launch with --label_repair")
        self.assertRegex(loop.stage_launch_refusal(row, replace(labels, behaviour_review_budget_usd=1.0)) or "", "total_budget_usd")
        self.assertIsNone(loop.stage_launch_refusal(row, replace(labels, behaviour_review_budget_usd=1.0, total_budget_usd=9.0)))
        none = {"stage_id": "L1", "launch_kinds": ["labels"], "acceptance_policy": policy("none")}
        self.assertNotRegex(loop.stage_launch_refusal(none, labels) or "", "labels launch")

    def test_a_repairing_labels_launch_needs_the_fixed_reviewer(self):
        fake_reviewer.install()
        opts = Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True, label_stage=True,
                       label_dataset="d", behaviour_review_budget_usd=1.0, total_budget_usd=9.0, review_coverage="bounded")
        row = {"stage_id": "L1", "launch_kinds": ["labels"], "acceptance_policy": policy()}
        self.assertIsNone(loop.stage_launch_refusal(row, opts))
        fake_reviewer.install("fake-v2")                                             # the same name, another implementation
        self.assertRegex(loop.stage_launch_refusal(row, opts) or "", "needs the run's reviewer.*another implementation")
        fake_reviewer.install()

    def test_the_stage_fixes_the_review_configuration(self):
        fake_reviewer.install()
        row = {"stage_id": "R1", "acceptance_policy": policy()}
        opts = Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True, review_stage=True,
                       behaviour_reviewer="fake", review_coverage="bounded")
        self.assertIsNone(stage_policy_refusal(row, opts))
        self.assertRegex(stage_policy_refusal(row, replace(opts, review_coverage="strict")) or "", "fixed for its life")
        self.assertRegex(stage_policy_refusal(row, replace(opts, behaviour_reviewer="other")) or "", "keeps its reviewer")
        self.assertRegex(stage_policy_refusal(row, replace(opts, review_repair_attempts=1)) or "", "never lowered")
        bad = copy.deepcopy(policy()); bad["review_config"]["coverage"] = "loose"
        self.assertRegex(stage_policy_refusal({"stage_id": "R1", "acceptance_policy": bad}, opts) or "", "review_config.coverage")

    def test_another_implementation_and_a_production_run_refuse_the_stand_in(self):
        with rworld() as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            self.assertTrue(br.status(run, ledger, L[1])["ok"])
            fake_reviewer.install("fake-v2")
            self.assertIn("another implementation", br.reviewer_refusal(run))
            self.assertEqual(br.status(run, ledger, L[1])["class"], "unavailable")
            fake_reviewer.install()
            stage(run, "review", test_only=False)
            self.assertIn("test stand-in", br.reviewer_refusal(run))
            self.assertIn("credential", br.own_status(run, ledger, L[1])["why"])
            stage(run, "review")
            loop.accept_ready(run, replace(run.opts, label_repair=False), ledger, None, [])
            self.assertEqual(br.counts(run, ledger)["test_credentials"], [L[1]])     # never counted as a review
            self.assertEqual(br.counts(run, ledger)["spec_clear"], [])

    def test_the_production_reviewer_refuses_entry_until_its_list_is_fixed(self):
        from harness.phases import review_spec
        self.assertEqual(review_spec.SERVED_MODELS, ("gpt-6.1-sol",))                     # the operator's list, exact names
        self.assertIsNone(br.entry_refusal(br.config_of({}), "spec", model="gpt-6.1-sol"))   # installed whole: S may be fixed
        with mock.patch.object(review_spec, "_file_sha", lambda rel: "x"):
            with mock.patch.object(review_spec, "SERVED_MODELS", ()):
                self.assertIn("SERVED_MODELS is empty", br.entry_refusal(br.config_of({}), "spec", model="gpt-6.1-sol"))
            with mock.patch.object(review_spec, "SERVED_MODELS", ("gpt-6.1-sol",)):
                self.assertIsNone(br.entry_refusal(br.config_of({}), "spec", model="gpt-6.1-sol"))
                with mock.patch.object(review_spec, "INPUT_BYTES", None):
                    self.assertIn("INPUT_BYTES", br.entry_refusal(br.config_of({}), "spec", model="gpt-6.1-sol"))
                import sys, types                                                     # the renderer's list of approved titles
                fake_render = types.SimpleNamespace(ontology_refusal=lambda path: None if path.name == "ok.md" else "no_approved_list",
                                                    anchoring_available=lambda: True)
                with mock.patch.dict(sys.modules, {"harness.phases.spec_render": fake_render}), \
                        mock.patch("harness.phases.spec_render", fake_render, create=True):
                    self.assertEqual(br.entry_refusal(br.config_of({}), "spec", Path("other.md"), model="gpt-6.1-sol"), "no_approved_list")
                    self.assertIsNone(br.entry_refusal(br.config_of({}), "spec", Path("ok.md"), model="gpt-6.1-sol"))
                from harness.phases import spec_render
                with mock.patch.object(spec_render, "anchoring_available", lambda: False):
                    self.assertIn("offers no anchored re-review", br.entry_refusal(br.config_of({}), "spec", model="gpt-6.1-sol"))   # two samples need it
        self.assertIsNone(br.entry_refusal(br.config_of({}), "spec-test", model=None))


class Staged(Base):
    """Generation leaves the review to the review stage, the label check waits for it."""

    def test_generation_then_review_then_labels(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2]), N[3]: node_rec(N[3], permission=True)}
        with rworld(nodes, kind="generation") as (run, ledger, fake, persist):
            self.assertEqual(loop.label_ready(run, ledger), {})                       # no label check before the review
            self.assertEqual(loop.accept_permissions(run, ledger, []), [])
            self.assertEqual(br.work(run, ledger), {"review": [L[1], L[2]], "exempt": [L[3]], "repair": []})
            self.assertEqual(feedback.pending_lists(run, ledger)["awaiting_review"], [L[1], L[2], L[3]])
            self.assertEqual(fake.sends, [])
            stage(run, "review")
            for k in (1, 2):
                script(fake, L[k], CLEAR)
            done = br.review_iteration(run, ledger, persist, [])
            self.assertEqual(sorted(done["reviewed"]), [f"{L[1]}:spec_clear", f"{L[2]}:spec_clear"])
            self.assertEqual(done["exempted"], [f"{L[3]}:not_applicable_permission"])
            self.assertEqual(ledger.entries[L[3]].state, "accepted")
            self.assertEqual(br.work(run, ledger), {"review": [], "exempt": [], "repair": []})
            self.assertTrue(all("candidate" in r["where"] for r in live_rows(run).values()))
            self.assertEqual({r["schema"] for r in live_rows(run).values()}, {"review_spec/1"})
            stage(run, "labels")
            self.assertEqual(sorted(loop.label_ready(run, ledger)), [L[1], L[2]])
            snap = jsonl.read_json(run.state_file, {})
            self.assertEqual(snap["review_states"][L[1]]["certificate"]["disposition"], "spec_clear")
            self.assertEqual(len(fake.sends), 2)                                      # k = 1: one call per law

    def test_old_run_with_review_none_is_unchanged(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2]), N[3]: node_rec(N[3], permission=True)}
        with rworld(nodes, kind="labels", review="none") as (run, ledger, fake, persist):
            self.assertEqual(sorted(loop.label_ready(run, ledger)), [L[1], L[2]])
            self.assertFalse(br.required(run))
            self.assertEqual(br.work(run, ledger), {"review": [], "exempt": [], "repair": []})
            loop.accept_ready(run, replace(run.opts, label_repair=False), ledger, None, [])
            self.assertEqual({e.state for e in ledger.entries.values()}, {"accepted"})
            persist()
            self.assertNotIn("review_states", jsonl.read_json(run.state_file, {}))
            self.assertEqual((fake.renders, fake.sends), ([], []))


class Evidence(Base):
    """Only committed, keyed `review_spec/1` rows are review evidence."""

    def test_other_rows_and_rulings_are_not_evidence(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            jsonl.append_atomic(run.dir / "rulings.jsonl", {"subject": N[1], "law": L[1], "state": "upheld"})
            for schema, source in (("bp_review/2", br.SOURCE), (br.SCHEMA, "fixture_replay")):
                jsonl.append_atomic(run.dir / br.EVIDENCE_FILE, {"schema": schema, "source": source, "law": L[1], "kind": "review",
                                                                 "disposition": "spec_clear"})
            self.assertEqual(live_rows(run), {})
            run.review_states[L[1]] = {"last": {"row": "0" * 64}, "certificate": {"row": "0" * 64}}
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "not_run")

    def test_a_row_without_a_committed_pointer_is_nothing(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            row = br.own_status(run, ledger, L[1])["row"]
            snap = jsonl.read_json(run.state_file, {})
            for k in ("last", "certificate"):
                snap["review_states"][L[1]].pop(k)
            jsonl.write_atomic(run.state_file, json.dumps(snap))
            fresh = reload(run, ledger)
            self.assertIn(br.row_sha(row), live_rows(fresh))
            self.assertEqual(br.own_status(fresh, ledger, L[1])["class"], "not_run")

    def test_the_row_records_the_call_and_its_keys(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual((row["schema"], row["kind"], row["disposition"], row["policy"]), ("review_spec/1", "review", "spec_clear", "bounded"))
            for k in ("check_key", "spec_input_key", "operation", "request_sha", "answer_sha", "served_model", "problems", "findings", "holes"):
                self.assertIn(k, row)
            o = br.read_ops(run)[row["operation"]]
            self.assertEqual((o["state"], o["law"], o["request_sha"]), ("answered", L[1], row["request_sha"]))
            self.assertTrue(row["operation"].startswith(f"stage:R1:{L[1]}:1|{L[1]}|s0"))

    def test_a_changed_rule_makes_the_row_stale(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            rewrite(N[1], "v9")
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "stale")
            self.assertEqual(br.revoke_unreviewed(run, ledger, []), [])              # nothing was accepted


class Carried(Base):
    """An unchanged input is carried with no call; a changed one is reviewed again, once."""

    def test_unchanged_input_is_carried(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            first = br.own_status(run, ledger, L[1])["row"]
            with mock.patch.object(br, "check_key", lambda *a, **k: "another-key"):    # the review's dependencies changed
                self.assertEqual(br.own_status(run, ledger, L[1])["class"], "stale")
                self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")    # the request is the same: carried
                row = br.own_status(run, ledger, L[1])["row"]
            self.assertEqual((row["kind"], row["carries"], row["spec_input_key"]), ("carried", br.row_sha(first), first["spec_input_key"]))
            self.assertEqual(len(fake.sends), 1)

    def test_a_carried_finding_is_never_asked_again(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], finds)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            with mock.patch.object(br, "check_key", lambda *a, **k: "another-key"):
                self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            self.assertEqual(len(fake.sends), 1)                                      # no asking until clear

    def test_a_changed_input_is_reviewed_again(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR, finds)
            review(run, ledger, L[1], persist)
            rewrite(N[1], "v2")
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            self.assertEqual([s[1] for s in fake.sends], [((N[1], "v1"),), ((N[1], "v2"),)])
            self.assertEqual(run.review_states[L[1]]["spec_calls"], 2)


class Acceptance(Base):
    """Both conditions: label route and review, decided together."""

    def test_a_dependency_without_a_certificate_holds_its_reader(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2], compositions=[{"span": "o1", "rule": N[1], "map": {"v": "v"}, "as": "condition"}])}
        with rworld(nodes, kind="labels") as (run, ledger, fake, persist):
            script(fake, L[2], CLEAR)
            review(run, ledger, L[2], persist)
            s = br.status(run, ledger, L[2])
            self.assertEqual((s["ok"], s["class"], s.get("waits")), (False, "dependency_unreviewed", L[1]))
            script(fake, L[1], finds)
            review(run, ledger, L[1], persist)
            self.assertFalse(br.status(run, ledger, L[2])["ok"])
            self.assertNotIn(L[2], loop.label_ready(run, ledger))

    def test_route_entry_never_accepts_without_review(self):
        from types import SimpleNamespace
        with rworld(kind="labels") as (run, ledger, fake, persist):
            chk = SimpleNamespace(outcome="aligned", coverage={"matched": 1, "eligible": 1}, notes=[], summary={"counts": {}}, abstractions=[])
            self.assertEqual(loop.route_entry(run, ledger, L[1], chk, [N[1]], {"state": "accepted", "evidence": "x"}, []), "awaiting_review")
            self.assertEqual(ledger.entries[L[1]].state, "planned")


class Coverage(Base):
    """Holes: `bounded` (every new run's policy) certifies `spec_conditional`, never clear, carried to every
    law that reaches it; the retired `strict`, kept by the runs that fixed it, waits for the operator."""

    def test_strict_holds_a_review_with_holes(self):
        with rworld(kind="review", coverage="strict") as (run, ledger, fake, persist):
            script(fake, L[1], answer(holes=[hole()]))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_incomplete")
            self.assertFalse(br.status(run, ledger, L[1])["ok"])
            self.assertEqual(br.route_holds(run, ledger, []), [L[1]])
            self.assertEqual(ledger.entries[L[1]].state, "blocked")

    def test_bounded_certifies_and_carries_the_condition(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2], compositions=[{"span": "o1", "rule": N[1], "map": {"v": "v"}, "as": "condition"}])}
        with rworld(nodes, kind="labels", coverage="bounded") as (run, ledger, fake, persist):
            script(fake, L[1], answer(holes=[hole()]))
            script(fake, L[2], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_conditional")
            self.assertEqual(review(run, ledger, L[2], persist), "spec_clear")
            s1, s2 = br.status(run, ledger, L[1]), br.status(run, ledger, L[2])
            self.assertEqual((s1["ok"], s1["strict"]), (True, False))
            self.assertEqual((s2["ok"], s2["strict"], s2["inherited_from"]), (True, False, [L[1]]))
            loop.accept_ready(run, replace(run.opts, label_repair=False), ledger, None, [])
            self.assertEqual(run.review_states[L[2]]["review_condition"], {"inherited_from": [L[1]]})
            c = br.counts(run, ledger)
            self.assertEqual((c["spec_clear"], c["spec_conditional"]), ([], []))           # a test credential counts as neither

    def test_a_failed_answer_is_never_bounded(self):
        with rworld(kind="review", coverage="bounded", property_attempts=1) as (run, ledger, fake, persist):
            script(fake, L[1], answer(holes=[hole()], problems=["a quote is not in the law"]))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_failed")
            self.assertFalse(br.status(run, ledger, L[1])["ok"])
            self.assertEqual(br.route_holds(run, ledger, []), [L[1]])


class Incomplete(Base):
    """A request that is not sent: a refusal, a defect, an input beyond the bound."""

    def test_no_call_and_held(self):
        cases = {"render refused": lambda f: f.refuse.__setitem__(L[1], "rule_set_member"),
                 "render defect": lambda f: f.defects.__setitem__(L[1], ["an unknown narrowing kind"]),
                 "input too large": lambda f: f.sizes.__setitem__(L[1], 10**9)}
        for why, make in cases.items():
            with self.subTest(why), rworld(kind="review") as (run, ledger, fake, persist):
                make(fake)
                self.assertEqual(review(run, ledger, L[1], persist), "spec_incomplete")
                self.assertEqual(fake.sends, [])
                self.assertEqual(br.read_ops(run), {})
                self.assertEqual(br.route_holds(run, ledger, []), [L[1]])


class Permissions(Base):
    """A permission-only law is exempted in R and accepted there; a reader needs its exemption."""

    def test_exempt_without_waiting_and_invalidated_with_its_reader(self):
        nodes = {N[1]: node_rec(N[1], permission=True),
                 N[2]: node_rec(N[2], compositions=[{"span": "o1", "rule": N[1], "map": {"v": "v"}, "as": "exception"}]),
                 N[3]: node_rec(N[3], permission=True)}
        with rworld(nodes, kind="review") as (run, ledger, fake, persist):
            self.assertEqual(br.work(run, ledger)["exempt"], [L[1], L[3]])
            script(fake, L[2], CLEAR)
            br.review_iteration(run, ledger, persist, [])
            self.assertEqual((ledger.entries[L[1]].state, ledger.entries[L[3]].state), ("accepted", "accepted"))
            self.assertTrue(br.status(run, ledger, L[2])["ok"])
            rewrite(N[1], "v2")
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "stale")
            self.assertEqual(br.own_status(run, ledger, L[2])["class"], "stale")
            self.assertEqual(br.revoke_unreviewed(run, ledger, []), [L[1]])

    def test_an_empty_plan_is_never_exempted(self):
        with rworld({N[1]: node_rec(N[1], permission=True)}, kind="review") as (run, ledger, fake, persist):
            from harness.loop import context_base, semantic_inputs
            ledger.entries[L[1]].nodes = []
            row = br.exempt_row(run, None, ledger, L[1], context_base(run.opts, semantic_inputs(run.opts)), {"stage": "R1"}, "R1",
                                {"spec": fake.digest()})
            self.assertEqual((row["disposition"], row["why"]), ("spec_incomplete", "the plan is empty"))


class Limits(Base):
    """Failures, infrastructure retries and unknown outcomes: persistent, never resent."""

    def test_failures_are_counted_and_kept_across_restarts(self):
        with rworld(kind="review", property_attempts=2) as (run, ledger, fake, persist):
            bad = answer(problems=["the answer quotes words the law does not have"])
            script(fake, L[1], bad, bad)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_failed")
            self.assertIn(L[1], br.work(run, ledger)["review"])
            fresh = reload(run, ledger)
            self.assertEqual(fresh.review_states[L[1]]["property_failures"], 1)
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "spec_failed")
            self.assertNotIn(L[1], br.work(fresh, ledger)["review"])
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "held")
            self.assertEqual(len(fake.sends), 2)
            self.assertEqual(br.route_holds(fresh, ledger, []), [L[1]])

    def test_infrastructure_retries_are_bounded_beyond_the_first(self):
        with rworld(kind="review", infra_attempts=2) as (run, ledger, fake, persist):
            script(fake, L[1], "not_executed", "not_executed", "not_executed", CLEAR)
            for _ in range(3):
                self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(run.review_states[L[1]].get("property_failures", 0), 0)
            self.assertNotIn(L[1], br.work(run, ledger)["review"])
            self.assertEqual(br.route_holds(run, ledger, []), [L[1]])

    def test_an_unknown_outcome_is_never_resent(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], "unknown", CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(review(run, ledger, L[1], persist), "unreconciled")
            self.assertEqual(len(fake.sends), 1)
            self.assertTrue(br.transition_refusals(jsonl.read_json(run.state_file, {}), run.dir))
            self.assertIn("no known outcome", br.hold_reason(run, L[1], br.own_status(run, ledger, L[1])))

    def test_a_wrong_model_stops_every_call_of_the_run(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], "wrong_model")
            script(fake, L[2], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "stopped")
            fresh = reload(run, ledger)
            self.assertEqual(review(fresh, ledger, L[2], persist_of(fresh, ledger)), "stopped")
            self.assertEqual(len(fake.sends), 1)
            self.assertTrue(any("stopped run-wide" in x for x in br.transition_refusals({}, run.dir)))
            op = fresh.review_states[L[1]]["spec_op"]
            self.assertEqual(br.read_ops(fresh)[op]["state"], "wrong_model")         # settled and unusable

    def test_a_budget_pause_propagates_and_judges_nothing(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], BudgetPaused("the review role's limit is reached"), CLEAR)
            with self.assertRaises(BudgetPaused):
                review(run, ledger, L[1], persist)
            st = jsonl.read_json(run.state_file, {})["review_states"][L[1]]
            self.assertEqual((st.get("last"), st.get("infra_failures", 0), st.get("property_failures", 0)), (None, 0, 0))
            self.assertEqual(br.read_ops(run)[st["spec_op"]]["state"], "not_executed")
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")


class Resume(Base):
    """A review stopped after each commit equals one that was not, except a call with no known outcome."""

    def test_each_stop_point(self):
        for k in (1, 2):
            with self.subTest(stop_after_persist=k), rworld(kind="review") as (run, ledger, fake, persist):
                script(fake, L[1], CLEAR, CLEAR)
                n = {"i": 0}

                def stopping():
                    n["i"] += 1
                    persist()
                    if n["i"] == k:
                        raise Crash()
                try:
                    review(run, ledger, L[1], stopping)
                except Crash:
                    pass
                fresh = reload(run, ledger)
                if k == 1:                                                           # the attempt committed, the call never made
                    self.assertEqual(len(fake.sends), 0)
                    self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "spec_clear")
                    self.assertEqual(len(fake.sends), 1)
                    continue
                self.assertEqual(br.own_status(fresh, ledger, L[1])["class"], "spec_clear")
                self.assertEqual(len(fake.sends), 1)

    def test_an_answer_stored_before_its_row_is_adopted_not_asked_again(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR, CLEAR)
            with mock.patch.object(br, "emit", side_effect=Crash()):
                with self.assertRaises(Crash):
                    review(run, ledger, L[1], persist)
            fresh = reload(run, ledger)
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "spec_clear")
            self.assertEqual(len(fake.sends), 1)
            self.assertEqual(fresh.review_states[L[1]]["spec_calls"], 1)


@contextmanager
def labelled(first: dict | None = None, **cfg):
    """The label repair world (five laws, a synthetic dataset), in a labels stage of a run that
    requires the review, its training-data table written from the fixed set as the launch writes it
    (L-2 has no recording: no training data), every law with a node reviewed on the library as it is
    (`first`: a law's answer other than clear)."""
    fake = fake_reviewer.install()
    with repairing(outputs={"record.jsonl": rec5(), "lean.diff": DIFF5}) as (run, ledger, training, by_id):
        training_data.ensure(run.dir, list(L.values()), training.fixed)
        stage(run, "labels", **cfg)
        persist = persist_of(run, ledger)
        for law in (L[1], L[2], L[3], L[5]):
            script(fake, law, (first or {}).get(law, CLEAR))
            review(run, ledger, law, persist)
        yield run, ledger, training, by_id, fake, persist


def rec5() -> str:
    return json.dumps({k: v for k, v in node_rec(N[5]).items() if k != "segmentation"})


def label_repair_of(run, ledger, training, by_id):
    return label_repair.repair_law(run, ledger, training, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology),
                                   GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], [])


def fix5(run_, txn, law, evidence):
    """A repair session that rewrites the rule of L-5 (its mark v1 → v2)."""
    return [cand.Change("node", N[5], node_rec(N[5]), files("node", N[5], "v2"))]


class LabelRepair(Base):
    """The review check runs again inside every label repair's candidate (H-B)."""

    def test_a_label_repair_keeping_its_review_is_accepted_in_one_commit(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            script(fake, L[5], CLEAR)
            set_verdict(training, "r5a", N[5], "compliant"); set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(label_repair_of(run, ledger, training, by_id), "committed")
            self.assertEqual(ledger.entries[L[5]].state, "accepted")
            s = br.own_status(run, ledger, L[5])
            self.assertEqual((s["ok"], s["class"]), (True, "spec_clear"))
            self.assertIn("candidate", s["row"]["where"])
            self.assertEqual(fake.sends[-1][1], ((N[5], "v2"),))
            snap = jsonl.read_json(run.state_file, {})
            self.assertEqual(snap["review_states"][L[5]]["certificate"]["row"], br.row_sha(s["row"]))

    def test_a_label_repair_that_makes_a_finding_is_rolled_back_and_counted(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            script(fake, L[5], finds)
            rows = live_rows(run)
            set_verdict(training, "r5a", N[5], "compliant"); set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(label_repair_of(run, ledger, training, by_id), "rolled_back")
            st = run.label_states[L[5]]
            self.assertTrue(any(f["check"] == "review_non_regression" for f in st["last_repair"]["failed"]))
            self.assertEqual(live_rows(run), rows)                                   # nothing of the candidate published
            self.assertTrue(br.own_status(run, ledger, L[5])["ok"])
            self.assertEqual(len(br.read_ops(run)), 5)                                # the paid call stays recorded

    def test_a_reader_without_a_credential_is_not_reviewed_there(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            run.accepted_nodes[N[1]]["compositions"] = COMPOSES_5
            run.review_states.pop(L[1])                                               # L-1: never reviewed
            persist()
            script(fake, L[5], CLEAR)
            set_verdict(training, "r5a", N[5], "compliant"); set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(label_repair_of(run, ledger, training, by_id), "committed")
            self.assertNotIn(L[1], [s[0] for s in fake.sends[4:]])
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "not_run")

    def test_rows_of_a_rolled_back_candidate_copied_into_the_run_are_nothing(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            script(fake, L[5], finds)
            set_verdict(training, "r5a", N[5], "compliant"); set_verdict(training, "r5b", N[5], "violated")
            label_repair_of(run, ledger, training, by_id)
            staged = sorted(run.dir.glob("iter-*/candidate/*/review_evidence.jsonl"))
            self.assertTrue(staged)
            before = br.own_status(run, ledger, L[5])
            (run.dir / br.EVIDENCE_FILE).write_bytes(staged[-1].read_bytes())
            self.assertEqual(br.own_status(run, ledger, L[5])["row"], before["row"])


class Transitions(unittest.TestCase):
    """The stage commands on a synthetic repository: G → R → L → R → G allowed, G → L refused,
    review refused under `none`, and no transition while a call's outcome is unknown."""

    def setUp(self):
        from scripts.tests import test_s24_a2_stage as s24
        self.s24 = s24

    @contextmanager
    def required_world(self):
        s24 = self.s24
        fake_reviewer.install()
        with s24.world() as w:
            rows = stages.read_stages(w.rd)
            rows[0]["acceptance_policy"] = policy()
            (w.rd / stages.STAGES_FILE).write_text(json.dumps(rows[0]) + "\n")
            s24.fake_export("r")
            yield w

    def step(self, w, kind, frm, t):
        from harness.tools import stage as stage_tool
        rec = stage_tool.enter("r", kind, frm, t)
        self.assertEqual(rec["status"], "exported")
        stage_tool.confirm("r", t, w.push())
        return rec["to"]

    def test_the_table(self):
        s24 = self.s24
        from harness.tools import stage as stage_tool
        with self.required_world() as w:
            before = s24.tree_bytes(w.root)
            with self.assertRaises(SystemExit) as e:
                stage_tool.enter("r", "labels", "G0", "tx")
            self.assertIn(stages.LABELS_REFUSAL, str(e.exception))
            self.assertEqual(s24.tree_bytes(w.root), before)
            r1 = self.step(w, "review", "G0", "t1")
            l1 = self.step(w, "labels", r1, "t2")
            r2 = self.step(w, "review", l1, "t3")
            g1 = self.step(w, "generation", r2, "t4")
            self.assertEqual((r1, l1, r2, g1), ("R0", "L0", "R1", "G1"))

    def test_refusals_before_anything_is_written(self):
        s24 = self.s24
        from harness.tools import stage as stage_tool
        with s24.world() as w:                                                       # an old policy: `review: none`
            before = s24.tree_bytes(w.root)
            with self.assertRaises(SystemExit) as e:
                stage_tool.enter("r", "review", "G0", "t1")
            self.assertIn(stages.REVIEW_REFUSAL, str(e.exception))
            self.assertEqual(s24.tree_bytes(w.root), before)
        with self.required_world() as w:
            fake_reviewer.install("fake-v2")
            before = s24.tree_bytes(w.root)
            with self.assertRaises(SystemExit) as e:
                stage_tool.enter("r", "review", "G0", "t1")
            self.assertIn("another implementation", str(e.exception))
            self.assertEqual(s24.tree_bytes(w.root), before)
        with self.required_world() as w:
            f = w.rd / "iter-001" / br.OPERATIONS_FILE
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(json.dumps({"op": "stage:G0:A:1|A|s0", "event": "open", "law": "A", "request_sha": "x"}) + "\n")
            from harness.phases import label_check
            label_check.freeze(w.rd)
            s24.fake_export("r")
            before = s24.tree_bytes(w.root)
            with self.assertRaises(SystemExit) as e:
                stage_tool.enter("r", "review", "G0", "t1")
            self.assertIn("no known outcome", str(e.exception))
            self.assertEqual(s24.tree_bytes(w.root), before)


if __name__ == "__main__":
    unittest.main()
