"""Development regression tests for the definitions the road-user class contracts cite: both aggregate
sessions are shown them, a mapping may quote them, and they enter the admission digests."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.checks import aggregates as checks
from harness.model import ontology
from harness.phases import aggregate
from harness.store import paths

from scripts.tests.test_aggregate_gate import FakeRun

ONTO = ontology.load(paths.REPO / "ontology" / "ATOMS_train.md")
CLASSES = checks.road_user_classes(ONTO)
DEFS = {d["id"]: d for d in (json.loads(l) for l in (paths.REPO / "laws" / "example" / "train" / "definitions.jsonl").open()
                             if l.strip())}
WAGON = {"id": "DEF-TST-900A-010", "title": "", "source": "TST 900A.010",
         "text": "“Wagon” means every device upon which a person may be carried, except devices moved by human power."}
CART = {"id": "DEF-TST-900A-020", "title": "", "source": "TST 900A.020", "text": "“Cart” means a motor vehicle with four wheels."}
BARROW = {"id": "DEF-TST-900A-030", "title": "", "source": "TST 900A.030", "text": "“Barrow” means a device pushed by hand."}
MOTOR = {"id": "DEF-TST-900A-005", "title": "", "source": "TST 900A.005",
         "text": "“Motor vehicle” means every self-propelled device. The term does not include a scooter."}
FAKE = {d["id"]: d for d in (WAGON, CART, BARROW)}
TABLE = {"laws": {"TST-900B-100": [{"term": "wagon", "status": "resolved", "definition": WAGON["id"], "step": "general_chapter",
                                    "chain": [WAGON["id"]], "candidates": [WAGON["id"]]}]}}
AID = "DEF-TST-900A-010::wagon"
SCOOTER = {"id": "DEF-TST-900A-040", "title": "", "source": "TST 900A.040",
           "text": "“Scooter” means a device with a handlebar that is not a motor vehicle."}
#: The cart's definition uses "motor vehicle", resolved to the motor vehicle's definition; its use of
#: "barrow" is withheld. The motor vehicle's definition uses "scooter", whose definition uses "motor
#: vehicle" again (a cycle) and "barrow", which is posted above but resolved for neither of them.
WITH_USES = {**FAKE, MOTOR["id"]: MOTOR, SCOOTER["id"]: SCOOTER}
TABLE_USES = {**TABLE, "uses": {
    CART["id"]: [
        {"from": CART["id"], "term": "motor vehicle", "status": "resolved", "step": "own_chapter", "definition": MOTOR["id"],
         "chain": [MOTOR["id"]]},
        {"from": CART["id"], "term": "barrow", "status": "withheld", "step": "own_chapter", "definition": BARROW["id"],
         "chain": [BARROW["id"]]}],
    MOTOR["id"]: [
        {"from": MOTOR["id"], "term": "scooter", "status": "resolved", "step": "own_chapter", "definition": SCOOTER["id"],
         "chain": [SCOOTER["id"]]}],
    SCOOTER["id"]: [
        {"from": SCOOTER["id"], "term": "motor vehicle", "status": "resolved", "step": "own_chapter", "definition": MOTOR["id"],
         "chain": [MOTOR["id"]]}]}}


class StubOntology:
    """Two road-user classes; the first cites the cart's definition, the second cites none."""
    contracts = {"ru.cart": "a cart. Legal classification: the source lists this class only where it confirms that the road user "
                            "is a cart under TST 900A.020 (the pipeline trusts that classification)",
                 "ru.barrow": "a barrow pushed by hand, as TST 900A.03 once said"}

    def contract(self, c):
        return self.contracts[c]


def record(quote_from: str, words: str) -> dict:
    q = [{"definition": quote_from, "words": words}]
    return {"aggregate_id": AID, "term": "wagon", "definition": WAGON["id"],
            "classifications": [{"class": c, "status": "unresolved", "quotes": q, "reason": "the words decide neither"} for c in CLASSES]}


def cited_by(c: str) -> list[str]:
    """The definitions of the training corpus the class contract `c` cites."""
    with mock.patch.object(checks, "road_user_classes", return_value=[c]):
        return sorted(aggregate.cited_definitions(ONTO, DEFS))


