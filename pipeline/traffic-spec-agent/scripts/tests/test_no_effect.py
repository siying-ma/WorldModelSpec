"""`no_effect`: a node a normative reference names that provides nothing otherwise for the referring
node's duty, recorded on the reference span, read by no formula, a dependency all the same.

- `Node.dependencies()` holds the execution compositions and the `no_effect` entries (ordering,
  holds, pins, fences, the dependency context); `Node.compositions_read()` the compositions only
  (the gate's read check, the coder's calls).
- Validator A: on a normative reference span every node the run knows of each named law of the
  corpus is disposed of by one or more compositions or by exactly one `no_effect` entry, never by
  both; an entry is on a reference span, names a node of a law that span names, maps binders of that
  node onto this node's binders (a binder it leaves out is any other road user), states its reason
  and why, and has its two witnesses planned; an
  `exception` or `unless` composition on a reference span states `reads`.
- The gate refuses a rule that reads a node the record names only in `no_effect` entries, and
  evaluates each entry's two witnesses with Core for the node and the target under the map, a target
  binder the map leaves out read over the other road users of the scene (applies for some, complied
  with for every one); a target also composed on another span is read as that composition.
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

    def test_a_target_binder_left_to_any_road_user_is_not_mapped(self):
        known = five_nodes()
        known[FIVE[0]] = Node({"node_id": FIVE[0], "law_refs": [G.A], "binders": [{"name": "veh"}, {"name": "other"}]})
        kind, why = reasons(disposing(FIVE[1:], [(FIVE[0], "cumulative")]), known)
        self.assertEqual((kind, why), (validate_a.ACCEPT, []))

    def test_an_empty_map_is_accepted_where_no_target_binder_admits_only_the_subject(self):
        known = five_nodes()
        known[FIVE[0]] = Node({"node_id": FIVE[0], "law_refs": [G.A], "binders": [{"name": "veh"}, {"name": "other"}]})
        r = disposing(FIVE[1:], [(FIVE[0], "cumulative")])
        r["no_effect"][0]["map"] = {}
        self.assertEqual(reasons(r, known), (validate_a.ACCEPT, []))

    def subject_only(self, node_subject: bool, ne_map: dict) -> tuple[str, list[str]]:
        """The entry for a target whose `subj` binder admits only the subject (and `other` any road
        user), from a node whose `veh` binder is (`node_subject`) or is not the subject."""
        known = five_nodes()
        known[FIVE[0]] = Node({"node_id": FIVE[0], "law_refs": [G.A],
                               "binders": [{"name": "subj", "class_elements": [validate_a.SUBJECT_ELEMENT]}, {"name": "other"}]})
        r = disposing(FIVE[1:], [(FIVE[0], "cumulative")])
        if node_subject:
            r["binders"] = [{"name": "veh", "class_elements": [validate_a.SUBJECT_ELEMENT]}]
        r["no_effect"][0]["map"] = ne_map
        return reasons(r, known)

    def test_a_subject_only_target_binder_mapped_onto_the_subject_is_accepted(self):
        self.assertEqual(self.subject_only(True, {"subj": "veh"}), (validate_a.ACCEPT, []))

    def test_a_subject_only_target_binder_left_unmapped_is_refused(self):
        for ne_map in ({"other": "veh"}, {}):
            kind, why = self.subject_only(True, ne_map)
            self.assertEqual(kind, validate_a.RETURN, ne_map)
            self.assertTrue(any(f"leaves the binder `subj` of `{FIVE[0]}` unmapped, whose class requires `{validate_a.SUBJECT_ELEMENT}`: "
                                "a binder that admits only the subject is mapped explicitly onto this node's subject" in x for x in why), why)

    def test_a_subject_only_target_binder_is_refused_where_this_node_has_no_subject_binder(self):
        for ne_map, verb in (({"subj": "veh"}, "maps"), ({}, "leaves")):
            kind, why = self.subject_only(False, ne_map)
            self.assertEqual(kind, validate_a.RETURN, ne_map)
            self.assertTrue(any(f"{verb} the binder `subj` of `{FIVE[0]}`" in x and "this node has no subject binder to map it onto" in x
                                for x in why), why)

    def test_a_map_key_that_is_no_binder_of_the_target_is_refused(self):
        r = disposing(FIVE[1:], [(FIVE[0], "disjoint")])
        r["no_effect"][0]["map"] = {"veh": "veh", "ghost": "veh"}
        kind, why = reasons(r)
        self.assertEqual(kind, validate_a.RETURN)
        self.assertTrue(any(f"its map of `{FIVE[0]}` maps ['ghost'], no binder of it: its binders are ['veh']" in x for x in why), why)


# ---------------------------------------------------------------------------------------------
# The gate: what the rule reads
# ---------------------------------------------------------------------------------------------
NODE, TARGET = "TEST_NOEFF_9", "TEST_YIELD_9"


def record(marks=(("r1", "disjoint"),), comps=(), ped: bool = True, target: str = TARGET, ne_map: dict | None = None) -> dict:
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
         "no_effect": [{"span": s, "rule": target, "map": {"v": "v"} if ne_map is None else dict(ne_map), "reason": why, "why": "w"}
                       for s, why in marks],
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


#: A target with a second vehicle binder `o` (its subject) that the entries' map `{v: v}` leaves out:
#: while `v` and `o` are both in the junction, `o` stays at rest.
OTHER = "TEST_OTHER_9"
OTHER_RULE = f'''/- The named rule: another vehicle in the junction with this one stays at rest. -/
import TrafficSpec.Core.Language.Rule

namespace {nodeid.rule_namespace(OTHER)}

def oV : Arg := .var "o"
def vV : Arg := .var "v"

def rule : Rule :=
  {{ id := "{OTHER}"
    laws := ["{OTHER.replace('_', '-')}"]
    binders := [ {{ name := "o", cls := .atom "ru_motor_vehicle" [oV] [] }}, {{ name := "v", cls := .atom "ru_motor_vehicle" [vV] [] }} ]
    applicability := .and {IN_JUNCTION.replace("vV", "oV")} {IN_JUNCTION}
    obligation := {AT_REST.replace("vV", "oV")} }}

end {nodeid.rule_namespace(OTHER)}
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
def other (k : Nat) (x : Int) (sp : Q) : RoadUser := Build.user k [.motorVehicle] (m x, m (-4)) Build.east sp (m 2, m 1, m 1)
def unseen (k : Nat) (x : Int) : RoadUser := Build.withKin (other k x Q.zero) fun q => {{ q with speed := none, velocity := none }}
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


def run_gate(rule: str, witness: str, rec: dict, target: tuple[str, str] = (TARGET, TARGET_RULE)) -> gate.Verdict:
    tid, tsrc = target
    with tempfile.TemporaryDirectory() as t:
        lib, work, dirs = _library(t)
        (work / "registry.json").write_text(json.dumps({"nodes": [tid, NODE], "concepts": []}))
        files = [nodeid.rule_path(tid), nodeid.rule_path(NODE), nodeid.witness_path(NODE)]
        own = {f"import {nodeid.rule_module(tid)}", f"import {nodeid.rule_module(NODE)}", f"import {nodeid.witness_module(NODE)}"}
        for rel, src in zip(files, [tsrc, rule, witness]):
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


def pair_of(reason: str, a: str, b: str) -> str:
    """The two `no_effect` witnesses of entry 1 for `reason`, on the scenes `a` and `b` (each with
    this node's own expected verdict)."""
    (sa, _), (sb, _) = WITNESS_ROWS[reason]
    return f'\n  , witness "no_effect_1_{sa}" {a}\n  , witness "no_effect_1_{sb}" {b}'


@unittest.skipUnless(P.TOOLCHAIN, P.SKIP)
class GateUnmappedBinder(unittest.TestCase):
    """A target binder the map leaves out (`o` of `OTHER`) is read over the road users of the scene
    other than those the map binds: the target applies where it applies for some, is complied with
    where it is for every one."""
    BROKEN = '(scene [car 110 (m 5), other 3 105 (m 5)]) .violated'

    def gate(self, applicability: str, pair: str, reason: str, ne_map: dict | None = None) -> gate.Verdict:
        return run_gate(node_rule(applicability), node_witness(pair),
                        record((("r1", reason),), ped=applicability == WITHOUT_PED, target=OTHER, ne_map=ne_map), (OTHER, OTHER_RULE))

    def test_a_cumulative_pair_over_another_road_user_is_accepted(self):
        v = self.gate(IN_JUNCTION, pair_of("cumulative", '(scene [car 110 Q.zero, other 3 105 Q.zero]) .compliant', self.BROKEN), "cumulative")
        self.assertEqual(v.verdict, "OK", v.details)
        self.assertIn(f"no_effect 1 of `{OTHER}` checked on no_effect_1_complied and no_effect_1_broken", v.details)

    def test_complied_fails_where_one_road_user_breaks_the_target_and_another_complies(self):
        v = self.gate(IN_JUNCTION, pair_of("cumulative", '(scene [car 110 Q.zero, other 3 105 Q.zero, other 4 115 (m 5)]) .compliant',
                                           self.BROKEN), "cumulative")
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_complied `{OTHER}` does not apply to the road users the entry maps and some other road user as "
                            f"`o` of `{OTHER}`, or is not complied with for every other road user as `o` of `{OTHER}` (or is unknown)" in d for d in entry_lines(v)), v.details)

    def test_complied_fails_where_no_road_user_breaks_the_target_and_one_is_unknown(self):
        v = self.gate(IN_JUNCTION, pair_of("cumulative", '(scene [car 110 Q.zero, other 3 105 Q.zero, unseen 4 115]) .compliant',
                                           self.BROKEN), "cumulative")
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_complied `{OTHER}` does not apply to the road users the entry maps and some other road user as "
                            f"`o` of `{OTHER}`, or is not complied with for every other road user as `o` of `{OTHER}` (or is unknown)" in d for d in entry_lines(v)), v.details)

    def test_a_disjoint_pair_is_accepted_and_the_mapped_road_user_is_not_the_other(self):
        v = self.gate(WITHOUT_PED, pair_of("disjoint", '(scene [car 110 (m 5), walker, other 3 105 (m 5)]) .notApplicable',
                                           '(scene [car 110 Q.zero]) .compliant'), "disjoint")
        self.assertEqual(v.verdict, "OK", v.details)
        self.assertIn(f"no_effect 1 of `{OTHER}` checked on no_effect_1_target and no_effect_1_node", v.details)

    def test_node_fails_as_soon_as_one_road_user_makes_the_target_apply(self):
        v = self.gate(WITHOUT_PED, pair_of("disjoint", '(scene [car 110 (m 5), walker, other 3 105 (m 5)]) .notApplicable',
                                           '(scene [car 110 Q.zero, other 3 105 Q.zero]) .compliant'), "disjoint")
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        lines = entry_lines(v)
        self.assertTrue(any(f"in no_effect_1_node `{OTHER}` applies, or is unknown, at some observation to the road users the entry maps "
                            f"and some other road user as `o` of `{OTHER}`" in d for d in lines), v.details)
        self.assertFalse(any("in no_effect_1_target" in d for d in lines), v.details)

    def test_target_fails_where_only_the_mapped_road_user_could_fill_the_unmapped_binder(self):
        v = self.gate(WITHOUT_PED, pair_of("disjoint", '(scene [car 110 (m 5), walker]) .notApplicable', '(scene [car 110 Q.zero]) .compliant'),
                      "disjoint")
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        lines = entry_lines(v)
        self.assertTrue(any(f"in no_effect_1_target `{OTHER}` applies at no observation to the road users the entry maps and some other "
                            "road user as `o`" in d for d in lines), v.details)
        self.assertFalse(any("in no_effect_1_node" in d for d in lines), v.details)

    def test_two_unmapped_binders_are_filled_by_distinct_road_users(self):
        v = self.gate(WITHOUT_PED, pair_of("disjoint", '(scene [car 110 (m 5), walker, other 3 105 (m 5)]) .notApplicable',
                                           '(scene [car 110 Q.zero]) .compliant'), "disjoint", ne_map={})
        self.assertEqual(v.verdict, "OK", v.details)          # in `_node` the one vehicle cannot fill both `o` and `v`
        self.assertIn(f"no_effect 1 of `{OTHER}` checked on no_effect_1_target and no_effect_1_node", v.details)

    def test_two_unmapped_binders_one_road_user_does_not_make_the_target_apply(self):
        v = self.gate(WITHOUT_PED, pair_of("disjoint", '(scene [car 110 (m 5), walker]) .notApplicable', '(scene [car 110 Q.zero]) .compliant'),
                      "disjoint", ne_map={})
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_target `{OTHER}` applies at no observation to the road users the entry maps and some other "
                            "road user as `o`, `v`" in d for d in entry_lines(v)), v.details)

    def test_an_empty_map_is_held_to_its_controls(self):
        v = self.gate(IN_JUNCTION, pair_of("cumulative", '(scene [car 110 Q.zero, other 3 105 (m 5)]) .compliant', self.BROKEN), "cumulative",
                      ne_map={})
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_complied `{OTHER}` does not apply to the road users the entry maps and some other road user as "
                            f"`o`, `v` of `{OTHER}`, or is not complied with for every other road user as `o`, `v` of `{OTHER}`" in d for d in entry_lines(v)), v.details)

    def test_broken_names_some_other_road_user(self):
        v = self.gate(IN_JUNCTION, pair_of("cumulative", '(scene [car 110 Q.zero, other 3 105 Q.zero]) .compliant',
                                           '(scene [car 110 (m 5), other 3 105 Q.zero]) .violated'), "cumulative")
        self.assertEqual(v.verdict, "WITNESS_FAIL", v.details)
        self.assertTrue(any(f"in no_effect_1_broken `{OTHER}` is violated for some other road user as `o` of `{OTHER}` at no observation" in d
                            for d in entry_lines(v)), v.details)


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


