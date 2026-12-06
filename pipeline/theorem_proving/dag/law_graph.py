"""Law dependency graph from a run library's exported ASTs (GraphDump: CONCEPT/RULE json lines).

Layers: L0 atoms / measures / primitives; concepts by reference depth; rules (1 + deepest concept, or
deepest referenced rule); laws (the rules naming them). Horizontal law pairs: shared concept, shared
parameter, composition, and IDF-weighted overlap of their leaf vocabulary.
Usage: python3 law_graph.py <graph_dump.tsv> <laws_meta.jsonl> <out_dir>
"""
import collections, itertools, json, math, sys

dump, meta_path, out = sys.argv[1:4]

def walk(x, acc):
    if isinstance(x, dict):
        for k, v in x.items():
            if k == "atom":
                acc["prim" if v.startswith("prim_") else "atom"].add(v)
                if v == "ru_aggregate":
                    for a in x.get("args", []):
                        if isinstance(a, dict) and "lit" in a and "::" in str(a["lit"]):
                            acc["aggregate"].add(a["lit"])
            elif k == "measure": acc["atom"].add(v)
            elif k in ("derived", "quantity"): acc["prim" if v.startswith("prim_") else "concept"].add(v)
            elif k in ("rule", "rule_applies", "rule_case"): acc["rule"].add(v)
            elif k in ("lawful", "required_by"): acc["rule_set"].add(json.dumps(x, sort_keys=True, ensure_ascii=False))
            elif k == "param": acc["param"].add(v)
            elif k == "asm": acc["asm"].add(v)
            elif k == "int": acc["int"].add(v)
            walk(v, acc)
    elif isinstance(x, list):
        for v in x: walk(v, acc)

def refs(obj, *fields):
    acc = collections.defaultdict(set)
    for f in fields: walk(obj[f], acc)
    return acc

concepts, rules = {}, {}
for line in open(dump):
    tag, js = line.rstrip("\n").split("\t", 1)
    o = json.loads(js)
    if tag == "CONCEPT":
        concepts[o["id"]] = {"refs": refs(o, "body"), "params": [p["name"] for p in o["params"]], "kind": o["kind"]}
    else:
        subj = collections.defaultdict(set)
        walk([b["cls"] for b in o["binders"] if b["name"] == "subject"], subj)
        rules[o["id"]] = {"refs": refs(o, "binders", "applicability", "obligation"), "laws": o["laws"],
                          "subject": sorted(subj["aggregate"]) + sorted(a for a in subj["atom"] if a != "ru_aggregate")}
        walk(o.get("cases", []), rules[o["id"]]["refs"])

# concept ids are drv.<family>.<name>; references use the Lean name drv_<family>_<name>
lean = {cid.replace(".", "_"): cid for cid in concepts}
def cid(n): return lean.get(n, n)

missing = [(name, ref) for name, item in list(concepts.items()) + list(rules.items())
           for ref in item["refs"]["concept"] if cid(ref) not in concepts]
missing += [(name, ref) for name, item in rules.items() for ref in item["refs"]["rule"] if ref not in rules]
if missing:
    raise SystemExit(f"unresolved dependencies: {missing}")
unresolved_sets = [(name, formula) for name, item in list(concepts.items()) + list(rules.items())
                   for formula in item["refs"]["rule_set"]]
if unresolved_sets:
    raise SystemExit(f"rule-set operators need the run's resolved member sets: {unresolved_sets}")

memo = {}
def cdepth(c, stack=()):
    if c in memo: return memo[c]
    if c in stack: raise SystemExit(f"concept cycle at {c}")
    ds = [cdepth(cid(d), stack + (c,)) for d in concepts[c]["refs"]["concept"] if cid(d) in concepts]
    memo[c] = 1 + max(ds, default=0)
    return memo[c]
for c in concepts: cdepth(c)

rmemo = {}
def rdepth(r, stack=()):
    if r in rmemo: return rmemo[r]
    if r in stack: raise SystemExit(f"rule cycle at {r}")
    rr = rules[r]["refs"]
    cd = [memo[cid(c)] for c in rr["concept"] if cid(c) in concepts]
    sub = [rdepth(s, stack + (r,)) for s in rr["rule"] if s in rules]
    rmemo[r] = 1 + max(cd + sub, default=0)
    return rmemo[r]
