"""The operator's readings record: `config/operator_readings.json`, which the operator alone writes and
the harness only reads. It holds the operator's rulings on, and open questions about, the reading of
particular words of particular laws: `{"version": <int>, "entries": [...]}`. An absent file is the
normal state and means no entries.

An entry:
- `id`, unique in the file;
- `status`, `approved` (a ruling) or `pending` (an open question);
- `scope`: `law` (a law id), `source` (the id of the source the words are in: the law itself, another
  posted law shown with it, or a posted definition), `quote` (the exact words the entry is about),
  `occurrence` (which occurrence of the quote in the source, counted from 1, overlapping matches
  included; required when the quote occurs more than once), `source_sha256` (`source_digest` of the
  posted text of the source the entry was decided on: the sha256 of that text in NFC with each run of
  whitespace written as one space, so a definition's text and a law's give the same digest flattened
  or not; a caller passes each source's posted text, also for a law it shows only in part), and
  optionally `node` and `branch`, a location hint that never by itself makes the entry apply;
- `text`: for an approved entry the ruling, for a pending entry the precise question, never a default
  answer;
- an approved entry carries `basis` (where the ruling is recorded) and `decided_on` (an ISO date); a
  pending entry carries `opened_on` (an ISO date) and none of the fields of an answer;
- optionally `supersedes`, the id of the entry it replaces. An entry no other entry supersedes is
  effective; only effective entries apply.

`load` refuses (`Refused`) a file of the wrong schema, a duplicated id, an approved entry without its
basis or date, a pending entry carrying an answer, a supersession of an unknown id or a cycle of
them, and two effective approved entries on one law, source, quote and occurrence with different
texts. File order decides nothing: entries are read and digested by id.

`entries_for` returns, as the record's mappings, the effective entries whose law is shown and whose
source is shown, each checked against the source text shown: a source text whose digest is not the
entry's (the ruling is stale) or a quote not found at its occurrence refuses, never drops the entry.
An entry whose law is shown but whose source is not bears on nothing shown and is not returned.
Quotes are found in the flattened texts.

The record's digest is a semantic input of a run (`semantic_digest`): an absent file adds none, so a
run started without the record stays resumable, and a record added, changed or removed later makes
the run unresumable. A run does not start on a record `load` refuses, nor on one with an effective
entry on a law of its corpus whose source is no posted law or definition of that corpus, whose source
text is stale or whose quote is not at its occurrence (`corpus_refusals`). The digest of the effective entries on the laws a review shows enters that
review's key. Nothing in the harness writes the record: a reading a rule declares is never an
approved entry."""
from __future__ import annotations

import datetime
import hashlib
import json
import re
import unicodedata
from dataclasses import dataclass, field
from pathlib import Path

PATH = Path(__file__).resolve().parents[2] / "config" / "operator_readings.json"
STATUSES = ("approved", "pending")
#: Fields an answer would be written in: a pending entry carrying any of them carries a default answer.
ANSWER_FIELDS = ("answer", "default", "default_answer", "proposed_answer", "ruling", "basis", "decided_on")
_DATE = r"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"
_TEXT = {"type": "string", "minLength": 1, "pattern": r"\S"}

