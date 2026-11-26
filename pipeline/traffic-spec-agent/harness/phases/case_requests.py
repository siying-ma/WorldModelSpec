"""Returns asked of a node that does not declare a case another node reads.

A composition naming a case its target does not declare is never read as absent: the validator
returns the caller (`validate_a.MISSING_CASE`), and the target goes back to its planner with the
request. A request is counted per (caller, target, case) and per version of the target: at most
`LIMIT` returns of one version, and the count starts again when the target's version changes. After
the limit a gap is filed on the caller, naming the caller, the target, the case, the target's
version and the returns made, and the caller is blocked on it. A request is its own budget: the
return counts none of the target's plan attempts, nor the caller's when case requests are its only
defects, and a request held while the caller or the target waits for the operator counts no return
and holds such a caller with it. So no request loops: every version of a target that is not
accepted is the one version `unaccepted`, and an accepted record is never replaced under its id by
a plan, so a (caller, target, case) makes at most `LIMIT` returns before the target's accepted
record changes, then the gap blocks the caller; a hold ends only by the operator's decision."""
from __future__ import annotations
import json
from pathlib import Path

#: The returns of one target version asked by one (caller, case) before a gap is filed on the caller.
LIMIT = 2


def key(caller: str, target: str, case: str) -> str:
    return f"{caller}|{target}|{case}"


def spent(state: dict, caller: str, target: str, case: str, version: str) -> bool:
    """Whether the `LIMIT` returns of this target version were made for this (caller, case)."""
    e = state.get(key(caller, target, case))
    return e is not None and e.get("version") == version and e["returns"] >= LIMIT


def decide(state: dict, caller: str, target: str, case: str, version: str) -> tuple[str, int]:
    """`("return", n)` when the target goes back to its planner (the n-th return of this version), or
    `("gap", n)` once `LIMIT` returns of this version were made; `state` is updated."""
    k = key(caller, target, case)
    e = state.get(k)
    if e is None or e.get("version") != version:
        e = {"version": version, "returns": 0}
    if e["returns"] < LIMIT:
        e["returns"] += 1
        state[k] = e
        return "return", e["returns"]
    e["gap"] = True
    state[k] = e
    return "gap", e["returns"]


def load(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def save(path: Path, state: dict) -> None:
    path.write_text(json.dumps(state, indent=1, sort_keys=True) + "\n", encoding="utf-8")


def target_version(nodes: dict[str, dict], target: str) -> str:
    """The version of the target a request is counted against: the digest of its accepted record, or
    `unaccepted`."""
    from .integrate import _digest, semantic_record
    rec = nodes.get(target)
    return _digest(semantic_record(rec))[:24] if rec is not None else "unaccepted"
