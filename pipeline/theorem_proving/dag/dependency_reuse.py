"""Audit a whole exported library before proving it.

python pipeline/theorem_proving/dag/dependency_reuse.py dump.tsv --out audit.json

It reads the pipeline's own reuse checks and formula canonicaliser from
pipeline/traffic-spec-agent/, found from this file's place, whatever the working directory.

Input: CONCEPT/Concept.toJson and RULE/Rule.toJson rows.
Export unexpanded syntax, including binder classes and rule cases.
No run, library, demo, or proof is modified. A nonzero exit requires review;
structural duplicates do not by themselves authorize changing a legal duty.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

PIPELINE = Path(__file__).resolve().parents[2] / "traffic-spec-agent"
sys.path.insert(0, str(PIPELINE))

from harness.checks.reuse import inline_concepts, instance, subtrees  # noqa: E402
from harness.lean.render_formula import canonical  # noqa: E402


def audit(concepts, rules):
    catalogue = {c["id"]: c for c in concepts}
    lean_names = {cid.replace(".", "_"): cid for cid in catalogue}
    nodes = {**{f"concept:{c['id']}": c for c in concepts},
             **{f"rule:{r['id']}": r for r in rules}}
    edges, missing, inlined, duplicates, rule_sets, shared_rules = [], [], [], [], [], []
    rule_patterns = {}
    for provider in rules:
        for part in ("applicability", "obligation"):
            body = provider[part]
            if isinstance(body, dict) and not any(k in body for k in (
                    "atom", "derived", "rule", "rule_applies", "rule_case", "required_by", "lawful")):
                rule_patterns.setdefault(tuple(sorted(body)), []).append((provider, part, body))

    def references(value):
        if isinstance(value, dict):
            for key, child in value.items():
                if key in ("derived", "quantity") and child in lean_names:
                    yield f"concept:{lean_names[child]}", key
                elif key in ("derived", "quantity") and not child.startswith("prim_"):
                    yield f"concept:{child}", key
                elif key in ("rule", "rule_applies", "rule_case"):
                    yield f"rule:{child}", key
                elif key in ("required_by", "lawful"):
                    rule_sets.append({"owner": owner, "operator": key, "scope": child})
                yield from references(child)
        elif isinstance(value, list):
            for child in value:
                yield from references(child)

    fingerprints = {}
    for owner, rec in sorted(nodes.items()):
        is_concept = owner.startswith("concept:")
        if is_concept:
            tree = rec["body"]
            args, params = rec.get("args", []), rec.get("params", [])
            # Argument sorts/units are part of the interface, not alpha-renamed.
            signature = [rec.get("kind"), [a.get("sort") for a in args], [p.get("unit") for p in params], tree]
            fp = canonical(signature, [a["name"] for a in args], [p["name"] for p in params])
        else:
            tree = {k: rec.get(k, []) for k in ("binders", "applicability", "obligation", "cases")}
            semantics = [[b["cls"] for b in rec["binders"]], rec["applicability"], rec["obligation"], rec.get("cases", [])]
            fp = canonical(semantics, [b["name"] for b in rec["binders"]], [])
        kind = "concept" if is_concept else "rule"
        previous = fingerprints.get((kind, fp))
        if previous:
            duplicates.append({"owner": owner, "same_as": previous,
                               "status": "review_contracts_before_replacing"})
        else:
            fingerprints[kind, fp] = owner
        for target, operator in references(tree):
            edge = {"owner": owner, "target": target, "operator": operator}
            (edges if target in nodes else missing).append(edge)
        for match in inline_concepts(tree, catalogue, exclude={rec["id"]} if is_concept else ()):
            inlined.append({"owner": owner, "status": "review_contract_and_parameter_meanings", **match})
        for path, subtree in subtrees(tree):
            for provider, part, body in rule_patterns.get(tuple(sorted(subtree)), []):
                if not is_concept and provider["id"] == rec["id"]:
                    continue
                args = [{"name": b["name"], "sort": "track"} for b in provider["binders"]]
                actuals = instance(body, subtree, args, [])
                if actuals is not None:
                    shared_rules.append({"owner": owner, "path": path or "body", "provider": provider["id"],
                                         "part": part, "map": {k: v["var"] for k, v in actuals["args"].items()},
                                         "status": "review_composition_or_shared_concept_not_automatic_compliance"})

    deps = {n: set() for n in nodes}
    for e in edges:
        deps[e["owner"]].add(e["target"])
    state, stack, cycles, order = {}, [], [], []

    def visit(n):
        if state.get(n) == 1:
            cycles.append(stack[stack.index(n):] + [n])
            return
        if state.get(n) == 2:
            return
        state[n] = 1
        stack.append(n)
        for d in sorted(deps[n]):
            visit(d)
        stack.pop()
        state[n] = 2
        order.append(n)

    for n in sorted(nodes):
        visit(n)
    return {"counts": {"concepts": len(concepts), "rules": len(rules), "edges": len(edges),
                       "missing": len(missing), "cycles": len(cycles), "inline_concepts": len(inlined),
                       "duplicate_bodies": len(duplicates), "rule_set_operators": len(rule_sets),
                       "shared_rule_formulas": len(shared_rules)},
            "edges": edges, "missing": missing, "cycles": cycles, "inline_concepts": inlined,
            "duplicate_bodies": duplicates, "rule_set_operators": rule_sets,
            "shared_rule_formulas": shared_rules,
            "proof_order": order if not missing and not cycles and not rule_sets else None,
            "limitations": ["Different syntax can still express the same duty; planning must check contracts.",
                            "Parameterized body instances are candidates, not confirmed semantic duplication.",
                            "An equal rule obligation alone does not imply equal applicability or compliance.",
                            "Rule-set operators require the run's resolved member sets before proof."]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("dump", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    groups, seen = {"CONCEPT": [], "RULE": []}, set()
    for line in args.dump.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        tag, text = line.split("\t", 1)
        rec = json.loads(text)
        if tag not in groups or (tag, rec["id"]) in seen:
            raise ValueError(f"unknown tag or repeated id: {tag} {rec['id']}")
        seen.add((tag, rec["id"]))
        groups[tag].append(rec)
    if not seen:
        raise ValueError("empty library export: no dependency audit was performed")
    result = audit(groups["CONCEPT"], groups["RULE"])
    result["source"] = {"path": str(args.dump.resolve()), "sha256": hashlib.sha256(args.dump.read_bytes()).hexdigest()}
    args.out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result["counts"], ensure_ascii=False))
    return int(any(result[k] for k in ("missing", "cycles", "inline_concepts", "duplicate_bodies", "rule_set_operators", "shared_rule_formulas")))


if __name__ == "__main__":
    raise SystemExit(main())
