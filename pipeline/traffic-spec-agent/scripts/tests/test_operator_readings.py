"""The operator's readings record (`harness.model.operator_readings`): every refusal of `load`, the
canonical digest, `entries_for`'s scope matching and its refusal of a stale ruling or a misplaced
quote, the record's digest among a run's semantic inputs (an absent record adds none; a record added
or changed makes a run unresumable, as any semantic input does), the doctor's check, and that the
harness never writes the record."""
import json
import re
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness.model import operator_readings as orr

LAW = "TEST-OR-1"
LAW_TEXT = "A driver shall yield to a pedestrian.  A driver shall yield to a bicycle at the crossing."
DEF = "TEST-DEF-1"
DEF_TEXT = "\"Pedestrian\" means a person afoot."


def entry(i="OR-0001", status="approved", quote="shall yield", occurrence=1, text="the yield is owed at the crossing only", law=LAW,
          source=LAW, source_text=LAW_TEXT, **extra) -> dict:
    scope = {"law": law, "source": source, "quote": quote, "source_sha256": orr.source_digest(source_text)}
    if occurrence is not None:
        scope["occurrence"] = occurrence
    d = {"id": i, "status": status, "scope": scope, "text": text}
    d.update({"basis": "operator ruling of 2026-11-25", "decided_on": "2026-11-25"} if status == "approved" else {"opened_on": "2026-11-25"})
    for k, v in extra.items():
        if v is None:
            d.pop(k, None)
        elif k in ("node", "branch"):
            d["scope"][k] = v
        else:
            d[k] = v
    return d


def record(*entries, version=1) -> dict:
    return {"version": version, "entries": list(entries)}


class TmpRecord(unittest.TestCase):

    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.path = self.dir / "operator_readings.json"
        orr._CACHE.clear()
        self.addCleanup(orr._CACHE.clear)

    def write(self, data) -> Path:
        self.path.write_text(data if isinstance(data, str) else json.dumps(data), encoding="utf-8")
        return self.path

    def refused(self, data, code: str) -> str:
        with self.assertRaises(orr.Refused) as cm:
            orr.load(self.write(data))
        self.assertEqual(cm.exception.code, code, str(cm.exception))
        return str(cm.exception)


