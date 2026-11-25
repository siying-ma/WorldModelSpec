"""What a concept repair's outcome keeps and files.

A concept the gate or the review returned is sent to repair with those reasons. When the repair
keeps a defect, or withdraws the concept, the reasons that sent it to repair stay ahead of the
repair's own in the concept ledger, so the next repair and the next plan (its feedback lists the
returned and failed concepts with their reasons) still see the finding the repair had to answer.

A withdrawal still files its gap for the operator, which blocks nothing, and the laws using the
concept go back to their planner.

The real loop runs over scripted sessions (`test_recovery`)."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.phases import plan as plan_phase
from harness.store import paths
from harness.store.ledger import ConceptLedger
from scripts.tests import test_recovery as R

C = "drv.motion.creeping"
UPHELD = "review: scripted upheld on " + C


def world() -> R.World:
    """L-1's node calls concept C, which iteration 1 returns; its repair runs in iteration 2."""
    w = R.World({"L-1": "shall creep."})
    w.plans = {"L-1": [R.concept(C, users=["L_1"]), R.node("L_1", "shall creep.", "L-1", derived=[C])]}
    return w


def repair_with(w: R.World, validation: str):
    """The scripted concept repair, its validator's verdict `validation` instead of `accept`."""
    def run_repair(run, rec, reasons, last_task, defs, users):
        d = run.iter / "repair" / ("concept__" + rec.id)
        d.mkdir(parents=True, exist_ok=True)
        r = w.concept_repair.get((rec.id, run.iteration), {k: v for k, v in rec.raw.items() if k != "used_by"})
        (d / "record.jsonl").write_text(json.dumps(r) + "\n")
        (d / "validation.txt").write_text(validation)
        (d / "shown.json").write_text(json.dumps(reasons))
        w.call("concept_repair", rec.id, run.iteration)
        return d
    return run_repair


def concept_entry(st: dict) -> dict:
    return next(e for e in st["concept_ledger"] if e["concept"] == C)


class LedgerKeepsWhatSentItToRepair(unittest.TestCase):
    def ledger(self) -> ConceptLedger:
        cl = ConceptLedger(Path(tempfile.mkdtemp()) / "concept_ledger.jsonl", attempts=4)
        cl.planned(C, ["L_1"], 1)
        cl.returned(C, [UPHELD], last_task="/task/1")
        return cl

    def test_a_kept_defect_keeps_the_finding_ahead(self):
        cl = self.ledger()
        cl.returned(C, ["the repaired record kept a defect: one"])
        cl.returned(C, ["the repaired record kept a defect: two"])
        self.assertEqual(cl.entries[C].reasons, [UPHELD, "the repaired record kept a defect: two"])
        self.assertEqual(cl.entries[C].attempts, 3)

    def test_a_withdrawal_keeps_the_finding_ahead(self):
        cl = self.ledger()
        cl.fail(C, ["withdrawn by its repair session — why"], after_repair=True)
        self.assertEqual((cl.entries[C].state, cl.entries[C].reasons), ("failed", [UPHELD, "withdrawn by its repair session — why"]))

    def test_a_new_coding_return_replaces_the_finding(self):
        cl = self.ledger()
        cl.returned(C, ["gate CHECK_FAIL", "scripted"], last_task="/task/2")
        cl.returned(C, ["the repaired record kept a defect: one"])
        self.assertEqual(cl.entries[C].reasons, ["gate CHECK_FAIL", "scripted", "the repaired record kept a defect: one"])

    def test_an_entry_saved_before_refuted_existed(self):
        cl = self.ledger()
        cl.entries[C].refuted = []
        cl.returned(C, ["the repaired record kept a defect: one"])
        cl.returned(C, ["the repaired record kept a defect: two"])
        self.assertEqual(cl.entries[C].reasons, [UPHELD, "the repaired record kept a defect: two"])


class RepairOutcomesInTheLoop(unittest.TestCase):
    def test_a_kept_defect_keeps_the_upheld_finding_for_the_next_repair_and_plan(self):
        w = world()
        w.review[(C, 1)] = "returned"
        with R.Fixture(w, max_iterations=3) as f:
            f.stack.enter_context(mock.patch.object(plan_phase, "run_repair", repair_with(w, f"{C}: scripted literal defect")))
            f.drive(max_iterations=2)
            st = f.state()
            notes = (paths.RESULTS / "r" / "AUTO_NOTES.md").read_text()
            kept = ["the repaired record kept a defect: " + f"{C}: scripted literal defect"]
            self.assertEqual(concept_entry(st)["reasons"], [UPHELD] + kept)
            line = next(l for l in notes.splitlines() if l.startswith(f"- `{C}`"))
            self.assertIn(UPHELD, line)
            self.assertIn(kept[0], line)
            f.drive(max_iterations=3)
            shown = json.loads((paths.RESULTS / "r" / "iter-003" / "repair" / ("concept__" + C) / "shown.json").read_text())
        self.assertEqual(shown, [UPHELD] + kept)

    def test_a_withdrawal_files_its_gap_and_keeps_the_finding(self):
        w = world()
        w.gate[(C, 1)] = "CHECK_FAIL"
        w.concept_repair[(C, 2)] = {"concept_id": C, "withdraw": "no atom carries the creeping speed band under idle torque"}
        w.plans[("L-1", 2)] = [R.node("L_1", "shall creep.", "L-1")]
        with R.Fixture(w, max_iterations=2) as f:
            f.drive()
            st = f.state()
        gaps = [json.loads(g) for g in st["gaps"]]
        self.assertEqual([(g["kind"], g["span"], g["proposal"], g["nearest"]) for g in gaps],
                         [("concept", f"concept {C}", "no atom carries the creeping speed band under idle torque", [])])
        e = concept_entry(st)
        self.assertEqual(e["state"], "failed")
        self.assertEqual(e["reasons"], ["gate CHECK_FAIL", "scripted CHECK_FAIL",
                                        "withdrawn by its repair session — no atom carries the creeping speed band under idle torque"])
        self.assertEqual(next(x for x in st["ledger"] if x["law"] == "L-1")["state"], "accepted")     # re-planned without it


if __name__ == "__main__":
    unittest.main()
