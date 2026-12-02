"""The verifier's optional intake (`traffic_verifier/intake.py`), on a delivered package's data.

    DELIVERED=<package> python3 -B -m unittest -v tests/test_intake.py

Only the package's Python and data are read; nothing is built or monitored. A recording of a
delivery is checked when `DELIVERY` names one whose intake output `<DELIVERY>-carla` sits beside it (or
`DELIVERY_INTAKE` names that output):
the verifier's intake of the delivered recording must write the same trace and manifest as the
delivery intake's output does without one. The profile is the delivery intake's (when that is in the
tree), less its list of admitted manifest sources: the verifier takes in any version of a manifest.
"""
from __future__ import annotations

import csv
import importlib.util
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOOLS = HERE.parent
DELIVERED = Path(os.environ.get("DELIVERED", TOOLS.parent / "verifier" / "demo38")).resolve()
DATA = DELIVERED / "data"
sys.path.insert(0, str(DELIVERED))
from traffic_verifier import intake, normalize  # noqa: E402

SOURCE = "traffic-spec-source-capabilities+c42-per-user-v1-r9"


def manifest(**atoms) -> dict:
    return {"source": SOURCE, "reid_gap": 0, "atoms": {a.replace("__", "."): v for a, v in atoms.items()}}


def prepare(tmp: Path, m: dict, scenes: list, profile: str | None = "carla"):
    (tmp / "in").mkdir(exist_ok=True)
    (tmp / "in" / "manifest.json").write_text(json.dumps(m))
    (tmp / "in" / "trace.json").write_text(json.dumps({"scenes": scenes}))
    t, mf, notes, rec = normalize.prepare(tmp / "in" / "trace.json", tmp / "in" / "manifest.json", tmp,
                                          DATA / "atom_ids.json", profile, DATA / "kinds.json")
    return json.loads(t.read_text())["scenes"], json.loads(mf.read_text()), rec


