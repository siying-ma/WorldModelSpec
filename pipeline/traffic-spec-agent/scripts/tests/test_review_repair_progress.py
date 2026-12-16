"""The repairs of a labels stage driven by the label repairs' own pass (`label_repair.run_repairs`
with the loop's progress), law by law, under `review: required`: a law with training data whose
review stands on findings and whose labels disagree is repaired in one session per attempt, on one
counter. A kept repair commits the loop's progress (the operator's lines and the gaps filed so far)
in its candidate's snapshot, so a stop past its commit point resumes with no line, gap or committed
result lost and nothing said or asked twice.

The world is the joint repair's tests' (`test_review_spec_repair.reviewed`, with a second law awaiting
its label repair): the library, the candidate, the snapshot, the journal, the ledger, the routing,
the label check and the gap ledger are the real ones; the reviewer is the stand-in with the
production contracts, and the sessions are scripted."""
import json
import re
import unittest
from contextlib import contextmanager

from harness.phases import candidate as cand
from harness.phases import label_repair
from harness.store import jsonl, paths
from harness.store.gaps import GapLedger
from harness.store.ledger import ConceptLedger, Ledger, NodeLedger
from harness.store.state import Run, commit_state, prog_paths
from scripts.tests.test_behaviour_review_stage import Crash
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N, RECS, spec
from scripts.tests.test_review_spec_repair import revise, reviewed, spec_row

#: L-3 disagrees with one of its labels as well: it awaits its label repair beside L-5.
RECS3 = RECS + [("r3b", L[3], "violation", False, spec(N[3], "compliant"))]
#: L-3's repair withdraws a span for want of an atom: a gap is filed and the law blocked, nothing committed.
GAP3 = json.dumps({"node_id": N[3], "withdraw": {"kind": "atom", "span": "o1", "missing": "a lamp state", "distinction": "action", "changes": "a halt beside a lamp in the named state is forbidden, and beside one in another state it is not", "nearest": ["sig.warning_lamp: it tells whether a warning lamp is lit, not the lamp state the words name"]}})
CAND_ID = re.compile(r"\d{8}-\d{6}-[0-9a-f]{6}")


def normal(lines: list[str]) -> list[str]:
    return [CAND_ID.sub("<candidate>", x) for x in lines]


@contextmanager
def two_repairs(calls: list):
    """L-3 awaiting its label repair (its review clear), L-5 with findings and a label mismatch; the
    loop's progress and its commit as the labels stage has them."""
    with reviewed({L[3]: {"record.jsonl": GAP3}, L[5]: revise(N[5])}, recs=RECS3, calls=calls) as (run, ledger, training, by_id, fake):
        fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
        fake.next[L[5]] = spec_row("spec_clear")
        prog = {"to_user": ["`earlier`: a line the iteration said before its repairs"], "gaps_filed": [], "notes": []}
        persist = lambda: commit_state(run, ledger, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2), prog)
        yield run, ledger, training, by_id, prog, persist


def repairs(run, ledger, training, by_id, prog):
    return label_repair.run_repairs(run, ledger, training, by_id, [], label_repair.ontology.load(run.opts.ontology),
                                    GapLedger.for_run(paths.GAPS_DIR, run), prog["gaps_filed"], prog["to_user"], prog)


