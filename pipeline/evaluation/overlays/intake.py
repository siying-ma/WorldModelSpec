"""Per-parser intake: our own post-processing of a parser's training deliveries, by a named profile, before
`recorded.dataset build`.

    python pipeline/evaluation/overlays/intake.py --profile carla <delivery>... [--library DIR] [--jobs N]
        [--min_free_gb G] [--suffix S]
    cd pipeline/traffic-spec-agent && python -m recorded.dataset build <delivery>-carla <dataset>

Reason: each parser (scene-graph generator or adapter) states its capability in its manifests, and what
its `absent` declarations mean for the pipeline is decided once per parser by the operator, outside the
pipeline and without asking the data producer to change anything. A parser is a `Profile`: its name (the
output folder's suffix unless `--suffix` names another), its version (the suffix its manifests' `source`
gets), the manifest `source` strings it accepts as delivered, its rule, the signals its drivers never give,
and its scene assumption aliases. `PROFILES` lists the profiles; CARLA is the only one.

The CARLA profile (operator, 2026-11-24). Each manifest is read on its own, with no audit of the data and
no evidence pooled across recordings or deliveries: every atom that manifest declares `absent` and that
is a membership atom of the target ontology (`ru.<road-user class>`, `st.<structure kind>`,
`dev.<device kind>`), but the abstract kind `st.travel_region`, is declared `exact`, and every trace read
under that manifest loses the class or kind from each road user's `unobserved_classes` and each
structure's and device's `unobserved_kinds` (the only per-entity unobserved lists the trace format has),
so a road user not classified with it, a structure or device not of that kind, is known not to be one.
Our CARLA data declares so whatever a later CARLA could produce. Every other `absent` atom stays as the
manifest has it, and the record lists it with its group:
- a value attribute (`VALUE_ATTRIBUTES`: a number, a time, a count, posture fields or a per-road-user
  reading, which Core reads from a field the trace does not carry; "not modelled" gives no value);
- a boolean per-entity state Core reads from an optional field (`LEFT_AS_DELIVERED`): not written false
  for now;
- the abstract kind (no source declares it);
- any other atom that is not a membership atom (listed as beyond both lists).
An atom of the target ontology the manifest does not list is not touched (the dataset builder declares
it absent) and is listed as unlisted.

The CARLA signals not given (operator, 2026-12-01). A CARLA driver never gives a hand signal: where a
manifest declares `sig.hand_signal` absent or does not list it, it is declared `exact` (`NOT_GIVEN`, atom
and the ontology's value for "none given"), and every road user of every scene whose `sig` does not state
a hand signal is given `no_signal` (ATOMS.md: **meaning** ∈ {no_signal, ...}, "no arm signal given"); a
value the trace states is kept.

The CARLA scene assumption aliases (operator, 2026-12-01). The generator states a scene's assumptions
under its own catalogue ids, and two of them mean, with the same polarity, what ids the rules read
mean: `asm.way_within_business_or_residential_district` is `asm.business_or_residential_district`, and
`asm.way_outside_business_district` is `asm.outside_business_district` (`ASSUMPTION_ALIASES`, data id
to alias). In every scene whose `assumptions` list holds a data id and not its alias, the alias is
added right after the data's entry with the same value; the data's entry is kept, an alias the scene
already states is left as it is, and no entry is added to a scene that does not state the data id.

Input: the pipeline's delivery layout as the published-delivery overlay writes its training output
(`recordings.csv`, `inputs/shared/manifest.json`, `sets/<set>/manifest.json`, each recording's
`trace.json`, `manifest.json` and `metadata.json` under `work/demo-train/`, `OVERLAY.json` with split
`training`). Every manifest's `source` must be one the profile accepts, or one of them followed by this
profile's suffix (its own output, which it leaves unchanged). Each delivery named is processed on its own
into `<delivery>-<profile name>`, a new folder.

What it writes, and nothing else changes:
- every manifest (each recording's, the shared one, each set's), converted by its own rule; `source` gets
  `+<profile version>`;
- every trace: the classes and kinds its own manifest converts leave the unobserved lists, the
  profile's assumption aliases are added, and every road user states the signals not given; everything else is the same document (a number token whose
  float or int repr is not its own text stops the tool), written compact;
- every recording's `metadata.json`: `trace_sha256` and `manifest_sha256` name the written files (the
  two digests the dataset builder checks), its other fields kept;
- videos hard-linked (copied across file systems), every other file copied byte for byte;
- `OVERLAY.json`: the input's, with an `intake` block (the profile, the tool and its sha256, the
  ontology's digests, the input's `OVERLAY.json` sha256, per manifest the converted and excepted atoms
  with their groups, the unlisted ones and the signals declared not given, per recording its digests
  before and after, the entries removed from each unobserved list, the scenes given each alias and the
  road-user entries given and already stating each signal not given, and the totals).

When it stops: a profile whose lists name a membership atom or an atom the target ontology lacks; a
source the profile does not accept; a recording that is not an accepted `demo-train` member under
`work/demo-train/`; a trace or manifest whose sha256 is not its metadata's and the input record's; a
class or kind the recording's manifest converts that its trace lists positively (a road user's
`classes`, a structure's or a device's `kind`); an output folder that exists; less than `--min_free_gb`
free after the estimated write.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import os
import shutil
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
PIPELINE = HERE.parents[1] / "traffic-spec-agent"
sys.path.insert(0, str(PIPELINE))
from recorded.projection import atom_ids  # noqa: E402
from recorded.source_check import Kinds  # noqa: E402

SET = "demo-train"
WORK = f"work/{SET}/"
VIDEO = "video.webm"
SHARED = "inputs/shared/manifest.json"
IDS = "splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean"
#: the per-entity unobserved lists of the trace format: scene key, list key, the entity's positive field
LISTS = {"user": ("users", "unobserved_classes", "classes"),
         "structure": ("structures", "unobserved_kinds", "kind"),
         "device": ("devices", "unobserved_kinds", "kind")}
FAMILY = {"user": "ru.", "structure": "st.", "device": "dev."}


class IntakeError(ValueError):
    pass


@dataclass(frozen=True)
class Profile:
    """One parser's post-processing: `name` (the output's suffix), `version` (the manifests' source
    suffix), the manifest `source` strings it accepts as delivered, the attributes its rule leaves
    `absent`, the operator's ruling it implements, its signals not given (atom, the ontology's value for
    none given), and its scene assumption aliases (data id, alias)."""
    name: str
    version: str
    sources: tuple[str, ...]
    value_attributes: tuple[str, ...]
    left_as_delivered: tuple[str, ...]
    ruling: str
    not_given: tuple[tuple[str, str], ...]
    assumption_aliases: tuple[tuple[str, str], ...]


#: the CARLA generator's capability manifests as the published-delivery overlay writes them (base
#: source, then the overlay's suffix for the prior or the per-user contract)
CARLA_SOURCES = tuple(f"{base}+{suffix}" for base in ("traffic-spec-source-capabilities", "traffic-spec-source-capabilities-v11")
                      for suffix in ("c42-class-split-v5-r9", "c42-per-user-v1-r9"))
#: the operator's value attributes (2026-11-24): a number, a time, a count, posture fields or a per-user reading
VALUE_ATTRIBUTES = ("kin.gear", "kin.engine_running", "env.civil_time", "ru.occupant_count", "ru.unladen_mass",
                    "ru.rider_posture", "st.curvature", "st.grade", "st.sight_distance", "st.sight_along_way")
#: boolean per-entity states Core reads from optional fields: not written false for now (operator, 2026-11-24)
LEFT_AS_DELIVERED = ("sig.horn", "sig.siren", "sig.door_open", "sig.warning_lamp", "sig.compression_brake", "ru.disabled",
                     "dev.governs_sidewalk", "dev.governs_parking_space")
#: per-road-user signals a CARLA driver never gives, with the ontology's value for none given (operator, 2026-12-01)
NOT_GIVEN = (("sig.hand_signal", "no_signal"),)
#: the generator's scene assumption ids and the ids of the same meaning the rules read (operator, 2026-12-01)
ASSUMPTION_ALIASES = (("asm.way_within_business_or_residential_district", "asm.business_or_residential_district"),
                      ("asm.way_outside_business_district", "asm.outside_business_district"))
CARLA = Profile(
    name="carla", version="carla-intake-v4", sources=CARLA_SOURCES, value_attributes=VALUE_ATTRIBUTES,
    left_as_delivered=LEFT_AS_DELIVERED,
    ruling="operator 2026-11-24: in the CARLA training data, each recording's own manifest decides: a road-user class, "
           "structure kind or device kind it declares absent is a thing CARLA does not produce, declared exact and not "
           "present; value attributes, the listed boolean states and the abstract st.travel_region stay absent; "
           "operator 2026-12-01: a CARLA driver never gives a hand signal: sig.hand_signal is declared exact and every "
           "road user not stating one is given no_signal",
    not_given=NOT_GIVEN, assumption_aliases=ASSUMPTION_ALIASES)
PROFILES = {p.name: p for p in (CARLA,)}


def _sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def _indent2(b: bytes, where: str) -> dict:
    """A JSON file written as `json.dumps(indent=2)` and a newline, the only layout rewritten in place."""
    doc = json.loads(b)
    if (json.dumps(doc, indent=2) + "\n").encode("utf-8") != b:
        raise IntakeError(f"{where}: not written as json.dumps(indent=2); its layout would not be kept")
    return doc


def _dump2(doc: dict) -> bytes:
    return (json.dumps(doc, indent=2) + "\n").encode("utf-8")


# ---------------------------------------------------------------------------------------------
# The target ontology and the rule
# ---------------------------------------------------------------------------------------------
def membership(atom: str, kinds: Kinds) -> str | None:
    """The list kind an atom is a membership of (`user`, `structure`, `device`), or None."""
    fam, _, name = atom.partition(".")
    if fam == "ru" and name in kinds.classes:
        return "user"
    if fam == "st" and name in kinds.structures:
        return "structure"
    if fam == "dev" and name in kinds.devices:
        return "device"
    return None


def target(library: Path, profile: Profile) -> dict:
    """The target ontology (atom ids, kinds, digests), refused when the profile's lists do not fit it."""
    ids = atom_ids(library / IDS)
    kinds = Kinds.from_library(library / "splits/full")
    listed = profile.value_attributes + profile.left_as_delivered + tuple(a for a, _ in profile.not_given)
    bad = [a for a in listed if a not in ids or membership(a, kinds)] \
        + [a for a, _ in profile.not_given if not a.startswith("sig.")]
    if bad:
        raise IntakeError(f"profile {profile.name}: {bad} are not attribute atoms of the target ontology")
    atoms_md = library.parent / "ontology/ATOMS.md"
    return {"ids": ids, "kinds": kinds,
            "digests": {"atoms_md_sha256": _sha(atoms_md.read_bytes()),
                        "atom_ids_sha256": _sha("\n".join(sorted(ids)).encode("utf-8")), "kinds_sha256": kinds.digest}}


