"""A repair's coder codes again a record the run accepted Lean for from that Lean: its session starts
from the files as the candidate holds them (the accepted Lean, with the repair's own Lean change
where the gate refused one), and is shown the change from the accepted record, the skeletons only as
the declarations the gate compares, and the rule to change only what the record's change requires.
A record the candidate planned again, a record the run never accepted, and every coding of the
generation start from the skeletons, as before.

The candidate, its library and the coder's prompt are the real ones; the session is a stand-in that
records what it was given and stops, and the toolchain is stood in for."""
import json
import unittest
from contextlib import contextmanager
from unittest import mock

from harness.agents import session
from harness.lean import index_sync, lean, skeleton
from harness.model.blueprint import ConceptRecord, Node
from harness.model.reading import Reading
from harness.phases import candidate as cand
from harness.phases import code as code_phase
from harness.phases import label_repair
from harness.store import paths
from scripts.tests.test_candidate import CA, NN, Base, Txn, concept_rec, files, node_rec, world

SECTION_NODE = "## A repair of an accepted rule"
SECTION_CONCEPT = "## A repair of an accepted concept"
KEEP = "Every other line stays as it is, word for word."
REFUSED = "### The Lean change the repair wrote, which the gate refused"


class Stop(Exception):
    pass


@contextmanager
def coding():
    """The session as a stand-in that keeps its prompt and the two files as it found them, then
    stops; with `relaunch` set, it first spoils the rule file and has the harness relaunch it."""
    seen = {}

    def run(prompt, cwd=None, relaunch=None, **_k):
        rels = [p for p in (paths.LIBRARY / r for r in seen["rels"])]
        if seen.get("relaunch"):
            rels[0].write_text("-- the session's half-written file\n", encoding="utf-8")
            relaunch()
        seen.update(prompt=prompt, files=[p.read_text(encoding="utf-8") for p in rels])
        raise Stop
    with mock.patch.object(session, "run", run), mock.patch.object(lean, "lake_build", lambda *_a, **_k: (0, "")), \
            mock.patch.object(index_sync, "write_index", lambda *_a, **_k: None):
        yield seen


def revised_node() -> dict:
    rec = node_rec(NN)
    rec["elements"] = [{"span": "o1", "atoms": ["kin.speed", "rel.occupies"], "derived": []}]
    return rec


