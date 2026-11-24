"""Which laws of a run have training data: a table fixed once, when the run starts, from the run's
fixed recording set (the comparison set `label_check.training_context` fixes), and read from its file
for the run's life.

Reason: a law with training data is repaired on its review findings and its label mismatches in one
session and accepted only when both are clean; a law without is never label-checked, and is accepted
on a clean review alone, counted apart. Which line a law is on must not move during a run, so the
answer is frozen in a file and never computed again while the run lives.

The file is `training_data.json` in the run's directory: one object `{"definition": the name of the
definition that built it, "fixed_set": the digest of the fixed recording set it was built from,
"digest": the digest of its `laws`, "laws": law id → {"has_training_data": bool, "basis": str,
"recordings": [recording ids of the law in the fixed set]}}`, every law of the run's corpus listed. It
is written by `ensure` at the run's first launch that fixes its recording set (the first labels
launch), and never rewritten: a later launch reads it, and is refused when the file is not of that
shape, its digest does not match its laws, its fixed set is not the run's, or a law of the run is
missing from it. `has_training_data` reads the verified file and nothing else.

Only an estimate of what is pending may be made without the table (`written` False). A label check,
a repair or an acceptance that reads it needs it verified (`load`, `refusal`): a missing or invalid
table is a refusal of the harness, never read as a law without training data.

What counts as having training data is the operator's decision (`label_definition`): a plain label,
or a judgment-call label a frozen standard decided (`standard_decided`). The definition in force is
the one function `DEFINITION` names, applied only when a table is first written, so a run keeps the
definition it started with."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Callable

from ..store import jsonl

TABLE_FILE = "training_data.json"


class TableError(ValueError):
    """The frozen table is missing, unreadable, not of its shape, not the one its digests record, or
    does not list a law asked about."""


def _digest(x) -> str:
    return hashlib.sha256(json.dumps(x, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()


def definition_name(fn=None) -> str:
    """The name the table records for a definition (`DEFINITION` by default): its module and name."""
    fn = DEFINITION if fn is None else fn
    return f"{getattr(fn, '__module__', '?')}.{getattr(fn, '__qualname__', getattr(fn, '__name__', repr(fn)))}"


def fixed_digest(fixed: dict | None) -> str | None:
    """The digest of the fixed recording set a table is built from (its laws and cases), None without one."""
    return None if fixed is None else _digest({"laws": (fixed or {}).get("laws") or {}, "cases": (fixed or {}).get("cases") or {}})


def standard_decided(label: dict) -> bool:
    """Whether a judgment-call label was decided by a frozen standard: the producer's measured value
    lies outside the error band of the frozen p0 threshold under the run's declared model, so the
    standard, not a judgment, gives its verdict. The fact this needs is that decision itself, carried
    with the label by the dataset; no dataset carries it yet, so no label is decided by a standard
    and this is False for every label."""
    return False


def label_definition(law: str, entry: dict | None, cases: dict) -> tuple[bool, str]:
    """The operator's definition: a law has training data when its fixed recording set holds at least
    one label that is either a plain label (an explicit verdict that is no judgment call) or a
    judgment-call label decided by a frozen standard (`standard_decided`). Returns (has training
    data, the basis in words)."""
    recordings = list((entry or {}).get("recordings", []))
    labelled = [(r, cases.get(r) or {}) for r in recordings if (cases.get(r) or {}).get("verdict") is not None]
    plain = [r for r, c in labelled if not c.get("judgment_call")]
    calls = [r for r, c in labelled if c.get("judgment_call")]
    decided = [r for r, c in labelled if c.get("judgment_call") and standard_decided(c)]
    return bool(plain or decided), (f"labels: {len(plain)} plain label(s), {len(calls)} judgment call(s) of which "
                                    f"{len(decided)} decided by a frozen standard, {len(recordings)} recording(s) in the fixed set")


#: The definition of "has training data" in force: `(law, its entry of the fixed set's `laws` or None,
#: the fixed set's `cases`) -> (bool, basis)`. It is applied only when a run's table is first written.
DEFINITION: Callable[[str, dict | None, dict], tuple[bool, str]] = label_definition


def build(law_ids, fixed: dict | None) -> dict[str, dict]:
    """The table of `law_ids` from the run's fixed recording set (`fixed`, the comparison set; None for
    a run with no training dataset, where no law has training data), by `DEFINITION`."""
    laws, cases = ((fixed or {}).get("laws") or {}), ((fixed or {}).get("cases") or {})
    out = {}
    for law in sorted(set(law_ids)):
        if fixed is None:
            has, basis = False, "no training dataset: the run fixed no recording set"
        else:
            has, basis = DEFINITION(law, laws.get(law), cases)
        out[law] = {"has_training_data": bool(has), "basis": str(basis), "recordings": sorted((laws.get(law) or {}).get("recordings", []))}
    return out


def record(laws: dict[str, dict], fixed: dict | None) -> dict:
    """The file's content for the table `laws` built from `fixed`: the definition's name, the fixed
    set's digest, the table's digest and the table."""
    return {"definition": definition_name(), "fixed_set": fixed_digest(fixed), "digest": _digest(laws), "laws": laws}


def table_file(run_or_dir) -> Path:
    d = run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir
    return Path(d) / TABLE_FILE


def _defects(rec) -> list[str]:
    if not isinstance(rec, dict) or set(rec) != {"definition", "fixed_set", "digest", "laws"}:
        return ["the file is not one object {definition, fixed_set, digest, laws}"]
    out = []
    if not isinstance(rec["definition"], str) or not rec["definition"]:
        out.append("it records no definition")
    if not isinstance(rec["laws"], dict):
        return out + ["its `laws` is not one object"]
    for law, e in rec["laws"].items():
        if not (isinstance(e, dict) and set(e) == {"has_training_data", "basis", "recordings"} and isinstance(e["has_training_data"], bool)
                and isinstance(e["basis"], str) and isinstance(e["recordings"], list)):
            out.append(f"the entry of `{law}` is not {{has_training_data: bool, basis: str, recordings: [...]}}")
    if not out and rec["digest"] != _digest(rec["laws"]):
        out.append(f"its laws do not give the digest it records ({str(rec['digest'])[:16]}): it was changed after it was written")
    return out


def read(run_or_dir) -> dict:
    """The table's whole record (definition, fixed set, digest, laws), verified; `TableError` when it
    is missing, unreadable, not of its shape or not the one its digest records."""
    f = table_file(run_or_dir)
    if not f.is_file():
        raise TableError(f"{f}: the run's training-data table was never written (it is written once, by the run's first labels launch)")
    try:
        rec = json.loads(f.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        raise TableError(f"{f}: the run's training-data table cannot be read: {e}") from e
    bad = _defects(rec)
    if bad:
        raise TableError(f"{f}: " + "; ".join(bad[:4]))
    return rec


def load(run_or_dir) -> dict[str, dict]:
    """The frozen table (law → entry), read from its verified file (`read`)."""
    return read(run_or_dir)["laws"]


def refusal(run_or_dir) -> str | None:
    """Why the run's table may not be used for a label check, a repair or an acceptance (missing or
    invalid), or None."""
    try:
        read(run_or_dir)
    except TableError as e:
        return str(e)
    return None


def ensure(run_or_dir, law_ids, fixed: dict | None) -> dict[str, dict]:
    """The run's table: written from `fixed` when the run has none yet (its first launch that fixes
    its recording set), else read as it was written and verified, never computed again; a launch whose
    fixed set is not the one the table was built from, or whose corpus holds a law the table does not
    list, is refused (`TableError`)."""
    f = table_file(run_or_dir)
    if not f.exists():
        table = build(law_ids, fixed)
        jsonl.write_atomic(f, json.dumps(record(table, fixed), indent=1, ensure_ascii=False, sort_keys=True))
        return table
    rec = read(run_or_dir)
    if rec["fixed_set"] != fixed_digest(fixed):
        raise TableError(f"{f}: the run's training-data table was built from another fixed recording set "
                         f"({str(rec['fixed_set'])[:16]}, now {str(fixed_digest(fixed))[:16]}); start a new run id")
    missing = sorted(set(law_ids) - set(rec["laws"]))
    if missing:
        raise TableError(f"{f}: the run's training-data table was fixed without {missing[:6]}; start a new run id")
    return rec["laws"]


def identity(run_or_dir) -> dict | None:
    """What a report records of the run's table: its definition's name and its digest; None before
    it is written; `TableError` when it is invalid."""
    if not written(run_or_dir):
        return None
    rec = read(run_or_dir)
    return {"definition": rec["definition"], "digest": rec["digest"], "fixed_set": rec["fixed_set"]}


def written(run_or_dir) -> bool:
    """Whether the run's table file exists (its first labels launch wrote it): for an estimate of what
    is pending only; a check, a repair or an acceptance verifies it (`refusal`)."""
    return table_file(run_or_dir).is_file()


def has_training_data(run_or_dir, law: str) -> bool:
    """Whether `law` has training data, as the run's verified frozen table says; `TableError` when the
    table is missing or invalid or does not list the law. Never computed from the recordings."""
    table = load(run_or_dir)
    if law not in table:
        raise TableError(f"{table_file(run_or_dir)}: `{law}` is not in the run's training-data table")
    return table[law]["has_training_data"]
