"""Where a run under `review: required` reads its frozen training-data table: an estimate of the label
work (what is pending, for a stop's reason or the next stage) made before the run's first labels launch
wrote the table stands on the review alone; a label check, a label repair and an acceptance need the
table written and verified, and are refused by the harness otherwise, never read as a law without
training data; a table written and not verifying is refused to an estimate as well. The run's summary
records the table's definition and digest. Ordinary label repair keeps its own budgets: the review's
budgets neither fund nor bound it.

The world is the review stage's (`rworld`, the scripted S-shaped reviewer); no model, no Lean."""
import json
from dataclasses import replace

from harness import loop
from harness.phases import feedback, label_repair, training_data
from harness.store.ledger import ConceptLedger, NodeLedger
from harness.store.state import DEPENDENCY_POLICY
from scripts.tests.fake_reviewer import CLEAR, answer, finding
from scripts.tests.test_behaviour_review_stage import review, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_training_data import fixed_of


def reviewed(run, ledger, fake, persist, *ks):
    for k in ks:
        script(fake, L[k], CLEAR)
        assert review(run, ledger, L[k], persist) == "spec_clear"


def table(run, with_data=(1,)):
    """The run's table as its first labels launch writes it: laws `with_data` have a plain label."""
    fixed = fixed_of({L[k]: [(f"r{k}", "compliant")] for k in with_data})
    training_data.ensure(run.dir, list(L.values()), fixed)


