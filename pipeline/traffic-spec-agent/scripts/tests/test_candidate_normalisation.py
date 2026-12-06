"""What a candidate's `apply` does to a record it stores: it keeps the record as the validator
normalises it, and no more. The normalisation is idempotent; it adds no field the record did not
carry, the catalogue's meaning and terms of a reused declared id aside (filled before `apply` by the
label repair's `catalogued`, never by the validator in `apply`); its only other effects are the
documented ones (a null optional field dropped, a verdict spelled one way, a law id in a composition
resolved to its node, a declared meaning written in the catalogue's spelling); and a declared
meaning that disagrees with the catalogue is still refused whole (`ChangeRefused`).

The world is the candidate's tests' (`world`, `Txn`), with the real validator (`validate_records`);
the region-kind export, which needs the built Core, is stood in for by an empty table."""
import copy
import json
import unittest
from unittest import mock

from harness.model.reading import Reading
from harness.phases import candidate as cand
from harness.phases import label_repair
from scripts.tests.test_candidate import Base, NM, NN, CA, Txn, concept_rec, files, node_rec, standard, world

MEANING = "the scene is lit"
FACT = {"id": "fact.cand_pair", "meaning": "the two road users travel together", "kind": "membership", "subjects": "user_pair",
        "true_when": "the source marks them as one group", "false_when": "the source marks them as two groups"}


def full(nid: str, **extra) -> dict:
    """A node record the validator's schema admits, with the standard witnesses."""
    return {**node_rec(nid), "applicability": "a", "obligation": "o",
            "scenarios": [{"name": "forbid", "expected": "violated"}, {"name": "permit", "expected": "compliant"},
                          {"name": "idle", "expected": "not_applicable"}, {"name": "blind", "expected": "unknown"}], **extra}


def spelled(rec: dict) -> dict:
    """The record with its witnesses' verdicts spelled otherwise, as a session may write them."""
    out = copy.deepcopy(rec)
    for s, other in zip(out["scenarios"], ("Violation", "complied", "not applicable", "UNKNOWN")):
        s["expected"] = other
    return out


def paths(x, at=()) -> dict:
    """Every leaf of a JSON value by its path."""
    if isinstance(x, dict):
        return {p: v for k, y in x.items() for p, v in paths(y, at + (k,)).items()}
    if isinstance(x, list):
        return {p: v for i, y in enumerate(x) for p, v in paths(y, at + (i,)).items()}
    return {at: x}


def delta(before: dict, after: dict) -> tuple[set, set, dict]:
    """(paths added, paths removed, path → (before, after) for each changed value)."""
    a, b = paths(before), paths(after)
    return set(b) - set(a), set(a) - set(b), {p: (a[p], b[p]) for p in set(a) & set(b) if a[p] != b[p]}


