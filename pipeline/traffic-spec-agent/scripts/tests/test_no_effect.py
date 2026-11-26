"""`no_effect`: a node a normative reference names that provides nothing otherwise for the referring
node's duty, recorded on the reference span, read by no formula, a dependency all the same.

- `Node.dependencies()` holds the execution compositions and the `no_effect` entries (ordering,
  holds, pins, fences, the dependency context); `Node.compositions_read()` the compositions only
  (the gate's read check, the coder's calls).
- Validator A: on a normative reference span every node the run knows of each named law of the
  corpus is disposed of by one or more compositions or by exactly one `no_effect` entry, never by
  both; an entry is on a reference span, names a node of a law that span names, maps that node's
  binders onto this node's binders, states its reason and why, and has its two witnesses planned; an
  `exception` or `unless` composition on a reference span states `reads`.
- The gate refuses a rule that reads a node the record names only in `no_effect` entries, and
  evaluates each entry's two witnesses with Core for the node and the target under the map; a target
  also composed on another span is read as that composition.
- The loop: a target whose code changes under an unchanged record re-keys the referring node, so the
  admission recheck gates it again, with its two witnesses; a revised target record returns the
  referring node on its pin; a named law that gains a node returns it with its own reason.
- The repair context and the coder's gloss show `no_effect` entries as such.

The gate cases run on real Lean and are skipped where the toolchain or the built Core is absent;
the loop cases run on the scripted world of `test_recovery`."""
from __future__ import annotations
import collections
import copy
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness import loop
from harness.checks import gate, validate_a
from harness.lean import skeleton
from harness.model import corpus, nodeid, ontology
from harness.model.blueprint import Node, no_effect_checks
from harness.model.reading import Reading
from harness.phases import integrate, plan, validate as validate_phase
from harness.store import paths
from scripts.tests import test_precondition_continuity as P
from scripts.tests import test_reference_guards as G
from scripts.tests.test_gate_phases import Ran, _library

# ---------------------------------------------------------------------------------------------
# Validator A
# ---------------------------------------------------------------------------------------------
EXCEPT = "Except as otherwise provided in subsection 2 [STA-900A-200-2],"
FIVE = [f"STA_900A_200_2_o{k}" for k in range(1, 6)]
WITNESS_ROWS = {"disjoint": [("target", "not_applicable"), ("node", "compliant")],
                "cumulative": [("complied", "compliant"), ("broken", "violated")]}


def five_nodes() -> dict[str, Node]:
    out = {i: Node({"node_id": i, "law_refs": [G.A], "binders": [{"name": "veh"}]}) for i in FIVE}
    out["STA_900A_300_1"] = Node({"node_id": "STA_900A_300_1", "law_refs": [G.C], "binders": [{"name": "veh"}]})
    return out


def disposing(comps: list[str], marks: list[tuple[str, str]], span: str = "r1") -> dict:
    """The referring record: an exception reading the whole rule of each node of `comps`, and a
    `no_effect` entry (with its witnesses planned) for each (node, reason) of `marks`."""
    r = G.record(EXCEPT, compositions=[{"span": span, "as": "exception", "rule": i, "map": {"veh": "veh"}, "reads": "rule"} for i in comps])
    r["no_effect"] = [{"span": span, "rule": i, "map": {"veh": "veh"}, "reason": why, "why": "its situation never meets this duty's"}
                      for i, why in marks]
    for n, (_i, why) in enumerate(marks, 1):
        r["scenarios"] += [{"name": f"no_effect_{n}_{s}", "expected": e} for s, e in WITNESS_ROWS[why]]
    return r


def reasons(raw: dict, known=None) -> tuple[str, list[str]]:
    out = G.validate(raw, known=five_nodes() if known is None else known)
    return out.kind, out.reasons


class Views(unittest.TestCase):
    def test_dependencies_hold_the_entries_and_the_read_view_does_not(self):
        n = Node(disposing(FIVE[:1], [(FIVE[1], "disjoint")]))
        self.assertEqual([c["rule"] for c in n.dependencies()], FIVE[:2])
        self.assertEqual([c["rule"] for c in n.compositions_read()], FIVE[:1])
        self.assertEqual([u["witnesses"] for u in no_effect_checks(n)], [["no_effect_1_target", "no_effect_1_node"]])


