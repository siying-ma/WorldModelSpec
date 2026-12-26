"""The training dataset as a folder, built from one data delivery: every recording projected onto the
active split, each source's manifest projected once, the labels in one index, and a data version
over every input.

Reason: the label check and evaluation read the same recordings many times; a folder built once by
this script replaces reading the delivery on every run and makes the training set inspectable.

A delivery is independent: a dataset is built from exactly one, and its traces, manifests, labels
and validation all come from it; nothing of another delivery is mixed in, and a new delivery gives a
new dataset folder and a new data version. A delivery is a restored directory holding:
- `recordings.csv`: one row per recording (`recording_id`, `case_id`, `cell_id`, `law_id`, and the
  relative paths of its `video`, `trace` and `metadata`);
- `inputs/shared/manifest.json`: the manifest the delivery shares;
- `sets/demo-train/`: `manifest.json`, `scope.json` (the set id and split) and `selection.json`
  (every member with its split and status);
- per recording, beside its `trace.json`: `manifest.json` and `metadata.json` (`recording_id`,
  `case_id`, `law_id`, `expected_label`, `trace_sha256`, `manifest_sha256`, ...; under the window
  contract also `label_contract` and `label_window_ms`).

Label contract. Every recording of a delivery states the same contract (`recorded.labels`): v1 (none
stated: a label judges the whole recording), or window-v1, where each recording's metadata gives the
window its label judges (`label_window_ms`). The dataset keeps the contract in `DATASET.json` and each
window in the recording's `record.json` and in `DATASET.json` (`label_windows`); the windows enter the
data version, so a v1 dataset's version is what it was before the window contract existed.

Human labels. A judgment-call recording names no verdict until the independent human study, which
lies outside the simulation and formalization pipelines, labels it. The build may be given that
study's labels as a CSV file (`recording_id`, `verdict`, `basis`): each row names a recording of the
delivery by its full id, a verdict (`compliant` or `violated`) and where the verdict comes from. The
row's label replaces the recording's judgment call, recorded as `human study: <verdict>`, and from
then on is a plain label. Refused: a recording the delivery does not list or the build excludes, one
whose delivery label is not a judgment call, a recording listed twice, another verdict, and an empty
basis. The delivery's own label stays in the recording's `record.json`, and every applied row in
`DATASET.json`; the rows enter the data version.

Operator labels. A disputed label is the operator's to decide. The build may be given the operator's
rulings as a CSV file of the same columns: each row names a recording of the delivery by its full id,
a verdict (`compliant`, `violated` or `not_applicable`) and the ruling's basis. The row's label
replaces the recording's label whatever the delivery gave (a verdict, a judgment call or no label),
recorded as `operator ruling: <verdict>`, and from then on is a plain label. Refused: a recording the
delivery does not list or the build excludes, a recording listed twice, another verdict, an empty
basis, and a recording the human labels file also lists (a recording takes one label; a ruling on a
human label is given by moving its row to the operator labels). The delivery's own label stays in the
recording's `record.json`, and every applied row in `DATASET.json`; the rows enter the data version.

The build reads only the demo-train set: a recording whose path lies outside `work/demo-train/`, or
that the selection does not list as an accepted training member, is refused before any of its files
is read. Each trace and each recording's manifest must have the sha256 its metadata states; a
mismatch is refused. Recordings are grouped by the sha256 of their manifest: each group is one
source (a scene-graph generator or adapter version), since what can be observed depends on the
source, not on the recording.

Layout of `<out>/`:
- `sources/<manifest sha256>/`: `manifest.json` (projected onto the active split once per source:
  held-out atoms dropped, split atoms it does not list declared absent; what the monitor reads) and
  `projection.json` (the projection record);
- `recordings/<recording_id>/`: `trace.json` (projected: unchanged but for retired road-user
  classes) and `record.json` (its source, its delivery paths, the sha256 of its metadata, the
  trace's projection record, and for a human label or an operator ruling the delivery's label and
  the row applied);
- `INDEX.csv`: one row per recording (id, case, law, source, normalized verdict, recorded label,
  scenes, sha256 of the projected trace);
- `DATASET.json`: the layout, the data version, the split, the label contract (`recorded.labels`)
  and, under window-v1, every recording's window, the delivery's path and identity, the sources, every excluded
  recording with its reason, the human labels and the operator labels applied (each with the sha256
  of its file), and the counts.

The delivery's identity is the sha256 over its shared files (`recordings.csv`, the shared manifest,
the set's manifest, scope and selection) and every included recording's metadata. The data version
is the sha256 over that identity, the split and its atom ids, the label contract, the exclusions,
each source's projected manifest sha256, each recording's id, source, projected trace sha256 and
label fields, every human label applied and every operator label applied, so any change of input
gives a new version; a build without human or operator labels has no part for them.

A dataset folder of any other layout is refused when it is read: it is rebuilt from one delivery.

Several datasets (each built from its own delivery) are read together through `Datasets`, which keeps
each one whole and apart and names its recordings `<dataset key>:<recording id>`.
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

from . import labels, projection
from .projection import _sha

LAYOUT = "one-delivery-v2"
SET = "demo-train"
SET_SPLIT = "training"
LABEL_FIELDS = ["recording_id", "verdict", "basis"]
INDEX_FIELDS = ["recording_id", "case_id", "law_id", "source", "verdict", "recorded_label", "scenes", "trace_sha256"]
CSV_FIELDS = ["recording_id", "case_id", "cell_id", "law_id", "video", "trace", "metadata"]
SHARED_FILES = ["recordings.csv", "inputs/shared/manifest.json", f"sets/{SET}/manifest.json",
                f"sets/{SET}/scope.json", f"sets/{SET}/selection.json"]
REBUILD = "rebuild the dataset from one delivery (python -m recorded.dataset build <delivery> <out>)"


class DatasetError(ValueError):
    pass


def _inside(root: Path, rel: str, what: str) -> Path:
    """`root / rel`, refused when `rel` is absolute or leaves `root`."""
    p = Path(rel)
    if not rel or p.is_absolute() or ".." in p.parts:
        raise DatasetError(f"{what} {rel!r} is not a relative path inside the delivery")
    return root / p


def read_delivery(delivery: Path) -> tuple[list[dict], dict, dict]:
    """The delivery's rows of `recordings.csv`, its shared files (name → bytes) and its demo-train
    selection (recording id → its members). A file missing, a set or split other than demo-train, a row
    listed twice or a row whose paths leave the delivery is refused."""
    missing = [f for f in SHARED_FILES if not (delivery / f).is_file()]
    if missing:
        raise DatasetError(f"{delivery}: not a restored delivery, missing {missing}")
    shared = {f: (delivery / f).read_bytes() for f in SHARED_FILES}
    scope = json.loads(shared[f"sets/{SET}/scope.json"])
    if scope.get("set_id") != SET or scope.get("split", SET_SPLIT) != SET_SPLIT:
        raise DatasetError(f"{delivery}: the set is {scope.get('set_id')!r} ({scope.get('split')!r}); only the {SET} set "
                           f"({SET_SPLIT}) is read")
    members = json.loads(shared[f"sets/{SET}/selection.json"]).get("members") or []
    selection: dict[str, list[dict]] = {}
    for m in members:
        if m.get("recording_id"):
            selection.setdefault(m["recording_id"], []).append(m)
    reader = csv.DictReader(io.StringIO(shared["recordings.csv"].decode("utf-8")))
    if reader.fieldnames != CSV_FIELDS:
        raise DatasetError(f"{delivery}/recordings.csv: columns {reader.fieldnames}, expected {CSV_FIELDS}")
    rows = list(reader)
    ids = [r["recording_id"] for r in rows]
    if len(ids) != len(set(ids)):
        raise DatasetError(f"{delivery}/recordings.csv: a recording is listed twice")
    for r in rows:
        for k in ("trace", "metadata", "video"):
            _inside(delivery, r[k], f"recording {r['recording_id']}: {k}")
    return rows, shared, selection


def held_out(row: dict, selection: dict) -> str | None:
    """Why a row is not a demo-train recording (decided on the index and the selection alone, before
    any of its files is read); None when it is one."""
    rid = row["recording_id"]
    for k in ("trace", "metadata"):
        if Path(row[k]).parts[:2] != ("work", SET):
            return f"its {k} lies outside work/{SET}/"
    ms = selection.get(rid)
    if not ms:
        return f"the {SET} selection does not list it"
    for m in ms:
        if m.get("split") != SET_SPLIT or m.get("set", SET) != SET:
            return f"the selection marks it {m.get('set', m.get('split'))!r}, not {SET}"
    if not any(m.get("status") == "accepted" for m in ms):
        return f"the selection lists it {sorted(str(m.get('status')) for m in ms)}, not accepted"
    return None


def _project_one(args: tuple) -> dict:
    """Project one recording's trace (in a worker process), refused unless its sha256 is the one its
    metadata states."""
    rid, trace_in, out_dir, want_sha = args
    with Path(trace_in).open("rb") as f:
        rec = projection.project_trace(f, Path(out_dir) / "trace.json")
    if rec.input_sha256 != want_sha:
        raise DatasetError(f"recording {rid}: its trace's sha256 {rec.input_sha256} is not the {want_sha} its metadata states")
    return rec.to_dict()


def _read_labels(path: str | Path, verdicts: tuple[str, ...], what: str) -> tuple[list[dict], str]:
    """The rows of a labels CSV file (`what`: human or operator) and the file's sha256. A file of other
    columns, a row without a full recording id, a recording listed twice, a verdict not in `verdicts`
    or an empty basis is refused, and so is a file that is missing or lists no row."""
    try:
        raw = Path(path).read_bytes()
    except OSError as e:
        raise DatasetError(f"{path}: the {what} labels file cannot be read ({e})") from None
    reader = csv.DictReader(io.StringIO(raw.decode("utf-8")))
    if reader.fieldnames != LABEL_FIELDS:
        raise DatasetError(f"{path}: columns {reader.fieldnames}, expected {LABEL_FIELDS}")
    rows, seen = [], set()
    for r in reader:
        rid, verdict, basis = (str(r.get(k) or "").strip() for k in LABEL_FIELDS)
        if len(rid) != 64 or any(c not in "0123456789abcdef" for c in rid):
            raise DatasetError(f"{path}: {rid!r} is not a full recording id")
        if rid in seen:
            raise DatasetError(f"{path}: recording {rid} is listed twice")
        if verdict not in verdicts:
            raise DatasetError(f"{path}: recording {rid}: verdict {verdict!r} is not one of {list(verdicts)}")
        if not basis:
            raise DatasetError(f"{path}: recording {rid}: no basis")
        seen.add(rid)
        rows.append({"recording_id": rid, "verdict": verdict, "basis": basis})
    if not rows:
        raise DatasetError(f"{path}: the {what} labels file lists no recording")
    return rows, _sha(raw)


def read_human_labels(path: str | Path) -> tuple[list[dict], str]:
    """The rows of the human study's labels file and its sha256 (verdicts `compliant`, `violated`)."""
    return _read_labels(path, labels.HUMAN_VERDICTS, "human")


