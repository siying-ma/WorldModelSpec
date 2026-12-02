"""Attempts the operator gives back to a law (`grants` in its label state): a grant raises that law's
own attempt limit and the run's repair count limit by its `n`, so it takes nothing from another law;
it changes no count, no attempt row and no dollar cap, and a law with no grant is unaffected.

The world is the label repair's tests' (`repairing`): the candidate, the hooks, the ledger, the
routing and the snapshot are the real ones; sessions are stand-ins that write what a session writes."""
import copy
from dataclasses import replace
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness import loop
from harness.agents import session
from harness.phases import label_repair as lr
from harness.phases import review_repair
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L
from scripts.tests.test_label_repair_lifecycle import REC5
from scripts.tests.test_label_repair_recovery import Launches, repairs, saved, saver
from scripts.tests.test_label_repair_session import DIFF5, repairing

FIELDS = ("repairs", "sessions", "attempts", "grants")
ANSWER = {"record.jsonl": REC5, "lean.diff": DIFF5}
SPENT_ROWS = [{"session": 1, "dir": "iter-001/label_repair/x/repair-01", "iteration": 1, "candidate": "c1", "result": "rolled_back",
               "counted": True, "kept": False},
              {"session": 2, "dir": "iter-001/label_repair/x/repair-02", "iteration": 1, "candidate": "c2", "result": "lost_to_harness_defect",
               "counted": True, "kept": False}]


def grant(n: int) -> dict:
    return {"n": n, "by": "operator", "authorization": "operator ruling: lost attempts given back", "evidence": "the attempts' records",
            "at": "2026-12-02T00:00:00Z"}


def spend(run, law: str) -> None:
    """The law's own attempts spent, with their rows, as an earlier pass left them."""
    st = run.label_states[law]
    st.update(repairs=run.opts.label_repair_attempts, sessions=run.opts.label_repair_attempts, attempts=copy.deepcopy(SPENT_ROWS))


class Limits(Base):

    def test_a_grant_raises_only_its_laws_limit(self):
        with repairing() as (run, ledger, training, by_id):
            others = {law: review_repair.attempt_limit(run, law) for law in run.label_states if law != L[5]}
            base = review_repair.attempt_limit(run, L[5])
            run.label_states[L[5]]["grants"] = [grant(2)]
            self.assertEqual(review_repair.attempt_limit(run, L[5]), base + 2)
            self.assertEqual({law: review_repair.attempt_limit(run, law) for law in others}, others)
            self.assertIn(f"Label repair 1 of {run.opts.label_repair_attempts + 2} for this law", lr.law_state(run, L[5], 0))

    def test_the_run_wide_limit_rises_by_exactly_the_granted_total(self):
        with repairing() as (run, ledger, training, by_id):
            self.assertEqual(lr.budget(run), run.opts.label_repair_budget)
            other = next(law for law in run.label_states if law != L[5])
            run.label_states[L[5]]["grants"] = [grant(2), grant(1)]
            run.label_states[other]["grants"] = [grant(1)]
            self.assertEqual(lr.budget(run), run.opts.label_repair_budget + 4)
            self.assertEqual(lr.budget(run, mock.Mock(label_repair_budget=7)), 7 + 4)     # the launch's option, raised the same

    def test_a_malformed_grant_stops_the_run(self):
        with repairing() as (run, ledger, training, by_id):
            for bad in ({"n": 0, "authorization": "x"}, {"n": "1", "authorization": "x"}, {"n": True, "authorization": "x"},
                        {"n": 1}, {"n": 1, "authorization": " "}, "1"):
                run.label_states[L[5]]["grants"] = [bad]
                with self.assertRaises(ValueError):
                    review_repair.attempt_limit(run, L[5])
                with self.assertRaises(ValueError):
                    lr.budget(run)


