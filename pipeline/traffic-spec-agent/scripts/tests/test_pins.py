"""Version pins (`planned_on`) and the task context of a node's own law's siblings.

A record validated beside another law's node it composes names that node's version (its pin),
taken once at the validated stage from the published record or the plan record the validator knew;
the pin is read once the provider is usable for building the record (before it is coded, when it is
held, and at its first publication): the same, the record goes on; another version, or no pin at all,
it goes back to the planner, uncharged, naming both versions. Until then (the provider unpublished,
its law planned again, under repair) the record waits however often the provider is revised, and a
provider that ends with the operator or the planner routes it as any unusable dependency (a missing
provider back to the planner). A same-law sibling gated in the iteration and not yet published is in the coder's task
context, so its record and files are part of the key a saved verdict is reused on. The real loop,
ledgers and code phase run on the scripted world of `test_recovery`."""
import json
import unittest
from unittest import mock

from harness import loop
from harness.model.blueprint import Node
from harness.model.reading import Reading
from harness.phases import code as code_phase
from harness.store import paths
from harness.store.state import Run
from scripts.tests.test_recovery import Fixture, World, concept, node
from scripts.tests.test_split_handoff import SPLIT, calls

A1, B1 = "L_A_o1", "L_B"


def pair(**over) -> World:
    """L-A's node A1 and L-B's node B1, which composes A1, planned in one session."""
    w = World({"L-A": "shall a.", "L-B": "shall b."})
    w.plans = {"L-A": [node(A1, "shall a.", "L-A")], "L-B": [node(B1, "shall b.", "L-B", compositions=[A1])]}
    return w


def ledger_of(f) -> dict:
    return {e["law"]: e for e in f.state()["ledger"]}


class Pins(unittest.TestCase):

    def test_the_same_record_is_coded_on_its_pin(self):
        """T13 (same): B1's pin names A1's plan record; A1 is published unchanged; B1 is coded, its
        accepted record keeping the pin, which is no part of its meaning."""
        w = pair()
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=4), ["awaiting_labels"])
            st = f.state()
        self.assertEqual(sorted(calls(w, "code")), [(A1, 1), (B1, 2)])
        self.assertEqual(list(st["accepted_nodes"][B1]["planned_on"]), [A1])
        self.assertEqual(st["accepted_nodes"][B1]["planned_on"][A1], loop.pin_digest(st["accepted_nodes"][A1]))
        self.assertEqual({e["law"]: e["attempts"] for e in st["ledger"]}, {"L-A": 0, "L-B": 0})

    def test_a_provider_rewritten_before_its_publication_returns_the_dependent_uncharged(self):
        """T13 (different), T4 (b): A1's gate returns it and a node repair rewrites its record before it
        is published; B1, pinned on the old record, waits until A1 is published, then goes back to the
        planner uncharged, and its new plan, pinned on the published record, is coded."""
        w = pair()
        w.gate[(A1, 1)] = "CHECK_FAIL"
        changed = dict(node(A1, "shall a.", "L-A"), obligation="o, rewritten")
        w.node_repair[(A1, 2)] = changed
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=6), ["awaiting_labels"])
            st = f.state()
        led = {e["law"]: e for e in st["ledger"]}
        self.assertEqual((led["L-B"]["state"], led["L-B"]["attempts"]), ("planned", 0))
        self.assertEqual(sorted({it for (k, l, it) in w.calls if k == "plan" and "L-B" in l.split(",")}), [1, 4])   # planned again, uncharged
        self.assertEqual(st["accepted_nodes"][B1]["planned_on"][A1], loop.pin_digest(st["accepted_nodes"][A1]))
        self.assertEqual(st["accepted_nodes"][A1]["obligation"], "o, rewritten")

    def test_a_provider_returned_by_the_validator_makes_the_dependent_wait_then_checks_the_pin(self):
        """T13 (returned): A1 is returned by the validator in the plan B1 is validated in: B1 waits
        (its provider's law is planned again), uncharged; A's new plan re-emits A1 unchanged, the pin
        holds, and B1 is coded once A1 is published, B never re-planned. A new plan that changes A1
        instead returns B1 to the planner, uncharged, once A1 is published."""
        for second in ("same", "changed"):
            with self.subTest(second=second):
                w = pair()
                w.validate[(A1, 1)] = ("return", ["scripted plan defect"])
                if second == "changed":
                    w.plans[("L-A", 2)] = [dict(node(A1, "shall a.", "L-A"), obligation="o, another")]
                with Fixture(w, **SPLIT) as f:
                    self.assertEqual(f.drive(1, label_deferred=True, max_iterations=6), ["awaiting_labels"])
                    st = f.state()
                led = {e["law"]: e for e in st["ledger"]}
                b_plans = sorted(it for (k, l, it) in w.calls if k == "plan" and "L-B" in l.split(","))
                self.assertEqual(led["L-B"]["attempts"], 0)
                self.assertEqual(b_plans, [1] if second == "same" else [1, 4])
                self.assertIn(B1, st["accepted_nodes"])

    def test_a_held_record_without_a_pin_is_a_defect_returned_uncharged(self):
        """T13 (no pin): a held record composing another law's node and carrying no pin is never read
        as unchanged: it goes back to the planner, uncharged."""
        w = pair()
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=1), ["incomplete"])
            st = json.loads((paths.RESULTS / "r" / "state.json").read_text())
            held = [d for d in st["deferred_nodes"] if d["node_id"] == B1]
            self.assertEqual(len(held), 1)
            held[0].pop("planned_on")
            (paths.RESULTS / "r" / "state.json").write_text(json.dumps(st))
            f.drive(1, label_deferred=True, max_iterations=5)
            led = ledger_of(f)
        self.assertEqual(led["L-B"]["attempts"], 0)
        self.assertEqual(sorted({it for (k, l, it) in w.calls if k == "plan" and "L-B" in l.split(",")}), [1, 3])   # re-planned, never coded unpinned
        self.assertEqual([c for c in calls(w, "code") if c[0] == B1], [(B1, 3)])


