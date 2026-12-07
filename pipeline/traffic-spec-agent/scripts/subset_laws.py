"""Write a subset run's corpus into `results/<run>/laws/`:

    python -m scripts.subset_laws <run id> <source run> <corpus laws.jsonl> [<law id> ...] [--concepts <concept id> ...]

- `laws.jsonl`: every row of the source run's corpus, in its order, the row of each listed law taken
  from the named corpus file instead; a listed law the source's corpus lacks follows, in the named
  corpus's order (a new law enters only as a listed law);
- `definitions.jsonl`: the named corpus's, copied beside it;
- `replan.json`: the sorted listed ids, the laws the run plans again; with `--concepts`, an object
  `{"laws": [...], "concepts": [...]}` that also names the source's accepted concepts the run plans
  again (a concept an audit found defective): they are not copied, and the launch refuses a subset
  that copies a node or a concept reaching one of them.
The run is then launched in its generation stage with `--copy_from <source run>`, which copies every
law not listed from the source at its first launch. A subset that lists no law copies every law: the
run reviews and label-checks its source's plan again on today's code and data, with none of the
source's review or label results.

Rows are copied byte for byte. A listed id the named corpus lacks stops the script, and so does a
source run that has no stage record, or whose corpus file is no longer the one its active stage was
built on (its rows could not be told); so does a law of the source that the named corpus words
otherwise and the subset does not list (its new words would never be planned), or that the named
corpus no longer holds. The files may be written again while the run has not started
(its directory holds nothing but them); once it has, they are never changed.

`subset(run, corpus, laws)` writes the earlier form, the listed rows alone with the definitions, read by
a test run's or a run's `--base_run` continuation made before stages.
"""
from __future__ import annotations
import json, sys
from pathlib import Path

from harness.store import paths


def subset(run_id: str, corpus: Path, law_ids: list[str]) -> Path:
    """The listed rows alone, as the corpus file has them, with its definitions; written once."""
    rows = [l for l in corpus.read_text(encoding="utf-8").splitlines() if l.strip()]
    keep = [l for l in rows if json.loads(l)["id"] in set(law_ids)]
    missing = sorted(set(law_ids) - {json.loads(l)["id"] for l in keep})
    if missing:
        raise SystemExit(f"{corpus}: no law {missing}")
    out = paths.run_dir(run_id) / "laws"
    files = {out / "laws.jsonl": "".join(l + "\n" for l in keep),
             out / "definitions.jsonl": corpus.with_name("definitions.jsonl").read_text(encoding="utf-8")}
    for f, text in files.items():
        if f.exists() and f.read_text(encoding="utf-8") != text:
            raise SystemExit(f"{f} exists with other contents; a run's subset is written once")
    out.mkdir(parents=True, exist_ok=True)
    for f, text in files.items():
        f.write_text(text, encoding="utf-8")
    return out / "laws.jsonl"


def subset_from(run_id: str, source: str, corpus: Path, law_ids: list[str], concept_ids: list[str] = ()) -> Path:
    """A subset run's three files (see the module's header); returns its `laws.jsonl`."""
    from harness.store import copy_entry, stages
    corpus = Path(corpus)
    try:
        stage = stages.active_stage(paths.run_dir(source))
        scorpus = copy_entry.source_corpus(source)
    except (ValueError, OSError, KeyError) as e:
        raise SystemExit(f"run `{source}` cannot be read: {e}")
    if stage is None:
        raise SystemExit(f"run `{source}` has no stage record: a subset run copies from a staged run or another subset run")
    if copy_entry.corpus_digest(scorpus) != (stage.get("semantic") or {}).get("corpus"):
        raise SystemExit(f"{scorpus} is not the corpus run `{source}`'s active stage `{stage.get('stage_id')}` was built on: its rows "
                         "cannot be told")
    named = copy_entry.corpus_rows(corpus)
    missing = sorted(set(law_ids) - set(named))
    if missing:
        raise SystemExit(f"{corpus}: no law {missing}")
    srows = copy_entry.corpus_rows(scorpus)
    listed = set(law_ids)
    changed = sorted(l for l, line in srows.items() if l not in listed and l in named and named[l] != line)
    if changed:
        raise SystemExit(f"the words of {changed} in {corpus} differ from run `{source}`'s: list them, so they are planned again")
    gone = sorted(l for l in srows if l not in named)
    if gone:
        raise SystemExit(f"{corpus} no longer holds run `{source}`'s laws {gone}: a subset run keeps its source's whole corpus, so "
                         "name a corpus that holds them, or start a fresh run")
    rows = [named[l] if l in listed else line for l, line in srows.items()] + [line for l, line in named.items() if l in listed and l not in srows]
    rd = paths.run_dir(run_id)
    out = rd / "laws"
    files = {out / "laws.jsonl": "".join(l + "\n" for l in rows),
             out / "definitions.jsonl": corpus.with_name("definitions.jsonl").read_text(encoding="utf-8"),
             out / copy_entry.REPLAN_FILE: json.dumps({"laws": sorted(listed), "concepts": sorted(set(concept_ids))} if concept_ids
                                                      else sorted(listed), indent=1) + "\n"}
    if not paths.run_is_new(rd):
        for f, text in files.items():
            if not f.exists() or f.read_text(encoding="utf-8") != text:
                raise SystemExit(f"run `{run_id}` has started: its subset files are never changed ({f.name} would)")
    out.mkdir(parents=True, exist_ok=True)
    for f, text in files.items():
        f.write_text(text, encoding="utf-8")
    return out / "laws.jsonl"


if __name__ == "__main__":
    args = sys.argv[1:]
    concepts = args[args.index("--concepts") + 1:] if "--concepts" in args else []
    args = args[:args.index("--concepts")] if "--concepts" in args else args
    if len(args) < 3 or ("--concepts" in sys.argv and not concepts):
        raise SystemExit(__doc__)
    print(subset_from(args[0], args[1], Path(args[2]), args[3:], concepts))
