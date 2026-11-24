"""A composed binder whose class requires the subject applies only to the ego: mapped onto a road
user of the composing node other than its subject, the composed rule is never engaged for it and the
read is constant, so the composition is returned (`validate_a.check_compositions`). Mapped onto the
subject it passes, and a composed binder without the subject element is not checked here, nor is a
composing node with no subject binder."""
import unittest

from harness.checks import validate_a
from harness.model.blueprint import Node

AGG = "ru.aggregate=DEF-TEST-1::vehicle"
SUBJ = "ru.subject"


def node(nid, binders, compositions=(), subject=None):
    raw = {"node_id": nid, "law_refs": ["TEST-SC-1"], "segmentation": [],
           "binders": [{"name": n, "class_elements": ce} for n, ce in binders], "compositions": list(compositions)}
    if subject is not None:
        raw["subject"] = subject
    return Node(raw)


def composes(binders, target, mapping, as_="compliance", case=None, subject=None):
    c = {"span": "r", "rule": target, "map": mapping, "as": as_}
    if case:
        c.update({"case": case, "reads": "case"})
    return node("SRC", binders, [c], subject)


class SubjectComposition(unittest.TestCase):

    def setUp(self):
        self.known = {"T_EGO": node("T_EGO", [("v", [AGG, SUBJ])]),
                      "T_CASE": Node({"node_id": "T_CASE", "law_refs": ["TEST-SC-2"], "segmentation": [],
                                      "binders": [{"name": "v", "class_elements": [AGG, SUBJ]}],
                                      "cases": [{"name": "cleared", "kind": "excuses", "span": "s", "situation": "x"}]}),
                      "T_ANY": node("T_ANY", [("v", [AGG])])}

    def errors(self, n):
        return validate_a.check_compositions(n, {**self.known, n.id: n})

    def test_a_subject_binder_onto_a_quantified_road_user_is_returned(self):
        got = self.errors(composes([("v", [AGG, SUBJ])], "T_EGO", {"v": "u"}))
        self.assertEqual(len(got), 1, got)
        for words in ("`T_EGO`", "`ru.subject`", "onto `u`", "never engaged", "constant", "Map the binder onto the subject"):
            self.assertIn(words, got[0])

    def test_a_subject_binder_onto_another_binder_is_returned(self):
        got = self.errors(composes([("v", [AGG, SUBJ]), ("w", [AGG])], "T_EGO", {"v": "w"}))
        self.assertEqual(len(got), 1, got)
        self.assertIn("a binder of this node other than its subject", got[0])

    def test_every_execution_kind_and_a_case_is_checked(self):
        for kind in ("compliance", "exception", "condition"):
            self.assertEqual(len(self.errors(composes([("v", [AGG, SUBJ])], "T_EGO", {"v": "u"}, kind))), 1, kind)
        # an unless with no scoped span is returned for that too; the subject map is returned apart
        got = [e for e in self.errors(composes([("v", [AGG, SUBJ])], "T_EGO", {"v": "u"}, "unless")) if "never engaged" in e]
        self.assertEqual(len(got), 1, got)
        got = [e for e in self.errors(composes([("v", [AGG, SUBJ])], "T_CASE", {"v": "u"}, "condition", case="cleared"))
               if "never engaged" in e]
        self.assertEqual(len(got), 1, got)
        self.assertIn("case `cleared`", got[0])

    def test_a_subject_binder_onto_the_subject_passes(self):
        self.assertEqual(self.errors(composes([("v", [AGG, SUBJ])], "T_EGO", {"v": "v"})), [])
        # the subject entry states the subject element
        self.assertEqual(self.errors(composes([("v", [AGG])], "T_EGO", {"v": "v"},
                                              subject={"binder": "v", "class_elements": [AGG, SUBJ]})), [])

    def test_a_binder_without_the_subject_element_is_unaffected(self):
        self.assertEqual(self.errors(composes([("v", [AGG, SUBJ])], "T_ANY", {"v": "u"})), [])
        self.assertEqual(self.errors(composes([("v", [AGG, SUBJ]), ("w", [AGG])], "T_ANY", {"v": "w"})), [])

    def test_a_composer_with_no_subject_binder_is_not_decided(self):
        # its binders may be bound to the ego in some grounding, so the read is not constant
        self.assertEqual(self.errors(composes([("v", [AGG])], "T_EGO", {"v": "u"})), [])


if __name__ == "__main__":
    unittest.main()
