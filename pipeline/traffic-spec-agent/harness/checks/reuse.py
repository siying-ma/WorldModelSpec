"""Structural reuse checks on Core's exported, unexpanded syntax.

These checks recognize literal instances of a catalogued body, with capture-free
argument/parameter substitution and alpha-renaming. They do not decide whether two
different formulas or two legal duties mean the same thing.
"""
from __future__ import annotations


def subtrees(tree, path=""):
    """Syntax objects with their location; explicit calls remain opaque."""
    if isinstance(tree, dict):
        yield path, tree
        if any(k in tree for k in ("derived", "quantity", "rule", "rule_applies", "rule_case")):
            return
        for k, value in tree.items():
            yield from subtrees(value, f"{path}.{k}" if path else k)
    elif isinstance(tree, list):
        for i, value in enumerate(tree):
            yield from subtrees(value, f"{path}[{i}]")


def instance(body, tree, args, params):
    """Return a capture-free substitution, or None. No arithmetic or boolean rewriting."""
    formals = {a["name"]: a for a in args}
    parameters = {p["name"] for p in params}
    actual_args, actual_params = {}, {}

    def bind(table, name, value):
        if name in table:
            return table[name] == value
        table[name] = value
        return True

    def mentions(x, bound):
        if isinstance(x, list):
            return any(mentions(y, bound) for y in x)
        if isinstance(x, dict):
            return any((k in ("var", "subject", "distance_while", "heading_since", "who") and v in bound)
                       if isinstance(v, str) else mentions(v, bound) for k, v in x.items())
        return False

    def variable(name, value, env):
        if name in env:
            return value == {"var": env[name]}
        if name not in formals:
            return value == {"var": name}
        if not isinstance(value, dict) or len(value) != 1 or mentions(value, set(env.values())):
            return False
        formal = formals[name]
        sort = formal.get("sort")
        if isinstance(sort, dict):
            values, sort = sort.get("values", []), sort.get("sort")
        else:
            values = formal.get("values", [])
        if "var" not in value:
            if sort == "literal" and "lit" in value and value["lit"] in values:
                pass
            elif sort == "nat" and "nat" in value:
                pass
            else:
                return False
        return bind(actual_args, name, value)

    def walk(pattern, value, env):
        if isinstance(pattern, list):
            return isinstance(value, list) and len(pattern) == len(value) and all(
                walk(p, v, env) for p, v in zip(pattern, value))
        if not isinstance(pattern, dict):
            return pattern == value
        if set(pattern) == {"param"} and pattern["param"] in parameters:
            # A parameter is a Term, never a Formula or an Arg.
            term_keys = {"lit", "param", "measure", "quantity", "distance_while", "since_rise",
                         "heading_since", "aggregate", "add", "sub", "mul", "div", "neg", "abs", "cond"}
            return (isinstance(value, dict) and bool(term_keys & value.keys())
                    and not mentions(value, set(env.values()))
                    and bind(actual_params, pattern["param"], value))
        if set(pattern) == {"var"}:
            return variable(pattern["var"], value, env)
        if not isinstance(value, dict) or pattern.keys() != value.keys():
            return False
        binder = next((k for k in ("exists_user", "forall_user", "exists_region", "forall_region",
                                  "exists_device", "forall_device", "aggregate") if k in pattern), None)
        scoped = env
        binder_key = None
        if binder:
            binder_key = binder if binder.endswith("user") else "var"
            scoped = {**env, pattern[binder_key]: value[binder_key]}
            # Distinct nested binders must stay distinct; otherwise a captured
            # outer reference could masquerade as an alpha-renaming.
            if value[binder_key] in env.values():
                return False
        for key, p in pattern.items():
            if key == binder_key:
                continue
            v = value[key]
            if key in ("subject", "distance_while", "heading_since", "who") and isinstance(p, str):
                if not isinstance(v, str) or not variable(p, {"var": v}, env):
                    return False
            elif not walk(p, v, scoped if binder and key in ("body", "where", "of") else env):
                return False
        return True

    if walk(body, tree, {}) and set(actual_args) == set(formals) and set(actual_params) == parameters:
        return {"args": actual_args, "params": actual_params}
    return None


def inline_concepts(tree, catalogue, *, exclude=()):
    """Literal copies of nontrivial accepted concept bodies in raw syntax.

    Atomic wrappers and constants are left to planning: treating every atom as an
    inline concept would forbid using the vocabulary itself. Calls are never
    expanded here, so legitimate reuse cannot trigger this check.
    """
    patterns = []
    for cid, rec in sorted(catalogue.items()):
        body = rec.get("body_json", rec.get("body"))
        if (cid in exclude or rec.get("fenced") or not isinstance(body, dict)
                or any(k in body for k in ("atom", "measure", "param", "lit", "derived", "quantity"))):
            continue
        patterns.append((cid, rec, body))
    matches = []
    for path, subtree in subtrees(tree):
        for cid, rec, body in patterns:
            actuals = instance(body, subtree, rec.get("args", []), rec.get("params", []))
            if actuals is not None:
                matches.append({"path": path or "body", "concept": cid, **actuals})
    return matches


def inline_defects(tree, catalogue, **kwargs):
    """Enforce only copies whose substitution is established.

    A parameterized structural match alone is insufficient: a speed limit and a
    halt tolerance can have the same formula shape. Require an explicit call with
    the identical actuals elsewhere in the submitted syntax in that case.
    """
    calls = []

    def collect(x):
        if isinstance(x, dict):
            if "derived" in x or "quantity" in x:
                calls.append(x)
            for value in x.values():
                collect(value)
        elif isinstance(x, list):
            for value in x:
                collect(value)

    collect(tree)
    matches = []
    for match in inline_concepts(tree, catalogue, **kwargs):
        rec = catalogue[match["concept"]]
        actual_args = [match["args"][a["name"]] for a in rec.get("args", [])]
        actual_params = [match["params"][p["name"]] for p in rec.get("params", [])]
        if not actual_params or any((c.get("derived") or c.get("quantity")) == match["concept"].replace(".", "_")
                                    and c.get("args", []) == actual_args and c.get("params", []) == actual_params for c in calls):
            matches.append(match)
    return [f"{m['path']}: inline body of accepted `{m['concept']}`; claim and call that concept "
            "with these arguments and parameters instead of copying its formula: "
            f"{m['args']}, {m['params']}" for m in matches]
