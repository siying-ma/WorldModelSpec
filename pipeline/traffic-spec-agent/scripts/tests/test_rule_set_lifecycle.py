"""The run lifecycle of rules that read rule sets, of case requests and of permissions.

- A law that reads a rule-set operator is checked against one library; when a member is added,
  changed or fenced its check is marked invalid at once and an accepted law loses its acceptance
  until the check runs again (no stale acceptance).
- A composition naming a case its target does not declare returns the target to its planner at most
  twice per (caller, target, case) and target version, and then files a gap on the caller: no loop.
  The request is its own budget: neither the target's return nor that of a caller whose only
  defects are case requests counts a plan attempt; a target that waits for the operator through
  its own or the caller's compositions is held on the root's tokens, counting no return, and such a
  caller is held with it.
- A law whose every node is a permission is accepted as generated, not label-aligned, never as an
  ordinary label acceptance.

The loop functions run on a real ledger with a minimal run object; nothing is gated or planned."""
import json
import tempfile
import unittest
from contextlib import ExitStack
from pathlib import Path
from types import SimpleNamespace as NS
from unittest import mock

from harness import loop
from harness.checks import validate_a
from harness.phases import case_requests
from harness.store.ledger import Ledger


def make_run(t: str, nodes: dict, label_repair: bool = True):
    return NS(dir=Path(t), label_states={}, fenced={}, iteration=3, opts=NS(label_repair=label_repair),
              all_nodes=lambda: nodes, usable_nodes=lambda law: nodes)


def ledger_with(t: str, plans: dict, states: dict, attempts: int = 3) -> Ledger:
    led = Ledger(Path(t) / "ledger.jsonl", sorted(plans), attempts)
    led.attempt = 3
    for law, nodes in plans.items():
        e = led.entries[law]
        e.state, e.nodes = states.get(law, "accepted"), list(nodes)
    return led


