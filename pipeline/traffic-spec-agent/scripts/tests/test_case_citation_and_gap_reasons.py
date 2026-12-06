"""Two statements a planned record makes explicitly, each returned to its planner when missing:
what an exception, condition or unless composition reads of a rule that declares cases (`reads`: one
of its cases, named in `case`, or the rule as a whole), with every node's cases shown in the library
summary the planner reads; and a gap's reasons (`distinction`, `changes`, and each `nearest` id with
`why` it cannot carry the span), each with content of its own (at least five words, no placeholder,
no repetition of the proposal, the distinction, the id or another `why`), the same reasons a repair's
withdrawal that files a gap is held to."""
import copy
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.checks import validate_a
from harness.model.blueprint import Node
from harness.phases import plan
from harness.store import paths
from harness.store.gaps import GapLedger
from scripts.tests.test_review_routing import ONTO

TARGET = {"node_id": "TST_9_b", "law_refs": ["TST-9-b"], "binders": [{"name": "s", "class_elements": ["ru.motor_vehicle"]}],
          "segmentation": [{"id": "n1", "role": "permission", "text": "may proceed"}],
          "cases": [{"span": "n1", "name": "proceed_after_wait", "kind": "permits", "situation": "s waited | then proceeds"}],
          "permission": True}
PLAIN = {**copy.deepcopy(TARGET), "node_id": "TST_9_c", "law_refs": ["TST-9-c"], "cases": []}


def caller(**comp) -> Node:
    c = {"span": "r1", "rule": "TST_9_b", "map": {"s": "s"}, "as": "exception", **comp}
    return Node({"node_id": "TST_9_a", "law_refs": ["TST-9-a"], "binders": [{"name": "s"}],
                 "segmentation": [{"id": "r1", "role": "reference", "text": "Except as otherwise provided in paragraph (b),"}],
                 "compositions": [c]})


class CaseCitation(unittest.TestCase):
    def defects(self, node, target=TARGET):
        return validate_a.case_citation_defects(node, node.compositions()[0], Node(copy.deepcopy(target)))

    def test_a_rule_with_cases_and_no_statement_is_returned_naming_its_cases(self):
        errs = self.defects(caller())
        self.assertEqual(len(errs), 1)
        self.assertIn("does not state what it reads", errs[0])
        self.assertIn("`proceed_after_wait` (permits)", errs[0])
        for as_ in ("condition", "unless"):
            self.assertEqual(len(self.defects(caller(**{"as": as_}))), 1, as_)

    def test_a_named_case_or_a_whole_rule_reference_passes(self):
        self.assertEqual(self.defects(caller(case="proceed_after_wait")), [])
        self.assertEqual(self.defects(caller(case="proceed_after_wait", reads="case")), [])
        self.assertEqual(self.defects(caller(reads="rule")), [])

    def test_a_whole_rule_reference_is_recorded_as_a_note(self):
        known = {"TST_9_b": Node(copy.deepcopy(TARGET))}
        notes = validate_a.whole_rule_notes(caller(reads="rule"), known)
        self.assertEqual(len(notes), 1)
        self.assertIn("reads `TST_9_b` as a whole", notes[0])
        self.assertEqual(validate_a.whole_rule_notes(caller(case="proceed_after_wait"), known), [])
        self.assertEqual(validate_a.whole_rule_notes(caller(rule="TST_9_c", reads="rule"), {"TST_9_c": Node(copy.deepcopy(PLAIN))}), [])

    def test_contradictory_or_incomplete_statements_are_returned(self):
        self.assertIn("state one of the two", self.defects(caller(reads="rule", case="proceed_after_wait"))[0])
        self.assertIn("names no `case`", self.defects(caller(reads="case"))[0])

    def test_an_undeclared_case_is_routed_to_the_target_as_before(self):
        errs = self.defects(caller(case="no_such_case"))
        m = validate_a.MISSING_CASE.match(errs[0])
        self.assertTrue(m)
        self.assertEqual((m["rule"], m["case"]), ("TST_9_b", "no_such_case"))

    def test_a_rule_without_cases_needs_no_statement(self):
        self.assertEqual(self.defects(caller(rule="TST_9_c"), PLAIN), [])

    def test_a_compliance_states_neither(self):
        self.assertIn("states `reads`", self.defects(caller(**{"as": "compliance", "reads": "rule"}))[0])
        self.assertIn("names a case", self.defects(caller(**{"as": "compliance", "case": "proceed_after_wait"}))[0])
        self.assertEqual(self.defects(caller(**{"as": "compliance"})), [])

    def test_check_compositions_returns_the_unstated_reading(self):
        known = {"TST_9_b": Node(copy.deepcopy(TARGET))}
        errs = validate_a.check_compositions(caller(), known)
        self.assertTrue(any("does not state what it reads" in e for e in errs), errs)
        self.assertFalse(any("does not state what it reads" in e for e in validate_a.check_compositions(caller(reads="rule"), known)))

    def test_the_schema_admits_two_readings(self):
        rec = caller(reads="whole").raw
        errs = validate_a.schema_errors("TST_9_a", rec, {"compositions?": validate_a.NODE_SCHEMA["compositions?"]})
        self.assertTrue(any("compositions[0].reads" in e for e in errs), errs)
        rec = caller(reads="rule").raw
        self.assertEqual(validate_a.schema_errors("TST_9_a", rec, {"compositions?": validate_a.NODE_SCHEMA["compositions?"]}), [])


