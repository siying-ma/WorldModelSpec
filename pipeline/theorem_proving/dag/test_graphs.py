"""Run the real graph entry points on a small library, without changing demo artifacts."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = Path(__file__).resolve().parent


def rule(name, obligation="tt", cases=()):
    return {"id": name, "laws": ["LAW-" + name], "binders": [{"name": "subject", "cls": "tt"}],
            "applicability": "tt", "obligation": obligation, "cases": list(cases)}


class GraphDependencies(unittest.TestCase):
    def execute(self, script, rules):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        out = Path(tmp.name)
        dump, meta = out / "dump.tsv", out / "meta.jsonl"
        dump.write_text("".join("RULE\t" + json.dumps(r, ensure_ascii=False) + "\n" for r in rules), encoding="utf-8")
        meta.write_text("")
        result = subprocess.run([sys.executable, str(HERE / script), str(dump), str(meta), str(out)],
                                capture_output=True, text=True, timeout=30)
        return result, out

    @unittest.skipUnless(shutil.which("dot"), "Graphviz is needed by the DAG renderer")
    def test_case_reads_are_dependencies_and_missing_reads_preclude_proof_order(self):
        provider = rule("PROVIDER")
        provider["cases"] = [{"name": "allowed", "when": "tt", "shown": "tt", "kind": "permits"}]
        reader = rule("READER", cases=[{"name": "own", "when": {"rule_case": "PROVIDER", "case": "allowed", "map": {"subject": "subject"}},
                                         "shown": "tt", "kind": "permits"}])
        result, out = self.execute("dag.py", [reader, provider])
        self.assertEqual(result.returncode, 0, result.stderr)
        graph = json.loads((out / "dag.json").read_text())
        self.assertIn({"src": "rule:READER", "dst": "rule:PROVIDER", "kind": "composes_case"}, graph["edges"])
        self.assertLess(graph["proof_order"].index("rule:PROVIDER"), graph["proof_order"].index("rule:READER"))
        result, out = self.execute("dag.py", [reader])
        self.assertIsNone(json.loads((out / "dag.json").read_text())["proof_order"])

    def test_law_closure_reaches_rules_referenced_by_a_case(self):
        leaf = rule("LEAF", {"cmp": "le", "lhs": {"measure": "kin_speed", "args": [{"var": "subject"}]}, "rhs": {"param": "p.bound"}})
        middle = rule("MIDDLE", {"rule": "LEAF", "map": {"subject": "subject"}})
        middle["cases"] = [{"name": "allowed", "when": "tt", "shown": "tt", "kind": "permits"}]
        top = rule("TOP", cases=[{"name": "own", "when": {"rule_case": "MIDDLE", "case": "allowed", "map": {"subject": "subject"}}, "shown": "tt"}])
        result, out = self.execute("law_graph.py", [leaf, middle, top])
        self.assertEqual(result.returncode, 0, result.stderr)
        graph = json.loads((out / "law_graph.json").read_text())
        self.assertEqual(graph["rules"]["TOP"]["depth"], 3)
        pairs = json.loads((out / "law_pairs.json").read_text())
        self.assertTrue(any(p["shared_params"] == ["p.bound"] and "LAW-TOP" in (p["a"], p["b"]) for p in pairs))
        result, _out = self.execute("law_graph.py", [top])
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("unresolved dependencies", result.stderr)

    @unittest.skipUnless(shutil.which("dot"), "Graphviz is needed by the DAG renderer")
    def test_unresolved_rule_sets_do_not_look_like_a_complete_graph(self):
        reader = rule("READER", {"lawful": "every", "who": "subject"})
        _result, out = self.execute("dag.py", [reader])
        graph = json.loads((out / "dag.json").read_text())
        self.assertIsNone(graph["proof_order"])
        self.assertEqual(len(graph["unresolved_rule_sets"]), 1)
        result, _out = self.execute("law_graph.py", [reader])
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("resolved member sets", result.stderr)


if __name__ == "__main__":
    unittest.main()
