"""The run's reading: every number a statute did not state, named once, with its convention; and the
legal aggregates the run admitted.

Format (JSON; `Decode.reading` in Core decodes the same fields):
{"run": "<name>",
 "params": [{"name": "p.<name>", "value": 1.5, "unit": "s", "convention": "<where the value comes from>"}],
   (a param whose value equals a figure a law of the corpus states also carries "figure_review": "<why it is a
    convention, not that figure>"; the doctor lists every such param until it does; a param whose value a
    run changed carries "history": [{"from", "to", "unit", "origin", "run", "iteration", "record", "law"}],
    and, where the value it replaced was reviewed, "reviewed": <that reviewed entry>)
 "aggregates": [{"id": "<definition id>::<term>", "included": ["ru.*", ...], "unresolved": ["ru.*", ...],
                 "covered": [{"class": "ru.*", "covered_by": ["ru.*", ...], "quotes": [...], "basis": [...]}]?, ...}],
 "declarations": [{"id": "asm.<name>" | "int.<name>" | "fact.<name>", "meaning": "<what the id states>",
                   "kind": "<FACT_KINDS>", "subjects": "<FACT_SUBJECTS>", "true_when": "<...>", "false_when": "<...>"
                     (the last four for a `fact.*` id only), "proposed": "<origin>"?}],
 "frozen": {"date": "<day>", "params": {"p.<name>": [<value>, "<unit>", "<convention>"]}}?}
A reading the operator delivered is `frozen` (`deliver`): no proposal changes one of its values after that.
In training a label repair may change the value of any parameter under its name, unit and convention
(`Reading.add_proposals` with `tune`); the entry records each change and is marked `proposed` again until
the operator reviews it, and the reviewed value it replaced stays the reading's reviewed form (`reviewed_form`).
A declaration is a fact a trace supplies and no camera observes, an assumption (`asm.*`), a declared
intention (`int.*`) or a declared fact (`fact.*`): one catalogue for all, so an id has one meaning and
an adapter can read every id it must supply. A declared fact is of one of two families: a temporary
fact about one road user, an ordered pair of road users, or a road user and a region, over the time
the source declares it; or a map record's fact about one region, the same at every scene. It states
what a source must hold to declare it true (`true_when`) and to declare it false (`false_when`: only
where the source can exclude it; a source that cannot leaves it out). A
plan proposes an id with its meaning; the harness enters it `proposed` when the node is coded, and
the operator reviews it by removing the marker.
An aggregate is admitted per run by the aggregate gate (`harness/phases/aggregate.py`) into
results/<run>/reading.json, keyed by its legal source. Core reads only `included` and `unresolved`. A
`covered` class (present only when the mapping has one) is one the definition admits only as members
of the classes it names, all included: its label adds no membership evidence, so it is in neither
list. Every other class is excluded. The operator's base reading declares parameters, never aggregates.
Units: m, s, m/s, m/s2, deg, deg/s, ratio, count.
"""
from __future__ import annotations
import json
import re
from pathlib import Path

def _spellings() -> list[str]:
    from .units import spellings
    return spellings()


#: The kinds a declared fact (`fact.*`) may be, a closed list: no atom observes it, no road-user class
#: decides it, and a scene source can confirm it. All but `map_record` are temporary facts about road
#: users (with a region where the fact relates a road user to a place), over the time the source
#: declares them; `map_record` is what a map record states of one region, the same at every scene. A
#: physical state, a road user's class or legal identity, a legal region class or a time, and an
#: intention are none of them: they have their atoms, classes, assumptions and intentions.
FACT_KINDS = {
    "duty": "a role or a duty the road user is performing at the time (on official duty, engaged in work on the way, a service trip under way)",
    "permit": "a permit, licence or privilege the road user holds for the conduct the words name",
    "assignment": "an assignment of the road user the source holds (a route it serves, a terminus of that route where it is)",
    "membership": "the road user's membership of an organized group of road users travelling together",
    "consent": "a consent one road user has given another",
    "emergency": "an emergency the road user's conduct answers to at the time",
    "map_record": "what a map record of the source states of one region (the named segment of a way it lies on), never derived from a sign",
}
#: The subjects of a declared fact, and the kinds each admits: one road user, an ordered pair of
#: road users, a road user and a region, or a region alone (a map record's fact only).
FACT_SUBJECTS = {"user": set(FACT_KINDS) - {"consent", "map_record"}, "user_pair": set(FACT_KINDS) - {"map_record"},
                 "user_region": set(FACT_KINDS) - {"consent", "map_record"}, "region": {"map_record"}}