class LibrarySummaryCases(unittest.TestCase):
    def test_reuse_catalogue_exposes_duty_scope_and_parameters(self):
        accepted = {**copy.deepcopy(TARGET), "params": ["p.bound"], "elements": [],
                    "segmentation": [{"id": "a", "role": "condition", "text": "within the area"},
                                     {"id": "b", "role": "obligation", "text": "keep | clear"}]}
        run = SimpleNamespace(law_entries={}, all_nodes=lambda: {accepted["node_id"]: accepted})
        with mock.patch("harness.store.state.Availability") as av:
            av.return_value.code.return_value = "usable"
            text = plan.library_summary(run)
        self.assertIn("keep \\| clear | within the area | p.bound", text)

    def test_published_and_planned_nodes_show_their_cases(self):
        accepted = {**copy.deepcopy(TARGET), "elements": []}
        pending = {**copy.deepcopy(PLAIN), "node_id": "TST_9_d", "elements": [],
                   "cases": [{"span": "n1", "name": "planned_case", "kind": "permits", "situation": "planned"}]}
        run = SimpleNamespace(law_entries={}, all_nodes=lambda: {"TST_9_b": accepted})
        with mock.patch("harness.store.state.Availability") as av:
            av.return_value.code.return_value = "usable"
            text = plan.library_summary(run, [pending])
        self.assertIn("| cases declared |", text)
        self.assertIn("`proceed_after_wait` (permits): s waited \\| then proceeds", text)
        self.assertIn("`planned_case` (permits): planned", text)
        self.assertEqual(plan.cases_cell(PLAIN), "none")


GAP = {"span": "s1", "kind": "atom", "proposal": "| `ru.tst_thing` | a thing |", "distinction": "road_users",
       "changes": "a road user of the class is owed the duty; without it the rule is not applicable to it",
       "nearest": [{"id": "ru.motor_vehicle", "why": "admits vehicles of every use"},
                   {"id": "ru.aggregate=DEF-TST::vehicle", "why": "the aggregate does not tell the use"}]}
NODE = {"node_id": "TST_1", "law_refs": ["TST-1"], "subject": {"binder": "v", "class_elements": ["ru.motor_vehicle"]},
        "binders": [{"name": "v", "class_elements": ["ru.motor_vehicle"]}],
        "segmentation": [{"id": "s1", "role": "subject", "text": "the driver of a thing"}],
        "elements": [{"span": "s1", "atoms": ["ru.motor_vehicle"], "derived": [], "justification": "j"}],
        "applicability": "a", "obligation": "o", "params": [], "scenarios": [{"name": "forbid", "expected": "violated", "narrative": "n"}]}