class Accounting(unittest.TestCase):
    def test_every_covered_node_disposed_of_is_accepted(self):
        kind, why = reasons(disposing(FIVE[:2], [(FIVE[2], "disjoint"), (FIVE[3], "cumulative"), (FIVE[4], "cumulative")]))
        self.assertEqual((kind, why), (validate_a.ACCEPT, []))

    def test_one_of_five_left_out_is_refused(self):
        kind, why = reasons(disposing(FIVE[:2], [(FIVE[2], "disjoint"), (FIVE[3], "cumulative")]))
        self.assertEqual(kind, validate_a.RETURN)
        self.assertTrue(any(f"['{FIVE[4]}'] is disposed of by no composition and no `no_effect` entry" in x for x in why), why)

    def test_one_node_composed_and_no_effect_on_one_span_is_refused(self):
        kind, why = reasons(disposing(FIVE, [(FIVE[0], "disjoint")]))
        self.assertEqual(kind, validate_a.RETURN)
        self.assertTrue(any("never by both" in x for x in why), why)

    def test_two_entries_for_one_node_are_refused(self):
        kind, why = reasons(disposing(FIVE[1:], [(FIVE[0], "disjoint"), (FIVE[0], "cumulative")]))
        self.assertTrue(any("a second time on the span" in x for x in why), why)

    def test_an_exception_on_a_reference_span_states_reads(self):
        r = disposing(FIVE, [])
        r["compositions"][0].pop("reads")
        kind, why = reasons(r)
        self.assertEqual(kind, validate_a.RETURN)
        self.assertTrue(any(f"composes `{FIVE[0]}` as exception on a `reference` span and does not state what it reads" in x for x in why), why)

    def test_a_law_whose_nodes_are_unknown_is_named_at_least_once(self):
        known = {"STA_900A_300_1": five_nodes()["STA_900A_300_1"]}
        kind, why = reasons(disposing([], [("STA_900A_200_2_o1", "disjoint")]), known)
        self.assertEqual(kind, validate_a.RETURN)                  # held by the loop on the unknown target, not refused for coverage
        self.assertEqual([x for x in why if "disposed of" in x], [])
        self.assertTrue(any(validate_a.UNKNOWN_TARGET.match(x) for x in why), why)


class EntryFormat(unittest.TestCase):
    def test_the_witnesses_are_owed(self):
        r = disposing(FIVE[1:], [(FIVE[0], "cumulative")])
        r["scenarios"] = [s for s in r["scenarios"] if s["name"] != "no_effect_1_broken"]
        kind, why = reasons(r)
        self.assertTrue(any("['no_effect_1_broken'] missing" in x for x in why), why)

    def test_reason_why_span_and_named_law(self):
        r = disposing(FIVE[1:], [(FIVE[0], "disjoint")])
        r["no_effect"][0].update(reason="irrelevant", why=" ")
        _k, why = reasons(r)
        self.assertTrue(any("`no_effect[0].reason` must be one of `cumulative`, `disjoint`" in x for x in why), why)
        r = disposing(FIVE[1:], [(FIVE[0], "disjoint")])
        r["no_effect"][0]["why"] = ""
        _k, why = reasons(r)
        self.assertTrue(any("states no `why`" in x for x in why), why)
        r = disposing(FIVE, [("STA_900A_300_1", "disjoint")])
        _k, why = reasons(r)
        self.assertTrue(any("which the span does not name" in x for x in why), why)
        r = disposing(FIVE[1:], [(FIVE[0], "disjoint")])
        r["no_effect"][0]["span"] = "o1"
        _k, why = reasons(r)
        self.assertTrue(any("sits on a `reference` span" in x for x in why), why)

    def test_the_map_binds_binders_of_this_node(self):
        r = disposing(FIVE[1:], [(FIVE[0], "disjoint")])
        r["no_effect"][0]["map"] = {"veh": "someone"}
        _k, why = reasons(r)
        self.assertTrue(any("maps onto ['someone'], no binder of this node" in x for x in why), why)