TEMPLATE = {
    "run": "<run id>",
    "params": [],
    "aggregates": [],
    "declarations": [],
    "_fields": {
        "params": "name (p.<name>), value (number), unit (one of Core's spellings: " + "|".join(_spellings()) + "), convention (text), "
                  "figure_review (optional: why a value that equals a figure some law states is a convention, not that figure)",
        "aggregates": "admitted by the run's aggregate gate, never written by hand: id (<definition id>::<term>), included and unresolved ru.* classes, "
                      "and the covered classes with their covering classes (for audit; not read by Core)",
        "declarations": "id (asm.<name>, int.<name> or fact.<name>), meaning (what the id states); for a fact.* id also kind (one of "
                        + "|".join(sorted(FACT_KINDS)) + "), subjects (" + "|".join(sorted(FACT_SUBJECTS)) + "), true_when and false_when (what a source must hold "
                        "to declare it true, and false); proposed (the run, iteration and node that proposed it, until reviewed)",
    },
}


def reading_defects(data) -> list[str]:
    """Every defect that keeps a reading from being read whole, as Core decodes it: a parameter
    without a non-empty name, a finite number for its value, or a unit Core knows, a name given
    twice, and an aggregate without an id, given twice, or whose classes are not lists of ids. A
    reading with a defect is not evaluated: nothing falls back to an empty reading."""
    import math
    from .units import FACTORS
    if not isinstance(data, dict):
        return ["the reading is not a JSON object"]
    errs, seen = [], set()
    params = data.get("params", [])
    if not isinstance(params, list):
        return ["`params` is not a list"]
    for i, p in enumerate(params):
        where = f"params[{i}]" + (f" `{p.get('name')}`" if isinstance(p, dict) and isinstance(p.get("name"), str) else "")
        if not isinstance(p, dict) or not isinstance(p.get("name"), str) or not p["name"].strip():
            errs.append(f"{where}: no name"); continue
        v = p.get("value")
        if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
            errs.append(f"{where}: the value {v!r} is not a finite number")
        if p.get("unit") not in FACTORS:
            errs.append(f"{where}: the unit {p.get('unit')!r} is not one Core knows")
        if p["name"] in seen:
            errs.append(f"{where}: the name is given twice")
        seen.add(p["name"])
    ids = set()
    aggs = data.get("aggregates", [])
    if not isinstance(aggs, list):
        return errs + ["`aggregates` is not a list"]
    for i, a in enumerate(aggs):
        if not isinstance(a, dict) or not isinstance(a.get("id"), str) or not a["id"]:
            errs.append(f"aggregates[{i}]: no id"); continue
        if a["id"] in ids:
            errs.append(f"aggregates[{i}] `{a['id']}`: the id is given twice")
        ids.add(a["id"])
        for k in ("included", "unresolved"):
            if not isinstance(a.get(k, []), list) or not all(isinstance(x, str) for x in a.get(k, [])):
                errs.append(f"aggregates[{i}] `{a['id']}`: `{k}` is not a list of class ids")
    decls = data.get("declarations", [])
    if not isinstance(decls, list):
        return errs + ["`declarations` is not a list"]
    seen_ids = set()
    for i, d in enumerate(decls):
        if not isinstance(d, dict) or not isinstance(d.get("id"), str) or not DECLARED_ID.match(d["id"]):
            errs.append(f"declarations[{i}]: the id is not `asm.<name>`, `int.<name>` or `fact.<name>`"); continue
        if not isinstance(d.get("meaning"), str) or not d["meaning"].strip():
            errs.append(f"declarations[{i}] `{d['id']}`: no meaning")
        if d["id"].startswith("fact."):
            errs += [f"declarations[{i}] `{d['id']}`: {e}" for e in fact_terms_defects(d)]
        if d["id"] in seen_ids:
            errs.append(f"declarations[{i}] `{d['id']}`: the id is given twice")
        seen_ids.add(d["id"])
    return errs