def classify(atoms: dict[str, str], profile: Profile, onto: dict) -> dict:
    """One manifest's rule: its converted atoms (atom → list kind), its excepted `absent` atoms with their
    group, the target ontology's atoms it does not list, and the signals not given it declares `exact`
    (atom → `absent` or `unlisted`, as the manifest had it)."""
    kinds = onto["kinds"]
    converted, excepted = {}, {}
    not_given = {a: ("unlisted" if a not in atoms else "absent") for a, _ in profile.not_given
                 if atoms.get(a, "absent") == "absent"}
    for a in sorted(a for a, v in atoms.items() if v == "absent" and a not in not_given):
        m = membership(a, kinds)
        if m == "structure" and a[3:] in kinds.abstract:
            excepted[a] = "abstract kind"
        elif m:
            converted[a] = m
        elif a in profile.value_attributes:
            excepted[a] = "value attribute"
        elif a in profile.left_as_delivered:
            excepted[a] = "boolean state left as delivered"
        else:
            excepted[a] = "attribute beyond both lists"
    return {"converted": converted, "excepted": excepted,
            "unlisted": sorted(set(onto["ids"]) - set(atoms) - set(not_given)), "not_given": not_given}


# ---------------------------------------------------------------------------------------------
# The delivery read
# ---------------------------------------------------------------------------------------------
def read_delivery(delivery: Path, profile: Profile) -> dict:
    """A delivery's rows, manifests and overlay record, refused unless every recording is an accepted
    demo-train member and every manifest's source is the profile's."""
    try:
        record = json.loads((delivery / "OVERLAY.json").read_bytes())
    except (OSError, ValueError) as e:
        raise IntakeError(f"{delivery}: no overlay record ({e})") from None
    if record.get("split") != "training":
        raise IntakeError(f"{delivery}: not a training output (split {record.get('split')!r})")
    rows = list(csv.DictReader(io.StringIO((delivery / "recordings.csv").read_text(encoding="utf-8"))))
    members = {}
    for m in json.loads((delivery / f"sets/{SET}/selection.json").read_bytes()).get("members") or []:
        members.setdefault(m.get("recording_id"), []).append(m)
    for r in rows:
        ms = members.get(r["recording_id"], [])
        if not ms or any(m.get("set") != SET or m.get("status") != "accepted" for m in ms) \
                or not all(r[k].startswith(WORK) for k in ("trace", "metadata")):
            raise IntakeError(f"recording {r['recording_id']}: not an accepted {SET} member under {WORK}")
    listed = {r["trace"] for r in rows}
    stray = [str(p.relative_to(delivery)) for p in delivery.rglob("trace.json") if str(p.relative_to(delivery)) not in listed]
    if stray:
        raise IntakeError(f"{delivery}: traces recordings.csv does not list: {stray[:6]}")
    rels = [SHARED] + sorted(str(p.relative_to(delivery)) for p in (delivery / "sets").glob("*/manifest.json")) \
        + [str(Path(r["trace"]).parent / "manifest.json") for r in rows]
    accepted = set(profile.sources) | {s + "+" + profile.version for s in profile.sources}
    manifests = {}
    for rel in rels:
        b = (delivery / rel).read_bytes()
        doc = _indent2(b, f"{delivery}/{rel}")
        if doc.get("source") not in accepted:
            raise IntakeError(f"{delivery}/{rel}: source {doc.get('source')!r} is not one profile {profile.name} accepts "
                              f"{sorted(profile.sources)}")
        manifests[rel] = (b, doc)
    return {"path": delivery, "rows": rows, "record": record, "manifests": manifests}


