"""The explain program and its use by the verifier, on recorded cases.

    PKG=<built package copy> CASES=<recorded cases dir> python3 -m unittest -v tests/test_explain.py

`run_tests.sh` builds a copy of the delivered package and passes it as PKG; the delivered package
(`DELIVERED`, default ../../verifier/demo43d) is only read.

Each test names the behaviour it checks. A case directory holds `trace.json` and `manifest.json`;
CASES is a directory of them, by case name or, as in a delivery's `work/<set>/` folder, as
`<case>--<hash>`. A test whose case is missing is skipped, never passed. The package's own `monitor`
is the reference for verdicts and groundings, so every check compares the explainer with the
program whose verdict it explains.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOOLS = HERE.parent
DELIVERED = Path(os.environ.get("DELIVERED", TOOLS.parent / "verifier" / "demo43d")).resolve()
PKG = Path(os.environ.get("PKG", DELIVERED)).resolve()
BIN = PKG / "lean" / ".lake" / "build" / "bin"
EXPLAIN, MONITOR = BIN / "explain", BIN / "monitor"
READING = PKG / "data" / "reading.json"
CASES = Path(os.environ.get("CASES", "/local-scratch2/sma407/deliveries/published39-r9-m2/work/demo-train"))
RULE = "NRS_484B_600_1e"
ABOVE, BELOW = "C230222-focused-600-1e-80-above", "C230222-focused-600-1e-80-below"


def case(name: str) -> Path:
    d = next(CASES.glob(name + "--*"), CASES / name)
    if not (d / "trace.json").exists():
        raise unittest.SkipTest(f"recorded case {name} is not under {CASES}")
    return d


def run(*args, timeout=600) -> subprocess.CompletedProcess:
    return subprocess.run([str(a) for a in args], capture_output=True, text=True, timeout=timeout)


def explain(c: Path, *args, rule=RULE) -> subprocess.CompletedProcess:
    return run(EXPLAIN, "--manifest", c / "manifest.json", "--reading", READING, "--rule", rule, *args, c / "trace.json")


def monitor_groundings(c: Path, rule=RULE) -> list[dict]:
    p = run(MONITOR, "--manifest", c / "manifest.json", "--reading", READING, "--rules", rule, "--json", c / "trace.json")
    rows = [json.loads(x) for x in p.stdout.splitlines() if x.strip()]
    return [r for r in rows if r.get("kind") == "grounding" and r.get("rule") == rule]


def groundings(p: subprocess.CompletedProcess) -> list[dict]:
    return json.loads(p.stdout)["groundings"]


def binds(binding: dict) -> list[str]:
    return [a for n, t in binding.items() for a in ("--bind", f"{n}={t}")]


class SingleSource(unittest.TestCase):
    def test_the_library_is_the_one_source_of_explain_and_the_monitor(self):
        lib = TOOLS.parent.parent / "traffic-spec-agent" / "library"
        builder = (TOOLS / "make_package.py").read_text()
        self.assertIn('"Main.lean", "Explain.lean"', builder)            # copied from the library
        self.assertFalse((TOOLS / "lean_src").exists(), "no second source of the explainer")
        for f in ("Explain.lean", "Main.lean"):
            self.assertEqual((lib / f).read_bytes(), (DELIVERED / "lean" / f).read_bytes(), f"{f}: library and package differ")

    def test_lakefiles_declare_the_second_executable(self):
        lib = TOOLS.parent.parent / "traffic-spec-agent" / "library"
        for f in (DELIVERED / "lean" / "lakefile.lean", TOOLS / "make_package.py", lib / "lakefile.lean"):
            self.assertIn("lean_exe «explain»", f.read_text(), f)


    def test_the_template_matches_the_delivered_package(self):
        template = TOOLS.parent / "verifier" / "template"
        for f in ("README.md", "install.sh", "verify", "traffic_verifier/core.py", "traffic_verifier/cli.py",
                  "traffic_verifier/normalize.py", "traffic_verifier/intake.py", "traffic_verifier/focus.py", "traffic_verifier/__init__.py", "traffic_verifier/__main__.py"):
            delivered = (DELIVERED / f).read_bytes()
            if f == "README.md":               # a package's own note on its reduction is its own
                delivered = re.sub(rb"\n## This delivered version is reduced\n.*?(?=\n## )", b"", delivered, flags=re.S)
            self.assertEqual((template / f).read_bytes(), delivered, f)


class ExplainProgram(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not EXPLAIN.exists() or not MONITOR.exists():
            raise unittest.SkipTest(f"build the package first: {PKG / 'install.sh'}")

    def test_bind_must_name_each_binder(self):
        c = case(BELOW)
        p = explain(c, "--at", "4050", "--bind", "v=35")
        self.assertEqual(p.returncode, 2)
        self.assertIn("--bind must name each binder", p.stderr)

    def test_at_and_scan_are_exclusive(self):
        c = case(BELOW)
        self.assertEqual(explain(c, "--scan", "--at", "4050").returncode, 2)
        self.assertEqual(explain(c).returncode, 2)

    def test_text_and_json_agree_at_a_violated_observation(self):
        c = case(ABOVE)
        g = next(g for g in monitor_groundings(c) if g["episode"]["verdict"] == "violated")
        at = next(t["from"] for t in g["timeline"] if t["verdict"] == "violated")
        text = explain(c, "--at", at, *binds(g["grounding"]))
        js = explain(c, "--at", at, "--json", *binds(g["grounding"]))
        self.assertEqual(text.returncode, 0, text.stderr)
        self.assertEqual(js.returncode, 0, js.stderr)
        rep = groundings(js)[0]["explanations"][0]
        self.assertIn("verdict violated", text.stdout.splitlines()[0])
        self.assertEqual(rep["verdict"], "violated")
        self.assertEqual(rep["obligation"]["value"], "false")
        self.assertEqual(rep["text"], text.stdout.splitlines())
        self.assertIn("cmp", rep["obligation"])

    def test_scan_picks_the_first_observation_of_each_violated_interval(self):
        c = case(ABOVE)
        for g in monitor_groundings(c):
            starts = [t["from"] for t in g["timeline"] if t["verdict"] == "violated"][:3]
            p = explain(c, "--scan", "--json", *binds(g["grounding"]))
            self.assertEqual(p.returncode, 0, p.stderr)
            reps = groundings(p)[0]["explanations"]
            if starts:
                self.assertEqual([r["at_ms"] for r in reps], starts)
                self.assertTrue(all(r["chosen_because"] == "first observation of a violated interval" for r in reps))
                self.assertTrue(all(r["verdict"] == "violated" for r in reps))

    def test_scan_of_a_compliant_rule_picks_the_observation_closest_to_the_bound(self):
        c = case(BELOW)
        g = monitor_groundings(c)[0]
        self.assertEqual(g["episode"]["verdict"], "compliant")
        (track,) = g["grounding"].values()
        trace = json.loads((c / "trace.json").read_text())
        speeds = {s["t"]: u["kin"]["speed"] for s in trace["scenes"] for u in s["users"] if u["track"] == track}
        p = explain(c, "--scan", "--json", *binds(g["grounding"]))
        self.assertEqual(p.returncode, 0, p.stderr)
        (rep,) = groundings(p)[0]["explanations"]
        self.assertIn("relatively closest to", rep["chosen_because"])
        self.assertEqual(rep["verdict"], "compliant")
        fastest = max(speeds.values())                         # the bound is constant: closest = fastest
        self.assertAlmostEqual(speeds[rep["at_ms"]], fastest, places=6)
        exact = rep["obligation"]["cmp"]["lhs"]["exact"]
        self.assertAlmostEqual(exact["num"] / exact["den"], fastest, places=9)

    def test_scan_without_bind_explains_the_monitors_groundings(self):
        c = case(ABOVE)
        p = explain(c, "--scan", "--json")
        self.assertEqual(p.returncode, 0, p.stderr)
        out = json.loads(p.stdout)
        got = [r["binding"] for r in out["groundings"]]
        want = [g["grounding"] for g in monitor_groundings(c)]
        self.assertEqual(out["groundings_total"], len(want))
        self.assertEqual(out["groundings_explained"], len(want))
        self.assertEqual(sorted(map(json.dumps, got)), sorted(map(json.dumps, want)))
        for r, g in zip(sorted(out["groundings"], key=lambda r: json.dumps(r["binding"])),
                        sorted(monitor_groundings(c), key=lambda g: json.dumps(g["grounding"]))):
            self.assertEqual(r["episode"], g["episode"]["verdict"])


    def test_values_are_exact_and_unpruned(self):
        c = case(BELOW)
        g = monitor_groundings(c)[0]
        (track,) = g["grounding"].values()
        trace = json.loads((c / "trace.json").read_text(), parse_float=Fraction)
        scene = trace["scenes"][80]
        speed = next(u["kin"]["speed"] for u in scene["users"] if u["track"] == track)
        p = explain(c, "--at", scene["t"], "--values", "--json", *binds(g["grounding"]))
        self.assertEqual(p.returncode, 0, p.stderr)
        vals = groundings(p)[0]["values"]
        self.assertFalse(groundings(p)[0]["truncated"])
        speeds = [v for v in vals if v["cmp"]["lhs"]["term"].startswith("kin_speed")]
        self.assertTrue(speeds, vals)
        lhs = speeds[0]["cmp"]["lhs"]["exact"]
        self.assertEqual(Fraction(lhs["num"], lhs["den"]), Fraction(speed))      # exact, not rounded

    def test_an_unsupported_rule_is_reported_and_not_explained(self):
        c = case(ABOVE)
        with tempfile.TemporaryDirectory() as t:                 # a short cut of the recording, every atom absent
            d = Path(t)
            trace = json.loads((c / "trace.json").read_text())
            trace["scenes"] = trace["scenes"][:40]
            (d / "trace.json").write_text(json.dumps(trace))
            ids = json.loads((PKG / "data" / "atom_ids.json").read_text())
            (d / "manifest.json").write_text(json.dumps({"source": "every atom absent", "reid_gap": 0,
                                                         "atoms": {i: "absent" for i in ids}}))
            self.assertEqual(monitor_groundings(d), [])          # the monitor evaluates no grounding
            p = explain(d, "--scan", "--json")
            self.assertEqual(p.returncode, 0, p.stderr)
            out = json.loads(p.stdout)
            self.assertEqual(out["support"], "unsupported")
            self.assertEqual(out["groundings"], [])
            self.assertTrue(out["absent"])

    def test_the_verdict_carries_its_reasons(self):
        c = case(ABOVE)
        p = explain(c, "--scan", "--json")
        for g in groundings(p):
            for x in g["explanations"]:
                self.assertIn("verdict_reasons", x)
                self.assertEqual(x["verdict_reasons"] == [], x["verdict"] != "unknown")


class Verifier(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not EXPLAIN.exists() or not MONITOR.exists():
            raise unittest.SkipTest(f"build the package first: {PKG / 'install.sh'}")
        sys.path.insert(0, str(PKG))
        from traffic_verifier import verify
        cls.verify = staticmethod(verify)

    def test_explain_true_explains_violations_only(self):
        c = case(ABOVE)
        rep = self.verify(c / "trace.json", c / "manifest.json", rules=[RULE], explain=True)
        (rule,) = rep["laws"]["NRS-484B-600-1e"]["rules"]
        g = next(g for g in rule["groundings"] if g["violated_ms"])
        self.assertTrue(g["explanation"][0].startswith(f"rule {RULE} at t={g['explained_at_ms']} ms"))
        self.assertTrue(all("scan" not in g for g in rule["groundings"]))

    def test_explain_all_explains_every_grounding(self):
        c = case(BELOW)
        rep = self.verify(c / "trace.json", c / "manifest.json", rules=[RULE], explain="all")
        (rule,) = rep["laws"]["NRS-484B-600-1e"]["rules"]
        self.assertEqual(rule["verdict"], "compliant")
        for g in rule["groundings"]:
            self.assertNotIn("scan_error", g)
            self.assertTrue(g["scan"])
            for x in g["scan"]:
                self.assertTrue({"at_ms", "verdict", "chosen_because", "text", "obligation", "applicability"} <= set(x))

    def test_explain_false_explains_nothing(self):
        c = case(ABOVE)
        rep = self.verify(c / "trace.json", c / "manifest.json", rules=[RULE], explain=False)
        (rule,) = rep["laws"]["NRS-484B-600-1e"]["rules"]
        self.assertTrue(all("explanation" not in g and "scan" not in g for g in rule["groundings"]))

    def test_cli_explain_all_prints_the_chosen_observation(self):
        c = case(BELOW)
        p = run(PKG / "verify", c / "trace.json", "--manifest", c / "manifest.json", "--rule", RULE, "--explain-all")
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertIn("relatively closest to", p.stdout)
        self.assertIn("kin_speed", p.stdout)


class LeftOut(unittest.TestCase):
    """The rules a package leaves out (`removed` in its rules.json): a law that keeps other rules is
    partial coverage naming them, never full compliance; a law with none left is not covered. The
    monitor is replaced by a stub, so only the join of rule verdicts into law verdicts is checked."""

    @classmethod
    def setUpClass(cls):
        sys.path.insert(0, str(PKG))
        from traffic_verifier import core
        cls.core = core
        cls.gone = core.removed()
        if not cls.gone:
            raise unittest.SkipTest("the package leaves out no rule")

    def verify(self, **sel):
        core = self.core
        stub = lambda rule, *a: ({"rule": rule, "verdict": "compliant", "abstractions": [], "groundings": []}, None)
        saved = core._run_rule, core.MONITOR
        core._run_rule, core.MONITOR = stub, Path(sys.executable)
        try:
            return core.verify("unused.json", normalize_input=False, focus=False, explain=False, **sel)
        finally:
            core._run_rule, core.MONITOR = saved

    def test_a_law_with_rules_left_is_partial_and_names_what_is_missing(self):
        table, rep = self.core.laws(), self.verify()
        for law in {m["law"] for m in self.gone.values()} & set(rep["laws"]):
            v = rep["laws"][law]
            self.assertEqual(v["verdict"], "compliant")
            self.assertTrue(v["partial_coverage"])
            self.assertIn(law, rep["partial_coverage_laws"])
            self.assertEqual({m["rule"] for m in v["missing_obligations"]},
                             {r for r, m in self.gone.items() if m["law"] == law})
            self.assertTrue(all(m["obligation"] for m in v["missing_obligations"]))
            self.assertEqual({r["rule"] for r in v["rules"]}, {r for r, m in table.items() if m["law"] == law})
        for law, v in rep["laws"].items():
            self.assertEqual(bool(v["missing_obligations"]), law in {m["law"] for m in self.gone.values()})

    def test_a_law_with_no_rule_left_is_not_covered(self):
        kept = {m["law"] for m in self.core.laws().values()}
        bare = sorted({m["law"] for m in self.gone.values()} - kept)
        if not bare:
            self.skipTest("every law with a rule left out keeps another rule")
        for rep in (self.verify(), self.verify(law_ids=bare)):
            self.assertEqual(rep["not_covered_laws"], bare)
            for law in bare:
                self.assertNotIn(law, rep["laws"])
                self.assertNotIn(law, rep["violated_laws"])
                self.assertTrue(rep["not_covered"][law]["missing_obligations"])

    def test_the_packaged_rules_and_the_left_out_ones_are_apart(self):
        self.assertFalse(set(self.core.laws()) & set(self.gone))
        prov = json.loads((PKG / "PROVENANCE.json").read_text())
        self.assertEqual(sorted(prov["rules"]), sorted(self.core.laws()))
        self.assertFalse(set(prov["rules"]) & set(self.gone))


class SubjectOnly(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not MONITOR.exists():
            raise unittest.SkipTest(f"build the package first: {PKG / 'install.sh'}")

    def test_subject_only_reports_the_subjects_lines_unchanged(self):
        c = case(ABOVE)
        def lines(*flag):
            p = run(MONITOR, "--manifest", c / "manifest.json", "--reading", READING, "--rules", RULE, *flag,
                    "--json", "--segments", c / "trace.json")
            self.assertEqual(p.returncode, 0, p.stderr)
            return [x for x in p.stdout.splitlines() if x.strip()]
        full, sub = lines(), lines("--subject-only")
        subject = json.loads(full[-1])
        binder = subject["binders"][RULE]
        def rows(ls):
            return [x for x in ls if json.loads(x).get("kind") in ("grounding", "segments")]
        ego = [x for x in rows(full) if json.loads(x)["grounding"].get(binder) in subject["ego"]]
        self.assertTrue(ego)
        self.assertEqual(rows(sub), ego)                     # the subject's lines, byte for byte, and no other
        self.assertEqual(sub[-1], full[-1])


if __name__ == "__main__":
    unittest.main()
