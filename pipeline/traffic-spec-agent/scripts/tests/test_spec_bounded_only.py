"""`bounded` is the only coverage policy a new run takes; `strict` is read and replayed for the runs
that fixed it, and a strict run moves to `bounded` only at its first review entry, with the operator's
authorization recorded in the new stage and the transition record.

- A new run without a policy is bounded; a new run asking for strict is refused, nothing written.
- The first review entry of a strict run: refused without an authorization; with one, the new stage is
  bounded and records the policy left, the policy entered and the authorization, the closing stage's
  record unchanged; refused when a reviewer is fixed or a review row, operation or state exists.
- A bounded run's entry takes no authorization and records no migration; a strict run whose review
  exists keeps strict.
- The run's saved options, which still name strict, pass against the migrated stage; another change
  of the coverage is refused.
- `disposition` under bounded, a historical strict row replayed, the repair goal under bounded."""
import json
import unittest
from dataclasses import replace
from pathlib import Path
from unittest import mock

from harness import loop
from harness.phases import behaviour_review as br
from harness.phases import spec_checks as K
from harness.store import paths, stages
from harness.store.state import Options, stage_policy_refusal
from harness.tools import stage
from scripts.tests import fake_reviewer
from scripts.tests import test_s24_a2_stage as a2
from scripts.tests.test_review_handover import required_policy, unfixed_policy
from scripts.tests.test_recovery import Fixture
from scripts.tests.test_split_handoff import SPLIT, split_world

BASIS = "operator decision 2026-11-30: strict retired, bounded the only policy"


def strict_unfixed() -> dict:
    pol = unfixed_policy()
    return {**pol, "review_config": {**pol["review_config"], "coverage": "strict"}}


def strict_fixed() -> dict:
    pol = required_policy()
    return {**pol, "review_config": {**pol["review_config"], "coverage": "strict"}}


