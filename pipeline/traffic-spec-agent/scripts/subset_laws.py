"""Write a subset run's corpus into `results/<run>/laws/`:

    python -m scripts.subset_laws <run id> <source run> <corpus laws.jsonl> [<law id> ...] [--concepts <concept id> ...]
        [--drop <law id> ...]

The source run's corpus is the one its active stage was built on: the corpus file it names as it
stands when it still digests as the stage recorded, else that file (and the definitions beside it)
as the stage's code baseline commit holds it (`copy_entry.built_corpus`), so a source whose corpus
was revised since (laws removed, words edited by a scope edit) can still be copied from; a commit
this repository lacks stops the script, saying to fetch it.

- `laws.jsonl`: every row of the source run's corpus but the dropped laws', in its order, the row of
  each listed law taken from the named corpus file instead; a listed law the source's corpus lacks
  follows, in the named corpus's order (a new law enters only as a listed law);
- `definitions.jsonl`: the named corpus's, copied beside it;
- `replan.json`: the sorted listed ids, the laws the run plans again; with `--concepts` or `--drop`, an
  object `{"laws": [...], "concepts": [...]}` that also names the source's accepted concepts the run
  plans again (a concept an audit found defective: they are not copied, and the launch refuses a
  subset that copies a node or a concept reaching one of them) and, with `--drop`, `"dropped": [...]`,
  the source laws the run leaves out (laws the named corpus no longer holds: none of their ledger
  entries, plans, nodes or fences is copied, nor a concept only they use, and the launch refuses a
  subset that copies a node composing one of their nodes).
The run is then launched in its generation stage with `--copy_from <source run>`, which copies every
law not listed from the source at its first launch. A subset that lists no law copies every law: the
run reviews and label-checks its source's plan again on today's code and data, with none of the
source's review or label results.

Rows are copied byte for byte. A listed id the named corpus lacks stops the script, and so does a
source run that has no stage record, or whose corpus as its active stage was built on cannot be read
(its rows could not be told); so does a law of the source that the named corpus words otherwise and
the subset does not list (its new words would never be planned), or that the named corpus no longer
holds and the subset does not drop; so does a dropped id that is no law of the source's, or that the
named corpus still holds (a listed law it must hold). The files may be written again while the run has not started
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


def subset_from(run_id: str, source: str, corpus: Path, law_ids: list[str], concept_ids: list[str] = (),
                dropped: list[str] = ()) -> Path:
    """A subset run's three files (see the module's header); returns its `laws.jsonl`."""
    from harness.store import copy_entry, stages
    corpus = Path(corpus)
    try:
        stage = stages.active_stage(paths.run_dir(source))
    except (ValueError, OSError, KeyError) as e:
        raise SystemExit(f"run `{source}` cannot be read: {e}")
    if stage is None:
        raise SystemExit(f"run `{source}` has no stage record: a subset run copies from a staged run or another subset run")
    try:
        scorpus, sfiles = copy_entry.built_corpus(source, stage)
    except (ValueError, OSError, KeyError) as e:
        raise SystemExit(str(e))
    named = copy_entry.corpus_rows(corpus)
    missing = sorted(set(law_ids) - set(named))
    if missing:
        raise SystemExit(f"{corpus}: no law {missing}")
    srows = copy_entry.rows_of(sfiles[scorpus].decode("utf-8"))
    listed, drop = set(law_ids), set(dropped)
    for why, ids in ((f"no law of run `{source}`'s corpus", drop - set(srows)), (f"still in {corpus}", drop & set(named))):
        if ids:
            raise SystemExit(f"the dropped laws {sorted(ids)} are {why}: a dropped law is a law of the source's corpus the named "
                             "corpus no longer holds")
    changed = sorted(l for l, line in srows.items() if l not in listed and l in named and named[l] != line)
    if changed:
        raise SystemExit(f"the words of {changed} in {corpus} differ from run `{source}`'s: list them, so they are planned again")
    gone = sorted(l for l in srows if l not in named and l not in drop)
    if gone:
        raise SystemExit(f"{corpus} no longer holds run `{source}`'s laws {gone}: a subset run keeps its source's whole corpus but for "
                         "the laws it drops, so drop them (--drop), name a corpus that holds them, or start a fresh run")
    rows = ([named[l] if l in listed else line for l, line in srows.items() if l not in drop]
            + [line for l, line in named.items() if l in listed and l not in srows])
    rd = paths.run_dir(run_id)
    out = rd / "laws"
    files = {out / "laws.jsonl": "".join(l + "\n" for l in rows),
             out / "definitions.jsonl": corpus.with_name("definitions.jsonl").read_text(encoding="utf-8"),
             out / copy_entry.REPLAN_FILE: json.dumps({"laws": sorted(listed), "concepts": sorted(set(concept_ids)),
                                                       **({"dropped": sorted(drop)} if drop else {})} if concept_ids or drop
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
    args, flags, at = [], {"--concepts": [], "--drop": []}, None
    for a in sys.argv[1:]:
        if a in flags:
            if at is not None and not flags[at] or flags[a]:
                raise SystemExit(__doc__)
            at = a
        else:
            (flags[at] if at else args).append(a)
    if len(args) < 3 or (at is not None and not flags[at]):
        raise SystemExit(__doc__)
    print(subset_from(args[0], args[1], Path(args[2]), args[3:], flags["--concepts"], flags["--drop"]))