class RepairCoder(Base):

    def code(self, kind: str, ident: str, change: cand.Change | None, replanned=frozenset(), relaunch=False) -> dict:
        concepts, nodes = {CA: concept_rec(CA)}, {NN: node_rec(NN)}
        with world(concepts, nodes) as (run, _lib), coding() as seen:
            seen["rels"], seen["relaunch"] = cand.own_files(kind, ident), relaunch
            with Txn(run) as txn:
                if change is not None:
                    txn.apply([change])
                with self.assertRaises(Stop):
                    label_repair.code_in_candidate(txn, [(kind, ident)], "TEST-CAND", replanned=replanned)
            seen["accepted"] = files(kind, ident)
            seen["record"] = (concepts if kind == "concept" else nodes).get(ident)
        return seen

    def test_a_revised_accepted_node_is_coded_from_its_accepted_lean(self):
        seen = self.code("node", NN, cand.Change("node", NN, revised_node()))
        rule, wit = cand.own_files("node", NN)
        self.assertEqual(seen["files"], [seen["accepted"][rule], seen["accepted"][wit]])     # the files are not the skeletons
        p = seen["prompt"]
        for words in (SECTION_NODE, KEEP, "### The record's change", "--- accepted record", "+++ revised record",
                      '+    "rel.occupies"', "The two files as this task starts from them:", seen["accepted"][rule],
                      skeleton.rule_skeleton(Node(revised_node())), "(the skeleton, not written)", code_phase.REPAIR_FILES):
            self.assertIn(words, p)
        self.assertNotIn(REFUSED, p)
        self.assertNotIn("(as written by the harness)", p)
        self.assertNotIn("{prior}", p)

    def test_a_relaunch_starts_again_from_the_accepted_lean(self):
        seen = self.code("node", NN, cand.Change("node", NN, revised_node()), relaunch=True)
        self.assertEqual(seen["files"][0], seen["accepted"][cand.own_files("node", NN)[0]])

    def test_the_repairs_own_lean_refused_by_the_gate_is_where_it_starts_and_is_shown(self):
        mine = files("node", NN, "v2")
        seen = self.code("node", NN, cand.Change("node", NN, node_rec(NN), mine))
        rule, wit = cand.own_files("node", NN)
        self.assertEqual(seen["files"], [mine[rule], mine[wit]])
        p = seen["prompt"]
        self.assertIn(REFUSED, p)
        self.assertIn("--- v1\n+-- v2", p)
        self.assertIn("(none: the record is the accepted one)", p)

    def test_a_node_planned_again_starts_from_the_skeletons(self):
        seen = self.code("node", NN, cand.Change("node", NN, revised_node()), replanned=frozenset({NN}))
        self.assertEqual(seen["files"], [skeleton.rule_skeleton(Node(revised_node())), skeleton.witness_skeleton(Node(revised_node()))])
        self.assertNotIn(SECTION_NODE, seen["prompt"])
        self.assertNotIn("### The record's change", seen["prompt"])
        self.assertIn("(as written by the harness)", seen["prompt"])

    def test_a_record_the_run_never_accepted_starts_from_the_skeletons(self):
        new = node_rec("TEST_CAND_9")
        seen = self.code("node", "TEST_CAND_9", cand.Change("node", "TEST_CAND_9", new))
        self.assertEqual(seen["files"][0], skeleton.rule_skeleton(Node(new)))
        self.assertNotIn(SECTION_NODE, seen["prompt"])

    def test_a_revised_accepted_concept_is_coded_from_its_accepted_lean(self):
        rec = concept_rec(CA)
        rec["elements"] = [{"span": "measured speed", "atoms": ["kin.speed", "rel.occupies"], "concepts": []}]
        seen = self.code("concept", CA, cand.Change("concept", CA, rec))
        c, w = cand.own_files("concept", CA)
        self.assertEqual(seen["files"], [seen["accepted"][c], seen["accepted"][w]])
        p = seen["prompt"]
        for words in (SECTION_CONCEPT, KEEP, "### The record's change", '+    "rel.occupies"', seen["accepted"][c],
                      skeleton.concept_skeleton(ConceptRecord(rec)), code_phase.REPAIR_FILES):
            self.assertIn(words, p)
        self.assertNotIn(SECTION_NODE, p)


class GenerationCoder(Base):
    """The generation's coder of a new node, and of a new concept, is given no prior: it starts from
    the skeletons and its prompt holds no repair section."""

    def test_a_new_node_and_a_new_concept_start_from_the_skeletons(self):
        with world({}, {}) as (run, _lib), coding() as seen:
            n = Node(node_rec(NN))
            seen["rels"] = cand.own_files("node", NN)
            with self.assertRaises(Stop):
                code_phase.run_code(run, n, Reading(run.reading_file))
            self.assertEqual(seen["files"], [skeleton.rule_skeleton(n), skeleton.witness_skeleton(n)])
            for absent in (SECTION_NODE, KEEP, "### The record's change", "{prior}", "(the skeleton, not written)"):
                self.assertNotIn(absent, seen["prompt"])
            self.assertIn(f"-- library/{cand.own_files('node', NN)[0]} (as written by the harness)", seen["prompt"])
            c = ConceptRecord(concept_rec(CA))
            seen["rels"] = cand.own_files("concept", CA)
            with self.assertRaises(Stop):
                code_phase.run_code_concept(run, c, Reading(run.reading_file))
            self.assertEqual(seen["files"][0], skeleton.concept_skeleton(c))
            self.assertNotIn(SECTION_CONCEPT, seen["prompt"])
            self.assertNotIn("{prior}", seen["prompt"])

    def test_no_prior_for_an_id_the_run_does_not_publish(self):
        with world({}, {NN: node_rec(NN)}) as (run, _lib):
            with Txn(run) as txn:
                self.assertIsNone(label_repair.accepted_lean(txn, "node", "TEST_CAND_9"))
                self.assertIsNone(label_repair.accepted_lean(txn, "concept", CA))
                got = label_repair.accepted_lean(txn, "node", NN)
                self.assertEqual((got["record"]["node_id"], got["files"]), (NN, files("node", NN)))


if __name__ == "__main__":
    unittest.main()