# ---------------------------------------------------------------------------------------------
# The gate: what the rule reads
# ---------------------------------------------------------------------------------------------
NODE, TARGET = "TEST_NOEFF_9", "TEST_YIELD_9"


def record(marks=(("r1", "disjoint"),), comps=(), ped: bool = True) -> dict:
    r = {"node_id": NODE, "law_refs": [NODE.replace("_", "-")],
         "subject": {"binder": "v", "class_elements": ["ru.motor_vehicle"]},
         "binders": [{"name": "v", "class_elements": ["ru.motor_vehicle"]}],
         "segmentation": [{"id": "s1", "role": "subject", "text": "a vehicle"}, {"id": "t1", "role": "condition", "text": "within the junction"},
                          {"id": "o1", "role": "obligation", "text": "shall stand"},
                          {"id": "r1", "role": "reference", "text": "except as otherwise provided"},
                          {"id": "r2", "role": "reference", "text": "and as provided"}],
         "elements": [{"span": "s1", "atoms": ["ru.motor_vehicle"]}, {"span": "t1", "atoms": ["st.intersection", "rel.occupies"] + (["ru.pedestrian"] if ped else [])},
                      {"span": "o1", "atoms": ["kin.speed"]}],
         "compositions": [{"span": s, "rule": TARGET, "map": {"v": "v"}, "as": "exception", "reads": "rule"} for s in comps],
         "no_effect": [{"span": s, "rule": TARGET, "map": {"v": "v"}, "reason": why, "why": "w"} for s, why in marks],
         "params": [], "applicability": "a", "obligation": "o",
         "scenarios": [{"name": "forbid", "expected": "violated"}, {"name": "permit", "expected": "compliant"},
                       {"name": "idle", "expected": "not_applicable"}, {"name": "blind", "expected": "unknown", "masked": ["rel.occupies"]}]}
    for n, (_s, why) in enumerate(marks, 1):
        r["scenarios"] += [{"name": f"no_effect_{n}_{s}", "expected": e} for s, e in WITNESS_ROWS[why]]
    return r


def reads(rec: dict, formula: dict) -> list[str]:
    return gate.composition_read_defects(Node(rec), {"applicability": formula})


class StaticReads(unittest.TestCase):
    APPLIES = {"not": {"rule_applies": TARGET, "map": {"v": "v"}}}

    def test_a_target_named_only_by_no_effect_is_read_nowhere(self):
        for leaf in (self.APPLIES, {"rule": TARGET, "map": {"v": "v"}}, {"not": {"rule_case": TARGET, "case": "c", "map": {"v": "v"}}}):
            got = reads(record(), leaf)
            self.assertTrue(any(f"the record names `{TARGET}` only in `no_effect` entries" in e for e in got), got)

    def test_a_rule_that_never_names_its_no_effect_target_passes(self):
        self.assertEqual(reads(record(), {"atom": "kin_speed"}), [])

    def test_a_target_also_composed_on_another_span_is_read_as_that_composition(self):
        rec = record(comps=("r2",))
        self.assertEqual(reads(rec, self.APPLIES), [])
        self.assertTrue(any("no formula of the rule reads" in e for e in reads(rec, {"atom": "kin_speed"})))


# ---------------------------------------------------------------------------------------------
# The gate on real Lean: the witnesses, and the refusal of a call
# ---------------------------------------------------------------------------------------------
IN_JUNCTION = '(.existsRegion (.lit "intersection") "j" (.atom "rel_occupies" [vV, .var "j"] []))'
PED = '(.existsUser "p" (.and (.atom "ru_pedestrian" [.var "p"] []) (.not (.same (.var "p") vV))))'
AT_REST = '(.cmp (.measure "kin_speed" [vV]) .le (.lit Q.zero .metrePerSecond))'
PED_HERE = ('(.existsUser "p" (.and (.atom "ru_pedestrian" [.var "p"] []) (.existsRegion (.lit "intersection") "k" '
            '(.and (.atom "rel_occupies" [.var "p", .var "k"] []) (.atom "rel_occupies" [vV, .var "k"] [])))))')
