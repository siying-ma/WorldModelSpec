"""A `blind` witness is unknown only for the atoms its manifest masks, and Core computes the relations
between road users from their kinematics where the source does not supply them. A blind scenario that
masks such a relation alone leaves it computed again, and one that masks an input alone leaves the
relation unknown under its own name, which the manifest does not mask: the validator returns both,
naming the masks to add, and leaves a mask that blanks what it masks, or an atom Core never computes,
alone. What Core computes from what is Core's own evaluation (`scripts/MaskDependencies.lean`), so
these tests run on the real export; they are skipped, and so not verified, where the toolchain or the
built Core is absent."""
import json
import unittest

from harness.checks import validate_a
from harness.lean import lean, surface
from harness.model.blueprint import ConceptRecord, Node
from harness.store import paths
from scripts.tests import test_precondition_continuity as P
from scripts.tests.test_candidate import node_rec
from scripts.tests.test_review_routing import ONTO

NID, CID = "TEST_BM_1", "drv.interaction.test_close"


def concept(*atoms: str, masked=None) -> ConceptRecord:
    rec = {"concept_id": CID, "kind": "formula", "contract": "c", "args": [{"name": "a", "sort": "track"}, {"name": "b", "sort": "track"}],
           "params": [], "elements": [{"atoms": list(atoms)}]}
    if masked is not None:
        rec["scenarios"] = [{"name": "blind", "expected": "unknown", "narrative": "n", "masked": masked}]
    return ConceptRecord(rec)


def errors(masked: list[str], *concept_atoms: str) -> list[str]:
    """The check on a node that reads `kin.speed` itself and `concept_atoms` through a concept it calls."""
    n = Node(node_rec(NID, [CID], scenarios=[{"name": "blind", "expected": "unknown", "narrative": "n", "masked": masked}]))
    reads = validate_a.readable_atoms(n, ONTO, validate_a.concept_atom_map(ONTO, {}, [concept(*concept_atoms)]))
    return validate_a.check_blind_mask(n.id, n.get("scenarios"), reads)


@unittest.skipUnless(P.TOOLCHAIN, P.SKIP)
class Export(unittest.TestCase):
    """The map is Core's: the relations it computes, from what, and nothing it does not compute."""

    def test_the_relations_core_computes_and_their_inputs(self):
        deps = surface.mask_dependencies()
        gap = deps["rel.surface_gap"]
        self.assertTrue(gap["computed"])
        self.assertEqual(sorted(sorted(s) for s in gap["sufficient"]), [["kin.extent"], ["kin.heading"], ["kin.position"]])
        self.assertIn(frozenset({"rel.occupies"}), deps["rel.ahead_behind_in_lane"]["sufficient"])
        self.assertIn("rel.occupies", deps["rel.ahead_behind_in_lane"]["cascade"])
        # contact falls back to the gap, which falls back to the footprints
        self.assertTrue(all("rel.surface_gap" in s for s in deps["rel.contact"]["sufficient"]))
        for measured_only in ("rel.visible", "rel.occupies", "kin.speed"):
            self.assertFalse((deps.get(measured_only) or {}).get("computed"), measured_only)

    def test_every_relation_between_road_users_is_probed(self):
        code, out = lean.lean_run(paths.LIBRARY, surface.MASK_DEPENDENCIES_EXPORTER)
        self.assertEqual(code, 0, out[-2000:])
        export = json.loads(out.strip().splitlines()[-1])
        # occupancy and contact with a structure relate a road user to a region, which the probe does not read
        rel = sorted(a for a in ONTO.atom_ids if a.startswith("rel.") and a != "rel.occupies")
        self.assertEqual([a for a in rel if a not in export["probed"]], [])
        self.assertEqual([n for n in export["unprobed"] if n.startswith("rel_") and n not in ("rel_occupies", "rel_contact_structure")], [])


@unittest.skipUnless(P.TOOLCHAIN, P.SKIP)
class Check(unittest.TestCase):

    def test_a_computed_relation_masked_alone_is_returned_with_its_inputs(self):
        errs = errors(["rel.surface_gap"], "rel.surface_gap")
        self.assertEqual(len(errs), 1, errs)
        self.assertIn("`rel.surface_gap`", errs[0])
        for i in ("kin.position", "kin.heading", "kin.extent"):
            self.assertIn(f"`{i}`", errs[0])

    def test_the_relation_masked_with_an_input_passes(self):
        self.assertEqual(errors(["rel.surface_gap", "kin.extent"], "rel.surface_gap"), [])
        self.assertEqual(errors(["rel.ahead_behind_in_lane", "rel.occupies"], "rel.ahead_behind_in_lane", "rel.occupies"), [])

    def test_an_input_masked_alone_is_returned_naming_the_relation(self):
        errs = errors(["rel.occupies"], "rel.ahead_behind_in_lane", "rel.occupies")
        self.assertEqual(len(errs), 1, errs)
        self.assertIn("leaves `rel.ahead_behind_in_lane`", errs[0])
        self.assertIn("{`rel.ahead_behind_in_lane`}", errs[0])

    def test_a_remedy_names_what_it_leaves_unknown_in_turn(self):
        # masking the extent beside the gap leaves contact unknown, which the record also reads
        errs = errors(["rel.surface_gap"], "rel.surface_gap", "rel.contact")
        self.assertIn("{`kin.extent`, `rel.contact`}", errs[0])
        self.assertEqual(errors(["rel.surface_gap", "kin.extent", "rel.contact"], "rel.surface_gap", "rel.contact"), [])

    def test_an_atom_core_does_not_compute_is_unaffected(self):
        self.assertEqual(errors(["kin.speed"], "rel.surface_gap"), [])
        self.assertEqual(errors(["rel.visible"], "rel.visible"), [])
        # a computed relation the record does not read is not the scenario's concern
        self.assertEqual(errors(["kin.speed", "rel.bearing"], "rel.surface_gap"), [])

    def test_a_concept_record_is_held_to_it(self):
        out = validate_a.validate_concepts([concept("rel.ahead_behind_in_lane", masked=["rel.ahead_behind_in_lane"])], [], ONTO, {}, [])
        self.assertTrue(any("masks `rel.ahead_behind_in_lane`" in r for r in out[0].reasons), out[0].reasons)
        out = validate_a.validate_concepts([concept("rel.ahead_behind_in_lane", "rel.occupies",
                                                    masked=["rel.ahead_behind_in_lane", "rel.occupies"])], [], ONTO, {}, [])
        self.assertFalse([r for r in out[0].reasons if "blind scenario masks" in r and "Core" in r], out[0].reasons)


if __name__ == "__main__":
    unittest.main()
