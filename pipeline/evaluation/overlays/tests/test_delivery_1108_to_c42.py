"""The 1108 → c42 overlay on small synthetic deliveries against the ontology they are pinned to (r9): the migrated
manifest and road users, the pins on the target ontology, and the refusals. No delivery is read.

    python -m unittest discover -s pipeline/evaluation/overlays/tests
"""
import csv
import hashlib
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import r9_library  # noqa: E402
import delivery_1108_to_c42 as o  # noqa: E402
from recorded import dataset  # noqa: E402

#: the ontology the overlays are pinned to (r9), not this tree's
LIBRARY = r9_library.library()
IDS = "splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean"


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def source_manifest() -> bytes:
    """A v11-shaped manifest over the pinned (r9) ontology: every atom the overlay adds is missing, the two
    removed classes are listed absent, `sig.hand_signal` is left unlisted, the rest `exact`."""
    full = o.atom_ids(LIBRARY / IDS)
    added = set(o.UNMEASURED) | {f"ru.{n}" for ns in o.SPLIT.values() for n in ns}
    atoms = {a: "exact" for a in full if a not in added and a not in o.SOURCE_UNLISTED}
    atoms |= {f"ru.{c}": "absent" for c in o.SPLIT}
    return (json.dumps({"source": o.PIN_MANIFEST_SOURCE, "reid_gap": 0, "atoms": atoms}, indent=2) + "\n").encode()


def trace(users: list[dict], structures: list[dict] | None = None) -> bytes:
    return json.dumps({"scenes": [{"t": t, "subject": 1, "users": users, **({"structures": structures} if structures else {})}
                                  for t in (0, 50)]}).encode()