class Load(TmpRecord):

    def test_an_absent_file_is_the_empty_record(self):
        r = orr.load(self.dir / "none.json")
        self.assertEqual((r.entries, r.present), ((), False))
        self.assertIsNone(orr.semantic_digest(self.dir / "none.json"))

    def test_a_valid_record_loads_by_id(self):
        r = orr.load(self.write(record(entry("OR-0002", quote="bicycle"), entry("OR-0001", status="pending", text="Which crossing?"))))
        self.assertEqual([e.id for e in r.entries], ["OR-0001", "OR-0002"])
        self.assertEqual((r.entries[0].status, r.entries[0].opened_on, r.entries[1].basis), ("pending", "2026-11-25",
                                                                                              "operator ruling of 2026-11-25"))

    def test_the_wrong_schema_refuses(self):
        cases = {
            "not json": "{not json",
            "a list": [entry()],
            "no version": {"entries": []},
            "version zero": record(version=0),
            "an extra top field": {**record(), "note": "x"},
            "an extra entry field": record(entry(note="x")),
            "an unknown status": record(entry(status="maybe", basis="b", decided_on="2026-11-25")),
            "a scope without its digest": record({**entry(), "scope": {k: v for k, v in entry()["scope"].items() if k != "source_sha256"}}),
            "a digest that is no sha256": record({**entry(), "scope": {**entry()["scope"], "source_sha256": "abc"}}),
            "an occurrence of zero": record(entry(occurrence=0)),
            "an extra scope field": record({**entry(), "scope": {**entry()["scope"], "span": [0, 4]}}),
            "an empty text": record(entry(text="  ")),
            "a pending entry without opened_on": record(entry(status="pending", text="Which?", opened_on=None)),
            "a date that is no date": record(entry(decided_on="2026-13-40")),
            "a date in another format": record(entry(decided_on="25.11.2026")),
        }
        for name, data in cases.items():
            with self.subTest(name):
                self.refused(data, "schema")

    def test_a_duplicated_id_refuses(self):
        self.assertIn("OR-0001", self.refused(record(entry(), entry(quote="bicycle")), "duplicate_id"))

    def test_an_approved_entry_without_its_basis_or_date_refuses(self):
        self.refused(record(entry(basis=None)), "approved_incomplete")
        self.refused(record(entry(decided_on=None)), "approved_incomplete")
        self.refused(record(entry(basis="   ")), "approved_incomplete")

    def test_a_pending_entry_carrying_an_answer_refuses(self):
        for k in ("default", "answer", "default_answer", "ruling", "basis", "decided_on"):
            with self.subTest(k):
                self.refused(record(entry(status="pending", text="Which crossing?", **{k: "at the crossing"})), "pending_default")

    def test_conflicting_effective_rulings_refuse_in_either_file_order(self):
        a, b = entry("OR-0001"), entry("OR-0002", text="the yield is owed everywhere")
        for order in ((a, b), (b, a)):
            with self.subTest(order=[x["id"] for x in order]):
                msg = self.refused(record(*order), "conflict")
                self.assertIn("OR-0001 and OR-0002", msg)

    def test_one_scope_is_the_same_scope_whatever_the_spacing_or_an_omitted_first_occurrence(self):
        self.refused(record(entry("OR-0001", quote="bicycle", occurrence=None), entry("OR-0002", quote=" bicycle ", text="other")), "conflict")

    def test_a_ruling_that_supersedes_the_other_is_no_conflict(self):
        r = orr.load(self.write(record(entry("OR-0001"), entry("OR-0002", text="the yield is owed everywhere", supersedes="OR-0001"))))
        self.assertEqual([e.id for e in r.effective()], ["OR-0002"])

    def test_the_same_ruling_twice_or_on_another_occurrence_is_no_conflict(self):
        orr.load(self.write(record(entry("OR-0001"), entry("OR-0002"))))
        orr.load(self.write(record(entry("OR-0001"), entry("OR-0002", occurrence=2, text="another"))))
        orr.load(self.write(record(entry("OR-0001"), entry("OR-0002", status="pending", text="Is it owed everywhere?"))))

    def test_a_supersession_of_no_entry_or_a_cycle_refuses(self):
        self.refused(record(entry(supersedes="OR-0009")), "supersedes")
        self.refused(record(entry(supersedes="OR-0001")), "supersedes")
        self.refused(record(entry("OR-0001", supersedes="OR-0002"), entry("OR-0002", quote="bicycle", supersedes="OR-0001")), "supersedes")

    def test_a_refused_record_stops_the_semantic_input(self):
        self.write(record(entry(), entry()))
        with self.assertRaises(SystemExit) as cm:
            orr.semantic_digest(self.path)
        self.assertIn("duplicate_id", str(cm.exception))


class Digest(TmpRecord):

    def test_the_digest_is_stable_under_key_and_entry_order(self):
        a, b = entry("OR-0001"), entry("OR-0002", status="pending", quote="bicycle", text="At which crossing?")
        one = orr.digest(orr.load(self.write(record(a, b))))
        rev = lambda d: {k: rev(d[k]) for k in reversed(list(d))} if isinstance(d, dict) else d
        self.assertEqual(orr.digest(orr.load(self.write(json.dumps(rev(record(b, a)), indent=3)))), one)
        self.assertEqual(orr.semantic_digest(self.path), one)
        self.assertRegex(one, r"^[0-9a-f]{64}$")

    def test_the_digest_follows_every_field(self):
        base = orr.digest(orr.load(self.write(record(entry()))))
        for changed in (record(entry(text="another ruling")), record(entry(node="TEST_OR_1")), record(entry(), version=2),
                        record(entry(basis="another record"))):
            self.assertNotEqual(orr.digest(orr.load(self.write(changed))), base)

    def test_the_source_digest_ignores_spacing_only(self):
        self.assertEqual(orr.source_digest(LAW_TEXT), orr.source_digest(" ".join(LAW_TEXT.split())))
        self.assertEqual(orr.source_digest(LAW_TEXT), orr.source_digest(LAW_TEXT.replace(" ", "\n  ")))
        self.assertNotEqual(orr.source_digest(LAW_TEXT), orr.source_digest(LAW_TEXT.replace("bicycle", "cyclist")))