class GapReasons(unittest.TestCase):
    def schema(self, gap):
        return validate_a.schema_errors("TST_1", {**copy.deepcopy(NODE), "gaps": [gap]}, validate_a.NODE_SCHEMA)

    def reasons(self, gap):
        return validate_a.gap_reason_defects("TST_1", gap, ONTO, set(), validate_a.formula_constructors())

    def test_a_complete_gap_passes_and_is_filed(self):
        self.assertEqual(self.schema(copy.deepcopy(GAP)), [])
        self.assertEqual(self.reasons(GAP), [])
        errs, gaps = validate_a.check_closed_set(Node({**copy.deepcopy(NODE), "gaps": [copy.deepcopy(GAP)]}), ONTO)
        self.assertEqual((errs, len(gaps)), ([], 1))

    def test_a_gap_without_its_reasons_is_returned_naming_each(self):
        old = {"span": "s1", "kind": "atom", "proposal": "p", "nearest": "ru.motor_vehicle: admits every use"}
        errs = self.schema(old)
        for part in ("gaps[0].distinction", "gaps[0].changes", "gaps[0].nearest"):
            self.assertTrue(any(part in e for e in errs), (part, errs))
        self.assertTrue(self.schema({**GAP, "nearest": []}))
        self.assertTrue(any("one of" in e for e in self.schema({**GAP, "distinction": "a word"})))
        self.assertTrue(any("nearest[0]" in e for e in self.schema({**GAP, "nearest": ["ru.motor_vehicle"]})))

    def test_empty_or_unfounded_reasons_are_returned(self):
        errs = self.reasons({**GAP, "changes": " ", "nearest": [{"id": "ru.motor_vehicle", "why": ""}, {"id": "ru.no_such", "why": "w"},
                                                               {"id": "ru.no_such", "why": "w"}]})
        for part in ("`changes` empty", "`why` of `ru.motor_vehicle`", "`ru.no_such` in `nearest`, which is no id", "twice"):
            self.assertTrue(any(part in e for e in errs), (part, errs))

    def test_an_operator_gap_may_name_a_constructor(self):
        con = sorted(validate_a.formula_constructors())[0]
        self.assertEqual(self.reasons({**GAP, "kind": "operator", "nearest": [{"id": con, "why": "it cannot state the order of events"},
                                                                            {"id": f"Formula.{con}x", "why": "it reads only one instant at a time"}]}),
                         [f"TST_1: gap for span s1 names `Formula.{con}x` in `nearest`, which is no id of the ontology, the concept "
                          "catalogue or the formula language"])

    def test_reasons_without_content_are_returned(self):
        def errs(**over):
            return self.reasons({**copy.deepcopy(GAP), **over})
        for text in ("-", "n/a", "None", "same", "see above", "TBD", " ... ", "?!"):
            self.assertTrue(any("`changes` is a placeholder" in e for e in errs(changes=text)), text)
            self.assertTrue(any("`why` of `ru.motor_vehicle` in `nearest` is a placeholder" in e
                                for e in errs(nearest=[{"id": "ru.motor_vehicle", "why": text}])), text)
        self.assertTrue(any("`changes` states 4 word(s) of its own, fewer than 5" in e for e in errs(changes="the rule applies otherwise")))
        self.assertEqual(errs(changes="the rule applies otherwise here"), [])
        self.assertTrue(any("`why` of `ru.motor_vehicle` in `nearest` states 2 word(s) of its own beside the id" in e
                            for e in errs(nearest=[{"id": "ru.motor_vehicle", "why": "`ru.motor_vehicle` is wrong"}])))
        self.assertTrue(any("states 0 word(s) of its own" in e for e in errs(nearest=[{"id": "ru.motor_vehicle", "why": "ru.motor_vehicle"}])))
        self.assertTrue(any("`changes` repeats the proposal" in e for e in errs(changes="| `ru.tst_thing` | a thing (of all kinds, here) |",
                                                                             proposal="| `ru.tst_thing` | a thing of all kinds here |")))
        self.assertTrue(any("`changes` states 3 word(s)" in e for e in errs(distinction="time_or_order", changes="time or order")))
        why = "the class does not tell the use"
        out = errs(nearest=[{"id": "ru.motor_vehicle", "why": why}, {"id": "ru.aggregate=DEF-TST::vehicle", "why": why.upper() + "."}])
        self.assertEqual(out, ["TST_1: gap for span s1: `why` of `ru.aggregate=DEF-TST::vehicle` in `nearest` is the `why` of "
                               "`ru.motor_vehicle` again: say why this id cannot carry the span"])

    def test_a_gap_withdrawal_is_held_to_the_same_reasons(self):
        con = validate_a.formula_constructors()
        wd = {"span": "s1", "kind": "atom", "missing": "`ru.tst_thing`: a thing of one use", "distinction": "road_users",
              "changes": GAP["changes"], "nearest": [{"id": "ru.motor_vehicle", "why": "admits vehicles of every use"}]}
        self.assertEqual(validate_a.withdraw_reason_defects("TST_1", wd, ONTO, set(), con), [])
        # the earlier shape, `nearest` as "<id>: <the clause that excludes the span>" and no distinction or
        # changes: its nearest is still read, and an atom or operator withdrawal in it is returned
        legacy = {"span": "s1", "kind": "atom", "missing": "`ru.tst_thing`: a thing of one use",
                  "nearest": ["`ru.motor_vehicle`: 'a self-propelled vehicle' admits vehicles of every use"]}
        self.assertEqual(validate_a.withdrawal_gap(legacy)["nearest"],
                         [{"id": "ru.motor_vehicle", "why": "'a self-propelled vehicle' admits vehicles of every use"}])
        self.assertFalse(validate_a.WITHDRAW_LEGACY_SHAPE)
        for kind in ("atom", "operator"):
            out = validate_a.withdraw_reason_defects("TST_1", {**legacy, "kind": kind}, ONTO, set(), con)
            self.assertTrue(any("states `distinction` None" in e for e in out), (kind, out))
            self.assertTrue(any("leaves `changes` empty" in e for e in out), (kind, out))
        for missing in ("distinction", "changes", "nearest"):
            out = validate_a.withdraw_reason_defects("TST_1", {k: v for k, v in wd.items() if k != missing}, ONTO, set(), con)
            self.assertTrue(out, missing)
        for kind in ("plan", "concept"):
            self.assertEqual(validate_a.withdraw_reason_defects("TST_1", {"span": "s1", "kind": kind, "missing": "the concept's contract fails"},
                                                                 ONTO, set(), con), [], kind)
        for bad, part in (({**wd, "nearest": ["ru.motor_vehicle"]}, "leaves `why` of `ru.motor_vehicle` in `nearest` empty"),
                          ({**wd, "nearest": ["ru.motor_vehicle: n/a"]}, "is a placeholder"),
                          ({**wd, "nearest": ["ru.motor_vehicle and st.lane: neither tells the use of the vehicle"]}, "which is no id"),
                          ({**wd, "nearest": []}, "names no nearest id"),
                          ({**wd, "changes": "see above"}, "`changes` is a placeholder"),
                          ({**wd, "distinction": "who"}, "states `distinction` 'who'")):
            out = validate_a.withdraw_reason_defects("TST_1", bad, ONTO, set(), con)
            self.assertTrue(any(part in e for e in out), (part, out))
        self.assertEqual(validate_a.withdraw_reason_defects("TST_1", {"kind": "plan", "missing": "x"}, ONTO, set(), con), [])

    def test_the_ledger_keeps_the_reasons(self):
        with tempfile.TemporaryDirectory() as d, mock.patch.object(GapLedger, "_measure"):
            ledger = GapLedger(Path(d))
            gid = ledger.add({**copy.deepcopy(GAP), "law_refs": ["TST-1"], "span_text": "the driver of a thing"}, "run", 1)
            row = next(r for r in ledger.rows if r["id"] == gid)
        self.assertEqual((row["distinction"], row["changes"], row["nearest"]), (GAP["distinction"], GAP["changes"], GAP["nearest"]))
        self.assertEqual(json.loads(json.dumps(row))["nearest"][0]["id"], "ru.motor_vehicle")