class Normalisation(Base):

    def setUp(self):
        super().setUp()
        p = mock.patch("harness.lean.surface.region_argument_kinds", lambda onto: {})
        p.start()
        self.addCleanup(p.stop)

    def catalogue(self, run, *entries):
        for f in (run.reading_file, run.opts.reading):
            Reading.add_declarations(f, list(entries), "test")

    def applied(self, run, change: cand.Change) -> dict:
        with Txn(run, validator=cand.validate_records) as txn:
            txn.apply([change])
            store = txn.view.accepted_concepts if change.kind == "concept" else txn.view.accepted_nodes
            return copy.deepcopy(store[change.ident])

    def test_a_node_record_changes_only_as_documented_and_normalising_again_changes_nothing(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, {"id": "asm.cand_lit", "meaning": MEANING})
            rec = spelled(full(NN, params=None, occasion=None, permission=None,
                               assumptions=[{"span": "o1", "id": "asm.cand_lit", "meaning": "the  scene\nis lit"}],
                               compositions=[{"span": "o1", "rule": "TEST-CAND-2", "as": "condition"}]))
            given = copy.deepcopy(rec)
            stored = self.applied(run, cand.Change("node", NN, rec, files("node", NN, "v2")))
            self.assertEqual(rec, given)                                          # the change's own record is not touched
            logged = [json.loads(x)["record"] for f in run.dir.rglob("changes.jsonl") for x in f.read_text().splitlines()]
            self.assertEqual(logged, [given])                                     # and the change set is logged as proposed
            added, removed, changed = delta(given, stored)
            self.assertEqual(added, set())
            self.assertEqual(removed, {("params",), ("occasion",), ("permission",)})        # null optional fields dropped
            self.assertEqual(changed, {("scenarios", 0, "expected"): ("Violation", "violated"),
                                       ("scenarios", 1, "expected"): ("complied", "compliant"),
                                       ("scenarios", 2, "expected"): ("not applicable", "not_applicable"),
                                       ("scenarios", 3, "expected"): ("UNKNOWN", "unknown"),
                                       ("compositions", 0, "rule"): ("TEST-CAND-2", NM),          # the law's one node
                                       ("assumptions", 0, "meaning"): ("the  scene\nis lit", MEANING)})   # the catalogue's spelling
            again = self.applied(run, cand.Change("node", NN, copy.deepcopy(stored), files("node", NN, "v3")))
            self.assertEqual(again, stored)                                       # idempotent through `apply`
            with Txn(run, validator=cand.validate_records) as txn:
                twice = copy.deepcopy(stored)
                cand.validate_records(txn, [cand.Node(twice)], [])
            self.assertEqual(twice, stored)                                       # and through the validator alone

    def test_a_concept_record_changes_only_as_documented_and_normalising_again_changes_nothing(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            rec = {**concept_rec(CA), "definition": None, "supersedes": None, "counterexample": None,
                   "scenarios": [{"name": "holds", "expected": "Compliance"}, {"name": "fails", "expected": "violates"},
                                 {"name": "blind", "expected": "unknown"}]}
            given = copy.deepcopy(rec)
            stored = self.applied(run, cand.Change("concept", CA, rec, files("concept", CA, "v2")))
            added, removed, changed = delta(given, stored)
            self.assertEqual(added, set())
            self.assertEqual(removed, {("definition",), ("supersedes",), ("counterexample",)})
            self.assertEqual(changed, {("scenarios", 0, "expected"): ("Compliance", "compliant"),
                                       ("scenarios", 1, "expected"): ("violates", "violated")})
            self.assertEqual(self.applied(run, cand.Change("concept", CA, copy.deepcopy(stored), files("concept", CA, "v3"))), stored)

    def test_a_reused_id_takes_only_the_catalogues_meaning_and_terms(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, {"id": "asm.cand_lit", "meaning": MEANING}, FACT)
            rec = full(NN, segmentation=[{"id": "c1", "role": "condition", "text": "when lit"},
                                         {"id": "o1", "role": "obligation", "text": "proceed slowly"}],
                       assumptions=[{"span": "o1", "id": "asm.cand_lit"}], facts=[{"span": "c1", "id": FACT["id"]}])
            given = copy.deepcopy(rec)
            with Txn(run, validator=cand.validate_records) as txn:
                full_rec = label_repair.catalogued(txn, rec)                    # as the repair's output is read
                txn.apply([cand.Change("node", NN, full_rec, files("node", NN, "v2"))])
                stored = copy.deepcopy(txn.view.accepted_nodes[NN])
            added, removed, changed = delta(given, stored)
            self.assertEqual(added, {("assumptions", 0, "meaning")} | {("facts", 0, k) for k in FACT if k != "id"})
            self.assertEqual((removed, changed), (set(), {}))
            self.assertEqual(stored["assumptions"][0]["meaning"], MEANING)
            self.assertEqual({k: stored["facts"][0][k] for k in FACT}, FACT)

    def test_apply_supplies_no_meaning_the_record_does_not_name(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, {"id": "asm.cand_lit", "meaning": MEANING})
            rec = full(NN, assumptions=[{"span": "o1", "id": "asm.cand_lit"}])
            with Txn(run, validator=cand.validate_records) as txn:
                before = copy.deepcopy(txn.view.accepted_nodes[NN])
                with self.assertRaisesRegex(cand.ChangeRefused, "declares `asm.cand_lit` as None"):
                    txn.apply([cand.Change("node", NN, rec, files("node", NN, "v2"))])
                self.assertEqual(txn.view.accepted_nodes[NN], before)            # refused whole

    def test_an_explicit_meaning_that_disagrees_with_the_catalogue_is_refused(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, {"id": "asm.cand_lit", "meaning": MEANING})
            rec = full(NN, assumptions=[{"span": "o1", "id": "asm.cand_lit", "meaning": "the scene is dark"}])
            with Txn(run, validator=cand.validate_records) as txn:
                before = copy.deepcopy(txn.view.accepted_nodes[NN])
                kept = label_repair.catalogued(txn, rec)
                self.assertEqual(kept["assumptions"][0]["meaning"], "the scene is dark")      # a given meaning is kept
                with self.assertRaisesRegex(cand.ChangeRefused, "declares `asm.cand_lit` as 'the scene is dark'"):
                    txn.apply([cand.Change("node", NN, kept, files("node", NN, "v2"))])
                self.assertEqual(txn.view.accepted_nodes[NN], before)

    def test_a_fact_term_that_disagrees_with_the_catalogue_is_kept_and_fails_validation(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, FACT)
            rec = full(NN, segmentation=[{"id": "c1", "role": "condition", "text": "when together"},
                                         {"id": "o1", "role": "obligation", "text": "proceed slowly"}],
                       facts=[{"span": "c1", "id": FACT["id"], "true_when": "the source marks them as a convoy"}])
            with Txn(run, validator=cand.validate_records) as txn:
                txn.apply([cand.Change("node", NN, label_repair.catalogued(txn, rec), files("node", NN, "v2"))])
                stored = txn.view.accepted_nodes[NN]
                self.assertEqual(stored["facts"][0]["true_when"], "the source marks them as a convoy")   # never the catalogue's
                results = txn.verify()
            why = [d for r in results if r.check == "validate" and r.subject == NN for d in r.details]
            self.assertTrue(any("other than the catalogue's" in d for d in why), json.dumps(why))

    def test_a_draft_is_judged_as_the_candidate_judges_it_and_changes_nothing(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            self.catalogue(run, FACT)
            rec = full(NN, segmentation=[{"id": "c1", "role": "condition", "text": "when together"},
                                         {"id": "o1", "role": "obligation", "text": "proceed slowly"}],
                       facts=[{"span": "c1", "id": FACT["id"], "true_when": "the source marks them as a convoy"}],
                       used_by=["X"], fenced={"why": "derived"})
            with Txn(run, validator=cand.validate_records) as txn:
                before = (copy.deepcopy(txn.view.accepted_nodes), txn.view.reading_file.read_bytes(), dict(txn.changed))
                draft = txn.validate_draft([cand.Node(label_repair.catalogued(txn, rec))])
                self.assertEqual((txn.view.accepted_nodes, txn.view.reading_file.read_bytes(), dict(txn.changed)), before)
                txn.apply([cand.Change("node", NN, label_repair.catalogued(txn, rec), files("node", NN, "v2"))])
                applied = cand.validate_records(txn, [cand.Node(copy.deepcopy(txn.view.accepted_nodes[NN]))], [])
            mine = lambda results: [(r.status, r.details) for r in results if r.subject == NN]
            self.assertEqual(mine(draft), mine(applied))
            self.assertTrue(any("other than the catalogue's" in d for d in mine(draft)[0][1]), mine(draft))


if __name__ == "__main__":
    unittest.main()
