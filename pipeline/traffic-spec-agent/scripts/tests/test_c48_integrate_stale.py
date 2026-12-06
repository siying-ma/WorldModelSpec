"""Integration runs only the witnesses whose verdict could have changed (`integrate.stale_witnesses`).

- A candidate is stale when its key, computed as its coding task computed it, or its files differ from
  those its passing gate recorded, or when it has no passing gate verdict; a composed sibling changed
  after the gate changes its key.
- An accepted record is stale without an `OK` admission entry under its current key; a node reading a
  rule-set operator is compared on its timeout key, so a library member added does not make it stale.
- With no stale record no witness program runs; with one, the program registers only the stale
  records' closures and runs their witnesses alone, and the generated registries stay the whole
  library's. A set member composing a rule only the whole registry holds sends the run to it.

The toolchain is stubbed; no Lean runs."""
import contextlib
import json
import re
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness import loop
from harness.lean import index_sync, lean
from harness.model import nodeid
from harness.model.blueprint import Node
from harness.model.reading import Reading
from harness.phases import code as code_phase, integrate
from harness.store import paths
from harness.store.state import Options, Run
from scripts.tests.test_library_compatibility import Results, N, C

BASE = {"core": "c", "ontology": "o"}


class Fixture(unittest.TestCase):
    """A run in a temporary results directory over a temporary library."""

    def setUp(self):
        self.stack = contextlib.ExitStack()
        self.r = self.stack.enter_context(Results())
        lib = self.r.tmp / "library"
        names = {"LIBRARY": lib, "RULES_DIR": lib / "TrafficSpec" / "Rules", "CONCEPTS_DIR": lib / "TrafficSpec" / "Concepts",
                 "WITNESS_DIR": lib / "TrafficSpecWitness", "CONCEPT_WITNESS_DIR": lib / "TrafficSpecWitness" / "Concepts",
                 "INDEX_FILE": lib / "TrafficSpec" / "Index.lean", "WITNESS_ROOT_FILE": lib / "TrafficSpecWitness.lean"}
        for k, v in names.items():
            self.stack.enter_context(mock.patch.object(paths, k, v))
        (lib / "TrafficSpec").mkdir(parents=True)
        self.stack.enter_context(mock.patch.object(loop, "semantic_inputs", lambda opts: dict(BASE)))
        self.addCleanup(self.stack.close)
        self.reading = Reading(self.r.tmp / "none.json")

    def make_run(self, accepted: dict | None = None, concepts: dict | None = None) -> Run:
        lf = self.r.run("A", laws=["L-1", "L-2"], nodes=accepted or {}, concepts=concepts or {})
        run = Run(Options("A", lf, self.r.tmp / "o.md", self.r.tmp / "r.json"))
        run.load_accepted()
        run.iteration = 1
        run.iter.mkdir(parents=True)
        for i in accepted or {}:
            self.write(i)
        return run

    def write(self, ident: str, text: str = "ok") -> None:
        for rel in integrate._files("node", ident):
            p = paths.LIBRARY / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(f"{ident} {text}")

    def gated(self, run: Run, n: Node, siblings: list[Node]) -> None:
        """The candidate's coding task: written, gated `OK`, its key computed in the view it was coded in."""
        self.write(n.id)
        d = code_phase.node_dir(run, n.id); d.mkdir(parents=True, exist_ok=True)
        catalogue = {"nodes": {**run.all_nodes(), **{m.id: m.raw for m in siblings if m.law == n.law}}, "concepts": run.all_concepts()}
        context = code_phase.task_context(run, "node", n.id, n.raw, self.reading, catalogue)
        self.assertIsNotNone(context)
        (d / "verdict.json").write_text(json.dumps({"verdict": "OK", "details": [], "extras": {
            "context": context, "candidate_digest": code_phase._files_digest(integrate._files("node", n.id))}}))

    def stale(self, run: Run, cands: list[Node]) -> dict:
        return integrate.stale_witnesses(run, self.reading, {n.id: "node" for n in cands}, {n.id: n for n in cands})


