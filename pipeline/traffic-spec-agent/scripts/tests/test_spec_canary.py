"""S sees no field outside its whitelist. A canary is planted, in copies only, in every field S must not see:
each exported rule's narrowing why and residues; every free text of the node records except what the render
reads (node id, law references, compositions, permission, segmentation id and text, narrowing span, kind,
category and abstraction, an operationalization's span, ids and parameter names), with every segmentation
role, element justification, operationalization convention and standard text, a planner rationale and an
extra residue; every free text of the rules as exported before expansion and of the concept bodies; and
every free text of the reading except what the readings block shows (parameter name, unit and status;
declaration id, meaning and status; aggregate id, included and unresolved), with every parameter's
convention and source. Each fixture law is rendered from the canaried copies: the canary is in no prompt
and no context, and every prompt is byte-identical to the clean one. The clean texts of the conventions,
the narrowing whys and the planner rationales are in no clean prompt either. The positive control plants
the canary in shown fields (a declaration meaning, a narrowing kind) and sees it reach the prompt.

Three inputs of the review's evaluation stay out as well: the list of known issues (`known_issues.json`), the
expected answers (`regression.json`) and the old findings (a review row's findings, a stored answer and the
context it was judged on, and the run's review states on the view). Each is planted, canaried, where a
renderer could reach it (the run's directory, its corpus directory, its review and call directories, the
fixture root, the view): the canary is in no prompt and no context, every prompt is byte-identical to the clean
one, and no planted file is opened while rendering."""
from __future__ import annotations

import builtins
import io
import json
import unittest
from pathlib import Path
from unittest import mock

from scripts.tests.test_spec_render import PARA_LAW, PARITY, SET_LAW, World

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
    if path[:1] == ("operationalizations",) and len(path) >= 3 and path[2] in ("span", "concepts", "concept", "params"):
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
        for o in rec.get("operationalizations") or []:
            o["convention"], o["standard"], o["why"] = CANARY, CANARY, CANARY
        rec["rationale"] = CANARY
        nodes[i] = rec
    world.view.nodes = nodes
    world.plain = plant_text(world.rules, lambda path: False)
    world.bodies = {"drv.canary.c": plant_text({"atom": "kin_stopped", "args": [{"var": "x"}], "params": []}, lambda path: False)}
    world.reading = plant_text(world.reading, keep_reading)
    for p in world.reading.get("params", []):
        p["convention"] = CANARY
        p["source"] = CANARY


def plant_evaluation(world, laws) -> list[Path]:
    """The known issues, the expected answers and the old findings of the fixture laws, canaried, written where a
    renderer could reach them, and the run's review states set on the view; the files written."""
    run = Path(world.view.dir)
    issues = [{"law_id": law, "issue_id": f"I-{k}", "kind": "deviation", "words": CANARY, "expected": "report", "why": CANARY}
              for k, law in enumerate(laws)]
    expected = {"note": CANARY, "items": [{"id": f"I-{k}", "law_id": law, "expected": "report", "words": CANARY}
                                          for k, law in enumerate(laws)]}
    finding = {"kind": "finding", "item": "c1", "why": CANARY, "situation": CANARY}
    rows = [{"law": law, "kind": "review", "disposition": "spec_findings", "findings": [finding], "notes": [CANARY]} for law in laws]
    files = {}
    for where in (run, run.parent, Path(world.view.opts.laws).parent):
        files[where / "known_issues.json"] = json.dumps(issues)
        files[where / "regression.json"] = json.dumps(expected)
    files[run / "review_evidence.jsonl"] = "\n".join(json.dumps(r) for r in rows) + "\n"
    for law in laws:
        call = run / "iter-001" / "review_calls" / law
        files[call / "response.json"] = json.dumps({"obligations": [{"id": "o1", "quote": CANARY}], "extras": [finding]})
        files[call / "spec_context.json"] = json.dumps({"sources": {law: CANARY}})
        files[call / "rules.md"] = CANARY
        files[run / "review" / law / "sets" / "s1.json"] = json.dumps({"findings": [finding]})
    for f, text in files.items():
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text, encoding="utf-8")
    world.view.review_states = {law: {"last": {"row": CANARY}, "findings": [finding]} for law in laws}
    return sorted(files)


class Canary(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.world = World()

    @classmethod
    def tearDownClass(cls):
        cls.world.close()

    def laws(self):
        return list(PARITY) + [SET_LAW, PARA_LAW]

    def renders(self, canaried):
        self.world.reset()
        self.world.with_paragraph()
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

    def test_hidden_texts_absent_from_clean_prompts(self):
        """The conventions and standard texts of the operationalizations, the narrowing whys, the element
        justifications and the parameter conventions: none of their clean texts is rendered."""
        clean = self.renders(False)
        hidden = []
        for rec in self.world.view.nodes.values():
            hidden += [o["convention"] for o in rec.get("operationalizations") or []]
            hidden += [n["why"] for n in rec.get("narrowings") or [] if len(n.get("why", "")) > 40]
            hidden += [e["justification"] for e in rec.get("elements") or []]
        hidden += [p["convention"] for p in self.world.reading.get("params", [])]
        self.assertGreater(len(hidden), 20)
        for law in self.laws():
            prompt = " ".join(clean[law].prompt.split())
            for h in hidden:
                self.assertNotIn(" ".join(h.split()), prompt, law)
        self.assertTrue(any(rec.get("operationalizations") for rec in self.world.view.nodes.values()))

    def test_evaluation_inputs_absent_and_unread(self):
        clean = self.renders(False)
        self.world.reset()
        self.world.with_paragraph()
        planted = plant_evaluation(self.world, self.laws())
        opened, real = [], io.open

        def spy(file, *a, **kw):
            opened.append(str(file))
            return real(file, *a, **kw)
        try:
            with mock.patch.object(io, "open", spy), mock.patch.object(builtins, "open", spy):
                dirty = {law: self.world.render(law) for law in self.laws()}
        finally:
            for f in planted:
                f.unlink()
        self.assertIn(str(self.world.view.opts.laws), opened)
        self.assertFalse({str(f) for f in planted} & set(opened), "a planted evaluation file was opened")
        for law in self.laws():
            self.assertNotIn(CANARY, dirty[law].prompt, law)
            self.assertNotIn(CANARY, json.dumps(dirty[law].context, ensure_ascii=False), law)
            self.assertEqual((dirty[law].prompt, dirty[law].context), (clean[law].prompt, clean[law].context), law)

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
