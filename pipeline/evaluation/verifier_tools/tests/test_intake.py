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
import dataclasses
import importlib.util
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOOLS = HERE.parent
DELIVERED = Path(os.environ.get("DELIVERED", TOOLS.parent / "verifier" / "demo53")).resolve()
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
        self.assertEqual(rec["excepted"], {"kin.gear": "value attribute", "st.travel_region": "abstract kind"})
        self.assertEqual(rec["not_given_manifest"]["sig.horn"], "absent")
        self.assertEqual(out["atoms"]["sig.horn"], "exact")
        for a in rec["excepted"]:
            self.assertEqual(out["atoms"][a], "absent", a)
        self.assertEqual(scenes[0]["users"][0]["unobserved_classes"], ["bus"])
        self.assertEqual(scenes[0]["structures"][0]["unobserved_kinds"], [])
        self.assertEqual(scenes[0]["devices"][0]["unobserved_kinds"], [])
        self.assertEqual(out["source"], SOURCE + "+" + intake.CARLA.version)

    def test_a_kind_newer_than_the_manifest_is_converted_and_any_other_unlisted_atom_declared_absent(self):
        scene = {"t": 0, "structures": [{"id": "s1", "kind": "lane", "unobserved_kinds": ["ramp_lane"]}]}
        scenes, out, rec = prepare(self.tmp, manifest(ru__bus="exact"), [scene])
        self.assertEqual(intake.UNLISTED_ABSENT, ("st.ramp_lane",))
        self.assertEqual(rec["converted_unlisted"], ["st.ramp_lane"])
        self.assertEqual(out["atoms"]["st.ramp_lane"], "exact")
        self.assertEqual(scenes[0]["structures"][0]["unobserved_kinds"], [])
        for a in ("ru.trimobile", "kin.gear", "st.travel_region"):
            self.assertIn(a, rec["unlisted"], a)
            self.assertEqual(out["atoms"][a], "absent", a)
        listed = self.tmp / "listed"; listed.mkdir()
        with self.assertRaisesRegex(intake.IntakeError, "lists \\['ramp_lane'\\] positively"):
            prepare(listed, manifest(), [{"t": 0, "structures": [{"id": "s2", "kind": "ramp_lane"}]}])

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
        m2 = dict(m, source=SOURCE + "+" + intake.CARLA.version,
                  atoms=dict(m["atoms"], **{"ru.trimobile": "exact", "st.ramp_lane": "exact"},
                             **{a: "exact" for a, *_ in intake.NOT_GIVEN}))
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
                           ["asm.business_or_residential_district", False],
                           ["asm.inside_business_or_residential_district", False]],
                          given[2], given[3], None])
        self.assertEqual(rec["aliased"], {"asm.way_outside_business_district": 1,
                                          "asm.way_within_business_or_residential_district": 1})
        again = self.tmp / "none"; again.mkdir()
        scenes, _, _ = prepare(again, manifest(), [{"t": 0, "assumptions": given[1]}], profile=None)
        self.assertEqual(scenes[0]["assumptions"], given[1])

    def test_an_aliased_intention_or_fact_gets_its_alias_beside_it_with_the_same_value(self):
        intents = [{"vehicle": 1, "target": 2, "source": "authored_scenario", "values": [["int.left_turn", False]]}]
        facts = [{"id": "fact.same_travel_group", "users": [1, 2], "value": True},
                 {"id": "fact.travelling_in_same_organized_group", "users": [2, 1], "value": False},
                 {"id": "fact.same_travel_group", "users": [2, 1], "value": True}]
        m = dict(manifest(), facts=["fact.same_travel_group"])
        scenes, mf, rec = prepare(self.tmp, m, [{"t": 0, "intents": intents, "facts": facts}])
        self.assertEqual(scenes[0]["intents"][0]["values"], [["int.left_turn", False], ["int.turn_left", False]])
        self.assertEqual(scenes[0]["facts"], [facts[0], dict(facts[0], id="fact.travelling_in_same_organized_group"),
                                              facts[1], facts[2]])
        self.assertEqual(mf["facts"], ["fact.same_travel_group", "fact.travelling_in_same_organized_group"])
        self.assertEqual(rec["aliased"], {"fact.same_travel_group": 1, "int.left_turn": 1})

    def test_every_entity_that_states_none_is_given_the_value_for_none(self):
        users = [{"track": 1, "sig": {"brake_lamp": True, "horn": True}}, {"track": 2, "sig": {"hand_signal": "left"}},
                 {"track": 3, "disabled": True}, {"track": 4, "sig": None}]
        devices = [{"id": 7, "kind": "stop_sign"}, {"id": 8, "kind": "traffic_signal", "governs_crossing": []}]
        scenes, out, rec = prepare(self.tmp, manifest(ru__bus="exact"), [{"t": 0, "users": users, "devices": devices},
                                                                          {"t": 1}])
        us = scenes[0]["users"]
        self.assertEqual([u["sig"]["hand_signal"] for u in us], ["no_signal", "left", "no_signal", "no_signal"])
        self.assertEqual([u["sig"]["horn"] for u in us], [True, False, False, False])
        self.assertEqual([u["sig"]["doors_open"] for u in us], [[], [], [], []])
        self.assertEqual([u["disabled"] for u in us], [False, False, True, False])
        self.assertEqual(us[0]["sig"]["brake_lamp"], True)
        self.assertEqual([d["governs_crossing"] for d in scenes[0]["devices"]], [[], []])
        self.assertEqual([d["governs_sidewalk"] for d in scenes[0]["devices"]], [[], []])
        for a, *_ in intake.NOT_GIVEN:
            self.assertEqual(out["atoms"][a], "exact", a)
            self.assertNotIn(a, rec["unlisted"])
            self.assertEqual(rec["not_given_manifest"][a], "unlisted", a)
        self.assertEqual(rec["not_given"]["sig.hand_signal"], {"given": 3, "stated": 1})
        self.assertEqual(rec["not_given"]["ru.disabled"], {"given": 3, "stated": 1})
        self.assertEqual(rec["not_given"]["dev.governs_crossing"], {"given": 1, "stated": 1})
        for state, want in (("absent", "exact"), ("estimate:arm_pose", "estimate:arm_pose")):
            d = self.tmp / state.replace(":", "_"); d.mkdir()
            scenes, out, rec = prepare(d, manifest(sig__hand_signal=state, sig__horn=state),
                                       [{"t": 0, "users": [{"track": 1}]}])
            for a in ("sig.hand_signal", "sig.horn"):
                self.assertEqual(out["atoms"][a], want, (a, state))
                self.assertNotIn(a, rec["excepted"])
            # a state the manifest declares observed is not written
            written = scenes[0]["users"][0].get("sig") or {}
            self.assertEqual(("hand_signal" in written, "horn" in written), (state == "absent",) * 2, state)
        none = self.tmp / "none"; none.mkdir()
        scenes, out, _ = prepare(none, manifest(), [{"t": 0, "users": [{"track": 1}]}], profile=None)
        self.assertEqual((scenes[0]["users"][0].get("sig"), out["atoms"]["sig.hand_signal"]), (None, "absent"))

    def test_each_value_is_the_ontology_s_value_for_none(self):
        atoms_md = TOOLS.parent.parent / "traffic-spec-agent" / "ontology" / "ATOMS.md"
        if not atoms_md.exists():
            self.skipTest(f"{atoms_md} is not in this tree")
        rows = {l.split("`")[1]: l for l in atoms_md.read_text().splitlines() if l.startswith("| `")}
        for atom, entity, path, none in intake.NOT_GIVEN:
            self.assertIn(atom, rows, atom)
            self.assertIn(entity, intake.ENTITIES, atom)
            if atom == "sig.hand_signal":
                self.assertIn(f"∈ {{{none},", rows[atom])
                self.assertIn("no arm signal given", rows[atom])
            else:
                self.assertIn(none, (False, ()), atom)

    def test_nurec_keeps_what_its_source_did_not_check_absent_and_aliases_its_ids(self):
        m = dict(manifest(ru__bus="absent", st__stop_line="absent", dev__stop_sign="absent", dev__traffic_signal="exact",
                          sig__horn="absent", st__travel_region="absent"), facts=["fact.same_travel_group"])
        scene = {"t": 0, "users": [{"track": 1, "classes": ["motor_vehicle"], "unobserved_classes": ["bus"]}],
                 "structures": [{"id": 5, "kind": "lane", "unobserved_kinds": ["stop_line"]}],
                 "assumptions": [["asm.business_or_residential_district", True]],
                 "facts": [{"id": "fact.same_travel_group", "users": [1, 2], "value": False}]}
        scenes, out, rec = prepare(self.tmp, m, [scene], profile="nurec")
        for a in ("ru.bus", "st.stop_line", "dev.stop_sign", "sig.horn", "st.travel_region"):
            self.assertEqual(out["atoms"][a], "absent", a)
        self.assertEqual(out["atoms"]["dev.traffic_signal"], "exact")
        self.assertEqual(rec["converted"], [])
        self.assertEqual(rec["excepted"]["st.stop_line"], "not checked by the source")
        self.assertEqual(rec["excepted"]["st.travel_region"], "abstract kind")
        self.assertEqual(scenes[0]["users"][0]["unobserved_classes"], ["bus"])
        self.assertEqual(scenes[0]["structures"][0]["unobserved_kinds"], ["stop_line"])
        self.assertNotIn("horn", scenes[0]["users"][0].get("sig") or {})
        self.assertEqual(scenes[0]["assumptions"], [["asm.business_or_residential_district", True],
                                                    ["asm.inside_business_or_residential_district", True]])
        self.assertEqual([f["id"] for f in scenes[0]["facts"]],
                         ["fact.same_travel_group", "fact.travelling_in_same_organized_group"])
        self.assertEqual(out["facts"], ["fact.same_travel_group", "fact.travelling_in_same_organized_group"])
        self.assertEqual(out["source"], SOURCE + "+" + intake.NUREC.version)

    def test_an_unknown_profile_is_refused(self):
        with self.assertRaisesRegex(intake.IntakeError, "no intake profile"):
            prepare(self.tmp, manifest(), [{"t": 0}], profile="nuplan")