WITHOUT_PED = f"(.and {IN_JUNCTION} (.not {PED_HERE}))"
EXCEPTED = f'(.and {IN_JUNCTION} (.not (.ruleApplies "{TARGET}" [("v", "v")])))'

TARGET_RULE = f'''/- The named rule: a vehicle in the junction while a pedestrian is about stays at rest. -/
import TrafficSpec.Core.Language.Rule

namespace {nodeid.rule_namespace(TARGET)}

def vV : Arg := .var "v"

def rule : Rule :=
  {{ id := "{TARGET}"
    laws := ["{TARGET.replace('_', '-')}"]
    binders := [ {{ name := "v", cls := .atom "ru_motor_vehicle" [vV] [] }} ]
    applicability := .and {PED} {IN_JUNCTION}
    obligation := {AT_REST} }}

end {nodeid.rule_namespace(TARGET)}
'''


def node_rule(applicability: str) -> str:
    return f'''/- A vehicle in the junction stays at rest. -/
import TrafficSpec.Core.Language.Rule

namespace {nodeid.rule_namespace(NODE)}

def vV : Arg := .var "v"

def rule : Rule :=
  {{ id := "{NODE}"
    laws := ["{NODE.replace('_', '-')}"]
    binders := [ {{ name := "v", cls := .atom "ru_motor_vehicle" [vV] [] }} ]
    applicability := {applicability}
    obligation := {AT_REST} }}

end {nodeid.rule_namespace(NODE)}
'''


def node_witness(extra: str) -> str:
    return f'''/- Junction 6 (x 100-120); vehicle 1 in it or before it; a pedestrian, when present, at x 110. -/
import {nodeid.rule_module(NODE)}
import TrafficSpec.Core.Evidence.Builders

namespace {nodeid.witness_namespace(NODE)}

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def junction : Structure := Build.rect 6 .intersection (m 100) (m (-10)) (m 120) (m 14)
def car (x : Int) (sp : Q) : RoadUser := Build.user 1 [.motorVehicle] (m x, m 2) Build.east sp (m 2, m 1, m 1)
def walker : RoadUser := Build.user 2 [.pedestrian] (m 110, m 8) Build.north Q.zero (m 1, m 1, m 1)
def scene (us : List RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _ t => Build.scene t (some 1) us [junction] []

def witness (name : String) (τ : Trace) (expected : Verdict) (absent : List String := []) : Scenario :=
  {{ name := name, rule := "{NODE}", trace := τ, reading := {{}}, manifest := Build.manifest absent,
    grounding := [("v", 1)], expected := expected }}

def scenarios : List Scenario :=
  [ witness "forbid" (scene [car 110 (m 5)]) .violated
  , witness "permit" (scene [car 110 Q.zero]) .compliant
  , witness "idle" (scene [car 70 (m 5)]) .notApplicable
  , witness "blind" (scene [car 110 (m 5)]) (.unknown []) ["rel.occupies"]{extra} ]

end {nodeid.witness_namespace(NODE)}
'''


DISJOINT = ('\n  , witness "no_effect_1_target" (scene [car 110 (m 5), walker]) .notApplicable'
            '\n  , witness "no_effect_1_node" (scene [car 110 Q.zero]) .compliant')
DISJOINT_NO_PED = ('\n  , witness "no_effect_1_target" (scene [car 110 (m 5)]) .violated'
                   '\n  , witness "no_effect_1_node" (scene [car 110 Q.zero]) .compliant')
CUMULATIVE = ('\n  , witness "no_effect_1_complied" (scene [car 110 Q.zero, walker]) .compliant'
              '\n  , witness "no_effect_1_broken" (scene [car 110 (m 5), walker]) .violated')
CUMULATIVE_NO_PED = ('\n  , witness "no_effect_1_complied" (scene [car 110 Q.zero]) .compliant'
                     '\n  , witness "no_effect_1_broken" (scene [car 110 (m 5), walker]) .violated')