# ---------------------------------------------------------------------------------------------
# Rewriting
# ---------------------------------------------------------------------------------------------
def convert_manifest(doc: dict, rule: dict, profile: Profile) -> dict:
    out = dict(doc)
    out["atoms"] = {a: ("exact" if a in rule["converted"] or a in rule["not_given"] else v) for a, v in doc["atoms"].items()}
    out["atoms"].update((a, "exact") for a in rule["not_given"] if a not in doc["atoms"])
    if not doc["source"].endswith("+" + profile.version):
        out["source"] = doc["source"] + "+" + profile.version
    return out


def _token(kind):
    def check(s: str):
        v = kind(s)
        if (repr(v) if kind is float else str(v)) != s:
            raise IntakeError(f"the number {s!r} would not keep its text")
        return v
    return check


def alias_assumptions(scene: dict, aliases: dict[str, str], added: Counter) -> None:
    """Add, right after each entry of the scene's `assumptions` whose id has an alias the list does not
    state, the alias with the same value; `added` counts the scenes given each data id's alias."""
    asm = scene.get("assumptions")
    if not asm:
        return
    have, out = {e[0] for e in asm}, []
    for e in asm:
        out.append(e)
        alias = aliases.get(e[0])
        if alias and alias not in have:
            out.append([alias, e[1]])
            have.add(alias)
            added[e[0]] += 1
    scene["assumptions"] = out


