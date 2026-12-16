"""The first review entry, the one change class that may change the reviewer's files, its billing and
its wiring between stages: allowed only in the transition that first enters a review stage, while the
closing stage fixed no reviewer, the run holds no review row, operation or state, and the gate,
scoring and generated prompt digests, Core and the ontology are unchanged; a prompt among the files
still needs the operator's approval; every other change keeps its refusal. Each condition is shown
refusing alone, on the stage commands' synthetic repository."""
import json
import unittest
from unittest import mock

from harness import loop
from harness.phases import behaviour_review as br
from harness.store import stages
from harness.tools import stage
from scripts.tests import fake_reviewer
from scripts.tests import test_s24_a2_stage as a2
from scripts.tests.test_review_handover import required_policy, unfixed_policy

REVIEWER_FILES = ("harness/phases/behaviour_review.py", "harness/phases/review_spec.py", "harness/store/budget.py",
                  "harness/agents/session.py", "harness/loop.py", "harness/phases/review_schemas/review_spec.schema.json")


class FirstEntry(unittest.TestCase):

    def setUp(self):
        fake_reviewer.install()
        self.addCleanup(fake_reviewer.install)

    def world(self, w, pol=None):
        rows = stages.read_stages(w.rd)
        rows[0]["acceptance_policy"] = pol or unfixed_policy()
        (w.rd / stages.STAGES_FILE).write_text(json.dumps(rows[0]) + "\n")
        a2.fake_export("r")

    def reviewer_code(self, w, files=REVIEWER_FILES):
        for rel in files:
            w.change(rel, "# the reviewer S\n")

    def refused(self, w, why, **kw):
        before = a2.tree_bytes(w.root)
        with self.assertRaises(SystemExit) as e:
            stage.enter("r", "review", "G0", "t1", reviewer="fake", **kw)
        self.assertIn(why, str(e.exception))
        self.assertEqual(a2.tree_bytes(w.root), before)                              # nothing written
        return str(e.exception)

    def approved(self) -> str:
        return stage.prompts_digest(loop.semantic_inputs(stage._options("r")))

    def test_the_first_review_entry_takes_the_reviewers_files(self):
        with a2.world() as w:
            self.world(w)
            self.reviewer_code(w)
            rec = stage.enter("r", "review", "G0", "t1", reviewer="fake")
            opened = rec["rows"][1]
            self.assertEqual({c["path"]: c["class"] for c in opened["changed_files"]}, {f: "first_review" for f in REVIEWER_FILES})
            self.assertEqual(opened["acceptance_policy"]["review_config"]["reviewer"], "fake")

    def test_a_prompt_among_them_still_needs_approval(self):
        with a2.world() as w:
            self.world(w)
            self.reviewer_code(w, REVIEWER_FILES + ("prompts/review_spec.md",))
            self.refused(w, "give --prompts-approved")
            rec = stage.enter("r", "review", "G0", "t1", reviewer="fake", prompts_approved=self.approved())
            self.assertEqual({c["path"]: c["class"] for c in rec["rows"][1]["changed_files"]}["prompts/review_spec.md"], "first_review")

    def test_another_file_keeps_its_refusal(self):
        with a2.world() as w:
            self.world(w)
            self.reviewer_code(w)
            w.change("harness/phases/candidate.py", "# changed\n")
            self.refused(w, "in no class a transition allows: harness/phases/candidate.py")
        with a2.world() as w:
            self.world(w)
            self.reviewer_code(w)
            w.change("harness/model/definitions.py", "# changed\n")
            self.refused(w, "no transition may change: harness/model/definitions.py")

    def test_outside_a_first_review_entry_the_files_are_refused(self):
        with a2.world() as w:                                                        # generation → generation
            self.world(w)
            self.reviewer_code(w, ("harness/phases/behaviour_review.py", "harness/store/budget.py"))
            before = a2.tree_bytes(w.root)
            with self.assertRaises(SystemExit) as e:
                stage.enter("r", "generation", "G0", "t1")
            self.assertIn("no transition may change: harness/phases/behaviour_review.py", str(e.exception))
            self.assertIn("in no class a transition allows: harness/store/budget.py", str(e.exception))
            self.assertIn("it does not enter a review stage", str(e.exception))
            self.assertEqual(a2.tree_bytes(w.root), before)

    def test_each_condition_alone_refuses(self):
        cases = {
            "the reviewer fixed already": (lambda w: self.world(w, required_policy()), None, "fixed the reviewer `fake` already"),
            "a review row": (lambda w: self.held(w, w.rd / br.EVIDENCE_FILE, {"schema": br.SCHEMA, "law": "A"}), None,
                             "the run holds review rows"),
            "a review operation": (lambda w: self.held(w, w.rd / "iter-001" / br.OPERATIONS_FILE, {"op": "x", "event": "open"},
                                                       {"op": "x", "event": "outcome", "state": "answered"}), None,
                                   "the run holds review operations"),
            "a review state": (lambda w: self.state(w, {"A": {"last": {"row": "x"}}}), None, "the run's snapshot holds review states"),
            "the gate digest": (lambda w: w.change("harness/checks/gate.py"), None, "the gate digest changed"),
            "the scoring digest": (lambda w: w.change("recorded/scoring.py"), None, "the scoring digest changed"),
            "the generated prompts": (None, "generated", "the generated prompt digest changed"),
            "the ontology": (lambda w: w.change("ontology/ATOMS.md"), None, "the semantic input `ontology` changed"),
            "Core": (lambda w: w.change("library/TrafficSpec/Core/Extra.lean", "-- x\n"), None, "the semantic input `core` changed"),
        }
        for name, (make, patch, why) in cases.items():
            with self.subTest(name), a2.world() as w:
                self.world(w)
                self.reviewer_code(w, ("harness/phases/behaviour_review.py",))
                if make is not None:
                    make(w)
                ctx = mock.patch.object(loop, "generated_prompts_digest", lambda core: "other") if patch else mock.patch.object(loop, "_GENERATED_DIGESTS", loop._GENERATED_DIGESTS)
                with ctx:
                    text = self.refused(w, why, prompts_approved=self.approved() if patch else None)
                self.assertIn("change only at a run's first review entry", text)
                self.assertIn("harness/phases/behaviour_review.py", text)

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

    def test_the_conditions_as_a_function(self):
        with a2.world() as w:
            self.world(w)
            active = stages.active_stage(w.rd)
            eff, sem = active["effects"], active["semantic"]
            self.assertEqual(stage.first_entry_refusals(w.rd, active, "review", eff, eff, sem, sem), [])
            self.assertTrue(stage.first_entry_refusals(w.rd, active, "labels", eff, eff, sem, sem))
            got = {c["path"]: c["class"] for c in stage.classify({}, {"harness/loop.py": "x", "harness/tools/split.py": "y"}, eff, eff,
                                                                 False, first_entry=True)}
            self.assertEqual(got, {"harness/loop.py": "first_review", "harness/tools/split.py": "forbidden"})
            got = {c["path"]: c["class"] for c in stage.classify({}, {"harness/loop.py": "x", "harness/phases/spec_checks.py": "y"}, eff,
                                                                 eff, False)}
            self.assertEqual(got, {"harness/loop.py": "unclassified", "harness/phases/spec_checks.py": "forbidden"})

    def test_the_first_entry_files_are_the_approved_set(self):
        reviewer = {"harness/phases/behaviour_review.py", "harness/phases/review_spec.py", "harness/phases/spec_render.py",
                    "harness/phases/spec_checks.py", "prompts/review_spec.md", "harness/model/operator_readings.py"}
        billing = {"harness/store/budget.py", "harness/agents/session.py", "harness/agents/openai_runner.py"}
        wiring = {f"harness/{p}" for p in ("loop.py", "__main__.py", "phases/feedback.py", "phases/label_repair.py",
                                            "phases/review_repair.py", "phases/review_schema.py", "phases/training_data.py")}
        self.assertEqual(stage.FIRST_REVIEW_FILES, reviewer | billing | wiring)
        self.assertEqual(stage.FIRST_REVIEW_DIRS, ("harness/phases/review_schemas/",))
        self.assertTrue(reviewer | {"harness/phases/review_schemas/review_spec.schema.json"} <= stage.FORBIDDEN_FILES)
        eff = {}
        got = {c["path"]: c["class"] for c in stage.classify({}, {"harness/phases/training_data.py": "x"}, eff, eff, False, first_entry=True)}
        self.assertEqual(got, {"harness/phases/training_data.py": "first_review"})
        got = {c["path"]: c["class"] for c in stage.classify({}, {"harness/phases/training_data.py": "x"}, eff, eff, False)}
        self.assertEqual(got, {"harness/phases/training_data.py": "unclassified"})


if __name__ == "__main__":
    unittest.main()