#: A declared-fact id: an assumption, a declared intention or a declared fact, `asm.`, `int.` or
#: `fact.` and a snake-case name.
DECLARED_ID = re.compile(r"^(asm|int|fact)\.[a-z0-9_]+$")

#: The terms a `fact.*` declaration carries besides its id and meaning.
FACT_TERMS = ("kind", "subjects", "true_when", "false_when")


#: The keys of a record that declare a fact the trace supplies, each item `{span, id, meaning?, ...}`.
DECLARING_KEYS = ("assumptions", "intentions", "facts")


def declared_items(record: dict) -> list[dict]:
    """The items of a node record that declare a fact the trace supplies (`DECLARING_KEYS`), in order."""
    return [d for key in DECLARING_KEYS for d in (record.get(key) or []) if isinstance(d, dict)]


def declaration_entry(d: dict) -> dict:
    """What the catalogue holds of a declared item: its id and meaning, and a fact's terms."""
    out = {"id": d.get("id"), "meaning": d.get("meaning")}
    if str(d.get("id") or "").startswith("fact."):
        out.update({k: d.get(k) for k in FACT_TERMS})
    return out


def fact_terms_defects(d: dict) -> list[str]:
    """What a `fact.*` declaration lacks: a kind of the closed list, subjects of `FACT_SUBJECTS` that
    admit that kind, and non-empty `true_when` and `false_when`."""
    errs = []
    if d.get("kind") not in FACT_KINDS:
        errs.append(f"kind {d.get('kind')!r} is not one of {sorted(FACT_KINDS)}")
    if d.get("subjects") not in FACT_SUBJECTS:
        errs.append(f"subjects {d.get('subjects')!r} is not one of {sorted(FACT_SUBJECTS)}")
    elif d.get("kind") in FACT_KINDS and d.get("kind") not in FACT_SUBJECTS[d["subjects"]]:
        errs.append(f"a fact of kind `{d.get('kind')}` is not of subjects `{d['subjects']}`: a map record's fact is of a region "
                    "alone, a consent of a pair of road users, every other kind of a road user, a pair or a road user and a region")
    for k in ("true_when", "false_when"):
        if not isinstance(d.get(k), str) or not d[k].strip():
            errs.append(f"no `{k}`")
    return errs

#: A citation in a declared fact's meaning: a section sign; a code's abbreviation and a section
#: number with dotted parts or bracketed subsections; an id of a corpus record (an abbreviation and
#: hyphenated parts with a digit) or of a posted definition; a section, chapter or title named by its
#: number; or a bare section number with dotted parts. A meaning states the fact or state the source
#: supplies, so it names no law, no definition and no provision.
MEANING_CITATION = re.compile(
    r"§"
    r"|\b[A-Z]{2,}\s*\d+[A-Z]?(?:\.\d+[A-Za-z]?)+(?:\([0-9A-Za-z]+\))*"
    r"|\b[A-Z]{2,}(?:-[A-Za-z0-9]+)*-\d[A-Za-z0-9]*(?:-[A-Za-z0-9]+)*"
    r"|\bDEF-"
    r"|\b(?:[Ss]ection|[Ss]ubsection|[Cc]hapter|[Tt]itle|[Pp]aragraph)s?\s+\d+[A-Z]?(?:\.\d+)*"
    r"|\b\d+[A-Z]\.\d+|\b\d+\.\d+\.\d+")


