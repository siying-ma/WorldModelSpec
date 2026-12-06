"""Copies, explicit dependencies, parameter meanings and capture-free reuse."""
import copy
import unittest

from harness.checks import reuse
from harness.lean.render_formula import canonical
from scripts.diagnostics.dependency_reuse import audit


def atom(name, *variables):
    return {"atom": name, "args": [{"var": v} for v in variables], "params": []}


def concept(body, params=(), args=("a",), cid="drv.motion.observed"):
    return {"id": cid, "kind": "formula", "args": [{"name": a, "sort": "track"} for a in args],
            "params": [{"name": p, "unit": "m/s"} for p in params], "body": body}


def rule(rid, obligation, applicability="tt", cases=()):
    return {"id": rid, "binders": [{"name": "ego", "cls": "tt"}],
            "applicability": applicability, "obligation": obligation, "cases": list(cases)}


class ConceptReuse(unittest.TestCase):
    def setUp(self):
        self.body = {"and": [atom("observed_a", "a"), {"not": atom("observed_b", "a")}]}
        self.rec = concept(self.body)
        self.catalogue = {self.rec["id"]: self.rec}

    def test_copy_with_renamed_argument_is_rejected(self):
        tree = {"eventually": {"and": [atom("observed_a", "ego"), {"not": atom("observed_b", "ego")}]}}
        got = reuse.inline_defects(tree, self.catalogue)
        self.assertEqual(len(got), 1)
        self.assertIn("eventually", got[0])
        self.assertIn(self.rec["id"], got[0])

    def test_explicit_call_is_opaque_even_when_a_parameter_contains_a_copy(self):
        call = {"derived": self.rec["id"].replace(".", "_"), "args": [{"var": "ego"}],
                "params": [{"since_rise": self.body}]}
        self.assertEqual(reuse.inline_defects(call, self.catalogue), [])

    def test_same_shape_is_not_enough_to_reinterpret_parameter_meaning(self):
        body = {"cmp": "le", "lhs": {"measure": "kin_speed", "args": [{"var": "a"}]}, "rhs": {"param": "tolerance"}}
        rec = concept(body, params=["tolerance"])
        limit = {"cmp": "le", "lhs": {"measure": "kin_speed", "args": [{"var": "ego"}]}, "rhs": {"param": "p.limit"}}
        catalogue = {rec["id"]: rec}
        self.assertEqual(len(reuse.inline_concepts(limit, catalogue)), 1)
        self.assertEqual(reuse.inline_defects(limit, catalogue), [])
        call = {"derived": rec["id"].replace(".", "_"), "args": [{"var": "ego"}], "params": [{"param": "p.limit"}]}
        self.assertEqual(len(reuse.inline_defects({"and": [call, limit]}, catalogue)), 1)
        call["params"] = [{"param": "p.other"}]
        self.assertEqual(reuse.inline_defects({"and": [call, limit]}, catalogue), [])

    def test_bound_variables_are_alpha_renamed_without_capturing_formals(self):
        body = {"exists_user": "b", "body": atom("related", "a", "b")}
        rec = concept(body)
        valid = {"exists_user": "other", "body": atom("related", "ego", "other")}
        captured = {"exists_user": "other", "body": atom("related", "other", "other")}
        self.assertIsNotNone(reuse.instance(body, valid, rec["args"], []))
        self.assertIsNone(reuse.instance(body, captured, rec["args"], []))

    def test_repeated_formals_must_have_the_same_actual(self):
        self.assertIsNone(reuse.instance(atom("related", "a", "a"), atom("related", "ego", "other"), self.rec["args"], []))

    def test_reordering_formals_does_not_hide_a_reusable_whole_body(self):
        rec = concept({"not": atom("related", "a", "b")}, args=("a", "b"))
        swapped = {"not": atom("related", "b", "a")}
        self.assertNotEqual(canonical(rec["body"], ["a", "b"], []), canonical(swapped, ["a", "b"], []))
        self.assertEqual(len(reuse.inline_defects(swapped, {rec["id"]: rec})), 1)

    def test_literals_and_quantities_keep_their_sorts(self):
        body = atom("classification", "a", "tag")
        args = self.rec["args"] + [{"name": "tag", "sort": "literal", "values": ["permitted"]}]
        valid = atom("classification", "ego")
        valid["args"].append({"lit": "permitted"})
        self.assertIsNotNone(reuse.instance(body, valid, args, []))
        valid["args"][-1] = {"lit": "other"}
        self.assertIsNone(reuse.instance(body, valid, args, []))
        qty = concept({"abs": {"measure": "kin_speed", "args": [{"var": "a"}]}}, cid="drv.motion.magnitude")
        qty["kind"] = "quantity"
        self.assertEqual(len(reuse.inline_defects({"neg": qty["body"]}, {qty["id"]: qty})), 1)

    def test_parameter_substitution_cannot_capture_an_internal_variable(self):
        body = {"exists_user": "b", "body": {"cmp": "lt", "lhs": {"measure": "gap", "args": [{"var": "a"}, {"var": "b"}]},
                                               "rhs": {"param": "bound"}}}
        target = copy.deepcopy(body)
        target["body"]["rhs"] = {"measure": "kin_speed", "args": [{"var": "b"}]}
        self.assertIsNone(reuse.instance(body, target, self.rec["args"], [{"name": "bound"}]))

    def test_superseded_fenced_and_atomic_wrappers_are_not_rejected(self):
        self.assertEqual(reuse.inline_defects(self.body, self.catalogue, exclude={self.rec["id"]}), [])
        self.assertEqual(reuse.inline_defects(self.body, {self.rec["id"]: {**self.rec, "fenced": True}}), [])
        atomic = concept(atom("observed_a", "a"))
        self.assertEqual(reuse.inline_defects(atom("observed_a", "ego"), {atomic["id"]: atomic}), [])


