"""The record of a law's repair attempts across an exception and a resume: every attempt that ends is
saved in the run's snapshot as it ends (its row in the law's attempt record, its counts), whatever
stops the run after; an attempt an exception stops is saved unfinished, with its directory, its
candidate and why, and a resume takes it up from its saved answer, never sending its session again
and counting it once; an answer set aside as stale is never read again; a new label check keeps the
law's counts; and a kept candidate whose route the review holds is published awaiting its review,
never accepted.

The world is the label repair's tests' (`repairing`, `reviewed`): the candidate, the hooks, the
ledger, the routing and the snapshot are the real ones; sessions are stand-ins that write what a
session writes, with its completion record."""
import json
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness import loop
from harness.agents import session
from harness.phases import candidate as cand
from harness.phases import label_repair as lr
from harness.phases import review_repair
from harness.store.gaps import GapLedger
from harness.store.ledger import ConceptLedger, Ledger, NodeLedger
from harness.store.state import Run, commit_state
from scripts.tests.test_candidate import Base, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_lifecycle import REC5, Responder
from scripts.tests.test_label_repair_session import DIFF5, REQUEST, repairing, set_verdict
from scripts.tests.test_review_spec_repair import repair as review_line_repair, reviewed, revise, spec_row


class Stop(BaseException):
    """A defect or a stop no repair outcome names."""


def saver(run, ledger, prog: dict):
    """The loop's `persist`: one commit of the run's snapshot."""
    return lambda: commit_state(run, ledger, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2), prog)


def repairs(run, ledger, training, by_id, persist=None, to_user=None):
    return lr.run_repairs(run, ledger, training, by_id, [], lr.ontology.load(run.opts.ontology),
                          GapLedger.for_run(lr.paths.GAPS_DIR, run), [], to_user if to_user is not None else [], {}, persist=persist)


def saved(run):
    """The run and its ledger as a later process restores them from the snapshot on disk, nothing else."""
    fresh = Run(run.opts)
    fresh.restore_state()
    fresh.load_accepted()
    fresh.iteration = run.iteration
    return fresh, Ledger(run.ledger_file, list(L.values()), 2)


class Launches:
    """Every session launch, by its directory: the label repair's answer it writes, others nothing."""

    def __init__(self, answer: dict[str, str]):
        self.answer, self.calls = answer, []

    def __call__(self, prompt, cwd=None, out_dir=None, label="session", **_k):
        d = Path(cwd)
        self.calls.append(str(d))
        if "label_repair" in d.parts:
            for name, text in self.answer.items():
                (d / name).write_text(text)
        (d / f"{label}_result.json").write_text(json.dumps({"result": {}, "code": 0}))


