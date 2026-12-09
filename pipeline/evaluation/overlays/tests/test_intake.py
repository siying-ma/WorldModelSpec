"""The per-parser intake (CARLA profile) on synthetic deliveries written by the published-delivery overlay
(pinned to r9), processed under this tree's ontology: each manifest converts by its own declarations, the
exception groups, the source rule, the digests the dataset builder checks, idempotence and the refusals.
No delivery is read.

    python -m unittest discover -s pipeline/evaluation/overlays/tests
"""
import hashlib
import json
import os
import sys
import tempfile
import unittest
from dataclasses import replace
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import delivery_published_to_main as opub  # noqa: E402
import intake  # noqa: E402
import r9_library  # noqa: E402
import test_delivery_published_to_main as tpub  # noqa: E402
from recorded import dataset  # noqa: E402

#: this tree's ontology, which the intake and the dataset builder read
LIBRARY = intake.PIPELINE / "library"
#: declared absent by the synthetic source, besides what the overlay declares absent
ABSENT = ("ru.taxicab", "ru.emergency_vehicle", "st.road_edge", "st.travel_region", "dev.zone_sign", "kin.gear",
          "sig.horn", "rel.visible")


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def manifest(source: str = opub.SOURCE_V0, **states) -> bytes:
    doc = json.loads(tpub.source_manifest(source))
    for a in ABSENT:
        doc["atoms"][a] = "absent"
    doc["atoms"].update({k.replace("__", "."): v for k, v in states.items()})
    return (json.dumps(doc, indent=2) + "\n").encode()


USERS = [{"track": 1, "classes": ["motor_vehicle"], "unobserved_classes": ["taxicab", "emergency_vehicle", "pedestrian"],
          "kin": {"speed": 13.5, "position": [0.1, -1e-05]}},
         {"track": 2, "classes": [], "unobserved_classes": ["trailer_or_combination"]}]
LANE = {"id": 4, "kind": "lane", "boundary": [[0, 0], [9, 0.5], [9, 9]],
        "unobserved_kinds": ["railway_track", "road_edge", "crosswalk", "travel_region"]}
SIGN = {"id": 7, "kind": "stop_sign", "governs": [4], "unobserved_kinds": ["zone_sign", "yield_sign"]}


def trace(users=USERS, structures=(LANE,), devices=(SIGN,)) -> bytes:
    return json.dumps({"scenes": [{"t": t, "subject": 1, "users": users, "structures": list(structures),
                                   "devices": list(devices)} for t in (0, 50)]}).encode()


def rec(rid: str, man: bytes) -> dict:
    return {"rid": rid * 64, "case": f"C1-NRS-1-{rid}", "law": "NRS-1", "label": "violation", "jc": False, "manifest": man}