def run_gate(rule: str, witness: str, rec: dict) -> gate.Verdict:
    with tempfile.TemporaryDirectory() as t:
        lib, work, dirs = _library(t)
        (work / "registry.json").write_text(json.dumps({"nodes": [TARGET, NODE], "concepts": []}))
        files = [nodeid.rule_path(TARGET), nodeid.rule_path(NODE), nodeid.witness_path(NODE)]
        own = {f"import {nodeid.rule_module(TARGET)}", f"import {nodeid.rule_module(NODE)}", f"import {nodeid.witness_module(NODE)}"}
        for rel, src in zip(files, [TARGET_RULE, rule, witness]):
            (lib / rel).parent.mkdir(parents=True, exist_ok=True)
            (lib / rel).write_text(src, encoding="utf-8")
        (Path(t) / "reading.json").write_text(json.dumps({"params": [], "aggregates": []}))
        with mock.patch.multiple(paths, **dirs), mock.patch.object(gate, "repo_digest", lambda *a, **k: {}), \
                mock.patch.object(gate, "_toolchain", Ran(files, own)):
            return gate.run_gate(Node(copy.deepcopy(rec)), Reading(Path(t) / "reading.json"), {}, work, 0, 5, accepted_concepts={})


def entry_lines(v: gate.Verdict) -> list[str]:
    return [d for d in v.details if d.startswith("no_effect 1")]


@unittest.skipUnless(P.TOOLCHAIN, P.SKIP)
class Gate(unittest.TestCase):

    def test_a_disjoint_pair_is_accepted_when_right(self):
        v = run_gate(node_rule(WITHOUT_PED), node_witness(DISJOINT), record())
        self.assertEqual(v.verdict, "OK", v.details)
        self.assertIn(f"no_effect 1 of `{TARGET}` checked on no_effect_1_target and no_effect_1_node", v.details)

    def test_a_disjoint_pair_where_the_target_does_not_apply_is_refused(self):
        v = run_gate(node_rule(WITHOUT_PED), node_witness(DISJOINT_NO_PED), record())
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_target `{TARGET}` applies at no observation" in d for d in entry_lines(v)), v.details)

    def test_a_disjoint_pair_where_the_node_applies_with_the_target_is_refused(self):
        v = run_gate(node_rule(IN_JUNCTION), node_witness(DISJOINT.replace(".notApplicable", ".violated")), record(ped=False))
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any("in no_effect_1_target this rule applies, or is unknown, at some observation" in d for d in entry_lines(v)), v.details)

    def test_a_cumulative_pair_is_accepted_when_right(self):
        v = run_gate(node_rule(IN_JUNCTION), node_witness(CUMULATIVE), record((("r1", "cumulative"),), ped=False))
        self.assertEqual(v.verdict, "OK", v.details)
        self.assertIn(f"no_effect 1 of `{TARGET}` checked on no_effect_1_complied and no_effect_1_broken", v.details)

    def test_a_cumulative_pair_where_the_target_does_not_apply_is_refused(self):
        v = run_gate(node_rule(IN_JUNCTION), node_witness(CUMULATIVE_NO_PED), record((("r1", "cumulative"),), ped=False))
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_complied `{TARGET}` does not apply" in d for d in entry_lines(v)), v.details)

    def test_a_cumulative_pair_where_the_node_never_applies_is_refused(self):
        never = f"(.and {IN_JUNCTION} (.not {PED_HERE}))"
        wit = CUMULATIVE.replace(".compliant", ".notApplicable").replace(".violated", ".notApplicable")
        v = run_gate(node_rule(never), node_witness(wit), record((("r1", "cumulative"),)))
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any("this rule applies at no observation of no_effect_1_complied or no_effect_1_broken" in d for d in entry_lines(v)),
                        v.details)

    def test_a_call_of_a_target_named_only_by_no_effect_is_refused(self):
        v = run_gate(node_rule(EXCEPTED), node_witness(DISJOINT), record(ped=False))
        self.assertEqual(v.verdict, "CHECK_FAIL", v.details)
        self.assertTrue(any(f"the record names `{TARGET}` only in `no_effect` entries" in d for d in v.details), v.details)

    def test_a_target_composed_on_another_span_is_called_and_passes(self):
        v = run_gate(node_rule(EXCEPTED), node_witness(DISJOINT), record(comps=("r2",), ped=False))
        self.assertEqual(v.verdict, "OK", v.details)
        self.assertIn(f"no_effect 1 of `{TARGET}` checked on no_effect_1_target and no_effect_1_node", v.details)