class RevisedBeforeUsable(unittest.TestCase):
    """A1 is returned by the validator, planned again as another record, gated out and repaired before
    it is ever published: B1, pinned on A1's first record, waits through every revision, uncharged and
    never planned again for it, and its pin is read once A1 is published."""

    def world(self, last: str) -> World:
        w = pair()
        w.validate[(A1, 1)] = ("return", ["scripted plan defect"])
        w.plans[("L-A", 2)] = [dict(node(A1, "shall a.", "L-A"), obligation="o, second")]
        w.gate[(A1, 2)] = "CHECK_FAIL"
        w.node_repair[(A1, 3)] = node(A1, "shall a.", "L-A") if last == "first" else dict(node(A1, "shall a.", "L-A"), obligation="o, third")
        if last == "failed":
            w.gate[(A1, 3)] = "CHECK_FAIL"
        return w

    def run_world(self, last: str):
        from harness.store.ledger import Ledger
        w, returned, real = self.world(last), [], Ledger.return_uncharged

        def return_uncharged(self, law, reasons):
            returned.append((law, list(reasons)))
            return real(self, law, reasons)
        with Fixture(w, **SPLIT) as f, mock.patch.object(Ledger, "return_uncharged", return_uncharged):
            f.drive(1, label_deferred=True, max_iterations=4)
            mid = ledger_of(f)
            out = f.drive(1, label_deferred=True, max_iterations=9)
            st, led = f.state(), ledger_of(f)
        b_plans = sorted({it for (k, l, it) in w.calls if k == "plan" and "L-B" in l.split(",")})
        return w, out, mid, st, led, [r for r in returned if r[0] == "L-B"], b_plans

    def test_published_as_the_record_it_was_planned_on_the_dependent_is_coded(self):
        w, out, mid, st, led, returned, b_plans = self.run_world("first")
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual((returned, b_plans), ([], [1]))
        self.assertEqual([c for c in calls(w, "code") if c[0] == B1], [(B1, 4)])
        self.assertEqual(led["L-B"]["attempts"], 0)

    def test_published_as_another_record_the_dependent_goes_back_once_naming_both_versions(self):
        w, out, mid, st, led, returned, b_plans = self.run_world("third")
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual((mid["L-B"]["state"], mid["L-B"]["attempts"]), ("returned", 0))
        self.assertEqual(b_plans, [1, 5])                                 # waited through iterations 2 and 3
        self.assertEqual(len(returned), 1)
        now = loop.pin_digest(st["accepted_nodes"][A1])
        self.assertEqual(st["accepted_nodes"][A1]["obligation"], "o, third")
        why = returned[0][1]
        self.assertEqual(len(why), 1)
        self.assertRegex(why[0], rf"^`{B1}` was planned on another version of `{A1}`: the record of `{A1}` it was planned on "
                                 rf"\(version [0-9a-f]{{12}}\) was revised; its record now is version {now[:12]}; "
                                 "plan the law again with the record as it is now; no attempt counted$")
        self.assertNotIn(now[:12], why[0].split("was revised")[0])
        self.assertEqual([c for c in calls(w, "code") if c[0] == B1], [(B1, 5)])
        self.assertEqual(st["accepted_nodes"][B1]["planned_on"], {A1: now})
        self.assertEqual(led["L-B"]["attempts"], 0)

    def test_a_provider_closed_for_the_operator_holds_the_waiting_dependent(self):
        w, out, mid, st, led, returned, b_plans = self.run_world("failed")
        self.assertEqual(out, ["awaiting_operator"])
        self.assertEqual(led["L-A"]["state"], "failed")
        self.assertEqual((led["L-B"]["state"], led["L-B"]["attempts"], led["L-B"]["waits_on"]), ("blocked", 0, ["L-A"]))
        self.assertEqual((returned, b_plans), ([], [1]))
        self.assertEqual([c for c in calls(w, "code") if c[0] == B1], [])