class Interrupted(Base):

    def test_an_exception_after_an_attempt_ended_leaves_its_count_saved(self):
        real, seen = cand.Candidate.verify, []

        def verify(txn, *a, **k):                       # the first candidate checked as it is; the second stopped while checked
            seen.append(txn.id)
            if len(seen) > 1:
                raise RuntimeError(f"candidate {txn.id} changed while it was checked")
            return real(txn, *a, **k)
        with repairing() as (run, ledger, training, by_id), \
                mock.patch.object(session, "run", Responder({"record.jsonl": REC5, "lean.diff": DIFF5})), \
                mock.patch.object(cand.Candidate, "verify", verify):
            with self.assertRaises(RuntimeError):
                repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            fresh, _ = saved(run)
            st = fresh.label_states[L[5]]
            self.assertEqual((st["repairs"], st["sessions"]), (1, 1))
            self.assertEqual([(a["session"], a["result"], a["counted"], a["kept"]) for a in st["attempts"]], [(1, "rolled_back", True, False)])
            self.assertEqual(st["active"]["dir"], f"iter-001/label_repair/{L[5]}/repair-02")
            self.assertIn("RuntimeError: candidate", st["active"]["interrupted"]["error"])
            self.assertEqual(st["active"]["interrupted"]["candidate"], seen[1])
            self.assertTrue(st["active"]["input"])

    def test_a_resume_takes_up_the_unfinished_attempt_without_a_new_session_and_counts_it_once(self):
        real, seen = cand.Candidate.verify, []

        def verify(txn, *a, **k):
            seen.append(txn.id)
            if len(seen) == 2:
                raise Stop()
            return real(txn, *a, **k)
        answer = {"record.jsonl": REC5, "lean.diff": DIFF5}
        with repairing() as (run, ledger, training, by_id), mock.patch.object(cand.Candidate, "verify", verify):
            with mock.patch.object(session, "run", Launches(answer)) as first:
                with self.assertRaises(Stop):
                    repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            self.assertEqual([Path(c).name for c in first.calls], ["repair-01", "repair-02"])
            fresh, ledger2 = saved(run)
            with mock.patch.object(session, "run", Launches(answer)) as again:
                out = repairs(fresh, ledger2, training, by_id, persist=saver(fresh, ledger2, {}))
            self.assertEqual(again.calls, [])                              # nothing sent again: its answer was taken up
            self.assertEqual(out, {L[5]: ["rolled_back"]})                 # then the law's attempts are spent
            st = fresh.label_states[L[5]]
            self.assertEqual((st["repairs"], st["sessions"]), (2, 2))      # the unfinished attempt counted once
            self.assertNotIn("active", st)
            self.assertEqual([(a["session"], a["dir"].rsplit("/", 1)[1], a["counted"], "interrupted" in a) for a in st["attempts"]],
                             [(1, "repair-01", True, False), (2, "repair-02", True, True)])
            self.assertEqual(ledger2.entries[L[5]].state, "blocked")
            again_saved, _ = saved(fresh)
            self.assertEqual(again_saved.label_states[L[5]]["repairs"], 2)

    def test_a_stop_during_coding_saves_the_candidate_its_coding_is_taken_up_from(self):
        rec = json.loads(REC5)
        rec["elements"] = [{"span": "o1", "atoms": ["kin.speed", "rel.occupies"], "derived": []}]

        def stop(txn, records, law=None, earlier=None, replanned=frozenset()):
            raise Stop()
        with repairing(outputs={"record.jsonl": json.dumps(rec)}) as (run, ledger, training, by_id), \
                mock.patch.object(lr, "code_in_candidate", stop):
            with self.assertRaises(Stop):
                repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            act = saved(run)[0].label_states[L[5]]["active"]
            self.assertEqual(act["stage"], "coding")
            self.assertTrue((run.dir / act["candidate"] / "status.json").is_file())
            self.assertEqual(act["interrupted"]["stage"], "coding")
            self.assertEqual(saved(run)[0].label_states[L[5]].get("repairs", 0), 0)

    def test_a_stop_before_the_session_answers_leaves_the_active_repair_saved(self):
        def stopped(*a, **k):
            raise Stop()
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", stopped), \
                mock.patch.object(lr, "interrupted", lambda *a, **k: None):     # as a kill: nothing runs after the launch
            with self.assertRaises(Stop):
                repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            act = saved(run)[0].label_states[L[5]]["active"]
            self.assertEqual(act["dir"], f"iter-001/label_repair/{L[5]}/repair-01")


