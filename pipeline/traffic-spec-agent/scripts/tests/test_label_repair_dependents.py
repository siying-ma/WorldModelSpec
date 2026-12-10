"""A law-level repair and the records of other laws that rest on it, and a coder that fails inside
the repair's candidate.

- The repair is shown its dependents: every rule of the run that reads a parameter the law's rules
  read, the rules of other laws that compose its rules (transitively), and the records of other laws
  that call a concept its rules call; it may update their witnesses in its `lean.diff`, never their
  rules.
- A coder whose own gate refused what it wrote had its files put back; the candidate's outcome said
  to the operator and kept for the law is that coder's verdict and diagnosis, not the gate's verdict
  on the revised record against the Lean put back, and the law's next repair is shown them.

The candidate, the hooks, the snapshot, the ledger and the readers are the real ones; the sessions,
the coder, the monitor and the gate's toolchain step are stood in for, as in the label repair's tests."""
import json
import tempfile
import unittest
from contextlib import contextmanager
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.checks import gate
from harness.model import nodeid
from harness.phases import candidate as cand
from harness.phases import label_repair
from harness.store import paths
from scripts.tests import test_label_repair
from scripts.tests.test_candidate import CA, CB, Base, Gates, concept_rec, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import repair, repairing, set_verdict

P = "p.dep_gap"
#: N5 (the law repaired) reads P and calls CA; N1 reads P too; N2 composes N5; N4 composes N2; N3 calls
#: CA; the concept CB, which no rule of N5's law calls, calls CA.
EXTRA = {N[5]: {"params": [P]}, N[1]: {"params": [P]},
         N[2]: {"compositions": [{"span": "o1", "rule": N[5], "map": {}, "as": "condition"}]},
         N[4]: {"compositions": [{"span": "o1", "rule": N[2], "map": {}, "as": "condition"}]}}
CONCEPTS = {CA: concept_rec(CA), CB: concept_rec(CB, [CA])}
USES = {N[5]: [CA], N[3]: [CA]}
NOTE = ("# TEST_LREP_5 — repair session result\n\n## Final verdict\n\n`WITNESS_FAIL` (permit) — **the node is wrong**: "
        "span o1 needs an atom the plan did not claim.\n\n## Gate runs\n\n1. `WITNESS_FAIL`.\n")


def witness(i: str) -> str:
    return nodeid.witness_path(i)


def add_line(rel: str, ns: str, mark: str = "-- updated") -> str:
    return f"--- {rel}\n+++ {rel}\n@@ -3,2 +3,3 @@\n namespace {ns}\n+{mark}\n end {ns}\n"


@contextmanager
def dependents(outputs=None):
    """`repairing` on the five laws with the dependents of `EXTRA`, `CONCEPTS` and `USES`."""
    def rec(nid, concepts=(), **extra):
        return node_rec(nid, concepts, **{**EXTRA.get(nid, {}), **extra})
    with mock.patch.object(test_label_repair, "node_rec", rec), \
            repairing(outputs=outputs, concepts=dict(CONCEPTS), uses=USES) as world_:
        yield world_


def open_txn(run):
    return cand.Candidate.open(run, hooks=())


