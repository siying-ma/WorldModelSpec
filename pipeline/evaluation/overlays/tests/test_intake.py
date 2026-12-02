"""The per-parser intake (CARLA profile) on synthetic deliveries written by the published-delivery overlay
(pinned to r9), processed under this tree's ontology: each manifest converts by its own declarations, the
exception groups, the source rule, the digests the dataset builder checks, idempotence and the refusals.
No delivery is read.

    python -m unittest discover -s pipeline/evaluation/overlays/tests
"""
import hashlib
import json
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
                       ("sig.horn", "boolean state left as delivered"), ("ru.disabled", "boolean state left as delivered"),
                       ("dev.governs_sidewalk", "boolean state left as delivered"),
                       ("dev.governs_parking_space", "boolean state left as delivered"),
                       ("rel.visible", "attribute beyond both lists")):
            self.assertEqual(exc[x], why, x)
        man = json.loads((Path(str(d) + "-carla") / "inputs/shared/manifest.json").read_bytes())
        for x in exc:
            self.assertEqual(man["atoms"][x], "absent", x)
        # atoms of this tree the r9 manifest never listed are left to the builder, not declared here
        self.assertIn("dev.governs_crossing", group["unlisted"])
        self.assertEqual(group["not_given"], {"sig.hand_signal": "unlisted"})
        self.assertTrue(set(group["unlisted"]) <= set(intake.atom_ids(LIBRARY / intake.IDS)))
        self.assertFalse(set(group["unlisted"]) & set(man["atoms"]))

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
                           ["asm.business_or_residential_district", False]],
                          given[2], given[3], None])
        self.assertEqual(next(iter(block["recordings"].values()))["aliased"],
                         {"asm.way_outside_business_district": 1, "asm.way_within_business_or_residential_district": 1})
        self.assertEqual(block["aliased_totals"], {"scenes": {"asm.way_outside_business_district": 1,
                                                              "asm.way_within_business_or_residential_district": 1},
                                                   "recordings": 1})
        self.assertEqual(block["assumption_aliases"], dict(intake.ASSUMPTION_ALIASES))
        # taken in again, nothing is added
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertEqual(again["aliased_totals"], {"scenes": {}, "recordings": 0})

    def test_a_suffix_names_the_output(self):
        d = self.delivery("d", [rec("a", manifest())])
        intake.build(intake.CARLA, [d], LIBRARY, jobs=1, min_free_gb=0, suffix="carla3")
        self.assertTrue(Path(str(d) + "-carla3").is_dir())
        self.assertFalse(Path(str(d) + "-carla").exists())


class SignalsNotGiven(_Tmp):
    def test_no_hand_signal_is_given_to_every_road_user_that_states_none(self):
        users = [dict(USERS[0], sig={"brake_lamp": True}), dict(USERS[1], sig={"hand_signal": "left"}),
                 {"track": 3, "classes": ["motor_vehicle"]}, {"track": 4, "sig": None}]
        d = self.delivery("d", [rec("a", manifest())], trace(users=users))
        block = self.run_intake(d)[str(d) + "-carla"]
        out = Path(str(d) + "-carla")
        for s in scenes(next(out.rglob("trace.json"))):
            self.assertEqual([u.get("sig") for u in s["users"]],
                             [{"brake_lamp": True, "hand_signal": "no_signal"}, {"hand_signal": "left"},
                              {"hand_signal": "no_signal"}, {"hand_signal": "no_signal"}])
        for f in ("inputs/shared/manifest.json", "sets/demo-train/manifest.json"):
            self.assertEqual(json.loads((out / f).read_bytes())["atoms"]["sig.hand_signal"], "exact", f)
        man = json.loads(next(out.rglob("work/**/manifest.json")).read_bytes())
        self.assertEqual(list(man["atoms"])[-1], "sig.hand_signal")
        self.assertEqual(man["atoms"]["sig.hand_signal"], "exact")
        self.assertEqual(next(iter(block["recordings"].values()))["not_given"], {"sig.hand_signal": {"given": 6, "stated": 2}})
        self.assertEqual(block["not_given_totals"], {"sig.hand_signal": {"given": 6, "stated": 2, "recordings": 1}})
        self.assertEqual(block["not_given"], {"sig.hand_signal": "no_signal"})
        # the output's dataset reads the atom as observed; taken in again, nothing is given
        dataset.build(out, self.root / "ds", LIBRARY, jobs=1)
        again = self.run_intake(out)[str(out) + "-carla"]
        self.assertEqual(again["not_given_totals"], {"sig.hand_signal": {"given": 0, "stated": 8, "recordings": 0}})
        self.assertEqual(next(iter(again["manifests"].values()))["not_given"], {})

    def test_a_hand_signal_declared_absent_becomes_exact_and_one_observed_is_kept(self):
        # the overlay never lists the atom (r9); a manifest that does is read by the same rule
        onto = intake.target(LIBRARY, intake.CARLA)
        doc = json.loads(manifest())
        for state, want, group in (("absent", "exact", {"sig.hand_signal": "absent"}),
                                   ("estimate:arm_pose", "estimate:arm_pose", {}), ("exact", "exact", {})):
            atoms = dict(doc["atoms"], **{"sig.hand_signal": state})
            rule = intake.classify(atoms, intake.CARLA, onto)
            self.assertEqual(rule["not_given"], group, state)
            self.assertNotIn("sig.hand_signal", rule["excepted"])
            out = intake.convert_manifest(dict(doc, atoms=atoms), rule, intake.CARLA)
            self.assertEqual(list(out["atoms"]), list(atoms))
            self.assertEqual(out["atoms"]["sig.hand_signal"], want, state)

    def test_the_value_given_is_the_ontology_s_value_for_no_signal(self):
        row = next(l for l in (LIBRARY.parent / "ontology/ATOMS.md").read_text().splitlines()
                   if l.startswith("| `sig.hand_signal` |"))
        for atom, none in intake.NOT_GIVEN:
            self.assertEqual((atom, none), ("sig.hand_signal", "no_signal"))
            self.assertIn(f"∈ {{{none},", row)
            self.assertIn("no arm signal given", row)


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