class Rule(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="intake_test_"))

    def test_absent_classes_and_kinds_become_exact_and_leave_the_unobserved_lists(self):
        m = manifest(ru__trimobile="absent", st__crosswalk="absent", dev__traffic_signal="absent", kin__gear="absent",
                     sig__horn="absent", st__travel_region="absent", ru__bus="exact")
        scene = {"t": 0, "users": [{"track": 1, "classes": ["motor_vehicle"], "unobserved_classes": ["trimobile", "bus"]}],
                 "structures": [{"id": "s1", "kind": "lane", "unobserved_kinds": ["crosswalk"]}],
                 "devices": [{"id": "d1", "kind": "stop_sign", "unobserved_kinds": ["traffic_signal"]}]}
        scenes, out, rec = prepare(self.tmp, m, [scene])
        for a in ("ru.trimobile", "st.crosswalk", "dev.traffic_signal"):
            self.assertEqual(out["atoms"][a], "exact", a)
        self.assertEqual(rec["excepted"], {"kin.gear": "value attribute", "sig.horn": "boolean state left as delivered",
                                           "st.travel_region": "abstract kind"})
        for a in rec["excepted"]:
            self.assertEqual(out["atoms"][a], "absent", a)
        self.assertEqual(scenes[0]["users"][0]["unobserved_classes"], ["bus"])
        self.assertEqual(scenes[0]["structures"][0]["unobserved_kinds"], [])
        self.assertEqual(scenes[0]["devices"][0]["unobserved_kinds"], [])
        self.assertEqual(out["source"], SOURCE + "+" + intake.CARLA.version)

    def test_an_unlisted_atom_is_declared_absent_not_exact(self):
        _, out, rec = prepare(self.tmp, manifest(ru__bus="exact"), [{"t": 0}])
        self.assertIn("ru.trimobile", rec["unlisted"])
        self.assertEqual(out["atoms"]["ru.trimobile"], "absent")

    def test_without_an_intake_the_data_is_read_as_delivered(self):
        m = manifest(ru__trimobile="absent")
        scenes, out, rec = prepare(self.tmp, m, [{"t": 0, "users": [{"track": 1, "unobserved_classes": ["trimobile"]}]}],
                                   profile=None)
        self.assertIsNone(rec)
        self.assertEqual(out["atoms"]["ru.trimobile"], "absent")
        self.assertEqual(scenes[0]["users"][0]["unobserved_classes"], ["trimobile"])

    def test_any_version_of_the_manifest_is_taken_in_by_its_atoms_alone(self):
        scene = {"t": 0, "users": [{"track": 1, "unobserved_classes": ["trimobile", "bus"]}]}
        outs = []
        for i, source in enumerate((SOURCE, "traffic-spec-source-capabilities", "a manifest provided again, v7")):
            d = self.tmp / str(i); d.mkdir()
            m = manifest(ru__trimobile="absent", ru__bus="exact")
            m["source"] = source
            scenes, out, rec = prepare(d, m, [json.loads(json.dumps(scene))])
            self.assertEqual(rec["manifest_source"], source)
            self.assertEqual(out["source"], source + "+" + intake.CARLA.version)
            outs.append((scenes, out["atoms"]))
        self.assertTrue(all(o == outs[0] for o in outs))
        self.assertEqual(outs[0][0][0]["users"][0]["unobserved_classes"], ["bus"])

    def test_a_recording_already_taken_in_is_read_the_same_way(self):
        m = manifest(ru__trimobile="absent")
        _, once, _ = prepare(self.tmp, m, [{"t": 0}])
        again = Path(self.tmp / "again"); again.mkdir()
        m2 = dict(m, source=SOURCE + "+" + intake.CARLA.version, atoms=dict(m["atoms"], **{"ru.trimobile": "exact"}))
        _, twice, rec = prepare(again, m2, [{"t": 0}])
        self.assertEqual(once, twice)
        self.assertEqual(rec["converted"], [])

    def test_a_class_listed_positively_that_the_manifest_declares_absent_is_refused(self):
        m = manifest(ru__trimobile="absent")
        with self.assertRaisesRegex(intake.IntakeError, "lists \\['trimobile'\\] positively"):
            prepare(self.tmp, m, [{"t": 0, "users": [{"track": 1, "classes": ["trimobile"]}]}])

    def test_an_aliased_assumption_gets_its_alias_beside_it_with_the_same_value(self):
        given = [[["asm.public_highway", True], ["asm.way_outside_business_district", True]],
                 [["asm.way_within_business_or_residential_district", False]],
                 [["asm.way_outside_business_district", False], ["asm.outside_business_district", True]],
                 [["asm.public_highway", True]]]
        scenes, _, rec = prepare(self.tmp, manifest(), [{"t": i, "assumptions": a} for i, a in enumerate(given)] + [{"t": 9}])
        self.assertEqual([s.get("assumptions") for s in scenes],
                         [[["asm.public_highway", True], ["asm.way_outside_business_district", True],
                           ["asm.outside_business_district", True]],
                          [["asm.way_within_business_or_residential_district", False],
                           ["asm.business_or_residential_district", False]],
                          given[2], given[3], None])
        self.assertEqual(rec["aliased"], {"asm.way_outside_business_district": 1,
                                          "asm.way_within_business_or_residential_district": 1})
        again = self.tmp / "none"; again.mkdir()
        scenes, _, _ = prepare(again, manifest(), [{"t": 0, "assumptions": given[1]}], profile=None)
        self.assertEqual(scenes[0]["assumptions"], given[1])

    def test_no_hand_signal_is_given_to_every_road_user_that_states_none(self):
        users = [{"track": 1, "sig": {"brake_lamp": True}}, {"track": 2, "sig": {"hand_signal": "left"}}, {"track": 3},
                 {"track": 4, "sig": None}]
        scenes, out, rec = prepare(self.tmp, manifest(ru__bus="exact"), [{"t": 0, "users": users}, {"t": 1}])
        self.assertEqual([u.get("sig") for u in scenes[0]["users"]],
                         [{"brake_lamp": True, "hand_signal": "no_signal"}, {"hand_signal": "left"},
                          {"hand_signal": "no_signal"}, {"hand_signal": "no_signal"}])
        self.assertEqual(out["atoms"]["sig.hand_signal"], "exact")
        self.assertNotIn("sig.hand_signal", rec["unlisted"])
        self.assertEqual(rec["not_given_manifest"], {"sig.hand_signal": "unlisted"})
        self.assertEqual(rec["not_given"], {"sig.hand_signal": {"given": 3, "stated": 1}})
        for state, want in (("absent", "exact"), ("estimate:arm_pose", "estimate:arm_pose")):
            d = self.tmp / state.replace(":", "_"); d.mkdir()
            _, out, rec = prepare(d, manifest(sig__hand_signal=state), [{"t": 0, "users": [{"track": 1}]}])
            self.assertEqual(out["atoms"]["sig.hand_signal"], want, state)
            self.assertNotIn("sig.hand_signal", rec["excepted"])
        none = self.tmp / "none"; none.mkdir()
        scenes, out, _ = prepare(none, manifest(), [{"t": 0, "users": [{"track": 1}]}], profile=None)
        self.assertEqual((scenes[0]["users"][0].get("sig"), out["atoms"]["sig.hand_signal"]), (None, "absent"))

    def test_the_value_given_is_in_the_ontology_s_domain(self):
        atoms_md = TOOLS.parent.parent / "traffic-spec-agent" / "ontology" / "ATOMS.md"
        if not atoms_md.exists():
            self.skipTest(f"{atoms_md} is not in this tree")
        row = next(l for l in atoms_md.read_text().splitlines() if l.startswith("| `sig.hand_signal` |"))
        self.assertEqual(intake.NOT_GIVEN, (("sig.hand_signal", "no_signal"),))
        self.assertIn("∈ {no_signal,", row)
        self.assertIn("no arm signal given", row)

    def test_an_unknown_profile_is_refused(self):
        with self.assertRaisesRegex(intake.IntakeError, "no intake profile"):
            prepare(self.tmp, manifest(), [{"t": 0}], profile="nuplan")