class PublishedReferrer(unittest.TestCase):
    """A referring node already published when its cited law's node set changes: rechecked whenever
    acceptance is revalidated, returned to its plan uncharged with the coverage reason and withdrawn
    from the published view until it is planned, coded and accepted again; an inherited one is never
    so returned, since a continuation that plans its cited law again refuses to start without its law."""
    C1, D1 = "L_C", "L_D"

    def world(self, cited_again: list, referrer=None) -> World:
        """L-B's B1 is coded in iteration 2 on L-A's one node A1. L-C composes a case A1 does not
        declare (its plan is returned twice first), so L-A goes back to its planner in iteration 3 and
        is planned again in iteration 4 with `cited_again`; a returned L-B is planned with `referrer`."""
        w = World({"L-A": "shall a.", "L-B": B_TEXT, "L-C": "shall c.", "L-D": "shall d."})
        w.plans = {"L-A": [node(A1, "shall a.", "L-A")], ("L-B", 1): [referring(A1)], "L-B": [referrer or referring(A1)],
                   "L-C": [node(self.C1, "shall c.", "L-C", compositions=[A1])], ("L-A", 4): cited_again,
                   "L-D": [node(self.D1, "shall d.", "L-D", compositions=[B1])]}
        w.validate[(self.C1, 1)] = ("return", ["scripted plan defect"])
        w.validate[(self.C1, 2)] = ("return", ["scripted plan defect"])
        w.validate[(self.C1, 3)] = ("return", [validate_a.missing_case(self.C1, A1, "crossing")])
        return w

    def drive(self, f, iterations: int = 8, **over):
        from harness.store.ledger import Ledger
        returned, real = [], Ledger.return_uncharged

        def return_uncharged(led, law, why):
            returned.append((law, list(why)))
            real(led, law, why)
        with mock.patch.object(Ledger, "return_uncharged", return_uncharged):
            out = f.drive(1, **{"label_deferred": True, "plan_attempts": 5, "max_iterations": iterations, **over})
        return out, f.state(), returned

    def meanwhile(self) -> dict:
        """Every view of the committed run through which the old B1, or a record composing it, could
        take part in a verdict: the published records (`Run.all_nodes`), the availability rule for a
        node of another law (`Run.provider_code`, `Run.usable_nodes`), the library a rule-set operator
        ranges over (`integrate.set_library`), the registry every library build, gate and label monitor
        registers (`index_sync.registered`: the files on disk less the fenced records), the laws the
        label check may run or accept (`loop.label_ready`, `loop.own_generated`), L-B's ledger state and
        the fences."""
        from harness.lean import index_sync
        from harness.store.ledger import Ledger
        run = loop.Run.load("r")
        led = Ledger(run.ledger_file, [], 5)
        run.law_entries = led.entries
        return {"published": sorted(run.all_nodes()), "code": {i: run.provider_code(i, "L-X") for i in (B1, self.D1)},
                "usable": sorted(run.usable_nodes("L-X")), "set_library": integrate.set_library(run),
                "registered": index_sync.registered()[0], "label_ready": sorted(loop.label_ready(run, led)),
                "generated": {l: loop.own_generated(run, led, l) for l in ("L-B", "L-D")}, "state": led.entries["L-B"].state,
                "fenced": {i: (x["reason"], x.get("provider")) for i, x in run.fenced.items()}}

    def test_a_cited_law_that_gains_a_usable_node_returns_the_published_referrer(self):
        w = self.world([node(A1, "shall a.", "L-A"), node(A2, "shall a.", "L-A")], referring(A1, A2))
        with Fixture(w, **SPLIT) as f:
            _out, _st, first = self.drive(f, 4)                   # A2 is published in iteration 4, and B1 returned in it
            seen, admitted_then = self.meanwhile(), collections.Counter(w.admitted)
            out, st, returned = self.drive(f)
            snap = json.loads((paths.RESULTS / "r" / "state.json").read_text())
        returned = first + returned
        led = {e["law"]: e for e in st["ledger"]}
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual(sorted(calls(w, "code")), [(A1, 1), (A2, 4), (B1, 2), (B1, 5), (self.C1, 4), (self.D1, 4)])
        self.assertEqual([r for r in returned if r[0] == "L-B"], [("L-B", [
            f"`{B1}` cites `L-A` on span r1: the law `L-A` it cites now has the nodes ['{A1}', '{A2}'], of which the record disposes "
            f"of ['{A1}']; plan the law again, disposing of every node of it on that span; no attempt counted"])])
        # meanwhile, B1 and what composes it take part in no verdict: withdrawn, waiting, fenced out of every registry
        self.assertEqual(seen, {"published": [A1, A2, self.C1, self.D1], "code": {B1: "replanning", self.D1: f"via:{B1}:replanning"},
                                "usable": [A1, A2, self.C1], "set_library": [A1, A2, self.C1], "registered": [A1, A2, self.C1],
                                "label_ready": ["L-A", "L-C"], "generated": {"L-B": False, "L-D": False}, "state": "returned",
                                "fenced": {self.D1: ("dependency", B1)}})
        self.assertEqual(admitted_then[self.D1], 0)                             # no gate ran on its caller while it waited
        self.assertEqual(led["L-B"]["attempts"], 0)
        self.assertEqual([e["rule"] for e in st["accepted_nodes"][B1]["no_effect"]], [A1, A2])    # planned again, accepted again
        self.assertEqual((st["fenced"], [(h["id"], h["provider"], h["lifted"]) for h in snap["fence_history"]]),
                         ({}, [(self.D1, B1, "every record it calls or composes is usable again")]))   # its caller waited, then was gated again
        self.assertEqual(w.admitted[self.D1], 1)

    def test_an_accepted_referrer_loses_its_acceptance_until_it_is_accepted_again(self):
        w = self.world([node(A1, "shall a.", "L-A"), node(A2, "shall a.", "L-A")], referring(A1, A2))
        with Fixture(w) as f:                                         # no split: a law is accepted once label-ready
            _out, st2, _r = self.drive(f, 2, label_deferred=False)
            _out, st3, _r = self.drive(f, 3, label_deferred=False)
            _out, _st, returned = self.drive(f, 4, label_deferred=False)
            seen = self.meanwhile()
            out, st, _r = self.drive(f, label_deferred=False)
        led2, led3, led = ({e["law"]: e for e in x["ledger"]} for x in (st2, st3, st))
        self.assertEqual(led2["L-B"]["state"], "accepted")                     # accepted on B1 as first planned
        self.assertEqual((led3["L-B"]["state"], led3["L-D"]["state"]), ("planned", "planned"))     # L-A is planned again then
        self.assertEqual([r[0] for r in returned if r[0] == "L-B"], ["L-B"])
        self.assertEqual((seen["state"], seen["code"][B1], seen["published"].count(B1), seen["registered"].count(B1)),
                         ("returned", "replanning", 0, 0))
        self.assertEqual(out, ["complete"])
        self.assertEqual({l: (e["state"], e["attempts"]) for l, e in led.items() if l in ("L-B", "L-D")},
                         {"L-B": ("accepted", 0), "L-D": ("accepted", 0)})
        self.assertEqual([e["rule"] for e in st["accepted_nodes"][B1]["no_effect"]], [A1, A2])

    def test_a_cited_law_planned_again_on_the_same_nodes_returns_nothing(self):
        w = self.world([node(A1, "shall a.", "L-A")])
        with Fixture(w, **SPLIT) as f:
            out, st, returned = self.drive(f)
            self.assertEqual(sorted(calls(w, "plan")), [("L-A,L-B,L-C,L-D", 1), ("L-A,L-C", 4), ("L-C", 2), ("L-C", 3)])
            rule = paths.LIBRARY / nodeid.rule_path(A1)
            rule.write_text(rule.read_text() + "-- recoded\n")            # its code changes, its record and its node set do not
            before = collections.Counter(w.admitted)
            again, st2, returned2 = self.drive(f)
        self.assertEqual((out, again), (["awaiting_labels"], ["awaiting_labels"]))
        self.assertEqual([r for r in returned + returned2 if r[0] == "L-B"], [])
        self.assertEqual([i for i, _it in calls(w, "code")].count(B1), 1)
        self.assertGreaterEqual((collections.Counter(w.admitted) - before)[B1], 1)   # the relevance recheck gates it again
        self.assertEqual((st2["fenced"], {e["law"]: e["attempts"] for e in st2["ledger"]}["L-B"]), ({}, 0))

    def test_a_cited_law_that_loses_a_node_returns_the_published_referrer(self):
        w = World({"L-A": "shall a.", "L-B": B_TEXT})
        w.plans = {"L-A": [node(A1, "shall a.", "L-A"), node(A2, "shall a.", "L-A")], ("L-B", 1): [referring(A1, A2)], "L-B": [referring(A1)]}
        with Fixture(w, **SPLIT) as f:
            self.assertEqual(f.drive(1, label_deferred=True, max_iterations=4), ["awaiting_labels"])
            withdraw_committed(A2, "L-A", [A1])                     # a label repair's re-plan of L-A, committed, left A2 out
            _out, _st, first = self.drive(f, 2)                   # at the launch, before any iteration: returned
            seen = self.meanwhile()
            out, st, returned = self.drive(f)
        returned = first + returned
        self.assertEqual(out, ["awaiting_labels"])
        self.assertEqual([r for r in returned if r[0] == "L-B"], [("L-B", [
            f"`{B1}` cites `L-A` on span r1: the law `L-A` it cites now has the nodes ['{A1}'], of which the record disposes of "
            f"['{A1}'] (and names ['{A2}'], which it no longer lists); plan the law again, disposing of every node of it on that span; "
            "no attempt counted"])])
        self.assertEqual((seen["published"], seen["code"][B1], seen["registered"], seen["label_ready"], seen["state"]),
                         ([A1], "replanning", [A1], ["L-A"], "returned"))
        self.assertEqual(({e["law"]: e["attempts"] for e in st["ledger"]}["L-B"], [e["rule"] for e in st["accepted_nodes"][B1]["no_effect"]]),
                         (0, [A1]))

    def test_an_inherited_referrer_whose_cited_law_is_planned_again_needs_its_own_law(self):
        from scripts.subset_laws import subset
        w = World({"L-A": "shall a.", "L-B": B_TEXT})
        w.plans = {"L-A": [node(A1, "shall a.", "L-A")], "L-B": [referring(A1)]}
        with Fixture(w) as f:
            self.assertEqual(f.drive(1, run_id="A", max_iterations=4), ["complete"])
            corpus_file = f.root / "corpus" / "laws.jsonl"
            w.plans = {"L-A": [node(A1, "shall a.", "L-A"), node(A2, "shall a.", "L-A")], "L-B": [referring(A1, A2)]}
            with self.assertRaises(SystemExit) as refused:
                loop.run_loop(f.options(run_id="B", base_run="A", laws=subset("B", corpus_file, ["L-A"]), max_iterations=4))
            self.assertEqual(f.drive(1, run_id="C", base_run="A", laws=subset("C", corpus_file, ["L-A", "L-B"]), max_iterations=4),
                             ["complete"])
            c = json.loads((paths.RESULTS / "C" / "state.json").read_text())
        self.assertIn(f"node(s) ['{B1}'] compose a node of a law this run plans again", str(refused.exception))
        self.assertIn("list their laws too", str(refused.exception))
        self.assertEqual([e["rule"] for e in c["accepted_nodes"][B1]["no_effect"]], [A1, A2])