# ---------------------------------------------------------------------------------------------
# The loop: dependency, recheck, pins and coverage
# ---------------------------------------------------------------------------------------------
from scripts.tests.test_admission_evidence import admission, recheck            # noqa: E402
from scripts.tests.test_recovery import Fixture, World, node                     # noqa: E402
from scripts.tests.test_split_handoff import SPLIT, calls                         # noqa: E402

A1, A2, B1 = "L_A_o1", "L_A_o2", "L_B"
B_TEXT = "Except as otherwise provided in [L-A], shall b."


def referring(*named: str) -> dict:
    """L-B's node B1: its reference span marks each node of `named` no_effect."""
    r = node(B1, B_TEXT, "L-B")
    r["segmentation"] = [{"id": "r1", "role": "reference", "text": "Except as otherwise provided in [L-A],"},
                         {"id": "s1", "role": "obligation", "text": "shall b."}]
    r["no_effect"] = [{"span": "r1", "rule": i, "map": {"v": "v"}, "reason": "disjoint", "why": "never together"} for i in named]
    return r


def pair() -> World:
    w = World({"L-A": "shall a.", "L-B": B_TEXT})
    w.plans = {"L-A": [node(A1, "shall a.", "L-A")], "L-B": [referring(A1)]}
    return w


class Recheck(unittest.TestCase):
    def test_target_code_changed_under_its_record_regates_the_referring_node_with_its_witnesses(self):
        w = pair()
        with Fixture(w) as f:
            self.assertEqual(f.drive(1), ["complete"])
            self.assertEqual(sorted(calls(w, "code")), [(A1, 1), (B1, 2)])      # B1 waited for A1: a dependency
            before = collections.Counter(w.admitted)
            recheck(f)
            self.assertEqual(collections.Counter(w.admitted) - before, collections.Counter())   # nothing changed: nothing gated
            key_before = admission()[B1]["key"]
            rule = paths.LIBRARY / nodeid.rule_path(A1)
            rule.write_text(rule.read_text() + "-- recoded\n")            # A1's code changes, its record does not
            seen, scripted = [], gate.run_gate

            def watched(n, *a, **k):
                seen.append((n.id, no_effect_checks(n)))
                return scripted(n, *a, **k)
            before = collections.Counter(w.admitted)
            with mock.patch.object(gate, "run_gate", watched):
                recheck(f)
            gated = collections.Counter(w.admitted) - before
            entry = admission()[B1]
        self.assertEqual(sorted(gated), [A1, B1])
        self.assertNotEqual(entry["key"], key_before)                   # the recheck record of B1, under its new key
        self.assertEqual(entry["verdict"], "OK")
        self.assertEqual(dict(seen)[B1], [{"n": 1, "reason": "disjoint", "rule": A1, "map": {"v": "v"},
                                           "witnesses": ["no_effect_1_target", "no_effect_1_node"]}])