SCHEMA = {
    "$schema": "https://json-schema.org/draft/2020-12/schema",
    "type": "object",
    "additionalProperties": False,
    "required": ["version", "entries"],
    "properties": {
        "version": {"type": "integer", "minimum": 1},
        "entries": {"type": "array", "items": {"$ref": "#/$defs/entry"}},
    },
    "$defs": {
        "entry": {
            "type": "object",
            "additionalProperties": False,
            "required": ["id", "status", "scope", "text"],
            "properties": {
                "id": {"type": "string", "pattern": r"^[A-Za-z][A-Za-z0-9._-]{0,63}$"},
                "status": {"enum": list(STATUSES)},
                "scope": {"$ref": "#/$defs/scope"},
                "text": _TEXT,
                "basis": _TEXT,
                "decided_on": {"type": "string", "pattern": _DATE},
                "opened_on": {"type": "string", "pattern": _DATE},
                "supersedes": {"type": "string", "minLength": 1},
            },
            "allOf": [
                {"if": {"properties": {"status": {"const": "approved"}}},
                 "then": {"required": ["basis", "decided_on"]},
                 "else": {"required": ["opened_on"], "not": {"anyOf": [{"required": ["basis"]}, {"required": ["decided_on"]}]}}},
            ],
        },
        "scope": {
            "type": "object",
            "additionalProperties": False,
            "required": ["law", "source", "quote", "source_sha256"],
            "properties": {
                "law": {"type": "string", "minLength": 1},
                "source": {"type": "string", "minLength": 1},
                "quote": _TEXT,
                "occurrence": {"type": "integer", "minimum": 1},
                "source_sha256": {"type": "string", "pattern": r"^[0-9a-f]{64}$"},
                "node": {"type": "string", "minLength": 1},
                "branch": {"type": "string", "minLength": 1},
            },
        },
    },
}


class Refused(ValueError):
    """The record cannot be used: `code` names the case (`schema`, `duplicate_id`, `approved_incomplete`,
    `pending_default`, `supersedes`, `conflict`, `stale_source`, `quote_not_found`, `occurrence`)."""

    def __init__(self, code: str, msg: str):
        super().__init__(f"{code}: {msg}")
        self.code = code


@dataclass(frozen=True)
class Entry:
    id: str
    status: str
    law: str
    source: str
    quote: str
    occurrence: int | None
    source_sha256: str
    text: str
    node: str | None = None
    branch: str | None = None
    basis: str | None = None
    decided_on: str | None = None
    opened_on: str | None = None
    supersedes: str | None = None
    raw: dict = field(default_factory=dict, compare=False, repr=False)


@dataclass(frozen=True)
class Record:
    version: int | None = None
    entries: tuple[Entry, ...] = ()
    present: bool = False

    def effective(self) -> tuple[Entry, ...]:
        """The entries no other entry supersedes, by id."""
        gone = {e.supersedes for e in self.entries if e.supersedes}
        return tuple(e for e in self.entries if e.id not in gone)


def flat(text) -> str:
    """The text in NFC with each run of whitespace written as one space."""
    return " ".join(unicodedata.normalize("NFC", str(text)).split())


def source_digest(text: str) -> str:
    """The `source_sha256` of a source text: the sha256 of its UTF-8 bytes once flattened (`flat`)."""
    return hashlib.sha256(flat(text).encode("utf-8")).hexdigest()


def occurrences(text: str, quote: str) -> list[int]:
    """Start offsets of every occurrence of the quote in the text, both flattened, overlapping ones included."""
    h, n = flat(text), flat(quote)
    out, i = [], (h.find(n) if n else -1)
    while i >= 0:
        out.append(i)
        i = h.find(n, i + 1)
    return out


def _validator():
    from jsonschema import Draft202012Validator
    return Draft202012Validator(SCHEMA)


def _entry(d: dict) -> Entry:
    s = d["scope"]
    return Entry(id=d["id"], status=d["status"], law=s["law"], source=s["source"], quote=s["quote"], occurrence=s.get("occurrence"),
                 source_sha256=s["source_sha256"], text=d["text"], node=s.get("node"), branch=s.get("branch"), basis=d.get("basis"),
                 decided_on=d.get("decided_on"), opened_on=d.get("opened_on"), supersedes=d.get("supersedes"), raw=d)