def withdraw_committed(nid: str, law: str, plan: list[str]) -> None:
    """The run `r` as a committed candidate leaves it after withdrawing `nid` from `law`, whose plan
    is now `plan`: the record and its two files gone, the snapshot and its projections agreeing."""
    rd = paths.RESULTS / "r"
    snap = json.loads((rd / "state.json").read_text())
    del snap["accepted_nodes"][nid]
    for e in snap["ledger"]:
        if e["law"] == law:
            e["nodes"] = list(plan)
    (rd / "state.json").write_text(json.dumps(snap))
    (rd / "ledger.jsonl").write_text("".join(json.dumps(e) + "\n" for e in snap["ledger"]))
    (rd / "accepted_nodes.jsonl").write_text("".join(json.dumps(r) + "\n" for r in snap["accepted_nodes"].values()))
    for rel in (nodeid.rule_path(nid), nodeid.witness_path(nid)):
        (paths.LIBRARY / rel).unlink()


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

    def test_the_gloss_and_the_repair_context_read_an_unmapped_binder(self):
        two = {**self.PROVIDER, "binders": [{"name": "o", "class_elements": ["ru.motor_vehicle"]}, {"name": "v", "class_elements": ["ru.motor_vehicle"]}]}
        words = ("its `o` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder "
                 "binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it "
                 "and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such "
                 "road user comply, not one alone")
        run = mock.Mock(all_concepts=lambda: {}, reading_file=Path("/nonexistent"))
        with mock.patch.object(validate_phase, "glosses_of", lambda *a, **k: {}):
            g = validate_phase.glosses_for(Node(record((("r1", "cumulative"),))), None, run, {TARGET: two})[TARGET]
            full = validate_phase.glosses_for(Node(record((("r1", "cumulative"),))), None, run, {TARGET: self.PROVIDER})[TARGET]
        self.assertIn(f"binding its `v` to this rule's `v`, {words}: no call of it", g)
        self.assertNotIn("not mapped", full)
        self.assertNotIn(".md", g)
        from scripts.tests.test_plan_records import world
        law = corpus.Law(NODE.replace("_", "-"), "", "a vehicle within the junction shall stand except as otherwise provided and as provided", "")
        with world((law,)) as w:
            w.accepted = {TARGET: two}
            block = plan.repair_context(w.run, Node(record()), law, [Node(record())])
        self.assertIn(f"marks `{TARGET}` no_effect (disjoint: w; no formula reads it; {words})", block)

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
