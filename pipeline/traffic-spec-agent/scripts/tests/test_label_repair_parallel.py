"""Label and review repairs of several laws at once (`run_repairs` with `--workers` above one).

- The process-wide state a candidate puts in force is the calling thread's: the library locations
  (`paths.at_library`), the gate's candidate scope, the production watch; the evaluation lock and the
  monitor's process limit are the run's, whatever library is in force.
- The commit token serves first come, first served; the owner's child processes started for an open
  candidate do not keep another candidate from opening; what a snapshot means to a candidate ignores a
  repair saving its own attempt.
- A candidate whose production moved since it opened is re-opened on production as it is now with the
  same change set and verified again there, its gate verdicts reused by admission key; one that
  rewrote what production rewrote since is never published over it.
- The scheduler keeps the passes: one turn per law per pass, a barrier between passes, the repairs in
  flight counted against the run's budget, a superseded turn asked again in the same pass uncharged,
  and the turns under way taken up first after a stop.
- End to end through the loop (`test_label_repair_e2e.LabelFixture`, two workers): independent repairs
  both commit, the second re-verified with its results reused; a change that reaches the other's
  rules is checked again on the other's commit; a regression only the two together make is rolled
  back; two rewrites of one concept never merge; a stray production write halts every repair, charging
  none; a budget pause lets the repair in flight commit; a stop at any step resumes to the end an
  uninterrupted run reaches; the commit order is said in the run's log."""
import collections
import copy
import difflib
import json
import tempfile
import threading
import time
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.checks import gate
from harness.lean import lean
from harness.phases import candidate as cand
from harness.phases import integrate
from harness.phases import label_check
from harness.phases import label_repair as lr
from harness.store import owner, paths
from harness.store.budget import BudgetPaused
from scripts.tests.test_candidate import Gates, Txn, files, standard, world, CA, CD, NM, NN
from scripts.tests.test_label_repair_e2e import CAND_ID, CPATH, LabelFixture, MONITOR, RULE5, RULE6, C as CONCEPT, v, verdict_lines
from scripts.tests.test_label_repair_passes import A, B, C, World
from scripts.tests.test_recovery import Crash as LoopCrash, World as LoopWorld, concept, node


# ---------------------------------------------------------------------------------------------
# 1. What a candidate puts in force is its own thread's; the locks are the run's
# ---------------------------------------------------------------------------------------------
class ThreadLocal(unittest.TestCase):

    def test_two_threads_under_at_library_each_see_their_own_library(self):
        seen, ready = {}, threading.Barrier(2)

        def look(name):
            with paths.at_library(Path(f"/tmp/lib-{name}")):
                ready.wait(5)                                       # both in force at once
                seen[name] = (paths.LIBRARY, paths.CORE, paths.production_library())
                ready.wait(5)
        ts = [threading.Thread(target=look, args=(n,)) for n in ("a", "b")]
        [t.start() for t in ts]
        [t.join() for t in ts]
        prod = paths.LIBRARY
        self.assertEqual(seen["a"], (Path("/tmp/lib-a"), Path("/tmp/lib-a/TrafficSpec/Core"), prod))
        self.assertEqual(seen["b"], (Path("/tmp/lib-b"), Path("/tmp/lib-b/TrafficSpec/Core"), prod))
        with mock.patch.object(paths, "LIBRARY", Path("/tmp/patched")):    # a module value set by hand still holds
            self.assertEqual(paths.LIBRARY, Path("/tmp/patched"))
            with paths.at_library(Path("/tmp/x")):
                self.assertEqual(paths.LIBRARY, Path("/tmp/x"))
            self.assertEqual(paths.LIBRARY, Path("/tmp/patched"))
        self.assertEqual(paths.LIBRARY, prod)

    def test_the_gate_scope_is_the_calling_threads(self):
        seen, ready = {}, threading.Barrier(2)

        def scoped(name):
            with gate.candidate_scope(gate.CandidateScope(Path(f"/tmp/tree-{name}"), frozenset())):
                ready.wait(5)
                seen[name] = gate._CANDIDATE.get().root
                ready.wait(5)
        ts = [threading.Thread(target=scoped, args=(n,)) for n in ("a", "b")]
        [t.start() for t in ts]
        [t.join() for t in ts]
        self.assertEqual(seen, {"a": Path("/tmp/tree-a"), "b": Path("/tmp/tree-b")})
        self.assertIsNone(gate._CANDIDATE.get())

    def test_an_exclusive_evaluation_in_one_copy_holds_off_evaluations_in_another(self):
        with tempfile.TemporaryDirectory() as t:
            prod, a, b = (Path(t) / n for n in ("prod", "a", "b"))
            for d in (prod, a, b):
                d.mkdir()
            order, started = [], threading.Event()

            def alone():
                with paths.at_library(a), lean.evaluation_lock(paths.LIBRARY, exclusive=True):
                    started.set()
                    time.sleep(0.3)
                    order.append("exclusive done")

            def beside():
                started.wait(5)
                with paths.at_library(b), lean.evaluation_lock(paths.LIBRARY):
                    order.append("shared ran")
            with mock.patch.object(paths, "LIBRARY", prod):
                ts = [threading.Thread(target=alone), threading.Thread(target=beside)]
                [x.start() for x in ts]
                [x.join() for x in ts]
                self.assertTrue((prod / ".harness.evaluation.lock").exists())
            self.assertEqual(order, ["exclusive done", "shared ran"])
            self.assertFalse((a / ".harness.evaluation.lock").exists())

    def test_the_monitor_processes_of_every_check_share_one_limit(self):
        live, peak, lock = [0], [0], threading.Lock()

        def fake_run(*a, **k):
            with lock:
                live[0] += 1
                peak[0] = max(peak[0], live[0])
            time.sleep(0.05)
            with lock:
                live[0] -= 1
            return SimpleNamespace(returncode=0, stdout="", stderr="")
        lim = label_check.Limits(jobs=2)
        with mock.patch.object(label_check, "_SLOTS", [threading.BoundedSemaphore(2)]), \
                mock.patch.object(label_check.subprocess, "run", fake_run):
            ts = [threading.Thread(target=label_check.run_rule, args=(Path("m"), {"manifest": Path("x"), "trace": Path("t")}, "R",
                                                                       Path("r"), lim)) for _ in range(6)]
            [t.start() for t in ts]
            [t.join() for t in ts]
        self.assertEqual(peak[0], 2)


