"""The NuRec reader: one NuRec delivery's training split written as a delivery the dataset builder reads.

    python3 -I make_delivery.py <nurec delivery> <out> [--package DIR] [--library DIR] [--no-focus] [--labels FILE]
    cd pipeline/traffic-spec-agent && python -m recorded.dataset build <out> <dataset> [--exclude FILE]

A NuRec delivery (extracted) holds `<case>/<branch>/trace.json` and `manifest.json` for each sample,
`sample_index.csv` (`sample_id`, `clip_id`, `branch_path`, `target_law`, `action_start_ms`,
`action_end_ms`), `split.csv` (`sample_id`, `clip`, `split`) and `ground_truth.jsonl` (`sample_id`,
`label` good or bad, `target_law`). Only the samples `split.csv` puts in `train` are read and written; a
test sample's files are never opened, and the record states how many were left out.

Each training sample becomes one recording of the builder's layout (`recorded.dataset`), in the
`demo-train` set:
- its recording id is the sha256 of its sample id, its case id the sample id, its cell id its clip;
- its trace and manifest are taken in by the verifier's `nurec` intake profile (`traffic_verifier.intake`,
  the code the verifier runs on NuRec: every atom the source declares absent stays absent, and the
  assumption, intention and fact aliases are added), the manifest's source gaining `+nurec-intake-v1`;
  an atom the pipeline's ontology (its full split) no longer has is dropped from the manifest when the
  source declares it absent, and refused when the source declares it observed;
- its trace is then focused on the subject as the verifier focuses it by default (`traffic_verifier.focus`):
  of its intersections and carriers only those that concern the subject are kept, where every scene's
  occupancy is observed, so that a rule ranging over every intersection or pair of carriers stays within
  the label check's deadline and is judged on the trace the verifier judges; `--no-focus` keeps it whole;
- its metadata states the window contract (`label_contract` `window-v1`) and the window its label judges,
  `label_window_ms` = [action_start_ms, action_end_ms] of the index, in trace milliseconds;
- its label is the ground truth's: bad is `violation` (the target law was violated in the window), good is
  `not violated` (it was not: compliant or not applicable alike); where the operator's label corrections
  (`--labels`) name the sample, their label instead, the metadata keeping the ground truth's label and the
  correction's reason (`label_correction`).
The corrections file is {sample id: {"label": good or bad, "reason": text}}. It is refused when it names a
sample that is not in the training split, a label other than good or bad, a label equal to the ground
truth's, or a reason that is empty.
The delivery's shared manifest is the taken-in manifest most samples share. `NUREC_DELIVERY.json`
records the source delivery, the digest of each file read, the split counts, whether the traces were
focused, and each sample's intake and focus record. The output is written once, into a new folder.
"""
from __future__ import annotations