def state_not_given(scene: dict, not_given: tuple, given: Counter, stated: Counter) -> None:
    """Give every road user of the scene whose `sig` does not state a signal not given the ontology's value
    for none given; `given` counts the entries given it, `stated` those that already state a value."""
    for u in scene.get("users") or []:
        sig = u.get("sig")
        if sig is None:
            sig = u["sig"] = {}
        for atom, none in not_given:
            key = atom[len("sig."):]
            if sig.get(key) is None:
                sig[key] = none
                given[atom] += 1
            else:
                stated[atom] += 1


def convert_trace(args: tuple) -> dict:
    """Rewrite one trace (in a worker process) by its own manifest's converted atoms, the profile's
    assumption aliases and its signals not given; its record."""
    rid, src, dst, want_sha, drop, aliases, not_given = args
    raw = Path(src).read_bytes()
    got = _sha(raw)
    if got != want_sha:
        raise IntakeError(f"recording {rid}: its trace's sha256 {got} is not the {want_sha} its metadata states")
    doc = json.loads(raw, parse_float=_token(float), parse_int=_token(int))
    del raw
    removed = {k: Counter() for k in LISTS}
    aliased, given, stated = Counter(), Counter(), Counter()
    for scene in doc["scenes"]:
        alias_assumptions(scene, aliases, aliased)
        for kind, (key, lst, pos) in LISTS.items():
            gone = set(drop[kind])
            for e in scene.get(key) or []:
                extra = [k for k in e if "unobserved" in k and k != lst]
                if extra:
                    raise IntakeError(f"recording {rid} t={scene.get('t')}: {kind} key {extra}, an unobserved list "
                                      "the trace format does not have")
                p = e.get(pos)
                hit = sorted(gone & set(p if isinstance(p, list) else [p] if p is not None else []))
                if hit:
                    raise IntakeError(f"recording {rid} t={scene.get('t')}: a {kind} lists {hit} positively, a class "
                                      "or kind its manifest declares absent")
                un = e.get(lst)
                if un:
                    kept = [c for c in un if c not in gone]
                    if len(kept) != len(un):
                        removed[kind].update(c for c in un if c in gone)
                        e[lst] = kept
        state_not_given(scene, not_given, given, stated)
    text = json.dumps(doc, separators=(",", ":"), allow_nan=False).encode("utf-8")
    del doc
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    Path(dst).write_bytes(text)
    return {"recording_id": rid, "trace_sha256_before": want_sha, "trace_sha256": _sha(text),
            "removed": {LISTS[k][1] if k == "user" else f"{k} {LISTS[k][1]}": dict(sorted(c.items()))
                        for k, c in removed.items()},
            "aliased": dict(sorted(aliased.items())),
            "not_given": {a: {"given": given[a], "stated": stated[a]} for a, _ in not_given}}