class Bookkeeping(Base):
    """What a repair files after its candidate closes (change requests, gaps) is filed before its
    session ends: an exception there leaves the repair unfinished, saved as such, whatever save follows
    it, and a resume files it once from the same answer."""

    def test_a_filing_that_fails_leaves_the_repair_to_be_taken_up_and_files_once(self):
        answer = {"change_request.json": json.dumps([REQUEST])}
        with repairing() as (run, ledger, training, by_id):
            persist = saver(run, ledger, {})
            with mock.patch.object(session, "run", Launches(answer)) as first, \
                    mock.patch.object(lr, "file_requests", side_effect=lr.jsonl.DataIntegrityError(Path("operator_queue.jsonl"), 1, "not JSON")):
                with self.assertRaises(lr.jsonl.DataIntegrityError):
                    repairs(run, ledger, training, by_id, persist=persist)
                persist()                                                  # as the loop does before raising it again
            self.assertEqual([Path(c).name for c in first.calls], ["repair-01"])
            fresh, ledger2 = saved(run)
            st = fresh.label_states[L[5]]
            self.assertEqual((st.get("repairs", 0), st.get("attempts", [])), (0, []))
            self.assertIn("DataIntegrityError", st["active"]["interrupted"]["error"])
            self.assertEqual(ledger2.entries[L[5]].state, "planned")
            with mock.patch.object(session, "run", Launches(answer)) as again:
                out = repairs(fresh, ledger2, training, by_id, persist=saver(fresh, ledger2, {}))
            self.assertEqual(again.calls, [])                              # its answer taken up, nothing sent again
            self.assertEqual(out, {L[5]: ["requested"]})
            st = fresh.label_states[L[5]]
            self.assertEqual([(a["result"], a["counted"], "interrupted" in a) for a in st["attempts"]], [("requested", True, True)])
            self.assertEqual(st["repairs"], 1)
            self.assertEqual(ledger2.entries[L[5]].state, "blocked")
            self.assertEqual(len(lr.jsonl.read_strict(fresh.dir / lr.OUTER_FILE)), 1)