class SetReaders(unittest.TestCase):

    def setUp(self):
        self.t = tempfile.TemporaryDirectory()
        self.nodes = {"R": {"node_id": "R", "law_refs": ["L-R"], "rule_sets": [{"op": "required_by", "conduct": "halt"}]},
                      "M": {"node_id": "M", "law_refs": ["L-M"], "cases": [{"name": "c", "kind": "requires", "conduct": "halt"}]}}
        self.run = make_run(self.t.name, self.nodes)
        self.led = ledger_with(self.t.name, {"L-R": ["R"], "L-M": ["M"]}, {})

    def tearDown(self):
        self.t.cleanup()

    def test_an_unchanged_library_keeps_the_check(self):
        loop.record_set_digest(self.run, self.led, "L-R")
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, []), [])
        self.assertEqual(self.led.entries["L-R"].state, "accepted")

    def test_a_changed_member_invalidates_the_check_and_the_acceptance(self):
        loop.record_set_digest(self.run, self.led, "L-R")
        self.nodes["M"] = {**self.nodes["M"], "cases": [{"name": "c2", "kind": "requires", "conduct": "halt"}]}
        out = []
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, out), ["L-R"])
        self.assertEqual(self.led.entries["L-R"].state, "planned")                         # no stale acceptance
        st = self.run.label_states["L-R"]
        self.assertIn("a rule its rule-set operator reads changed", st["check_invalid"])
        self.assertEqual(st["state"], "waiting")
        self.assertNotIn("set_digest", st)
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, []), [])          # marked once
        self.assertEqual(self.led.entries["L-M"].state, "accepted")                        # the member's own law is untouched

    def test_an_added_or_fenced_member_invalidates_too(self):
        loop.record_set_digest(self.run, self.led, "L-R")
        self.nodes["N"] = {"node_id": "N", "law_refs": ["L-N"]}
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, []), ["L-R"])
        loop.record_set_digest(self.run, self.led, "L-R")
        self.led.entries["L-R"].state = "accepted"
        self.run.fenced["M"] = {"reason": "re-planned"}
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, []), ["L-R"])

    def test_an_open_law_planned_to_join_the_set_invalidates_too(self):
        plan = Path(self.t.name) / "iter-001" / "plan"
        plan.mkdir(parents=True)
        write = lambda cases: (plan / "blueprint.jsonl").write_text(
            json.dumps({"node_id": "O", "law_refs": ["L-O"], "binders": [], "cases": cases}) + "\n", encoding="utf-8")
        write([{"name": "c", "kind": "requires", "conduct": "yield"}])
        led = ledger_with(self.t.name, {"L-R": ["R"], "L-M": ["M"], "L-O": ["O"]}, {"L-O": "planned"})
        loop.record_set_digest(self.run, led, "L-R")
        self.assertEqual(loop.invalidate_set_readers(self.run, led, []), [])
        write([{"name": "c", "kind": "requires", "conduct": "halt"}])                      # now it could join `requiredBy halt`
        self.assertEqual(loop.invalidate_set_readers(self.run, led, []), ["L-R"])

    def test_a_law_reading_no_set_is_never_invalidated(self):
        self.run.label_states["L-M"] = {"set_digest": "x"}
        self.assertEqual(loop.invalidate_set_readers(self.run, self.led, []), [])

    def test_an_invalid_check_awaiting_repair_is_checked_again(self):
        self.run.label_states["L-R"] = {"state": "awaiting_label_repair", "nodes": ["R"], "check_invalid": "member changed"}
        self.led.entries["L-R"].state = "planned"
        with mock.patch.object(loop, "label_scope", lambda run: None), mock.patch.object(loop, "in_scope", lambda s, l: True), \
                mock.patch.object(loop, "stale_labels", lambda *a: set()), mock.patch.object(loop, "own_generated", lambda *a: True), \
                mock.patch.object(loop, "reached_laws", lambda *a: set()), mock.patch.object(loop, "Availability", lambda *a, **k: None):
            self.assertIn("L-R", loop.label_ready(self.run, self.led))
            self.run.label_states["L-R"].pop("check_invalid")
            self.assertNotIn("L-R", loop.label_ready(self.run, self.led))