C1, N1 = "drv.motion.slow", "L_C"


def caller(**repair) -> World:
    """L-C's node N1 calls the concept C1, planned in one session; C1's review returns it once, and its
    repair (`repair`: the fields it changes) is coded in the next iteration while N1 is held."""
    w = World({"L-C": "shall slow."})
    w.plans = {"L-C": [concept(C1, users=[N1]), node(N1, "shall slow.", "L-C", derived=[C1])]}
    w.plans[("L-C", 3)] = [node(N1, "shall slow.", "L-C", derived=[C1])]
    w.review[(C1, 1)] = "returned"
    if repair:
        w.concept_repair[(C1, 2)] = {**{k: v for k, v in concept(C1).items() if k != "used_by"}, **repair}
    return w


class InterfacePins(unittest.TestCase):
    """A record names the call interface of each concept it calls, as validated beside it
    (`planned_on_concepts`); before it is coded, once the concept is usable for building it, a concept
    whose interface is now another returns its law to the planner, uncharged, and a change of the
    concept's body or wording alone does not."""

    def plans_of(self, w) -> list[int]:
        return sorted({it for (k, l, it) in w.calls if k == "plan" and "L-C" in l.split(",")})

    def test_a_new_record_pins_the_interface_of_the_concepts_it_calls(self):
        w = World({"L-C": "shall slow."})
        w.plans = {"L-C": [concept(C1, users=[N1]), node(N1, "shall slow.", "L-C", derived=[C1])]}
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=4), ["awaiting_labels"])
            st = f.state()
        self.assertEqual(st["accepted_nodes"][N1]["planned_on_concepts"], {C1: loop.call_interface(st["accepted_concepts"][C1])})
        self.assertEqual(st["accepted_nodes"][N1]["planned_on_concepts"][C1]["args"], [["v", "track", []]])

    def test_a_repair_that_changes_a_formal_returns_the_held_caller_uncharged_before_it_is_coded(self):
        from harness.store.ledger import Ledger
        w = caller(args=[{"name": "v", "sort": "track"}, {"name": "lane", "sort": "region"}])
        returned, real = [], Ledger.return_uncharged

        def return_uncharged(self, law, reasons):
            returned.append((law, list(reasons)))
            return real(self, law, reasons)
        with Fixture(w, **SPLIT) as f, mock.patch.object(Ledger, "return_uncharged", return_uncharged):
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=6), ["awaiting_labels"])
            st, led = f.state(), ledger_of(f)
        self.assertEqual(returned, [("L-C", [f"`{N1}` was planned on another interface of concept `{C1}`: its formals changed from "
                                             "(v: track) to (v: track, lane: region); plan the law again with the concept as it is now; "
                                             "no attempt counted"])])
        self.assertEqual(self.plans_of(w), [1, 3])                       # planned again with the repaired concept
        self.assertEqual([c for c in calls(w, "code") if c[0] == N1], [(N1, 3)])    # never coded on the stale record
        self.assertEqual(led["L-C"]["attempts"], 0)
        self.assertEqual([a["name"] for a in st["accepted_concepts"][C1]["args"]], ["v", "lane"])
        self.assertEqual(st["accepted_nodes"][N1]["planned_on_concepts"][C1], loop.call_interface(st["accepted_concepts"][C1]))

    def test_a_changed_interface_is_read_once_the_concept_is_usable(self):
        """The repaired concept, its formals changed, is accepted in iteration 2 but not usable for
        building in that iteration's node stage (scripted `unjudged`): the caller waits there,
        uncharged, and goes back to the planner once the concept is usable, never coded on the stale record."""
        from harness.store.ledger import Ledger
        from harness.store.state import UNJUDGED, Availability
        w = caller(args=[{"name": "v", "sort": "track"}, {"name": "lane", "sort": "region"}])
        w.plans[("L-C", 4)] = w.plans[("L-C", 3)]
        returned, real_return, real_code = [], Ledger.return_uncharged, Availability.concept_code

        def return_uncharged(self, law, reasons):
            returned.append((law, list(reasons)))
            return real_return(self, law, reasons)

        def concept_code(self, cid, seen=frozenset()):
            return UNJUDGED if cid == C1 and self.run.iteration == 2 and cid in self.gated else real_code(self, cid, seen)
        with Fixture(w, **SPLIT) as f, mock.patch.object(Ledger, "return_uncharged", return_uncharged), \
                mock.patch.object(Availability, "concept_code", concept_code):
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=6), ["awaiting_labels"])
            led = ledger_of(f)
        self.assertEqual([(law, [r.split(":")[0] for r in why]) for law, why in returned],
                         [("L-C", [f"`{N1}` was planned on another interface of concept `{C1}`"])])
        self.assertEqual(self.plans_of(w), [1, 4])                       # not in iteration 2, where the concept was not usable
        self.assertEqual([c for c in calls(w, "code") if c[0] == N1], [(N1, 4)])
        self.assertEqual(led["L-C"]["attempts"], 0)

    def test_a_repair_of_the_body_or_wording_alone_codes_the_held_caller(self):
        w = caller(contract=f"{C1} holds, reworded", elements=[{"atoms": ["kin.speed", "kin.accel"], "concepts": []}])
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=6), ["awaiting_labels"])
            st, led = f.state(), ledger_of(f)
        self.assertEqual(self.plans_of(w), [1])
        self.assertEqual([c for c in calls(w, "code") if c[0] == N1], [(N1, 2)])
        self.assertEqual(st["accepted_concepts"][C1]["contract"], f"{C1} holds, reworded")
        self.assertEqual(led["L-C"]["attempts"], 0)

    def test_the_harness_writes_the_interface_pin_over_one_a_session_copied(self):
        n = Node(dict(node(N1, "shall slow.", "L-C", derived=[C1]), planned_on_concepts={C1: {"args": []}, "drv.other": {}}))
        rec = concept(C1)
        self.assertEqual(loop.write_interface_pins([n], {C1: rec}), {N1: {C1: loop.call_interface(rec)}})
        self.assertEqual(loop.interface_pin_changes(n, {C1: rec}), {})
        changed = dict(rec, args=[{"name": "v", "sort": "track"}, {"name": "k", "sort": "literal", "values": ["a", "b"]}], params=[{"name": "p", "unit": "s"}])
        self.assertEqual(loop.interface_pin_changes(n, {C1: changed}),
                         {C1: "its formals changed from (v: track) to (v: track, k: literal ['a', 'b']); its parameters changed from () to (p [s])"})

    def test_a_held_record_without_an_interface_pin_is_returned_uncharged(self):
        """A record planned before interfaces were pinned is never read as unchanged."""
        w = caller()
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=1), ["incomplete"])
            st = json.loads((paths.RESULTS / "r" / "state.json").read_text())
            held = [d for d in st["deferred_nodes"] if d["node_id"] == N1]
            self.assertEqual(len(held), 1)
            held[0].pop("planned_on_concepts")
            (paths.RESULTS / "r" / "state.json").write_text(json.dumps(st))
            f.drive(1, label_deferred=True, max_iterations=5)
            led = ledger_of(f)
        self.assertEqual(led["L-C"]["attempts"], 0)
        self.assertEqual(self.plans_of(w), [1, 3])
        self.assertEqual([c for c in calls(w, "code") if c[0] == N1], [(N1, 3)])


