"""A subset run's entry: what a run launched with `copy_from` takes from its source run, once.

A subset run re-plans only the laws its subset lists (`results/<run>/laws/replan.json`, written with
the run's whole corpus by `scripts/subset_laws`) and leaves out the source laws it drops (laws the
corpus no longer holds, listed there as `dropped`). Every other law of its corpus is copied from the
source run at the run's first launch, before its first snapshot:
- the law's ledger entry: its plan's nodes, gaps, waits and reasons, an accepted law as `planned`, a
  blocked or failed law in its state, every counter at zero, and `inherited` naming the source and the
  law's state there. A law held only for the operator's decision by a review or labels stage
  (`result_holds`) is a review or label result: it enters `planned`, without its decision tokens and
  reasons, `inherited` naming that stage (`hold_stage`);
- the source's effective accepted nodes of those laws and every effective accepted concept the subset
  does not list (a concept an audit found defective is listed, so that it is planned again) and that
  is not used only by dropped laws (`used_only_by`), each
  marked `copied_from` (a field that is not part of what the record means), with their rule and
  witness files as the source's freeze recorded them: a file the library lacks is written from the
  source's frozen snapshot, a present one must already be that version;
- the fences and fence history on the copied records, the rulings rows on them (their ids and
  supersessions kept), the aggregate admissions whose inputs are unchanged now, the mapping rows and
  admission entries of the copied records, and the declared ids and parameters the copied records read
  that the run's readings lack (entered `proposed`, a reviewed value of the operator's reading
  standing);
- the review evidence of each copied law whose last review row in the source is a judgment a review
  carries (`review_evidence`): that row and the row it carries, the operations they rest on, renamed
  `copied:<source>:<id>`, with their calls' files under the run's `copied_review/` at their paths in the
  source, and the law's pointers to its last row (and certificate). Each row, operation and pointer is
  marked `copied_from`, and every path and operation id a row names is rewritten to the copy's. A copied
  row is no credential: the run's review stage carries its judgment where the law's review input is
  unchanged, as it carries its own, and reviews the law afresh where it changed
  (`behaviour_review.own_status`, `review_law`). A law whose evidence is not whole in the source brings
  none (`review_not_copied` in the record) and is reviewed afresh.
Nothing else of the source's review is copied (its counters, holds, failures and operator requests),
nothing of its label results and label states, no acceptance (an accepted law enters `planned`),
nothing of its run bookkeeping, nothing of the review of a listed law, and nothing of a dropped law: its
ledger entry, plan, nodes and fences, and the rulings on them.

The source's laws are its rows in the corpus its active stage was built on (`built_corpus`): the
corpus file as it stands when it still digests as the stage recorded, else as the stage's code
baseline commit holds it, so a source whose corpus was revised since (laws removed, words edited) is
still copied from.

Before anything is written the source is held to the entry refusals (`refusals`). The source's
identity, the model it names for each role as its records name it (`session.source_identities`, from
which the run's model aliases are derived), the digests of its files and of everything copied are
recorded once in `results/<run>/copy.json`; its digest (`file_digest`) is the run's semantic input `copy`. After entry
the run reads nothing of the source, and nothing ever writes the source's directory.
"""
from __future__ import annotations
import hashlib
import json
import shutil
import subprocess
from pathlib import Path

from . import jsonl, paths

COPY_FILE = "copy.json"
REPLAN_FILE = "replan.json"
#: The run files entry writes before the run's first snapshot that a launch otherwise reads as progress
#: past the run's initialisation.
ENTRY_FILES = ("rulings.jsonl",)
#: The keys of `copy.json` outside its digest: the digest itself, when it was written, and what entry did
#: with the items whose fate depends on the run's state at the time (the aggregates taken, the reading
#: entries made).
UNDIGESTED = ("digest", "written_at", "entry")
#: The ledger states a copied law keeps, and the state it takes in the run.
COPIED_STATES = {"accepted": "planned", "planned": "planned", "blocked": "blocked", "failed": "failed"}
#: The stage kinds whose holds are review or label results, never copied (`result_holds`).
RESULT_STAGE_KINDS = ("review", "labels")


# ---------------------------------------------------------------------------------------------
# Small readers
# ---------------------------------------------------------------------------------------------
def _decision_only(e: dict) -> bool:
    """Whether a ledger entry is blocked on operator decisions only (`decision:<law>` tokens, its own or
    one inherited from a law it waits on), no gap among them."""
    gaps = list(e.get("gaps") or [])
    return e.get("state") == "blocked" and bool(gaps) and all(str(g).startswith("decision:") for g in gaps)


def repairs_under_way(snap: dict, run_dir: Path) -> list[str]:
    """Why the label repairs active in a run's snapshot `snap` (its run directory `run_dir`) keep it from
    a checkpoint: a candidate transaction of the run under way (`candidate.open_areas`: opened and not
    ended, or committing), while any repair is active (a repair's open candidate may not be named in its
    record yet). An active repair whose candidates are all ended (closed, rolled back, committed or
    abandoned) is no refusal: the copy takes no label state, repair or acceptance of the source, so its
    repair is the source's own, taken up only where the source resumes. A candidate committed and not
    yet published is the candidate journal's refusal (`handoff.checkpoint_problems`)."""
    from ..phases import candidate
    busy = sorted(law for law, st in (snap.get("label_states") or {}).items() if isinstance(st, dict) and st.get("active"))
    if not busy:
        return []
    try:
        areas = candidate.open_areas(run_dir)
    except jsonl.DataIntegrityError as e:
        return [f"label repair(s) active ({', '.join(busy[:8])}) and a candidate status cannot be read ({e})"]
    return [f"label repair(s) active ({', '.join(busy[:8])}) with candidate(s) under way: {', '.join(areas[:8])}"] if areas else []


def result_holds(source: str, ledger: dict[str, dict]) -> dict[str, str]:
    """The laws of `source`'s ledger `ledger` held only for the operator's decision by a review or labels
    stage, each with that stage's id: the stage after the last closed stage whose ledger, as its snapshot
    holds it, has the law not blocked, when that stage is of a kind in `RESULT_STAGE_KINDS`. A law
    blocked at the close of every stage was held in the first. A law whose hold cannot be placed (a
    snapshot or its ledger unreadable) is not among them, and stays held."""
    from . import snapshot, stages
    laws = [law for law, e in ledger.items() if _decision_only(e)]
    if not laws:
        return {}
    try:
        rows = stages.read_stages(paths.run_dir(source))
    except jsonl.DataIntegrityError:
        return {}
    opened = [(r["stage_id"], r.get("stage_kind")) for r in rows if r.get("event") == "open"]
    closed = {r.get("stage_id") for r in rows if r.get("event") == "close"}
    blocked_at: list[set[str] | None] = []
    for sid, _kind in opened:
        if sid not in closed:
            break
        data = snapshot.stored(source, sid, "ledger.jsonl")
        try:
            blocked_at.append({e.get("law") for e in (json.loads(l) for l in data.decode("utf-8").splitlines() if l.strip())
                               if e.get("state") == "blocked"} if data is not None else None)
        except (UnicodeDecodeError, ValueError, AttributeError):
            blocked_at.append(None)
    out = {}
    for law in laws:
        free = -1
        for i, blocked in enumerate(blocked_at):
            if blocked is None:
                free = None
                break
            if law not in blocked:
                free = i
        if free is None or free + 1 >= len(opened):
            continue
        sid, kind = opened[free + 1]
        if free >= 0 and kind in RESULT_STAGE_KINDS:
            out[law] = sid
    return out


