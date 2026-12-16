"""What a law planned again inside its repair's candidate is shown, and how a repair's records reuse
the catalogue of declared-fact ids.

A law-level repair that withdraws its law with kind `plan` hands the law to a plan session in the
same candidate. That session is shown what the repair was shown: the law's state and repair goal, its
label evidence on the label and joint lines, its review findings (each with its behaviour difference)
on the joint and review lines, and why the repair withdrew; an ordinary plan session is shown none of
it. A repair's record (or a re-plan's) that reuses a catalogued id without its meaning takes the
catalogue's meaning, as validation gives a planned record, so the candidate does not refuse it.

The worlds are the label repair's and the review repair's (`repairing`, `reviewed`); the re-plan's
prompt is rendered by the real plan phase (dry run) and the plan then stopped."""
import json
import unittest
from unittest import mock

from harness.model.reading import Reading
from harness.phases import label_repair, plan, review_repair
from scripts.tests.test_candidate import Base, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import DIFF5, repair as label_line_repair, repairing
from scripts.tests.test_review_spec_repair import repair, reviewed, spec_row

SITUATION = "SITUATION-PROBE: the subject proceeds fast past the place the words name"
WHY = "WITHDRAWN-PROBE: the words carry two duties the cut joins"


def found(keys, law):
    """A review row standing on findings, each with its behaviour difference."""
    row = spec_row("spec_finding", keys, law=law)
    for f in row["findings"]:
        f["behaviour_difference"] = {"situation": SITUATION, "words_verdict": "breaks", "rule_verdict": "complies"}
    return row


class Stopped(Exception):
    pass


def capturing(prompts: list):
    """A plan phase that renders the real re-plan prompt (dry run), keeps it, and stops the repair there."""
    real = plan.run_plan

    def run_plan(view, laws, defs, tag="", pending=None, evidence=None, line=None):
        with mock.patch.object(view.opts, "dry_run", True):
            d = real(view, laws, defs, tag=tag, pending=pending, evidence=evidence, line=line)
        prompts.append((d / "prompt.md").read_text(encoding="utf-8"))
        raise ValueError("the re-plan's prompt is kept; the plan stops here")
    return run_plan


def withdraw(nid: str) -> dict[str, str]:
    return {"record.jsonl": json.dumps({"node_id": nid, "withdraw": {"kind": "plan", "missing": WHY}})}


class ReplanEvidence(Base):

    def test_a_review_line_withdrawal_gives_the_replan_its_findings_and_goal(self):
        replans = []
        with reviewed({L[1]: withdraw(N[1])}) as (run, ledger, training, by_id, fake), \
                mock.patch.object(plan, "run_plan", capturing(replans)):
            fake.rows[L[1]] = found(["f1"], L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"
            self.assertEqual(review_repair.line_of(run, ledger, L[1]), "review")
            self.assertEqual(repair(run, ledger, training, by_id, L[1]), "rolled_back")
        self.assertEqual(len(replans), 1)
        text = replans[0]
        self.assertNotIn(plan.NO_LABEL_EVIDENCE, text)
        self.assertIn("## Review findings", text)
        self.assertIn('"key": "f1"', text)
        self.assertIn(SITUATION, text)                                    # the finding's situation
        self.assertIn("Repair goal: the review-only goal", text)          # the repair goal
        self.assertIn(WHY, text)                                          # why the repair withdrew
        self.assertEqual(rules_shown(text), ["11a", "11c"])               # the review line's plan rules only

    def test_a_joint_line_withdrawal_also_keeps_the_label_evidence(self):
        replans = []
        with reviewed({L[5]: withdraw(N[5])}) as (run, ledger, training, by_id, fake), \
                mock.patch.object(plan, "run_plan", capturing(replans)):
            fake.rows[L[5]] = found(["f1", "f2"], L[5])
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "joint")
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
        text = replans[0]
        self.assertIn("\n## Label mismatches", text)                      # the label evidence
        self.assertIn("r5a", text)
        self.assertIn("## Review findings", text)
        self.assertIn('"key": "f2"', text)
        self.assertIn(SITUATION, text)
        self.assertIn("Repair goal: the joint goal", text)
        self.assertIn(WHY, text)
        self.assertNotIn("Source diagnostics", text)                      # never shown to a plan session
        self.assertEqual(rules_shown(text), ["11a", "11b", "11c"])

    def test_an_ordinary_plan_session_sees_neither(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = found(["f1"], L[5])
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "joint")   # a law with both kinds of evidence
            with mock.patch.object(run.opts, "dry_run", True):
                text = (plan.run_plan(run, [by_id[L[5]]], [], tag="plain") / "prompt.md").read_text(encoding="utf-8")
        self.assertIn("\n" + plan.NO_LABEL_EVIDENCE, text)
        for words in ("## Review findings", '"key": "f1"', SITUATION, "## Label mismatches", "Repair goal:", "**The evidence**"):
            self.assertNotIn(words, text)
        self.assertEqual(rules_shown(text), [])                           # no repair rule reaches an ordinary session
        self.assertNotIn("section:repair", text)

    def test_each_repair_line_is_shown_its_own_plan_rules(self):
        with reviewed({}) as (run, ledger, training, by_id, fake), mock.patch.object(run.opts, "dry_run", True):
            for line, rules in (("label", ["11a", "11b"]), ("review", ["11a", "11c"]), ("joint", ["11a", "11b", "11c"])):
                text = (plan.run_plan(run, [by_id[L[5]]], [], tag=f"r-{line}", evidence="## Repair evidence\n\nshown\n",
                                      line=line) / "prompt.md").read_text(encoding="utf-8")
                self.assertEqual(rules_shown(text), rules, line)
                self.assertIn("**The evidence**", text)
                self.assertNotIn("section:repair", text)