def parse(data, where: str = "the record") -> Record:
    """The record of already parsed JSON `data` (see `load`)."""
    entries = data.get("entries") if isinstance(data, dict) else None
    for i, d in enumerate(entries if isinstance(entries, list) else [], 1):
        if not isinstance(d, dict):
            continue
        name = d.get("id", f"entry {i}")
        if d.get("status") == "pending":
            given = [k for k in ANSWER_FIELDS if k in d]
            if given:
                raise Refused("pending_default", f"{where}: the pending entry {name!r} carries an answer ({', '.join(given)}); "
                                                 "a pending entry states its question only")
        if d.get("status") == "approved":
            lacking = [k for k in ("basis", "decided_on") if not (isinstance(d.get(k), str) and d[k].strip())]
            if lacking:
                raise Refused("approved_incomplete", f"{where}: the approved entry {name!r} lacks {' and '.join(lacking)}")
    errors = sorted(_validator().iter_errors(data), key=lambda e: [str(x) for x in e.absolute_path])
    if errors:
        e = errors[0]
        raise Refused("schema", f"{where}: at {'/'.join(map(str, e.absolute_path)) or '(top)'}: {e.message}")
    for d in data["entries"]:
        for k in ("decided_on", "opened_on"):
            if k in d:
                try:
                    datetime.date.fromisoformat(d[k])
                except ValueError:
                    raise Refused("schema", f"{where}: {d['id']}: `{k}` {d[k]!r} is not an ISO date") from None
    ids = [d["id"] for d in data["entries"]]
    dup = sorted({i for i in ids if ids.count(i) > 1})
    if dup:
        raise Refused("duplicate_id", f"{where}: ids given more than once: {', '.join(dup)}")
    entries = tuple(sorted((_entry(d) for d in data["entries"]), key=lambda e: e.id))
    by_id = {e.id: e for e in entries}
    for e in entries:
        if e.supersedes is None:
            continue
        if e.supersedes not in by_id or e.supersedes == e.id:
            raise Refused("supersedes", f"{where}: {e.id} supersedes {e.supersedes!r}, which is no other entry of the record")
        seen, at = {e.id}, by_id[e.supersedes]
        while at is not None:
            if at.id in seen:
                raise Refused("supersedes", f"{where}: the supersessions from {e.id} form a cycle")
            seen.add(at.id)
            at = by_id.get(at.supersedes) if at.supersedes else None
    record = Record(data["version"], entries, True)
    scopes: dict[tuple, Entry] = {}
    for e in record.effective():
        if e.status != "approved":
            continue
        k = (e.law, e.source, flat(e.quote), e.occurrence or 1)
        other = scopes.setdefault(k, e)
        if other is not e and flat(other.text) != flat(e.text):
            raise Refused("conflict", f"{where}: {other.id} and {e.id} are effective approved rulings on `{e.law}`, source "
                                      f"`{e.source}`, “{flat(e.quote)}” occurrence {e.occurrence or 1}, with different texts, "
                                      "and neither supersedes the other")
    return record