class PinsAndCoverage(unittest.TestCase):
    def run_world(self, w: World, iterations: int):
        from harness.store.ledger import Ledger
        returned, real = [], Ledger.return_uncharged

        def return_uncharged(self, law, why):
            returned.append((law, list(why)))
            return real(self, law, why)
        with Fixture(w, **SPLIT) as f, mock.patch.object(Ledger, "return_uncharged", return_uncharged):
            out = f.drive(1, label_deferred=True, max_iterations=iterations)
            st = f.state()
        led = {e["law"]: e for e in st["ledger"]}
        b_plans = sorted({it for (k, l, it) in w.calls if k == "plan" and "L-B" in l.split(",")})
        return out, st, led, [r for r in returned if r[0] == "L-B"], b_plans

    def test_a_revised_target_record_returns_the_referring_node_on_its_pin(self):
        w = pair()
        w.gate[(A1, 1)] = "CHECK_FAIL"
        w.node_repair[(A1, 2)] = dict(node(A1, "shall a.", "L-A"), obligation="o, rewritten")
        out, st, led, returned, b_plans = self.run_world(w, 6)
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual(b_plans, [1, 4])
        self.assertEqual(len(returned), 1)
        self.assertRegex(returned[0][1][0], rf"^`{B1}` was planned on another version of `{A1}`")
        self.assertEqual((led["L-B"]["attempts"], st["accepted_nodes"][B1]["planned_on"][A1]),
                         (0, loop.pin_digest(st["accepted_nodes"][A1])))

    def test_a_named_law_that_gains_a_node_returns_the_referring_node_with_the_coverage_reason(self):
        w = pair()
        w.validate[(A1, 1)] = ("return", ["scripted plan defect"])
        w.plans[("L-A", 2)] = [node(A1, "shall a.", "L-A"), node(A2, "shall a.", "L-A")]
        w.plans[("L-B", 1)] = [referring(A1)]
        w.plans["L-B"] = [referring(A1, A2)]
        out, st, led, returned, b_plans = self.run_world(w, 6)
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual(len(b_plans), 2)
        self.assertEqual(len(returned), 1)
        self.assertEqual(returned[0][1], [f"`{B1}` cites `L-A` on span r1: the law `L-A` it cites now has the nodes ['{A1}', '{A2}'], "
                                          f"of which the record disposes of ['{A1}']; plan the law again, disposing of every node of it "
                                          "on that span; no attempt counted"])
        self.assertEqual(led["L-B"]["attempts"], 0)
        self.assertEqual([e["rule"] for e in st["accepted_nodes"][B1]["no_effect"]], [A1, A2])


# ---------------------------------------------------------------------------------------------
# What the repair session and the coder are shown
# ---------------------------------------------------------------------------------------------
class Shown(unittest.TestCase):
    PROVIDER = {"node_id": TARGET, "law_refs": [TARGET.replace("_", "-")], "binders": [{"name": "v", "class_elements": ["ru.motor_vehicle"]}],
                "segmentation": [{"id": "m1", "role": "permission", "text": "may go"}],
                "applicability": "A pedestrian is about in the junction.", "obligation": "The vehicle stays at rest.",
                "cases": [{"span": "m1", "name": "waved_on", "kind": "permits", "situation": "an officer waves the vehicle on"}]}

    def test_the_coder_gloss_makes_no_call(self):
        run = mock.Mock(all_concepts=lambda: {}, reading_file=Path("/nonexistent"))
        with mock.patch.object(validate_phase, "glosses_of", lambda *a, **k: {}):
            g = validate_phase.glosses_for(Node(record((("r1", "cumulative"),))), None, run, {TARGET: self.PROVIDER})[TARGET]
            self.assertIn("read nowhere here; `no_effect` entry 1 (cumulative), binding its `v` to this rule's `v`: no call of it", g)
            self.assertIn("the witnesses no_effect_1_complied and no_effect_1_broken evaluate it beside this rule", g)
            self.assertIn("Obligation: The vehicle stays at rest.", g)
            g = validate_phase.glosses_for(Node(record(comps=("r2",))), None, run, {TARGET: self.PROVIDER})[TARGET]
            self.assertIn("read here through whether it applies", g)
            self.assertIn("`no_effect` entry 1 (disjoint)", g)

    def test_the_skeleton_lists_the_entry_apart_from_the_compositions(self):
        text = skeleton.rule_skeleton(Node(record()))
        self.assertIn(f"r1: {TARGET} disjoint map {{'v': 'v'}} — witnesses no_effect_1_target, no_effect_1_node", text)
        self.assertNotIn("Compositions (span", text)

    def test_the_repair_context_shows_entries_and_the_cases_of_named_nodes(self):
        from scripts.tests.test_plan_records import world
        law = corpus.Law(NODE.replace("_", "-"), "", "a vehicle within the junction shall stand except as otherwise provided and as provided", "")
        with world((law,)) as w:
            w.accepted = {TARGET: self.PROVIDER}
            block = plan.repair_context(w.run, Node(record()), law, [Node(record())])
        self.assertIn(f"marks `{TARGET}` no_effect (disjoint: w; no formula reads it)", block)
        self.assertIn("  - case `waved_on` (permits): an officer waves the vehicle on", block)
        self.assertIn(plan.CASES_NOTE, block)


if __name__ == "__main__":
    unittest.main()