class CommittedRequests(Base):
    """A kept repair that also asked for change requests records them in its commit's snapshot: a
    filing that fails after the commit leaves them recorded there, whatever save follows it, and the
    next launch (`file_unfiled`) files each once, none twice, with the law's state as the commit left it."""

    ANSWER = {"record.jsonl": REC5, "lean.diff": DIFF5}
    OTHER = {**REQUEST, "object": "label", "target": "r5b", "evidence": "r5b: the label"}

    def kept(self, training):
        set_verdict(training, "r5a", N[5], "compliant")
        set_verdict(training, "r5b", N[5], "violated")

    def resumed(self, run, training, by_id, answer):
        """A later launch: the run restored from its snapshot, its recorded requests filed, its repairs run."""
        fresh, ledger2 = saved(run)
        said = lr.file_unfiled(fresh)
        with mock.patch.object(session, "run", Launches(answer)) as again:
            out = repairs(fresh, ledger2, training, by_id, persist=saver(fresh, ledger2, {}))
        return fresh, ledger2, said, again, out

    def test_a_filing_that_fails_after_the_commit_is_filed_once_by_the_next_launch(self):
        answer = {**self.ANSWER, "change_request.json": json.dumps([REQUEST])}
        with repairing() as (run, ledger, training, by_id):
            self.kept(training)
            persist = saver(run, ledger, {})
            with mock.patch.object(session, "run", Launches(answer)), \
                    mock.patch.object(lr, "file_requests", side_effect=lr.jsonl.DataIntegrityError(Path("outer_requests.jsonl"), 1, "not JSON")):
                with self.assertRaises(lr.jsonl.DataIntegrityError):
                    repairs(run, ledger, training, by_id, persist=persist)
                persist()                                                  # as the loop does before raising it again
            self.assertFalse((run.dir / lr.OUTER_FILE).exists())
            st = saved(run)[0].label_states[L[5]]
            self.assertEqual(st["unfiled_requests"], {"iteration": run.iteration, "requests": [REQUEST]})
            self.assertEqual([(a["result"], a["kept"]) for a in st["attempts"]], [("committed", True)])
            fresh, ledger2, said, again, out = self.resumed(run, training, by_id, answer)
            self.assertEqual(said, [f"`{L[5]}`: change request on core `{REQUEST['target']}` filed in {lr.OUTER_FILE}"])
            self.assertEqual((again.calls, out), ([], {}))                 # no session again: the repair was committed
            rows = lr.jsonl.read_strict(fresh.dir / lr.OUTER_FILE)
            self.assertEqual([(r["law"], r["target"], r["iteration"], len(r["seen"])) for r in rows],
                             [(L[5], REQUEST["target"], run.iteration, 1)])
            st = saved(fresh)[0].label_states[L[5]]
            self.assertNotIn("unfiled_requests", st)
            self.assertEqual((st["repairs"], st["sessions"], "active" in st), (1, 1, False))
            self.assertEqual([(a["result"], a["counted"], a["kept"]) for a in st["attempts"]], [("committed", True, True)])
            self.assertEqual(ledger2.entries[L[5]].state, ledger.entries[L[5]].state)
            self.assertEqual(lr.file_unfiled(saved(fresh)[0]), [])         # nothing left to file

    def test_a_filing_cut_short_files_nothing_twice(self):
        answer = {**self.ANSWER, "change_request.json": json.dumps([REQUEST, self.OTHER])}
        real = lr.file_requests

        def first_only(run, law, requests, to_user, iteration=None):  # the first request filed, then a stop
            real(run, law, requests[:1], to_user, iteration)
            raise lr.jsonl.DataIntegrityError(Path(lr.OPERATOR_FILE), 1, "not JSON")
        with repairing() as (run, ledger, training, by_id):
            self.kept(training)
            persist = saver(run, ledger, {})
            with mock.patch.object(session, "run", Launches(answer)), mock.patch.object(lr, "file_requests", first_only):
                with self.assertRaises(lr.jsonl.DataIntegrityError):
                    repairs(run, ledger, training, by_id, persist=persist)
                persist()
            self.assertEqual(len(lr.jsonl.read_strict(run.dir / lr.OUTER_FILE)), 1)
            self.assertFalse((run.dir / lr.OPERATOR_FILE).exists())
            fresh, ledger2, said, again, out = self.resumed(run, training, by_id, answer)
            self.assertEqual(again.calls, [])
            for name, req in ((lr.OUTER_FILE, REQUEST), (lr.OPERATOR_FILE, self.OTHER)):
                rows = lr.jsonl.read_strict(fresh.dir / name)
                self.assertEqual([(r["target"], r["seen"]) for r in rows],
                                 [(req["target"], [{"evidence": req["evidence"], "iteration": run.iteration}])])
            st = saved(fresh)[0].label_states[L[5]]
            self.assertNotIn("unfiled_requests", st)
            self.assertEqual(st["repairs"], 1)

    def test_a_kept_repair_whose_filing_succeeds_leaves_nothing_recorded(self):
        answer = {**self.ANSWER, "change_request.json": json.dumps([REQUEST])}
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", Launches(answer)):
            self.kept(training)
            self.assertEqual(repairs(run, ledger, training, by_id, persist=saver(run, ledger, {})), {L[5]: ["committed"]})
            self.assertNotIn("unfiled_requests", saved(run)[0].label_states[L[5]])
            self.assertEqual(len(lr.jsonl.read_strict(run.dir / lr.OUTER_FILE)), 1)


class ConceptReviewTakenUp(unittest.TestCase):

    def test_an_earlier_candidates_concept_review_enters_the_new_one_once(self):
        import tempfile
        with tempfile.TemporaryDirectory() as t:
            earlier, area = Path(t) / "old", Path(t) / "new"
            (earlier / "review" / "drv_a_b").mkdir(parents=True)
            (earlier / "review" / "drv_a_b" / "review_outcome.json").write_text('{"inputs": "i", "final": true}')
            txn = SimpleNamespace(area=area)
            lr.take_up_review(txn, earlier, "drv.a.b")
            self.assertEqual((area / "review" / "drv_a_b" / "review_outcome.json").read_text(), '{"inputs": "i", "final": true}')
            (area / "review" / "drv_a_b" / "review_outcome.json").write_text("{}")
            lr.take_up_review(txn, earlier, "drv.a.b")                  # what this candidate has is never replaced
            self.assertEqual((area / "review" / "drv_a_b" / "review_outcome.json").read_text(), "{}")
            lr.take_up_review(txn, None, "drv.c.d")
            self.assertFalse((area / "review" / "drv_c_d").exists())