def meaning_citations(meaning: str) -> list[str]:
    """The citations a declared fact's meaning carries (`MEANING_CITATION`), in order."""
    return [m.group(0) for m in MEANING_CITATION.finditer(meaning or "")]


def same_meaning(a, b) -> bool:
    """Two meanings are the same when they are equal up to whitespace."""
    return isinstance(a, str) and isinstance(b, str) and " ".join(a.split()) == " ".join(b.split())


#: The fields of a parameter entry that record its review and its changes, not what it states.
STATE_FIELDS = ("proposed", "history", "reviewed")
#: An origin a node's proposal is entered under: the run, the iteration and the record.
ORIGIN = re.compile(r"^(?P<run>.+)/iter-(?P<iteration>\d+) (?P<record>\S+)$")


def value_change(old: dict, pr: dict, origin: str) -> dict:
    """One change of a parameter's value, as its entry's `history` records it: the old and new value,
    the unit, and the origin (the run, the iteration, the record and its law, where the origin names them)."""
    from .nodeid import law_of
    m = ORIGIN.match(origin or "")
    return {"from": old.get("value"), "to": pr.get("value"), "unit": pr.get("unit"), "origin": origin,
            "run": m["run"] if m else None, "iteration": int(m["iteration"]) if m else None,
            "record": m["record"] if m else None, "law": law_of(m["record"])[0] if m else None}


def reviewed_form(entry: dict) -> dict | None:
    """The operator-reviewed form of a parameter entry: the entry itself when it is not marked
    `proposed`; the reviewed entry a change replaced (`reviewed`) when it is; else None."""
    if not isinstance(entry, dict):
        return None
    return entry if not entry.get("proposed") else entry.get("reviewed")


def held_values(entry: dict) -> set[tuple]:
    """Every (value, unit) a parameter entry holds or held before a change (its `history`)."""
    out = {(entry.get("value"), entry.get("unit"))}
    for h in entry.get("history") or []:
        if isinstance(h, dict):
            out |= {(h.get("from"), h.get("unit")), (h.get("to"), h.get("unit"))}
    return out


def _frozen_values(params: list) -> dict:
    return {p["name"]: [p.get("value"), p.get("unit"), " ".join(str(p.get("convention", "")).split())]
            for p in params if isinstance(p, dict) and p.get("name")}