class OnePass(Base):

    def reference(self) -> tuple[dict, list[str], list[dict], dict, list]:
        """The pass uninterrupted: what it returns, says and files, the snapshot it leaves, its sessions."""
        calls = []
        with two_repairs(calls) as (run, ledger, training, by_id, prog, persist):
            self.assertEqual(label_repair.awaiting(run, ledger), [L[3], L[5]])
            out = repairs(run, ledger, training, by_id, prog)
            persist()
            return out, list(prog["to_user"]), list(prog["gaps_filed"]), jsonl.read_json(run.state_file, {}), list(calls)

    def test_one_session_per_attempt_on_one_counter(self):
        out, said, gaps, snap, calls = self.reference()
        self.assertEqual(out[L[3]], ["gap"])
        self.assertEqual(out[L[5]][0], "committed")                  # the findings cleared, the labels still disagree
        self.assertTrue(all(not x.startswith("review:") for x in out[L[5]]))
        self.assertEqual(snap["label_states"][L[5]]["repairs"], len(out[L[5]]))
        self.assertNotIn("repairs", snap.get("review_states", {}).get(L[5], {}))
        self.assertEqual(len(gaps), 1)
        self.assertEqual(len([c for c in calls if c[0] == L[5] and c[2] == "session"]), len(out[L[5]]))

    def test_a_stop_past_a_kept_repairs_commit_point_loses_nothing(self):
        """L-3's repair files a gap (in memory: no commit of its own), then L-5's first repair commits
        and the process stops past the commit point, before anything else is persisted. The next owner
        completes the commit; the snapshot holds every line said so far, the gap and the attempt;
        resumed, the pass asks no session of that attempt again and ends with exactly the lines, gaps
        and counts of the uninterrupted pass."""
        ref_out, ref_said, ref_gaps, ref_snap, ref_calls = self.reference()
        commit = next(i for i, x in enumerate(ref_said) if x.startswith(f"`{L[5]}`: repair kept"))
        if ref_said[commit + 1:commit + 2] and ref_said[commit + 1].startswith(f"`{L[5]}`: commit "):
            commit += 1                                                  # its place in the commit order, said with it
        calls = []
        with two_repairs(calls) as (run, ledger, training, by_id, prog, persist):
            real, seen = cand._apply, {"n": 0}

            def stop_once(journal, f, run_=None):
                if run_ is not None and seen["n"] == 0:
                    seen["n"] += 1
                    raise Crash()
                return real(journal, f, run_)
            from unittest import mock
            with mock.patch.object(cand, "_apply", stop_once):
                with self.assertRaises(Crash):
                    repairs(run, ledger, training, by_id, prog)
            cand._OPEN.clear()
            self.assertIsNotNone(cand.recover_pending())                 # the next owner completes the commit
            before = len(calls)

            fresh = Run(run.opts); snap = fresh.restore_state(); fresh.load_accepted()
            led = Ledger(run.ledger_file, list(L.values()), 2)
            fresh.law_entries = led.entries
            saved = prog_paths(snap["prog"], paths.local)
            self.assertEqual(normal(saved["to_user"]), normal(ref_said[:commit + 1]))   # every line said up to the commit
            self.assertEqual(saved["gaps_filed"], ref_gaps)
            self.assertEqual(led.entries[L[3]].state, "blocked")
            self.assertEqual((snap["label_states"][L[5]]["repairs"], snap["label_states"][L[5]].get("active")), (1, None))

            resumed = {"to_user": saved["to_user"], "gaps_filed": saved["gaps_filed"], "notes": saved.get("notes", [])}
            out = repairs(fresh, led, training, by_id, resumed)
            commit_state(fresh, led, ConceptLedger(fresh.concept_ledger_file, 3), NodeLedger(fresh.node_ledger_file, 2), resumed)
            self.assertEqual(list(out), [L[5]])                          # L-3 not again
            self.assertEqual(out[L[5]], ref_out[L[5]][1:])               # the attempts that followed the kept one
            self.assertEqual(normal(resumed["to_user"]), normal(ref_said))
            self.assertEqual(resumed["gaps_filed"], ref_gaps)
            self.assertEqual(len(calls) - before, len([c for c in ref_calls if c[0] == L[5]]) - 1)   # the kept attempt not asked again
            end = jsonl.read_json(fresh.state_file, {})
            self.assertEqual(end["label_states"][L[5]]["repairs"], ref_snap["label_states"][L[5]]["repairs"])
            self.assertEqual({d["law"]: d["state"] for d in end["ledger"]}, {d["law"]: d["state"] for d in ref_snap["ledger"]})


if __name__ == "__main__":
    unittest.main()