class EntriesFor(TmpRecord):

    def rec(self, *entries):
        return orr.load(self.write(record(*entries)))

    def test_only_the_effective_entries_of_shown_laws_and_shown_sources_apply(self):
        r = self.rec(entry("OR-0001", node="TEST_OR_9", branch="case[3]"), entry("OR-0002", law="TEST-OR-2", source="TEST-OR-2"),
                     entry("OR-0003", source=DEF, source_text=DEF_TEXT, quote="afoot", occurrence=None),
                     entry("OR-0004", quote="bicycle", occurrence=None, status="pending", text="Which crossing?"),
                     entry("OR-0005", quote="bicycle", occurrence=None, supersedes="OR-0004"))
        got = orr.entries_for(r, {LAW: LAW_TEXT}, {LAW: LAW_TEXT})
        self.assertEqual([e["id"] for e in got], ["OR-0001", "OR-0005"])     # a node hint is no ground; the superseded one is gone
        got = orr.entries_for(r, {LAW: LAW_TEXT}, {LAW: LAW_TEXT, DEF: " ".join(DEF_TEXT.split())})   # a definition as shown: flattened
        self.assertEqual([e["id"] for e in got], ["OR-0001", "OR-0003", "OR-0005"])
        self.assertEqual([e["id"] for e in orr.entries_for(r, {LAW: LAW_TEXT}, {})], ["OR-0001", "OR-0005"])   # the law's own text
        self.assertEqual(orr.entries_for(r, {"TEST-OR-3": "x"}, {DEF: DEF_TEXT}), [])
        self.assertEqual([e.id for e in orr.for_laws(r, {LAW, "TEST-OR-2"})], ["OR-0001", "OR-0002", "OR-0003", "OR-0005"])

    def test_an_entry_is_returned_as_its_mapping_in_the_record(self):
        e = entry(node="TEST_OR_1")
        got = orr.entries_for(self.rec(e), {LAW: LAW_TEXT}, {})
        self.assertEqual(got, [e])
        got[0]["scope"]["quote"] = "changed"                                     # a copy: the record is not changed through it
        self.assertEqual(orr.entries_for(self.rec(e), {LAW: LAW_TEXT}, {})[0]["scope"]["quote"], "shall yield")

    def test_a_source_that_is_another_shown_law(self):
        other = "TEST-OR-2"
        r = self.rec(entry(source=other, source_text="Another part of the provision.", quote="provision", occurrence=None))
        self.assertEqual([e["id"] for e in orr.entries_for(r, {LAW: LAW_TEXT}, {other: "Another part of the provision."})], ["OR-0001"])
        self.assertEqual(orr.entries_for(r, {LAW: LAW_TEXT}, {}), [])            # the source not shown: nothing it bears on

    def test_the_shown_text_may_differ_in_spacing_only(self):
        r = self.rec(entry())
        self.assertEqual(len(orr.entries_for(r, {LAW: LAW_TEXT.replace(" ", "\n ")}, {})), 1)

    def test_a_stale_source_refuses_never_drops(self):
        r = self.rec(entry("OR-0001"), entry("OR-0002", quote="bicycle", occurrence=None))
        with self.assertRaises(orr.Refused) as cm:
            orr.entries_for(r, {LAW: LAW_TEXT.replace("bicycle", "cyclist")}, {})
        self.assertEqual(cm.exception.code, "stale_source")
        self.assertIn("OR-0001", str(cm.exception))

    def test_a_quote_not_found_refuses(self):
        r = self.rec(entry(quote="shall stop", occurrence=None))
        with self.assertRaises(orr.Refused) as cm:
            orr.entries_for(r, {LAW: LAW_TEXT}, {})
        self.assertEqual(cm.exception.code, "quote_not_found")

    def test_a_quote_at_a_wrong_or_missing_occurrence_refuses(self):
        self.assertEqual([e["scope"]["occurrence"] for e in orr.entries_for(self.rec(entry(occurrence=2)), {LAW: LAW_TEXT}, {})], [2])
        for occ, says in ((3, "occurrence 3, but"), (None, "occurs 2 times")):
            with self.subTest(occurrence=occ):
                with self.assertRaises(orr.Refused) as cm:
                    orr.entries_for(self.rec(entry(occurrence=occ)), {LAW: LAW_TEXT}, {})
                self.assertEqual(cm.exception.code, "occurrence")
                self.assertIn(says, str(cm.exception))