def strip(x0, x1, y0, y1) -> list:
    return [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]


def lane(i, b, d, kind="lane", **ln) -> dict:
    return {"id": i, "kind": kind, "boundary": b, "lane": {"direction": d, "leads_to": [], **ln}}


def exit_scenes() -> list:
    """A 100 m by 20 m map with one intersection 40-60 m along it, and lanes the rule marks and leaves."""
    edge = {"id": 1, "kind": "roadway", "boundary": [[0, -10], [100, -10], [100, 10], [0, 10]]}
    junction = {"id": 2, "kind": "intersection", "boundary": [[40, -10], [60, -10], [60, 10], [40, 10]]}
    near = lane(16, strip(0, 33, 8.5, 10), [1, 0])
    lanes = [lane(10, strip(60, 100, 0, 3.5), [1, 0]), lane(11, strip(0, 40, -3.5, 0), [-1, 0]),
             lane(12, strip(60, 85, 3.5, 7), [1, 0]), lane(13, strip(60, 100, 0, 3.5), [1, 0], kind="one_way_roadway"),
             lane(14, strip(60, 100, -3.5, 0), [1, 0], enters_intersection=2), near]
    return [{"t": 0, "structures": [edge, junction] + lanes}, {"t": 50, "structures": [edge] + lanes[:1]}]