class Repairs(Base):

    def test_a_law_with_no_grant_whose_attempts_are_spent_is_held(self):
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", Launches(ANSWER)) as launches:
            spend(run, L[5])
            out = repairs(run, ledger, training, by_id)
            self.assertEqual((out, launches.calls), ({}, []))
            self.assertEqual(ledger.entries[L[5]].state, "blocked")
            st = run.label_states[L[5]]
            self.assertEqual((st["repairs"], st["sessions"], st["attempts"]), (2, 2, SPENT_ROWS))

    def test_a_granted_attempt_runs_once_and_keeps_the_history(self):
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", Launches(ANSWER)) as launches:
            spend(run, L[5])
            run.label_states[L[5]]["grants"] = [grant(1)]
            before = copy.deepcopy(run.label_states[L[5]])
            out = repairs(run, ledger, training, by_id, persist=saver(run, ledger, {}))
            self.assertEqual(out, {L[5]: ["rolled_back"]})
            self.assertEqual([Path(c).name for c in launches.calls], ["repair-03"])          # one new session, numbered after the two
            st = run.label_states[L[5]]
            self.assertEqual((st["repairs"], st["sessions"]), (3, 3))
            self.assertEqual(st["attempts"][:2], before["attempts"])                         # the history untouched
            self.assertEqual(st["attempts"][2]["session"], 3)
            self.assertEqual(st["grants"], before["grants"])
            self.assertEqual(ledger.entries[L[5]].state, "blocked")                          # then spent again: held
            fresh, _ = saved(run)
            self.assertEqual(fresh.label_states[L[5]]["grants"], before["grants"])           # saved with the counts

    def test_a_grant_funds_its_law_when_the_run_wide_count_is_spent(self):
        with repairing() as (run, ledger, training, by_id), mock.patch.object(session, "run", Launches(ANSWER)) as launches:
            st = run.label_states[L[5]]
            st.update(repairs=1, sessions=1, attempts=copy.deepcopy(SPENT_ROWS[:1]))          # one own attempt left
            with mock.patch.object(run.opts, "label_repair_budget", 1):                       # the run's count spent by it
                to_user = []
                self.assertEqual(repairs(run, ledger, training, by_id, to_user=to_user), {})
                self.assertEqual(launches.calls, [])
                self.assertTrue(any("budget (1) is spent" in x for x in to_user), to_user)
                self.assertNotIn(L[5], loop.label_work(run, replace(run.opts, label_repair=True), ledger))
                st["grants"] = [grant(1)]
                self.assertEqual((lr.budget(run), review_repair.attempt_limit(run, L[5])), (2, run.opts.label_repair_attempts + 1))
                self.assertIn(L[5], loop.label_work(run, replace(run.opts, label_repair=True), ledger))
                to_user = []
                self.assertEqual(repairs(run, ledger, training, by_id, to_user=to_user), {L[5]: ["rolled_back"]})
                self.assertEqual(len(launches.calls), 1)                                      # exactly the one given back
                self.assertEqual((lr.used(run), lr.budget(run)), (2, 2))
                self.assertTrue(any("budget (2) is spent" in x for x in to_user), to_user)    # its own limit (3) is not the stop
                self.assertEqual(ledger.entries[L[5]].state, "planned")


class Kept(Base):

    def test_a_new_check_or_route_keeps_the_grants_and_the_counts(self):
        with repairing() as (run, ledger, training, by_id):
            spend(run, L[5])
            run.label_states[L[5]]["grants"] = [grant(1)]
            before = copy.deepcopy(run.label_states[L[5]])
            kept = review_repair._kept(run.label_states[L[5]])
            self.assertEqual({k: kept[k] for k in FIELDS}, {k: before[k] for k in FIELDS})
            chk = SimpleNamespace(outcome="mismatch", coverage={"matched": 0, "eligible": 1}, versions={})   # a new check of the law
            st = loop.label_state(run, L[5], chk, before["nodes"], run.dir / "probe", "c9")
            self.assertEqual({k: st.get(k) for k in FIELDS}, {k: before[k] for k in FIELDS})


if __name__ == "__main__":
    unittest.main()