for r in rules: rdepth(r)

# closure of a rule's leaves through concepts and referenced rules
def leaves(r):
    acc = collections.defaultdict(set)
    def addc(c, seen):
        c = cid(c)
        if c in seen or c not in concepts: return
        seen.add(c); acc["concept"].add(c)
        for k, v in concepts[c]["refs"].items():
            if k == "concept":
                for d in v: addc(d, seen)
            elif k != "param": acc[k] |= v  # a concept body's params are its own formals
    def addr(x, seen):
        if x in seen or x not in rules: return
        seen.add(x)
        for k, v in rules[x]["refs"].items():
            if k == "concept":
                for c in v: addc(c, set())
            elif k == "rule":
                acc["rule"] |= v
                for s in v: addr(s, seen)
            else: acc[k] |= v
    addr(r, set())
    return acc

law_rules = collections.defaultdict(list)
for r, d in rules.items():
    for l in d["laws"]: law_rules[l].append(r)
law_leaf = {}
for l, rs in law_rules.items():
    acc = collections.defaultdict(set)
    for r in rs:
        for k, v in leaves(r).items(): acc[k] |= v
    law_leaf[l] = acc
law_depth = {l: max(rmemo[r] for r in rs) for l, rs in law_rules.items()}
law_subject = {l: sorted({x for r in rs for x in rules[r]["subject"]}) for l, rs in law_rules.items()}

meta = {}
for line in open(meta_path):
    d = json.loads(line)
    if d["id"] in law_rules: meta[d["id"]] = d

# ---- horizontal candidates
laws = sorted(law_rules)
df = collections.Counter()
for l in laws:
    for k in ("atom", "prim", "concept", "aggregate"):
        for x in law_leaf[l][k]: df[(k, x)] += 1
N = len(laws)
def wset(l): return {(k, x) for k in ("atom", "prim", "concept", "aggregate") for x in law_leaf[l][k]}
def idf(key): return math.log(N / df[key])
def wjac(a, b):
    inter, union = a & b, a | b
    return sum(idf(k) for k in inter) / max(sum(idf(k) for k in union), 1e-9)

composes = set()
for r, d in rules.items():
    for s in d["refs"]["rule"]:
        if s in rules:
            for a in d["laws"]:
                for b in rules[s]["laws"]:
                    if a != b: composes.add(tuple(sorted((a, b))))

pairs = []
for a, b in itertools.combinations(laws, 2):
    la, lb = law_leaf[a], law_leaf[b]
    sc = sorted(la["concept"] & lb["concept"])
    sp = sorted(la["param"] & lb["param"])
    sg = sorted(la["aggregate"] & lb["aggregate"])
    w = wjac(wset(a), wset(b))
    pairs.append({"a": a, "b": b, "shared_concepts": sc, "shared_params": sp, "shared_aggregates": sg,
                  "composition": (a, b) in composes, "weighted_overlap": round(w, 3),
                  "same_subject": bool(set(law_subject[a]) & set(law_subject[b])),
                  "same_theme": meta.get(a, {}).get("theme") == meta.get(b, {}).get("theme"),
                  "recorded_overlap": b in meta.get(a, {}).get("overlaps", []) or a in meta.get(b, {}).get("overlaps", [])})