class _Tmp(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def delivery(self, name: str, rs: list[dict], tr: bytes = None) -> Path:
        """The published-delivery overlay's training output (under r9) of a synthetic CARLA delivery."""
        dl = tpub.make_pub(self.root / f"{name}-pub", rs, sup=False, traces={r["rid"]: tr or trace() for r in rs})
        mans = {sha(r["manifest"]): (json.loads(r["manifest"])["source"], opub.PRIOR) for r in rs}
        pin = tpub.pins(dl)["src-sha"] | {"manifests": mans, "shared": sha(rs[0]["manifest"])}
        with mock.patch.object(opub, "DELIVERIES", {"src-sha": pin}):
            opub.build(dl, self.root / name, r9_library.library(), jobs=1)
        return self.root / name

    def run_intake(self, *dls, profile=intake.CARLA, min_free_gb=0) -> dict:
        return intake.build(profile, list(dls), LIBRARY, jobs=1, min_free_gb=min_free_gb)

    def refused(self, dls, pattern: str, **kw):
        with self.assertRaisesRegex(intake.IntakeError, pattern):
            self.run_intake(*dls, **kw)
        for d in dls:
            for suffix in ("-carla", "-carla.partial"):
                self.assertFalse(d.with_name(d.name + suffix).exists(), suffix)

    def mixed(self) -> Path:
        """Two recordings under different manifests: `a` declares `st.road_edge` absent, `b` estimates it."""
        return self.delivery("d", [rec("a", manifest()), rec("b", manifest(st__road_edge="estimate:curb_geometry"))])


def scenes(p: Path) -> list[dict]:
    return json.loads(p.read_bytes())["scenes"]



def strip(x0, x1, y0, y1) -> list:
    """A lane strip from x0 to x1 between y0 and y1: one side, then the other reversed."""
    return [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]


#: a 100 m by 20 m map with one intersection 40-60 m along it
EDGE = {"id": 1, "kind": "roadway", "boundary": [[0, -10], [100, -10], [100, 10], [0, 10]]}
JUNCTION = {"id": 2, "kind": "intersection", "boundary": [[40, -10], [60, -10], [60, 10], [40, 10]]}


def lane(i, b, d, kind="lane", **ln) -> dict:
    return {"id": i, "kind": kind, "boundary": b, "lane": {"direction": d, "leads_to": [], **ln}}


def exits_scene(*lanes_, junction=True) -> dict:
    return {"t": 0, "structures": [EDGE] + ([JUNCTION] if junction else []) + list(lanes_)}


LANE_KINDS = frozenset({"lane", "reserved_lane", "centre_turn_lane", "turn_lane", "ramp_lane"})


class OffmapExits(unittest.TestCase):
    def marked(self, scene) -> list:
        return intake.mark_offmap_exits(scene, *intake.OFFMAP_EXITS, lanes=LANE_KINDS)

    def test_an_exit_lane_at_the_map_edge_enters_none(self):
        east, west = lane(10, strip(60, 100, 0, 3.5), [1, 0]), lane(11, strip(0, 40, -3.5, 0), [-1, 0])
        scene = exits_scene(east, west)
        self.assertEqual(self.marked(scene), [10, 11])
        self.assertEqual(east["lane"], {"direction": [1, 0], "leads_to": [], "enters_intersection": None})
        self.assertIsNone(west["lane"]["enters_intersection"])
        bare = lane(12, strip(60, 100, 0, 3.5), [1, 0], kind="turn_lane")    # a kind refining a lane; no intersection
        self.assertEqual(self.marked(exits_scene(bare, junction=False)), [12])

    def test_an_exit_lane_ending_inside_the_map_stays_unmarked(self):
        mid = lane(10, strip(60, 85, 0, 3.5), [1, 0])
        self.assertEqual(self.marked(exits_scene(mid)), [])
        self.assertNotIn("enters_intersection", mid["lane"])

    def test_a_one_way_roadway_is_untouched(self):
        road = lane(10, strip(60, 100, 0, 3.5), [1, 0], kind="one_way_roadway")
        self.assertEqual(self.marked(exits_scene(road)), [])
        self.assertNotIn("enters_intersection", road["lane"])

    def test_a_lane_stating_the_key_or_leading_on_is_untouched(self):
        given = lane(10, strip(60, 100, 0, 3.5), [1, 0], enters_intersection=2)
        none = lane(11, strip(60, 100, 3.5, 7), [1, 0], enters_intersection=None)
        on = lane(12, strip(60, 100, -3.5, 0), [1, 0])
        on["lane"]["leads_to"] = [13]
        self.assertEqual(self.marked(exits_scene(given, none, on)), [])
        self.assertEqual((given["lane"]["enters_intersection"], none["lane"]["enters_intersection"]), (2, None))
        self.assertNotIn("enters_intersection", on["lane"])

    def test_an_approach_lane_ending_near_its_intersection_is_not_marked(self):
        near = lane(10, strip(0, 33, 8.5, 10), [1, 0])      # at the map's edge, its end 7 m from the intersection
        self.assertEqual(self.marked(exits_scene(near)), [])
        self.assertNotIn("enters_intersection", near["lane"])

    def test_the_intake_records_each_lane_it_marks(self):
        doc = {"scenes": [dict(exits_scene(lane(10, strip(60, 100, 0, 3.5), [1, 0]), lane(11, strip(60, 85, -3.5, 0), [1, 0])),
                               t=t, subject=1, users=USERS, devices=[]) for t in (0, 50)]}
        with tempfile.TemporaryDirectory() as t:
            self.root = Path(t)
            d = _Tmp.delivery(self, "d", [rec("a", manifest())], json.dumps(doc).encode())
            block = intake.build(intake.CARLA, [d], LIBRARY, jobs=1, min_free_gb=0)[str(d) + "-carla"]
            out = Path(str(d) + "-carla")
            got = scenes(next(out.rglob("trace.json")))
            self.assertEqual([[x["lane"].get("enters_intersection", "-") for x in s["structures"] if "lane" in x] for s in got],
                             [[None, "-"], [None, "-"]])
            self.assertEqual(next(iter(block["recordings"].values()))["offmap_exits"],
                             {"lanes": [10], "scenes": 2, "entries": 2})
            self.assertEqual(block["offmap_exit_totals"], {"lanes": 1, "entries": 2, "recordings": 1})
            self.assertEqual(block["offmap_exits"], {"intersection_beyond_m": 20.0, "edge_within_m": 2.0})
            again = intake.build(intake.CARLA, [out], LIBRARY, jobs=1, min_free_gb=0)[str(out) + "-carla"]
            self.assertEqual(again["offmap_exit_totals"], {"lanes": 0, "entries": 0, "recordings": 0})


class OffmapExitsOnDatasets(unittest.TestCase):
    """On the dataset folders under `INTAKE_SCAN_DATASETS` (read only): the lanes marked, one per trace and
    lane id, and those a key already holds that the geometry alone would mark."""

    def test_the_marked_lanes_of_the_datasets(self):
        root = os.environ.get("INTAKE_SCAN_DATASETS")
        if not root:
            self.skipTest("INTAKE_SCAN_DATASETS names no dataset folder")
        from concurrent.futures import ProcessPoolExecutor
        traces = sorted(str(p) for p in Path(root).glob("*/recordings/*/trace.json"))
        with ProcessPoolExecutor(int(os.environ.get("INTAKE_SCAN_JOBS", "16"))) as pool:
            done = dict(pool.map(_scan_trace, traces))
        marked = sum(len(m) for m, _k in done.values())
        keyed = sum(len(k) for _m, k in done.values())
        print(f"\n{len(traces)} traces, {len(done)} distinct: {marked} lanes marked, {keyed} keyed lanes the geometry marks")
        self.assertEqual((marked, keyed), tuple(int(x) for x in os.environ.get("INTAKE_SCAN_EXPECT", "659,0").split(",")))


def _scan_trace(path: str) -> tuple[str, tuple[set, set]]:
    raw = Path(path).read_bytes()
    marked, keyed = set(), set()
    lanes = frozenset(intake.Kinds.from_library(LIBRARY / "splits/full").of_kind("lane"))
    for scene in json.loads(raw)["scenes"]:
        for x in scene.get("structures") or []:     # the lanes the scene states the key for, their key taken away
            if x.get("kind") in lanes and "enters_intersection" in (x.get("lane") or {}) and x["lane"].get("leads_to") == []:
                probe = {**x, "lane": {k: v for k, v in x["lane"].items() if k != "enters_intersection"}}
                if intake.mark_offmap_exits({**scene, "structures": [probe if y is x else y for y in scene["structures"]]},
                                            *intake.OFFMAP_EXITS, lanes=lanes):
                    keyed.add(x.get("id"))
        marked.update(intake.mark_offmap_exits(scene, *intake.OFFMAP_EXITS, lanes=lanes))
    return sha(raw), (marked, keyed)

class Conversion(_Tmp):
    def test_each_manifest_converts_by_its_own_declarations(self):
        d = self.mixed()
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        rows, shared, _sel = dataset.read_delivery(out)
        by_rid = {r["recording_id"][0]: r for r in rows}
        man_a = json.loads((out / Path(by_rid["a"]["trace"]).parent / "manifest.json").read_bytes())
        man_b = json.loads((out / Path(by_rid["b"]["trace"]).parent / "manifest.json").read_bytes())
        self.assertEqual(man_a["atoms"]["st.road_edge"], "exact")
        self.assertEqual(man_b["atoms"]["st.road_edge"], "estimate:curb_geometry")
        for x in ("ru.taxicab", "ru.emergency_vehicle", "ru.tow_car", "ru.trimobile", "ru.trailer", "ru.vehicle_combination",
                  "ru.tour_or_shuttle_bus", "ru.limousine", "st.railway_track", "st.impassable_section", "dev.zone_sign"):
            self.assertEqual((man_a["atoms"][x], man_b["atoms"][x]), ("exact", "exact"), x)
        self.assertEqual(man_a["source"], f"{opub.SOURCE_V0}+{opub.OVERLAY_ID}+{intake.CARLA.version}")
        self.assertEqual(json.loads(shared["inputs/shared/manifest.json"]), man_a)   # the shared one is a's manifest
        self.assertEqual(shared["sets/demo-train/manifest.json"], shared["inputs/shared/manifest.json"])
        for key, r in by_rid.items():
            d_in, d_out = d / Path(r["trace"]).parent, out / Path(r["trace"]).parent
            meta_in, meta = (json.loads((x / "metadata.json").read_bytes()) for x in (d_in, d_out))
            self.assertEqual({k for k in meta if meta[k] != meta_in[k]}, {"trace_sha256", "manifest_sha256"})
            self.assertEqual(meta["trace_sha256"], sha((d_out / "trace.json").read_bytes()))
            self.assertEqual(meta["manifest_sha256"], sha((d_out / "manifest.json").read_bytes()))
            for f in ("video.webm", "README.md", "SHA256SUMS", "evidence/expected_label.json"):
                self.assertEqual((d_out / f).read_bytes(), (d_in / f).read_bytes(), f)
            s_out = scenes(d_out / "trace.json")
            self.assertEqual(s_out[0]["users"][0]["unobserved_classes"], ["pedestrian"])
            self.assertEqual(s_out[0]["users"][1]["unobserved_classes"], [])
            self.assertEqual(s_out[0]["structures"][0]["unobserved_kinds"],
                             ["crosswalk", "travel_region"] if key == "a" else ["road_edge", "crosswalk", "travel_region"])
            self.assertEqual(s_out[0]["devices"][0]["unobserved_kinds"], ["yield_sign"])
            self.assertIn(b"-1e-05", (d_out / "trace.json").read_bytes())
            removed = block["recordings"][r["recording_id"]]["removed"]
            self.assertEqual(removed["structure unobserved_kinds"],
                             {"railway_track": 2, "road_edge": 2} if key == "a" else {"railway_track": 2})
            self.assertEqual(removed["unobserved_classes"],
                             {"emergency_vehicle": 2, "taxicab": 2, "tow_car": 4, "trimobile": 4, "trailer": 2,
                              "vehicle_combination": 2})
        groups = block["manifests"]
        self.assertEqual(sorted(g["recordings"] for g in groups.values()), [1, 1])
        self.assertEqual([("st.road_edge" in g["converted"]) for g in groups.values()].count(True), 1)
        # the dataset builder reads the output under this tree's ontology: every digest it checks holds
        meta = dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        self.assertEqual((meta["counts"]["recordings"], meta["counts"]["sources"]), (2, 2))

    def test_exception_groups_and_unlisted_atoms(self):
        d = self.delivery("d", [rec("a", manifest())])
        group = next(iter(self.run_intake(d)[str(d) + "-carla"]["manifests"].values()))
        exc = group["excepted"]
        for x, why in (("kin.gear", "value attribute"), ("st.grade", "value attribute"), ("st.curvature", "value attribute"),
                       ("ru.unladen_mass", "value attribute"), ("st.travel_region", "abstract kind"),
                       ("rel.visible", "attribute beyond the lists")):
            self.assertEqual(exc[x], why, x)
        man = json.loads((Path(str(d) + "-carla") / "inputs/shared/manifest.json").read_bytes())
        for x in exc:
            self.assertEqual(man["atoms"][x], "absent", x)
        # the states not given are declared exact whether the manifest declared them absent or never listed them
        self.assertEqual(group["not_given"]["sig.horn"], "absent")
        for x in ("sig.hand_signal", "dev.governs_crossing"):
            self.assertEqual(group["not_given"][x], "unlisted", x)
        for x in group["not_given"]:
            self.assertEqual(man["atoms"][x], "exact", x)
            self.assertNotIn(x, exc)
        # a kind of this tree the r9 manifest never listed is converted like one it declares absent
        self.assertIn("st.ramp_lane", group["converted_unlisted"])
        self.assertIn("st.ramp_lane", group["converted"])
        self.assertEqual(man["atoms"]["st.ramp_lane"], "exact")
        # every other atom it never listed is left to the builder, not declared here
        self.assertTrue(set(group["unlisted"]) <= set(intake.atom_ids(LIBRARY / intake.IDS)))
        self.assertFalse(set(group["unlisted"]) & set(man["atoms"]))
        self.assertFalse(set(group["unlisted"]) & set(group["converted"]))

    def test_the_profile_accepts_the_overlay_s_carla_sources(self):
        want = {f"{b}+{s}" for b in (opub.SOURCE_V0, opub.SOURCE_V11) for s in opub.SOURCE_SUFFIX.values()}
        self.assertEqual(set(intake.CARLA.sources), want)
        self.assertEqual(list(intake.PROFILES), ["carla"])


class Aliases(_Tmp):
    def test_an_aliased_assumption_gets_its_alias_beside_it_with_the_same_value(self):
        doc = json.loads(trace())
        given = [[["asm.public_highway", True], ["asm.way_outside_business_district", True]],
                 [["asm.way_within_business_or_residential_district", False]],
                 [["asm.way_outside_business_district", False], ["asm.outside_business_district", True]],
                 [["asm.public_highway", True]]]
        doc["scenes"] = [dict(doc["scenes"][0], t=10 * i, assumptions=a) for i, a in enumerate(given)] \
            + [dict(doc["scenes"][0], t=50)]
        d = self.delivery("d", [rec("a", manifest())], json.dumps(doc).encode())
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        self.assertEqual([s.get("assumptions") for s in scenes(next(out.rglob("trace.json")))],
                         [[["asm.public_highway", True], ["asm.way_outside_business_district", True],
                           ["asm.outside_business_district", True]],
                          [["asm.way_within_business_or_residential_district", False],
                           ["asm.business_or_residential_district", False],
                           ["asm.inside_business_or_residential_district", False]],
                          given[2], given[3], None])
        self.assertEqual(next(iter(block["recordings"].values()))["aliased"],
                         {"asm.way_outside_business_district": 1, "asm.way_within_business_or_residential_district": 1})
        self.assertEqual(block["aliased_totals"], {"scenes": {"asm.way_outside_business_district": 1,
                                                              "asm.way_within_business_or_residential_district": 1},
                                                   "recordings": 1})
        self.assertEqual(block["assumption_aliases"], intake.fold_aliases(intake.ASSUMPTION_ALIASES))
        # taken in again, nothing is added
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertEqual(again["aliased_totals"], {"scenes": {}, "recordings": 0})

    def test_a_district_assumption_also_gets_the_inside_district_alias(self):
        doc = json.loads(trace())
        given = [[["asm.way_within_business_or_residential_district", True], ["asm.public_highway", True]],
                 [["asm.business_or_residential_district", False]],
                 [["asm.business_or_residential_district", True], ["asm.inside_business_or_residential_district", False]],
                 [["asm.way_within_business_or_residential_district", True],
                  ["asm.business_or_residential_district", True]]]
        doc["scenes"] = [dict(doc["scenes"][0], t=10 * i, assumptions=a) for i, a in enumerate(given)]
        d = self.delivery("d", [rec("a", manifest())], json.dumps(doc).encode())
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        inside = "asm.inside_business_or_residential_district"
        self.assertEqual([s.get("assumptions") for s in scenes(next(out.rglob("trace.json")))],
                         [[given[0][0], ["asm.business_or_residential_district", True], [inside, True], given[0][1]],
                          [given[1][0], [inside, False]],
                          given[2],
                          [given[3][0], [inside, True], given[3][1]]])
        self.assertEqual(block["aliased_totals"], {"scenes": {"asm.way_within_business_or_residential_district": 2,
                                                              "asm.business_or_residential_district": 1},
                                                   "recordings": 1})
        self.assertEqual(block["assumption_aliases"]["asm.way_within_business_or_residential_district"],
                         ["asm.business_or_residential_district", inside])
        self.assertEqual(block["assumption_aliases"]["asm.business_or_residential_district"], [inside])
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertEqual(again["aliased_totals"], {"scenes": {}, "recordings": 0})

    def test_an_aliased_intention_gets_its_alias_beside_it_with_the_same_value(self):
        doc = json.loads(trace())
        given = [[{"vehicle": 1, "target": 2, "source": "authored_scenario", "values": [["int.left_turn", True]]},
                  {"vehicle": 1, "target": 3, "source": "authored_scenario",
                   "values": [["int.left_turn", False], ["int.turn_left", True]]}],
                 [{"vehicle": 1, "target": 2, "source": "authored_scenario", "values": [["int.other", True]]}]]
        doc["scenes"] = [dict(doc["scenes"][0], t=10 * i, intents=v) for i, v in enumerate(given)] \
            + [dict(doc["scenes"][0], t=30)]
        d = self.delivery("d", [rec("a", manifest())], json.dumps(doc).encode())
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        got = [s.get("intents") for s in scenes(next(out.rglob("trace.json")))]
        self.assertEqual(got[0][0]["values"], [["int.left_turn", True], ["int.turn_left", True]])
        self.assertEqual(got[0][1], given[0][1])
        self.assertEqual(got[1:], [given[1], None])
        self.assertEqual(block["aliased_totals"], {"scenes": {"int.left_turn": 1}, "recordings": 1})
        self.assertEqual(block["intent_aliases"], dict(intake.INTENT_ALIASES))
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertEqual(again["aliased_totals"], {"scenes": {}, "recordings": 0})

    def test_a_suffix_names_the_output(self):
        d = self.delivery("d", [rec("a", manifest())])
        intake.build(intake.CARLA, [d], LIBRARY, jobs=1, min_free_gb=0, suffix="carla3")
        self.assertTrue(Path(str(d) + "-carla3").is_dir())
        self.assertFalse(Path(str(d) + "-carla").exists())


class StatesNotGiven(_Tmp):
    def test_every_entity_that_states_none_is_given_the_value_for_none(self):
        users = [dict(USERS[0], sig={"brake_lamp": True, "horn": True}), dict(USERS[1], sig={"hand_signal": "left"}),
                 {"track": 3, "classes": ["motor_vehicle"], "disabled": True}, {"track": 4, "sig": None}]
        signal = {"id": 8, "kind": "traffic_signal", "governs": [4], "governs_crossing": []}
        d = self.delivery("d", [rec("a", manifest())], trace(users=users, devices=(SIGN, signal)))
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        group = next(iter(block["manifests"].values()))
        written = {a for a in group["not_given"]}
        self.assertTrue({"sig.hand_signal", "sig.horn", "ru.disabled", "dev.governs_crossing"} <= written)
        for s in scenes(next(out.rglob("trace.json"))):
            self.assertEqual([u["sig"]["hand_signal"] for u in s["users"]], ["no_signal", "left", "no_signal", "no_signal"])
            self.assertEqual([u["sig"]["horn"] for u in s["users"]], [True, False, False, False])
            self.assertEqual([u["disabled"] for u in s["users"]], [False, False, True, False])
            self.assertEqual(s["users"][0]["sig"]["brake_lamp"], True)
            self.assertEqual([dv["governs_crossing"] for dv in s["devices"]], [[], []])
            # a state the manifest does not declare absent or leave unlisted is not written
            for x, entity, path, _none in intake.NOT_GIVEN:
                if x not in written:
                    *outer, key = path.split(".")
                    for e in s[intake.ENTITIES[entity]]:
                        self.assertIsNone(((e.get(outer[0]) or {}) if outer else e).get(key), x)
        man = json.loads(next(out.rglob("work/**/manifest.json")).read_bytes())
        for x in written:
            self.assertEqual(man["atoms"][x], "exact", x)
        rec_ = next(iter(block["recordings"].values()))["not_given"]
        self.assertEqual(rec_["sig.hand_signal"], {"given": 6, "stated": 2})
        self.assertEqual(rec_["sig.horn"], {"given": 6, "stated": 2})
        self.assertEqual(rec_["ru.disabled"], {"given": 6, "stated": 2})
        self.assertEqual(rec_["dev.governs_crossing"], {"given": 2, "stated": 2})
        self.assertEqual(block["not_given_totals"]["sig.hand_signal"], {"given": 6, "stated": 2, "recordings": 1})
        self.assertEqual(block["not_given"]["sig.door_open"], {"field": "users[].sig.doors_open", "value": []})
        # the output's dataset reads the atoms as observed; taken in again, nothing is given
        dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertTrue(all(c["given"] == 0 for c in again["not_given_totals"].values()))
        self.assertEqual(next(iter(again["manifests"].values()))["not_given"], {})

    def test_a_state_declared_absent_becomes_exact_and_one_observed_is_kept(self):
        onto = intake.target(LIBRARY, intake.CARLA)
        doc = json.loads(manifest())
        for x in ("sig.hand_signal", "sig.siren", "dev.governs_parking_space"):
            for state, want, group in (("absent", "exact", {x: "absent"}), ("estimate:source", "estimate:source", {}),
                                       ("exact", "exact", {})):
                atoms = dict(doc["atoms"], **{x: state})
                rule = intake.classify(atoms, intake.CARLA, onto)
                self.assertEqual({k: v for k, v in rule["not_given"].items() if k == x}, group, (x, state))
                self.assertNotIn(x, rule["excepted"])
                out = intake.convert_manifest(dict(doc, atoms=atoms), rule, intake.CARLA)
                self.assertEqual(out["atoms"][x], want, (x, state))

    def test_each_value_is_the_ontology_s_value_for_none_in_a_field_core_decodes(self):
        rows = {l.split("`")[1]: l for l in (LIBRARY.parent / "ontology/ATOMS.md").read_text().splitlines()
                if l.startswith("| `")}
        decode = (LIBRARY / "splits/full/TrafficSpec/Core/Runtime/Decode.lean").read_text()
        for atom, entity, path, none in intake.NOT_GIVEN:
            self.assertIn(atom, rows, atom)
            self.assertIn(entity, intake.ENTITIES, atom)
            self.assertIn(f'"{path.split(".")[-1]}"', decode, atom)
            if atom == "sig.hand_signal":
                self.assertIn(f"∈ {{{none},", rows[atom])
                self.assertIn("no arm signal given", rows[atom])
            else:
                self.assertIn(none, (False, ()), atom)
        self.assertEqual(len({a for a, *_ in intake.NOT_GIVEN}), len(intake.NOT_GIVEN))


def caravan_trace(positions: dict, subject: int = 26, facts: list | None = None) -> bytes:
    """Two scenes on a road whose lanes 2 and 3 run along x: each road user (track → position at the first
    scene) occupies the lane its y names (-2 lane 3, -6 lane 2) and the roadway 5; `facts` the first scene states."""
    def scene(t):
        users = [{"track": k, "classes": ["motor_vehicle"], "kin": {"position": [x + t, y], "heading": [1.0, -0.0]}}
                 for k, (x, y) in positions.items()]
        occ = [[k, {-2: 3, -6: 2}[y]] for k, (_x, y) in positions.items()] + [[k, 5] for k in positions]
        out = {"t": t, "subject": subject, "users": users, "occupancy_observed": True, "occupies": occ,
               "structures": [{"id": 2, "kind": "lane"}, {"id": 3, "kind": "lane"}, {"id": 5, "kind": "roadway"}],
               "devices": []}
        if facts and t == 0:
            out["facts"] = facts
        return out
    return json.dumps({"scenes": [scene(t) for t in (0, 50)]}).encode()


COLUMN = {25: (400, -2), 26: (335, -2), 27: (270, -2)}
OUTSIDER = {28: (362, -6)}


def caravan(outsider_becomes_member=False) -> dict:
    value = {"members": ["front", "ego", "rear"], "ordering_front_to_rear": ["front", "ego", "rear"]}
    if outsider_becomes_member is not None:
        value["outsider_becomes_member"] = outsider_becomes_member
    return {"variable_assignments": {"caravan_membership": {"kind": "world_setup", "value": value}}}


class TravelGroup(_Tmp):
    def taken_in(self, traces: dict, records: dict, metadata: dict | None = None):
        """The intake of a delivery of one recording per key of `traces`, each with its case definition."""
        rs = [rec(k, manifest()) for k in traces]
        dl = tpub.make_pub(self.root / "d-pub", rs, sup=False, traces={r["rid"]: traces[r["rid"][0]] for r in rs})
        mans = {sha(r["manifest"]): (json.loads(r["manifest"])["source"], opub.PRIOR) for r in rs}
        pin = tpub.pins(dl)["src-sha"] | {"manifests": mans, "shared": sha(rs[0]["manifest"])}
        with mock.patch.object(opub, "DELIVERIES", {"src-sha": pin}):
            opub.build(dl, self.root / "d", r9_library.library(), jobs=1)
        d = self.root / "d"
        folders = {}
        for f in (d / "work/demo-train").iterdir():
            key = f.name.split("--")[1][0]
            folders[key] = f
            if records.get(key) is not None:
                (f / "evidence/accepted_case_definition.json").write_text(json.dumps(records[key]))
            if (metadata or {}).get(key):
                m = json.loads((f / "metadata.json").read_bytes())
                (f / "metadata.json").write_text(json.dumps(dict(m, **metadata[key]), indent=2) + "\n")
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        got = {}
        for k, f in folders.items():
            o = out / f.relative_to(d)
            got[k] = {"scenes": scenes(o / "trace.json"), "manifest": json.loads((o / "manifest.json").read_bytes()),
                      "record": block["recordings"][next(r for r in block["recordings"] if r.startswith(k))]["travel_group"]}
        return out, block, got

    @staticmethod
    def facts(scene: dict, fid: str = intake.TRAVEL_GROUP_FACT) -> dict:
        return {tuple(f["users"]): f["value"] for f in scene.get("facts") or [] if f["id"] == fid}

    ALIAS = dict(intake.FACT_ALIASES)[intake.TRAVEL_GROUP_FACT]

    def test_a_matched_column_is_one_group_and_an_outsider_is_outside_only_where_the_record_says_so(self):
        tr = caravan_trace(COLUMN | OUTSIDER)
        out, block, got = self.taken_in({"a": tr, "b": tr}, {"a": caravan(False), "b": caravan(None)})
        members = [(x, y) for x in COLUMN for y in COLUMN if x != y]
        false = [p for m in COLUMN for p in ((m, 28), (28, m))]
        for s in got["a"]["scenes"]:
            self.assertEqual(self.facts(s), {**{p: True for p in members}, **{p: False for p in false}})
        for s in got["b"]["scenes"]:
            self.assertEqual(self.facts(s), {p: True for p in members})
        self.assertEqual(got["a"]["record"], {"lane": 3, "tracks": {"front": 25, "ego": 26, "rear": 27}, "outsiders": [28],
                                              "written": {"true": 12, "false": 12}, "stated": 0,
                                              "places": ["evidence/accepted_case_definition.json:variable_assignments"]})
        self.assertEqual(got["b"]["record"]["written"], {"true": 12, "false": 0})
        for k in "ab":
            self.assertEqual(got[k]["manifest"]["facts"], [intake.TRAVEL_GROUP_FACT, self.ALIAS])
            for s in got[k]["scenes"]:        # the alias states every pair the fact states, with its value
                self.assertEqual(self.facts(s, self.ALIAS), self.facts(s))
        self.assertNotIn("facts", json.loads((out / "inputs/shared/manifest.json").read_bytes()))
        self.assertEqual(block["travel_group_totals"], {"written": {"true": 24, "false": 12, "recordings": 2},
                                                        "not_written": {}})
        self.assertEqual(block["travel_group"]["fact"], intake.TRAVEL_GROUP_FACT)
        self.assertEqual(block["fact_aliases"], dict(intake.FACT_ALIASES))
        # the output's dataset reads every digest; taken in again, nothing is added
        dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        again = self.run_intake(out)[str(out) + "-carla"]
        rec_a = next(r for k, r in again["recordings"].items() if k.startswith("a"))
        self.assertEqual(rec_a["travel_group"]["written"], {"true": 0, "false": 0})
        self.assertEqual(rec_a["travel_group"]["stated"], 24)
        self.assertEqual(rec_a["trace_sha256"], rec_a["trace_sha256_before"])
        self.assertEqual(rec_a["manifest_sha256"], rec_a["manifest_sha256_before"])

    def test_nothing_is_written_where_the_column_is_not_the_record_s(self):
        wrong = {"n": caravan_trace(COLUMN | {28: (362, -2)}),     # a fourth road user in the subject's lane
                 "s": caravan_trace(COLUMN | OUTSIDER, subject=25),  # the subject at the front
                 "r": caravan_trace(COLUMN | OUTSIDER),              # no record
                 "x": caravan_trace(COLUMN | OUTSIDER)}              # its records disagree
        meta = {"x": {"published_record": {"variable_assignments": caravan(True)["variable_assignments"]}}}
        out, block, got = self.taken_in(wrong, {"n": caravan(), "s": caravan(), "x": caravan()}, meta)
        for k, g in got.items():
            self.assertTrue(all(not self.facts(s) for s in g["scenes"]), k)
            self.assertNotIn("facts", g["manifest"], k)
        self.assertEqual(got["n"]["record"], {"reason": "4 road users occupy the subject's lane 3; the record orders 3"})
        self.assertEqual(got["s"]["record"],
                         {"reason": "the subject is road user 1 from the front of lane 3, not the record's ego"})
        self.assertEqual(got["r"]["record"], {"reason": "no record"})
        self.assertIn("differ", got["x"]["record"]["reason"])
        self.assertEqual(block["travel_group_totals"]["written"], {"true": 0, "false": 0, "recordings": 0})
        self.assertEqual(sum(block["travel_group_totals"]["not_written"].values()), 4)

    def test_a_fact_the_trace_states_is_kept(self):
        stated = [{"id": intake.TRAVEL_GROUP_FACT, "users": [25, 26], "value": False},
                  {"id": "fact.other", "users": [25], "value": True}]
        out, block, got = self.taken_in({"a": caravan_trace(COLUMN, facts=stated)}, {"a": caravan()})
        first, second = got["a"]["scenes"]
        self.assertEqual(first["facts"][:3], [stated[0], dict(stated[0], id=self.ALIAS), stated[1]])
        self.assertEqual(self.facts(first, self.ALIAS), self.facts(first))
        self.assertEqual(self.facts(first)[(25, 26)], False)
        self.assertEqual(self.facts(first)[(26, 25)], True)
        self.assertEqual(len(self.facts(first)), 6)
        self.assertEqual(self.facts(second), {p: True for p in self.facts(second)})
        self.assertEqual((got["a"]["record"]["written"], got["a"]["record"]["stated"]), ({"true": 11, "false": 0}, 1))


class UnlistedKinds(_Tmp):
    def test_a_kind_the_manifest_never_listed_is_refused_when_the_trace_lists_it(self):
        ramp = {"id": 9, "kind": "ramp_lane", "boundary": [[0, 0], [1, 0], [1, 1]]}
        d = self.delivery("d", [rec("a", manifest())], trace(structures=(LANE, ramp)))
        self.refused([d], "lists \\['ramp_lane'\\] positively")


class Refusals(_Tmp):
    def test_a_source_the_profile_does_not_accept_is_refused(self):
        d = self.delivery("d", [rec("a", manifest("nuplan-adapter-v1"))])
        self.refused([d], "is not one profile carla accepts")

    def test_a_profile_listing_a_membership_atom_as_an_attribute_is_refused(self):
        d = self.delivery("d", [rec("a", manifest())])
        bad = replace(intake.CARLA, value_attributes=intake.CARLA.value_attributes + ("ru.taxicab",))
        self.refused([d], "not attribute atoms of the target ontology", profile=bad)

    def test_a_class_listed_positively_under_an_absent_declaration_is_refused(self):
        both = [{"track": 1, "classes": ["motor_vehicle", "taxicab"], "unobserved_classes": []}]
        d = self.delivery("d", [rec("a", manifest())], trace(users=both))
        self.refused([d], "lists \\['taxicab'\\] positively")

    def test_a_kind_present_in_a_scene_is_refused(self):
        rail = {"id": 9, "kind": "railway_track", "boundary": [[0, 0], [1, 0], [1, 1]]}
        d = self.delivery("d", [rec("a", manifest())], trace(structures=(LANE, rail)))
        self.refused([d], "lists \\['railway_track'\\] positively")

    def test_output_written_once_and_disk_floor(self):
        d = self.delivery("d", [rec("a", manifest())])
        self.refused([d], "would leave", min_free_gb=1e9)
        self.run_intake(d)
        with self.assertRaisesRegex(intake.IntakeError, "exists"):
            self.run_intake(d)

    def test_a_trace_that_is_not_the_metadata_s_is_refused(self):
        d = self.delivery("d", [rec("a", manifest())])
        t = next(d.rglob("trace.json"))
        t.write_bytes(t.read_bytes().replace(b"13.5", b"13.6"))
        self.refused([d], "is not the")


class Idempotence(_Tmp):
    def test_running_twice_changes_nothing(self):
        d = self.mixed()
        self.run_intake(d)
        once = Path(str(d) + "-carla")
        block = self.run_intake(once)[str(once) + "-carla"]
        self.assertTrue(all(not g["converted"] for g in block["manifests"].values()))
        self.assertTrue(all(not v for c in block["recordings"].values() for v in c["removed"].values()))
        twice = Path(str(once) + "-carla")
        files = sorted(str(p.relative_to(once)) for p in once.rglob("*") if p.is_file())
        self.assertEqual(files, sorted(str(p.relative_to(twice)) for p in twice.rglob("*") if p.is_file()))
        for f in files:
            if f != "OVERLAY.json":
                self.assertEqual((once / f).read_bytes(), (twice / f).read_bytes(), f)
        self.assertIn("earlier", json.loads((twice / "OVERLAY.json").read_bytes())["intake"])


if __name__ == "__main__":
    unittest.main()