class Coordination(unittest.TestCase):

    def test_the_token_serves_first_come_first_served_and_is_reentrant(self):
        tok, order, holding = lr._Token(), [], threading.Event()

        def first():
            with tok:
                with tok:                                           # its holder takes it again freely
                    holding.set()
                    time.sleep(0.2)
                order.append("first")
        waiters = []
        t0 = threading.Thread(target=first)
        t0.start()
        holding.wait(5)
        for name in ("second", "third", "fourth"):
            t = threading.Thread(target=lambda n=name: (tok.acquire(), order.append(n), tok.release()))
            t.start()
            waiters.append(t)
            time.sleep(0.05)                                        # each queued after the one before
        [t.join() for t in [t0] + waiters]
        self.assertEqual(order, ["first", "second", "third", "fourth"])

    def test_a_candidates_own_children_do_not_keep_another_from_draining(self):
        sched = cand.Scheduling()
        with mock.patch.object(owner, "_FD", object()), mock.patch.object(owner, "_RECORD", {"pgids": []}), \
                mock.patch.object(owner, "_write", lambda: None), mock.patch.object(owner, "_TAGS", {}), \
                mock.patch.object(cand, "_OPEN", cand._Opened()), sched.pause():
            cand._OPEN.add("r", "cand-a")
            with owner.working_in("cand-a"):
                owner.register(101)
            self.assertEqual(sched.drained(), [])                    # an open candidate's session runs beside the opening
            owner.register(102)                                     # a child of no candidate: the production tree may be written
            self.assertIn("102", " ".join(sched.drained()))
            cand._OPEN.discard("r", "cand-a")
            self.assertIn("101", " ".join(sched.drained()))         # its candidate closed: its child counts again
            owner.unregister(101); owner.unregister(102)
            self.assertEqual(sched.drained(), [])

    def test_pauses_may_overlap(self):
        sched = cand.Scheduling()
        with sched.pause():
            with sched.pause():
                self.assertTrue(sched.paused)
            self.assertTrue(sched.paused)                          # one repair's pause ending resumes nothing
        self.assertFalse(sched.paused)

    def test_what_a_snapshot_means_ignores_a_repair_saving_its_own_attempt(self):
        snap = {"accepted_nodes": {"N": {"node_id": "N"}}, "accepted_concepts": {}, "fenced": {}, "fence_history": [], "rechecked": {},
                "ledger": [{"law": "L", "state": "planned", "nodes": ["N"], "gaps": [], "own_gaps": [], "waits_on": [], "reasons": [],
                            "attempts": 1}],
                "label_states": {"L": {"outcome": "mismatch", "repairs": 0}}, "review_states": {}, "prog": {"stage": "integrated"}}
        with tempfile.TemporaryDirectory() as t:
            f = Path(t) / "state.json"

            def digest(s):
                f.write_text(json.dumps(s))
                return cand.state_digest(f)
            was = digest(snap)
            saved = copy.deepcopy(snap)
            saved["label_states"]["L"].update(active={"dir": "x", "stage": "coding"}, sessions=1, attempts=[{"result": "set_aside"}],
                                              last_outcome="refused", reports=[{"concept": "c"}])
            saved["prog"]["label_pass"] = {"done": ["L"], "turns": []}
            saved["ledger"][0]["attempts"] = 2
            self.assertEqual(digest(saved), was)
            blocked = copy.deepcopy(snap)
            blocked["ledger"][0]["state"] = "blocked"
            self.assertNotEqual(digest(blocked), was)
            checked = copy.deepcopy(snap)
            checked["label_states"]["L"]["outcome"] = "aligned"
            self.assertNotEqual(digest(checked), was)


