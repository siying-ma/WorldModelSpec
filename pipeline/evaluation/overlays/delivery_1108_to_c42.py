"""Migration overlay: the 2026-11-08 delivery (set source_version 5312244d…, manifest
`traffic-spec-source-capabilities-v11`, sha256 d87f9f1f…) rewritten so that it decodes under the c42
ontology (as of r9 162298b4: c42-r4's atom ids, with r9's class contracts in ATOMS.md), with no observation added, and none removed but the grade and curvature the
source wrote per region.

    python pipeline/evaluation/overlays/delivery_1108_to_c42.py <delivery> <out> [--library DIR] [--jobs N]

Reason: c42 splits two road-user classes, adds atoms this source never measured and reads the grade
and curvature per road user at its position; the delivery's traces and manifests name the removed
classes, so the c42 decoder refuses them. The overlay is the
one deterministic step, outside the pipeline and before `recorded.dataset build`, that gives that
delivery a new source version in the new vocabulary.

What it changes, and nothing else:
- every manifest: the removed class atom `ru.tour_bus_or_limousine` becomes `ru.tour_or_shuttle_bus`
  and `ru.limousine`, `ru.trailer_or_combination` becomes `ru.trailer` and `ru.vehicle_combination`,
  each with the removed atom's state, which must be `absent` (a source that classed the union cannot
  tell its parts); every atom new in c42 that the source never measured is declared `absent` (the
  classes `ru.tow_car` and `ru.trimobile`, the attributes `ru.unladen_mass` and `ru.disabled`, the
  kinds `st.railway_track` and `st.impassable_section`, the sign relations `dev.governs_sidewalk` and
  `dev.governs_parking_space`), so each reads unknown; `st.grade` and `st.curvature`, now values at
  each road user's position, are declared `absent` whatever the source declared, since the source
  gave one value per region and a region's value is not the value where a user is; no `facts` key is
  added, so no declared fact is supplied; the
  `source` names the new source version and `built_from` records the delivery path, its
  source_versions, the input manifest's sha256, this script's sha256 and the target ontology's
  digests;
- every trace, per structure: the keys `grade` and `curvature` are removed, and no road user is given
  a `road_grade` or `road_curvature`; a road user that already carries one (a key this source
  predates) stops the overlay;
- every trace, per road user: a removed class in `unobserved_classes` is replaced, in place, by both
  classes it was split into (unknown stays unknown, for each part); a road user that carries a
  `classes` list (the closed world: a class it does not list is false) gets `tow_car` and `trimobile`
  in `unobserved_classes`, since the source never measured those classes and a false membership must
  not be read from its silence; `emergency_vehicle` listed in `classes` moves to `unobserved_classes`, since
  c42 declares a member only where the source confirms the warning lamps and siren the class requires
  and this source's labels were never confirmed under that meaning (an `emergency_vehicle` already
  unobserved, or absent from the manifest, is left so); a removed class in `classes` (a positive membership the source would have to
  split) or anywhere else in a scene stops the overlay: there is no information to decide which part
  it is; so does `tow_car` or `trimobile` in `classes`, a class this source predates;
- every recording's `metadata.json`: `trace_sha256` and `manifest_sha256` name the rewritten files;
- every other file is copied byte for byte (the source's reports keep its own vocabulary).
`OVERLAY.json` at the output's root records the inputs, the counts of each change and every
recording's digests before and after.

It is pinned: a delivery whose set scope or selection states another source_version, or any of whose
manifests is not the pinned one, is refused before anything is written; a trace whose sha256 is not
the one its metadata states is refused; the target ontology must be the pinned one (the sha256 of its
sorted full-split atom ids and of `ontology/ATOMS.md`), must remove exactly the two classes and hold
every atom written or redeclared here, and the migrated manifest must leave unlisted only the atom
the source already left unlisted. `law_split_version` is copied as the delivery states it. The
output is built once, into a new folder.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import shutil
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

PIPELINE = Path(__file__).resolve().parents[2] / "traffic-spec-agent"
sys.path.insert(0, str(PIPELINE))
from recorded.projection import atom_ids, iter_scenes  # noqa: E402

OVERLAY_ID = "c42-class-split-v5-r9"
PIN_SCOPE_SOURCE_VERSION = "5312244daf9c07869b5908d459ed0cfd4df98b05ec23cd466c475141abadb5ad"
PIN_SELECTION_SOURCE_VERSION = "d05455111173012d03a5fa14d08073439a09373290686711ac30e9cb5cc9987d"
PIN_MANIFEST_SHA256 = "d87f9f1fc33099dc536be4941f699519622592492180d39fa1fde05387739510"
PIN_MANIFEST_SOURCE = "traffic-spec-source-capabilities-v11"
NEW_SOURCE = f"{PIN_MANIFEST_SOURCE}+{OVERLAY_ID}"
#: the target ontology: sha256 of its full-split atom ids (sorted, one per line) and of `ontology/ATOMS.md`
PIN_ONTOLOGY_ATOM_IDS_SHA256 = "0d09939f0d645ce9a685cafde4f855f090746d3d7e5a660add839dec827eaee5"
PIN_ONTOLOGY_ATOMS_MD_SHA256 = "9cfcc93e9c9aa57aedbbfebf7564524e7e7bb6c118319e043a6a6e0f53ed12ce"
SCOPE, SELECTION = "sets/demo-train/scope.json", "sets/demo-train/selection.json"

#: removed class → the classes it was split into (their union is the removed class)
SPLIT = {"tour_bus_or_limousine": ["tour_or_shuttle_bus", "limousine"],
         "trailer_or_combination": ["trailer", "vehicle_combination"]}
#: atoms new in c42 that this source never measured, besides the split classes
UNMEASURED = ["ru.tow_car", "ru.trimobile", "ru.unladen_mass", "ru.disabled", "st.railway_track",
              "st.impassable_section", "dev.governs_sidewalk", "dev.governs_parking_space"]
UNMEASURED_CLASSES = ["tow_car", "trimobile"]
#: atoms c42 reads per road user at its position, which this source wrote once per region: declared
#: absent, the region keys dropped and no user key written
PER_USER = {"st.grade": "grade", "st.curvature": "curvature"}
PER_USER_KEYS = ("road_grade", "road_curvature")
#: classes whose c42 contract asks for a confirmation this source never gave: a listed membership
#: becomes unknown
UNCONFIRMED_CLASSES = ["emergency_vehicle"]
RULINGS = ["old emergency_vehicle labels not re-confirmed under the amended contract: a road user listing "
           "emergency_vehicle in classes has it moved to unobserved_classes (membership unknown)",
           "the source does not classify trimobiles: ru.trimobile is declared absent and every classified road user "
           "lists trimobile in unobserved_classes (membership unknown, never false)",
           "st.grade and st.curvature are per road user at its position: the source's per-region grade and curvature "
           "are dropped and both atoms declared absent; no whole-road value becomes a road user's value"]
#: atoms of the ontology the source's manifest leaves unlisted (read as absent)
SOURCE_UNLISTED = {"sig.hand_signal"}
REMOVED_TOKENS = tuple(SPLIT)


class OverlayError(ValueError):
    pass


def _sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def target_ontology(library: Path) -> dict:
    """The c42 ontology's atom ids and digests, refused unless it is the pinned one, removed exactly
    the split classes and holds every atom this overlay writes."""
    full = atom_ids(library / "splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean")
    atoms_md = library.parent / "ontology/ATOMS.md"
    present = [f"ru.{c}" for c in SPLIT if f"ru.{c}" in full]
    missing = [a for a in [f"ru.{n}" for ns in SPLIT.values() for n in ns] + UNMEASURED + list(PER_USER) if a not in full]
    if present or missing:
        raise OverlayError(f"{library}: not the c42 ontology (still has {present}, lacks {missing})")
    got = {"atoms_md_sha256": _sha(atoms_md.read_bytes()), "atom_ids_sha256": _sha("\n".join(sorted(full)).encode("utf-8"))}
    want = {"atoms_md_sha256": PIN_ONTOLOGY_ATOMS_MD_SHA256, "atom_ids_sha256": PIN_ONTOLOGY_ATOM_IDS_SHA256}
    if got != want:
        raise OverlayError(f"{library}: not the ontology this overlay is pinned to ({got} != {want})")
    return got | {"atom_ids": full}


def migrate_manifest(doc: dict, ontology: dict, built_from: dict) -> tuple[dict, dict]:
    """The manifest in the c42 vocabulary, and the changes made."""
    atoms, changes = {}, {"split": {}, "declared_absent": [], "per_user_declared_absent": {}}
    for k, v in doc["atoms"].items():
        cls = k[3:] if k.startswith("ru.") else None
        if cls in SPLIT:
            if v != "absent":
                raise OverlayError(f"manifest: {k} is {v!r}; a split class can be carried over only when absent")
            for n in SPLIT[cls]:
                atoms[f"ru.{n}"] = v
            changes["split"][k] = [f"ru.{n}" for n in SPLIT[cls]]
        else:
            atoms[k] = v
    for a in UNMEASURED:
        if a in atoms:
            raise OverlayError(f"manifest: {a} is already listed ({atoms[a]!r}); this source predates it")
        atoms[a] = "absent"
        changes["declared_absent"].append(a)
    for a in PER_USER:
        changes["per_user_declared_absent"][a] = atoms.get(a)
        atoms[a] = "absent"
    full = set(ontology["atom_ids"])
    if set(atoms) - full or full - set(atoms) != SOURCE_UNLISTED:
        raise OverlayError(f"manifest: after the overlay it lists {sorted(set(atoms) - full)} outside the ontology and "
                           f"leaves {sorted(full - set(atoms))} unlisted (expected {sorted(SOURCE_UNLISTED)})")
    out = {k: v for k, v in doc.items() if k != "atoms"}
    out["source"] = NEW_SOURCE
    out["atoms"] = atoms
    out["built_from"] = built_from
    return out, changes


def migrate_user(user: dict, where: str, counts: dict) -> None:
    """One road user's class marks in the c42 vocabulary (in place)."""
    cls = user.get("classes")
    if cls is not None and set(cls) & set(SPLIT):
        raise OverlayError(f"{where}: classified {sorted(set(cls) & set(SPLIT))}, a removed class: no information "
                           "tells which class it was split into")
    if cls is not None and set(cls) & set(UNMEASURED_CLASSES):
        raise OverlayError(f"{where}: classified {sorted(set(cls) & set(UNMEASURED_CLASSES))}, a class this source "
                           "predates")
    unobs = user.get("unobserved_classes")
    if unobs is not None:
        out: list[str] = []
        for c in unobs:
            for n in SPLIT.get(c, [c]):
                if n not in out:
                    out.append(n)
            if c in SPLIT:
                counts[f"unobserved {c} -> {' + '.join(SPLIT[c])}"] += 1
        user["unobserved_classes"] = out
    if cls is not None:
        for n in UNCONFIRMED_CLASSES:
            if n in cls:
                cls = user["classes"] = [c for c in cls if c != n]
                if n not in user.setdefault("unobserved_classes", []):
                    user["unobserved_classes"].append(n)
                counts[f"{n} moved from classes to unobserved_classes"] += 1
        for n in UNMEASURED_CLASSES:
            if n not in cls and n not in user.get("unobserved_classes", []):
                user.setdefault("unobserved_classes", []).append(n)
                counts[f"unobserved {n} added (classified user)"] += 1