class CitedDefinitions(unittest.TestCase):
    def setUp(self):
        p = mock.patch.object(checks, "road_user_classes", return_value=list(StubOntology.contracts))
        p.start()
        self.addCleanup(p.stop)

    def test_a_definition_is_cited_by_its_whole_source(self):
        self.assertEqual(aggregate.cited_definitions(StubOntology(), FAKE), {CART["id"]: CART["text"]})

    def test_a_mapping_may_quote_a_cited_definition_and_no_other(self):
        sources = aggregate._sources(TABLE, FAKE, WAGON["id"], StubOntology())
        self.assertEqual(list(sources), [WAGON["id"], CART["id"]])
        with mock.patch.object(checks, "road_user_classes", return_value=CLASSES):
            ok = record(CART["id"], "a motor vehicle with four wheels")
            self.assertEqual(checks.record_defects(ok, ONTO, sources), [])
            bad = record(BARROW["id"], "a device pushed by hand")
            self.assertTrue(any("is not its controlling definition" in e for e in checks.record_defects(bad, ONTO, sources)))

    def test_the_planner_is_shown_each_cited_definition_once(self):
        block = aggregate._defs_block({(WAGON["id"], "wagon"): ["TST-900B-100"]}, TABLE, FAKE, StubOntology())
        self.assertIn("### The posted definitions the class contracts cite", block)
        self.assertEqual(block.count(f"`{CART['id']}`"), 1)
        self.assertEqual(block.count(f"`{WAGON['id']}`"), 1)
        self.assertNotIn(BARROW["id"], block)

    def test_a_cited_definition_enters_the_admission_digest(self):
        with tempfile.TemporaryDirectory() as d:
            run = FakeRun(Path(d))
            entry = {"aggregate_id": AID, "definition": WAGON["id"]}
            before = aggregate.inputs_of(run, entry, TABLE, FAKE, StubOntology(), None)
            changed = {**FAKE, CART["id"]: {**CART, "text": CART["text"] + " x"}}
            after = aggregate.inputs_of(run, entry, TABLE, changed, StubOntology(), None)
            self.assertEqual({k for k in before if before[k] != after[k]}, {"definitions"})


class MeaningsOfCitedWords(unittest.TestCase):
    """The defined words a cited definition uses: their meanings join the evidence, followed through the
    meanings reached, each named with the word and the definition it explains; a withheld use stays
    withheld, and the associations enter the digest."""

    def setUp(self):
        p = mock.patch.object(checks, "road_user_classes", return_value=list(StubOntology.contracts))
        p.start()
        self.addCleanup(p.stop)

    def test_the_meanings_are_followed_through_the_meanings_reached_and_a_cycle_stops(self):
        uses = aggregate.cited_uses(TABLE_USES, StubOntology(), WITH_USES)
        self.assertEqual([(u["from"], u["term"], u["status"], u["chain"], u["via"]) for u in uses], [
            (CART["id"], "motor vehicle", "resolved", [MOTOR["id"]], [CART["id"]]),
            (CART["id"], "barrow", "withheld", [BARROW["id"]], [CART["id"]]),
            (MOTOR["id"], "scooter", "resolved", [SCOOTER["id"]], [CART["id"], MOTOR["id"]]),
            (SCOOTER["id"], "motor vehicle", "resolved", [MOTOR["id"]], [CART["id"], MOTOR["id"], SCOOTER["id"]])])
        self.assertTrue(all(u["classes"] == ["ru.cart"] and u["step"] == "own_chapter" for u in uses))

    def test_a_withheld_use_is_not_followed_and_brings_no_text(self):
        sources = aggregate._sources(TABLE_USES, WITH_USES, WAGON["id"], StubOntology())
        self.assertEqual(list(sources), [WAGON["id"], CART["id"], MOTOR["id"], SCOOTER["id"]])

    def test_without_a_cited_definition_its_words_bring_nothing(self):
        bare = {"ru.barrow": StubOntology.contracts["ru.barrow"]}
        with mock.patch.object(checks, "road_user_classes", return_value=list(bare)):
            self.assertEqual(aggregate.cited_uses(TABLE_USES, StubOntology(), WITH_USES), [])

    def test_both_sessions_are_told_which_word_each_meaning_explains(self):
        block = aggregate._defs_block({(WAGON["id"], "wagon"): ["TST-900B-100"]}, TABLE_USES, WITH_USES, StubOntology())
        self.assertIn(f"- `{MOTOR['id']}`, the meaning of \"motor vehicle\" in `{CART['id']}` (cited by `ru.cart`); "
                      f"of \"motor vehicle\" in `{SCOOTER['id']}` (itself the meaning of a word listed here): {MOTOR['text']}", block)
        self.assertIn(f"- `{SCOOTER['id']}`, the meaning of \"scooter\" in `{MOTOR['id']}` (itself the meaning of a word listed here): "
                      f"{SCOOTER['text']}", block)
        self.assertIn(f"- \"barrow\" in `{CART['id']}` (cited by `ru.cart`): the precedence withholds `{BARROW['id']}` as its "
                      "meaning, and no definition here explains it", block)
        self.assertIn("explains nothing in any other definition", block)
        self.assertNotIn(BARROW["text"], block)
        shown = aggregate._meanings_block(aggregate.cited_uses(TABLE_USES, StubOntology(), WITH_USES), WITH_USES, {MOTOR["id"]})
        self.assertIn(f"- `{MOTOR['id']}`, the meaning of \"motor vehicle\" in `{CART['id']}` (cited by `ru.cart`); "
                      f"of \"motor vehicle\" in `{SCOOTER['id']}` (itself the meaning of a word listed here)\n", shown)

    def test_the_association_enters_the_admission_digest(self):
        with tempfile.TemporaryDirectory() as d:
            run = FakeRun(Path(d))
            entry = {"aggregate_id": AID, "definition": WAGON["id"]}
            before = aggregate.inputs_of(run, entry, TABLE_USES, WITH_USES, StubOntology(), None)
            rows = [dict(r) for r in TABLE_USES["uses"][SCOOTER["id"]]]
            rows[0]["status"] = "withheld"
            after = aggregate.inputs_of(run, entry, {**TABLE_USES, "uses": {**TABLE_USES["uses"], SCOOTER["id"]: rows}},
                                        WITH_USES, StubOntology(), None)
            self.assertEqual({k for k in before if before[k] != after[k]}, {"definitions"})