class Estimate(Base):

    def test_before_the_table_an_estimate_stands_on_the_review(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            reviewed(run, ledger, fake, persist, 1, 2)
            self.assertEqual(sorted(loop.label_ready(run, ledger)), [L[1], L[2]])
            opts = replace(run.opts, label_repair=True, label_stage=True)
            self.assertEqual(loop.label_work(run, opts, ledger), [L[1], L[2]])

    def test_a_written_table_that_does_not_verify_is_refused_to_an_estimate_too(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            reviewed(run, ledger, fake, persist, 1)
            table(run)
            f = run.dir / training_data.TABLE_FILE
            rec = json.loads(f.read_text())
            rec["laws"][L[2]]["has_training_data"] = True
            f.write_text(json.dumps(rec))
            with self.assertRaisesRegex(SystemExit, "estimate of the label work .* missing or invalid"):
                loop.label_ready(run, ledger)


class ReviewStageStop(Base):
    """A review stage with nothing left hands the run to the labels stage when a law awaits its label
    check or the repair of its review findings, both of which that stage does, before its first labels
    launch has written the table as after."""

    def stop(self, run, ledger):
        opts = replace(run.opts, label_repair=True, review_stage=True)
        return loop.stage_pause(run, opts, ledger, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2), {})

    def test_a_finding_law_is_the_labels_stages_work(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            reviewed(run, ledger, fake, persist, 1)
            for k in (2, 3):
                script(fake, L[k], answer(finding("f1")))
                self.assertEqual(review(run, ledger, L[k], persist), "spec_finding")
            status, why = self.stop(run, ledger)
            self.assertEqual(status, "awaiting_labels")
            self.assertIn(f"3 law(s) await the labels stage: {[L[1], L[2], L[3]]}", why)
            self.assertIn(f"2 of them to repair their review findings: {[L[2], L[3]]}", why)
            pending = feedback.pending_lists(run, ledger)
            self.assertEqual((pending["review_repair"], pending["awaiting_review"]), ([L[2], L[3]], []))

    def test_a_stage_whose_every_law_stands_on_findings_still_hands_over(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            for k in (1, 2, 3):
                script(fake, L[k], answer(finding("f1")))
                self.assertEqual(review(run, ledger, L[k], persist), "spec_finding")
            status, why = self.stop(run, ledger)
            self.assertEqual(status, "awaiting_labels")
            self.assertIn("to repair their review findings", why)


class Execution(Base):

    def test_a_label_check_without_the_table_is_refused(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            reviewed(run, ledger, fake, persist, 1, 2)
            for call in (lambda: loop.label_ready(run, ledger, execute=True), lambda: loop.label_route(run, ledger, None, []),
                         lambda: loop.accept_ready(run, replace(run.opts, label_repair=True), ledger, None, []),
                         lambda: loop.require_training_table(run, "a label repair")):
                with self.assertRaises(SystemExit) as e:
                    call()
                self.assertRegex(str(e.exception), "is refused: its training-data table is missing or invalid")
                self.assertIn("nothing is read as a law without training data", str(e.exception))
            self.assertEqual({k: ledger.entries[L[k]].state for k in (1, 2)}, {1: "planned", 2: "planned"})   # nothing accepted
            self.assertEqual(run.label_states.get(L[2]), None)                       # never routed as without training data

    def test_with_the_table_only_a_law_with_training_data_is_checked(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            reviewed(run, ledger, fake, persist, 1, 2)
            table(run, with_data=(1,))
            self.assertEqual(loop.label_ready(run, ledger, execute=True), {L[1]: [N[1]]})
            loop.require_training_table(run, "a label repair")                       # no refusal

    def test_the_table_is_not_read_without_the_review(self):
        """A run with `review: none` reads no training-data table: its label check needs none."""
        with rworld(kind="labels", review="none") as (run, ledger, fake, persist):
            self.assertEqual(sorted(loop.label_ready(run, ledger, execute=True)), [L[1], L[2], L[3]])
            loop.require_training_table(run, "a label repair")

    def test_the_summary_records_the_tables_definition_and_digest(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            cl, nl = ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2)
            feedback.write_feedback(run, ledger, [], [], [], cl, [], [])
            self.assertIsNone(json.loads((run.dir / "summary.json").read_text())["training_data"])
            table(run)
            feedback.write_feedback(run, ledger, [], [], [], cl, [], [])
            got = json.loads((run.dir / "summary.json").read_text())["training_data"]
            rec = json.loads((run.dir / training_data.TABLE_FILE).read_text())
            self.assertEqual(got, {"definition": "harness.phases.training_data.label_definition", "digest": rec["digest"],
                                   "fixed_set": rec["fixed_set"]})


class OrdinaryLabelRepairBudgets(Base):
    """Decision 12's budget check applies to a repairing labels launch under `review: required` only;
    an ordinary label repair stays bounded by its own count limits, whatever the review's budgets."""

    def awaiting(self, run, ledger, law, repairs):
        run.label_states[law] = {"state": "awaiting_label_repair", "nodes": list(ledger.entries[law].nodes), "repairs": repairs}

    def test_review_none_needs_no_review_budget_and_obeys_its_own(self):
        with rworld(kind="labels", review="none") as (run, ledger, fake, persist):
            opts = replace(run.opts, label_repair=True, label_stage=True, label_dataset="d", label_repair_budget=1,
                           label_repair_attempts=2)
            row = {"stage_id": "L1", "launch_kinds": ["labels"],
                   "acceptance_policy": {"label_repair": True, "dependency": DEPENDENCY_POLICY, "review": "none"}}
            self.assertNotRegex(loop.stage_launch_refusal(row, opts) or "", "behaviour_review_budget_usd")
            self.awaiting(run, ledger, L[1], 1)
            self.assertEqual(label_repair.used(run), 1)
            self.assertIn(L[1], label_repair.awaiting(run, ledger))
            self.assertNotIn(L[1], loop.label_work(run, opts, ledger))              # the run-wide count is spent: no repair funded
            self.assertIn(L[1], loop.label_work(run, replace(opts, label_repair_budget=2), ledger))
            self.awaiting(run, ledger, L[1], 2)                                     # its own attempts spent: work, to be held
            self.assertIn(L[1], loop.label_work(run, replace(opts, label_repair_budget=1), ledger))
            cl, nl = ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2)
            self.awaiting(run, ledger, L[1], 1)
            status, why = loop.stage_pause(run, opts, ledger, cl, nl, {})
            self.assertEqual(status, "paused_budget")
            self.assertIn("--label_repair_budget", why)

    def test_the_review_budgets_do_not_fund_a_label_repair(self):
        with rworld(kind="labels", review="none") as (run, ledger, fake, persist):
            self.awaiting(run, ledger, L[1], 1)
            opts = replace(run.opts, label_repair=True, label_stage=True, label_repair_budget=1,
                           behaviour_review_budget_usd=100.0, total_budget_usd=1000.0)
            self.assertNotIn(L[1], loop.label_work(run, opts, ledger))


if __name__ == "__main__":
    import unittest
    unittest.main()