def deliver(path: Path, date: str) -> dict:
    """Mark the reading at `path` delivered: `frozen` records the day and every parameter's value,
    unit and convention, after which no proposal changes a value. Refused while a parameter is still
    proposed (a delivered value is a reviewed one), while the reading has a defect, and when it is
    delivered already. Returns the `frozen` record."""
    data = json.loads(path.read_text(encoding="utf-8"))
    errs = reading_defects(data)
    if data.get("frozen"):
        errs.append(f"the reading was delivered on {data['frozen'].get('date')}")
    errs += [f"`{p.get('name')}` is still proposed by {p.get('proposed')}" for p in data.get("params", []) if isinstance(p, dict) and p.get("proposed")]
    if errs:
        raise ValueError("the reading cannot be delivered: " + "; ".join(errs))
    data["frozen"] = {"date": date, "params": _frozen_values(data.get("params", []))}
    from ..store import jsonl
    jsonl.write_atomic(path, json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    return data["frozen"]


def frozen_changes(data: dict) -> list[str]:
    """How a delivered reading's parameters differ from what its delivery recorded: each delivered
    parameter whose value, unit or convention changed, or that is gone."""
    fz = (data or {}).get("frozen") or {}
    now = _frozen_values(data.get("params", []))
    out = []
    for name, was in sorted((fz.get("params") or {}).items()):
        if name not in now:
            out.append(f"`{name}` (delivered {was[0]} {was[1]}) is gone")
        elif list(now[name]) != list(was):
            out.append(f"`{name}` was delivered as {was[0]} {was[1]} ({was[2][:60]!r}), now {now[name][0]} {now[name][1]} ({now[name][2][:60]!r})")
    return out


class Reading:
    def __init__(self, path: Path):
        self.path = path
        self.data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {"params": [], "aggregates": []}
        self.params = {p["name"]: p for p in self.data.get("params", [])}

    def has(self, name: str) -> bool:
        return name in self.params

    @property
    def frozen(self) -> dict | None:
        """The delivery record of a reading the operator delivered (`deliver`), else None."""
        return self.data.get("frozen") or None

    @staticmethod
    def own_proposal(entry: dict | None, law: str) -> bool:
        """Whether a catalogue entry is a value a node of `law` proposed and the operator has not
        reviewed: that law's repair or re-plan may still change it, since a value its own review
        refuted must not bind its correction."""
        from .nodeid import law_of
        origin = str((entry or {}).get("proposed") or "").split()
        return bool(origin) and law_of(origin[-1])[0] == law

    @staticmethod
    def proposal_outcome(have: dict | None, pr: dict, origin: str, tune: bool = False, frozen: bool = False) -> tuple[str, str]:
        """What entering one parameter proposal does to the reading's entry `have` (None: the name is
        new): `add`; `same` (the value and unit it holds: nothing to enter); `replace` (an unreviewed
        value a node of the same law proposed); `tune` (a training repair's change of any value under
        the same unit); or `refuse` with the reason: a change of unit while tuning, any value change
        of a delivered reading, and any other value change. A proposal under another convention
        (whitespace aside) is a broken invariant (a name means one thing) and raises."""
        from .nodeid import law_of
        if have is None:
            return "add", ""
        name = pr.get("name")
        if " ".join(str(have.get("convention", "")).split()) != " ".join(str(pr.get("convention", "")).split()):
            raise ValueError(f"parameter `{name}`: the reading's convention is {have.get('convention')!r}, "
                             f"a proposal by {origin!r} {pr.get('convention')!r}")
        if (have.get("value"), have.get("unit")) == (pr.get("value"), pr.get("unit")):
            return "same", ""
        where = (f"the reading holds `{name}` = {have.get('value')} {have.get('unit')} "
                 + (f"proposed by {have['proposed']}" if have.get("proposed") else "reviewed by the operator")
                 + f", and {origin!r} proposes {pr.get('value')} {pr.get('unit')}")
        if frozen:
            return "refuse", f"{where}; the reading is delivered (frozen): no value changes after delivery"
        if tune:
            if have.get("unit") != pr.get("unit"):
                return "refuse", f"{where}; a change of unit is a change of meaning: propose the value in {have.get('unit')}, or name another parameter"
            return "tune", ""
        law = law_of(origin.split()[-1])[0] if origin.split() else ""
        if Reading.own_proposal(have, law):
            return "replace", ""
        return "refuse", f"{where}; only a label repair in training changes a value another law proposed or the operator reviewed"

    @staticmethod
    def proposal_refusals(path: Path, proposals: list[dict], origin: str, tune: bool = False) -> list[str]:
        """Why each proposal `add_proposals` would not enter into the reading at `path` is refused, one
        line per proposal (a proposal under another convention is left to the caller's convention check)."""
        data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
        have = {p.get("name"): p for p in data.get("params", []) if isinstance(p, dict)}
        out = []
        for pr in proposals:
            try:
                kind, why = Reading.proposal_outcome(have.get(pr.get("name")), pr, origin, tune, bool(data.get("frozen")))
            except ValueError:
                continue
            if kind == "refuse":
                out.append(f"proposed parameter `{pr.get('name')}`: {why}")
        return out

    @staticmethod
    def add_proposals(path: Path, proposals: list[dict], origin: str, tune: bool = False) -> list[dict]:
        """Enter parameter proposals into the reading at `path` as the proposed tier: each becomes a
        `params` entry carrying `proposed: <origin>` (the run, iteration and record that proposed it),
        its convention and source, until the operator reviews it by removing the marker. A name the
        reading already has is changed as `proposal_outcome` decides: an unreviewed value of the same
        law, or with `tune` (a label repair in training) any value under the same unit, unless the
        reading is delivered. A change appends to the entry's `history` (old value, new value, origin)
        and keeps the reviewed entry it replaced under `reviewed`. A proposal `proposal_outcome`
        refuses is not entered (`proposal_refusals` gives why). A proposal under another convention
        raises before anything is written, so no meaning is dropped or replaced. Returns the entries
        added or changed."""
        data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {"params": [], "aggregates": []}
        have = {p.get("name"): p for p in data.get("params", [])}
        frozen = bool(data.get("frozen"))
        added = []
        for pr in proposals:
            entry = {"name": pr["name"], "value": pr["value"], "unit": pr["unit"], "convention": pr.get("convention", ""),
                     "source": pr.get("source", ""), "proposed": origin}
            old = have.get(pr.get("name"))
            kind, _why = Reading.proposal_outcome(old, pr, origin, tune, frozen)
            if kind == "add":
                data.setdefault("params", []).append(entry); have[pr["name"]] = entry; added.append(entry)
            elif kind in ("replace", "tune"):
                reviewed = old.get("reviewed") if old.get("proposed") else {k: v for k, v in old.items() if k not in STATE_FIELDS}
                entry["history"] = list(old.get("history") or []) + [value_change(old, pr, origin)]
                if reviewed:
                    entry["reviewed"] = reviewed
                old.clear(); old.update(entry); added.append(entry)
        if added:                                     # replaced whole, so a stop midway leaves the previous reading
            from ..store import jsonl
            jsonl.write_atomic(path, json.dumps(data, ensure_ascii=False, indent=1) + "\n")
        return added

    def declarations(self) -> dict[str, dict]:
        """The catalogue of declared-fact ids, `asm.*`, `int.*` and `fact.*`, by id."""
        return {d["id"]: d for d in self.data.get("declarations", []) if isinstance(d, dict) and d.get("id")}

    @staticmethod
    def add_declarations(path: Path, decls: list[dict], origin: str) -> list[dict]:
        """Enter declared-fact ids into the reading at `path`: an id it lacks becomes a `declarations`
        entry with its meaning, marked `proposed: <origin>` until the operator reviews it. An id it
        has with the same meaning is left as it is; one with another meaning is a broken invariant
        (validation gives every record its catalogue's meaning) and raises. A `fact.*` entry also
        carries its kind, subjects, `true_when` and `false_when`. Returns the entries added."""
        data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {"params": [], "aggregates": []}
        have = {d.get("id"): d for d in data.get("declarations", []) if isinstance(d, dict)}
        added = []
        for d in decls:
            old = have.get(d["id"])
            if old is not None:
                if same_meaning(old.get("meaning"), d.get("meaning")):
                    continue
                raise ValueError(f"declaration `{d['id']}`: the reading means {old.get('meaning')!r}, a record {d.get('meaning')!r}")
            entry = {"id": d["id"], "meaning": " ".join(str(d.get("meaning", "")).split())}
            if d["id"].startswith("fact."):
                entry.update({k: " ".join(str(d.get(k, "")).split()) for k in FACT_TERMS})
            entry["proposed"] = origin
            data.setdefault("declarations", []).append(entry); have[d["id"]] = entry; added.append(entry)
        if added:
            from ..store import jsonl
            jsonl.write_atomic(path, json.dumps(data, ensure_ascii=False, indent=1) + "\n")
        return added

    def aggregate_ids(self) -> set[str]:
        return {a.get("id") for a in self.data.get("aggregates", []) if a.get("id")}

    def aggregate(self, aid: str) -> dict | None:
        """The admitted aggregate with this id."""
        return next((a for a in self.data.get("aggregates", []) if a.get("id") == aid), None)

    def lean_json(self) -> str:
        """The reading as the Lean decoder expects it (no private fields)."""
        return json.dumps({k: v for k, v in self.data.items() if not k.startswith("_")}, ensure_ascii=False)


def write_template(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists():
        from ..store import jsonl
        jsonl.write_atomic(path, json.dumps(TEMPLATE, indent=1, ensure_ascii=False) + "\n")