def migrate_structure(st: dict, counts: dict) -> None:
    """One structure without the per-region grade and curvature (in place)."""
    for k in PER_USER.values():
        if k in st:
            del st[k]
            counts[f"structure {k} dropped"] += 1


def migrate_trace(args: tuple) -> dict:
    """Rewrite one trace (in a worker process); its record."""
    rid, src, dst, want_sha = args
    counts = {f"unobserved {c} -> {' + '.join(n)}": 0 for c, n in SPLIT.items()}
    counts |= {f"unobserved {n} added (classified user)": 0 for n in UNMEASURED_CLASSES}
    counts |= {f"{n} moved from classes to unobserved_classes": 0 for n in UNCONFIRMED_CLASSES}
    counts |= {f"structure {k} dropped": 0 for k in PER_USER.values()}
    counts |= {"scenes": 0, "users": 0, "users_without_classes": 0}
    in_hash, out_hash = hashlib.sha256(), hashlib.sha256()
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    with open(src, "rb") as fin, open(dst, "wb") as fout:
        class _Tee:
            def read(self, n=-1):
                b = fin.read(n)
                in_hash.update(b)
                return b

        def w(s: str) -> None:
            b = s.encode("utf-8")
            out_hash.update(b)
            fout.write(b)
        w('{"scenes":[')
        for scene in iter_scenes(_Tee()):
            for st in scene.get("structures", []):
                migrate_structure(st, counts)
            for u in scene.get("users", []):
                if any(k in u for k in PER_USER_KEYS):
                    raise OverlayError(f"recording {rid} t={scene.get('t')} track {u.get('track')}: carries "
                                       f"{sorted(k for k in PER_USER_KEYS if k in u)}, a key this source predates")
                counts["users"] += 1
                counts["users_without_classes"] += u.get("classes") is None
                migrate_user(u, f"recording {rid} t={scene.get('t')} track {u.get('track')}", counts)
            text = json.dumps(scene, separators=(",", ":"), allow_nan=False)
            if any(t in text for t in REMOVED_TOKENS):
                raise OverlayError(f"recording {rid} t={scene.get('t')}: a removed class is named outside the road "
                                   "users' class marks; no mapping is known for it")
            if counts["scenes"]:
                w(",")
            w(text)
            counts["scenes"] += 1
        w("]}")
    if in_hash.hexdigest() != want_sha:
        raise OverlayError(f"recording {rid}: its trace's sha256 {in_hash.hexdigest()} is not the {want_sha} its "
                           "metadata states")
    return {"recording_id": rid, "trace_sha256_before": want_sha, "trace_sha256": out_hash.hexdigest(), "counts": counts}