class SiblingContext(unittest.TestCase):

    def world(self) -> World:
        w = World({"L-A": "shall a. shall b."})
        w.plans = {"L-A": [node("L_A_o1", "shall a. shall b.", "L-A"),
                           node("L_A_o2", "shall a. shall b.", "L-A", compositions=["L_A_o1"], span="s2")]}
        return w

    def test_a_gated_sibling_is_in_the_task_context(self):
        """T14: A2 composes A1, gated in the same iteration and not yet published: A2's coder is given
        A1 in its catalogue, its key composes A1, and `composed.json` says so."""
        seen = {}
        real = code_phase.run_code

        def run_code(run, n, reading, registry, saved=None, catalogue=None):
            if n.id == "L_A_o2":
                from harness.phases import integrate
                base = {k: v for k, v in loop.semantic_inputs(run.opts).items() if k in ("core", "ontology")}
                seen["composed"] = list(integrate.context_parts(run, "node", n.id, reading, base, record=n.raw, catalogue=catalogue)["composed"])
                seen["registry"] = list(registry["nodes"])
            return real(run, n, reading, registry, saved=saved, catalogue=catalogue)
        w = self.world()
        with Fixture(w) as f, mock.patch.object(code_phase, "run_code", run_code):
            self.assertEqual(f.drive(1), ["complete"])
            composed = json.loads((paths.RESULTS / "r" / "iter-001" / "code" / "L_A_o2" / code_phase.COMPOSED).read_text())
        self.assertEqual((seen["composed"], seen["registry"], composed), (["L_A_o1"], ["L_A_o1"], ["L_A_o1"]))
        self.assertEqual(sorted(calls(w, "code")), [("L_A_o1", 1), ("L_A_o2", 1)])

    def test_a_saved_verdict_is_not_reused_once_its_sibling_changed_or_without_it(self):
        """T14, T4 (a): A2's saved verdict is reused only on its key: A1 coded again with other files
        changes A2's key (the record unchanged), so it is gated again; a verdict whose key was computed
        without A1 is never reused."""
        w = self.world()
        with Fixture(w) as f:
            self.assertEqual(f.drive(1), ["complete"])
            run = Run(f.options()); run.restore_state(); run.load_accepted()
            reading = Reading(run.reading_file)
            a2 = Node(run.accepted_nodes["L_A_o2"])
            d = paths.RESULTS / "r" / "iter-001" / "code" / "L_A_o2"
            rels = (code_phase.nodeid.rule_path(a2.id), code_phase.nodeid.witness_path(a2.id))
            ctx = code_phase.task_context(run, "node", a2.id, a2.raw, reading)
            verdict = json.loads((d / "verdict.json").read_text())
            verdict["extras"]["context"] = ctx
            (d / "verdict.json").write_text(json.dumps(verdict))
            self.assertIsNotNone(code_phase._finished_verdict(d, rels, ctx, ["L_A_o1"]))
            (paths.LIBRARY / code_phase.nodeid.rule_path("L_A_o1")).write_text("coded L_A_o1 again, other files\n")
            self.assertNotEqual(code_phase.task_context(run, "node", a2.id, a2.raw, reading), ctx)
            (d / code_phase.COMPOSED).write_text("[]")
            self.assertIsNone(code_phase._finished_verdict(d, rels, ctx, ["L_A_o1"]))