class CaseRequests(unittest.TestCase):

    def test_two_returns_per_version_then_a_gap(self):
        st = {}
        self.assertEqual(case_requests.decide(st, "C", "T", "c", "v1"), ("return", 1))
        self.assertEqual(case_requests.decide(st, "C", "T", "c", "v1"), ("return", 2))
        self.assertEqual(case_requests.decide(st, "C", "T", "c", "v1"), ("gap", 2))
        self.assertEqual(case_requests.decide(st, "C", "T", "c", "v1"), ("gap", 2))          # never a third return
        self.assertEqual(case_requests.decide(st, "C", "T", "c", "v2"), ("return", 1))     # a new version is counted again
        self.assertEqual(case_requests.decide(st, "D", "T", "c", "v2"), ("return", 1))     # per caller

    def _route(self, t: str, nodes: dict, led: Ledger, state_before: dict | None = None, verdicts: dict | None = None,
               gap_routes: dict | None = None, laws: dict | None = None):
        """Both steps of the validated stage: `route_missing_cases` before the batch is settled,
        `route_case_targets` once the iteration's gap routes are known."""
        run = make_run(t, nodes)
        if state_before is not None:
            case_requests.save(Path(t) / "case_requests.json", state_before)
        gaps = NS(added=[])
        gaps.add = lambda proposal, run_id, it: (gaps.added.append(proposal), "G1")[1]
        gaps.decision = lambda gid: None
        reason = validate_a.missing_case("C_1", "T_1", "crossing")
        verdicts = verdicts or {"L-C": [NS(kind="return", reasons=[reason], node=NS(id="C_1", law="L-C", dependencies=lambda: [{"rule": "T_1"}]))]}
        law_of = {"T_1": "L-T", "C_1": "L-C", **(laws or {})}
        notes, to_user, filed = [], [], []
        blocked, pending = loop.route_missing_cases(run, led, gaps, verdicts, law_of.__getitem__, "r", notes, to_user, filed)
        loop.route_case_targets(run, led, pending, verdicts, law_of.__getitem__, {}, gap_routes or {}, notes, to_user, "r")
        return blocked, gaps, run

    def _requests(self, t: str) -> dict:
        return json.loads((Path(t) / "case_requests.json").read_text())

    def test_the_target_is_returned_then_a_traceable_gap_on_the_caller(self):
        with tempfile.TemporaryDirectory() as t:
            nodes = {"T_1": {"node_id": "T_1", "law_refs": ["L-T"]}}
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"]}, {"L-T": "accepted", "L-C": "planned"})
            blocked, gaps, run = self._route(t, nodes, led)
            self.assertEqual(blocked, set())
            self.assertEqual(led.entries["L-T"].state, "returned")                      # revoked, then returned to its planner
            self.assertEqual(led.entries["L-T"].attempts, 0)                             # the request is its own budget
            led.entries["L-T"].state = "planned"
            blocked, gaps, run = self._route(t, nodes, led)
            self.assertEqual(blocked, set())
            led.entries["L-T"].state = "planned"
            blocked, gaps, run = self._route(t, nodes, led)                              # the third request of the same version
            self.assertEqual(led.entries["L-T"].attempts, 0)
            self.assertEqual(blocked, {"L-C"})
            self.assertEqual(led.entries["L-C"].state, "blocked")
            self.assertEqual(led.entries["L-C"].gaps, ["G1"])
            p = gaps.added[0]
            self.assertEqual((p["kind"], p["node_id"], p["law_refs"]), ("case", "C_1", ["L-C"]))
            self.assertIn("`C_1` reads case `crossing` of `T_1`", p["proposal"])
            self.assertIn("after 2 returns", p["proposal"])
            st = json.loads((Path(t) / "case_requests.json").read_text())
            self.assertEqual(st["C_1|T_1|crossing"]["returns"], 2)

    def test_a_changed_target_is_asked_again(self):
        with tempfile.TemporaryDirectory() as t:
            nodes = {"T_1": {"node_id": "T_1", "law_refs": ["L-T"], "segmentation": [{"id": "o", "text": "a"}]}}
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"]}, {"L-T": "planned", "L-C": "planned"})
            old = case_requests.target_version({"T_1": {"node_id": "T_1"}}, "T_1")
            blocked, _g, _r = self._route(t, nodes, led, {"C_1|T_1|crossing": {"version": old, "returns": 2, "gap": True}})
            self.assertEqual(blocked, set())                                             # the version changed: counted again
            self.assertEqual(led.entries["L-T"].state, "returned")


    def test_a_target_with_one_attempt_left_is_returned_not_failed(self):
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"]}, {"L-T": "planned", "L-C": "planned"}, attempts=2)
            led.entries["L-T"].attempts = 1                                              # its first plan was charged
            self._route(t, {}, led)
            e = led.entries["L-T"]
            self.assertEqual((e.state, e.attempts), ("returned", 1))                     # not failed: no attempt counted
            self.assertIn("`C_1` reads case `crossing` of `T_1`", e.reasons[0])
            self.assertIn("request 1 of 2", e.reasons[0])
            self.assertEqual(self._requests(t)["C_1|T_1|crossing"]["returns"], 1)

    def test_a_target_composing_a_gap_law_is_held_on_the_gap_uncharged(self):
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"], "L-G": ["G_1"]},
                              {"L-T": "planned", "L-C": "planned", "L-G": "planned"}, attempts=2)
            led.entries["L-T"].attempts = 1
            reason = validate_a.missing_case("C_1", "T_1", "crossing")
            verdicts = {"L-C": [NS(kind="return", reasons=[reason], node=NS(id="C_1", law="L-C", dependencies=lambda: [{"rule": "T_1"}]))],
                        "L-T": [NS(kind="accept", reasons=[], node=NS(id="T_1", law="L-T", dependencies=lambda: [{"rule": "G_1"}]))],
                        "L-G": [NS(kind="accept", reasons=[], node=NS(id="G_1", law="L-G", dependencies=lambda: []))]}
            routes = {"L-G": {"nodes": ["G_1"], "gaps": ["G9"], "routed": [], "waits": {"G_1": ["G9"]}}}
            blocked, _g, _r = self._route(t, {}, led, verdicts=verdicts, gap_routes=routes, laws={"G_1": "L-G"})
            self.assertEqual(blocked, set())
            e = led.entries["L-T"]
            self.assertEqual((e.state, e.attempts, e.gaps, e.waits_on), ("blocked", 1, ["G9"], ["L-G"]))
            self.assertEqual(e.own_gaps, [])                                             # inherited: the gap law is the root
            self.assertTrue(any("`C_1` reads case `crossing` of `T_1`" in r for r in e.reasons))
            self.assertNotIn("C_1|T_1|crossing", self._requests(t))                      # held: no return counted
            self.assertEqual(led.entries["L-C"].state, "planned")                        # the caller is settled by its own route

    def test_two_held_targets_of_one_caller_each_wait_on_the_root_only(self):
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-U": ["U_1"], "L-C": ["C_1"], "L-G": ["G_1"]},
                              {"L-T": "planned", "L-U": "planned", "L-C": "planned", "L-G": "planned"})
            reasons = [validate_a.missing_case("C_1", "T_1", "crossing"), validate_a.missing_case("C_1", "U_1", "crossing")]
            verdicts = {"L-C": [NS(kind="return", reasons=reasons,
                                   node=NS(id="C_1", law="L-C", dependencies=lambda: [{"rule": "T_1"}, {"rule": "U_1"}]))],
                        "L-T": [NS(kind="accept", reasons=[], node=NS(id="T_1", law="L-T", dependencies=lambda: [{"rule": "G_1"}]))],
                        "L-U": [NS(kind="accept", reasons=[], node=NS(id="U_1", law="L-U", dependencies=lambda: [{"rule": "G_1"}]))]}
            routes = {"L-G": {"nodes": ["G_1"], "gaps": ["G9"], "routed": [], "waits": {"G_1": ["G9"]}}}
            self._route(t, {}, led, verdicts=verdicts, gap_routes=routes, laws={"G_1": "L-G", "U_1": "L-U"})
            for law in ("L-T", "L-U"):                                                   # never on the other target held here
                self.assertEqual((led.entries[law].state, led.entries[law].gaps, led.entries[law].waits_on), ("blocked", ["G9"], ["L-G"]))

    def test_a_target_whose_caller_waits_for_the_operator_is_held_with_it(self):
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"], "L-X": ["X_1"]},
                              {"L-T": "planned", "L-C": "planned", "L-X": "planned"})
            led.block("L-X", ["G5"], ["a gap of its own"])
            reason = validate_a.missing_case("C_1", "T_1", "crossing")
            verdicts = {"L-C": [NS(kind="return", reasons=[reason],
                                   node=NS(id="C_1", law="L-C", dependencies=lambda: [{"rule": "T_1"}, {"rule": "X_1"}]))]}
            self._route(t, {}, led, verdicts=verdicts, laws={"X_1": "L-X"})
            e = led.entries["L-T"]
            self.assertEqual((e.state, e.attempts, e.gaps), ("blocked", 0, ["G5"]))
            self.assertTrue(any("which asks it, composes ['X_1']" in r for r in e.reasons))
            self.assertNotIn("C_1|T_1|crossing", self._requests(t))

    def test_a_target_returned_for_its_own_defects_hears_the_request_once_charged(self):
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"]}, {"L-T": "planned", "L-C": "planned"})
            led.return_law("L-T", ["its own defect"], 3)                                 # settled before the request is routed
            self._route(t, {}, led)
            e = led.entries["L-T"]
            self.assertEqual((e.state, e.attempts), ("returned", 1))                     # its own defect's charge only
            self.assertEqual(e.reasons[0], "its own defect")
            self.assertIn("request 1 of 2", e.reasons[1])

    def test_no_uncharged_loop(self):
        """A target re-planned without the case every iteration is returned `LIMIT` times, uncharged,
        then the caller is blocked on a gap; a held target is not plannable until its gap is decided,
        however often the request is raised."""
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"]}, {"L-T": "planned", "L-C": "planned"}, attempts=1)
            returns = 0
            for it in range(3, 13):
                led.attempt = it
                if led.entries["L-C"].state == "blocked":
                    break
                led.entries["L-T"].state = led.entries["L-C"].state = "planned"
                self._route(t, {}, led)
                returns += led.entries["L-T"].state == "returned"
            self.assertEqual(returns, case_requests.LIMIT)
            self.assertEqual(led.entries["L-C"].state, "blocked")
            self.assertEqual(led.entries["L-T"].attempts, 0)
        with tempfile.TemporaryDirectory() as t:
            led = ledger_with(t, {"L-T": ["T_1"], "L-C": ["C_1"], "L-X": ["X_1"]},
                              {"L-T": "planned", "L-C": "planned", "L-X": "planned"}, attempts=1)
            led.block("L-X", ["G5"], ["a gap of its own"])
            reason = validate_a.missing_case("C_1", "T_1", "crossing")
            verdicts = {"L-C": [NS(kind="return", reasons=[reason],
                                   node=NS(id="C_1", law="L-C", dependencies=lambda: [{"rule": "T_1"}, {"rule": "X_1"}]))]}
            for it in range(3, 8):
                led.attempt = it
                self._route(t, {}, led, verdicts=verdicts, laws={"X_1": "L-X"})
                self.assertEqual(led.entries["L-T"].state, "blocked")
                self.assertNotIn("L-T", [e.law for e in led.plannable()])
            self.assertNotIn("C_1|T_1|crossing", self._requests(t))
            led.reopen_for_gaps({"G5": ("retired", "carried now")})
            self.assertEqual(led.entries["L-T"].state, "open")                           # released only by the decision