def check_pins(delivery: Path) -> tuple[list[dict], list[Path]]:
    """The delivery's recordings and its manifest files, refused unless every pin holds."""
    scope = json.loads((delivery / SCOPE).read_bytes())
    selection = json.loads((delivery / SELECTION).read_bytes())
    if scope.get("source_version") != PIN_SCOPE_SOURCE_VERSION or selection.get("source_version") != PIN_SELECTION_SOURCE_VERSION:
        raise OverlayError(f"{delivery}: source_version {scope.get('source_version')!r} (scope), "
                           f"{selection.get('source_version')!r} (selection); this overlay is pinned to "
                           f"{PIN_SCOPE_SOURCE_VERSION} and {PIN_SELECTION_SOURCE_VERSION}")
    manifests = sorted(delivery.rglob("manifest.json"))
    other = [str(p.relative_to(delivery)) for p in manifests if _sha(p.read_bytes()) != PIN_MANIFEST_SHA256]
    if other:
        raise OverlayError(f"{delivery}: manifests other than the pinned {PIN_MANIFEST_SHA256}: {other[:6]}")
    rows = list(csv.DictReader(io.StringIO((delivery / "recordings.csv").read_text(encoding="utf-8"))))
    for r in rows:
        meta = json.loads((delivery / r["metadata"]).read_bytes())
        if meta.get("manifest_sha256") != PIN_MANIFEST_SHA256 or meta.get("recording_id") != r["recording_id"]:
            raise OverlayError(f"recording {r['recording_id']}: its metadata does not name the pinned manifest")
    traces = {r["trace"] for r in rows}
    stray = [str(p.relative_to(delivery)) for p in delivery.rglob("trace.json") if str(p.relative_to(delivery)) not in traces]
    if stray:
        raise OverlayError(f"{delivery}: traces recordings.csv does not list: {stray[:6]}")
    return rows, manifests


