"""Small helpers every layer of the harness shares, each defined once: content digests, the time a
record is written, whitespace folding, the count test, a field of a mapping or an object, and the
defects of a saved table of fields. The same input gives the same digest
wherever it is taken."""
from __future__ import annotations

import hashlib
import json
import time
from pathlib import Path


def sha_bytes(b: bytes) -> str:
    """The sha256 of `b`, in hex."""
    return hashlib.sha256(b).hexdigest()


def sha_file(p: Path) -> str:
    """The sha256 of a file's bytes; the file must exist."""
    return sha_bytes(Path(p).read_bytes())


def sha_file_or_none(p: Path) -> str | None:
    """The sha256 of a file's bytes, or None where there is no such file."""
    return sha_bytes(p.read_bytes()) if p.is_file() else None


def sha_json(x) -> str:
    """The sha256 of `x` as JSON with sorted keys and non-ASCII kept, a value JSON cannot hold written
    as its `str`."""
    return sha_bytes(json.dumps(x, sort_keys=True, ensure_ascii=False, default=str).encode())


def sha_json_strict(x) -> str:
    """The sha256 of `x` as JSON with sorted keys and non-ASCII kept; a value JSON cannot hold is an error."""
    return sha_bytes(json.dumps(x, sort_keys=True, ensure_ascii=False).encode())


def sha_json_compact(x) -> str:
    """The sha256 of `x` as compact JSON (no spaces after separators) with sorted keys and non-ASCII kept."""
    return sha_bytes(json.dumps(x, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode())


def now() -> str:
    """The local time a record is written, to the second."""
    return time.strftime("%Y-%m-%dT%H:%M:%S")


def ws(s) -> str:
    """`s` with every run of whitespace written as one space, None as the empty text."""
    return " ".join(str(s or "").split())


def flat(text) -> str:
    """`text` on one line: every run of whitespace written as one space."""
    return " ".join(str(text).split())


def is_count(x) -> bool:
    """A non-negative integer, never a bool."""
    return isinstance(x, int) and not isinstance(x, bool) and x >= 0


def field_of(x, key: str):
    """The field `key` of `x`, whether it is a mapping or an object; None when it has none."""
    return x.get(key) if isinstance(x, dict) else getattr(x, key, None)


def field_defects(saved, fields: dict, name: str | None = None) -> list[str]:
    """Why a saved table (`saved`) does not hold every field of `fields` (field → the test of a legal
    value) with a legal value, in the order of `fields`: it is no object, a field is missing, or a
    value is not legal. Each field is named `name.field` (the bare field when `name` is None), and
    the table `name` (`it` when None)."""
    if not isinstance(saved, dict):
        return [f"`{name}` is not an object" if name else "it is not an object"]
    at = f"{name}." if name else ""
    return [f"`{at}{k}` is missing" if k not in saved else f"`{at}{k}` is {saved[k]!r}, not a legal value"
            for k, legal in fields.items() if k not in saved or not legal(saved[k])]