class Stale(Fixture):

    def test_an_unchanged_key_is_not_stale(self):
        run = self.make_run()
        x = Node(N("X_1", "L-1"))
        self.gated(run, x, [])
        out = self.stale(run, [x])
        self.assertEqual((out["owners"], out["registries"]), ({}, {}))

    def test_a_candidate_without_a_passing_verdict_is_stale(self):
        run = self.make_run()
        x = Node(N("X_1", "L-1"))
        self.write("X_1")
        self.assertEqual(self.stale(run, [x])["owners"], {"X_1": "no passing gate verdict of its coding task"})

    def test_a_composed_sibling_changed_after_the_gate(self):
        run = self.make_run()
        s, b, u = Node(N("S_1", "L-1")), Node(N("B_1", "L-1", composes=["S_1"])), Node(N("U_1", "L-1"))
        self.gated(run, s, [])
        self.gated(run, b, [s])
        self.gated(run, u, [s, b])
        self.assertEqual(self.stale(run, [s, b, u])["owners"], {})
        self.write("S_1", "recoded")                                 # the sibling's files change after B_1's gate
        out = self.stale(run, [s, b, u])
        self.assertEqual(out["owners"], {"S_1": "its files are not those its gate passed",
                                         "B_1": "its dependency key is not the one its gate passed under"})
        self.assertEqual(out["registries"], {"S_1": {"nodes": ["S_1"], "concepts": []},           # each its own closure
                                             "B_1": {"nodes": ["B_1", "S_1"], "concepts": []}})

    def test_changed_files_are_stale(self):
        run = self.make_run()
        x = Node(N("X_1", "L-1"))
        self.gated(run, x, [])
        self.write("X_1", "edited")
        self.assertEqual(self.stale(run, [x])["owners"], {"X_1": "its files are not those its gate passed"})

    def test_an_accepted_record_is_held_to_its_admission_entry(self):
        run = self.make_run({"A_1": N("A_1", "L-1")})
        integrate.record_admitted(run, [("node", "A_1")], self.reading, BASE, 1)
        self.assertEqual(self.stale(run, [])["owners"], {})
        self.write("A_1", "changed")                                 # its files: its admission key moves
        self.assertEqual(self.stale(run, [])["owners"], {"A_1": "no passing admission entry under its current key"})

    def test_a_reader_is_compared_on_its_timeout_key(self):
        reader = {**N("R_1", "L-1"), "rule_sets": [{"span": "s1", "op": "lawful", "scope": "every", "who": "v"}]}
        run = self.make_run({"R_1": reader, "A_1": N("A_1", "L-2")})
        integrate.record_admitted(run, [("node", "R_1"), ("node", "A_1")], self.reading, BASE, 1)
        self.assertIsNone(json.loads(run.admission_file.read_text())["R_1"]["key"])
        self.assertEqual(self.stale(run, [])["owners"], {})
        before = integrate.admission_key(run, "node", "R_1", self.reading, BASE)
        run.accepted_nodes["M_1"] = N("M_1", "L-2"); self.write("M_1")             # a member joins the library it ranges over
        integrate.record_admitted(run, [("node", "M_1")], self.reading, BASE, 1)
        self.assertNotEqual(integrate.admission_key(run, "node", "R_1", self.reading, BASE), before)
        self.assertEqual(self.stale(run, [])["owners"], {})
        cache = json.loads(run.admission_file.read_text())
        cache["R_1"]["judged_key"] = "another"
        run.admission_file.write_text(json.dumps(cache))
        out = self.stale(run, [])
        self.assertEqual(out["owners"], {"R_1": "no passing admission entry under its current key"})
        self.assertEqual(out["registries"], {"R_1": {"nodes": ["R_1"], "concepts": []}})   # not the library its operators range over

    def test_a_registered_file_no_record_owns_runs_against_the_whole_registry(self):
        run = self.make_run()
        self.write("O_1")
        out = self.stale(run, [])
        self.assertEqual((list(out["owners"]), out["registries"]), (["O_1"], {"O_1": None}))