class SetAside(Base):

    def test_a_stale_answer_is_never_read_again(self):
        resp = Launches({"record.jsonl": REC5, "lean.diff": DIFF5})
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", resp), \
                mock.patch.object(lr, "changes_of", side_effect=lr.Stale("its provider was superseded")):
            self.assertEqual(repairs(run, ledger, training, by_id), {L[5]: ["stale"]})
            self.assertEqual(repairs(run, ledger, training, by_id), {L[5]: ["stale"]})
            self.assertEqual([Path(c).name for c in resp.calls], ["repair-01", "repair-02"])   # a new session, in its own directory
            st = run.label_states[L[5]]
            self.assertEqual((st.get("repairs", 0), st["sessions"]), (0, 2))
            self.assertEqual([(a["result"], a["counted"]) for a in st["attempts"]], [("stale", False), ("stale", False)])


class Counts(Base):

    def test_a_new_check_keeps_the_laws_counts_and_record(self):
        with repairing() as (run, ledger, training, by_id):
            run.label_states[L[5]].update(repairs=1, sessions=3, attempts=[{"session": 3, "counted": True}])
            chk = SimpleNamespace(outcome="mismatch", coverage={"matched": 0, "eligible": 1}, versions={})
            st = loop.label_state(run, L[5], chk, [N[5]], run.dir / "label", "c")
            self.assertEqual((st["repairs"], st["sessions"], st["attempts"]), (1, 3, [{"session": 3, "counted": True}]))
            self.assertIn("attempts", review_repair.KEPT)

    def test_a_kept_repair_records_its_attempt_as_kept(self):
        with repairing() as (run, ledger, training, by_id), \
                mock.patch.object(session, "run", Responder({"record.jsonl": REC5, "lean.diff": DIFF5})):
            set_verdict(training, "r5a", N[5], "compliant")
            set_verdict(training, "r5b", N[5], "violated")
            r = repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            self.assertEqual(r, {L[5]: ["committed"]})
            st = saved(run)[0].label_states[L[5]]
            self.assertEqual([(a["session"], a["result"], a["counted"], a["kept"]) for a in st["attempts"]], [(1, "committed", True, True)])


    def test_a_snapshot_changed_by_anything_but_the_owner_still_refuses_the_commit(self):
        inner = Responder({"record.jsonl": REC5, "lean.diff": DIFF5})

        def writes_snapshot(prompt, cwd=None, **k):
            inner(prompt, cwd=cwd, **k)
            f = Path(cwd).parents[3] / "state.json"
            f.write_text(f.read_text() + " ")             # after the owner saved it: no save of the owner's
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", writes_snapshot):
            set_verdict(training, "r5a", N[5], "compliant")
            set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(lr.repair_law(run, ledger, training, by_id[L[5]], [], lr.ontology.load(run.opts.ontology),
                                           GapLedger.for_run(lr.paths.GAPS_DIR, run), [], [], {}, persist=saver(run, ledger, {})),
                             "rolled_back")
            self.assertIn("production baseline moved", run.label_states[L[5]]["last_repair"]["outcome"])


class HeldRoute(Base):

    def test_a_kept_candidate_the_review_holds_is_published_awaiting_its_review(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
            fake.next[L[5]] = spec_row("spec_finding", ["f2"])                 # one finding cleared, one left
            set_verdict(training, "r5a", N[5], "compliant")                # every label now matches
            set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(review_line_repair(run, ledger, training, by_id, L[5]), "committed")
            st = run.label_states[L[5]]
            self.assertEqual((st["outcome"], st["state"], ledger.entries[L[5]].state), ("aligned", "awaiting_review", "planned"))
            self.assertTrue(review_repair.repairable(run, ledger, L[5]))   # its findings are repaired on the next pass


if __name__ == "__main__":
    unittest.main()