import argparse
import collections
import csv
import hashlib
import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PACKAGE = HERE.parent / "verifier" / "demo53"
LIBRARY = HERE.parents[1] / "traffic-spec-agent" / "library"
SET, SPLIT = "demo-train", "training"
CSV_FIELDS = ["recording_id", "case_id", "cell_id", "law_id", "video", "trace", "metadata"]
LABELS = {"bad": "violation", "good": "not violated"}


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def scenes(path: Path):
    """The trace's scenes, read whole (a NuRec trace is a few MB)."""
    doc = json.loads(path.read_text(encoding="utf-8"))
    if set(doc) != {"scenes"}:
        raise ValueError(f"{path}: expected a scenes-only trace document")
    return doc["scenes"]


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("delivery")
    p.add_argument("out")
    p.add_argument("--package", default=str(PACKAGE), help="a verifier package: its intake code and ontology data")
    p.add_argument("--library", default=str(LIBRARY), help="the pipeline library whose full split names the atoms kept")
    p.add_argument("--no-focus", action="store_true", help="keep each trace whole instead of focusing it on the subject")
    p.add_argument("--labels", help="the operator's label corrections: {sample id: {label, reason}}")
    a = p.parse_args(argv)
    src, out, pkg = Path(a.delivery).resolve(), Path(a.out), Path(a.package).resolve()
    if out.exists():
        raise SystemExit(f"{out} exists: the output is written once, into a new folder")
    sys.path.insert(0, str(pkg))
    from traffic_verifier.intake import Intake  # noqa: E402
    from traffic_verifier import focus as focusing  # noqa: E402
    sys.path.insert(0, str(Path(a.library).resolve().parent))
    from recorded.projection import split_ids  # noqa: E402
    known = set(split_ids(Path(a.library).resolve(), "full"))
    dropped = collections.Counter()

    read = {}
    def text(rel: str) -> str:
        b = (src / rel).read_bytes()
        read[rel] = sha(b)
        return b.decode("utf-8")

    split = {r["sample_id"]: r["split"] for r in csv.DictReader(text("split.csv").splitlines())}
    index = {r["sample_id"]: r for r in csv.DictReader(text("sample_index.csv").splitlines())}
    truth = {d["sample_id"]: d for d in map(json.loads, filter(str.strip, text("ground_truth.jsonl").splitlines()))}
    if set(split) != set(index) or set(index) != set(truth):
        raise SystemExit("split.csv, sample_index.csv and ground_truth.jsonl do not list the same samples")
    bad = sorted({v for v in split.values()} - {"train", "test"})
    if bad:
        raise SystemExit(f"split.csv names splits {bad}; only train and test are known")
    train = sorted(s for s, v in split.items() if v == "train")
    corrections = {}
    if a.labels:
        lpath = Path(a.labels).resolve()
        corrections = json.loads(lpath.read_text(encoding="utf-8"))
        if not isinstance(corrections, dict):
            raise SystemExit(f"{lpath}: expected {{sample id: {{label, reason}}}}")
        for sid, c in corrections.items():
            if sid not in train:
                raise SystemExit(f"{lpath}: {sid} is not a sample of the training split")
            if not isinstance(c, dict) or set(c) != {"label", "reason"}:
                raise SystemExit(f"{lpath}: {sid}: a correction has exactly a label and a reason")
            if c["label"] not in LABELS:
                raise SystemExit(f"{lpath}: {sid}: label {c['label']!r} is neither good nor bad")
            if c["label"] == truth[sid]["label"]:
                raise SystemExit(f"{lpath}: {sid}: the ground truth's label is already {c['label']}")
            if not str(c["reason"]).strip():
                raise SystemExit(f"{lpath}: {sid}: the correction gives no reason")
        read[str(lpath)] = sha(lpath.read_bytes())
    ids = json.loads((pkg / "data" / "atom_ids.json").read_text())
    kinds = pkg / "data" / "kinds.json"

    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    rows, members, intake, man_count = [], [], {}, collections.Counter()
    try:
        for sid in train:
            ix, gt = index[sid], truth[sid]
            if gt["target_law"] != ix["target_law"]:
                raise SystemExit(f"{sid}: target law {gt['target_law']} in ground_truth.jsonl, {ix['target_law']} in the index")
            if gt["label"] not in LABELS:
                raise SystemExit(f"{sid}: label {gt['label']!r} is neither good nor bad")
            branch = Path(ix["branch_path"])
            if branch.is_absolute() or ".." in branch.parts:
                raise SystemExit(f"{sid}: branch path {branch} leaves the delivery")
            rid = sha(sid.encode("utf-8"))
            rel = Path("work") / SET / f"{branch.parts[0]}--{branch.name}--{rid[:12]}"
            d = tmp / rel
            d.mkdir(parents=True)
            mbytes = (src / branch / "manifest.json").read_bytes()
            tbytes = (src / branch / "trace.json").read_bytes()
            read[str(branch / "manifest.json")], read[str(branch / "trace.json")] = sha(mbytes), sha(tbytes)
            taken = Intake("nurec", json.loads(mbytes), ids, kinds)
            ss = scenes(src / branch / "trace.json")
            for s in ss:
                taken.scene(s)
            whole = d / "trace.intake.json"
            whole.write_bytes(json.dumps({"scenes": ss}, separators=(",", ":"), allow_nan=False).encode("utf-8"))
            focused = None
            if not a.no_focus:
                path, focused = focusing.apply(whole, d / "trace.json")
                focused = {k: v for k, v in focused.items() if k != "drop"}
            if a.no_focus or not focused["applied"]:
                whole.rename(d / "trace.json")
            else:
                whole.unlink()
            trace = (d / "trace.json").read_bytes()
            atoms = taken.manifest.get("atoms") or {}
            for atom in sorted(set(atoms) - known):
                if atoms[atom] != "absent":
                    raise SystemExit(f"{sid}: the manifest declares {atom} {atoms[atom]}, an atom the pipeline's ontology does not have")
                del atoms[atom]
                dropped[atom] += 1
            man = (json.dumps(taken.manifest, indent=1) + "\n").encode("utf-8")
            (d / "manifest.json").write_bytes(man)
            man_count[man] += 1
            fix = corrections.get(sid)
            label = fix["label"] if fix else gt["label"]
            meta = {"recording_id": rid, "case_id": sid, "law_id": ix["target_law"], "expected_label": LABELS[label],
                    "label_contract": "window-v1",
                    "label_window_ms": [float(ix["action_start_ms"]), float(ix["action_end_ms"])],
                    "trace_sha256": sha(trace), "manifest_sha256": sha(man), "status": "accepted",
                    "source_delivery": {"branch": str(branch), "clip": ix["clip_id"], "made_as": gt.get("made_as"),
                                        "review_note": gt.get("review_note")}}
            if fix:
                meta["label_correction"] = {"ground_truth": gt["label"], "label": label, "reason": fix["reason"]}
            (d / "metadata.json").write_text(json.dumps(meta, indent=1) + "\n", encoding="utf-8")
            rows.append({"recording_id": rid, "case_id": sid, "cell_id": ix["clip_id"], "law_id": ix["target_law"],
                         "video": str(rel / "video.webm"), "trace": str(rel / "trace.json"), "metadata": str(rel / "metadata.json")})
            members.append({"recording_id": rid, "case_id": sid, "law_id": ix["target_law"], "set": SET, "split": SPLIT,
                            "status": "accepted"})
            intake[rid] = {"sample_id": sid, **taken.record(), "focus": focused}
        shared = man_count.most_common(1)[0][0] if man_count else b"{}\n"
        with (tmp / "recordings.csv").open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, CSV_FIELDS)
            w.writeheader()
            w.writerows(rows)
        (tmp / "inputs/shared").mkdir(parents=True)
        (tmp / "inputs/shared/manifest.json").write_bytes(shared)
        s = tmp / "sets" / SET
        s.mkdir(parents=True)
        (s / "manifest.json").write_bytes(shared)
        (s / "scope.json").write_text(json.dumps({"set_id": SET, "split": SPLIT, "source_version": src.name}, indent=1) + "\n")
        (s / "selection.json").write_text(json.dumps({"set_id": SET, "members": members}, indent=1) + "\n")
        record = {"reader": "nurec-v1", "source_delivery": str(src), "package": str(pkg), "focus": not a.no_focus,
                  "split": {"train": len(train), "test_left_out": sum(v == "test" for v in split.values())},
                  "labels": dict(collections.Counter(corrections.get(s, truth[s])["label"] for s in train)),
                  "label_corrections": corrections,
                  "dropped_absent_atoms": dict(dropped),
                  "files_read": dict(sorted(read.items())), "intake": intake}
        (tmp / "NUREC_DELIVERY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    print(json.dumps({"out": str(out), "split": record["split"], "labels": record["labels"],
                      "sources": len(man_count)}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