def make_delivery(root: Path, tr: bytes, man: bytes | None = None) -> Path:
    """One recording in the delivery layout the overlay and `recorded.dataset` read."""
    man = man or source_manifest()
    rel = Path("work") / dataset.SET / "C1--NRS-1" / "case-a--aaa111"
    (root / rel).mkdir(parents=True)
    (root / rel / "trace.json").write_bytes(tr)
    (root / rel / "manifest.json").write_bytes(man)
    (root / rel / "metadata.json").write_text(json.dumps(
        {"recording_id": "aaa111", "case_id": "case-a", "law_id": "NRS-1", "expected_label": "compliant",
         "judgment_sweep": False, "trace_sha256": sha(tr), "manifest_sha256": sha(man)}))
    with (root / "recordings.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, dataset.CSV_FIELDS)
        w.writeheader()
        w.writerow({"recording_id": "aaa111", "case_id": "case-a", "cell_id": "C1", "law_id": "NRS-1",
                    "video": str(rel / "video.webm"), "trace": str(rel / "trace.json"),
                    "metadata": str(rel / "metadata.json")})
    (root / "inputs/shared").mkdir(parents=True)
    (root / "inputs/shared/manifest.json").write_bytes(man)
    s = root / "sets" / dataset.SET
    s.mkdir(parents=True)
    (s / "manifest.json").write_bytes(man)
    (s / "scope.json").write_text(json.dumps({"set_id": dataset.SET, "split": "training", "source_version": "scope-sv"}))
    (s / "selection.json").write_text(json.dumps(
        {"source_version": "sel-sv", "members": [{"recording_id": "aaa111", "split": "training", "status": "accepted"}]}))
    return root


class Overlay(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def pins(self, man: bytes):
        return mock.patch.multiple(o, PIN_SCOPE_SOURCE_VERSION="scope-sv", PIN_SELECTION_SOURCE_VERSION="sel-sv",
                                   PIN_MANIFEST_SHA256=sha(man))

    def build(self, users: list[dict], structures: list[dict] | None = None) -> tuple[dict, list[dict], dict]:
        man = source_manifest()
        dl = make_delivery(self.root / "dl", trace(users, structures), man)
        with self.pins(man):
            rec = o.build(dl, self.root / "out", LIBRARY, jobs=1)
        out = self.root / "out"
        self.scenes = json.loads((out / "work/demo-train/C1--NRS-1/case-a--aaa111/trace.json").read_bytes())["scenes"]
        return rec, self.scenes[0]["users"], json.loads((out / "inputs/shared/manifest.json").read_text())

    def test_classified_user_gets_trimobile_and_tow_car_unobserved(self):
        rec, users, _ = self.build([
            {"track": 1, "classes": ["motor_vehicle", "motorcycle"], "unobserved_classes": ["tour_bus_or_limousine"]},
            {"track": 2, "classes": ["pedestrian"]},
            {"track": 3, "unobserved_classes": ["trailer_or_combination"]}])
        self.assertEqual(users, [
            {"track": 1, "classes": ["motor_vehicle", "motorcycle"],
             "unobserved_classes": ["tour_or_shuttle_bus", "limousine", "tow_car", "trimobile"]},
            {"track": 2, "classes": ["pedestrian"], "unobserved_classes": ["tow_car", "trimobile"]},
            {"track": 3, "unobserved_classes": ["trailer", "vehicle_combination"]}])
        self.assertEqual(rec["trace_changes"]["unobserved trimobile added (classified user)"], 4)
        self.assertEqual(rec["trace_changes"]["unobserved tow_car added (classified user)"], 4)
        self.assertEqual(rec["trace_changes"]["users_without_classes"], 2)

    def test_manifest_declares_new_atoms_absent_and_no_facts(self):
        rec, _, man = self.build([{"track": 1, "classes": ["motor_vehicle"]}])
        for a in ("dev.governs_sidewalk", "dev.governs_parking_space", "ru.trimobile", "ru.tow_car"):
            self.assertEqual(man["atoms"][a], "absent", a)
        self.assertNotIn("facts", man)
        self.assertEqual(sorted(set(o.atom_ids(LIBRARY / IDS)) - set(man["atoms"])), sorted(o.SOURCE_UNLISTED))
        self.assertEqual(man["source"], "traffic-spec-source-capabilities-v11+c42-class-split-v5-r9")
        self.assertEqual(man["built_from"]["ontology"], {"atom_ids_sha256": o.PIN_ONTOLOGY_ATOM_IDS_SHA256,
                                                         "atoms_md_sha256": o.PIN_ONTOLOGY_ATOMS_MD_SHA256})
        self.assertEqual(rec["manifest_changes"]["declared_absent"], o.UNMEASURED)

    def test_region_grade_and_curvature_are_dropped_and_never_given_to_users(self):
        road = {"id": 4, "kind": "roadway", "boundary": [[0, 0], [9, 0], [9, 9]], "grade": 0.05, "curvature": -0.01,
                "sight_distance": 80}
        users = [{"track": 1, "classes": ["motor_vehicle"], "kin": {"position": [1, 1], "heading": [1, 0]}}]
        rec, out_users, man = self.build(users, [road, {"id": 5, "kind": "sidewalk", "boundary": [[0, 9], [9, 9], [9, 10]]}])
        for sc in self.scenes:
            self.assertEqual(sc["structures"], [{k: v for k, v in road.items() if k not in ("grade", "curvature")},
                                                {"id": 5, "kind": "sidewalk", "boundary": [[0, 9], [9, 9], [9, 10]]}])
            for u in sc["users"]:
                self.assertFalse({"road_grade", "road_curvature"} & set(u), u)
        self.assertEqual(out_users[0]["kin"], users[0]["kin"])
        self.assertEqual((man["atoms"]["st.grade"], man["atoms"]["st.curvature"]), ("absent", "absent"))
        self.assertEqual(rec["manifest_changes"]["per_user_declared_absent"], {"st.grade": "exact", "st.curvature": "exact"})
        self.assertEqual((rec["trace_changes"]["structure grade dropped"], rec["trace_changes"]["structure curvature dropped"]), (2, 2))
        self.assertIn("st.grade and st.curvature", " ".join(man["built_from"]["rulings"]))

    def test_refuses_a_road_user_carrying_a_per_user_grade_or_curvature(self):
        for key in ("road_grade", "road_curvature"):
            with self.subTest(key=key):
                root = self.root / key
                man = source_manifest()
                dl = make_delivery(root / "dl", trace([{"track": 1, "classes": ["motor_vehicle"], key: 0.02}]), man)
                with self.pins(man), self.assertRaisesRegex(o.OverlayError, rf"\['{key}'\], a key this source predates"):
                    o.build(dl, root / "out", LIBRARY, jobs=1)
                self.assertFalse((root / "out").exists())

    def test_pins_hold_on_the_r9_library(self):
        self.assertEqual(o.target_ontology(LIBRARY)["atom_ids_sha256"], o.PIN_ONTOLOGY_ATOM_IDS_SHA256)

    def test_refuses_another_ontology(self):
        lib = self.root / "pipeline/traffic-spec-agent/library"
        (lib / IDS).parent.mkdir(parents=True)
        (lib.parent / "ontology").mkdir(parents=True)
        shutil.copyfile(LIBRARY.parent / "ontology/ATOMS.md", lib.parent / "ontology/ATOMS.md")
        ids = (LIBRARY / IDS).read_text()
        (lib / IDS).write_text(ids.replace('  "ru.trimobile",\n', ""))
        with self.assertRaisesRegex(o.OverlayError, r"lacks \['ru.trimobile'\]"):
            o.target_ontology(lib)
        (lib / IDS).write_text(ids.replace('  "ru.motorcycle",\n', ""))
        with self.assertRaisesRegex(o.OverlayError, "not the ontology this overlay is pinned to"):
            o.target_ontology(lib)
        (lib / IDS).write_text(ids)
        (lib.parent / "ontology/ATOMS.md").write_text("# another contract\n")
        with self.assertRaisesRegex(o.OverlayError, "not the ontology this overlay is pinned to"):
            o.target_ontology(lib)
        (lib.parent / "ontology/ATOMS.md").write_bytes((LIBRARY.parent / "ontology/ATOMS.md").read_bytes())
        self.assertEqual(o.target_ontology(lib)["atom_ids_sha256"], o.PIN_ONTOLOGY_ATOM_IDS_SHA256)

    def test_refuses_a_removed_or_predated_class_listed_positively(self):
        for cls in ("tour_bus_or_limousine", "trailer_or_combination", "trimobile", "tow_car"):
            with self.subTest(cls=cls):
                root = self.root / cls
                man = source_manifest()
                dl = make_delivery(root / "dl", trace([{"track": 1, "classes": ["motor_vehicle", cls]}]), man)
                with self.pins(man), self.assertRaisesRegex(o.OverlayError, rf"classified \['{cls}'\]"):
                    o.build(dl, root / "out", LIBRARY, jobs=1)
                self.assertFalse((root / "out").exists())
                self.assertFalse((root / "out.partial").exists())

    def test_refuses_a_manifest_already_listing_a_new_atom(self):
        doc = json.loads(source_manifest())
        doc["atoms"]["dev.governs_sidewalk"] = "absent"
        with self.assertRaisesRegex(o.OverlayError, "dev.governs_sidewalk is already listed"):
            o.migrate_manifest(doc, o.target_ontology(LIBRARY), {})

    def test_refuses_another_delivery(self):
        man = source_manifest()
        dl = make_delivery(self.root / "dl", trace([{"track": 1, "classes": ["motor_vehicle"]}]), man)
        with self.assertRaisesRegex(o.OverlayError, "this overlay is pinned to"):
            o.build(dl, self.root / "out", LIBRARY, jobs=1)
        self.assertFalse((self.root / "out").exists())


if __name__ == "__main__":
    unittest.main()