class NewRun(unittest.TestCase):

    def test_a_new_run_without_a_policy_is_bounded(self):
        self.assertEqual(br.DEFAULT_COVERAGE, "bounded")
        self.assertEqual(br.config_of({})["coverage"], "bounded")
        self.assertIsNone(br.new_run_coverage_refusal({}))
        self.assertEqual(Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r")).review_coverage, "bounded")
        w = split_world()
        with Fixture(w, staged=True, **SPLIT) as f:
            f.drive(1, label_deferred=True)
            (g0,) = stages.read_stages(paths.RESULTS / "r")
            self.assertEqual(g0["acceptance_policy"]["review_config"]["coverage"], "bounded")
            self.assertNotIn("coverage_migration", g0["acceptance_policy"]["review_config"])

    def test_a_new_run_asking_for_strict_is_refused(self):
        self.assertIn("retired", br.new_run_coverage_refusal({"review_coverage": "strict"}))
        w = split_world()
        with Fixture(w, staged=True, **SPLIT) as f:
            with self.assertRaises(SystemExit) as e:
                loop.run_loop(f.options(label_deferred=True, review_coverage="strict"))
            self.assertIn("the coverage policy `strict` is retired", str(e.exception))
            self.assertIn("nothing of this run was rewritten", str(e.exception))
            self.assertFalse((paths.RESULTS / "r").exists())
            self.assertEqual(dict(w.calls), {})

    def test_the_command_line_gives_a_new_run_bounded(self):
        from harness.__main__ import Cli
        got = {}

        def fake_loop(opts):
            got["coverage"] = opts.review_coverage
            return {"status": "complete"}
        with mock.patch.object(loop, "run_loop", fake_loop), mock.patch.object(paths, "run_dir", lambda r: Path("/nonexistent-run") / r):
            Cli().loop("new-run", label_deferred=True, label_repair=True)
        self.assertEqual(got["coverage"], "bounded")


class Migration(unittest.TestCase):

    def setUp(self):
        fake_reviewer.install()
        self.addCleanup(fake_reviewer.install)

    def world(self, w, pol):
        rows = stages.read_stages(w.rd)
        rows[0]["acceptance_policy"] = pol
        (w.rd / stages.STAGES_FILE).write_text(json.dumps(rows[0]) + "\n")
        saved = json.loads((w.rd / "options.json").read_text())                   # the options the run was saved with
        (w.rd / "options.json").write_text(json.dumps({**saved, "review_coverage": pol["review_config"]["coverage"]}))
        a2.fake_export("r")

    def refused(self, w, why, **kw):
        before = a2.tree_bytes(w.root)
        with self.assertRaises(SystemExit) as e:
            stage.enter("r", "review", "G0", "t1", reviewer="fake", **kw)
        self.assertIn(why, str(e.exception))
        self.assertEqual(a2.tree_bytes(w.root), before)                              # nothing written
        return str(e.exception)

    def test_the_first_entry_of_a_strict_run_moves_it_to_bounded(self):
        with a2.world() as w:
            self.world(w, strict_unfixed())
            g0_before = (w.rd / stages.STAGES_FILE).read_text().splitlines()[0]
            rec = stage.enter("r", "review", "G0", "t1", reviewer="fake", coverage_authorization=BASIS)
            want = {"from": "strict", "to": "bounded", "authorization": BASIS}
            self.assertEqual(rec["coverage_migration"], want)
            cfg = rec["rows"][1]["acceptance_policy"]["review_config"]
            self.assertEqual((cfg["coverage"], cfg["coverage_migration"], cfg["reviewer"]), ("bounded", want, "fake"))
            self.assertEqual(br.config_defects(cfg), [])
            lines = (w.rd / stages.STAGES_FILE).read_text().splitlines()
            self.assertEqual(lines[0], g0_before)                                    # G0's record as it was
            self.assertEqual(json.loads(lines[0])["acceptance_policy"]["review_config"]["coverage"], "strict")
            r1 = stages.active_stage(w.rd)
            self.assertEqual(r1["acceptance_policy"]["review_config"]["coverage"], "bounded")
            self.assertEqual(json.loads((w.rd / stages.TRANSITION_FILE).read_text())["coverage_migration"], want)
            # the run's saved options still name strict: they are its options from before the migration
            opts = stage._options("r")
            self.assertEqual(opts.review_coverage, "strict")
            self.assertIsNone(stage_policy_refusal(r1, replace(opts, review_stage=True, label_repair=True)))
            self.assertIsNone(stage_policy_refusal(r1, replace(opts, review_stage=True, label_repair=True, review_coverage="bounded")))

    def test_without_the_authorization_the_first_entry_is_refused(self):
        with a2.world() as w:
            self.world(w, strict_unfixed())
            text = self.refused(w, "the run's coverage policy `strict` is retired")
            self.assertIn("--coverage-authorization", text)

    def test_the_migration_is_refused_once_the_review_exists(self):
        cases = {
            "the reviewer fixed": (lambda w: self.world(w, strict_fixed()), "fixed the reviewer `fake` already"),
            "a review row": (lambda w: self.held(w, w.rd / br.EVIDENCE_FILE, {"schema": br.SCHEMA, "law": "A"}), "the run holds review rows"),
            "a review operation": (lambda w: self.held(w, w.rd / "iter-001" / br.OPERATIONS_FILE, {"op": "x", "event": "open"},
                                                       {"op": "x", "event": "outcome", "state": "answered"}),
                                   "the run holds review operations"),
            "a review state": (lambda w: self.state(w, {"A": {"last": {"row": "x"}}}), "the run's snapshot holds review states"),
        }
        for name, (make, why) in cases.items():
            with self.subTest(name), a2.world() as w:
                self.world(w, strict_unfixed())
                make(w)
                text = self.refused(w, why, coverage_authorization=BASIS)
                self.assertIn("is moved only at its first review entry", text)

    def test_a_strict_run_whose_review_exists_keeps_strict(self):
        with a2.world() as w:
            self.world(w, strict_fixed())
            rec = stage.enter("r", "review", "G0", "t1")
            cfg = rec["rows"][1]["acceptance_policy"]["review_config"]
            self.assertEqual(cfg["coverage"], "strict")
            self.assertNotIn("coverage_migration", cfg)
            self.assertNotIn("coverage_migration", rec)

    def test_a_bounded_run_takes_no_authorization(self):
        with a2.world() as w:
            self.world(w, unfixed_policy())
            self.refused(w, "--coverage-authorization moves a run under a retired coverage policy", coverage_authorization=BASIS)
        with a2.world() as w:
            self.world(w, unfixed_policy())
            rec = stage.enter("r", "review", "G0", "t1", reviewer="fake")
            cfg = rec["rows"][1]["acceptance_policy"]["review_config"]
            self.assertEqual(cfg["coverage"], "bounded")
            self.assertNotIn("coverage_migration", cfg)
            self.assertNotIn("coverage_migration", rec)

    def test_the_rule_as_a_function(self):
        held, first = ["a review row"], ["the gate digest changed"]
        pol = strict_unfixed()
        self.assertIn("the run's coverage policy `strict` is retired", stage.coverage_entry(pol, "review", [], [], None)[2][0])
        self.assertTrue(stage.coverage_entry(pol, "review", [], first, BASIS)[2])     # not a first entry: no migration
        self.assertEqual(stage.coverage_entry(pol, "review", held, held, None), (pol, None, []))
        self.assertTrue(stage.coverage_entry(pol, "review", held, held, BASIS)[2])
        new, mig, bad = stage.coverage_entry(pol, "review", [], [], BASIS)
        self.assertEqual((bad, mig["to"], new["review_config"]["coverage"]), ([], "bounded", "bounded"))
        self.assertEqual(pol["review_config"]["coverage"], "strict")                  # the closing stage's policy untouched
        self.assertTrue(stage.coverage_entry(pol, "labels", [], [], BASIS)[2])

    def held(self, w, f, *rows):
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text("".join(json.dumps(r) + "\n" for r in rows))
        a2.fake_export("r")

    def state(self, w, review_states):
        snap = json.loads((w.rd / "state.json").read_text())
        snap["review_states"] = review_states
        (w.rd / "state.json").write_text(json.dumps(snap))
        from harness.phases import label_check
        label_check.freeze(w.rd)
        a2.fake_export("r")


class SavedOptions(unittest.TestCase):
    """The coverage stays fixed for the run's life: only the policy a recorded migration left is read
    as the options from before it."""

    def test_only_the_recorded_migration_is_tolerated(self):
        fake_reviewer.install()
        migrated = br.migrate_coverage(strict_fixed()["review_config"], BASIS)
        opts = Options(run_id="t", laws=Path("l"), ontology=Path("o"), reading=Path("r"), label_repair=True, review_stage=True,
                       behaviour_reviewer="fake", review_coverage="strict")
        row = {"stage_id": "R1", "acceptance_policy": {**required_policy(), "review_config": migrated}}
        self.assertIsNone(stage_policy_refusal(row, opts))
        plain = {"stage_id": "R1", "acceptance_policy": required_policy()}               # bounded from the start
        self.assertRegex(stage_policy_refusal(plain, opts) or "", "fixed for its life")
        strict = {"stage_id": "R1", "acceptance_policy": strict_fixed()}
        self.assertRegex(stage_policy_refusal(strict, replace(opts, review_coverage="bounded")) or "", "fixed for its life")
        self.assertIsNone(stage_policy_refusal(strict, opts))

    def test_a_malformed_migration_is_a_defect(self):
        cfg = br.migrate_coverage(strict_fixed()["review_config"], BASIS)
        for bad in ({**cfg["coverage_migration"], "authorization": " "}, {**cfg["coverage_migration"], "from": "bounded"},
                    {**cfg["coverage_migration"], "to": "strict"}, "strict"):
            with self.subTest(bad=bad):
                self.assertTrue(br.config_defects({**cfg, "coverage_migration": bad}))
        with self.assertRaises(ValueError):
            br.migrate_coverage(required_policy()["review_config"], BASIS)                # nothing to migrate
        with self.assertRaises(ValueError):
            br.migrate_coverage(strict_fixed()["review_config"], "  ")


def hole(kind="cannot_rate", **kw):
    return {"kind": kind, "at": ["law", 0, 4], "reason": "the shown material does not decide it", "key": f"k-{kind}", **kw}


class Disposition(unittest.TestCase):

    def test_bounded_needs_an_assessment_and_only_bounded_holes(self):
        for h in (hole(), hole("ungrounded"), {"kind": "conditional_difference", "at": None, "bound_to": "o1", "reason": "open"},
                  {"kind": "conditional_difference", "at": ["law", 0, 4], "reason": "open"}):
            with self.subTest(h=h):
                self.assertEqual(K.disposition([], {"findings": [], "holes": [h], "assessed": 1}, "bounded"), "spec_conditional")
                self.assertEqual(K.disposition([], {"findings": [], "holes": [h], "assessed": 0}, "bounded"), "spec_incomplete")

    def test_a_gap_or_an_inconsistent_premise_is_incomplete(self):
        for h in (hole("gap"), hole(K.INCONSISTENT_HOLE), hole(at=None), hole(reason=" "),
                  {"kind": "conditional_difference", "at": None, "reason": "open"}):
            with self.subTest(h=h):
                self.assertEqual(K.disposition([], {"findings": [], "holes": [hole(), h], "assessed": 3}, "bounded"), "spec_incomplete")

    def test_empty_or_failed_answers_are_never_conditional(self):
        self.assertEqual(K.disposition(["the answer is no JSON object"], None, "bounded"), "spec_failed")
        self.assertEqual(K.disposition(["a quote is not in the law"], {"findings": [], "holes": [hole()], "assessed": 1}, "bounded"),
                         "spec_failed")
        self.assertEqual(K.disposition([], None, "bounded"), "spec_failed")
        self.assertEqual(K.disposition([], {"findings": [], "holes": [hole()], "assessed": 0}, "bounded"), "spec_incomplete")

    def test_a_historical_strict_row_replays_as_it_was(self):
        derived = {"findings": [], "holes": [hole(), hole("ungrounded")], "assessed": 4}
        self.assertTrue(all(K.bounded_hole(h) for h in derived["holes"]))
        self.assertEqual(K.disposition([], derived, "strict"), "spec_incomplete")
        self.assertEqual(K.disposition([], derived, "bounded"), "spec_conditional")
        self.assertIn("strict", br.COVERAGE_POLICIES)
        self.assertEqual(br.config_defects({**required_policy()["review_config"], "coverage": "strict"}), [])


class RepairGoal(unittest.TestCase):

    def row(self, disposition, holes, policy="bounded", findings=()):
        return {"disposition": disposition, "holes": list(holes), "policy": policy, "problems": [], "findings": list(findings)}

    def test_bounded_accepts_s_conditional_and_refuses_a_new_hole(self):
        was = {"class": "spec_finding", "row": self.row("spec_finding", [hole()], findings=[{"key": "f1"}])}
        ok, why = br.repair_goal(was, self.row("spec_conditional", [hole()]))
        self.assertTrue(ok, why)
        became = dict(self.row("spec_conditional", [hole()]),   # the finding became a hole on the part the candidate changed
                      recheck={"regressions": [{"entry": "hole", **hole("ungrounded"), "location": {"rule": "N", "path": "obl"}}]})
        ok, why = br.repair_goal(was, became)
        self.assertFalse(ok)
        self.assertIn("new findings or holes", why)
        self.assertFalse(br.repair_goal(was, self.row("spec_conditional", [hole()], policy="strict"))[0])
        self.assertTrue(br.repair_goal(was, self.row("spec_clear", []))[0])


if __name__ == "__main__":
    unittest.main()