class DependencyAudit(unittest.TestCase):
    def test_case_and_binder_dependencies_enter_proof_order(self):
        c = concept({"not": atom("observed", "a")})
        call = {"derived": c["id"].replace(".", "_"), "args": [{"var": "ego"}], "params": []}
        provider = rule("PROVIDER", "tt")
        reader = rule("READER", "tt", cases=[{"name": "case", "when": {"rule_case": "PROVIDER", "case": "allowed", "map": {"a": "ego"}}, "shown": "tt"}])
        reader["binders"][0]["cls"] = call
        result = audit([c], [provider, reader])
        self.assertEqual(result["missing"], [])
        self.assertEqual(result["counts"]["edges"], 2)
        order = result["proof_order"]
        self.assertLess(order.index("rule:PROVIDER"), order.index("rule:READER"))
        self.assertLess(order.index("concept:" + c["id"]), order.index("rule:READER"))

    def test_missing_and_cycles_cannot_produce_a_proof_order(self):
        a = rule("A", {"rule": "B", "map": {"ego": "ego"}})
        b = rule("B", {"rule_applies": "A", "map": {"ego": "ego"}})
        self.assertTrue(audit([], [a, b])["cycles"])
        result = audit([], [a])
        self.assertIsNone(result["proof_order"])
        self.assertEqual(result["missing"][0]["target"], "rule:B")

    def test_equal_obligations_do_not_make_equal_rules(self):
        self.assertEqual(audit([], [rule("A", "tt"), rule("B", "tt", "ff")])["duplicate_bodies"], [])
        self.assertEqual(len(audit([], [rule("A", "tt"), rule("B", "tt")])["duplicate_bodies"]), 1)

    def test_rule_sets_are_reported_as_requiring_runtime_resolution(self):
        result = audit([], [rule("A", {"lawful": "every", "who": "ego"})])
        self.assertEqual(result["counts"]["rule_set_operators"], 1)

    def test_rule_subformula_copy_is_a_candidate_not_an_invented_dependency(self):
        body = {"and": [atom("feature", "ego"), {"not": atom("other", "ego")}]}
        result = audit([], [rule("A", body), rule("B", {"eventually": body}, "ff")])
        self.assertEqual(result["duplicate_bodies"], [])
        self.assertEqual(result["edges"], [])
        match = result["shared_rule_formulas"][0]
        self.assertEqual((match["owner"], match["provider"], match["part"]), ("rule:B", "A", "obligation"))

    def test_alpha_equivalence_renames_only_the_outer_map_values(self):
        a = {"and": [{"rule": "R", "map": {"provider": "ego"}}, {"lawful": "every", "who": "ego"}]}
        b = {"and": [{"rule": "R", "map": {"provider": "subject"}}, {"lawful": "every", "who": "subject"}]}
        self.assertEqual(canonical(a, ["ego"], []), canonical(b, ["subject"], []))
        b["and"][0]["map"] = {"different_provider_binder": "subject"}
        self.assertNotEqual(canonical(a, ["ego"], []), canonical(b, ["subject"], []))


if __name__ == "__main__":
    unittest.main()