BARE = {"withdraw": {"span": "s2", "kind": "atom", "missing": "a marking of a stop line", "nearest": []}}
STATED = {"withdraw": {"span": "s2", "kind": "atom", "missing": "a marking of a stop line", "distinction": "place", "changes": "a halt beyond an unmarked line is lawful, and beyond a marked line it is forbidden",
                       "nearest": ["st.stop_line: its contract places the line but says nothing of its marking"]}}


class RepairWithdrawals(unittest.TestCase):
    """A node repair's withdrawal of kind `atom` or `operator` is held to the gap's reasons before it
    files a gap: asked once more with the defects, and one that keeps a defect returns the law."""

    def repair(self, answers: list[dict]):
        from scripts.tests.test_operator_decisions import record, LAW, ONTO as ONTO_D
        n = record({"span": "s2", "why": "w"})
        tmp = tempfile.TemporaryDirectory(); self.addCleanup(tmp.cleanup)
        d0 = Path(tmp.name) / "run"
        run = SimpleNamespace(iter=d0, dir=d0, iteration=2, mapping_file=d0 / "mapping.json",
                              opts=SimpleNamespace(dry_run=False, plan_turns=1, plan_effort="low", run_id="t", laws=d0 / "laws.jsonl"),
                              all_nodes=lambda: {}, all_concepts=lambda: {})
        last = d0 / "last"; last.mkdir(parents=True)
        launched = []

        def session_run(prompt, cwd=None, out_dir=None, label="session", **_k):
            launched.append((label, prompt))
            (Path(cwd) / "record.jsonl").write_text(json.dumps(answers[len(launched) - 1]))
            (Path(out_dir) / f"{label}_result.json").write_text(json.dumps({"attempt": 1, "result": {}, "failure": None, "stopped": False}))
            return {}
        with mock.patch.object(plan.session, "run", session_run), mock.patch.object(plan.render, "render", lambda _n, b, **_k: "prompt"), \
                mock.patch.object(plan, "definitions_for", lambda _run, _laws: []):
            d = plan.run_node_repair(run, n, ["r"], last, LAW, [], [], SimpleNamespace(data={"params": []}, params=[], pending_aggregates=False),
                                     ONTO_D)
        return d, launched

    def test_a_withdrawal_without_its_reasons_is_asked_again_then_accepted(self):
        d, launched = self.repair([BARE, STATED])
        self.assertEqual([l for l, _ in launched], ["session", "session_again"])
        self.assertIn("names no nearest id", launched[1][1])
        self.assertIn("names no nearest id", (d / "validation_first.txt").read_text())
        rep = plan.read_repair(d, concept=False)
        self.assertEqual((rep.kind, rep.validation), ("withdrawn", []))

    def test_a_withdrawal_that_keeps_a_defect_is_recorded_with_it(self):
        d, launched = self.repair([BARE, BARE])
        self.assertEqual(len(launched), 2)
        rep = plan.read_repair(d, concept=False)
        self.assertEqual(rep.kind, "withdrawn")
        self.assertTrue(rep.validation and any("names no nearest id" in e for e in rep.validation), rep.validation)

    def test_a_plan_withdrawal_is_not_checked(self):
        d, launched = self.repair([{"withdraw": {"span": "s2", "kind": "plan", "missing": "x"}}])
        self.assertEqual(len(launched), 1)
        self.assertIsNone(plan.read_repair(d, concept=False).validation)

    def test_the_loop_files_no_gap_for_a_defective_withdrawal_and_returns_the_law(self):
        from scripts.tests import test_recovery as R
        w = R.World({"L-33": "shall halt."})
        w.plans = {"L-33": [R.node("L_33", "shall halt.", "L-33")]}
        w.gate[("L_33", 1)] = "CHECK_FAIL"
        w.node_repair[("L_33", 2)] = {"withdraw": {"span": "s1", "kind": "atom", "missing": "an atom", "nearest": []}}
        with R.Fixture(w) as f:
            scripted = plan.run_node_repair

            def defective(run, nrec, *a):
                d = scripted(run, nrec, *a)
                (d / "validation.txt").write_text("L_33: the withdrawal of span s1 names no nearest id: name each with why it cannot carry the span")
                return d
            with mock.patch.object(plan, "run_node_repair", defective):
                f.drive(max_iterations=2)
            st = f.state()
            notes = (paths.RESULTS / "r" / "AUTO_NOTES.md").read_text()
        self.assertEqual(st["gaps"], [])                                        # no gap filed
        self.assertEqual((w.calls[("node_repair", "L_33", 2)], w.calls[("plan", "L-33", 2)]), (1, 1))   # the law went back to its planner
        self.assertIn("`L_33`: the repaired record kept a defect; the law is returned to the planner", notes)
        self.assertIn("names no nearest id", notes)

if __name__ == "__main__":
    unittest.main()