class SameProfile(unittest.TestCase):
    def test_the_delivery_intake_states_the_same_profiles(self):
        src = TOOLS.parent / "overlays" / "intake.py"
        if not src.exists():
            self.skipTest(f"{src} is not in this tree")
        text = src.read_text()
        spec = importlib.util.spec_from_file_location("overlay_intake", src)
        mod = importlib.util.module_from_spec(spec)
        sys.path.insert(0, str(TOOLS.parent.parent / "traffic-spec-agent"))
        sys.modules["overlay_intake"] = mod      # a dataclass module must be registered while it is executed
        spec.loader.exec_module(mod)
        self.assertIn("PROFILES", text)
        self.assertEqual(sorted(mod.PROFILES), sorted(intake.PROFILES))
        for name, p in mod.PROFILES.items():      # the same rule; the delivery intake also admits its sources
            self.assertEqual({k: v for k, v in vars(p).items() if k != "sources"}, vars(intake.PROFILES[name]), name)


class DeliveryDifferential(unittest.TestCase):
    def test_the_verifier_intake_writes_what_the_delivery_intake_wrote(self):
        d = os.environ.get("DELIVERY")
        if not d:
            self.skipTest("DELIVERY names no delivery")
        d = Path(d)
        out = Path(os.environ.get("DELIVERY_INTAKE") or d.with_name(d.name + "-carla"))
        rows = list(csv.DictReader((d / "recordings.csv").open()))
        self.assertTrue(rows)
        for r in rows[: int(os.environ.get("DELIVERY_LIMIT", "3"))]:
            rel = Path(r["trace"]).parent
            with tempfile.TemporaryDirectory() as t:
                a, b = Path(t, "a"), Path(t, "b"); a.mkdir(); b.mkdir()
                normalize.prepare(d / rel / "trace.json", d / rel / "manifest.json", a, DATA / "atom_ids.json", "carla",
                                  DATA / "kinds.json")
                normalize.prepare(out / rel / "trace.json", out / rel / "manifest.json", b, DATA / "atom_ids.json")
                for f in ("trace.json", "manifest.json"):
                    self.assertEqual((a / f).read_bytes(), (b / f).read_bytes(), f"{rel}/{f}")


if __name__ == "__main__":
    unittest.main()