def load(path: Path | str | None = None) -> Record:
    """The record at `path` (`PATH` when None), read whole: an absent file is the empty record; an
    unreadable one, or one `parse` refuses, raises `Refused`."""
    p = Path(path or PATH)
    if not p.exists():
        return Record()
    try:
        data = json.loads(p.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as e:
        raise Refused("schema", f"{p}: not readable as JSON: {e}") from e
    return parse(data, str(p))


_CACHE: dict = {}


def current(path: Path | str | None = None) -> Record:
    """`load` of the record, read again only when the file's size or modification time changed."""
    p = Path(path or PATH)
    try:
        st = p.stat()
        stamp = (st.st_size, st.st_mtime_ns)
    except FileNotFoundError:
        stamp = None
    hit = _CACHE.get(str(p))
    if hit is not None and hit[0] == stamp:
        return hit[1]
    record = load(p)
    _CACHE[str(p)] = (stamp, record)
    return record


def canonical(record: Record) -> dict:
    return {"version": record.version, "entries": [e.raw for e in sorted(record.entries, key=lambda e: e.id)]}


def digest(record: Record) -> str:
    """The canonical sha256 of a record: its version and its entries by id, each with sorted keys."""
    text = json.dumps(canonical(record), sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def for_laws(record: Record, laws) -> list[Entry]:
    """The effective entries whose `law` is one of `laws`, by id; no source is checked."""
    laws = set(laws)
    return [e for e in record.effective() if e.law in laws]


def resolve(e: Entry, text: str) -> None:
    """Refuse the entry against its source's `text`: a source digest not the entry's, a quote not
    found, a recurring quote with no occurrence, or an occurrence beyond the quote's count."""
    if source_digest(text) != e.source_sha256:
        raise Refused("stale_source", f"{e.id}: the text of `{e.source}` is not the one the entry was decided on "
                                      f"(sha256 {source_digest(text)[:16]}, the entry's {e.source_sha256[:16]}): the ruling is stale")
    n = len(occurrences(text, e.quote))
    if n == 0:
        raise Refused("quote_not_found", f"{e.id}: “{flat(e.quote)}” is not in `{e.source}`")
    if e.occurrence is None and n > 1:
        raise Refused("occurrence", f"{e.id}: “{flat(e.quote)}” occurs {n} times in `{e.source}` and the entry names no occurrence")
    if e.occurrence is not None and e.occurrence > n:
        raise Refused("occurrence", f"{e.id}: occurrence {e.occurrence}, but “{flat(e.quote)}” occurs {n} time(s) in `{e.source}`")


def entries_for(record: Record, laws: dict[str, str], sources: dict[str, str]) -> list[dict]:
    """The effective entries whose law is a key of `laws` and whose source is shown (a key of
    `sources`, else of `laws`), by id, each checked by `resolve` against that source's text and
    returned as its mapping in the record (a copy). An entry whose source is not shown bears on
    nothing shown and is not returned."""
    out = []
    for e in for_laws(record, laws):
        text = sources[e.source] if e.source in sources else laws.get(e.source)
        if text is None:
            continue
        resolve(e, text)
        out.append(json.loads(json.dumps(e.raw)))
    return out


def corpus_refusals(record: Record, laws: dict[str, str], definitions: dict[str, str], whole: bool = True) -> list[str]:
    """Why effective entries do not resolve against a corpus (`laws` and `definitions`, {id: posted
    text}): a law not in it (only with `whole`; a corpus that is a subset leaves such an entry out), a
    source that is no law or definition of it, or a `resolve` refusal against the source's text."""
    out = []
    for e in record.effective():
        if e.law not in laws:
            if whole:
                out.append(f"{e.id}: `{e.law}` is not a posted law")
            continue
        text = laws.get(e.source, definitions.get(e.source))
        if text is None:
            out.append(f"{e.id}: source `{e.source}` is no posted law or definition")
            continue
        try:
            resolve(e, text)
        except Refused as x:
            out.append(str(x))
    return out


def _stamp(p: Path):
    try:
        st = p.stat()
        return (str(p), st.st_size, st.st_mtime_ns)
    except FileNotFoundError:
        return (str(p), None)


_RESOLVED: dict = {}


def semantic_digest(path: Path | str | None = None, laws: Path | str | None = None) -> str | None:
    """The run's semantic input for the record: its digest, or None when the file is absent. A record
    `load` refuses, or one with an entry `corpus_refusals` refuses on the run's corpus (`laws`, its
    `definitions.jsonl` beside it; not checked when None), stops the caller."""
    p = Path(path or PATH)
    try:
        record = current(p)
    except Refused as e:
        raise SystemExit(f"[operator readings] {p} cannot be used: {e}") from e
    if not record.present:
        return None
    if laws is not None:
        lp = Path(laws)
        stamp = (_stamp(p), _stamp(lp), _stamp(lp.with_name("definitions.jsonl")))
        if _RESOLVED.get(stamp) is None:
            from . import corpus
            texts = {l.id: l.text for l in corpus.load_laws(lp)} if lp.exists() else {}
            defs = {str(d.get("id")): str(d.get("text", "")) for d in corpus.load_definitions(lp)} if lp.with_name("definitions.jsonl").exists() else {}
            _RESOLVED[stamp] = corpus_refusals(record, texts, defs, whole=False)
        bad = _RESOLVED[stamp]
        if bad:
            raise SystemExit(f"[operator readings] {p} does not resolve against the corpus {lp}: " + "; ".join(bad[:4]))
    return digest(record)