# ---- report
R = []
def p(*x): R.append(" ".join(str(y) for y in x))
p(f"rules {len(rules)}  laws {len(law_rules)}  concepts {len(concepts)}")
all_atoms = set().union(*(d["refs"]["atom"] for d in list(rules.values()) + list(concepts.values())))
all_prims = set().union(*(d["refs"]["prim"] for d in list(rules.values()) + list(concepts.values())))
p(f"L0: atoms+measures {len(all_atoms)}  primitives {len(all_prims)}")
p("concept depth:", dict(collections.Counter(memo.values())))
p("rule depth:", dict(sorted(collections.Counter(rmemo.values()).items())))
p("law depth:", dict(sorted(collections.Counter(law_depth.values()).items())))
direct = sum(1 for d in rules.values() if any(cid(c) in concepts for c in d["refs"]["concept"]))
p(f"rules reading >=1 concept directly: {direct}/{len(rules)}")
p(f"rules composing another rule: {sum(1 for d in rules.values() if d['refs']['rule'])}")
users = collections.Counter(cid(c) for d in rules.values() for c in d["refs"]["concept"])
cusers = collections.Counter(cid(c) for d in concepts.values() for c in d["refs"]["concept"])
p("concept fan-in (rules directly / concepts):")
for c in sorted(concepts, key=lambda c: -users[c]):
    lawn = sum(1 for l in laws if c in law_leaf[l]["concept"])
    p(f"  {c:48s} depth {memo[c]}  rules {users[c]:3d}  concepts {cusers[c]}  laws(closure) {lawn}")
p(f"laws with multiple rules: {sum(1 for rs in law_rules.values() if len(rs) > 1)}")
p(f"rules with multiple laws: {sum(1 for d in rules.values() if len(d['laws']) > 1)}")
p(f"distinct parameters: {len(set().union(*(law_leaf[l]['param'] for l in laws)))}")
pc = collections.Counter(x for l in laws for x in law_leaf[l]["param"])
p("parameter fan-out (laws reading it): " + str(dict(sorted(collections.Counter(min(v, 10) for v in pc.values()).items()))) + "  (10 = 10 or more)")
p("subject classes:", collections.Counter(x for l in laws for x in law_subject[l]).most_common(12))
p("parameters read by most laws:", pc.most_common(12))
rec = [x for x in pairs if x["recorded_overlap"]]
p(f"law pairs {len(pairs)}; recorded overlap pairs inside this library {len(rec)}")
for key, pred in [("shared concept", lambda x: x["shared_concepts"]),
                  ("shared parameter", lambda x: x["shared_params"]),
                  ("composition", lambda x: x["composition"]),
                  ("weighted overlap >= 0.5", lambda x: x["weighted_overlap"] >= 0.5),
                  ("overlap>=0.5, same subject, no composition", lambda x: x["weighted_overlap"] >= 0.5 and x["same_subject"] and not x["composition"]),
                  ("weighted overlap >= 0.35", lambda x: x["weighted_overlap"] >= 0.35)]:
    sel = [x for x in pairs if pred(x)]
    hit = sum(1 for x in rec if pred(x))
    p(f"  {key:26s} pairs {len(sel):5d}  same theme {sum(x['same_theme'] for x in sel):5d}  recorded overlaps covered {hit}/{len(rec)}")
p("recorded overlap pairs: weighted overlap / shared concepts")
for x in sorted(rec, key=lambda x: -x["weighted_overlap"]):
    p(f"  {x['a']:22s} {x['b']:22s} {x['weighted_overlap']:.3f}  {','.join(x['shared_concepts']) or '-'}")
p("top 30 candidate pairs (same subject, not composition) by weighted overlap:")
for x in sorted([x for x in pairs if x["same_subject"] and not x["composition"]], key=lambda x: -x["weighted_overlap"])[:30]:
    p(f"  {x['a']:22s} {x['b']:22s} {x['weighted_overlap']:.3f}  theme {'=' if x['same_theme'] else '≠'}  {','.join(x['shared_concepts']) or '-'}")

open(f"{out}/law_graph_report.txt", "w").write("\n".join(R) + "\n")
json.dump({"concepts": {c: {"depth": memo[c], "refs": {k: sorted(v) for k, v in concepts[c]["refs"].items()}} for c in concepts},
           "rules": {r: {"depth": rmemo[r], "laws": d["laws"], "refs": {k: sorted(v) for k, v in d["refs"].items()}} for r, d in rules.items()},
           "laws": {l: {"depth": law_depth[l], "subject": law_subject[l], "rules": law_rules[l], "theme": meta.get(l, {}).get("theme")} for l in laws}},
          open(f"{out}/law_graph.json", "w"), indent=1)
json.dump(sorted(pairs, key=lambda x: -x["weighted_overlap"]), open(f"{out}/law_pairs.json", "w"), indent=1)
print("\n".join(R))