def _link_or_copy(src: Path, dst: Path) -> bool:
    try:
        os.link(src, dst)
        return True
    except OSError:
        shutil.copyfile(src, dst)
        return False


def write_delivery(d: dict, out: Path, profile: Profile, onto: dict, meta: dict, jobs: int, min_free_gb: float) -> dict:
    delivery, rows = d["path"], d["rows"]
    rules = {rel: classify(doc["atoms"], profile, onto) for rel, (_b, doc) in d["manifests"].items()}
    files = sorted(str(p.relative_to(delivery)) for p in delivery.rglob("*") if p.is_file())
    videos = {f for f in files if Path(f).name == VIDEO}
    estimate = sum((delivery / f).stat().st_size for f in files if f not in videos)
    free = shutil.disk_usage(out.parent).free
    if free - estimate < min_free_gb * 1e9:
        raise IntakeError(f"{out}: writing about {estimate / 1e9:.1f} GB would leave {(free - estimate) / 1e9:.1f} GB "
                          f"free, under {min_free_gb} GB")
    in_overlay = (delivery / "OVERLAY.json").read_bytes()
    old = {}
    current = (d["record"].get("intake") or d["record"]).get("recordings") or {}
    for r in rows:
        m = _indent2((delivery / r["metadata"]).read_bytes(), f"recording {r['recording_id']} metadata")
        mrel = str(Path(r["trace"]).parent / "manifest.json")
        msha = _sha(d["manifests"][mrel][0])
        rec = current.get(r["recording_id"]) or {}
        if m.get("recording_id") != r["recording_id"] or m.get("manifest_sha256") != msha \
                or rec.get("trace_sha256") != m.get("trace_sha256") or rec.get("manifest_sha256") != msha:
            raise IntakeError(f"recording {r['recording_id']}: its manifest or trace is not the one its metadata and "
                              "the overlay record state")
        old[r["recording_id"]] = m
    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    try:
        tmp.mkdir(parents=True)
        man_out = {rel: _dump2(convert_manifest(doc, rules[rel], profile))
                   for rel, (_b, doc) in d["manifests"].items()}
        traces = {r["trace"] for r in rows}
        metas = {r["metadata"] for r in rows}
        copied = linked = 0
        for f in files:
            if f in traces or f in metas or f == "OVERLAY.json":
                continue
            (tmp / f).parent.mkdir(parents=True, exist_ok=True)
            if f in man_out:
                (tmp / f).write_bytes(man_out[f])
            elif f in videos:
                linked += _link_or_copy(delivery / f, tmp / f)
                copied += 1
            else:
                shutil.copyfile(delivery / f, tmp / f)
                copied += 1
        work, aliases = [], dict(profile.assumption_aliases)
        for r in rows:
            conv = rules[str(Path(r["trace"]).parent / "manifest.json")]["converted"]
            drop = {k: sorted(a[len(FAMILY[k]):] for a, m in conv.items() if m == k) for k in LISTS}
            work.append((r["recording_id"], str(delivery / r["trace"]), str(tmp / r["trace"]),
                         old[r["recording_id"]]["trace_sha256"], drop, aliases, profile.not_given))
        if jobs <= 1 or len(work) <= 1:
            done = [convert_trace(w) for w in work]
        else:
            with ProcessPoolExecutor(min(jobs, len(work))) as pool:
                done = list(pool.map(convert_trace, work))
        recs, totals, aliased = {}, {}, Counter()
        not_given = {a: Counter() for a, _ in profile.not_given}
        for r, t in zip(rows, done):
            rid = r["recording_id"]
            mrel = str(Path(r["trace"]).parent / "manifest.json")
            m = dict(old[rid])
            m["trace_sha256"], m["manifest_sha256"] = t["trace_sha256"], _sha(man_out[mrel])
            mb = _dump2(m)
            (tmp / r["metadata"]).write_bytes(mb)
            recs[rid] = {"directory": str(Path(r["trace"]).parent), "trace_sha256_before": t["trace_sha256_before"],
                         "trace_sha256": t["trace_sha256"], "manifest_sha256_before": old[rid]["manifest_sha256"],
                         "manifest_sha256": m["manifest_sha256"],
                         "metadata_sha256_before": _sha((delivery / r["metadata"]).read_bytes()),
                         "metadata_sha256": _sha(mb), "removed": t["removed"], "aliased": t["aliased"],
                         "not_given": t["not_given"]}
            aliased.update(t["aliased"])
            for a, c in t["not_given"].items():
                not_given[a].update(c)
                not_given[a]["recordings"] += bool(c["given"])
            for lst, c in t["removed"].items():
                tot = totals.setdefault(lst, {})
                for k, n in c.items():
                    tot[k] = tot.get(k, 0) + n
        groups = {}
        for rel, (b, doc) in d["manifests"].items():
            g = groups.setdefault(_sha(b), {"source": doc["source"], "manifest_sha256": _sha(man_out[rel]), "paths": 0,
                                            "recordings": 0, **rules[rel],
                                            "converted": sorted(rules[rel]["converted"])})
            g["paths"] += 1
            g["recordings"] += rel.startswith(WORK)
        block = {**meta, "input": {"path": str(delivery), "overlay_json_sha256": _sha(in_overlay)},
                 "files": {"manifests_rewritten": len(man_out), "traces_rewritten": len(done), "metadata_rewritten": len(rows),
                           "copied_unchanged": copied, "videos_hardlinked": linked},
                 "manifests": dict(sorted(groups.items())),
                 "removed_totals": {k: dict(sorted(v.items())) for k, v in sorted(totals.items())},
                 "aliased_totals": {"scenes": dict(sorted(aliased.items())),
                                    "recordings": sum(bool(r["aliased"]) for r in recs.values())},
                 "not_given_totals": {a: {k: c[k] for k in ("given", "stated", "recordings")} for a, c in not_given.items()},
                 "recordings": recs}
        record = dict(d["record"])
        if "intake" in record:
            block["earlier"] = record["intake"]
        record["intake"] = block
        (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return block


def build(profile: str | Profile, deliveries: list[str | Path], library: str | Path, jobs: int = 8,
          min_free_gb: float = 40.0, suffix: str | None = None) -> dict[str, dict]:
    """Write `<delivery>-<suffix>` (default: the profile's name) for each delivery, each on its own;
    returns each output's `intake` block by path."""
    profile = PROFILES[profile] if isinstance(profile, str) else profile
    library = Path(library).resolve()
    onto = target(library, profile)
    targets = [Path(p).resolve() for p in deliveries]
    if not targets or len(set(targets)) != len(targets):
        raise IntakeError("name each delivery to write once")
    outs = [t.with_name(f"{t.name}-{suffix or profile.name}") for t in targets]
    for o in outs:
        if o.exists() or o.with_name(o.name + ".partial").exists():
            raise IntakeError(f"{o} exists: the output is written once, into a new folder")
    script = Path(__file__).resolve()
    meta = {"profile": profile.name, "version": profile.version, "script": "pipeline/evaluation/overlays/" + script.name,
            "script_sha256": _sha(script.read_bytes()), "ruling": profile.ruling, "sources": list(profile.sources),
            "value_attributes": list(profile.value_attributes), "left_as_delivered": list(profile.left_as_delivered),
            "not_given": dict(profile.not_given), "assumption_aliases": dict(profile.assumption_aliases),
            "ontology": onto["digests"]}
    return {str(o): write_delivery(read_delivery(t, profile), o, profile, onto, meta, jobs, min_free_gb)
            for t, o in zip(targets, outs)}


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--profile", required=True, choices=sorted(PROFILES))
    p.add_argument("deliveries", nargs="+")
    p.add_argument("--library", default=str(PIPELINE / "library"))
    p.add_argument("--jobs", type=int, default=8)
    p.add_argument("--min_free_gb", type=float, default=40.0)
    p.add_argument("--suffix", help="the output folder's suffix (default: the profile's name)")
    a = p.parse_args(argv)
    try:
        recs = build(a.profile, a.deliveries, a.library, a.jobs, a.min_free_gb, a.suffix)
    except IntakeError as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    summary = {out: {"manifests": {s: {"recordings": g["recordings"], "converted": len(g["converted"]),
                                       "excepted": g["excepted"], "unlisted": g["unlisted"],
                                       "not_given": g["not_given"]}
                                   for s, g in r["manifests"].items()},
                     "files": r["files"], "removed_totals": r["removed_totals"], "aliased_totals": r["aliased_totals"],
                     "not_given_totals": r["not_given_totals"]}
               for out, r in recs.items()}
    print(json.dumps(summary, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