def read_operator_labels(path: str | Path) -> tuple[list[dict], str]:
    """The rows of the operator's rulings file and its sha256 (verdicts `compliant`, `violated`,
    `not_applicable`)."""
    return _read_labels(path, labels.OPERATOR_VERDICTS, "operator")


def data_version(identity: str, split: str, active: list[str], exclude: dict[str, str], sources: dict[str, dict],
                 rows: list[dict], human: dict[str, dict] | None = None,
                 operator: dict[str, dict] | None = None, windows: dict[str, list] | None = None) -> str:
    """The sha256 over every input of a dataset (see the module's description)."""
    parts = [["delivery", identity], ["split", split, sorted(active)],
             ["label_contract", labels.WINDOW_CONTRACT if windows else labels.CONTRACT],
             ["excluded", sorted(exclude.items())]]
    if windows:
        parts.append(["label_windows", sorted((rid, list(w)) for rid, w in windows.items())])
    if human:
        parts.append(["human_labels", sorted((rid, h["verdict"], h["basis"]) for rid, h in human.items())])
    if operator:
        parts.append(["operator_labels", sorted((rid, o["verdict"], o["basis"]) for rid, o in operator.items())])
    parts += [["source", s, sources[s]["manifest_sha256"]] for s in sorted(sources)]
    parts += [["recording", r["recording_id"], r["source"], r["trace_sha256"], r["recorded_label"], r["verdict"]]
              for r in sorted(rows, key=lambda r: r["recording_id"])]
    h = hashlib.sha256()
    for p in parts:
        h.update(json.dumps(p, sort_keys=True).encode("utf-8") + b"\0")
    return h.hexdigest()


