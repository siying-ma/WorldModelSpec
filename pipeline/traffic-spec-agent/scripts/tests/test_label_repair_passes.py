"""The order of the label repairs (`label_repair.run_repairs`): in passes, each law with a repair to make
gets one repair per pass, in ledger order, until none is left; a law that has none at its turn is passed
over; and a run stopped mid-pass (a budget pause, a stop past a commit) resumes the same pass where it
stopped, the turn under way first, so that no law gains or loses an attempt against an uninterrupted
run.

The world is the scheduler's alone: the run's label states and the iteration's progress are plain
dicts saved and restored as the loop's snapshot saves them (a deep copy at each `persist`), the
ledger is a stand-in with the real blocking contract, and each repair is a stand-in that ends as
`repair_law` ends one (its counts advanced, its active repair saved before its session and removed
when it ends)."""
import copy
import unittest
from types import SimpleNamespace
from unittest import mock

from harness import loop
from harness.phases import code as code_phase
from harness.phases import label_repair as lr
from harness.phases import review_repair
from harness.store.budget import BudgetPaused

A, B, C, D = "law-a", "law-b", "law-c", "law-d"


class Crash(BaseException):
    """A stop no repair outcome names."""


class World:
    """Laws awaiting their label repair, each with `limit` attempts; `effects[(law, n)]` runs when the
    law's n-th repair ends, `outcome[(law, n)]` is how it ends (`rolled_back` by default)."""

    def __init__(self, laws, limit=2, budget=100, awaiting=None):
        self.limit, self.calls, self.snap = limit, [], None
        self.run = SimpleNamespace(label_states={l: {"state": "awaiting_label_repair"} for l in laws},
                                   opts=SimpleNamespace(label_repair_budget=budget), iteration=1)
        for l in laws:
            if awaiting is not None and l not in awaiting:
                self.run.label_states[l]["state"] = "accepted"
        self.ledger = SimpleNamespace(entries={l: SimpleNamespace(law=l, state="planned", nodes=[l]) for l in laws})
        self.ledger.block = lambda law, gaps, reasons: setattr(self.ledger.entries[law], "state", "blocked")
        self.prog: dict = {}
        self.outcome, self.effects, self.pause_at, self.crash_after_commit = {}, {}, set(), set()

    # -- the loop's snapshot -------------------------------------------------------------------
    def persist(self):
        self.snap = copy.deepcopy({"label_states": self.run.label_states, "prog": self.prog,
                                   "ledger": {l: e.state for l, e in self.ledger.entries.items()}})

    def restore(self):
        """A later launch: the run, the ledger and the progress as the last snapshot holds them."""
        s = copy.deepcopy(self.snap)
        self.run.label_states, self.prog = s["label_states"], s["prog"]
        for l, state in s["ledger"].items():
            self.ledger.entries[l].state = state

    # -- one repair, as `repair_law` ends it ---------------------------------------------------
    def repair_law(self, run, ledger, training, law, defs, onto, gap_ledger, gaps_filed, to_user, prog, persist=None):
        st = run.label_states[law.id]
        n = int(st.get("repairs", 0)) + 1
        taken_up = bool(st.get("active"))
        st.setdefault("active", {"dir": f"repair/{law.id}/{int(st.get('sessions', 0)) + 1}"})
        persist()                                           # saved before its session is launched
        if (law.id, n) in self.pause_at and not taken_up:
            self.pause_at.discard((law.id, n))
            raise BudgetPaused("the Claude limit does not admit the session")
        self.calls.append((law.id, n) if not taken_up else (law.id, n, "taken up"))
        r = self.outcome.get((law.id, n), "rolled_back")
        st["repairs"], st["sessions"] = n, int(st.get("sessions", 0)) + 1
        st.pop("active", None)
        effect = self.effects.get((law.id, n))
        if effect:
            effect(self)
        if r == "committed":
            persist()                                       # the commit's own snapshot, with the iteration's progress
            if (law.id, n) in self.crash_after_commit:
                self.crash_after_commit.discard((law.id, n))
                raise Crash()
        return r

    def repairs(self):
        repairable = lambda run, ledger, law: run.label_states[law].get("state") == "awaiting_label_repair"
        with mock.patch.object(lr, "repair_law", self.repair_law), \
                mock.patch.object(lr, "waits_on", lambda *a: []), \
                mock.patch.object(loop, "label_scope", lambda run: None), \
                mock.patch.object(review_repair, "repairable", repairable), \
                mock.patch.object(review_repair, "attempt_limit", lambda run, law, opts=None: self.limit), \
                mock.patch.object(review_repair, "line_of", lambda *a: "label"), \
                mock.patch.object(review_repair, "route_without_data", lambda *a, **k: {}), \
                mock.patch.object(code_phase, "scope_unrestored", lambda run: {}), \
                mock.patch("harness.phases.aggregate.write_current_view", lambda *a, **k: None):
            by_id = {l: SimpleNamespace(id=l) for l in self.run.label_states}
            return lr.run_repairs(self.run, self.ledger, None, by_id, [], None, None, [], [], self.prog, self.persist)