class TrainingContracts(unittest.TestCase):
    def test_every_legal_classification_cites_a_definition_of_the_training_corpus(self):
        for c in CLASSES:
            if "Legal classification" in ONTO.contract(c) or "legal classification" in ONTO.contract(c):
                self.assertTrue(cited_by(c), c)

    def test_the_moped_and_scooter_classifications_hold_under_any_listed_definition(self):
        self.assertEqual(len(cited_by("ru.moped")), 2)
        self.assertEqual(len(cited_by("ru.electric_scooter")), 4)
        moped, scooter = ONTO.contract("ru.moped"), ONTO.contract("ru.electric_scooter")
        self.assertIn("this holds of these two definitions only", moped)
        self.assertIn("under either of them", moped)
        self.assertIn("this holds of these three definitions only", scooter)
        self.assertIn("marks the class unobserved where the two disagree on the road user", scooter)
        self.assertIn("marking the class unobserved where it cannot decide", moped)
        self.assertIn("as it does where it cannot decide", scooter)

    def test_the_electric_bicycle_classification_needs_both_definitions(self):
        self.assertEqual(len(cited_by("ru.electric_bicycle")), 3)
        bike = ONTO.contract("ru.electric_bicycle")
        self.assertIn("lists it for every road user it confirms under both", bike)
        self.assertIn("marks the class unobserved where the two disagree on the road user", bike)

    def test_official_vehicles_are_motor_vehicles_and_emergency_vehicles_their_definition(self):
        self.assertTrue(ONTO.contract("ru.official_vehicle").startswith("a motor vehicle in official or contracted road service"))
        emergency = ONTO.contract("ru.emergency_vehicle")
        self.assertIn("lists it for every road user it so confirms", emergency)
        self.assertNotIn("declares only where", emergency)
        self.assertIn("never shows any of them", emergency)

    def test_the_motorcycle_classification_needs_both_definitions(self):
        moto = ONTO.contract("ru.motorcycle")
        self.assertIn("lists it for every road user it confirms under both", moto)
        self.assertIn("marks the class unobserved where the two disagree on the road user", moto)


if __name__ == "__main__":
    unittest.main()