def _sha(p: Path) -> str | None:
    return hashlib.sha256(p.read_bytes()).hexdigest() if p.is_file() else None


def _obj_sha(x) -> str:
    return hashlib.sha256(json.dumps(x, sort_keys=True, ensure_ascii=False, default=str).encode()).hexdigest()


def replan_file(laws: Path) -> Path:
    """Where a subset corpus `laws` keeps the ids of the laws its run re-plans."""
    return Path(laws).with_name(REPLAN_FILE)


def _replan(laws: Path) -> tuple[list[str], list[str], list[str]] | None:
    """The sorted law ids, concept ids and dropped law ids `replan.json` beside the corpus `laws` lists: a
    list of law ids, or `{"laws": [...], "concepts": [...]}` with `"dropped": [...]` when the subset
    drops laws; None when there is none or it is neither."""
    try:
        d = json.loads(replan_file(laws).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    if isinstance(d, dict) and set(d) in ({"laws", "concepts"}, {"laws", "concepts", "dropped"}):
        ls, cs, ds = d["laws"], d["concepts"], d.get("dropped", [])
    else:
        ls, cs, ds = d, [], []
    ok = all(isinstance(x, list) and all(isinstance(i, str) for i in x) for x in (ls, cs, ds))
    return (sorted(ls), sorted(cs), sorted(ds)) if ok else None


def listed_of(laws: Path) -> list[str] | None:
    """The sorted law ids `replan.json` beside the corpus `laws` lists, or None when it is missing or
    malformed."""
    r = _replan(laws)
    return r[0] if r else None


def listed_concepts_of(laws: Path) -> list[str]:
    """The sorted concept ids `replan.json` beside the corpus `laws` lists to plan again; none where it
    lists laws only."""
    r = _replan(laws)
    return r[1] if r else []


def dropped_of(laws: Path) -> list[str]:
    """The sorted ids of the source laws `replan.json` beside the corpus `laws` drops; none where it
    drops none."""
    r = _replan(laws)
    return r[2] if r else []


def corpus_files(laws: Path) -> list[Path]:
    """The files a corpus' digest covers, in path order: its laws file, and the `definitions.jsonl` and
    `replan.json` beside it."""
    laws = Path(laws)
    return sorted([laws, laws.with_name("definitions.jsonl"), laws.with_name(REPLAN_FILE)])


def _files_digest(files: dict[Path, bytes]) -> str:
    h = hashlib.sha256()
    for p in sorted(files):
        h.update(str(p.relative_to(paths.REPO) if p.is_relative_to(paths.REPO) else p).encode()); h.update(files[p])
    return h.hexdigest()[:24]


def corpus_digest(laws: Path) -> str:
    """The digest of a corpus as a run's semantic input `corpus` computes it: each present file of
    `corpus_files`, its path relative to the repository and its bytes, in path order; 24 hex digits."""
    return _files_digest({p: p.read_bytes() for p in corpus_files(laws) if p.is_file()})


def rows_of(text: str) -> dict[str, str]:
    """Each law of a corpus file's text by id, as its line stands (no trailing newline), in file order."""
    out = {}
    for line in text.splitlines():
        if line.strip():
            out[json.loads(line)["id"]] = line
    return out


def corpus_rows(laws: Path) -> dict[str, str]:
    """Each law of a corpus file by id (`rows_of`)."""
    return rows_of(Path(laws).read_text(encoding="utf-8"))


def source_options(source: str) -> dict:
    """The source run's saved options, read raw; the roots it ran at are registered, so its saved paths
    read in this repository."""
    d = jsonl.read_json(paths.run_dir(source) / "options.json", None)
    if not isinstance(d, dict):
        raise ValueError(f"run `{source}` has no readable options.json under {paths.RESULTS}")
    paths.register_roots(d.get("repo_roots"))
    return d


def source_corpus(source: str) -> Path:
    """The corpus file the source run was built on, in this repository."""
    return paths.local(source_options(source)["laws"])


def stage_commit(source: str, stage: dict) -> str | None:
    """The commit of the code baseline of `source`'s stage `stage`: the one the stage records; for a stage
    that records none (a run started without `--source_commit`), the one the run's handoff manifest
    records for that stage on the same code, as its first export was given it; else None."""
    base = stage.get("code_baseline") or {}
    if base.get("source_commit"):
        return base["source_commit"]
    try:
        m = jsonl.read_json(paths.run_dir(source) / "handoff" / "manifest.json", None)
    except jsonl.DataIntegrityError:
        return None
    mb = (m or {}).get("baseline") if isinstance(m, dict) else None
    if isinstance(mb, dict) and m.get("stage_id") == stage.get("stage_id") and \
            (mb.get("code") or {}).get("digest") == (base.get("code") or {}).get("digest"):
        return mb.get("source_commit") or None
    return None


def _git_show(commit: str, p: Path) -> bytes | None:
    r = subprocess.run(["git", "-C", str(paths.REPO), "show", f"{commit}:./{p.relative_to(paths.REPO).as_posix()}"],
                       capture_output=True)
    return r.stdout if r.returncode == 0 else None


def built_corpus(source: str, stage: dict) -> tuple[Path, dict[Path, bytes]]:
    """The corpus `source`'s active stage `stage` was built on: (its laws file's path in this checkout,
    the bytes of each file of `corpus_files` it held). They are the files as they stand when they digest
    as the stage recorded (its semantic `corpus`), else as the stage's code baseline commit
    (`stage_commit`) holds them, at their paths relative to the repository. Raises ValueError when the
    stage records no corpus digest, when the commit is unknown or not in this repository, or when its
    files do not digest as recorded either: the source's rows cannot be told."""
    laws = source_corpus(source)
    want = (stage.get("semantic") or {}).get("corpus")
    sid = stage.get("stage_id")
    if not want:
        raise ValueError(f"run `{source}`'s active stage `{sid}` records no corpus digest: its rows cannot be told")
    files = {p: p.read_bytes() for p in corpus_files(laws) if p.is_file()}
    if _files_digest(files) == want:
        return laws, files
    commit = stage_commit(source, stage)
    head = f"{laws} is no longer the corpus run `{source}`'s active stage `{sid}` was built on"
    if not commit:
        raise ValueError(f"{head}, and the stage records no code baseline commit to read that corpus from: its rows cannot be told")
    if subprocess.run(["git", "-C", str(paths.REPO), "cat-file", "-e", f"{commit}^{{commit}}"], capture_output=True).returncode != 0:
        raise ValueError(f"{head}, and its code baseline commit {commit} is not in this repository: fetch it "
                         f"(git fetch <remote> {commit}) so its corpus can be read")
    if not all(p.is_relative_to(paths.REPO) for p in corpus_files(laws)):
        raise ValueError(f"{head}, and it lies outside this repository, so the commit {commit[:12]} cannot hold it")
    then = {p: b for p in corpus_files(laws) if (b := _git_show(commit, p)) is not None}
    if laws not in then or _files_digest(then) != want:
        raise ValueError(f"{head}, and the commit {commit[:12]} its stage records holds no corpus at {laws.name} that digests as the "
                         f"stage recorded ({want}): its rows cannot be told")
    return laws, then


def record_file(run_dir: Path) -> Path:
    return Path(run_dir) / COPY_FILE


def read_record(run_dir: Path) -> dict | None:
    """A run's entry record, or None for a run that copied nothing."""
    return jsonl.read_json(record_file(run_dir), None)


def digest_of(record: dict) -> str:
    """The digest of an entry record without its undigested keys (`UNDIGESTED`); 24 hex digits."""
    return _obj_sha({k: v for k, v in record.items() if k not in UNDIGESTED})[:24]


def file_digest(run_dir: Path) -> str:
    """The semantic input `copy` of a run: the digest of its entry record as it stands, computed again
    from its content (an edited record does not match the digest its first stage recorded), `absent`
    when it has none and `unreadable` when it cannot be read."""
    try:
        d = json.loads(record_file(run_dir).read_text(encoding="utf-8"))
    except FileNotFoundError:
        return "absent"
    except (OSError, ValueError):
        return "unreadable"
    return digest_of(d) if isinstance(d, dict) else "unreadable"


def subset_command(run_id: str, source: str, corpus: Path | str, laws, concepts=(), dropped=()) -> str:
    """The commands that write a subset run's files and launch its generation stage, re-planning `laws`
    and the concepts `concepts`, and leaving out the source laws `dropped`."""
    sub = paths.run_dir(run_id) / "laws" / "laws.jsonl"
    cs = f" --concepts {' '.join(sorted(concepts))}" if concepts else ""
    ds = f" --drop {' '.join(sorted(dropped))}" if dropped else ""
    return (f"python -m scripts.subset_laws {run_id} {source} {corpus} {' '.join(sorted(laws))}{cs}{ds} && python -m harness loop "
            f"--run_id {run_id} --laws {sub} --label_repair --label_deferred --copy_from {source} ...")


# ---------------------------------------------------------------------------------------------
# What the source offers, and why it may not be copied
# ---------------------------------------------------------------------------------------------
def _library_files(kind: str, ident: str) -> tuple[str, str]:
    from ..model import nodeid
    if kind == "concept":
        return nodeid.concept_path(ident), nodeid.concept_witness_path(ident)
    return nodeid.rule_path(ident), nodeid.witness_path(ident)


def _param_names(rec: dict) -> list[str]:
    return [p if isinstance(p, str) else p.get("name") for p in rec.get("params") or []
            if isinstance(p, str) or (isinstance(p, dict) and isinstance(p.get("name"), str))]


def used_only_by(nodes: dict[str, dict], concepts: dict[str, dict], laws: set[str]) -> set[str]:
    """The concepts of `concepts` that only the laws `laws` use: every user of each (a node of `nodes`
    claiming it, a concept calling it) is a node of one of `laws` or another such concept. A concept no
    record uses is not among them, and none a node of another law reaches, directly or through the
    concepts it calls."""
    from ..model.blueprint import ConceptRecord, Node
    users: dict[str, set[tuple[str, str]]] = {c: set() for c in concepts}
    for k, d in nodes.items():
        for c in Node(d).claimed_concepts():
            if c in users:
                users[c].add(("node", k))
    for c, r in concepts.items():
        for x in ConceptRecord(r).refs():
            if x in users:
                users[x].add(("concept", c))
    out = {c for c, u in users.items() if u}
    while True:
        used = {c for c in out if not all(Node(nodes[i]).law in laws if kind == "node" else i in out for kind, i in users[c])}
        if not used:
            return out
        out -= used


def _reaches(c: str, refs: dict[str, set[str]], targets: set[str]) -> bool:
    """Whether concept `c` is one of `targets` or calls one of them, directly or through the concepts it
    calls (as far as `refs` knows)."""
    seen, todo = set(), [c]
    while todo:
        x = todo.pop()
        if x in targets:
            return True
        if x not in seen:
            seen.add(x); todo += sorted(refs.get(x, ()))
    return False


#: The prefix of a copied operation's id: `copied:<source>:<its id in the source>`.
COPIED_OP = "copied:"


def _strings(x):
    """Every string value inside `x` (dict values and list items, at any depth)."""
    if isinstance(x, str):
        yield x
    elif isinstance(x, dict):
        for v in x.values():
            yield from _strings(v)
    elif isinstance(x, list):
        for v in x:
            yield from _strings(v)


def _renamed(x, ops: dict[str, str], dirs: dict[str, str]):
    """`x` with every string value that is an operation id of `ops` replaced by its new id, and every one
    that is a call directory of `dirs`, or a path under one, moved under its new directory; keys and every
    other value as they are."""
    if isinstance(x, str):
        if x in ops:
            return ops[x]
        for old, new in dirs.items():
            if x == old or x.startswith(old + "/"):
                return new + x[len(old):]
        return x
    if isinstance(x, dict):
        return {k: _renamed(v, ops, dirs) for k, v in x.items()}
    if isinstance(x, list):
        return [_renamed(v, ops, dirs) for v in x]
    return x


def review_evidence(source: str, snap: dict, laws) -> tuple[dict, dict, dict[str, str]]:
    """The review evidence the copied laws `laws` bring from `source` (its committed snapshot `snap`):
    for each law whose last row is a judgment a review carries (a `review` or `carried` row of a disposition
    of `behaviour_review.CARRIED`, with its input key) or a first answer that failed validation (a `review` row
    `s_failed` with its input key, operation and answer: the run's review carries nothing of it, and judges its
    answer again only under another implementation, `behaviour_review.recheck_stored`), that row and the row it
    carries, the operations of
    the law either row names (by id, or by a path under the operation's call directory) with their events,
    and every file of their call directories. Returns (the plan `enter` writes: `rows`, `events`, `files`
    and `states`; what the entry record keeps of each law: its rows' digests, its operations and its files'
    digests; {law: why it brings none}, for a law whose evidence is not whole in the source: a row it names
    missing, an operation of unknown outcome, a kept answer missing or changed). A law whose last row is
    an exemption, a failed review with no answer or a request not sent brings nothing and is not listed: its review
    runs again as it would in the source. The rows and events are
    marked `copied_from`, the operations renamed (`COPIED_OP`) and their files placed under the run's
    `behaviour_review.COPIED_DIR` at their paths in the source, every row's and event's operation ids and
    paths rewritten to match (`_renamed`), and a carried row's `carries` set to its copied origin's digest.
    The laws' states hold only `last` and, when that row certifies, `certificate`, each marked
    `copied_from`: no counter, hold, failure or operator request of the source's review."""
    from ..phases import behaviour_review as br
    sd = paths.run_dir(source)
    plan: dict = {"rows": [], "events": [], "files": {}, "states": {}}
    kept: dict[str, dict] = {}
    skipped: dict[str, str] = {}
    states = snap.get("review_states") or {}
    laws = sorted(l for l in laws if ((states.get(l) or {}).get("last") or {}).get("row"))
    if not laws:
        return plan, kept, skipped
    try:
        rows = br.read_rows(sd / br.EVIDENCE_FILE)
        ops = br.read_ops(sd)
        events = [r for f in br.operations_files(sd) for r in jsonl.read_strict(f)]
    except (OSError, jsonl.DataIntegrityError) as e:
        return plan, kept, {law: f"the source's review evidence cannot be read ({e})" for law in laws}
    for law in laws:
        row = rows.get(states[law]["last"]["row"])
        if row is None:
            skipped[law] = "its last row is not in the source's evidence"
            continue
        failed = row.get("kind") == "review" and row.get("disposition") == "s_failed" and bool(row.get("operation")) \
            and bool(row.get("answer_sha"))
        if not ((row.get("kind") in ("review", "carried") and row.get("disposition") in br.CARRIED) or failed) \
                or not row.get("s_input_key"):
            continue                                  # an exemption, an unsent review: nothing a review carries or judges again
        chain = [row]
        if row["kind"] == "carried":
            origin = rows.get(str(row.get("carries")))
            if origin is None or origin.get("kind") != "review":
                skipped[law] = "the review row its last row carries is not in the source's evidence"
                continue
            chain = [origin, row]
        named = set(_strings(chain))
        mine = sorted(op for op, o in ops.items() if o.get("law") == law and (
            op in named or (o.get("call_dir") and any(s == o["call_dir"] or s.startswith(o["call_dir"] + "/") for s in named))))
        open_ = [op for op in mine if ops[op].get("state") in br.UNRESOLVED]
        if open_:
            skipped[law] = f"its operations {open_} have no known outcome"
            continue
        ren = {op: f"{COPIED_OP}{source}:{op}" for op in mine}
        dirs = {ops[op]["call_dir"]: f"{br.COPIED_DIR}/{ops[op]['call_dir']}" for op in mine if ops[op].get("call_dir")}
        files = {}
        for old, new in sorted(dirs.items()):
            d = sd / old
            for p in sorted(d.rglob("*")) if d.is_dir() else []:
                if p.is_file():
                    rel = p.relative_to(d).as_posix()
                    files[f"{new}/{rel}"] = {"from": f"{old}/{rel}", "sha256": _sha(p)}
        lost = [op for op in mine if ops[op].get("state") == "answered" and ops[op].get("response_path") and ops[op].get("response_sha")
                and (files.get(_renamed(ops[op]["response_path"], ren, dirs)) or {}).get("sha256") != ops[op]["response_sha"]]
        if lost:
            skipped[law] = f"the kept answers of its operations {lost} are missing or changed"
            continue
        copied, carries = [], None
        for r in chain:
            n = {**_renamed(r, ren, dirs), "copied_from": source}
            if n["kind"] == "carried":
                n["carries"] = carries
            copied.append(n)
            carries = br.row_sha(n)
        last = copied[-1]
        ptr = {"row": br.row_sha(last), "check_key": last["check_key"], "disposition": last["disposition"],
               "holes": last.get("holes", []), "where": last["where"], "copied_from": source}
        plan["rows"] += copied
        plan["events"] += [{**_renamed(e, ren, dirs), "copied_from": source} for e in events if e.get("op") in ren]
        plan["files"].update(files)
        plan["states"][law] = {"last": ptr, **({"certificate": dict(ptr)} if last["disposition"] in br.CERTIFIED else {})}
        kept[law] = {"rows": [br.row_sha(n) for n in copied], "operations": sorted(ren.values()),
                     "files": {k: f["sha256"] for k, f in sorted(files.items())}}
    return plan, kept, skipped


def examine(source: str, run_id: str, laws: Path, reading: Path) -> tuple[list[str], dict | None]:
    """Hold the source run to the entry refusals and, when it passes, plan the copy; read-only, nothing
    of the source, the run or the library written. Returns (every cause that refuses the copy, the
    plan or None). The source must:
    - be a stored run of a version this harness reads, not a test run, with a whole acceptance policy,
      no base run and no budget peers;
    - be staged (a stage record) with a whole ledger: every law of its corpus in its ledger;
    - stand at a checkpoint: its last iteration `done`, its projections equal to its snapshot, no
      candidate pending, no coding task without a verdict, a freeze whose recorded state and reading are
      its present ones, no stage transition in progress, no candidate of an active label repair under
      way (`repairs_under_way`; a repair whose candidate is closed is no refusal, since a copy takes no
      label state, repair or acceptance), no concept review deferred and no review call of unknown
      outcome;
    - give every law it lists and the subset does not a complete plan: accepted, blocked, failed, or
      planned with every node of its plan published and none held (a law a review or labels stage held,
      `result_holds`, as a planned one); an open or returned law, or a planned one with a node
      unpublished or held, must be listed;
    - have no kept node composing a node of a listed law or of a dropped law (a concept a kept record
      calls is never one only dropped laws use, so it is copied);
    - have every concept the subset lists among its accepted concepts, and no kept node or kept concept
      reaching a listed concept (directly or through the concepts it calls): their laws, or they, are
      listed too;
    - have its corpus as its active stage was built on readable (`built_corpus`), and hold every law
      the run neither lists nor drops with the same row in the run's corpus, the run's corpus holding
      every law of the source's it does not drop, no dropped law, and no new law that is not listed;
      a dropped law is a law of the source's corpus;
    - record every copied record's two files in its freeze, with its frozen snapshot holding that
      version; a file the library holds must already be that version. A file the library lacks (a fresh
      clone holds none of the source's records) is no checkpoint failure: entry writes it from the
      source's frozen snapshot. The source's other library files (Core, the registries, the operator's
      readings, the records of the laws re-planned here) are not compared with its freeze: they are
      this checkout's code, regenerated, the operator's, or planned again;
    - have no declared id a copied record reads under another meaning than the run's base reading's,
      and no parameter a copied record reads whose value, unit or convention there differs from an
      unreviewed entry of the base reading (a reviewed one stands);
    - be the source of no other run in this tree."""
    from ..model.blueprint import ConceptRecord, Node
    from ..model.reading import Reading, declaration_entry, declared_items, same_meaning
    from . import stages
    from .state import base_view, copied_by, policy_defects, saved_version_refusal, snapshot_defects
    sd = paths.run_dir(source)
    bad: list[str] = []
    if source == run_id:
        return [f"a run does not copy itself (`{source}`)"], None
    if not (sd / "options.json").is_file():
        return [f"no run `{source}` under {paths.RESULTS}"], None
    why = saved_version_refusal(sd)
    if why:
        return [f"`{source}`: {why}"], None
    try:
        sopts = source_options(source)
        stage = stages.active_stage(sd)
    except (ValueError, jsonl.DataIntegrityError) as e:
        return [f"`{source}`: its options or stage record cannot be read ({e})"], None
    if sopts.get("mode") == "test" or (stage or {}).get("stage_kind") == "test":
        bad.append(f"`{source}` is a test run: {stages.TEST_REFUSAL}")
    bad += [f"`{source}`'s acceptance policy is not whole: {x}" for x in policy_defects(sopts)]
    if sopts.get("base_run") or sopts.get("budget_peers"):
        bad.append(f"`{source}` names a base run or budget peers: a subset run copies only from a self-contained run")
    if stage is None:
        bad.append(f"`{source}` has no stage record: only a staged run, or a subset run, is copied from (a run made before stages "
                   "holds in its ledger only the laws it planned)")
    if bad:
        return bad, None
    try:
        snap = jsonl.read_json(sd / "state.json", None)
    except jsonl.DataIntegrityError as e:
        return [f"`{source}`'s snapshot state.json cannot be read ({e})"], None
    if not isinstance(snap, dict) or snapshot_defects(snap, source):
        return [f"`{source}`'s snapshot state.json is not whole (" + "; ".join(snapshot_defects(snap, source)[:6]) + ")"], None
    # at a checkpoint: the handoff's own test without its freeze comparison, which follows on the files this copy needs
    from ..tools import handoff
    bad += [f"`{source}` is not at a checkpoint: {x}" for x in handoff.checkpoint_problems(source, for_transition=True)
            if not x.startswith("freeze: ")]
    man_f = sd / "frozen" / "manifest.json"
    try:
        manifest = json.loads(man_f.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        manifest = None
    if not isinstance(manifest, dict):
        bad.append(f"`{source}` is not at a checkpoint: it has no readable frozen library ({man_f})")
        manifest = {}
    for name in ("state.json", "reading.json"):
        if manifest and manifest.get(f"run/{name}") != _sha(sd / name):
            bad.append(f"`{source}` is not at a checkpoint: its {name} is not the one its freeze recorded")
    why = stages.transition_refusal(sd)
    if why:
        bad.append(f"`{source}` is not at a checkpoint: {why}")
    bad += [f"`{source}` is not at a checkpoint: {x}" for x in repairs_under_way(snap, sd)]
    if snap.get("deferred_concepts"):
        bad.append(f"`{source}` is not at a checkpoint: {len(snap['deferred_concepts'])} concept review(s) deferred")
    from ..phases import behaviour_review
    bad += [f"`{source}` is not at a checkpoint: {x}" for x in behaviour_review.transition_refusals(snap, sd)]
    # the corpus: the source's as it was built on, and the run's whole over it
    try:
        scorpus, sfiles = built_corpus(source, stage)
        srows = rows_of(sfiles[scorpus].decode("utf-8"))
    except (OSError, ValueError, KeyError) as e:
        return bad + [f"`{source}`'s corpus cannot be read ({e})"], None
    listed = listed_of(laws)
    if listed is None:
        return bad + [f"{replan_file(laws)} is missing or not a list of law ids: write the subset with scripts.subset_laws"], None
    dropped = set(dropped_of(laws))
    try:
        rows = corpus_rows(laws)
    except (OSError, ValueError, KeyError) as e:
        return bad + [f"the run's corpus {laws} cannot be read ({e})"], None
    unknown = sorted(set(listed) - set(rows))
    if unknown:
        bad.append(f"the laws {unknown} are listed but not in the run's corpus")
    for why, ids in ((f"not in `{source}`'s corpus", dropped - set(srows)), ("in the run's corpus", dropped & set(rows))):
        if ids:
            bad.append(f"the dropped laws {sorted(ids)} are {why}: a dropped law is a source law the run's corpus no longer holds")
    gone = sorted(set(srows) - set(rows) - dropped)
    if gone:
        bad.append(f"the run's corpus lacks the source's laws {gone}: a subset run's corpus is the source's whole corpus, but for the "
                   "laws it drops")
    new_laws = sorted(set(rows) - set(srows) - set(listed))
    if new_laws:
        bad.append(f"the laws {new_laws} are not in `{source}`'s corpus and not listed: a new law enters only as a listed law")
    must: set[str] = set()
    changed = sorted(l for l in rows if l in srows and l not in listed and rows[l] != srows[l])
    if changed:
        bad.append(f"the words of {changed} differ from `{source}`'s: list them")
        must |= set(changed)
    # the laws: a complete plan, or listed
    ledger = {e.get("law"): e for e in snap.get("ledger") or [] if isinstance(e, dict)}
    missing_laws = sorted(set(srows) - set(ledger))
    if missing_laws:
        bad.append(f"`{source}`'s ledger lacks laws of its corpus {missing_laws[:8]}: only a run whose ledger holds its whole corpus is "
                   "copied from")
    view = base_view(source)
    held = {d.get("node_id") for d in snap.get("deferred_nodes") or [] if isinstance(d, dict)}
    released = result_holds(source, ledger)
    copied_laws: dict[str, dict] = {}
    incomplete = []
    for law, e in sorted(ledger.items()):
        if law in listed or law in dropped:
            continue
        st = e.get("state")
        nodes = list(e.get("nodes") or [])
        if st not in COPIED_STATES or ((st == "planned" or law in released) and any(n not in view["nodes"] or n in held for n in nodes)):
            incomplete.append(f"{law} ({st}" + (", a node unpublished or held" if st == "planned" or law in released else "") + ")")
            must.add(law)
            continue
        copied_laws[law] = e
    if incomplete:
        bad.append("laws of the source with no complete plan must be listed: " + ", ".join(incomplete[:12]))
    nodes = {k: d for k, d in view["nodes"].items() if Node(d).law in copied_laws}
    not_kept = {k: Node(d).law for k, d in view["nodes"].items() if k not in nodes}
    composes = sorted((k, c.get("rule")) for k, d in nodes.items() for c in Node(d).dependencies() if c.get("rule") in not_kept)
    for which, pairs in (("re-planned", [x for x in composes if not_kept[x[1]] not in dropped]),
                         ("dropped", [x for x in composes if not_kept[x[1]] in dropped])):
        if pairs:
            bad.append(f"a kept node composes a node of a law {which} here: " + ", ".join(f"`{k}` → `{r}`" for k, r in pairs[:8])
                       + " — list their laws too")
            must |= {Node(nodes[k]).law for k, _ in pairs}
    concepts = dict(view["concepts"])
    dropped_concepts = used_only_by(view["nodes"], concepts, dropped) if dropped else set()
    # the concepts listed to plan again: not copied, and nothing kept may reach them
    listed_concepts = listed_concepts_of(laws)
    must_concepts: set[str] = set()
    unknown_c = sorted(set(listed_concepts) - set(concepts))
    if unknown_c:
        bad.append(f"the concepts {unknown_c} are listed but are no accepted concept of `{source}`")
    if listed_concepts:
        refs = {c: set(ConceptRecord(r).refs()) for c, r in concepts.items()}
        gone = set(listed_concepts)
        reaching = {c for c in concepts if c not in gone and _reaches(c, refs, gone)}
        if reaching:
            bad.append("a kept concept reaches a concept listed to plan again: " + ", ".join(f"`{c}`" for c in sorted(reaching))
                       + " — list them too")
            must_concepts |= reaching
        callers = sorted((k, c) for k, d in nodes.items() for c in Node(d).claimed_concepts() if _reaches(c, refs, gone))
        if callers:
            bad.append("a kept node reaches a concept listed to plan again: " + ", ".join(f"`{k}` → `{c}`" for k, c in callers[:8])
                       + " — list their laws too")
            must |= {Node(nodes[k]).law for k, _ in callers}
        concepts = {c: r for c, r in concepts.items() if c not in gone}
    concepts = {c: r for c, r in concepts.items() if c not in dropped_concepts}
    # the library files: the source's committed version, or none
    files: dict[str, dict] = {}
    for kind, recs in (("node", nodes), ("concept", concepts)):
        for ident in sorted(recs):
            for rel in _library_files(kind, ident):
                want = manifest.get(rel)
                snap_f = sd / "frozen" / "snapshot" / rel
                if not want:
                    bad.append(f"`{ident}`'s file {rel} is not in `{source}`'s freeze")
                    continue
                if _sha(snap_f) != want:
                    bad.append(f"`{source}`'s frozen snapshot does not hold the frozen version of {rel}")
                    continue
                live = paths.LIBRARY / rel
                if live.exists() and _sha(live) != want:
                    bad.append(f"the library's {rel} is not `{source}`'s committed version: restore it, or remove it so the copy "
                               "writes it")
                files[rel] = {"sha256": want, "kind": kind, "id": ident}
    # the declared ids and parameters the copied records read, from the source's reading
    sreading = jsonl.read_json(sd / "reading.json", {}) or {}
    sparams = {p.get("name"): p for p in sreading.get("params", []) if isinstance(p, dict)}
    sdecls = {d.get("id"): d for d in sreading.get("declarations", []) if isinstance(d, dict)}
    pnames = sorted({n for d in nodes.values() for n in _param_names(d) if str(n).startswith("p.")})
    params = [sparams[n] for n in pnames if n in sparams]
    lacking = sorted(n for n in pnames if n not in sparams)
    decls: dict[str, dict] = {}
    for nid, d in sorted(nodes.items()):
        for x in declared_items(d):
            if x.get("id"):
                decls.setdefault(x["id"], sdecls.get(x["id"]) or declaration_entry(x))
    base_params = {p.get("name"): p for p in (jsonl.read_json(Path(reading), {}) or {}).get("params", []) if isinstance(p, dict)}
    reviewed_differ = sorted(p["name"] for p in params if (b := base_params.get(p.get("name"))) is not None and not b.get("proposed")
                             and any(b.get(k) != p.get(k) for k in ("value", "unit", "convention")))
    for p in params:
        b = base_params.get(p.get("name"))
        if b is not None and b.get("proposed") and any(b.get(k) != p.get(k) for k in ("value", "unit", "convention")):
            bad.append(f"parameter `{p['name']}`, which copied records read, is {p.get('value')!r} {p.get('unit')!r} in `{source}` and an "
                       f"unreviewed {b.get('value')!r} {b.get('unit')!r} in the base reading: review it, or restore the source's value")
    have = Reading(Path(reading)).declarations() if Path(reading).exists() else {}
    for did, d in sorted(decls.items()):
        if did in have and not same_meaning(have[did].get("meaning"), d.get("meaning")):
            bad.append(f"declared id `{did}` means {d.get('meaning')!r} in `{source}` and {have[did].get('meaning')!r} in the base reading")
    others = [r for r in copied_by(source) if r != run_id]
    if others:
        bad.append(f"`{source}` is already the source of {others} in this tree: one subset run per source in a tree")
    if bad:
        pass_concepts = (set(listed_concepts) - set(unknown_c)) | must_concepts
        pass_dropped = (dropped | set(gone)) & (set(srows) - set(rows))
        return bad + [f"a subset that would pass: {subset_command(run_id, source, scorpus, set(listed) | must, pass_concepts, pass_dropped)}"], None
    # the plan
    ids = set(nodes) | set(concepts)
    fenced = {k: f for k, f in view["fenced"].items() if k in ids}
    history = [f for f in view["history"] if f.get("id") in ids]
    from ..phases import review as review_phase
    rows_all = review_phase.rows_of(source)
    by_id = {r.get("ruling_id"): r for r in rows_all if r.get("ruling_id")}
    keep = {id(r) for r in rows_all if r.get("subject") in ids}
    for r in [r for r in rows_all if id(r) in keep]:          # the rows they supersede, so every supersession holds
        s = r.get("supersedes")
        while s and s in by_id and id(by_id[s]) not in keep:
            keep.add(id(by_id[s])); s = by_id[s].get("supersedes")
    rulings = [{**r, "copied_from": source} for r in rows_all if id(r) in keep]
    mapping = {k: v for k, v in (jsonl.read_json(sd / "mapping.json", {}) or {}).items() if isinstance(v, dict) and v.get("node") in nodes}
    admission = {k: v for k, v in (jsonl.read_json(sd / "admission.json", {}) or {}).items() if k in ids}
    certificates = jsonl.read_strict(sd / "aggregate_certificates.jsonl")
    entries = {}
    for law, e in copied_laws.items():
        entries[law] = {"law": law, "state": COPIED_STATES[e["state"]], "nodes": list(e.get("nodes") or []),
                        "gaps": list(e.get("gaps") or []), "own_gaps": list(e.get("own_gaps") or []),
                        "waits_on": list(e.get("waits_on") or []), "reasons": list(e.get("reasons") or []),
                        "inherited": {"from": source, "source_state": e["state"]}}
        if law in released:                                   # a review or label result: the law enters planned
            entries[law].update(state="planned", gaps=[], own_gaps=[], reasons=[])
            entries[law]["inherited"]["hold_stage"] = released[law]
    review, review_kept, review_skipped = review_evidence(source, snap, copied_laws)
    from .state import record_digest
    from ..agents.session import model_identities
    record = {"schema": 1, "run_id": run_id,
              "source": {"run_id": source, "run_version": (sopts.get("semantic") or {}).get("run_version"),
                         "stage_id": stage.get("stage_id"), "models": model_identities(sopts, strict=False),
                         "sha256": {"stages.jsonl": _sha(sd / stages.STAGES_FILE), "state.json": _sha(sd / "state.json"),
                                    "frozen/manifest.json": _sha(man_f), "reading.json": _sha(sd / "reading.json"),
                                    "rulings.jsonl": _sha(sd / "rulings.jsonl"), "review_evidence.jsonl": _sha(sd / "review_evidence.jsonl"),
                                    **{f"corpus/{p.name}": hashlib.sha256(b).hexdigest() for p, b in sfiles.items()}}},
              "listed": sorted(listed),
              **({"dropped": sorted(dropped), "dropped_concepts": sorted(dropped_concepts)} if dropped else {}),
              **({"listed_concepts": sorted(listed_concepts)} if listed_concepts else {}),
              "laws": {law: {"source_state": e["state"], "entry_sha256": _obj_sha(e), "nodes": list(e.get("nodes") or []),
                             **({"hold_stage": released[law]} if law in released else {})}
                       for law, e in sorted(copied_laws.items())},
              "records": {i: {"kind": "node" if i in nodes else "concept", "digest": record_digest((nodes.get(i) or concepts[i])),
                              "files": {rel: f["sha256"] for rel, f in files.items() if f["id"] == i}}
                          for i in sorted(ids)},
              "counts": {"rulings": len(rulings), "fences": len(fenced), "fence_history": len(history),
                         "certificates_offered": len({r.get("aggregate_id") for r in certificates if r.get("admitted")}),
                         "parameters": len(params), "declarations": len(decls), "admission": len(admission), "mapping": len(mapping),
                         "review_laws": len(review_kept), "review_rows": len(review["rows"]), "review_operations":
                         len({e.get("op") for e in review["events"]}), "review_files": len(review["files"])},
              "review": review_kept,
              **({"review_not_copied": review_skipped} if review_skipped else {}),
              "parameters_not_in_source_reading": lacking,
              "parameters_reviewed_otherwise": reviewed_differ}
    record["digest"] = digest_of(record)
    return [], {"source": source, "listed": sorted(listed), "dropped": sorted(dropped), "entries": entries,
                "nodes": {k: {**d, "copied_from": source} for k, d in nodes.items()},
                "concepts": {k: {**d, "copied_from": source} for k, d in concepts.items()},
                "fenced": fenced, "history": history, "rulings": rulings, "files": files, "params": params,
                "declarations": list(decls.values()), "mapping": mapping, "admission": admission, "review": review, "record": record}


def refusals(source: str, run_id: str, laws: Path, reading: Path) -> list[str]:
    """Every cause that refuses copying from `source` into the run (`examine`), with the subset that
    would pass last; empty when the copy may be made."""
    return examine(source, run_id, laws, reading)[0]


def option_refusal(opts, new: bool, saved: dict | None) -> str | None:
    """Why a launch's `copy_from` may not stand, or None: it names a source only at a training run's
    first launch, that is a generation launch (`--label_deferred`), with the subset files of
    `scripts.subset_laws` as its corpus; a run keeps the source its first launch named, and a run started
    without one never takes one."""
    src = getattr(opts, "copy_from", None)
    if not new:
        was = (saved or {}).get("copy_from")
        if src != was:
            return (f"the run's source is fixed at its first launch ({was!r}); this launch names {src!r}" if was else
                    f"`--copy_from` names a source only at a run's first launch, and this run was started without one")
        return None
    if not src:
        return None
    if getattr(opts, "mode", "train") == "test" or getattr(opts, "base_run", None):
        return "`--copy_from` starts a training subset run: it takes neither --mode test nor --base_run"
    if not getattr(opts, "label_deferred", False):
        return "`--copy_from` is given to the first launch of a run's generation stage (--label_deferred)"
    laws = Path(opts.laws)
    if laws.parent != paths.run_dir(opts.run_id) / "laws" or listed_of(laws) is None:
        return (f"a run with `--copy_from` reads the subset files `scripts.subset_laws` writes into {paths.run_dir(opts.run_id) / 'laws'} "
                f"(laws.jsonl, definitions.jsonl, replan.json) as its corpus: python -m scripts.subset_laws {opts.run_id} {src} "
                "<corpus laws.jsonl> <law id>...")
    return None


# ---------------------------------------------------------------------------------------------
# Entry
# ---------------------------------------------------------------------------------------------
def enter(run, opts, plan: dict, laws: list, defs: list[dict], onto) -> list[str]:
    """Write the copy `plan` (`examine`) into the run, before its first snapshot, and commit it with
    that snapshot; the source is only read. Each write gives the same result when repeated, so a launch
    cut short here repeats entry from the source (its plan's digest must still be the one the run's
    first stage recorded). Returns notes for the operator."""
    from ..model import definitions as definitions_mod
    from ..model.reading import Reading
    from .ledger import ConceptLedger, Entry, Ledger, NodeLedger
    from .state import commit_state
    source, notes = plan["source"], []
    sd = paths.run_dir(source)
    for rel, f in sorted(plan["files"].items()):                 # the library: the source's committed version, or written from it
        live = paths.LIBRARY / rel
        if live.exists():
            if _sha(live) != f["sha256"]:
                raise SystemExit(f"[loop] the library's {rel} is not `{source}`'s committed version — the copy was not made")
            continue
        live.parent.mkdir(parents=True, exist_ok=True)
        tmp = live.with_name(live.name + ".copying")
        shutil.copyfile(sd / "frozen" / "snapshot" / rel, tmp)
        if _sha(tmp) != f["sha256"]:
            tmp.unlink()
            raise SystemExit(f"[loop] `{source}`'s frozen snapshot of {rel} changed while it was copied — the copy was not made")
        tmp.replace(live)
    origin = f"copied {source}"
    entered = {"parameters": [], "declarations": []}
    for target in (Path(run.reading_file), Path(opts.reading)):    # a reviewed value of the operator's reading stands
        have = jsonl.read_json(target, {}) or {}
        names = {p.get("name") for p in have.get("params", []) if isinstance(p, dict)}
        ids = {d.get("id") for d in have.get("declarations", []) if isinstance(d, dict)}
        props = [{k: p.get(k) for k in ("name", "value", "unit", "convention", "source")} for p in plan["params"] if p.get("name") not in names]
        decls = [d for d in plan["declarations"] if d.get("id") not in ids]
        if props:
            Reading.add_proposals(target, props, origin)
        if decls:
            Reading.add_declarations(target, decls, origin)
        entered["parameters"] += [f"{target.name}:{p['name']}" for p in props]
        entered["declarations"] += [f"{target.name}:{d['id']}" for d in decls]
    by_id = {l.id: l for l in laws}
    definitions_mod.write_table(run, list(by_id.values()), defs)   # rewritten at every launch; the aggregates are compared on it now
    from ..phases import aggregate as aggregate_phase
    a_notes, _stop = aggregate_phase.import_from(run, source, by_id, defs, onto, {})
    notes += a_notes
    mapping = {**(jsonl.read_json(run.mapping_file, {}) or {}), **plan["mapping"]}
    jsonl.write_atomic(run.mapping_file, json.dumps(mapping, ensure_ascii=False, indent=1))
    admission = {**(jsonl.read_json(run.admission_file, {}) or {}), **plan["admission"]}
    jsonl.write_atomic(run.admission_file, json.dumps(admission, ensure_ascii=False, indent=1))
    jsonl.write_atomic(run.rulings_file, "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in plan["rulings"]))
    review = plan.get("review") or {}
    if review.get("rows"):                                       # the copied laws' review evidence, under the run's own directory
        from ..phases import behaviour_review as br
        for rel, f in sorted(review["files"].items()):
            dest = Path(run.dir) / rel
            if dest.is_file() and _sha(dest) == f["sha256"]:
                continue
            dest.parent.mkdir(parents=True, exist_ok=True)
            tmp = dest.with_name(dest.name + ".copying")
            shutil.copyfile(sd / f["from"], tmp)
            if _sha(tmp) != f["sha256"]:
                tmp.unlink()
                raise SystemExit(f"[loop] `{source}`'s review file {f['from']} changed while it was copied — the copy was not made")
            tmp.replace(dest)
        (Path(run.dir) / br.COPIED_DIR).mkdir(parents=True, exist_ok=True)
        jsonl.write_atomic(Path(run.dir) / br.COPIED_DIR / br.OPERATIONS_FILE,
                           "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in review["events"]))
        jsonl.write_atomic(Path(run.dir) / br.EVIDENCE_FILE, "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in review["rows"]))
        run.review_states = json.loads(json.dumps(review["states"]))
    import time
    record = {**plan["record"], "written_at": time.strftime("%Y-%m-%dT%H:%M:%S"),
              "entry": {"aggregates": a_notes, **entered}}
    jsonl.write_atomic(record_file(run.dir), json.dumps(record, ensure_ascii=False, indent=1))
    run.accepted_nodes, run.accepted_concepts = dict(plan["nodes"]), dict(plan["concepts"])
    run.fenced = {k: dict(v) for k, v in plan["fenced"].items()}
    run.fence_history = [dict(f) for f in plan["history"]]
    ledger = Ledger(run.ledger_file, [l.id for l in laws], opts.plan_attempts)
    for law, e in plan["entries"].items():
        ledger.entries[law] = Entry(**e)
    commit_state(run, ledger, ConceptLedger(run.concept_ledger_file, opts.concept_attempts),
                 NodeLedger(run.node_ledger_file, opts.node_attempts))
    notes.append(f"copied from `{source}`: {len(plan['entries'])} law(s), {len(plan['nodes'])} node(s), {len(plan['concepts'])} "
                 f"concept(s), {len(plan['files'])} library file(s), {len(plan['rulings'])} ruling row(s), the review evidence of "
                 f"{len((plan.get('review') or {}).get('states') or {})} law(s); re-planned here: "
                 f"{', '.join(plan['listed']) or 'none'}" + (f"; dropped: {', '.join(plan['dropped'])}" if plan.get("dropped") else ""))
    if plan["record"].get("parameters_reviewed_otherwise"):
        notes.append(f"parameters the copied records read whose reviewed value in the base reading differs from `{source}`'s, the "
                     f"reviewed value standing: {plan['record']['parameters_reviewed_otherwise']}")
    for law, why in sorted((plan["record"].get("review_not_copied") or {}).items()):
        notes.append(f"`{law}` brings no review evidence from `{source}` ({why}): the run's review stage reviews it afresh")
    return notes


# ---------------------------------------------------------------------------------------------
# Counts
# ---------------------------------------------------------------------------------------------
GROUPS = ("listed", "joined", "inherited", "inherited_revised")


def origin_groups(run, ledger) -> dict[str, str] | None:
    """Each law of a subset run by its origin: `listed` (the subset re-plans it), `joined` (copied, then
    returned to be re-planned in this run), `inherited` (its plan and node records still the copied
    ones) or `inherited_revised` (copied, and a node of its plan is no longer the record entry copied:
    revised, withdrawn, or its plan's nodes changed). None for a run that copied nothing."""
    from .state import record_digest
    rec = read_record(run.dir)
    if not isinstance(rec, dict):
        return None
    listed, laws, recs = set(rec.get("listed") or []), rec.get("laws") or {}, rec.get("records") or {}
    out = {}
    for law, e in ledger.entries.items():
        if law in listed or law not in laws:
            out[law] = "listed"
        elif not e.inherited:
            out[law] = "joined"
        else:
            same = list(e.nodes) == list(laws[law].get("nodes") or []) and all(
                n in run.accepted_nodes and record_digest(run.accepted_nodes[n]) == (recs.get(n) or {}).get("digest") for n in e.nodes)
            out[law] = "inherited" if same else "inherited_revised"
    return out


def origin_counts(run, ledger) -> dict | None:
    """The laws of a subset run counted by origin (`origin_groups`), each group with its laws, their
    states, their accepted laws by how they stand on the labels (`review_repair.accepted_counts`:
    aligned, unverified, accepted_without_training_data, other) and, for the copied groups, the states
    the laws had in the source (information only: no source acceptance counts here). None for a run
    that copied nothing."""
    groups = origin_groups(run, ledger)
    if groups is None:
        return None
    from ..phases import review_repair
    acc = review_repair.accepted_counts(run, ledger)
    rec = read_record(run.dir) or {}
    out = {"source": (rec.get("source") or {}).get("run_id")}
    for g in GROUPS:
        laws = sorted(l for l, x in groups.items() if x == g)
        states: dict[str, int] = {}
        for l in laws:
            states[ledger.entries[l].state] = states.get(ledger.entries[l].state, 0) + 1
        row = {"laws": laws, "states": states, "acceptance": {k: len([l for l in v if l in laws]) for k, v in acc.items()}}
        if g != "listed":
            src: dict[str, int] = {}
            for l in laws:
                s = ((rec.get("laws") or {}).get(l) or {}).get("source_state")
                src[s] = src.get(s, 0) + 1
            row["source_states"] = src
        out[g] = row
    return out


def origin_line(counts: dict) -> str:
    """One line of the operator's file for `origin_counts`."""
    part = lambda g: f"{g} {len(counts[g]['laws'])} " + "(" + ", ".join(f"{k} {v}" for k, v in sorted(counts[g]["states"].items())) + ")"
    return (f"subset run copied from `{counts['source']}`: " + "; ".join(part(g) for g in GROUPS)
            + " — acceptance counts of subset runs are not comparable between runs")