class Verification(Fixture):
    """`run_integrate` with the toolchain stubbed: what the witness program is given."""

    def toolchain(self, answers: list[str]) -> list[str]:
        programs = []

        def lean_run(lib, h, *a, **k):
            programs.append(Path(h).read_text())
            return 0, answers.pop(0) if answers else "DONE"
        self.stack.enter_context(mock.patch.object(lean, "lake_build", lambda lib, targets=None: (0, "")))
        self.stack.enter_context(mock.patch.object(lean, "lean_run", lean_run))
        self.stack.enter_context(mock.patch.object(lean, "library_lock", lambda *a, **k: contextlib.nullcontext()))
        return programs

    def test_no_stale_record_runs_no_witness(self):
        run = self.make_run({"A_1": N("A_1", "L-2")})
        integrate.record_admitted(run, [("node", "A_1")], self.reading, BASE, 1)
        x = Node(N("X_1", "L-1"))
        self.gated(run, x, [])
        programs = self.toolchain([])
        res = integrate.run_integrate(run, [x], self.reading, {})
        self.assertEqual((res["status"], res["kept"]), ("verified", ["X_1"]))
        self.assertEqual(programs, [])
        self.assertIn(nodeid.witness_module("A_1"), paths.WITNESS_ROOT_FILE.read_text())    # the generated registry stays whole

    def test_only_stale_witnesses_run_and_their_failure_is_attributed(self):
        run = self.make_run({"A_1": N("A_1", "L-2")})
        integrate.record_admitted(run, [("node", "A_1")], self.reading, BASE, 1)
        x = Node(N("X_1", "L-1"))
        self.gated(run, x, [])
        self.write("X_1", "edited")
        programs = self.toolchain(["FAIL\tX_1\tw: expected violated, got compliant\nDONE"])
        with mock.patch.object(integrate, "rollback", lambda i, b, d: [(paths.LIBRARY / rel).unlink() for rel in integrate._files("node", i)]):
            res = integrate.run_integrate(run, [x], self.reading, {})
        self.assertEqual((res["status"], list(res["rejected"])), ("candidates_rejected", ["X_1"]))
        self.assertEqual(len(programs), 1)                          # the second round has no stale record
        self.assertIn(f"import {nodeid.witness_module('X_1')}\n", programs[0])
        self.assertNotIn(nodeid.rule_module("A_1"), programs[0])
        self.assertNotIn(nodeid.witness_module("A_1"), programs[0])
        self.assertIn(nodeid.witness_module("A_1"), paths.WITNESS_ROOT_FILE.read_text())

    def test_two_stale_owners_each_run_against_their_own_closure(self):
        run = self.make_run({"A_1": N("A_1", "L-2")})
        integrate.record_admitted(run, [("node", "A_1")], self.reading, BASE, 1)
        x, y, z = Node(N("X_1", "L-1", composes=["A_1"])), Node(N("Y_1", "L-1")), Node(N("Z_1", "L-1"))
        for n in (x, y, z):
            self.gated(run, n, [])
        self.write("X_1", "edited"); self.write("Y_1", "edited")    # Z_1 is as its gate passed it
        programs = self.toolchain([])
        res = integrate.run_integrate(run, [x, y, z], self.reading, {})
        self.assertEqual(res["status"], "verified")
        self.assertEqual(len(programs), 1)
        p = programs[0]
        rules = dict(re.findall(r"^def (rules\d+) : List Rule := (.*)$", p, re.M))
        by_owner = dict(re.findall(r'\("([^"]+)", (rules\d+), concepts\d+, ', p))
        self.assertEqual(set(by_owner), {"X_1", "Y_1"})           # each with its own rules
        x_rules, y_rules = rules[by_owner["X_1"]], rules[by_owner["Y_1"]]
        self.assertIn(nodeid.rule_namespace("X_1") + ".rule", x_rules)
        self.assertIn(nodeid.rule_namespace("A_1") + ".rule", x_rules)
        self.assertNotIn(nodeid.rule_namespace("Y_1") + ".rule", x_rules)
        self.assertIn(nodeid.rule_namespace("Y_1") + ".rule", y_rules)
        self.assertNotIn(nodeid.rule_namespace("X_1") + ".rule", y_rules)
        self.assertNotIn(nodeid.rule_namespace("A_1") + ".rule", y_rules)
        self.assertNotIn(nodeid.witness_module("Z_1"), p)
        self.assertNotIn(nodeid.witness_module("A_1"), p)

    def test_a_set_member_composing_an_unregistered_rule_reruns_against_the_whole_registry(self):
        run = self.make_run({"A_1": N("A_1", "L-2")})
        integrate.record_admitted(run, [("node", "A_1")], self.reading, BASE, 1)
        x = Node(N("X_1", "L-1"))
        self.write("X_1")
        y = Node(N("Y_1", "L-1"))
        self.write("Y_1")
        programs = self.toolchain(["SETREF\tX_1\tA_1\nFAIL\tX_1\tw: composition_unknown A_1\nDONE", "DONE"])
        res = integrate.run_integrate(run, [x, y], self.reading, {})
        self.assertEqual(res["status"], "verified")                # the rerun decides for X_1
        self.assertEqual(len(programs), 2)
        self.assertIn(nodeid.witness_module("Y_1"), programs[0])
        self.assertNotIn(nodeid.witness_module("Y_1"), programs[1])  # only the owner that needed it runs again
        self.assertNotIn(nodeid.rule_module("A_1"), programs[0])
        self.assertIn(f"import {nodeid.rule_module('A_1')}\n", programs[1])
        self.assertNotIn(nodeid.witness_module("A_1"), programs[1])   # still only the stale record's witnesses


if __name__ == "__main__":
    unittest.main()