class Shown(Base):

    def test_the_evidence_names_every_dependent(self):
        with dependents() as (run, ledger, training, by_id):
            with cand.SCHEDULING.pause():
                txn = open_txn(run)
                try:
                    with txn.inside():
                        dep = label_repair.dependents_of(txn.view, L[5], txn.reading.path)
                    parts = label_repair.prompt_parts(run, txn, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology), 0)
                    with txn.inside():
                        allowed = set(label_repair.editable_files(txn.view, L[5], txn.reading.path))
                finally:
                    txn.close("test")
            self.assertEqual([(p["name"], p["readers"]) for p in dep.params], [(P, [N[1], N[5]])])
            self.assertEqual(dep.composers, {N[2]: [N[5]], N[4]: [N[2]]})                 # transitively
            self.assertEqual(dep.callers, {CA: [N[3], CB]})
            self.assertEqual(set(dep.witnesses.values()), {N[1], N[2], N[3], N[4], CB})
            self.assertEqual(dep.inherited, [])
            text = parts["evidence"]
            self.assertIn("## What depends on this law's rules", text)
            self.assertIn(f"- `{P}` (absent from the reading): read by `{N[1]}` ({L[1]}), `{N[5]}` (this law)", text)
            self.assertIn(f"- `{N[2]}` ({L[2]}) composes `{N[5]}`", text)
            self.assertIn(f"- `{N[4]}` ({L[4]}) composes `{N[2]}`", text)
            self.assertIn(f"- `{CA}`: called by `{N[3]}` ({L[3]}), concept `{CB}`", text)
            self.assertIn(f"- `{witness(N[1])}` (of `{N[1]}` ({L[1]}))", text)
            self.assertIn(f"- `{nodeid.concept_witness_path(CB)}` (of concept `{CB}`)", text)
            self.assertIn("its labels are checked again", text)
            self.assertIn("its review is re-checked", text)
            self.assertEqual(parts["dependents"], text[text.index("\n## What depends"):])
            self.assertIn(witness(N[1]), allowed)
            self.assertNotIn(nodeid.rule_path(N[1]), allowed)                               # a dependent's rule: never
            self.assertIn(nodeid.rule_path(N[5]), allowed)

    def test_a_law_nothing_rests_on_says_so(self):
        with repairing() as (run, ledger, training, by_id):
            with cand.SCHEDULING.pause():
                txn = open_txn(run)
                try:
                    parts = label_repair.prompt_parts(run, txn, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology), 0)
                finally:
                    txn.close("test")
            self.assertIn("No record of another law reads these parameters", parts["evidence"])
            self.assertEqual(parts["dependents"], "")                                         # the digest of such a repair is unchanged

    def test_an_inherited_dependent_is_named_read_only(self):
        nodes = {"A_1": {"node_id": "A_1", "law_refs": ["A"], "params": [P]},
                 "B_1": {"node_id": "B_1", "law_refs": ["B"], "params": [P]}}
        view = SimpleNamespace(all_nodes=lambda: nodes, all_concepts=lambda: {}, accepted_nodes={"A_1": nodes["A_1"]}, accepted_concepts={})
        with tempfile.TemporaryDirectory() as t, mock.patch.object(paths, "LIBRARY", Path(t)):
            dep = label_repair.dependents_of(view, "A", Path(t) / "none.json")
            self.assertEqual((dep.inherited, dep.witnesses), (["B_1"], {}))
            self.assertIn("read-only, inherited by the run: `B_1`", label_repair.dependents_block(dep, "A"))


class Scope(Base):

    def test_a_diff_on_a_dependents_witness_is_applied(self):
        diff = add_line(witness(N[1]), nodeid.witness_namespace(N[1])) + add_line(witness(N[2]), nodeid.witness_namespace(N[2]))
        with dependents(outputs={"lean.diff": diff}) as (run, ledger, training, by_id):
            set_verdict(training, "r5a", N[5], "compliant")
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, to_user), "committed", to_user)
            for i in (N[1], N[2]):
                self.assertIn("-- updated", (paths.LIBRARY / witness(i)).read_text())
            self.assertNotIn("-- updated", (paths.LIBRARY / nodeid.rule_path(N[1])).read_text())

    def test_a_diff_on_a_dependents_rule_is_refused(self):
        rule = nodeid.rule_path(N[1])
        with dependents(outputs={"lean.diff": add_line(rule, nodeid.rule_namespace(N[1]))}) as (run, ledger, training, by_id):
            before = (paths.LIBRARY / rule).read_text()
            self.assertEqual(repair(run, ledger, training, by_id), "refused")          # asked again once, then refused and counted
            self.assertEqual(run.label_states[L[5]]["repairs"], 1)
            self.assertIn("not among the files shown", run.label_states[L[5]]["last_repair"]["outcome"])
            self.assertEqual((paths.LIBRARY / rule).read_text(), before)