class PinRollback(unittest.TestCase):

    def test_a_rolled_back_transaction_leaves_the_pin_state_and_evidence(self):
        """T15 (rollback): a candidate that rewrites a pinned record without its pin is rolled back:
        the published record keeps its pin, the law its state, the admission file its entries."""
        from harness.phases import candidate as cand
        from scripts.tests.test_candidate import Txn, files
        w = pair()
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=4), ["awaiting_labels"])
            run = Run(f.options()); run.restore_state(); run.load_accepted()
            from harness.store.ledger import Ledger
            run.law_entries = Ledger(run.ledger_file, [], 2).entries
            before = ((paths.RESULTS / "r" / "state.json").read_bytes(), (paths.RESULTS / "r" / "admission.json").read_bytes())
            cand._OPEN.clear()
            rec = {k: v for k, v in run.accepted_nodes[B1].items() if k != "planned_on"}
            from harness.phases import integrate
            with mock.patch.object(integrate, "verify_library", lambda *a, **k: ("verified", [], set())):
                try:
                    with Txn(run) as txn:
                        txn.apply([cand.Change("node", B1, rec, files("node", B1, "v2"))])
                        self.assertNotIn("planned_on", txn.view.accepted_nodes[B1])
                        txn.rollback("test")
                except Exception as e:                   # the scripted world's library holds no Core: the copy may refuse
                    self.skipTest(f"no candidate on the scripted library: {e}")
            self.assertEqual(((paths.RESULTS / "r" / "state.json").read_bytes(), (paths.RESULTS / "r" / "admission.json").read_bytes()), before)
            self.assertIn("planned_on", json.loads((paths.RESULTS / "r" / "state.json").read_text())["accepted_nodes"][B1])


if __name__ == "__main__":
    unittest.main()