class Passes(unittest.TestCase):

    def test_each_pass_gives_every_repairable_law_one_attempt_in_ledger_order(self):
        w = World([A, B, C], limit=2)
        out = w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1), (C, 1), (A, 2), (B, 2), (C, 2)])
        self.assertEqual(out, {A: ["rolled_back"] * 2, B: ["rolled_back"] * 2, C: ["rolled_back"] * 2})
        self.assertEqual({l: e.state for l, e in w.ledger.entries.items()}, {A: "blocked", B: "blocked", C: "blocked"})

    def test_a_law_without_a_repair_is_passed_over(self):
        w = World([A, B, C], limit=2, awaiting={A, C})
        w.repairs()
        self.assertEqual(w.calls, [(A, 1), (C, 1), (A, 2), (C, 2)])
        self.assertEqual(w.ledger.entries[B].state, "planned")

    def test_a_kept_repair_that_accepts_a_later_law_spares_it_its_turn(self):
        w = World([A, B, C], limit=2)
        w.outcome[(A, 1)] = "committed"
        w.effects[(A, 1)] = lambda w: (w.run.label_states[A].update(state="accepted"),
                                       w.run.label_states[C].update(state="accepted"))
        out = w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1), (B, 2)])
        self.assertNotIn(C, out)
        self.assertEqual(w.ledger.entries[C].state, "planned")

    def test_a_law_a_kept_repair_sends_back_to_repair_waits_for_its_turn_in_the_next_pass(self):
        w = World([A, B, C], limit=2, awaiting={B, C})
        w.outcome[(B, 1)] = "committed"
        w.effects[(B, 1)] = lambda w: w.run.label_states[A].update(state="awaiting_label_repair")
        w.repairs()
        self.assertEqual(w.calls, [(B, 1), (C, 1), (A, 1), (B, 2), (C, 2), (A, 2)])

    def test_a_repair_that_did_not_end_rests_its_law(self):
        w = World([A, B], limit=2)
        real = w.repair_law

        def unavailable(run, ledger, training, law, *a, **k):
            if law.id == A:
                run.label_states[A]["active"] = {"dir": "repair/law-a/1"}
                w.calls.append((A, "unavailable"))
                return "unavailable"
            return real(run, ledger, training, law, *a, **k)
        w.repair_law = unavailable
        out = w.repairs()
        self.assertEqual(w.calls, [(A, "unavailable"), (B, 1), (B, 2)])
        self.assertEqual(out[A], ["unavailable"])
        self.assertEqual(w.ledger.entries[A].state, "planned")

    def test_the_run_budget_spent_mid_pass_leaves_the_rest_waiting(self):
        """The laws the spent run-wide count no longer funds wait; a law whose own attempts are spent is
        still held for the operator at its turn, so nothing is left as label work the stage cannot do."""
        w = World([A, B, C], limit=2, budget=4)
        w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1), (C, 1), (A, 2)])
        self.assertEqual({l: e.state for l, e in w.ledger.entries.items()}, {A: "blocked", B: "planned", C: "planned"})


class Resume(unittest.TestCase):

    def test_a_budget_pause_resumes_the_pass_with_the_next_law_and_no_extra_attempt(self):
        w = World([A, B, C], limit=2)
        w.pause_at.add((C, 1))                                # paused as the third law's first session is launched
        with self.assertRaises(BudgetPaused):
            w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1)])
        w.restore()
        self.assertEqual(w.prog[lr.PASS], {"done": [A, B], "turn": {"law": C, "sessions": 0}})
        self.assertTrue(w.run.label_states[C].get("active"))
        w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1), (C, 1, "taken up"), (A, 2), (B, 2), (C, 2)])
        self.assertEqual({l: w.run.label_states[l]["repairs"] for l in (A, B, C)}, {A: 2, B: 2, C: 2})

    def test_the_active_repair_is_taken_up_first_from_a_progress_without_a_pass(self):
        """A snapshot saved before the pass was kept: the law whose repair a stop left active is taken up
        before any other law's turn, whatever its place in the ledger."""
        w = World([A, B, C], limit=2)
        w.run.label_states[C].update(active={"dir": "repair/law-c/1"}, repairs=0, sessions=0)
        w.repairs()
        self.assertEqual(w.calls, [(C, 1, "taken up"), (A, 1), (B, 1), (A, 2), (B, 2), (C, 2)])

    def test_a_stop_past_a_commit_point_counts_that_turn_as_done(self):
        w = World([A, B, C], limit=2)
        w.outcome[(B, 1)] = "committed"
        w.crash_after_commit.add((B, 1))
        with self.assertRaises(Crash):
            w.repairs()
        w.restore()
        self.assertEqual(w.prog[lr.PASS]["turn"], {"law": B, "sessions": 0})
        self.assertEqual(w.run.label_states[B]["repairs"], 1)
        w.repairs()
        self.assertEqual(w.calls, [(A, 1), (B, 1), (C, 1), (A, 2), (B, 2), (C, 2)])
        self.assertEqual({l: w.run.label_states[l]["repairs"] for l in (A, B, C)}, {A: 2, B: 2, C: 2})

    def test_a_pause_matches_the_uninterrupted_order_wherever_it_falls(self):
        ref = World([A, B, C, D], limit=3)
        ref.outcome[(B, 2)] = "committed"
        ref.repairs()
        order = [c[:2] for c in ref.calls]
        for at in order:
            with self.subTest(pause=at):
                w = World([A, B, C, D], limit=3)
                w.outcome[(B, 2)] = "committed"
                w.pause_at.add(at)
                with self.assertRaises(BudgetPaused):
                    w.repairs()
                w.restore()
                w.repairs()
                self.assertEqual([c[:2] for c in w.calls], order)
                self.assertEqual({l: w.run.label_states[l]["repairs"] for l in (A, B, C, D)},
                                 {l: ref.run.label_states[l]["repairs"] for l in (A, B, C, D)})


if __name__ == "__main__":
    unittest.main()