class CoderFailure(Base):

    @contextmanager
    def failing_coder(self, verdict: str = "WITNESS_FAIL"):
        """A record revised beyond what a Lean change may carry, so the coder codes it in the
        candidate; the coder stands in as one whose own gate refused what it wrote (its note and its
        files kept as `code._restore` keeps them), and the candidate's gate refuses the revised record
        against the Lean put back with another verdict, the by-product. With `verdict` `OK` the coder's
        own gate passed what it wrote and the candidate's gate refuses the record all the same."""
        rec = {k: v for k, v in node_rec(N[5]).items() if k != "segmentation"}
        rec["elements"] = [{"span": "o1", "atoms": ["kin.speed", "rel.occupies"], "derived": []}]

        def coder(txn, recs, law=None, earlier=None, replanned=frozenset()):
            task = txn.area / "iter-candidate" / "code" / N[5]
            (task / "final" / "TrafficSpecWitness").mkdir(parents=True, exist_ok=True)
            (task / "task_result.md").write_text(NOTE)
            (task / "final" / "TrafficSpecWitness" / "W.lean").write_text("-- what the coder wrote\n")
            return {N[5]: {"verdict": verdict, "details": ["permit: expected compliant, got unknown"] if verdict != "OK" else [],
                           "task": str(task), "report": "none", "line": "", "concept": None, "doubts": []}}
        with repairing(outputs={"record.jsonl": json.dumps(rec)}) as world_, \
                mock.patch.object(label_repair, "code_in_candidate", coder), \
                mock.patch.object(gate, "_toolchain", Gates({nodeid.rule_module(N[5]): "UNUSED_CLAIM"})):
            yield world_

    def test_the_coders_verdict_and_diagnosis_are_the_outcome(self):
        with self.failing_coder() as (run, ledger, training, by_id):
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, to_user), "rolled_back")
            st = run.label_states[L[5]]
            line = next(x for x in to_user if "rolled back" in x)
            self.assertIn(f"coder {N[5]}: WITNESS_FAIL (permit: expected compliant, got unknown); its diagnosis: "
                          "`WITNESS_FAIL` (permit) — **the node is wrong**: span o1 needs an atom the plan did not claim.", line)
            self.assertNotIn("UNUSED_CLAIM", line)
            self.assertNotIn("UNUSED_CLAIM", st["last_repair"]["outcome"])
            row = st["last_repair"]["failed"][0]
            self.assertEqual((row["check"], row["subject"], row["status"]), ("coder", N[5], "WITNESS_FAIL"))
            self.assertEqual(row["final"], ["TrafficSpecWitness/W.lean"])
            self.assertFalse(any(r["check"] == "gate" and r["subject"] == N[5] for r in st["last_repair"]["failed"]))

    def test_the_next_repair_is_shown_them(self):
        with self.failing_coder() as (run, ledger, training, by_id):
            self.assertEqual(repair(run, ledger, training, by_id), "rolled_back")
            st = run.label_states[L[5]]
            with cand.SCHEDULING.pause():
                txn = open_txn(run)
                try:
                    prompt = label_repair.prompt_for(run, txn, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology), 1)
                    rules = label_repair.allow(run.dir / "x", txn, label_repair.coder_reads(run, st))
                finally:
                    txn.close("test")
            final = run.dir / st["last_repair"]["failed"][0]["task"] / "final"
            self.assertIn(f"- the coder of `{N[5]}`: its own gate verdict WITNESS_FAIL; permit: expected compliant, got unknown; "
                          "its diagnosis: `WITNESS_FAIL` (permit) — **the node is wrong**", prompt)
            note = prompt[prompt.index("## The coder's note"):prompt.index("## The files the coder left")]
            self.assertIn(f"### `{N[5]}`: WITNESS_FAIL", note)
            self.assertIn("## Gate runs", note)                                               # the whole note
            self.assertIn(str((final / "TrafficSpecWitness" / "W.lean").resolve()), note)
            self.assertNotIn("no coding session", note)
            self.assertNotIn("passed their own gate", note)                                  # its only coder failed
            self.assertIn(f"Read({label_repair.session._abs(final)}/**)", rules)

    def note_of(self, run, by_id, repairs: int) -> str:
        with cand.SCHEDULING.pause():
            txn = open_txn(run)
            try:
                prompt = label_repair.prompt_for(run, txn, by_id[L[5]], [], label_repair.ontology.load(run.opts.ontology), repairs)
            finally:
                txn.close("test")
        return prompt[prompt.index("## The coder's note"):prompt.index("## The files the coder left")]

    def test_the_next_repair_is_told_its_coders_ran_and_passed(self):
        """A candidate rolled back on another check after its coders ran and their own gates passed: the law's
        next repair is told so, with each coder's verdict, never that no coding session ran."""
        with self.failing_coder("OK") as (run, ledger, training, by_id):
            self.assertEqual(repair(run, ledger, training, by_id), "rolled_back")
            last = run.label_states[L[5]]["last_repair"]
            self.assertEqual([(c["subject"], c["status"]) for c in last["coders"]], [(N[5], "OK")])
            self.assertFalse(any(r["check"] == "coder" for r in last["failed"]))
            self.assertNotIn("last_coders", run.label_states[L[5]])
            note = self.note_of(run, by_id, 1)
            self.assertIn(f"The coding sessions of the previous repair's candidate (`{last['candidate']}`) ran, and each one's own "
                          f"gate passed what it wrote: `{N[5]}` (OK).", note)
            self.assertNotIn("no coding session", note)

    def test_a_repair_with_no_failed_coder_shows_none(self):
        with repairing() as (run, ledger, training, by_id):
            self.assertIn("(the law has no earlier repair that published nothing, so no coder's note)", self.note_of(run, by_id, 0))
            st = run.label_states[L[5]]
            st["last_repair"] = {"iteration": 1, "candidate": "c-1", "outcome": "rolled back", "failed": [], "coders": []}
            self.assertIn("(the law's previous repair, candidate `c-1`, ran no coding session)", self.note_of(run, by_id, 1))
            del st["last_repair"]["coders"]                                    # recorded before its coders were kept
            self.assertIn("(no coding session of the law's previous repair, candidate `c-1`, had its own gate refuse what it wrote)",
                          self.note_of(run, by_id, 1))


if __name__ == "__main__":
    unittest.main()