class CaseRequestCallers(unittest.TestCase):
    """The caller's side of a case request, through the validated stage of a real iteration: a caller
    whose only defects are case requests is returned uncharged, one with another defect is charged
    once, and past the limit it is blocked on the filed gap, never failed by its attempts."""

    TARGET, TARGET_LAW = "STA_900A_200_2", "STA-900A-200-2"

    def run_stage(self, extra: list[str], attempts: int = 0, state_before: dict | None = None, target_state: str = "planned"):
        from harness.store.ledger import Entry
        from scripts.tests.test_loop_and_owner_guards import _to_validated
        from scripts.tests.test_records_and_scheduling import _iteration_world
        from harness.phases import validate as validate_phase
        with tempfile.TemporaryDirectory() as t, ExitStack() as st:
            run, opts, prog, led, cl, nl, law, n, _bad = _iteration_world(t, st)
            led.entries[self.TARGET_LAW] = Entry(self.TARGET_LAW)
            led.mark_planned(self.TARGET_LAW, [self.TARGET], 1)
            if target_state == "blocked":
                led.block(self.TARGET_LAW, ["G5"], ["a gap of its own"])
            led.entries["L"].attempts = attempts
            if state_before is not None:
                case_requests.save(run.dir / "case_requests.json", state_before)
            gaps = NS(added=[])
            gaps.add = lambda proposal, run_id, it: (gaps.added.append(proposal), "G1")[1]
            gaps.decision = lambda gid: None
            verdicts = [validate_phase.NodeVerdict(n, "return", [validate_a.missing_case("N_1", self.TARGET, "crossing")] + extra)]
            with mock.patch.object(loop.validate_phase, "run_validate", return_value=(verdicts, [])):
                from scripts.tests.test_records_and_scheduling import Stop
                from scripts.tests.test_review_routing import ONTO

                def persist():
                    if prog["stage"] == "validated":
                        raise Stop()
                try:
                    loop._iteration(run, opts, prog, persist, led, cl, nl, gaps, {law.id: law}, [law], [], ONTO, [])
                except Stop:
                    pass
            st_after = case_requests.load(run.dir / "case_requests.json")
            return led, gaps, st_after

    def test_a_caller_returned_only_for_a_case_request_keeps_its_attempts(self):
        led, _g, st = self.run_stage([], attempts=1)
        e = led.entries["L"]
        self.assertEqual((e.state, e.attempts), ("returned", 1))                         # not failed, not charged
        self.assertTrue(e.reasons and all(validate_a.MISSING_CASE.match(r) for r in e.reasons))
        self.assertEqual(led.entries[self.TARGET_LAW].state, "returned")
        self.assertEqual(led.entries[self.TARGET_LAW].attempts, 0)
        self.assertEqual(st[f"N_1|{self.TARGET}|crossing"]["returns"], 1)

    def test_a_case_request_beside_another_defect_is_charged_once(self):
        led, _g, _st = self.run_stage(["N_1: scenario `idle` missing"])
        e = led.entries["L"]
        self.assertEqual((e.state, e.attempts), ("returned", 1))
        self.assertIn("N_1: scenario `idle` missing", e.reasons)

    def test_past_the_limit_the_caller_is_blocked_on_the_gap_never_failed(self):
        spent = {f"N_1|{self.TARGET}|crossing": {"version": "unaccepted", "returns": case_requests.LIMIT}}
        led, gaps, _st = self.run_stage([], attempts=1, state_before=spent)
        e = led.entries["L"]
        self.assertEqual((e.state, e.attempts, e.gaps), ("blocked", 1, ["G1"]))
        self.assertEqual(gaps.added[0]["kind"], "case")
        self.assertEqual(led.entries[self.TARGET_LAW].state, "planned")                   # the target is not returned again

    def test_a_caller_whose_request_is_held_waits_with_it(self):
        led, _g, st = self.run_stage([], target_state="blocked")
        e = led.entries["L"]
        self.assertEqual((e.state, e.attempts, e.gaps, e.waits_on), ("blocked", 0, ["G5"], [self.TARGET_LAW]))
        self.assertNotIn("L", [x.law for x in led.plannable()])                           # not planned again until G5 is decided
        self.assertEqual(st, {})
        led.reopen_for_gaps({"G5": ("retired", "carried now")})
        self.assertEqual((led.entries["L"].state, led.entries["L"].attempts), ("open", 0))


class Permissions(unittest.TestCase):

    def test_a_permission_only_law_is_generated_not_label_aligned(self):
        with tempfile.TemporaryDirectory() as t:
            nodes = {"P_1": {"node_id": "P_1", "law_refs": ["L-P"], "permission": True},
                     "D_1": {"node_id": "D_1", "law_refs": ["L-D"]}}
            run = make_run(t, nodes)
            led = ledger_with(t, {"L-P": ["P_1"], "L-D": ["D_1"]}, {"L-P": "planned", "L-D": "planned"})
            with mock.patch.object(loop, "Availability", lambda *a, **k: None), mock.patch.object(loop, "own_generated", lambda *a: True):
                self.assertEqual(loop.accept_permissions(run, led, []), ["L-P"])
            self.assertEqual(led.entries["L-P"].state, "accepted")
            self.assertEqual(run.label_states["L-P"]["state"], "generated_not_label_aligned")    # never an ordinary label acceptance
            self.assertEqual(led.entries["L-D"].state, "planned")                                # a duty waits for its label check
            self.assertTrue(loop.permission_only(run, "L-P", led))
            self.assertFalse(loop.permission_only(run, "L-D", led))


if __name__ == "__main__":
    unittest.main()