class SemanticInputs(TmpRecord):
    """The record's digest is a semantic input: an absent record adds none (a run started without it
    stays resumable); a record added or changed is a changed input, which refuses a resume and every
    stage transition, as the ontology's change does."""

    def sem(self):
        from harness import loop
        from scripts.tests.test_recovery import Fixture, life_cycle
        with Fixture(life_cycle()) as f, mock.patch.object(orr, "PATH", self.path):
            return loop.semantic_inputs(f.options())

    def test_absent_adds_no_key_and_present_adds_its_digest(self):
        self.assertNotIn("operator_readings", self.sem())
        self.write(record(entry()))
        one = self.sem()["operator_readings"]
        self.assertEqual(one, orr.digest(orr.load(self.path)))
        self.write(record(entry(text="another ruling")))
        self.assertNotEqual(self.sem()["operator_readings"], one)

    def test_a_record_added_after_a_launch_refuses_the_resume_before_any_write(self):
        from harness import loop
        from harness.store import paths
        from scripts.tests.test_recovery import Fixture, life_cycle, tree_bytes
        w = life_cycle()
        w.crash_at = 60
        with Fixture(w) as f, mock.patch.object(orr, "PATH", self.path):
            self.assertEqual(f.drive(launches=1), ["crash"])
            before = tree_bytes(paths.RESULTS)
            self.write(record(entry()))
            with self.assertRaises(SystemExit) as cm:
                loop.run_loop(f.options())
            self.assertIn("built against other inputs (operator_readings changed)", str(cm.exception))
            self.assertEqual(tree_bytes(paths.RESULTS), before)

    def corpus(self, *rows) -> Path:
        d = self.dir / "corpus"
        d.mkdir(exist_ok=True)
        (d / "laws.jsonl").write_text("".join(json.dumps({"id": i, "title": i, "text": t, "source": "s"}) + "\n" for i, t in rows))
        (d / "definitions.jsonl").write_text(json.dumps({"id": DEF, "text": DEF_TEXT}) + "\n")
        return d / "laws.jsonl"

    def test_a_record_that_does_not_resolve_on_the_run_corpus_refuses_the_start(self):
        laws = self.corpus((LAW, LAW_TEXT))
        self.write(record(entry(), entry("OR-0002", source=DEF, source_text=DEF_TEXT, quote="afoot", occurrence=None),
                          entry("OR-0003", law="TEST-OR-9", source="TEST-OR-9", source_text="not in this corpus")))
        self.assertEqual(orr.semantic_digest(self.path, laws), orr.digest(orr.load(self.path)))   # a law outside a subset corpus: left out
        for name, data in {"a stale source": record(entry(source_text=LAW_TEXT + " More.")),
                           "a quote at a wrong occurrence": record(entry(occurrence=3)),
                           "an unknown source": record(entry(source="TEST-DEF-9"))}.items():
            with self.subTest(name):
                self.write(data)
                with self.assertRaises(SystemExit) as cm:
                    orr.semantic_digest(self.path, laws)
                self.assertIn("does not resolve against the corpus", str(cm.exception))

    def test_semantic_inputs_refuse_a_stale_entry_on_the_run_corpus(self):
        from harness import loop
        from scripts.tests.test_recovery import Fixture, life_cycle
        with Fixture(life_cycle()) as f, mock.patch.object(orr, "PATH", self.path):
            opts = f.options()
            law = json.loads(Path(opts.laws).read_text().splitlines()[0])
            self.write(record(entry(law=law["id"], source=law["id"], source_text=law["text"] + " changed", quote=law["text"].split()[0],
                                    occurrence=None)))
            with self.assertRaises(SystemExit) as cm:
                loop.semantic_inputs(opts)
            self.assertIn("stale_source", str(cm.exception))

    def test_a_stage_transition_refuses_a_changed_record(self):
        from harness.tools import stage
        was = {"ontology": "o", "core": "c"}
        for now in ({**was, "operator_readings": "d1"},):
            self.assertTrue(any("operator_readings" in x for x in stage.change_refusals([], was, now, None)))
        self.assertTrue(any("operator_readings" in x for x in stage.change_refusals([], {**was, "operator_readings": "d1"},
                                                                                     {**was, "operator_readings": "d2"}, None)))
        self.assertEqual(stage.change_refusals([], was, dict(was), None), [])
        self.assertNotIn("operator_readings", stage.CHANGEABLE_SEMANTIC)


