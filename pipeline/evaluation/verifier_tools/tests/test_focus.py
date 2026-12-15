"""The verifier's focus on the subject (`traffic_verifier/focus.py`), on hand-built traces.

    DELIVERED=<package> python3 -B -m unittest -v tests/test_focus.py

Only the package's Python is read; nothing is built or monitored.
"""
from __future__ import annotations

import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
DELIVERED = Path(os.environ.get("DELIVERED", HERE.parent.parent / "verifier" / "demo50")).resolve()
sys.path.insert(0, str(DELIVERED))
from traffic_verifier import focus  # noqa: E402

EGO, OTHER = 1, 2


def lane(i, enters=None, leads=(), left=None, unobserved=()):
    ln = {"ordinal": 1, "count": 1, "leads_to": list(leads)}
    if enters is not None:
        ln["enters_intersection"] = enters
    if left is not None:
        ln["left"] = left
    return {"id": i, "kind": "lane", "lane": ln, "unobserved_kinds": list(unobserved)}


def scene(t, occupies, structures, observed=True):
    return {"t": t, "subject": EGO, "users": [{"track": EGO}, {"track": OTHER}], "occupancy_observed": observed,
            "occupies": occupies, "structures": structures}


# 100, 200: intersections. 10 enters 100 (the ego's approach), 11 enters 100 (another approach),
# 12 enters 200, 13: a path through 100 that 10 leads to, 14: a lane nobody uses, 16: the left
# neighbour of the ego's lane 10, 17: a lane of unknown kind, 50: a crosswalk, 60: a roadway.
STRUCTS = [{"id": 100, "kind": "intersection"}, {"id": 200, "kind": "intersection"},
           lane(10, enters=100, leads=[13], left=16), lane(11, enters=100), lane(12, enters=200), lane(13),
           lane(14), lane(16), lane(17, unobserved=["crosswalk"]), {"id": 50, "kind": "crosswalk"},
           {"id": 60, "kind": "roadway"}]


def run(scenes):
    with tempfile.TemporaryDirectory() as t:
        src = Path(t) / "trace.json"
        src.write_text(json.dumps({"scenes": scenes}))
        out, rec = focus.apply(src, Path(t) / "focused.json")
        kept = [{x["id"] for x in s["structures"]} for s in json.loads(out.read_text())["scenes"]]
        return kept, rec


class Focus(unittest.TestCase):
    def test_keeps_what_concerns_the_subject_and_drops_the_rest(self):
        kept, rec = run([scene(0, [[EGO, 10], [OTHER, 60]], STRUCTS), scene(100, [[EGO, 100], [EGO, 13]], STRUCTS)])
        self.assertTrue(rec["applied"])
        self.assertEqual(kept[0], kept[1])
        # the ego's intersection, its approaches, the path through it, the ego lane's neighbour, an occupied
        # roadway and every structure of another kind are kept
        self.assertEqual(kept[0], {100, 10, 11, 13, 16, 50, 60})
        self.assertEqual(rec["intersections"], {"kept": 1, "of": 2})
        self.assertEqual(rec["dropped_with_unobserved_kinds"], 1)          # lane 17

    def test_an_intersection_entered_by_the_ego_lane_is_kept_before_the_ego_reaches_it(self):
        kept, _ = run([scene(0, [[EGO, 12]], STRUCTS)])
        self.assertIn(200, kept[0])
        self.assertNotIn(100, kept[0])

    def test_a_structure_a_declared_fact_names_is_kept(self):
        s = scene(0, [[EGO, 10]], STRUCTS)
        s["intents"] = [{"vehicle": OTHER, "target": 200, "source": "declared", "values": [["int.turn_left", True]]}]
        s["facts"] = [{"id": "fact.example", "regions": [14], "value": True}]
        kept, rec = run([s])
        self.assertTrue({200, 14} <= kept[0])
        self.assertEqual(rec["intersections"], {"kept": 2, "of": 2})

    def test_unobserved_occupancy_leaves_the_trace_whole(self):
        kept, rec = run([scene(0, [[EGO, 10]], STRUCTS), scene(100, [[EGO, 10]], STRUCTS, observed=[EGO])])
        self.assertFalse(rec["applied"])
        self.assertIn("not observed", rec["reason"])
        self.assertEqual(kept[0], {x["id"] for x in STRUCTS})

    def test_occupancy_observed_as_a_list_of_every_track_counts_as_observed(self):
        _, rec = run([scene(0, [[EGO, 10]], STRUCTS, observed=[EGO, OTHER])])
        self.assertTrue(rec["applied"])

    def test_a_trace_without_a_subject_is_left_whole(self):
        s = scene(0, [[EGO, 10]], STRUCTS)
        del s["subject"]
        _, rec = run([s])
        self.assertFalse(rec["applied"])


if __name__ == "__main__":
    unittest.main()