def build(delivery: str | Path, out: str | Path, library: str | Path, split: str = "train", jobs: int = 4,
          exclude: dict[str, str] | None = None, human_labels: str | Path | None = None,
          operator_labels: str | Path | None = None) -> dict:
    """Write the dataset folder `out` from the restored `delivery`. `exclude` maps a recording id of
    the delivery to the reason it is left out (none of its files is read); `human_labels` is the human
    study's labels file for the delivery's judgment calls; `operator_labels` is the operator's rulings
    file, whose labels replace the delivery's. Returns `DATASET.json`."""
    delivery, out, exclude = Path(delivery).resolve(), Path(out), dict(exclude or {})
    human_rows, human_sha = read_human_labels(human_labels) if human_labels else ([], None)
    human = {h["recording_id"]: h for h in human_rows}
    operator_rows, operator_sha = read_operator_labels(operator_labels) if operator_labels else ([], None)
    operator = {o["recording_id"]: o for o in operator_rows}
    both = sorted(set(human) & set(operator))
    if both:
        raise DatasetError(f"recordings listed in both the human and the operator labels files: {both[:6]}")
    if out.exists():
        raise DatasetError(f"{out} exists: a dataset is built once, into a new folder")
    active, full = projection.split_ids(Path(library), split), projection.split_ids(Path(library), "full")
    rows_in, shared, selection = read_delivery(delivery)
    unknown = set(exclude) - {r["recording_id"] for r in rows_in}
    if unknown:
        raise DatasetError(f"excluded recordings the delivery does not list: {sorted(unknown)}")
    refused = [f"{r['recording_id']}: {why}" for r in rows_in if (why := held_out(r, selection))]
    if refused:
        raise DatasetError(f"held out or not in the {SET} set, refused: " + "; ".join(refused[:6]))
    chosen = [r for r in rows_in if r["recording_id"] not in exclude]
    stray = sorted(set(human) - {r["recording_id"] for r in chosen})
    if stray:
        raise DatasetError(f"human labels for recordings the build does not include (not listed or excluded): {stray[:6]}")
    stray = sorted(set(operator) - {r["recording_id"] for r in chosen})
    if stray:
        raise DatasetError(f"operator labels for recordings the build does not include (not listed or excluded): {stray[:6]}")

    # metadata, labels and manifests: small, read first; every check before a trace is projected
    recs, manifests, meta_sha, contracts, windows = [], {}, {}, set(), {}
    for r in chosen:
        rid = r["recording_id"]
        trace, mpath = _inside(delivery, r["trace"], "trace"), _inside(delivery, r["metadata"], "metadata")
        if trace.parent != mpath.parent:
            raise DatasetError(f"recording {rid}: its trace and metadata are not in one folder")
        mbytes = mpath.read_bytes() if mpath.is_file() else None
        if mbytes is None or not trace.is_file() or not (trace.parent / "manifest.json").is_file():
            raise DatasetError(f"recording {rid}: its trace, manifest or metadata is missing from the delivery")
        try:
            meta = json.loads(mbytes)
        except ValueError as e:
            raise DatasetError(f"recording {rid}: its metadata is not JSON ({e})") from None
        for k in ("recording_id", "case_id", "law_id"):
            if meta.get(k) != r[k]:
                raise DatasetError(f"recording {rid}: its metadata's {k} {meta.get(k)!r} is not the index's {r[k]!r}")
        try:
            lab = labels.from_metadata(meta, f"recording {rid} metadata")
            contracts.add(labels.contract_of(meta, f"recording {rid} metadata"))
        except labels.LabelError as e:
            raise DatasetError(str(e)) from None
        if len(contracts) > 1:
            raise DatasetError(f"recording {rid}: the delivery's recordings state different label contracts {sorted(contracts)}")
        if lab.window_ms is not None:
            windows[rid] = [lab.window_ms[0], lab.window_ms[1]]
        if rid in human:
            if not labels.is_judgment_call(lab.recorded_label):
                raise DatasetError(f"recording {rid}: a human label replaces only a judgment call; its delivery label "
                                   f"is {lab.recorded_label!r}")
            human[rid] = {**human[rid], "delivery_label": lab.recorded_label}
            lab = labels.Label(law_id=lab.law_id, verdict=human[rid]["verdict"],
                               recorded_label=labels.human(human[rid]["verdict"]), window_ms=lab.window_ms)
        if rid in operator:
            operator[rid] = {**operator[rid], "delivery_label": lab.recorded_label}
            lab = labels.Label(law_id=lab.law_id, verdict=operator[rid]["verdict"],
                               recorded_label=labels.operator(operator[rid]["verdict"]), window_ms=lab.window_ms)
        man = (trace.parent / "manifest.json").read_bytes()
        man_sha = _sha(man)
        if man_sha != meta.get("manifest_sha256"):
            raise DatasetError(f"recording {rid}: its manifest's sha256 {man_sha} is not the {meta.get('manifest_sha256')} "
                               "its metadata states")
        if not isinstance(meta.get("trace_sha256"), str) or len(meta["trace_sha256"]) != 64:
            raise DatasetError(f"recording {rid}: its metadata states no trace sha256")
        manifests.setdefault(man_sha, man)
        meta_sha[rid] = _sha(mbytes)
        recs.append((r, meta, lab, man_sha, trace))

    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    try:
        (tmp / "recordings").mkdir(parents=True)
        (tmp / "sources").mkdir()                         # a dataset every recording of which is excluded has none
        shared_sha = _sha(shared["inputs/shared/manifest.json"])
        sources = {}
        for s, man in sorted(manifests.items()):
            try:
                prj = projection.write_manifest(man, tmp / "sources" / s, active, full, split)
            except projection.ProjectionError as e:
                raise DatasetError(f"source {s}: {e}") from None
            doc = json.loads(man)
            sources[s] = {"manifest_sha256": prj.output_sha256, "source": doc.get("source"),
                          "shared_manifest": s == shared_sha, "excluded_atoms": len(prj.excluded),
                          "added_absent": len(prj.added_absent),
                          "recordings": sum(1 for x in recs if x[3] == s)}
        work = [(r["recording_id"], str(trace), str(tmp / "recordings" / r["recording_id"]), meta["trace_sha256"])
                for r, meta, _lab, _s, trace in recs]
        if jobs <= 1 or len(work) <= 1:
            done = [_project_one(w) for w in work]
        else:
            with ProcessPoolExecutor(min(jobs, len(work))) as pool:
                done = list(pool.map(_project_one, work))
        rows = []
        for (r, meta, lab, s, trace), prj in zip(recs, done):
            rid = r["recording_id"]
            record = {"recording_id": rid, "source": s,
                      "delivery": {"trace": r["trace"], "manifest": str(Path(r["trace"]).parent / "manifest.json"),
                                   "metadata": r["metadata"], "metadata_sha256": meta_sha[rid]},
                      "trace_projection": prj}
            if rid in human:
                record["human_label"] = {k: human[rid][k] for k in ("delivery_label", "verdict", "basis")}
            if rid in operator:
                record["operator_label"] = {k: operator[rid][k] for k in ("delivery_label", "verdict", "basis")}
            if rid in windows:
                record["label_window_ms"] = windows[rid]
            (tmp / "recordings" / rid / "record.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
            rows.append({"recording_id": rid, "case_id": r["case_id"], "law_id": r["law_id"], "source": s,
                         "verdict": lab.verdict or "", "recorded_label": lab.recorded_label,
                         "scenes": prj["scenes"], "trace_sha256": prj["output_sha256"]})
        buf = io.StringIO()
        w = csv.DictWriter(buf, INDEX_FIELDS)
        w.writeheader()
        w.writerows(rows)
        (tmp / "INDEX.csv").write_text(buf.getvalue(), encoding="utf-8")
        files_sha = {f: _sha(b) for f, b in shared.items()}
        h = hashlib.sha256()
        for part in [f"{f}:{files_sha[f]}" for f in SHARED_FILES] + [f"metadata:{rid}:{meta_sha[rid]}" for rid in sorted(meta_sha)]:
            h.update(part.encode("utf-8") + b"\0")
        identity = h.hexdigest()
        scope = json.loads(shared[f"sets/{SET}/scope.json"])
        version = data_version(identity, split, active, exclude, sources, rows, human, operator, windows)
        meta = {"layout": LAYOUT, "data_version": version, "split": split, "split_atoms": len(active),
                "label_contract": labels.WINDOW_CONTRACT if "window-v1" in contracts else labels.CONTRACT,
                **({"label_windows": dict(sorted(windows.items()))} if "window-v1" in contracts else {}),
                "delivery": {"path": str(delivery), "identity": identity, "files": files_sha, "set": SET,
                             "scope_source_version": scope.get("source_version"),
                             "law_split_version": scope.get("law_split_version")},
                "sources": sources, "excluded": exclude,
                **({"human_labels": {"file_sha256": human_sha,
                                     "recordings": {rid: {k: h[k] for k in ("delivery_label", "verdict", "basis")}
                                                    for rid, h in sorted(human.items())}}} if human else {}),
                **({"operator_labels": {"file_sha256": operator_sha,
                                        "recordings": {rid: {k: o[k] for k in ("delivery_label", "verdict", "basis")}
                                                       for rid, o in sorted(operator.items())}}} if operator else {}),
                "held_out": f"only the {SET} set is read; a recording outside it is refused before any of its files is read",
                "counts": {"recordings": len(rows), "sources": len(sources),
                           "labelled": sum(bool(r["verdict"]) for r in rows),
                           "unlabelled": sum(not r["verdict"] for r in rows),
                           "scenes": sum(r["scenes"] for r in rows)}}
        (tmp / "DATASET.json").write_text(json.dumps(meta, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return meta


class Dataset:
    """A built dataset folder, read only. A folder of another layout is refused, never half-read."""

    def __init__(self, path: str | Path):
        self.path = Path(path)
        f = self.path / "DATASET.json"
        if not f.is_file():
            raise DatasetError(f"{self.path}: no DATASET.json, not a dataset folder")
        self.meta = json.loads(f.read_text(encoding="utf-8"))
        with (self.path / "INDEX.csv").open(encoding="utf-8") as fh:
            reader = csv.DictReader(fh)
            self.rows = list(reader)
        if self.meta.get("layout") != LAYOUT or reader.fieldnames != INDEX_FIELDS or not (self.path / "sources").is_dir():
            raise DatasetError(f"{self.path}: not a dataset of the current layout (one delivery, one manifest per source, "
                               f"the labels in the index): {REBUILD}")
        try:
            self.contract = labels.contract_of(self.meta, f"{self.path}/DATASET.json")
        except ValueError as e:
            raise DatasetError(str(e)) from None
        self.windows: dict[str, list] = dict(self.meta.get("label_windows") or {}) if self.contract == "window-v1" else {}
        if self.contract == "window-v1":
            missing = sorted(r["recording_id"] for r in self.rows if r["recording_id"] not in self.windows)
            if missing:
                raise DatasetError(f"{self.path}: a window-v1 dataset lists recordings without a label window: {missing[:6]}")
        self.sources: dict[str, dict] = dict(self.meta.get("sources") or {})
        self._row = {r["recording_id"]: r for r in self.rows}
        if len(self._row) != len(self.rows):
            raise DatasetError(f"{self.path}: a recording is listed twice")
        bad = sorted(r["recording_id"] for r in self.rows if r["source"] not in self.sources)
        if bad:
            raise DatasetError(f"{self.path}: recordings name a source DATASET.json does not list: {bad[:6]}")

    @property
    def data_version(self) -> str:
        return self.meta["data_version"]

    def keys(self) -> list[tuple[str, str]]:
        """Every (data version, recording id): the fixed set a run scores."""
        return [(self.data_version, r["recording_id"]) for r in self.rows]

    def row(self, recording_id: str) -> dict:
        return self._row[recording_id]

    def files(self, recording_id: str) -> dict[str, Path]:
        """The recording's projected trace, its source's projected manifest, and its record."""
        d = self.path / "recordings" / recording_id
        return {"trace": d / "trace.json", "manifest": self.path / "sources" / self.row(recording_id)["source"] / "manifest.json",
                "record": d / "record.json"}

    def expected_sha256(self, recording_id: str) -> dict[str, str]:
        """The sha256 the dataset states for the recording's trace and its source's manifest."""
        r = self.row(recording_id)
        return {"trace": r["trace_sha256"], "manifest": self.sources[r["source"]]["manifest_sha256"]}

    def index_sha256(self) -> str:
        """The sha256 of the index that holds the labels, read now."""
        return _sha((self.path / "INDEX.csv").read_bytes())

    def label(self, recording_id: str) -> labels.Label:
        """The recording's label from the index, read again under the label contract, with its window
        under window-v1; an index row whose verdict is not what its recorded label gives is refused."""
        r = self.row(recording_id)
        where = f"{self.path}/INDEX.csv {recording_id}"
        try:
            verdict = labels.verdict_of(r["recorded_label"])
        except ValueError as e:
            raise DatasetError(f"{where}: {e}") from None
        if (verdict or "") != r["verdict"]:
            raise DatasetError(f"{where}: verdict {r['verdict']!r} is not the {verdict!r} its recorded label gives")
        w = self.windows.get(recording_id)
        return labels.Label(law_id=r["law_id"], verdict=verdict, recorded_label=r["recorded_label"],
                            window_ms=(float(w[0]), float(w[1])) if w else None)


#: Joins several dataset locations in one option value.
SEPARATOR = ","
#: How many hex digits of a dataset's data version name it among several (its key).
KEY_DIGITS = 12


def dataset_paths(spec) -> list[str]:
    """The dataset locations an option names: one path, several joined by `SEPARATOR`, or a list or
    tuple of them. An empty or repeated entry is refused."""
    parts = [str(x) for x in spec] if isinstance(spec, (list, tuple)) else str(spec).split(SEPARATOR)
    parts = [p.strip() for p in parts]
    if not parts or any(not p for p in parts):
        raise DatasetError(f"{spec!r}: an empty dataset location")
    if len(set(parts)) != len(parts):
        raise DatasetError(f"{spec!r}: a dataset is named twice")
    return parts


class Datasets:
    """Several built datasets read side by side, each through its own `Dataset` (its own description,
    index, labels and source manifests): nothing of one is mixed into another. A dataset is named by
    its key, the first `KEY_DIGITS` hex digits of its data version; a recording by
    `<dataset key>:<recording id>`, so equal recording ids in two datasets are two recordings. The
    data version and the index digest of the whole are digests over each dataset's own, by key, so
    the order the datasets are given in does not matter. Refused: the same data version twice, two
    datasets whose deliveries list the same recordings (the same `recordings.csv`: one delivery built
    or taken in twice, whose recordings would be counted twice), and datasets projected on different
    splits. Read only, with the interface of `Dataset` the label check uses."""

    def __init__(self, paths):
        members = [d if isinstance(d, Dataset) else Dataset(d) for d in paths]
        if len(members) < 2:
            raise DatasetError("several datasets are read together only when there are at least two")
        self.members: dict[str, Dataset] = {}
        for d in members:
            k = d.data_version[:KEY_DIGITS]
            if k in self.members:
                raise DatasetError(f"{d.path} and {self.members[k].path}: the same data version {k}")
            self.members[k] = d
        listed: dict[str, Path] = {}
        for d in members:
            dl = d.meta.get("delivery") or {}
            ident = (dl.get("files") or {}).get("recordings.csv") or dl.get("identity")
            if ident in listed:
                raise DatasetError(f"{d.path} and {listed[ident]}: built from deliveries that list the same recordings "
                                   f"(recordings.csv {str(ident)[:12]}); a delivery's recordings are read once")
            listed[ident] = d.path
        splits = {d.meta.get("split") for d in members}
        if len(splits) != 1:
            raise DatasetError(f"datasets projected on different splits {sorted(map(str, splits))}: {REBUILD}")
        self.meta = {"split": splits.pop()}
        self.members = dict(sorted(self.members.items()))
        self.rows = [{**r, "recording_id": self.key(k, r["recording_id"]), "dataset": k, "recording": r["recording_id"]}
                     for k, d in self.members.items() for r in d.rows]

    @staticmethod
    def key(dataset_key: str, recording_id: str) -> str:
        return f"{dataset_key}:{recording_id}"

    def split_key(self, key: str) -> tuple[Dataset, str]:
        """The dataset and the recording id a recording key names; `KeyError` for any other key."""
        k, sep, rid = key.partition(":")
        if not sep or k not in self.members:
            raise KeyError(key)
        return self.members[k], rid

    @property
    def paths(self) -> list[str]:
        return [str(d.path) for d in self.members.values()]

    @property
    def data_version(self) -> str:
        return _sha(json.dumps(sorted((k, d.data_version) for k, d in self.members.items())).encode("utf-8"))

    def identities(self) -> dict[str, dict]:
        """Per dataset key: its data version, index digest and split, read now."""
        return {k: {"data_version": d.data_version, "index": d.index_sha256(), "split": d.meta.get("split")}
                for k, d in self.members.items()}

    def index_sha256(self) -> str:
        return _sha(json.dumps(sorted((k, d.index_sha256()) for k, d in self.members.items())).encode("utf-8"))

    def keys(self) -> list[tuple[str, str]]:
        return [(self.data_version, r["recording_id"]) for r in self.rows]

    def row(self, key: str) -> dict:
        d, rid = self.split_key(key)
        return {**d.row(rid), "recording_id": key}

    def files(self, key: str) -> dict[str, Path]:
        d, rid = self.split_key(key)
        return d.files(rid)

    def expected_sha256(self, key: str) -> dict[str, str]:
        d, rid = self.split_key(key)
        return d.expected_sha256(rid)

    def label(self, key: str) -> labels.Label:
        d, rid = self.split_key(key)
        return d.label(rid)


def open_datasets(spec) -> Dataset | Datasets:
    """The dataset(s) an option names (`dataset_paths`): one location opens that `Dataset`, exactly as
    before; several open a `Datasets`."""
    ps = dataset_paths(spec)
    return Dataset(ps[0]) if len(ps) == 1 else Datasets(ps)


def main(argv: list[str]) -> int:
    """python -m recorded.dataset build <delivery_dir> <out_dir> [--split train] [--jobs N] [--exclude FILE]
    [--human_labels FILE] [--operator_labels FILE] [--library DIR]"""
    p = argparse.ArgumentParser(prog="python -m recorded.dataset", description=main.__doc__)
    sub = p.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build", help="build a dataset folder from one restored delivery")
    b.add_argument("delivery")
    b.add_argument("out")
    b.add_argument("--split", default="train")
    b.add_argument("--jobs", type=int, default=4)
    b.add_argument("--exclude", default="", help="a JSON file mapping a recording id to the reason it is left out")
    b.add_argument("--human_labels", default="",
                   help="a CSV file (recording_id, verdict, basis) of the human study's labels for judgment calls")
    b.add_argument("--operator_labels", default="",
                   help="a CSV file (recording_id, verdict, basis) of the operator's rulings, which replace the delivery's labels")
    b.add_argument("--library", default=str(Path(__file__).resolve().parents[1] / "library"))
    a = p.parse_args(argv)
    exclude = json.loads(Path(a.exclude).read_text(encoding="utf-8")) if a.exclude else {}
    try:
        meta = build(a.delivery, a.out, a.library, a.split, a.jobs, exclude, a.human_labels or None,
                     a.operator_labels or None)
    except (DatasetError, projection.ProjectionError) as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    print(json.dumps({k: meta[k] for k in ("data_version", "split", "counts")} | {"sources": sorted(meta["sources"])}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