class Doctor(TmpRecord):

    def doctor(self):
        from scripts.diagnostics.doctor import Doctor as D
        root = self.dir / "repo"
        (root / "config").mkdir(parents=True, exist_ok=True)
        (root / "laws" / "full_list").mkdir(parents=True, exist_ok=True)
        (root / "laws" / "full_list" / "laws.jsonl").write_text(
            json.dumps({"id": LAW, "title": LAW, "text": LAW_TEXT, "source": "s"}) + "\n", encoding="utf-8")
        (root / "laws" / "full_list" / "definitions.jsonl").write_text(json.dumps({"id": DEF, "text": DEF_TEXT}) + "\n", encoding="utf-8")
        self.path = root / "config" / "operator_readings.json"
        return D(root, root / "library").operator_readings_record()

    def test_absent_passes(self):
        from scripts.diagnostics.doctor import OK
        self.assertEqual(self.doctor().status, OK)

    def test_a_record_that_loads_and_resolves_passes(self):
        from scripts.diagnostics.doctor import OK
        self.doctor()
        self.write(record(entry(), entry("OR-0002", source=DEF, source_text=DEF_TEXT, quote="afoot", occurrence=None, status="pending",
                                         text="Is a person in a wheelchair afoot?")))
        r = self.doctor()
        self.assertEqual(r.status, OK, r.detail)
        self.assertIn("2 effective", r.detail)

    def test_a_refused_or_unresolved_record_fails(self):
        from scripts.diagnostics.doctor import FAIL
        cases = {"a refusal": record(entry(), entry()),
                 "a stale source": record(entry(source_text=LAW_TEXT + " More.")),
                 "a quote at a wrong occurrence": record(entry(occurrence=4)),
                 "an unknown law": record(entry(law="TEST-OR-9", source="TEST-OR-9")),
                 "an unknown source": record(entry(source="TEST-DEF-9"))}
        for name, data in cases.items():
            with self.subTest(name):
                self.doctor()
                self.write(data)
                self.assertEqual(self.doctor().status, FAIL, name)


class NeverWritten(unittest.TestCase):
    """Nothing in the harness writes the record: a reading a rule declares never becomes an approved entry."""

    def test_no_harness_module_writes_or_names_the_record_file(self):
        root = Path(orr.__file__).resolve().parents[1]
        src = Path(orr.__file__).read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"write_text|write_bytes|write_atomic|open\([^)]*['\"][wa]", src))
        named = [p for p in root.rglob("*.py") if p != Path(orr.__file__).resolve() and "operator_readings.json" in p.read_text(encoding="utf-8")]
        self.assertEqual(named, [])


if __name__ == "__main__":
    unittest.main()
