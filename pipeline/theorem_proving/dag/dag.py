"""dag.py <dump.tsv> <laws_meta.jsonl> <out dir> — the proof DAG of a run's library.

Nodes: atoms and primitives (layer 0), concepts, rules, laws. An edge goes from a node to a node it
depends on: law -> rule (formalized_by), rule -> rule (composes / composes_applies), rule or
concept -> concept (uses), rule or concept -> atom / primitive (reads). A node's layer is one more
than the deepest node it depends on (atoms and primitives 0; a law takes its deepest rule's layer),
so proving nodes in increasing layer order proves every dependency first.
Writes dag.json, report.txt, and two Graphviz views: skeleton (concepts, rules, laws) and
composition (only rules on a composition chain, with what they use).
"""
import collections, json, subprocess, sys
from pathlib import Path

dump, meta_path, out = sys.argv[1], sys.argv[2], Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)


def walk(x, acc):
    if isinstance(x, dict):
        for k, v in x.items():
            if k == "atom":
                acc["prim" if v.startswith("prim_") else "atom"].add(v)
            elif k == "measure":
                acc["atom"].add(v)
            elif k in ("derived", "quantity"):
                acc["prim" if v.startswith("prim_") else "concept"].add(v)
            elif k == "rule":
                acc["composes"].add(v)
            elif k == "rule_applies":
                acc["composes_applies"].add(v)
            elif k == "rule_case":
                acc["composes_case"].add(v)
            elif k in ("lawful", "required_by"):
                acc["rule_set"].add(json.dumps(x, sort_keys=True, ensure_ascii=False))
            walk(v, acc)
    elif isinstance(x, list):
        for v in x:
            walk(v, acc)


concepts, rules = {}, {}
for line in open(dump):
    tag, js = line.rstrip("\n").split("\t", 1)
    o = json.loads(js)
    acc = collections.defaultdict(set)
    if tag == "CONCEPT":
        walk(o["body"], acc)
        concepts[o["id"]] = {"refs": acc, "kind": o["kind"], "params": [p["name"] for p in o["params"]]}
    else:
        walk([[b["cls"] for b in o["binders"]], o["applicability"], o["obligation"], o.get("cases", [])], acc)
        rules[o["id"]] = {"refs": acc, "laws": o["laws"]}

lean = {c.replace(".", "_"): c for c in concepts}
meta = {}
for line in open(meta_path):
    d = json.loads(line)
    meta[d["id"]] = d

nodes, edges = {}, []
unresolved_sets = [{"owner": owner, "formula": json.loads(formula)}
                   for owner, rec in list(concepts.items()) + list(rules.items())
                   for formula in sorted(rec["refs"]["rule_set"])]


def node(nid, kind, **kw):
    nodes.setdefault(nid, {"id": nid, "kind": kind, **kw})


def edge(src, dst, kind):
    edges.append({"src": src, "dst": dst, "kind": kind})


unknown_refs = []
for cid, c in concepts.items():
    node(f"concept:{cid}", "concept", body=c["kind"])
    for a in sorted(c["refs"]["atom"]):
        node(f"atom:{a}", "atom"); edge(f"concept:{cid}", f"atom:{a}", "reads")
    for a in sorted(c["refs"]["prim"]):
        node(f"prim:{a}", "primitive"); edge(f"concept:{cid}", f"prim:{a}", "reads")
    for d in sorted(c["refs"]["concept"]):
        if d in lean:
            edge(f"concept:{cid}", f"concept:{lean[d]}", "uses")
        else:
            unknown_refs.append((cid, d))
for rid, r in rules.items():
    node(f"rule:{rid}", "rule", laws=r["laws"])
    for a in sorted(r["refs"]["atom"]):
        node(f"atom:{a}", "atom"); edge(f"rule:{rid}", f"atom:{a}", "reads")
    for a in sorted(r["refs"]["prim"]):
        node(f"prim:{a}", "primitive"); edge(f"rule:{rid}", f"prim:{a}", "reads")
    for d in sorted(r["refs"]["concept"]):
        if d in lean:
            edge(f"rule:{rid}", f"concept:{lean[d]}", "uses")
        else:
            unknown_refs.append((rid, d))
    for k in ("composes", "composes_applies", "composes_case"):
        for s in sorted(r["refs"][k]):
            if s in rules:
                edge(f"rule:{rid}", f"rule:{s}", k)
            else:
                unknown_refs.append((rid, s))
    for law in r["laws"]:
        node(f"law:{law}", "law", theme=meta.get(law, {}).get("theme"))
        edge(f"law:{law}", f"rule:{rid}", "formalized_by")

deps = collections.defaultdict(list)
for e in edges:
    deps[e["src"]].append(e["dst"])

# layers by memoized depth-first search; a back edge is a cycle
layer, state, cycles = {}, {}, []


def depth(n, path):
    if state.get(n) == "done":
        return layer[n]
    if state.get(n) == "open":
        cycles.append(path[path.index(n):] + [n]); return 0
    state[n] = "open"
    ds = [depth(d, path + [n]) for d in deps[n]]
    kind = nodes[n]["kind"]
    layer[n] = 0 if kind in ("atom", "primitive") else (max(ds, default=0) if kind == "law" else 1 + max(ds, default=0))
    state[n] = "done"
    return layer[n]


