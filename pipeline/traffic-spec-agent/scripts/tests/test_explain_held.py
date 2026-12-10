"""Explain on a synthetic trace: a temporal operator's window reports the run of consecutive
observations around its deciding observation over which the deciding operand keeps its value there
(`held_from_ms`, `held_to_ms`, `held_observations`), and a true implication or conjunction is opened
down to what makes it true. Skipped only where Lake is not installed or the working library is not
built."""
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

from harness.store import paths
from recorded import projection
from scripts.tests.test_monitor_segments import WORKING, own_library

INDEX = """import TrafficSpec.Core
namespace TrafficSpec
def eV : Arg := .var "v"
def eHalt : Formula := .cmp (.measure "kin_speed" [eV]) .le (.lit (Units.metresPerSecond 0) .metrePerSecond)
def eMoving : Formula := .cmp (.measure "kin_speed" [eV]) .ge (.lit (Units.metresPerSecond 0) .metrePerSecond)
def eOnce : Formula := .onceWithin .time (.lit (Units.seconds 2) .second) "v" eHalt
def eRule (id : String) (obl : Formula) : Rule :=
  { id, laws := [], binders := [{ name := "v", cls := .atom "ru_motor_vehicle" [eV] [] }], applicability := .tt,
    obligation := obl, assumptions := ["asm.duty"] }
def allRules : List Rule := [
  eRule "e/stop" (.implies (.asm "asm.duty") eOnce),
  eRule "e/both" (.and eMoving (.implies (.asm "asm.duty") eOnce)),
  eRule "e/since" (.since (.asm "asm.duty") eHalt)]
def allConcepts : List Concept := []
end TrafficSpec
"""


def scene(t, speed, duty=True):
    return {"t": t, "subject": 1, "occupancy_observed": True,
            "users": [{"track": 1, "classes": ["motor_vehicle"],
                       "kin": {"position": [t / 1000, 0], "heading": [1, 0], "velocity": [speed, 0], "speed": speed,
                               "extent": [2, 0.9, 0.75]}}],
            "assumptions": [["asm.duty", duty]]}


#: creeping at 0.3 m/s, halted for the one sample at 700 ms
DIP = [scene(t, 0 if t == 700 else 0.3) for t in range(0, 1501, 100)]
#: creeping, then halted from 500 ms to 1000 ms (six samples), then creeping again
HALT = [scene(t, 0 if 500 <= t <= 1000 else 0.3) for t in range(0, 1501, 100)]
#: no duty: the implication holds because its condition fails
FREE = [scene(t, 0.3, duty=False) for t in range(0, 1501, 100)]


@unittest.skipUnless(shutil.which("lake") and (WORKING / ".lake" / "build" / "lib" / "lean" / "TrafficSpec" / "Core").is_dir(),
                     "Lake is not installed or the working library is not built")
class ExplainHeld(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        root = Path(cls.tmp.name)
        cls.explain = own_library(root, INDEX).with_name("explain")
        cls.root = root
        cls.reading = root / "reading.json"
        cls.reading.write_text("{}")
        ids = projection.atom_ids(paths.CORE / "Vocab" / "Ontology" / "Ids.lean")
        cls.manifest = root / "manifest.json"
        cls.manifest.write_text(json.dumps({"source": "test", "reid_gap": 0, "atoms": {a: "exact" for a in ids}}))

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def run_explain(self, rule, scenes, t, json_=True):
        trace = self.root / "trace.json"
        trace.write_text(json.dumps({"scenes": scenes}))
        p = subprocess.run([str(self.explain), "--manifest", str(self.manifest), "--reading", str(self.reading), "--rule", rule,
                            "--bind", "v=1", "--at", str(t), *(["--json"] if json_ else []), str(trace)],
                           capture_output=True, text=True)
        self.assertEqual(p.returncode, 0, p.stderr)
        return json.loads(p.stdout)["groundings"][0]["explanations"][0] if json_ else p.stdout

    def test_a_one_sample_halt_holds_for_one_observation(self):
        ex = self.run_explain("e/stop", DIP, 900)
        self.assertEqual(ex["verdict"], "compliant")
        once = ex["obligation"]["children"][1]
        w = once["window"]
        self.assertEqual((w["op"], w["decided_at_ms"]), ("onceWithin", 700))
        self.assertEqual((w["held_from_ms"], w["held_to_ms"], w["held_observations"]), (700, 700, 1))
        self.assertIn("that value held from t=700 to t=700 ms (1 observation)", "\n".join(ex["text"]))

    def test_a_sustained_halt_reports_its_whole_run(self):
        w = self.run_explain("e/stop", HALT, 1200)["obligation"]["children"][1]["window"]
        self.assertEqual(w["decided_at_ms"], 1000)
        self.assertEqual((w["held_from_ms"], w["held_to_ms"], w["held_observations"]), (500, 1000, 6))

    def test_since_reports_the_run_of_its_deciding_operand(self):
        w = self.run_explain("e/since", DIP, 900)["obligation"]["window"]
        self.assertEqual((w["op"], w["decided_at_ms"], w["held_observations"]), ("since", 700, 1))
        w = self.run_explain("e/since", HALT, 1200)["obligation"]["window"]
        self.assertEqual((w["decided_at_ms"], w["held_from_ms"], w["held_to_ms"], w["held_observations"]), (1000, 500, 1000, 6))

    def test_a_true_implication_is_opened_down_to_the_satisfying_operand(self):
        obl = self.run_explain("e/stop", DIP, 900)["obligation"]
        self.assertEqual(obl["value"], "true")
        cond, once = obl["children"]
        self.assertEqual((cond["role"], cond["value"]), ("condition", "true"))
        self.assertEqual((once["value"], once["window"]["op"]), ("true", "onceWithin"))
        (halt,) = once["children"]
        self.assertEqual(halt["value"], "true")
        self.assertEqual(halt["cmp"]["lhs"]["exact"], {"num": 0, "den": 1})

    def test_a_true_implication_whose_condition_fails_shows_the_condition(self):
        obl = self.run_explain("e/stop", FREE, 900)["obligation"]
        cond, cons = obl["children"]
        self.assertEqual((cond["value"], cond["head"]), ("false", "assumption asm.duty"))
        self.assertEqual((cons["role"], cons["value"]), ("consequent", "false"))

    def test_a_true_conjunction_is_opened_into_its_conjuncts(self):
        obl = self.run_explain("e/both", DIP, 900)["obligation"]
        self.assertEqual(obl["value"], "true")
        moving, impl = obl["children"]
        self.assertIn("cmp", moving)
        self.assertEqual(impl["children"][1]["window"]["held_observations"], 1)
        self.assertNotIn("truncated", obl)


if __name__ == "__main__":
    unittest.main()