def build(delivery: str | Path, out: str | Path, library: str | Path, jobs: int = 8) -> dict:
    delivery, out, library = Path(delivery).resolve(), Path(out), Path(library).resolve()
    if out.exists():
        raise OverlayError(f"{out} exists: the overlay is written once, into a new folder")
    ontology = target_ontology(library)
    rows, manifests = check_pins(delivery)
    script = Path(__file__).resolve()
    built_from = {"overlay": OVERLAY_ID, "script": "pipeline/evaluation/overlays/" + script.name,
                  "script_sha256": _sha(script.read_bytes()), "delivery": str(delivery),
                  "scope_source_version": PIN_SCOPE_SOURCE_VERSION,
                  "selection_source_version": PIN_SELECTION_SOURCE_VERSION,
                  "manifest_sha256": PIN_MANIFEST_SHA256, "manifest_source": PIN_MANIFEST_SOURCE,
                  "ontology": {k: ontology[k] for k in ("atoms_md_sha256", "atom_ids_sha256")},
                  "rulings": RULINGS}
    doc = json.loads(manifests[0].read_bytes())
    if doc.get("source") != PIN_MANIFEST_SOURCE:
        raise OverlayError(f"manifest source {doc.get('source')!r} is not {PIN_MANIFEST_SOURCE}")
    new_manifest, mchanges = migrate_manifest(doc, ontology, built_from)
    mbytes = (json.dumps(new_manifest, indent=2) + "\n").encode("utf-8")

    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    try:
        tmp.mkdir(parents=True)
        traces = {r["trace"] for r in rows}
        metas = {r["metadata"] for r in rows}
        mrel = {str(p.relative_to(delivery)) for p in manifests}
        copied, copied_old_names = 0, []
        for p in sorted(delivery.rglob("*")):
            if not p.is_file():
                continue
            rel = str(p.relative_to(delivery))
            if rel in traces or rel in metas:
                continue
            (tmp / rel).parent.mkdir(parents=True, exist_ok=True)
            if rel in mrel:
                (tmp / rel).write_bytes(mbytes)
                continue
            shutil.copyfile(p, tmp / rel)
            copied += 1
            data = p.read_bytes()
            if any(t.encode() in data for t in REMOVED_TOKENS):
                copied_old_names.append(rel)
        work = [(r["recording_id"], str(delivery / r["trace"]), str(tmp / r["trace"]),
                 json.loads((delivery / r["metadata"]).read_bytes())["trace_sha256"]) for r in rows]
        if jobs <= 1:
            done = [migrate_trace(w) for w in work]
        else:
            with ProcessPoolExecutor(min(jobs, len(work))) as pool:
                done = list(pool.map(migrate_trace, work))
        recs = {}
        for r, d in zip(rows, done):
            meta = json.loads((delivery / r["metadata"]).read_bytes())
            meta["trace_sha256"], meta["manifest_sha256"] = d["trace_sha256"], _sha(mbytes)
            (tmp / r["metadata"]).write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
            recs[r["recording_id"]] = {"trace_sha256_before": d["trace_sha256_before"], "trace_sha256": d["trace_sha256"],
                                       "counts": d["counts"]}
        totals: dict[str, int] = {}
        for d in done:
            for k, v in d["counts"].items():
                totals[k] = totals.get(k, 0) + v
        record = {"overlay": OVERLAY_ID, "built_from": built_from, "manifest_sha256": _sha(mbytes),
                  "manifest_changes": mchanges,
                  "files": {"manifests_rewritten": len(mrel), "traces_rewritten": len(done), "metadata_rewritten": len(rows),
                            "copied_unchanged": copied, "copied_naming_removed_classes": copied_old_names},
                  "trace_changes": totals, "recordings": recs}
        (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return record


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("delivery")
    p.add_argument("out")
    p.add_argument("--library", default=str(PIPELINE / "library"))
    p.add_argument("--jobs", type=int, default=8)
    a = p.parse_args(argv)
    try:
        rec = build(a.delivery, a.out, a.library, a.jobs)
    except OverlayError as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    print(json.dumps({k: rec[k] for k in ("manifest_sha256", "manifest_changes", "files", "trace_changes")}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