def rules_shown(text: str) -> list[str]:
    """The plan template's repair rules a rendered prompt holds, by number."""
    return [r for r in ("11a", "11b", "11c") if f"\n{r}. **" in text]


MEANING = "The way the trace records lies inside a probe district throughout the recording."


class ReusedDeclarations(Base):

    def test_a_reused_id_without_its_meaning_takes_the_catalogues(self):
        rec = {k: v for k, v in node_rec(N[5]).items() if k != "segmentation"}
        rec["assumptions"] = [{"span": "o1", "id": "asm.probe_district"}]           # reused: span and id only
        with repairing(outputs={"record.jsonl": json.dumps(rec), "lean.diff": DIFF5}) as (run, ledger, training, by_id):
            for f in (run.reading_file, run.opts.reading):
                Reading.add_declarations(f, [{"id": "asm.probe_district", "meaning": MEANING}], "test")
            run.accepted_nodes[N[5]]["assumptions"] = [{"span": "o1", "id": "asm.probe_district", "meaning": MEANING}]
            label_line_repair(run, ledger, training, by_id)
            outcome = str((run.label_states[L[5]].get("last_repair") or {}).get("outcome", ""))
            self.assertNotIn("declares `asm.probe_district`", outcome)
            applied = [json.loads(x) for f in run.dir.rglob("changes.jsonl") for x in f.read_text().splitlines()]
            self.assertTrue(applied)
            self.assertEqual(applied[0]["record"]["assumptions"], [{"span": "o1", "id": "asm.probe_district", "meaning": MEANING}])
            self.assertTrue(applied[0]["files"])                          # the change is local: the repair's Lean applied

    def test_a_given_meaning_is_kept_for_the_candidate_to_compare(self):
        with repairing() as (run, ledger, training, by_id):
            Reading.add_declarations(run.reading_file, [{"id": "fact.probe_group", "meaning": MEANING, "kind": "membership",
                                                         "subjects": "user_pair", "true_when": "t", "false_when": "f"}], "test")
            from harness.phases import candidate as cand
            with cand.SCHEDULING.pause():
                txn = cand.Candidate.open(run, hooks=())
                try:
                    full = label_repair.catalogued(txn, {"node_id": N[5], "facts": [{"span": "o1", "id": "fact.probe_group"}],
                                                         "assumptions": [{"span": "o1", "id": "asm.other", "meaning": "own"},
                                                                         {"span": "o1", "id": "asm.unknown"}]})
                finally:
                    txn.close("test")
        self.assertEqual(full["facts"], [{"span": "o1", "id": "fact.probe_group", "meaning": MEANING, "kind": "membership",
                                          "subjects": "user_pair", "true_when": "t", "false_when": "f"}])
        self.assertEqual(full["assumptions"], [{"span": "o1", "id": "asm.other", "meaning": "own"}, {"span": "o1", "id": "asm.unknown"}])


if __name__ == "__main__":
    unittest.main()
