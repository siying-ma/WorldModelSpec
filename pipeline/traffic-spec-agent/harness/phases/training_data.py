"""Which laws of a run have training data: a table fixed once, when the run starts, from the run's
fixed recording set (the comparison set `label_check.training_context` fixes), and read from its file
for the run's life.

Reason: a law with training data is repaired on its review findings and its label mismatches in one
session and accepted only when both are clean; a law without is never label-checked, and is accepted
on a clean review alone, counted apart. Which line a law is on must not move during a run, so the
answer is frozen in a file and never computed again while the run lives.

The file is `training_data.json` in the run's directory: one object, law id → `{"has_training_data":
bool, "basis": str, "recordings": [recording ids of the law in the fixed set]}`, every law of the
run's corpus listed. It is written by `ensure` when it does not exist yet, and never rewritten: a later
launch reads it, and is refused when a law of the run is missing from it or the file is not of that
shape. `has_training_data` reads the file and nothing else.

What counts as having training data is the operator's decision (`label_definition`): a plain label,
or a judgment-call label a frozen standard decided (`standard_decided`). The definition in force is
the one function `DEFINITION` names, applied only when a table is first written, so a run keeps the
definition it started with."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Callable

from ..store import jsonl

TABLE_FILE = "training_data.json"


class TableError(ValueError):
    """The frozen table is missing, unreadable, not of its shape, or does not list a law asked about."""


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


def table_file(run_or_dir) -> Path:
    d = run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir
    return Path(d) / TABLE_FILE


def _defects(table) -> list[str]:
    if not isinstance(table, dict):
        return ["the table is not one object"]
    out = []
    for law, e in table.items():
        if not (isinstance(e, dict) and set(e) == {"has_training_data", "basis", "recordings"} and isinstance(e["has_training_data"], bool)
                and isinstance(e["basis"], str) and isinstance(e["recordings"], list)):
            out.append(f"the entry of `{law}` is not {{has_training_data: bool, basis: str, recordings: [...]}}")
    return out


def load(run_or_dir) -> dict[str, dict]:
    """The frozen table, read from its file; `TableError` when it is missing or not of its shape."""
    f = table_file(run_or_dir)
    if not f.is_file():
        raise TableError(f"{f}: the run's training-data table was never written (it is written once, when the run starts)")
    try:
        table = json.loads(f.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        raise TableError(f"{f}: the run's training-data table cannot be read: {e}") from e
    bad = _defects(table)
    if bad:
        raise TableError(f"{f}: " + "; ".join(bad[:4]))
    return table


def ensure(run_or_dir, law_ids, fixed: dict | None) -> dict[str, dict]:
    """The run's table: written from `fixed` when the run has none yet (its first launch), else read
    as it was written, never computed again; a launch whose corpus holds a law the table does not
    list is refused (`TableError`)."""
    f = table_file(run_or_dir)
    if not f.exists():
        table = build(law_ids, fixed)
        jsonl.write_atomic(f, json.dumps(table, indent=1, ensure_ascii=False, sort_keys=True))
        return table
    table = load(run_or_dir)
    missing = sorted(set(law_ids) - set(table))
    if missing:
        raise TableError(f"{f}: the run's training-data table was fixed without {missing[:6]}; start a new run id")
    return table


def written(run_or_dir) -> bool:
    """Whether the run's table has been written (its first launch with the training recordings did)."""
    return table_file(run_or_dir).is_file()


def has_training_data(run_or_dir, law: str) -> bool:
    """Whether `law` has training data, as the run's frozen table says; `TableError` when the table
    is missing or does not list the law. Never computed from the recordings."""
    table = load(run_or_dir)
    if law not in table:
        raise TableError(f"{table_file(run_or_dir)}: `{law}` is not in the run's training-data table")
    return table[law]["has_training_data"]