class OffmapExits(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="intake_test_"))

    def test_an_exit_lane_at_the_map_edge_enters_none_and_nothing_else_changes(self):
        scenes, _, rec = prepare(self.tmp, manifest(), exit_scenes())
        got = [{x["id"]: x["lane"].get("enters_intersection", "-") for x in s["structures"] if "lane" in x} for s in scenes]
        self.assertEqual(got, [{10: None, 11: None, 12: "-", 13: "-", 14: 2, 16: "-"}, {10: None}])
        self.assertEqual(rec["offmap_exits"], {"lanes": [10, 11], "scenes": 2, "entries": 3})


class Reading(unittest.TestCase):
    STEP = "p.heading_since_step_carla_scene_graph"

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="intake_test_"))

    def write(self, params) -> Path:
        src = self.tmp / "reading.json"
        src.write_text(json.dumps({"run": "r", "params": params}))
        return src

    def test_nurec_monitors_under_a_copy_with_its_scene_step(self):
        src = self.write([{"name": self.STEP, "value": 50, "unit": "ms"}, {"name": "p.other", "value": 1, "unit": "s"}])
        out, rec = intake.reading("nurec", src, self.tmp / "out.json")
        self.assertEqual(out, self.tmp / "out.json")
        self.assertEqual(rec, {self.STEP: {"reading": 50, "profile": 110}})
        params = {p["name"]: p["value"] for p in json.loads(out.read_text())["params"]}
        self.assertEqual(params, {self.STEP: 110, "p.other": 1})
        self.assertEqual(json.loads(src.read_text())["params"][0]["value"], 50)

    def test_a_profile_without_parameters_or_a_reading_without_them_keeps_the_package_reading(self):
        src = self.write([{"name": "p.other", "value": 1, "unit": "s"}])
        self.assertEqual(intake.reading("carla", src, self.tmp / "out.json"), (src, {}))
        self.assertEqual(intake.reading("nurec", src, self.tmp / "out.json"),
                         (src, {self.STEP: {"reading": None, "profile": 110}}))
        self.assertFalse((self.tmp / "out.json").exists())

    def test_a_unit_other_than_the_reading_s_is_refused(self):
        src = self.write([{"name": self.STEP, "value": 0.05, "unit": "s"}])
        with self.assertRaisesRegex(intake.IntakeError, "is in ms, the reading's in s"):
            intake.reading("nurec", src, self.tmp / "out.json")

    def test_the_packaged_reading_holds_each_profile_parameter_in_its_unit(self):
        params = {p["name"]: p for p in json.loads((DATA / "reading.json").read_text())["params"]}
        for prof in intake.PROFILES.values():
            for name, _value, unit in prof.parameters:
                self.assertEqual(params[name]["unit"], unit, (prof.name, name))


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
        self.assertLessEqual(set(mod.PROFILES), set(intake.PROFILES))     # a profile of data no delivery is built from has none
        for name, p in mod.PROFILES.items():      # the same rule; the delivery intake also admits its sources
            ours = vars(intake.PROFILES[name])
            self.assertEqual({k: v for k, v in vars(p).items() if k != "sources"},
                             {k: v for k, v in ours.items() if k in vars(p)}, name)
            defaults = {f.name: f.default for f in dataclasses.fields(intake.Profile)}
            self.assertEqual({k: v for k, v in ours.items() if k not in vars(p)},
                             {k: defaults[k] for k in ours if k not in vars(p)}, name)
        lanes = frozenset(json.loads((DATA / "kinds.json").read_text())["lane_kinds"])
        ours, theirs = exit_scenes(), exit_scenes()      # the lanes leaving the map: the same marks, the same scenes
        for a, b in zip(ours, theirs):
            self.assertEqual(intake.mark_offmap_exits(a, *intake.OFFMAP_EXITS, lanes=lanes),
                             mod.mark_offmap_exits(b, *mod.OFFMAP_EXITS, lanes=lanes))
        self.assertEqual(ours, theirs)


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
