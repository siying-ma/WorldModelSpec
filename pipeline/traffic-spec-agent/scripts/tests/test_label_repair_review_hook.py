"""The ordinary label repair in a run that requires the review: a law with training data, label
evidence to repair and no review finding is repaired on the label line (`review_repair.line_of`),
shown no finding, and its candidate is reviewed again by the review hook (`behaviour_review.review_hook`,
H-B) for the target and every law it reaches that holds a credential or a finding result; a
regression there keeps the candidate from being committed, and a candidate whose review is carried
unchanged is kept on its label progress alone.

The world is the review stage's label repair world (`test_behaviour_review_stage.labelled`): the
library, the candidate, the label check, the ledger, the routing and the review hook are the real
ones; the reviewer is the scripted S-shaped stand-in, whose request is the marks of the rules in the
law's plan closure."""
import json
import unittest
from pathlib import Path
from unittest import mock

from harness.model import nodeid
from harness.phases import behaviour_review as br
from harness.phases import label_repair, review_repair
from harness.store.gaps import GapLedger
from scripts.tests.test_behaviour_review_stage import COMPOSES_5, finds, labelled, live_rows, review, script
from scripts.tests.test_candidate import Base, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import set_verdict
from scripts.tests.fake_reviewer import CLEAR

RULE5 = nodeid.rule_path(N[5])
#: A Lean change of L-5's rule that leaves its mark, and so the review's request, as it was.
SAME_MARK = f"--- {RULE5}\n+++ {RULE5}\n@@ -3 +3,2 @@\n -- v1\n+-- a comment\n"


def fix_labels(training) -> None:
    set_verdict(training, "r5a", N[5], "compliant")
    set_verdict(training, "r5b", N[5], "violated")


def repair(run, ledger, training, by_id, to_user=None):
    return label_repair.repair_law(run, ledger, training, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology),
                                   GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user if to_user is not None else [])


def with_reader(run, ledger, fake, persist) -> None:
    """L-1 composes L-5's node and holds a clean credential on that plan closure."""
    run.accepted_nodes[N[1]]["compositions"] = COMPOSES_5
    persist()
    script(fake, L[1], CLEAR)
    review(run, ledger, L[1], persist)


class LabelLine(Base):

    def test_a_clean_law_with_label_evidence_is_on_the_label_line(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            self.assertEqual(br.own_status(run, ledger, L[5])["class"], "spec_clear")
            self.assertEqual(run.label_states[L[5]]["state"], "awaiting_label_repair")
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "label")
            self.assertIn(L[5], label_repair.awaiting(run, ledger))

    def test_the_target_and_an_affected_reader_are_reviewed_again(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            with_reader(run, ledger, fake, persist)
            self.assertTrue(br.own_status(run, ledger, L[1])["ok"])
            sent = len(fake.sends)
            script(fake, L[5], CLEAR); script(fake, L[1], CLEAR)
            fix_labels(training)
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, to_user), "committed")
            new = fake.sends[sent:]
            self.assertEqual(sorted(s[0] for s in new), [L[1], L[5]])             # the target and the reader, once each
            ops = set(br.read_ops(run))
            self.assertTrue({br.op_id(f"repair:{L[5]}:label:1", law) for law in (L[1], L[5])} <= ops, ops)   # under the attempt's initiator
            self.assertTrue(all(dict(s[1]).get(N[5]) == "v2" for s in new))      # on the candidate's rules
            for law in (L[1], L[5]):
                s = br.own_status(run, ledger, law)
                self.assertEqual((s["ok"], s["class"]), (True, "spec_clear"), law)
                self.assertIn("candidate", s["row"]["where"])
            self.assertEqual(ledger.entries[L[5]].state, "accepted")
            prompt = next(run.dir.glob(f"iter-*/label_repair/{L[5]}/repair-01/prompt.md")).read_text()
            self.assertNotIn("## Review findings", prompt)
            self.assertNotIn("## Label evidence and review findings together", prompt)
            self.assertTrue(any("label repair kept (goal met)" in x for x in to_user), to_user)

    def test_a_new_finding_on_the_target_or_a_reader_is_not_kept(self):
        for who in (L[5], L[1]):
            with self.subTest(finding_on=who), labelled() as (run, ledger, training, by_id, fake, persist):
                with_reader(run, ledger, fake, persist)
                rows = live_rows(run)
                before = (label_repair.paths.LIBRARY / RULE5).read_text()
                script(fake, L[5], finds if who == L[5] else CLEAR)
                script(fake, L[1], finds if who == L[1] else CLEAR)
                fix_labels(training)                                              # the label goal is met all the same
                self.assertEqual(repair(run, ledger, training, by_id), "rolled_back")
                st = run.label_states[L[5]]
                failed = [f for f in st["last_repair"]["failed"] if f["check"] == "review_non_regression"]
                self.assertEqual([f["subject"] for f in failed], [who])
                self.assertEqual(st["repairs"], 1)
                self.assertEqual(live_rows(run), rows)                            # nothing of the candidate published
                self.assertEqual((label_repair.paths.LIBRARY / RULE5).read_text(), before)
                for law in (L[1], L[5]):
                    self.assertEqual(br.own_status(run, ledger, law)["class"], "spec_clear", law)
                self.assertNotEqual(ledger.entries[L[5]].state, "accepted")

    def test_a_carried_review_is_kept_on_label_progress(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            sent = len(fake.sends)
            fix_labels(training)
            with mock.patch.object(label_repair.session, "run", _writes(
                    {"record.jsonl": json.dumps({k: v for k, v in node_rec(N[5]).items() if k != "segmentation"}),
                     "lean.diff": SAME_MARK})):
                self.assertEqual(repair(run, ledger, training, by_id), "committed")
            self.assertEqual(len(fake.sends), sent)                               # the request unchanged: no call
            s = br.own_status(run, ledger, L[5])
            self.assertEqual((s["ok"], s["class"], s["row"]["kind"]), (True, "spec_clear", "carried"))
            self.assertIn("a comment", (label_repair.paths.LIBRARY / RULE5).read_text())
            self.assertEqual((run.label_states[L[5]]["outcome"], ledger.entries[L[5]].state), ("aligned", "accepted"))

    def test_a_carried_review_without_label_progress_is_not_kept(self):
        with labelled() as (run, ledger, training, by_id, fake, persist):
            with mock.patch.object(label_repair.session, "run", _writes(
                    {"record.jsonl": json.dumps({k: v for k, v in node_rec(N[5]).items() if k != "segmentation"}),
                     "lean.diff": SAME_MARK})):
                self.assertEqual(repair(run, ledger, training, by_id), "rolled_back")
            self.assertTrue(any(f["check"] == "label_non_regression" for f in run.label_states[L[5]]["last_repair"]["failed"]))


def _writes(outputs: dict[str, str]):
    """A repair session that writes `outputs` into its working directory."""
    def run(prompt, cwd=None, out_dir=None, label="session", **_k):
        if "label_repair" in Path(cwd).parts:
            for name, text in outputs.items():
                (Path(cwd) / name).write_text(text, encoding="utf-8")
    return run


if __name__ == "__main__":
    unittest.main()
