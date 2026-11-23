"""S sees no field outside its whitelist. A canary is planted, in copies only, in every field S must not see:
each exported rule's narrowing why and residues; every free text of the node records except what the render
reads (node id, law references, compositions, permission, segmentation id and text, narrowing span, kind,
category and abstraction), with every segmentation role, element justification and an extra residue; and
every free text of the reading except what the readings block shows (parameter name, unit and status;
declaration id, meaning and status; aggregate id, included and unresolved), with every parameter's
convention and source. Each fixture law is rendered from the canaried copies: the canary is in no prompt
and no context, and every prompt is byte-identical to the clean one. The positive control plants the
canary in shown fields (a declaration meaning, a narrowing kind) and sees it reach the prompt."""
from __future__ import annotations

import json
import unittest

from scripts.tests.test_s_render import PARITY, SET_LAW, World

CANARY = "CANARY-7f3a91e2"


def plant_text(x, keep):
    """x with every string suffixed with the canary, except where keep(path) holds."""
    def walk(v, path):
        if isinstance(v, dict):
            return {k: walk(w, path + (k,)) for k, w in v.items()}
        if isinstance(v, list):
            return [walk(w, path + (i,)) for i, w in enumerate(v)]
        if isinstance(v, str) and not keep(path):
            return v + " " + CANARY
        return v
    return walk(x, ())


def keep_node(path):
    if path[:1] in (("node_id",), ("law_refs",), ("compositions",), ("permission",), ("rule_sets",)):
        return True
    if path[:1] == ("segmentation",) and len(path) == 3 and path[2] in ("id", "text"):
        return True
    return path[:1] == ("narrowings",) and len(path) == 3 and path[2] in ("span", "kind", "category", "abstraction")


def keep_reading(path):
    if len(path) < 3:
        return False
    sec, field = path[0], path[2]
    return (sec == "params" and field in ("name", "unit", "proposed")) or \
           (sec == "declarations" and field in ("id", "meaning", "proposed")) or \
           (sec == "aggregates" and field in ("id", "included", "unresolved"))


def plant(world):
    """Canary every hidden field of the world's rules, records and reading, in place."""
    for r in world.rules.values():
        for n in r.get("narrowings") or []:
            n["why"] = n.get("why", "") + " " + CANARY
        r["residues"] = [str(w) + " " + CANARY for w in r.get("residues") or []] + [CANARY]
    nodes = {}
    for i, rec in world.view.nodes.items():
        rec = plant_text(rec, keep_node)
        for n in rec.get("narrowings") or []:            # the rule value's suffix too, so the gate-key dedupe is unchanged
            if isinstance(n, dict) and isinstance(n.get("why"), str) and not n["why"].endswith(CANARY):
                n["why"] += " " + CANARY
        for s in rec.get("segmentation") or []:
            s["role"] = CANARY
        rec.setdefault("residues", []).append({"why": CANARY})
        for e in rec.get("elements") or []:
            e["justification"] = CANARY
        nodes[i] = rec
    world.view.nodes = nodes
    world.reading = plant_text(world.reading, keep_reading)
    for p in world.reading.get("params", []):
        p["convention"] = CANARY
        p["source"] = CANARY


class Canary(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.world = World()

    @classmethod
    def tearDownClass(cls):
        cls.world.close()

    def laws(self):
        return list(PARITY) + [SET_LAW]

    def renders(self, canaried):
        self.world.reset()
        self.world.with_rule_set()
        if canaried:
            plant(self.world)
            planted = sum(json.dumps(x).count(CANARY) for x in (self.world.rules, self.world.view.nodes, self.world.reading))
            self.assertGreater(planted, 1000)
        return {law: self.world.render(law) for law in self.laws()}

    def test_canary_absent_and_prompts_identical(self):
        clean, dirty = self.renders(False), self.renders(True)
        for law in self.laws():
            self.assertNotIn(CANARY, dirty[law].prompt, law)
            self.assertNotIn(CANARY, json.dumps(dirty[law].context, ensure_ascii=False), law)
            self.assertEqual(dirty[law].prompt, clean[law].prompt, f"{law}: a planted field changed the prompt")
            self.assertEqual(dirty[law].context, clean[law].context, law)

    def test_control(self):
        """The canary in a shown field (a declaration meaning, a narrowing kind) reaches the prompt."""
        self.world.reset()
        for d in self.world.reading.get("declarations", []):
            d["meaning"] += " " + CANARY
        for rec in self.world.view.nodes.values():
            for n in rec.get("narrowings") or []:
                n["kind"] = CANARY
        hits = {law: CANARY in self.world.render(law).prompt for law in PARITY}
        self.assertTrue(all(hits.values()), hits)


if __name__ == "__main__":
    unittest.main()
