"""A subset run does not copy the source's review or label holds (`copy_entry.result_holds`).

- A law held only for the operator's decision whose hold arose in a review or labels stage (planned at
  the close of the stage before) is released; one held already at the close of a generation stage, one
  blocked on a gap, and one whose hold cannot be placed (a stage snapshot missing) stay held.
- At entry a released law enters `planned`, without its decision tokens and reasons, its `inherited`
  naming the stage that held it; a source hold that is no review or label result enters blocked as before."""
import hashlib
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.store import copy_entry, paths
from scripts.tests.test_copy_runs import C, OPT, copy_laws, copy_state, launch_copy, rewrite_source, source, world
from scripts.tests.test_recovery import Fixture

D = "L-23"


def entry(law: str, state: str, gaps=()) -> dict:
    return {"law": law, "state": state, "nodes": [], "gaps": list(gaps), "own_gaps": list(gaps), "waits_on": [], "reasons": []}


class ResultHolds(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.patches = [mock.patch.object(paths, "REPO", root), mock.patch.object(paths, "RESULTS", root / "results")]
        for p in self.patches:
            p.start()
        self.rd = root / "results" / "S"
        (self.rd / "stages" / "blobs").mkdir(parents=True)

    def tearDown(self):
        for p in self.patches:
            p.stop()
        self.tmp.cleanup()

    def stages(self, *kinds: tuple[str, str], snapshots: dict[str, list[dict] | None]) -> None:
        """Stages opened in order (`(id, kind)`, the last one open), each closed one with its snapshot's ledger
        (None: no snapshot)."""
        rows, prev = [], None
        for i, (sid, kind) in enumerate(kinds):
            rows.append({"event": "open", "stage_id": sid, "stage_kind": kind, "previous_stage_id": prev, "transition_id": f"t{i}"})
            if i + 1 < len(kinds):
                rows.append({"event": "close", "stage_id": sid, "transition_id": f"t{i + 1}"})
                prev = sid
                led = snapshots.get(sid)
                if led is not None:
                    data = "".join(json.dumps(e) + "\n" for e in led).encode()
                    h = hashlib.sha256(data).hexdigest()
                    (self.rd / "stages" / "blobs" / h).write_bytes(data)
                    (self.rd / "stages" / sid).mkdir(parents=True)
                    (self.rd / "stages" / sid / "manifest.json").write_text(json.dumps({"files": {"results/S/ledger.jsonl": h}}))
        (self.rd / "stages.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))

    def test_only_a_decision_hold_a_review_or_labels_stage_made_is_released(self):
        g0 = [entry("X", "planned"), entry("Y", "blocked", ["decision:Y"]), entry("Z", "planned"), entry("V", "planned")]
        r0 = [entry("X", "planned"), entry("Y", "blocked", ["decision:Y"]), entry("Z", "planned"), entry("V", "blocked", ["decision:V"])]
        self.stages(("G0", "generation"), ("R0", "review"), ("L0", "labels"), snapshots={"G0": g0, "R0": r0})
        now = {"X": entry("X", "blocked", ["decision:X"]), "Y": entry("Y", "blocked", ["decision:Y"]),
               "Z": entry("Z", "blocked", ["decision:Z", "gap-7"]), "V": entry("V", "blocked", ["decision:V"])}
        self.assertEqual(copy_entry.result_holds("S", now), {"X": "L0", "V": "R0"})

    def test_a_hold_of_a_generation_stage_after_labels_stays(self):
        g0 = [entry("X", "planned")]
        l0 = [entry("X", "planned")]
        self.stages(("G0", "generation"), ("L0", "labels"), ("G1", "generation"), snapshots={"G0": g0, "L0": l0})
        self.assertEqual(copy_entry.result_holds("S", {"X": entry("X", "blocked", ["decision:X"])}), {})

    def test_a_hold_that_cannot_be_placed_stays(self):
        self.stages(("G0", "generation"), ("L0", "labels"), snapshots={"G0": None})
        self.assertEqual(copy_entry.result_holds("S", {"X": entry("X", "blocked", ["decision:X"])}), {})


class EntryOfAReleasedLaw(unittest.TestCase):

    def held(self, f: Fixture) -> None:
        st = source(f)
        for e in st["ledger"]:
            if e["law"] == C:
                e.update(state="blocked", gaps=[f"decision:{C}"], own_gaps=[f"decision:{C}"], reasons=["its repairs are spent"])
        rewrite_source(st)

    def test_a_review_or_label_hold_enters_planned_and_any_other_stays_blocked(self):
        for released in ({C: "L0"}, {}):
            with self.subTest(released=released), Fixture(world(), staged=True, **OPT) as f:
                self.held(f)
                laws = copy_laws(f, D)
                with mock.patch.object(copy_entry, "result_holds", return_value=released):
                    launch_copy(f, laws)
                e = {x["law"]: x for x in copy_state()["ledger"]}[C]
                if released:
                    self.assertEqual((e["state"], e["gaps"], e["own_gaps"], e["reasons"]), ("planned", [], [], []))
                    self.assertEqual(e["inherited"], {"from": "S", "source_state": "blocked", "hold_stage": "L0"})
                else:
                    self.assertEqual((e["state"], e["gaps"]), ("blocked", [f"decision:{C}"]))
                    self.assertEqual(e["inherited"], {"from": "S", "source_state": "blocked"})
                rec = json.loads((paths.run_dir("N") / copy_entry.COPY_FILE).read_text())
                self.assertEqual(rec["laws"][C].get("hold_stage"), released.get(C))


if __name__ == "__main__":
    unittest.main()