# ---------------------------------------------------------------------------------------------
# 2. A candidate on a production that moved since it opened
# ---------------------------------------------------------------------------------------------
class Reopen(unittest.TestCase):
    def setUp(self):
        cand._OPEN.clear()
        self.addCleanup(cand._OPEN.clear)

    def two(self, run, gates):
        sched = cand.Scheduling()
        stack = [sched.pause(), mock.patch.object(gate, "_toolchain", gates),
                 mock.patch.object(integrate, "verify_library", lambda *a, **k: ("verified", [], set()))]
        for c in stack:
            c.__enter__()
        self.addCleanup(lambda: [c.__exit__(None, None, None) for c in reversed(stack)])
        open_ = lambda: cand.Candidate.open(run, base=None, validator=lambda *a: [], hooks=(), scheduling=sched, slots=3)
        return open_

    def test_a_disjoint_candidate_is_reverified_on_the_newer_production_with_its_gate_verdicts_reused(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            gates = Gates()
            open_ = self.two(run, gates)
            x, y = open_(), open_()
            x.apply([cand.Change("node", NN, nodes[NN], files("node", NN, "x"))])
            y.apply([cand.Change("node", NM, nodes[NM], files("node", NM, "y"))])
            self.assertTrue(all(r.status == "pass" for r in x.verify() + y.verify()))
            x.commit()
            self.assertEqual(y.moved(), ["admission.json", "state.json", "tree"])
            self.assertEqual(y.conflicts(), [])
            before = len(gates.calls)
            y2 = y.reopen((), slots=3)
            results = y2.verify()
            self.assertTrue(all(r.status == "pass" for r in results), results)
            self.assertEqual(len(gates.calls), before)                              # its only gate, reused by admission key
            [g] = [r for r in results if r.check == "gate"]
            self.assertIn(f"reused from candidate {y.id}", " ".join(g.details))
            y.rollback("re-opened")
            y2.commit()
            for ident, mark in ((NN, "x"), (NM, "y")):                               # production holds both changes
                for rel, text in files("node", ident, mark).items():
                    self.assertEqual((lib / rel).read_text(), text)

    def test_a_candidate_reached_by_the_other_commit_has_its_gate_run_again(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            gates = Gates()
            open_ = self.two(run, gates)
            x, y = open_(), open_()
            x.apply([cand.Change("concept", CA, concepts[CA], files("concept", CA, "x"))])     # NN calls CB, which calls CA
            y.apply([cand.Change("node", NN, nodes[NN], files("node", NN, "y"))])
            x.verify(); y.verify()
            x.commit()
            before = len(gates.calls)
            y2 = y.reopen((), slots=3)
            results = y2.verify()
            self.assertTrue(all(r.status == "pass" for r in results), results)
            self.assertGreater(len(gates.calls), before)                             # its context changed: gated again
            self.assertFalse(any("reused from" in str(d) for r in results if r.subject == NN for d in r.details))
            y.rollback("re-opened")

    def test_two_rewrites_of_one_record_conflict(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            open_ = self.two(run, Gates())
            x, y = open_(), open_()
            x.apply([cand.Change("concept", CD, concepts[CD], files("concept", CD, "x"))])
            y.apply([cand.Change("concept", CD, concepts[CD], files("concept", CD, "y"))])
            x.verify(); y.verify()
            x.commit()
            self.assertTrue(any(c.startswith("file ") for c in y.conflicts()), y.conflicts())
            y.rollback("superseded")
            for rel, text in files("concept", CD, "x").items():
                self.assertEqual((lib / rel).read_text(), text)

    def test_a_commit_merges_label_states_in_place(self):
        concepts, nodes = standard()
        with world(concepts, nodes) as (run, lib):
            run.label_states = {"TEST-CAND": {"outcome": "mismatch", "repairs": 0}, "OTHER": {"outcome": "aligned"}}
            held = run.label_states["OTHER"]
            with Txn(run) as txn:
                txn.apply([cand.Change("node", NN, nodes[NN], files("node", NN, "v2"))])
                txn.verify()
                txn.commit(label_updates={"OTHER": {"outcome": "mismatch", "last_outcome": None}})
            self.assertIs(run.label_states["OTHER"], held)                           # a repair holding it keeps a live one
            self.assertEqual(held["outcome"], "mismatch")


# ---------------------------------------------------------------------------------------------
# 3. The scheduler with several workers
# ---------------------------------------------------------------------------------------------
class Workers(World):
    """`test_label_repair_passes.World` with repairs that may run at once: each records when it begins
    and ends, may wait for an event (`waits[(law, n)]`) and set one (`sets[(law, n)]`); `superseded`
    ends a repair uncounted, as a superseded turn ends."""

    def __init__(self, laws, workers=2, **k):
        super().__init__(laws, **k)
        self.run.opts.workers, self.run.opts.run_id = workers, "r"
        self.run.dir = Path("/nonexistent/results/r")              # the run's directory lies outside the tree it digests
        self.events, self.waits, self.sets, self.order = collections.defaultdict(threading.Event), {}, {}, []
        self.guard = lr.RUN_STATE                                  # what a repair changes in the run's state, as the real one does

    def repair_law(self, run, ledger, training, law, defs, onto, gap_ledger, gaps_filed, to_user, prog, persist=None, par=None):
        st = run.label_states[law.id]
        with self.guard:
            n = int(st.get("repairs", 0)) + 1
            taken_up = bool(st.get("active"))
            st.setdefault("active", {"dir": f"repair/{law.id}/{int(st.get('sessions', 0)) + 1}"})
            self.order.append(("begin", law.id, n))
        persist()
        if (law.id, n) in self.sets:
            self.events[self.sets[(law.id, n)]].set()
        if (law.id, n) in self.waits:
            self.events[self.waits[(law.id, n)]].wait(5)
        if (law.id, n) in self.pause_at and not taken_up:
            self.pause_at.discard((law.id, n))
            raise BudgetPaused("the Claude limit does not admit the session")
        time.sleep(0.02)
        with self.guard:
            self.calls.append((law.id, n) if not taken_up else (law.id, n, "taken up"))
            r = self.outcome.pop((law.id, n), "rolled_back") if self.outcome.get((law.id, n)) == "superseded" else \
                self.outcome.get((law.id, n), "rolled_back")
            if r != "superseded":
                st["repairs"] = n
            st["sessions"] = int(st.get("sessions", 0)) + 1
            st.pop("active", None)
            self.order.append(("end", law.id, n))
        persist()
        return r

    def repairs(self):
        with mock.patch.object(gate, "repo_digest", lambda root=None: {}):
            return super().repairs()


class Scheduler(unittest.TestCase):

    def test_each_law_gets_one_turn_per_pass_and_a_pass_begins_once_the_last_ended(self):
        w = Workers([A, B, C], limit=2)
        out = w.repairs()
        self.assertEqual(sorted(w.calls), [(A, 1), (A, 2), (B, 1), (B, 2), (C, 1), (C, 2)])
        self.assertEqual(out, {A: ["rolled_back"] * 2, B: ["rolled_back"] * 2, C: ["rolled_back"] * 2})
        last_end = max(i for i, e in enumerate(w.order) if e[0] == "end" and e[2] == 1)
        first_begin = min(i for i, e in enumerate(w.order) if e[0] == "begin" and e[2] == 2)
        self.assertLess(last_end, first_begin)                                         # the barrier
        self.assertEqual(max(sum(1 for x in w.order[:i] if x[0] == "begin") - sum(1 for x in w.order[:i] if x[0] == "end")
                             for i in range(len(w.order) + 1)), 2)                       # two at once, never more
        self.assertEqual(w.prog[lr.PASS]["turns"], [])

    def test_the_repairs_in_flight_count_against_the_run_budget(self):
        w = Workers([A, B], limit=2, budget=1)                                           # A is in flight when B's turn comes
        w.repairs()
        self.assertEqual(w.calls, [(A, 1)])
        self.assertEqual({l: e.state for l, e in w.ledger.entries.items()}, {A: "planned", B: "planned"})

    def test_a_superseded_turn_is_asked_again_in_the_same_pass_uncharged(self):
        w = Workers([A, B], limit=1)
        w.outcome[(A, 1)] = "superseded"
        out = w.repairs()
        self.assertEqual(sorted(w.calls), [(A, 1), (A, 1), (B, 1)])
        self.assertEqual(w.run.label_states[A]["repairs"], 1)                            # counted once
        self.assertEqual(out[A], ["rolled_back"])
        self.assertEqual({l: e.state for l, e in w.ledger.entries.items()}, {A: "blocked", B: "blocked"})

    def test_a_pause_lets_the_repair_in_flight_end_and_the_turns_under_way_go_first_on_resume(self):
        ref = Workers([A, B, C], limit=2)
        ref.repairs()
        w = Workers([A, B, C], limit=2)
        w.pause_at.add((A, 1))
        w.sets[(B, 1)], w.waits[(A, 1)] = "b-began", "b-began"                          # B is in flight when A pauses
        with self.assertRaises(BudgetPaused):
            w.repairs()
        self.assertEqual(w.calls, [(B, 1)])                                             # B ended; C never started
        w.restore()
        self.assertEqual([t["law"] for t in w.prog[lr.PASS]["turns"]], [A])
        self.assertTrue(w.run.label_states[A].get("active"))
        began = len(w.order)
        w.repairs()
        self.assertEqual(w.order[began], ("begin", A, 1))                                # the turn under way first
        self.assertIn((A, 1, "taken up"), w.calls)
        self.assertEqual({l: w.run.label_states[l]["repairs"] for l in (A, B, C)},
                         {l: ref.run.label_states[l]["repairs"] for l in (A, B, C)})

    def test_one_worker_takes_up_the_turns_several_left(self):
        w = Workers([A, B, C], limit=1)
        w.pause_at.add((A, 1))
        w.sets[(B, 1)], w.waits[(A, 1)] = "b-began", "b-began"
        with self.assertRaises(BudgetPaused):
            w.repairs()
        w.restore()
        w.run.opts.workers = 1
        w.repairs()
        self.assertEqual(w.calls, [(B, 1), (A, 1, "taken up"), (C, 1)])
        self.assertNotIn("turns", w.prog[lr.PASS])


# ---------------------------------------------------------------------------------------------
# 4. End to end through the loop, two workers
# ---------------------------------------------------------------------------------------------

#: The stand-in monitor with one more rule: `-- WHEN_ALL <rule> <recording> <verdict> <mark>...` overrides a
#: verdict only while every `-- MARK <mark>` line is somewhere in the library, so two changes may each
#: keep a law's matches and lose one together.
MONITOR_MARKS = MONITOR.replace("print(json.dumps({{'kind': 'source', 'instants': 1}}))", """marks, when = set(), []
for d in ('TrafficSpec/Rules', 'TrafficSpec/Concepts'):
    for f in sorted((LIB / d).rglob('*.lean')):
        for line in f.read_text().splitlines():
            w = line.split()
            if w[:2] == ['--', 'MARK']:
                marks.add(w[2])
            if w[:2] == ['--', 'WHEN_ALL'] and w[2] == rule and w[3] == rid:
                when.append((w[4], w[5:]))
for verdict, need in when:
    if set(need) <= marks:
        spec[rule] = [[verdict, {{'x': 1}}, []]]
print(json.dumps({{'kind': 'source', 'instants': 1}}))""")


def added(rel: str, *lines: str):
    """An answer: a `lean.diff` adding `lines` to the library file `rel`, against the file as the candidate holds it."""
    def answer(lib: Path) -> dict[str, str]:
        old = (lib / rel).read_text()
        new = old + "".join(f"{x}\n" for x in lines)
        return {"lean.diff": "".join(difflib.unified_diff(old.splitlines(True), new.splitlines(True), rel, rel))}
    return answer


def independent() -> LoopWorld:
    """L-5's and L-6's nodes share nothing; each disagrees with one label."""
    w = LoopWorld({"L-5": "shall stop.", "L-6": "shall yield."})
    w.plans = {"L-5": [node("L_5", "shall stop.", "L-5")], "L-6": [node("L_6", "shall yield.", "L-6")]}
    return w


def sharing(*laws) -> LoopWorld:
    """Each of `laws` (L-5 first) has one node calling the concept `CONCEPT`."""
    w = LoopWorld({law: f"shall {law}." for law in laws})
    ids = [law.replace("-", "_") for law in laws]
    w.plans = {laws[0]: [concept(CONCEPT, users=ids), node(ids[0], f"shall {laws[0]}.", laws[0], derived=[CONCEPT])]}
    w.plans.update({law: [node(i, f"shall {law}.", law, derived=[CONCEPT])] for law, i in zip(laws[1:], ids[1:])})
    return w


RECS = [("r5a", "L-5", "compliant", False, v("L_5", "violated")), ("r5b", "L-5", "violation", False, v("L_5", "violated")),
        ("r6a", "L-6", "compliant", False, v("L_6", "compliant")), ("r6m", "L-6", "compliant", False, v("L_6", "violated")),
        ("r9a", "L-9", "compliant", False, v("L_9", "compliant"))]
FIX5, FIX6 = verdict_lines(RULE5, "L_5 r5a compliant"), verdict_lines(RULE6, "L_6 r6m compliant")


class TwoWorkers(LabelFixture):
    """`LabelFixture` with two workers: `after(law, answer)` is an answer given only once `law`'s repair
    has committed (its candidate opened on the production before it); `committed` the laws in the
    order their repairs committed; `gated` every gate run in a candidate, by record."""

    def __init__(self, world, recs, answers=None, monitor=MONITOR, **opt):
        super().__init__(world, [r for r in recs if r[1] in world.laws], answers, **opt)
        self.opt.setdefault("workers", 2)
        self.monitor, self.committed, self.gated = monitor, [], collections.Counter()

    def __enter__(self):
        super().__enter__()
        real_commit, real_gate, real_tools = lr._commit, gate.run_gate, label_check.build_tools

        def commit(run, ledger, txn, law, *a, **k):
            out = real_commit(run, ledger, txn, law, *a, **k)
            self.committed.append(law.id)
            return out

        def run_gate(n, reading, baseline, d, *a, **k):
            if "candidate" in Path(d).parts:
                self.gated[n.id] += 1
            return real_gate(n, reading, baseline, d, *a, **k)

        def build_tools(lib):
            monitor, explain = real_tools(lib)
            from scripts.tests.test_label_check import write_exe
            write_exe(monitor, self.monitor.replace("{lib!r}", repr(str(lib))))
            return monitor, explain
        self.stack.enter_context(mock.patch.object(lr, "_commit", commit))
        self.stack.enter_context(mock.patch.object(gate, "run_gate", run_gate))
        self.stack.enter_context(mock.patch.object(label_check, "build_tools", build_tools))
        return self

    def after(self, law: str, answer):
        def wait(lib):
            end = time.monotonic() + 20
            while not self.done(law) and not any(p.stray for p in lr._PARALLEL.values()) and time.monotonic() < end:
                if self.w.dead:                                  # the process died: no answer is written
                    raise LoopCrash("dead")
                time.sleep(0.05)
            return answer(lib)
        return wait

    def done(self, law: str) -> bool:
        """Whether `law`'s repair has committed, in this launch or an earlier one."""
        f = self.rd / "state.json"
        st = ((json.loads(f.read_text()).get("label_states") or {}).get(law) or {}) if f.exists() else {}
        return law in self.committed or any(a.get("result") == "committed" for a in st.get("attempts") or [])

    def candidates(self) -> dict[str, dict]:
        return {a.name: json.loads((a / "status.json").read_text()) for a in self.opened if (a / "status.json").exists()}

    def said(self) -> str:
        return CAND_ID.sub("<candidate>", self.to_user())


class EndToEnd(unittest.TestCase):

    def test_two_independent_repairs_both_commit_and_the_second_is_reverified_with_its_results_reused(self):
        answers = {("L-6", "repair-01", "session"): FIX6}
        with TwoWorkers(independent(), RECS, answers) as f:
            f.answers[("L-5", "repair-01", "session")] = f.after("L-6", FIX5)
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(f.committed, ["L-6", "L-5"])
            self.assertEqual({l: e["state"] for l, e in f.ledger().items()}, {"L-5": "accepted", "L-6": "accepted"})
            self.assertIn("-- VERDICT L_5 r5a compliant", f.library()[RULE5])                # production holds both changes
            self.assertIn("-- VERDICT L_6 r6m compliant", f.library()[RULE6])
            self.assertEqual(f.gated, {"L_5": 1, "L_6": 1})                                   # L-5's gate not run again
            said = f.said()
            self.assertIn("- `L-6`: commit 1 of the repairs running at once (candidate <candidate>; on the production it opened on)", said)
            self.assertIn("- `L-5`: commit 2 of the repairs running at once (candidate <candidate>; re-verified as candidate <candidate> "
                          "on production as the repair of `L-6` left it (gate verdicts reused 1 of 1, label checks reused 1 of 1))", said)
            reopened = [s for s in f.candidates().values() if str(s.get("reason", "")).startswith("re-opened as candidate")]
            self.assertEqual(len(reopened), 1)
            self.assertEqual({l: s["repairs"] for l, s in f.labels().items()}, {"L-5": 1, "L-6": 1})

    def test_a_change_the_other_repair_reads_is_checked_again_at_its_commit_and_the_stale_result_is_never_published(self):
        """L-5's repair changes C, which L-6's rule calls; L-6's own repair changes only its rule and was
        verified before L-5's commit: at its commit its gate and label check run again on the newer production."""
        answers = {("L-5", "repair-01", "session"): verdict_lines(CPATH, "L_5 r5a compliant")}
        with TwoWorkers(sharing("L-5", "L-6"), RECS, answers) as f:
            f.answers[("L-6", "repair-01", "session")] = f.after("L-5", FIX6)
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(f.committed, ["L-5", "L-6"])
            self.assertEqual(f.gated["L_6"], 3)                                              # L-5's closure, L-6's own, and again at its commit
            self.assertIn("re-verified as candidate <candidate> on production as the repair of `L-5` left it (gate verdicts reused 0 of 1, "
                          "label checks reused 0 of 1)", f.said())
            first = next(i for i, s in f.candidates().items() if str(s.get("reason", "")).startswith("re-opened as candidate"))
            st = f.labels()["L-6"]
            self.assertEqual(st["outcome"], "aligned")
            self.assertNotIn(first, st["check"])                                             # the check on the stale base is not the one kept

    def test_a_regression_only_the_two_changes_make_together_is_rolled_back(self):
        """L-5's repair (in C, which both rules call) marks `a`; L-6's (in its own rule) marks `b`; r6a is
        lost only with both. L-6 commits first; L-5's candidate, re-verified on it, loses r6a there."""
        answers = {("L-6", "repair-01", "session"): added(RULE6, "-- VERDICT L_6 r6m compliant", "-- MARK b"),
                   ("L-5", "repair-02", "session"): verdict_lines(CPATH, "L_5 r5a compliant")}
        with TwoWorkers(sharing("L-5", "L-6"), RECS, answers, monitor=MONITOR_MARKS) as f:
            f.answers[("L-5", "repair-01", "session")] = f.after("L-6", added(CPATH, "-- VERDICT L_5 r5a compliant", "-- MARK a",
                                                                                 "-- WHEN_ALL L_6 r6a violated a b"))
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(f.committed, ["L-6", "L-5"])
            failed = [c for c in f.checks() if c["check"] == "label_non_regression" and c["status"] == "fail"]
            self.assertEqual([(c["subject"], "match lost: r6a" in c["details"]) for c in failed], [("L-6", True)])
            self.assertIn("- `L-5`: its kept candidate <candidate> was re-verified as candidate <candidate> on production as the repair "
                          "of `L-6` left it", f.said())
            self.assertNotIn("MARK a", f.library()[CPATH])                                    # production holds the first alone, then the second try
            self.assertEqual({l: (s["outcome"], s["repairs"]) for l, s in f.labels().items()}, {"L-5": ("aligned", 2), "L-6": ("aligned", 1)})

    def test_two_rewrites_of_one_concept_are_never_merged(self):
        answers = {("L-5", "repair-01", "session"): verdict_lines(CPATH, "L_5 r5a compliant"),
                   ("L-6", "repair-02", "session"): verdict_lines(CPATH, "L_6 r6m compliant")}
        with TwoWorkers(sharing("L-5", "L-6"), RECS, answers) as f:
            f.answers[("L-6", "repair-01", "session")] = f.after("L-5", verdict_lines(CPATH, "L_6 r6m compliant", "first-answer"))
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(f.committed, ["L-5", "L-6"])
            self.assertEqual([k[1] for k in f.repair_calls if k[0] == "L-6"], ["repair-01", "repair-02"])
            self.assertNotIn("first-answer", f.library()[CPATH])
            self.assertIn("-- VERDICT L_5 r5a compliant", f.library()[CPATH])
            st = f.labels()["L-6"]
            self.assertEqual((st["repairs"], st["sessions"]), (1, 2))                         # the superseded session is not counted
            self.assertEqual([(a["result"], a["counted"]) for a in st["attempts"]], [("superseded", False), ("committed", True)])
            self.assertIn(f"- `L-6`: its kept candidate <candidate> is superseded on production as the repair of `L-5` left it: both rewrote record `{CONCEPT}`, "
                          f"file library/{CPATH}; not counted, its law is asked again in this pass", f.said())

    def test_a_shared_concept_change_is_compared_with_the_checks_committed_meanwhile(self):
        """C is read by L-5, L-6 and L-9. L-6's own repair commits while L-5's repair of C waits: C's
        candidate is re-opened, L-6 checked again against the check L-6's commit established; the gates of
        what L-6's commit did not reach are reused (the label checks of a changed concept's readers run
        again: the concept's record names the candidate its gate passed in)."""
        answers = {("L-6", "repair-01", "session"): FIX6}
        with TwoWorkers(sharing("L-5", "L-6", "L-9"), RECS, answers) as f:
            f.answers[("L-5", "repair-01", "session")] = f.after("L-6", verdict_lines(CPATH, "L_5 r5a compliant"))
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(f.committed, ["L-6", "L-5"])
            self.assertIn("gate verdicts reused 3 of 4, label checks reused 0 of 3", f.said())
            labels = f.labels()
            self.assertEqual({l: s["outcome"] for l, s in labels.items()}, {"L-5": "aligned", "L-6": "aligned", "L-9": "aligned"})
            self.assertEqual(labels["L-6"]["candidate"], labels["L-5"]["candidate"])          # L-6's check as L-5's commit made it again

    def test_a_stray_production_write_halts_every_repair_and_charges_none(self):
        def stray(lib):
            (paths.REPO / "stray.txt").write_text("written by a session")
            return FIX6(lib)
        answers = {("L-6", "repair-01", "session"): stray}
        with TwoWorkers(independent(), RECS, answers) as f:
            f.answers[("L-5", "repair-01", "session")] = f.after("L-6", FIX5)
            self.assertEqual(f.drive(1), ["awaiting_operator"])
            self.assertEqual(f.committed, [])
            self.assertEqual({l: s.get("repairs", 0) for l, s in f.labels().items()}, {"L-5": 0, "L-6": 0})
            self.assertTrue(all(s.get("active") for s in f.labels().values()))
            self.assertIn("stray.txt", f.to_user())
            [record] = (f.rd / "iter-001" / "code").glob("repairs__*/verdict.json")
            self.assertEqual(json.loads(record.read_text())["extras"]["stray"], ["stray.txt"])
            (paths.REPO / "stray.txt").unlink()
            f.answers[("L-6", "repair-01", "session")] = FIX6
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual({l: s["repairs"] for l, s in f.labels().items()}, {"L-5": 1, "L-6": 1})

    def test_a_budget_pause_lets_the_repair_in_flight_commit(self):
        paused = []

        def pause(lib):
            while "L-5" not in [k[0] for k in f.completed] and time.monotonic() < end:
                time.sleep(0.05)
            if not paused:
                paused.append(1)
                raise BudgetPaused("the Claude limit does not admit the session")
            return FIX6(lib)
        answers = {("L-5", "repair-01", "session"): FIX5, ("L-6", "repair-01", "session"): pause}
        end = time.monotonic() + 20
        with TwoWorkers(independent(), RECS, answers) as f:
            self.assertEqual(f.drive(1), ["paused_budget"])
            self.assertEqual(f.committed, ["L-5"])                                            # the repair in flight still committed
            st = f.labels()["L-6"]
            self.assertEqual((st.get("repairs", 0), st["active"]["dir"]), (0, "iter-001/label_repair/L-6/repair-01"))
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual([k for k in f.repair_calls if k[0] == "L-6"], [("L-6", "repair-01", "session")] * 2)
            self.assertEqual({l: s["repairs"] for l, s in f.labels().items()}, {"L-5": 1, "L-6": 1})


    def test_a_stop_at_any_step_of_two_repairs_at_once_resumes_to_the_uninterrupted_end(self):
        """L-5's repair changes C and commits first; L-6's, asked meanwhile, is re-verified at its commit.
        Stopped at every tick from the first repair session on and resumed: the run ends where the
        uninterrupted run ends (the library, the ledger, what every accepted record means, each law's
        outcome and counted repairs); no session runs to its end twice, and none is charged for the stop.
        A session the stop cut off before it answered, asked on what L-5's commit then changed, is set
        aside uncharged and asked again (its directory's next number), as one repair at a time does."""
        from harness.store.state import record_digest

        def scenario(world):
            f = TwoWorkers(world, RECS, {("L-5", "repair-01", "session"): verdict_lines(CPATH, "L_5 r5a compliant"),
                                         ("L-6", "repair-02", "session"): FIX6})
            f.answers[("L-6", "repair-01", "session")] = f.after("L-5", FIX6)
            return f

        def end(f) -> dict:
            snap = f.snap()
            return {"library": f.library(), "ledger": snap["ledger"],
                    "records": {i: record_digest({x: y for x, y in r.items() if x != "accepted_in"})      # it names a candidate id
                                for k in ("accepted_nodes", "accepted_concepts") for i, r in snap[k].items()},
                    "labels": {l: (s["state"], s["outcome"], s["repairs"]) for l, s in f.labels().items()},
                    "completed": collections.Counter(f.completed)}
        with scenario(sharing("L-5", "L-6")) as f:
            self.assertEqual(f.drive(1), ["complete"])
            ref, log = end(f), list(f.w.log)
        self.assertEqual(ref["labels"], {"L-5": ("accepted", "aligned", 1), "L-6": ("accepted", "aligned", 1)})
        start = next(i for i, e in enumerate(log) if e[:2] == ("call", "label_repair"))
        points = range(start + 1, len(log) + 1)
        self.assertGreater(len(points), 10)
        for k in points:
            w = sharing("L-5", "L-6")
            w.crash_at = k
            with scenario(w) as f:
                statuses = f.drive(4)
                where = f"a stop at tick {k}/{len(log)} {log[k - 1]}"
                self.assertEqual((statuses[0], statuses[-1]), ("crash", "complete"), where)
                got = end(f)
            for key in ("library", "ledger", "records", "labels"):
                self.assertEqual(got[key], ref[key], f"{key} differs after {where}")
            self.assertEqual(set(got["completed"].values()), {1}, f"a session completed twice after {where}: {got['completed']}")

if __name__ == "__main__":
    unittest.main()
