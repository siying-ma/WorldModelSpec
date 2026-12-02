"""verify TRACE [--manifest M] [--intake PROFILE] [--all-road-users] [--no-focus] [--law ID ...] [--rule ID ...] [--timeout S] [--jobs N] [--json]
       [--explain-all]

Exit status: 0 when no law is violated, 1 when at least one is, 2 on an error."""
from __future__ import annotations

import argparse
import json
import sys

from .core import VerifierError, laws, verify
from .intake import PROFILES


def _secs(ms) -> str:
    return f"{ms / 1000:.2f}"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="verify", description="Report which formalized traffic laws a trace violates.")
    ap.add_argument("trace", nargs="?", help="trace JSON in the Core format ({\"scenes\": [...]})")
    ap.add_argument("--manifest", help="the source's capability manifest (default: every atom observed)")
    ap.add_argument("--intake", choices=sorted(PROFILES),
                    help="take the data in by this parser's profile first: the classes and kinds its manifest declares "
                         "absent are read as not present (default: the data as delivered)")
    ap.add_argument("--no-focus", action="store_true",
                    help="keep every intersection and carrier, not only those that concern the subject")
    ap.add_argument("--skip-edge-truncated", action="store_true", default=True,
                    help="(default) leave out of each grounding's verdict the stretches unknown only because a window "
                         "reaches past the trace's start or end; an act inside them is not judged (they are listed)")
    ap.add_argument("--keep-edge-truncated", dest="skip_edge_truncated", action="store_false",
                    help="join every observation, the stretches the trace's edges keep a rule from reading included")
    ap.add_argument("--all-road-users", action="store_true",
                    help="judge every road user a rule can bind, not only the trace's subject (the ego)")
    ap.add_argument("--law", action="append", dest="law_ids", help="check only this law id (repeatable)")
    ap.add_argument("--rule", action="append", dest="rules", help="check only this rule id (repeatable)")
    ap.add_argument("--timeout", type=float, default=600, help="seconds per rule (default 600)")
    ap.add_argument("--jobs", type=int, default=2, help="rules monitored at once (default 2)")
    ap.add_argument("--no-normalize", action="store_true", help="pass trace and manifest to the monitor as given")
    ap.add_argument("--json", action="store_true", help="print the full report as JSON")
    ap.add_argument("--no-explain", action="store_true", help="do not explain violations")
    ap.add_argument("--explain-all", action="store_true",
                    help="also explain every grounding whatever its verdict, at observations the explainer chooses")
    ap.add_argument("--list", action="store_true", help="list the packaged laws and rules, then exit")
    a = ap.parse_args(argv)
    if a.list:
        for rule, meta in laws().items():
            print(f"{meta['law']:<20} {rule:<22} {meta.get('title', '')}")
        for p in PROFILES.values():
            print(f"intake profile {p.name} ({p.version}): {p.ruling}")
        return 0
    if not a.trace:
        ap.error("a trace is required")
    try:
        rep = verify(a.trace, a.manifest, rules=a.rules, law_ids=a.law_ids, timeout=a.timeout, jobs=a.jobs,
                     normalize_input=not a.no_normalize, intake=a.intake,
                     all_road_users=a.all_road_users, focus=not a.no_focus,
                     skip_edge_truncated=a.skip_edge_truncated,
                     explain=False if a.no_explain else ("all" if a.explain_all else True))
    except (VerifierError, ValueError, OSError) as e:
        print(f"verify: {e}", file=sys.stderr)
        return 2
    if a.json:
        print(json.dumps(rep, indent=1))
    else:
        src = rep["source"] or {}
        print(f"trace: {a.trace}  ({src.get('instants', '?')} scenes, source {src.get('source', '?')})")
        for n in rep["notes"]:
            print(f"note: {n}")
        print()
        for law, v in rep["laws"].items():
            print(f"{law:<20} {v['verdict'].upper() if v['verdict'] == 'violated' else v['verdict']:<15} {v['title']}")
            if v.get("partial_coverage"):
                print(f"    partial coverage: under the approved abstraction(s) {', '.join(v['abstractions'])}, "
                      "not full statutory compliance")
            for r in v["rules"]:
                line = f"    {r['rule']:<22} {r['verdict']:<15} {r.get('seconds', '?')} s"
                if r.get("error"):
                    line += f"  ({r['error'].splitlines()[-1][:160]})"
                print(line)
                for g in r.get("groundings", []):
                    who = ", ".join(f"{k}=track {t}" for k, t in g["binding"].items())
                    if g["violated_ms"]:
                        spans = "; ".join(f"t={_secs(a_)}–{_secs(b)} s" for a_, b in g["violated_ms"])
                        print(f"        {who}: violated at {spans}")
                        if g.get("explanation"):
                            print(f"          why, at t={_secs(g['explained_at_ms'])} s:")
                            for x in g["explanation"]:
                                print("          " + x)
                    elif g["verdict"] == "unknown" and g["unknown_reasons"]:
                        print(f"        {who}: unknown ({', '.join(g['unknown_reasons'])})")
                    elif a.explain_all:
                        print(f"        {who}: {g['verdict']}")
                    if g.get("edge_truncated_ms"):
                        left = "; ".join(f"t={_secs(a_)}–{_secs(b)} s" for a_, b in g["edge_truncated_ms"])
                        span = f" of t={_secs(g['span_ms'][0])}–{_secs(g['span_ms'][1])} s" if g.get("span_ms") else ""
                        print(f"        {who}: not judged (window past the trace's edge) at {left}{span}")
                    if a.explain_all and not g["violated_ms"]:
                        if g.get("scan_error"):
                            print(f"          (explain failed: {g['scan_error']})")
                        for x in g.get("scan", []):
                            print(f"          at t={_secs(x['at_ms'])} s ({x['chosen_because']}):")
                            for line in x["text"][1:]:
                                print("          " + line)
                if r.get("absent_atoms"):
                    kind = "unsupported" if r.get("support") == "unsupported" else "partially supported"
                    print(f"        {kind}: the manifest declares absent {', '.join(r['absent_atoms'])}")
        print()
        print("violated laws: " + (", ".join(rep["violated_laws"]) or "none"))
        if rep["undecided_laws"]:
            print("undecided laws (deadline passed or monitor failed): " + ", ".join(rep["undecided_laws"]))
    return 1 if rep["violated_laws"] else 0