for n in sorted(nodes):
    depth(n, [])
for n in nodes:
    nodes[n]["layer"] = layer[n]

order = sorted((n for n in nodes if nodes[n]["kind"] != "law"), key=lambda n: (layer[n], n))
users = collections.Counter(e["dst"] for e in edges if e["kind"] != "formalized_by")
law_users = collections.defaultdict(set)
for e in edges:
    if e["kind"] == "formalized_by":
        law_users[e["dst"]].add(e["src"])


def laws_reaching(n, memo={}):
    """Laws whose rules depend on n, directly or through concepts and composed rules."""
    if n in memo:
        return memo[n]
    memo[n] = set()
    s = set(law_users.get(n, ()))
    for e in edges:
        if e["dst"] == n and e["kind"] != "formalized_by":
            s |= laws_reaching(e["src"])
    memo[n] = s
    return s


json.dump({"nodes": sorted(nodes.values(), key=lambda x: (x["layer"], x["id"])), "edges": edges,
           "proof_order": order if not cycles and not unknown_refs and not unresolved_sets else None,
           "cycles": cycles, "unknown_refs": unknown_refs, "unresolved_rule_sets": unresolved_sets},
          open(out / "dag.json", "w"), indent=1)

R = []
p = lambda *x: R.append(" ".join(str(y) for y in x))
kinds = collections.Counter(v["kind"] for v in nodes.values())
p("nodes:", dict(kinds), " edges:", len(edges), dict(collections.Counter(e["kind"] for e in edges)))
p("cycles:", len(cycles), " unresolved references:", len(unknown_refs))
p("rule-set operators requiring the run's resolved member sets:", len(unresolved_sets))
for k in ("concept", "rule", "law"):
    p(f"{k} layers:", dict(sorted(collections.Counter(v["layer"] for v in nodes.values() if v["kind"] == k).items())))
p("")
p("base rules (layer 1: read only atoms and primitives):",
  sum(1 for v in nodes.values() if v["kind"] == "rule" and v["layer"] == 1))
p("concepts, by number of laws that reach them (proved once, reused by each):")
for n in sorted((n for n in nodes if nodes[n]["kind"] == "concept"), key=lambda n: -len(laws_reaching(n))):
    p(f"  {n[8:]:46s} layer {layer[n]}  direct users {users[n]:3d}  laws reached {len(laws_reaching(n))}")
p("composition edges (parent rule -> composed rule):")
for e in sorted(edges, key=lambda e: (e["src"], e["dst"])):
    if e["kind"].startswith("composes"):
        p(f"  {e['src'][5:]:24s} -> {e['dst'][5:]:24s} ({e['kind']}, layers {layer[e['src']]} -> {layer[e['dst']]})")
p("")
p("deepest laws:")
for n in sorted((n for n in nodes if nodes[n]["kind"] == "law"), key=lambda n: -layer[n])[:12]:
    p(f"  {n[4:]:22s} layer {layer[n]}")
(out / "report.txt").write_text("\n".join(R) + "\n")

# Graphviz views: atoms and primitives omitted; one rank per layer, bottom-up.
COL = {"concept": "#cfe8cf", "rule": "#d6e4f5", "law": "#f5e6c8"}
STY = {"uses": "solid", "composes": "bold", "composes_applies": "dashed", "composes_case": "dashed", "formalized_by": "dotted"}


def dot(name, keep):
    L = ["digraph dag {", "rankdir=BT; node [shape=box, style=filled, fontsize=10, fontname=Helvetica];",
         "edge [arrowsize=0.5];"]
    by = collections.defaultdict(list)
    for n in keep:
        by[layer[n] if nodes[n]["kind"] != "law" else layer[n] + 0.5].append(n)
    for lv in sorted(by):
        L.append("{ rank=same; " + " ".join(f'"{n}"' for n in by[lv]) + " }")
    for n in keep:
        k = nodes[n]["kind"]
        lab = n.split(":", 1)[1].replace("drv.", "") + (f"\\n[{len(laws_reaching(n))} laws]" if k == "concept" else "")
        L.append(f'"{n}" [label="{lab}", fillcolor="{COL[k]}"];')
    for e in edges:
        if e["src"] in keep and e["dst"] in keep:
            L.append(f'"{e["src"]}" -> "{e["dst"]}" [style={STY[e["kind"]]}];')
    L.append("}")
    (out / f"{name}.dot").write_text("\n".join(L) + "\n")
    subprocess.run(["dot", "-Tsvg", str(out / f"{name}.dot"), "-o", str(out / f"{name}.svg")], check=False)


skeleton = [n for n in nodes if nodes[n]["kind"] in ("concept", "rule", "law")]
dot("skeleton", skeleton)
chain = set()
for e in edges:
    if e["kind"].startswith("composes"):
        chain |= {e["src"], e["dst"]}
for n in list(chain):
    chain |= {d for d in deps[n] if nodes[d]["kind"] == "concept"}
    chain |= {e["src"] for e in edges if e["kind"] == "formalized_by" and e["dst"] == n}
dot("composition", sorted(chain))
print("\n".join(R))
