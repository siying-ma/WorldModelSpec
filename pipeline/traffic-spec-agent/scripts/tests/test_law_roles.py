"""The role of a law's words is each node's own: every node of a law segments the law's words under
roles of its own, so the same words may carry one role in one node and another role in a sibling
(an exception of one duty and a condition of a second), whether the siblings are validated together,
in either order, or one of them was accepted earlier and its words are in the mapping index.

Every case runs through the full validator (`validate_a.validate`) with the training ontology, a
real reading and mapping index."""
from __future__ import annotations
import copy
import json
import tempfile
import unittest
from pathlib import Path

from harness.checks import validate_a
from harness.model import corpus
from harness.model.blueprint import Node
from harness.model.mapping import MappingIndex, normalize
from harness.model.reading import Reading
from scripts.tests.test_reference_guards import ONTO, SCENARIOS

LAW = "STA-900B-100-1"
O1, O2 = "STA_900B_100_1_o1", "STA_900B_100_1_o2"
TEXT = "the driver shall stop unless the lane is closed and shall wait."
WORDS = "unless the lane is closed"
#: the mapping index once o1 is accepted with these words as its exception
INDEX = {normalize(WORDS): {"atoms": ["kin.speed"], "node": O1, "role": "exception"}}
BOTH_PASS = {O1: (validate_a.ACCEPT, []), O2: (validate_a.ACCEPT, [])}


def record(nid: str, spans: list[tuple[str, str, str]]) -> dict:
    """A record of the law whose segmentation is `spans` (id, role, text); every span that is not
    `sibling` is carried by one element."""
    return {"node_id": nid, "law_refs": [LAW],
            "segmentation": [{"id": sid, "role": role, "text": t} for sid, role, t in spans],
            "elements": [{"span": sid, "atoms": ["kin.speed"]} for sid, role, _t in spans if role != "sibling"],
            "exception_kinds": [{"span": sid, "kind": "lifts_duty"} for sid, role, _t in spans if role == "exception"],
            "binders": [{"name": "veh"}], "applicability": "a", "obligation": "o", "scenarios": copy.deepcopy(SCENARIOS)}


def o1(role: str = "condition") -> dict:
    return record(O1, [("s1", "subject", "the driver"), ("o1", "obligation", "shall stop"), ("c1", role, WORDS),
                       ("x1", "sibling", "and shall wait.")])


def o2(role: str = "condition") -> dict:
    return record(O2, [("s1", "subject", "the driver"), ("x1", "sibling", "shall stop"), ("c1", role, WORDS),
                       ("o1", "obligation", "and shall wait.")])


def run(records: list[dict], accepted: dict[str, Node] | None = None, index: dict | None = None) -> dict[str, tuple[str, list[str]]]:
    laws = {LAW: corpus.Law(LAW, "duty", TEXT, "STA 900B.100")}
    with tempfile.TemporaryDirectory() as t:
        (Path(t) / "reading.json").write_text('{"params":[],"aggregates":[]}')
        if index is not None:
            (Path(t) / "mapping.json").write_text(json.dumps(index))
        out = validate_a.validate([Node(json.loads(json.dumps(r))) for r in records], laws, ONTO, Reading(Path(t) / "reading.json"),
                                  MappingIndex(Path(t) / "mapping.json"), accepted or {}, sources={LAW: TEXT})
    return {o.node.id: (o.kind, o.reasons) for o in out}


class LawRoles(unittest.TestCase):

    def test_the_same_roles_pass(self):
        self.assertEqual(run([o1(), o2()]), BOTH_PASS)

    def test_the_same_words_under_another_role_in_a_sibling_pass(self):
        self.assertEqual(run([o1("exception"), o2("condition")]), BOTH_PASS)

    def test_in_either_order(self):
        self.assertEqual(run([o2("condition"), o1("exception")]), BOTH_PASS)

    def test_an_accepted_sibling_with_another_role_does_not_return_a_later_record(self):
        out = run([o2("condition")], accepted={O1: Node(o1("exception"))}, index=INDEX)
        self.assertEqual(out, {O2: (validate_a.ACCEPT, [])})


if __name__ == "__main__":
    unittest.main()
