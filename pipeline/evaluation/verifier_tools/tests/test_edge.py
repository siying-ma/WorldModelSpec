"""The verifier's join without the trace's edges (`skip_edge_truncated`), on hand-built monitor lines.

    DELIVERED=<package> python3 -B -m unittest -v tests/test_edge.py

Only the package's Python is read; nothing is built or monitored.
"""
from __future__ import annotations

import os
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
DELIVERED = Path(os.environ.get("DELIVERED", HERE.parent.parent / "verifier" / "demo39")).resolve()
sys.path.insert(0, str(DELIVERED))
from traffic_verifier import core  # noqa: E402

RULE = "R"
EGO = {"ego": 1}
TRUNC = ["window_truncated:prim_heading_change"]


def seg(a, b, verdict, reasons=()):
    return {"from": a, "to": b, "verdict": verdict, "reasons": list(reasons)}


def lines(segments):
    """The monitor's lines for one grounding of `RULE` with these stretches (`--json --segments`)."""
    episode = core._join(s["verdict"] for s in segments)
    unknowns = {r: 1 for s in segments if s["verdict"] == "unknown" for r in s["reasons"]}
    return [
        {"kind": "rule", "rule": RULE, "support": "supported", "absent": []},
        {"kind": "grounding", "rule": RULE, "grounding": EGO, "episode": {"verdict": episode},
         "timeline": [{"from": s["from"], "to": s["to"], "verdict": s["verdict"]} for s in segments],
         "unknowns": unknowns},
        {"kind": "segments", "rule": RULE, "grounding": EGO, "segments": segments},
    ]


def grounding(segments, skip=True):
    return core._rule_report(RULE, lines(segments), skip)["groundings"][0]


class EdgeJoin(unittest.TestCase):
    def test_on_by_default(self):
        g = core._rule_report(RULE, lines([seg(0, 9800, "unknown", TRUNC), seg(9900, 19000, "not_applicable")]))["groundings"][0]
        self.assertEqual(g["verdict"], "not_applicable")
        self.assertEqual(g["edge_truncated_ms"], [[0, 9800]])

    def test_off_every_observation_joins(self):
        g = grounding([seg(0, 9800, "unknown", TRUNC), seg(9900, 19000, "not_applicable")], skip=False)
        self.assertEqual(g["verdict"], "unknown")
        self.assertNotIn("edge_truncated_ms", g)

    def test_a_stretch_cut_by_the_start_is_left_out(self):
        g = grounding([seg(0, 9800, "unknown", TRUNC), seg(9900, 19000, "not_applicable")])
        self.assertEqual(g["verdict"], "not_applicable")
        self.assertEqual(g["edge_truncated_ms"], [[0, 9800]])
        self.assertEqual(g["span_ms"], [0, 19000])
        self.assertEqual(g["unknown_reasons"], [])

    def test_consecutive_stretches_left_out_are_one(self):
        g = grounding([seg(0, 0, "unknown", ["window_truncated:rises"]), seg(100, 9900, "unknown", TRUNC),
                       seg(10000, 10800, "not_applicable")])
        self.assertEqual(g["edge_truncated_ms"], [[0, 9900]])
        self.assertEqual(g["verdict"], "not_applicable")

    def test_a_stretch_cut_by_the_end_is_left_out(self):
        g = grounding([seg(0, 5000, "compliant"), seg(5100, 9000, "unknown", ["window_truncated:within"])])
        self.assertEqual(g["verdict"], "compliant")
        self.assertEqual(g["edge_truncated_ms"], [[5100, 9000]])

    def test_a_violation_is_never_left_out(self):
        g = grounding([seg(0, 4000, "unknown", TRUNC), seg(4100, 4500, "violated"), seg(4600, 9000, "compliant")])
        self.assertEqual(g["verdict"], "violated")
        self.assertEqual(g["violated_ms"], [[4100, 4500]])

    def test_a_stretch_unknown_for_another_reason_too_is_kept(self):
        g = grounding([seg(0, 9800, "unknown", TRUNC + ["absent_atom:kin_position"]), seg(9900, 19000, "not_applicable")])
        self.assertEqual(g["verdict"], "unknown")
        self.assertEqual(g["edge_truncated_ms"], [])
        self.assertEqual(g["unknown_reasons"], ["absent_atom:kin_position", "window_truncated:prim_heading_change"])

    def test_other_unknowns_keep_only_their_own_reasons(self):
        g = grounding([seg(0, 9800, "unknown", TRUNC), seg(9900, 12000, "unknown", ["absent_atom:sig_hand_signal"]),
                       seg(12100, 19000, "compliant")])
        self.assertEqual(g["verdict"], "unknown")
        self.assertEqual(g["unknown_reasons"], ["absent_atom:sig_hand_signal"])

    def test_a_grounding_the_rule_cannot_read_anywhere_keeps_its_unknown(self):
        g = grounding([seg(0, 9000, "unknown", TRUNC)])
        self.assertEqual(g["verdict"], "unknown")
        self.assertEqual(g["unknown_reasons"], TRUNC)
        self.assertEqual(g["edge_truncated_ms"], [[0, 9000]])

    def test_the_rule_and_law_join_the_groundings_as_before(self):
        rep = core._rule_report(RULE, lines([seg(0, 9800, "unknown", TRUNC), seg(9900, 19000, "compliant")]), True)
        self.assertEqual(rep["verdict"], "compliant")


if __name__ == "__main__":
    unittest.main()
