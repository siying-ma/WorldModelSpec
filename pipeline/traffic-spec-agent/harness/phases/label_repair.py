"""The label repair of one law: a session that answers the law's label mismatches with the whole run
library in reach, its output applied to a candidate transaction, checked there with every law it
reaches, and committed or rolled back.

Reason: in training a mismatch whose cause lies outside one node (a concept several laws call, the
law's cut, a sibling) can only be repaired as one change to the library, kept only when the law
meets its repair goal and no law loses a match.

One law awaiting its label repair gets at most `label_repair_attempts` sessions (a law planned again
inside a repair keeps its count), and the run at most `label_repair_budget` over all laws; attempts the
operator gives back to a law (`grants`) raise that law's limit and the run's by the same number. A session:
- is shown the law, all its nodes (each revisable), the label evidence its last committed check
  rendered (plain labels only) with the source report of its unknown or mismatched recordings
  (`source_block`, never shown to a plan session), the law's state and repair goal, and the Lean of its rules, their
  witnesses and the concepts they call; it may read, in the candidate, every other record of the run
  it may change, with its law or contract (`records/`), and writes only in its own directory;
- writes any of: `record.jsonl` (node records with `node_id`, concept records, withdrawals with
  `node_id`), `lean.diff` (a unified diff over the files shown), `change_request.json`; an output
  with none of them is refused, a malformed one, one whose revised records the candidate's validator
  refuses (`record_defects`), or one whose `lean.diff` would be refused where it is applied
  (`diff_defect`, patch's report and the hunks it rejected), asked again once with the reasons.
Its output is applied to the candidate only; in a training run, on the label and joint lines (below), a
node record's parameter proposal may change the value of any parameter under its name, unit and
convention (`Candidate.tunes`), and every law whose rules read the parameter is checked again with the
rest; the review line's candidate is not tunable, so a proposal there that changes a value the operator
reviewed or another law proposed is refused with its reason (`ChangeRefused`). A Lean change is applied where the change is local (the
record keeps its segmentation, each span its atoms and concepts, its parameters, and a concept its
interface); a record whose mapping changed, or whose Lean does not pass the gate, is coded by a coding
session in the same candidate, starting from the Lean the run accepted for it (`accepted_lean`). A withdrawal of kind `plan` plans the law again inside the same
candidate (a new cut and every node), the plan session shown what the repair was shown (its state and
goal, its label evidence, its review findings) and why it withdrew (`replan_evidence`), then codes it;
one of kind `atom` or `operator` files a gap and blocks the law; one of kind `concept` (a dependency-defect report) waits for the concept
adjudication, with nothing charged, and so does a coder's report no one decided (`review.NOT_JUDGED`),
its candidate unpublished. A change request goes, by its object, to the outer loop's request file
(Core, the ontology, a prompt) or to the operator's queue (a label, a parameter, the corpus, the
adapter, an inherited record), once the candidate is closed.
The candidate is verified with the label hook (the law's repair goal; no law it reaches loses a match
or a decided recording) and the concept review hook; committed, the law is routed again by its new
check (a kept repair is not an aligned law), the law's new route in the same commit; rolled back,
the law stays awaiting its repair, the attempt counted, the candidate kept for diagnosis and what it
failed shown to the law's next repair, with what each earlier session of the law changed
(`attempts_block`: records, parameter values, Lean files, change requests, the opening of its summary).
A repair that has not ended (a part that did not run, a report not decided) stays the law's active
repair, in its own directory whatever the iteration: taken up again without a new session while
what it was asked on is unchanged, asked again in a new directory once a commit changed it.
The law's label state is the record of its attempts, saved in the run's snapshot as each ends: its
counts (`repairs`, `sessions`), a row per ended session (`attempts`: counted or not, kept or not), and
the unfinished one (`active`, saved before its session is launched and, when an exception stops it,
with why). Attempts are never counted from directories, and no check resets the counts.
Under `review: required` the same session is the repair of the law's review findings as well, on
the line `review_repair.line_of` gives: a law with findings and label evidence to repair is shown
both in one session with one attempt counter, kept only when neither side regresses and one
improves; a law with label evidence and no finding has the ordinary label repair, shown no finding;
a law with findings and no label evidence is shown its findings alone. A dispute of a finding holds
the law for the operator. On every line the candidate is reviewed again (`review_repair.review_check`)
for the target and every law it reaches that holds a review credential or a finding result, and a
regression there keeps it from being committed.
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import tempfile
import threading
import time
from contextlib import contextmanager
from contextvars import ContextVar
from dataclasses import dataclass, field
from pathlib import Path

from ..agents import render, session
from ..checks import gate, validate_a
from ..lean import surface
from ..model import acquisition, blueprint, corpus, definitions as definitions_mod, nodeid, ontology
from ..model.blueprint import ConceptRecord, Node, normalize_concept
from ..store import jsonl, paths
from . import candidate as candidate_phase
from . import label_check, review
from ..store.common import sha_bytes

REQUEST_TYPES = ("semantic", "performance", "coverage", "generation")
#: Where a change request goes, by its object: the outer loop's request file, or the operator's queue.
OUTER = ("core", "ontology", "prompt")
OPERATOR = ("corpus", "adapter", "label", "parameter", "inherited")
OUTER_FILE, OPERATOR_FILE = "outer_requests.jsonl", "operator_queue.jsonl"


# ---------------------------------------------------------------------------------------------
# Repairs of several laws at once
# ---------------------------------------------------------------------------------------------
class _Token:
    """The commit token: one production write at a time (opening a candidate, a commit with its
    re-verification, the filings and routing that end a repair), first come first served; the
    holding thread may take it again."""

    def __init__(self):
        self._cv = threading.Condition()
        self._owner, self._depth, self._next, self._serving, self._left = None, 0, 0, 0, set()

    def acquire(self) -> None:
        me = threading.get_ident()
        with self._cv:
            if self._owner == me:
                self._depth += 1
                return
            ticket, self._next = self._next, self._next + 1
            try:
                self._cv.wait_for(lambda: self._serving == ticket)
            except BaseException:                          # a waiter interrupted gives up its turn: the next is served
                self._left.add(ticket)
                self._advance()
                raise
            self._owner, self._depth = me, 1

    def release(self) -> None:
        with self._cv:
            self._depth -= 1
            if self._depth == 0:
                self._owner, self._serving = None, self._serving + 1
                self._advance()

    def _advance(self) -> None:
        while self._owner is None and self._serving in self._left:
            self._left.discard(self._serving)
            self._serving += 1
        self._cv.notify_all()

    def __enter__(self):
        self.acquire()
        return self

    def __exit__(self, *exc) -> bool:
        self.release()
        return False


TOKEN = _Token()
#: Every change of the run's state in memory made while repairs run beside one another, and every
#: save of it, one at a time; taken after the token, never before it.
RUN_STATE = threading.RLock()


class Halted(BaseException):
    """The repairs running at once are halted: a production file changed that no commit or filing of
    theirs accounts for (`Parallel.check`); each one in flight is rolled back unpublished and saved
    unfinished, and nothing is charged to any law."""


class Parallel:
    """The repairs of several laws running at once (`run_repairs` with `--workers` above one): the
    production tree as the commits and filings left it (`tree`, per file), the files the token's holder
    may be writing now (`footprint`, path prefixes), the files no repair accounts for (`stray`, which
    halts them all), the commits in the order made (`commits`), and the laws whose repair ended with a
    production write (a commit, a filing), in the order made (`written`)."""

    def __init__(self, run, workers: int):
        self.run, self.workers = run, workers
        self.root = paths.production_library().parent
        self.tree = gate.repo_digest(self.root)
        self.footprint: tuple[str, ...] = ()
        self.epoch = 0                                    # advanced as each production write begins and ends
        self.stray: list[str] = []
        self.commits: list[str] = []
        self.written: list[str] = []                      # the laws whose repairs wrote production, in token order

    def _rel(self, p: Path) -> str | None:
        try:
            return Path(p).resolve().relative_to(self.root.resolve()).as_posix() + "/"
        except ValueError:
            return None

    def unaccounted(self) -> tuple[list[str], dict]:
        tree, footprint = self.tree, self.footprint
        now = gate.repo_digest(self.root)
        return sorted(k for k in set(now) | set(tree) if now.get(k) != tree.get(k) and not k.startswith(footprint)), now

    def check(self) -> None:
        """`Halted` once a production file changed outside every production write of the repairs; a
        look that a production write began or ended during is taken again."""
        while not self.stray:
            seen = self.epoch
            stray, _now = self.unaccounted()
            if self.epoch == seen:
                self.stray = self.stray or stray
                break
        if self.stray:
            raise Halted(f"production files changed outside every repair's commit and filings: {self.stray[:8]}")

    @contextmanager
    def writing(self, write_set):
        """A production write under the token: the run's own directory, the gap ledger and the
        candidate's `write_set` (library files) are tolerated while it runs, then expected as it left them."""
        own = tuple(x for x in (self._rel(self.run.dir), self._rel(paths.production_library() / "TrafficSpec" / "Gaps")) if x)
        self.footprint = own + tuple(sorted(write_set))
        self.epoch += 1
        try:
            yield
        finally:
            stray, now = self.unaccounted()
            self.tree = {k: v for k, v in {**now, **{s: self.tree.get(s) for s in stray}}.items() if v is not None}
            self.footprint = ()
            self.epoch += 1
            self.stray = self.stray or stray


_PARALLEL: dict[str, Parallel] = {}


def parallel_of(run) -> Parallel | None:
    """The repairs running at once in `run`, or None when they run one at a time."""
    opts = getattr(run, "opts", None)
    return _PARALLEL.get(getattr(opts, "run_id", None)) if opts is not None else None


def production_moved(txn) -> bool:
    """Whether a session of the candidate may have written the production tree: one at a time, the
    tree's hash against the one the candidate opened on; with repairs at once, `Parallel.check`
    (which halts them all on a file no repair accounts for, never charging one)."""
    par = parallel_of(getattr(txn, "run", None))
    if par is None:
        return candidate_phase._sha(gate.repo_digest(paths.production_library().parent)) != txn.baseline.get("tree")
    par.check()
    return False


# ---------------------------------------------------------------------------------------------
# The session's output
# ---------------------------------------------------------------------------------------------
@dataclass
class Output:
    """What a label repair session wrote: revised `records` (nodes and concepts), `withdrawals`
    (each `{"node_id", "withdraw": {...}}`), the Lean `diff`, the change `requests`, and the `errors`
    that make it unreadable (an empty output is one); in a repair shown review findings, the `dispute`
it wrote (`review_repair.Dispute`), which ends the repair and is its whole output."""
    records: list = field(default_factory=list)
    withdrawals: list[dict] = field(default_factory=list)
    diff: str = ""
    requests: list[dict] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)
    dispute: object = None


def request_errors(reqs) -> list[str]:
    """The defects of a `change_request.json` against its one schema."""
    if not isinstance(reqs, list):
        return ["change_request.json is a list of requests"]
    out = []
    for i, r in enumerate(reqs, 1):
        if not isinstance(r, dict):
            out.append(f"request {i} is not an object"); continue
        if r.get("type") not in REQUEST_TYPES:
            out.append(f"request {i}: type {r.get('type')!r} is not one of {list(REQUEST_TYPES)}")
        if r.get("object") not in OUTER + OPERATOR:
            out.append(f"request {i}: object {r.get('object')!r} is not one of {list(OUTER + OPERATOR)}")
        for k in ("target", "words", "evidence"):
            if not isinstance(r.get(k), str) or not r[k].strip():
                out.append(f"request {i}: `{k}` is a non-empty string" + (" (or \"not applicable\")" if k == "words" else ""))
    return out


def read_output(d: Path, nodes: dict[str, dict], onto=None, concept_ids: set[str] | frozenset = frozenset(),
                finding_keys=None) -> Output:
    """The one reader of a label repair's output. A node record keeps the `law_refs` and the
    segmentation of the run's record of its id (`nodes`, the candidate's); a node id the run does not
    hold is a new cut, the planner's (a withdrawal of kind `plan`). With `onto`, a withdrawal that
    files a gap (kind `atom` or `operator`) is held to the gap's reasons
    (`validate_a.withdraw_reason_defects`, the nearest ids among the ontology's, `concept_ids` and the
    formula language's), each defect an error of the output. With `finding_keys` (a repair shown
    review findings, their keys), a dispute (`review_dispute.json`) is read too: written alone, it is
    the output; beside any other output file it is an error."""
    out = Output()
    constructors = validate_a.formula_constructors() if onto is not None else set()
    f = d / "record.jsonl"
    for i, line in enumerate([l for l in f.read_text(encoding="utf-8").splitlines() if l.strip()] if f.exists() else [], 1):
        try:
            r = json.loads(line)
        except json.JSONDecodeError as e:
            out.errors.append(f"line {i} of record.jsonl is not JSON: {e}"); continue
        if not isinstance(r, dict):
            out.errors.append(f"line {i} of record.jsonl is not one JSON object"); continue
        if r.get("withdraw"):
            if r.get("node_id") not in nodes:
                out.errors.append(f"line {i}: a withdrawal names the `node_id` of a node of the run ({r.get('node_id')!r} is none)"); continue
            w = r["withdraw"]
            wd = dict(w) if isinstance(w, dict) else {"missing": str(w)}
            if onto is not None:
                out.errors += [f"line {i}: {e}" for e in validate_a.withdraw_reason_defects(r["node_id"], wd, onto, set(concept_ids), constructors)]
            out.withdrawals.append({"node_id": r["node_id"], "withdraw": wd})
        elif isinstance(r.get("concept_id"), str):
            out.records.append(ConceptRecord({**normalize_concept(r)}))
        elif isinstance(r.get("node_id"), str):
            if r["node_id"] not in nodes:
                out.errors.append(f"line {i}: `{r['node_id']}` is no node of the run; a new cut of a law is the planner's "
                                  "(withdraw with kind `plan`)"); continue
            planned = nodes[r["node_id"]]
            out.records.append(Node({**{k: planned[k] for k in ("law_refs", "segmentation") if k in planned},
                                     **{k: v for k, v in r.items() if k not in ("law_refs", "segmentation")}}))
        else:
            out.errors.append(f"line {i}: every record must carry its own id, `node_id` for a node record and `concept_id` for a "
                              "concept record; this line carries neither: write it again with the id of the record it revises")
    if (d / "lean.diff").exists():
        out.diff = (d / "lean.diff").read_text(encoding="utf-8")
    if (d / "change_request.json").exists():
        try:
            reqs = json.loads((d / "change_request.json").read_text(encoding="utf-8"))
            errs = request_errors(reqs)
            out.errors += errs
            out.requests = [] if errs else reqs
        except json.JSONDecodeError as e:
            out.errors.append(f"change_request.json is not JSON: {e}")
    if any(w["withdraw"].get("kind") == "concept" for w in out.withdrawals) and not (d / "dependency_defect.json").is_file():
        out.errors.append("a `concept` withdrawal comes with its `dependency_defect.json`")
    if finding_keys is not None:
        from . import review_repair
        out.dispute, errs = review_repair.read_dispute(d, finding_keys)
        out.errors += errs
        if (out.dispute is not None or errs) and any((d / n).exists() for n in OUTPUT_FILES if n != review_repair.DISPUTE_FILE):
            out.errors.append(f"a dispute ends the repair: {review_repair.DISPUTE_FILE} is written alone")
        if out.dispute is not None and not out.errors:
            return out
    if not out.errors and not (out.records or out.withdrawals or out.diff.strip() or out.requests):
        out.errors.append("the output holds no revised record, no Lean change, no change request and no withdrawal: it is refused")
    return out


# ---------------------------------------------------------------------------------------------
# Lean written by the repair
# ---------------------------------------------------------------------------------------------
def _mapping(kind: str, rec: dict) -> dict:
    """What each span of a record maps to, span by span (never as one set)."""
    out: dict = {}
    for e in rec.get("elements") or []:
        if isinstance(e, dict):
            key = sorted(e.get("concepts") or []) if kind == "concept" else sorted(e.get("derived") or [])
            out.setdefault(str(e.get("span")), []).append((sorted(e.get("atoms") or []), key))
    for o in rec.get("operationalizations") or []:
        if isinstance(o, dict):
            out.setdefault(f"op:{o.get('span')}", []).append(sorted(blueprint.concepts_of(o)))
    return {k: sorted(v, key=str) for k, v in out.items()}


def _strip(x):
    """A record part without its prose justifications: what it maps, not why."""
    if isinstance(x, dict):
        return {k: _strip(v) for k, v in x.items() if k not in ("justification", "why", "narrative")}
    if isinstance(x, list):
        return [_strip(v) for v in x]
    return x


#: The parts of a node record besides its spans' mapping whose change is a change of the rule's
#: structure: the coder writes it again.
STRUCTURE = ("subject", "binders", "compositions", "no_effect", "rule_sets", "cases", "permission", "purposes", "operationalizations", "occasion", "assumptions", "intentions", "facts")


def not_local(kind: str, old: dict, new: dict) -> list[str]:
    """Why a revised record's Lean is not the repair's to write: its segmentation, its mapping span
    by span, its parameters, its structure (subject, binders, the rules it composes and how, those it
    marks `no_effect` and the witnesses they owe, its operationalizations, its occasion, its declared facts), or (a concept) its interface changed.
    Empty when the change is local."""
    out = []
    if kind == "node":
        if old.get("segmentation") != new.get("segmentation"):
            out.append("the segmentation changed")
        if Node(old).params() != Node(new).params():
            out.append("the parameters changed")
        out += [f"its {k} changed" for k in STRUCTURE if _strip(old.get(k)) != _strip(new.get(k))]
    elif candidate_phase.interface(old) != candidate_phase.interface(new):
        out.append("the interface changed")
    if _mapping(kind, old) != _mapping(kind, new):
        out.append("a span maps to other atoms or concepts")
    return out


class DiffRefused(ValueError):
    """A `lean.diff` the repair cannot apply, with the hunks patch rejected (`rejected`, their text as
    patch writes them to its reject files; empty when it was refused before patch ran)."""
    def __init__(self, message: str, rejected: str = ""):
        super().__init__(message)
        self.rejected = rejected


def _rel(path: str) -> str:
    for prefix in ("a/", "b/"):
        if path.startswith(prefix):
            path = path[len(prefix):]
    return path[len("library/"):] if path.startswith("library/") else path


def diff_files(text: str) -> list[str]:
    """The library files a unified diff writes, relative to the library."""
    lines = text.splitlines()
    return sorted({_rel(l[4:].split("\t")[0].strip()) for i, l in enumerate(lines)
                   if l.startswith("+++ ") and i and lines[i - 1].startswith("--- ") and "/dev/null" not in l})


def apply_diff(text: str, library: Path, allowed: set[str]) -> dict[str, str]:
    """The new text of each file a unified diff writes, computed on a copy (nothing in `library`
    changes): refused (`DiffRefused`) when it writes a file outside `allowed` (the files shown to the
    session and the dependents' witnesses, `editable_files`), creates or deletes one, or does not
    apply to the text shown."""
    files = diff_files(text)
    if not files:
        raise DiffRefused("lean.diff writes no file")
    outside = [f for f in files if f not in allowed]
    if outside or any(l.startswith("+++ /dev/null") or (l.startswith("--- /dev/null") and i + 1 < len(text.splitlines()))
                      for i, l in enumerate(text.splitlines())):
        raise DiffRefused(f"lean.diff writes {outside or 'a new or a deleted file'}, not among the files shown "
                          "or the dependents' witnesses listed")
    lines = text.splitlines()
    head = {i for i, l in enumerate(lines) if l.startswith("--- ") and i + 1 < len(lines) and lines[i + 1].startswith("+++ ")}
    head |= {i + 1 for i in head}                     # a file's two header lines; a removed line `-- …` reads `--- …` too
    norm = "\n".join((l[:4] + _rel(l[4:].split("\t")[0].strip())) if i in head else l for i, l in enumerate(lines)) + "\n"
    with tempfile.TemporaryDirectory() as t:
        for f in files:
            (Path(t) / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(library / f, Path(t) / f)
        p = subprocess.run(["patch", "-p0", "--batch", "--forward", "--no-backup-if-mismatch", "-d", t],
                           input=norm, capture_output=True, text=True)
        if p.returncode != 0:
            rejected = "".join(r.read_text(encoding="utf-8", errors="replace") for r in sorted(Path(t).rglob("*.rej")))
            raise DiffRefused("lean.diff does not apply to the files shown: " + (p.stdout + p.stderr).strip()[-600:], rejected)
        return {f: (Path(t) / f).read_text(encoding="utf-8") for f in files}


# ---------------------------------------------------------------------------------------------
# The session
# ---------------------------------------------------------------------------------------------
def law_nodes(view, law: str) -> dict[str, dict]:
    return {i: r for i, r in view.all_nodes().items() if Node(r).law == law}


def shown_files(view, law: str) -> list[str]:
    """The law's rules and witnesses and the concepts they call, directly or through other concepts:
    the files a repair's Lean change is written against."""
    from ..loop import concept_closure, concept_deps
    refs = {c: set(ConceptRecord(r).refs()) for c, r in view.all_concepts().items()}
    nodes = law_nodes(view, law)
    called = set()
    for r in nodes.values():
        called |= concept_closure(concept_deps(Node(r)), refs)
    out = [p for i in sorted(nodes) for p in nodeid.record_files("node", i)]
    out += [p for c in sorted(called & set(view.all_concepts())) for p in nodeid.record_files("concept", c)]
    return [p for p in out if (paths.LIBRARY / p).exists()]


@dataclass
class Dependents:
    """The records of other laws that rest on what a law-level repair may change (`dependents_of`):
    `params`, each parameter the law's rules read (`label_check.law_parameters`) with `readers`, every
    node of the run that reads it; `composers`, each node of another law that composes (or marks
    `no_effect`) a node of the law or of another dependent, with the nodes it rests on; `callers`,
    each concept the law's rules call with the records of other laws calling it (nodes, and concepts
    outside the law's call closure), directly or through other concepts; `kinds` and `laws`, each
    dependent's kind and (a node) its law; `witnesses`, the witness file of each dependent the run
    owns (an inherited one is read-only), which a repair may update; `inherited`, those it may not."""
    params: list[dict] = field(default_factory=list)
    composers: dict[str, list[str]] = field(default_factory=dict)
    callers: dict[str, list[str]] = field(default_factory=dict)
    kinds: dict[str, str] = field(default_factory=dict)
    laws: dict[str, str] = field(default_factory=dict)
    witnesses: dict[str, str] = field(default_factory=dict)
    inherited: list[str] = field(default_factory=list)


def dependents_of(view, law: str, reading: Path) -> Dependents:
    """What other laws' records rest on the law's rules, the parameters they read (`reading`, the
    candidate's) and the concepts they call, from the run's records alone (no trace is read). Read
    inside the candidate, so the witness files are the candidate's."""
    from ..loop import concept_closure, concept_deps
    nodes, concepts = view.all_nodes(), view.all_concepts()
    own = law_nodes(view, law)
    refs = {c: set(ConceptRecord(r).refs()) for c, r in concepts.items()}
    called = set()
    for r in own.values():
        called |= concept_closure(concept_deps(Node(r)), refs)
    called &= set(concepts)
    out = Dependents()
    for p in label_check.law_parameters(nodes, sorted(own), reading)["params"]:
        readers = sorted(i for i, r in nodes.items() if p["name"] in Node(r).params())
        out.params.append({**p, "readers": readers})
        out.kinds.update({i: "node" for i in readers if i not in own})
    for c in sorted(called):
        who = sorted(i for i, r in nodes.items() if i not in own and c in concept_closure(concept_deps(Node(r)), refs))
        who += sorted(k for k in concepts if k not in called and c in concept_closure(refs.get(k, set()), refs))
        if who:
            out.callers[c] = who
            out.kinds.update({i: "node" if i in nodes else "concept" for i in who})
    rests_on = {i: {str(d.get("rule")) for d in Node(r).dependencies() if d.get("rule")} for i, r in nodes.items() if i not in own}
    frontier = set(own) | {i for i, k in out.kinds.items() if k == "node"}
    seen = set(frontier)
    while frontier:
        reached = set()
        for i, deps in rests_on.items():
            hit = deps & frontier
            if hit:
                out.composers.setdefault(i, [])
                out.composers[i] = sorted(set(out.composers[i]) | hit)
                reached.add(i)
        frontier = reached - seen
        seen |= reached
    out.kinds.update({i: "node" for i in out.composers})
    out.laws = {i: Node(nodes[i]).law for i, k in out.kinds.items() if k == "node"}
    for i, kind in sorted(out.kinds.items()):
        mine = view.accepted_concepts if kind == "concept" else view.accepted_nodes
        wit = nodeid.record_files(kind, i)[1]
        if i not in mine:
            out.inherited.append(i)
        elif (paths.LIBRARY / wit).exists():
            out.witnesses[wit] = i
    return out


def editable_files(view, law: str, reading: Path) -> list[str]:
    """The files a repair's `lean.diff` may write: the files it is shown (`shown_files`) and the
    witness files of the records of other laws that rest on them (`dependents_of`), never those
    records' rules."""
    shown = shown_files(view, law)
    return shown + sorted(w for w in dependents_of(view, law, reading).witnesses if w not in shown)


#: What the section on a law's dependents tells a repair session.
DEPENDENTS_HEAD = ("Records of other laws rest on what this repair may change: the parameters the law's rules read, the law's "
                   "rules themselves and the concepts they call. Every one of them is checked again in the candidate with your "
                   "change: its gate and witnesses run again, its labels are checked again where its law has training "
                   "recordings, and its review is re-checked where its law holds one; a change that breaks one of them is not "
                   "kept. A dependent's witness that your change leaves stale (a scenario built for a value you change, or one "
                   "lacking an atom that a rule or concept you change now reads) may be updated in this same repair, in "
                   "`lean.diff`, headed by its path as listed below, so that it states the new meaning. A dependent's rule is "
                   "not written in `lean.diff`: a change to it is a revision of its record, which the coder writes.")


def dependents_block(dep: Dependents) -> str:
    """The section of a repair's prompt on what other laws' records rest on the law (`dependents_of`)."""
    def who(i: str) -> str:
        if dep.kinds.get(i) == "concept":
            return f"concept `{i}`"
        return f"`{i}` ({'this law' if i not in dep.kinds else dep.laws.get(i, nodeid.law_of(i)[0])})"
    out = ["", "## What depends on this law's rules", "", DEPENDENTS_HEAD]
    if dep.params:
        out += ["", "### Parameters the law's rules read, and every rule of the run that reads them", ""]
        for p in dep.params:
            val = (f"{p.get('value')} {p.get('unit') or ''}".strip() + f", {p.get('state')}") if p.get("state") != "absent" else "absent from the reading"
            out.append(f"- `{p['name']}` ({val}): read by " + ", ".join(who(i) for i in p["readers"]))
    if dep.composers:
        out += ["", "### Rules of other laws that compose a rule above", ""]
        out += [f"- {who(i)} composes " + ", ".join(f"`{d}`" for d in ds) for i, ds in sorted(dep.composers.items())]
    if dep.callers:
        out += ["", "### Records of other laws that call a concept the law's rules call", ""]
        out += [f"- `{c}`: called by " + ", ".join(who(i) for i in ws) for c, ws in sorted(dep.callers.items())]
    if not dep.kinds:
        out += ["", "No record of another law reads these parameters, composes the law's rules or calls their concepts."]
        return "\n".join(out) + "\n"
    out += ["", "### The dependents' witnesses this repair may update", ""]
    out += [f"- `{w}` (of {who(i)})" for w, i in sorted(dep.witnesses.items())] or ["- none"]
    if dep.inherited:
        out.append("- read-only, inherited by the run: " + ", ".join(f"`{i}`" for i in dep.inherited))
    return "\n".join(out) + "\n"


def write_records(txn, law_of: dict) -> Path:
    """Every record of the run the repair may change, one file each under the candidate's
    `records/`: the record with its law's text (a node) or its callers (a concept)."""
    d = txn.area / "records"
    d.mkdir(parents=True, exist_ok=True)
    view = txn.view
    for nid, r in view.accepted_nodes.items():
        law = law_of.get(Node(r).law)
        (d / f"{nid}.json").write_text(json.dumps({"record": r, "law": {"id": law.id, "text": law.text} if law else None},
                                                  ensure_ascii=False, indent=1), encoding="utf-8")
    for cid, r in view.accepted_concepts.items():
        (d / f"{cid}.json").write_text(json.dumps({"record": r, "callers": r.get("callers", [])}, ensure_ascii=False, indent=1),
                                       encoding="utf-8")
    return d


def allow(d: Path, txn, also: list[Path] = ()) -> list[str]:
    """What a label repair session may do: read and write its own directory, and read the candidate's
    rules, concepts and witnesses, the run's records it may change (`records/`) and the directories
    `also` names (the files the previous repair's failed coders left, `coder_reads`)."""
    lib = txn.library
    reads = [lib / "TrafficSpec" / "Rules", lib / "TrafficSpec" / "Concepts", lib / "TrafficSpecWitness", txn.area / "records", *also]
    return [f"{t}({session._abs(d)}/**)" for t in ("Read",) + session.WRITE_TOOLS] + [f"Read({session._abs(p)}/**)" for p in reads]


#: The parts of a repair's prompt that are the law's own (its text, records, state and Lean); with its
#: label evidence they are what a session's answer was given on (`input_digest`).
INPUTS = ("law", "node", "verdict", "final_files")


def input_digest(run, parts: dict, st: dict, findings: str = "") -> str:
    """What a repair session was asked on: the law's own parts of its prompt, its label evidence (none
    on the review line), the review findings it was shown (`findings`) and, where records of other laws
    rest on the law, their section (`dependents_block`). The reports on a concept are left out: a report
    judged again is the same repair's, not a new input."""
    label = (run.dir / st["evidence"]).read_text(encoding="utf-8") if st.get("evidence") else ""
    return candidate_phase._sha([parts[k] for k in INPUTS] + [label] + ([findings] if findings else [])
                                + ([parts["dependents"]] if parts.get("dependents") else []))


def previous_block(st: dict) -> str:
    """How the law's previous repair ended, when it published nothing, and what its candidate did not
    pass, check by check (a check that decided nothing among them): diagnostics of a candidate that
    was rolled back, never a ruling on the accepted library."""
    last = st.get("last_repair")
    if not last:
        return ""
    out = [f"\nThe previous label repair of this law (iteration {last.get('iteration')}, candidate `{last.get('candidate')}`) published "
           f"nothing: {last.get('outcome')}."]
    if last.get("failed"):
        out.append("What its candidate did not pass (the diagnostics of that rolled-back candidate, not rulings on the accepted library):")
        out += [f"- the coder of `{r['subject']}`: its own gate verdict {r['status']}" + "".join(f"; {x}" for x in r.get("details", []))
                + f"; its diagnosis: {r.get('diagnosis', '')} (its files were put back as they were before it started, so the "
                "candidate's gate judged the revised record against that earlier Lean; its note is under The coder's note)"
                if r.get("check") == "coder" else
                f"- {r['check']} `{r['subject']}`: {r['status']}" + "".join(f"; {x}" for x in r.get("details", [])) for r in last["failed"]]
    cov = last.get("coverage")
    if cov:
        out.append("Old finding targets its candidate's review could not confirm as still assessed, by the harness's "
                   "correspondence of the old findings with the new answer (pending: no single item of the new answer could "
                   "be chosen; uncovered: none was found assessed). The candidate was not kept:")
        out += [f"- {t.get('state')} (findings {', '.join(t.get('findings') or [])}; target {json.dumps(t.get('target'), ensure_ascii=False)}): "
                f"{t.get('reason')}" for t in cov.get("targets", [])]
    return "\n".join(out) + "\n"


#: How much of an earlier session's own summary `attempts_block` shows, and of a change request's target.
SUMMARY_SHOWN, TARGET_SHOWN = 600, 160
ATTEMPTS_HEAD = ("Earlier repair sessions of this law: what each changed and how it ended (their directories are not readable; "
                 "do not repeat a change that was rolled back unless the evidence now shows why it would pass):")


def _attempt_facts(d: Path) -> list[str]:
    """What one ended repair session wrote, read from its directory: the records it revised, the parameter
    values it proposed, the library files its `lean.diff` touched, its change requests, and the opening of
    its own summary. A file missing or garbled is left out."""
    out = []
    try:
        lines = [l for l in (d / "record.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
    except OSError:
        lines = []
    revised, proposals = [], []
    for line in lines:
        try:
            r = json.loads(line)
        except json.JSONDecodeError:
            continue
        if not isinstance(r, dict):
            continue
        ident = r.get("node_id") if isinstance(r.get("node_id"), str) else r.get("concept_id") if isinstance(r.get("concept_id"), str) else None
        if ident:
            revised.append(f"`{ident}`" + (" (withdrawn)" if r.get("withdraw") else ""))
        proposals += [f"`{q.get('name')}` = {q.get('value')} {q.get('unit')}" for q in r.get("param_proposals") or [] if isinstance(q, dict)]
    if revised:
        out.append("records revised: " + ", ".join(revised))
    if proposals:
        out.append("parameter values proposed: " + ", ".join(proposals))
    try:
        touched = diff_files((d / "lean.diff").read_text(encoding="utf-8"))
    except OSError:
        touched = []
    if touched:
        out.append("Lean files its diff changed: " + ", ".join(f"`{f}`" for f in touched))
    try:
        reqs = json.loads((d / "change_request.json").read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        reqs = []
    for q in reqs if isinstance(reqs, list) else []:
        if isinstance(q, dict):
            out.append(f"change request: {q.get('type')} on {q.get('object')}: {' '.join(str(q.get('target', '')).split())[:TARGET_SHOWN]}")
    try:
        summary = json.loads((d / "session_result.json").read_text(encoding="utf-8"))["result"]["result"]
    except (OSError, json.JSONDecodeError, KeyError, TypeError):
        summary = None
    if isinstance(summary, str) and summary.strip():
        out.append("its own summary begins: " + " ".join(summary.split())[:SUMMARY_SHOWN].rstrip())
    return out


def attempts_block(run, st: dict) -> str:
    """Every ended repair session of the law whose directory is in the run (`attempts`, in order): its
    number, iteration, candidate, result and outcome, and what it changed (`_attempt_facts`), so that a
    session never given an earlier one's directory does not repeat its change blindly. Empty when there is
    none."""
    out = []
    for a in st.get("attempts") or []:
        if not isinstance(a, dict) or not a.get("dir") or not (run.dir / a["dir"]).is_dir():
            continue
        out.append(f"- session {a.get('session')} (iteration {a.get('iteration')}, candidate `{a.get('candidate')}`): {a.get('result')}"
                   + (f"; {a['outcome']}" if a.get("outcome") else ""))
        out += [f"  - {f}" for f in _attempt_facts(run.dir / a["dir"])]
    return "\n".join(["", ATTEMPTS_HEAD] + out) + "\n" if out else ""


def prompt_parts(run, txn, law: corpus.Law, onto, repairs: int, line: str = "label", row: dict | None = None,
                 findings: str = "") -> dict[str, str]:
    """The `node_repair.md` parts of a law-level repair on its `line` (`label`, `joint` or `review`, `review_repair.line_of`): the
    law's own parts; its state (the label check's sentence where it was label-checked, the repair goal
    only where its labels disagree, the review's sentence with `row`, a review row standing on
    findings); and its evidence (the label evidence where it was label-checked, then `findings`, the
    review findings block, then the recordings that match now, `matching_block`, on every line)."""
    st = run.label_states[law.id]
    reports = reports_block(st.get("reports", []))
    label = ((run.dir / st["evidence"]).read_text(encoding="utf-8") + reports + source_block(run, st)) if line != "review" else reports
    with txn.inside():
        dep = dependents_of(txn.view, law.id, txn.reading.path)
    deps = dependents_block(dep)
    return {**law_parts(run, txn, law, onto),
            "verdict": law_state(run, law.id, repairs, line, row),
            "evidence": label + findings + matching_block(run, st) + deps,
            "dependents": deps if dep.kinds else ""}


def law_state(run, law: str, repairs: int, line: str = "label", row: dict | None = None) -> str:
    """The law's state as a repair on its `line` is shown it: the label check's sentence where it was
    label-checked, the repair goal only where its labels disagree, the review's sentence with `row`,
    what each earlier repair session of the law changed (`attempts_block`), and how the law's previous
    repair ended (`previous_block`)."""
    from . import review_repair
    st = run.label_states[law]
    limit = review_repair.attempt_limit(run, law) if line != "label" else run.opts.label_repair_attempts + granted(st)
    state = ""
    if line != "review":
        goal = (f" Repair goal: {label_check.goal_for(st['outcome'])}." if line == "label" or st["outcome"] in ("mismatch", "undecided")
                else "")
        if line == "joint":
            goal = (f" Label-side progress: {label_check.goal_for(st['outcome'])}."
                    if st["outcome"] in ("mismatch", "undecided") else "")
            goal += " Repair goal: Label evidence and review findings together."
        state = (f"Label check: {st['outcome']} ({st['coverage']['matched']} of {st['coverage']['eligible']} plain label(s) match)."
                 f"{goal} Label repair {repairs + 1} of {limit} for this law.\n")
    if row is not None:
        state += review_repair.review_verdict(row, repairs + 1, limit, own_count=line == "review")
    return "## The law's state\n\n" + state + attempts_block(run, st) + previous_block(st)


def shown_findings(run, law: str, line: str, row: dict | None) -> str:
    """The review findings block a repair on `line` is shown: none on the label line; on the joint
    and review lines `row`'s findings (`review_repair.evidence_of`), on the review line with the label
    results the law already has as non-regression context (`review_repair.label_context`)."""
    from . import review_repair
    if line not in ("joint", "review"):
        return ""
    return review_repair.evidence_of(run, row, review_repair.label_context(run, law) if line == "review" else None)


def replan_evidence(run, law: str, repairs: int, line: str, row: dict | None, withdrawals: list[dict]) -> str:
    """The evidence of a law planned again because its law-level repair withdrew it with kind `plan`:
    what that repair was shown of the law, its state and repair goal (`law_state`), its label evidence
    on the label and joint lines (the `## Label mismatches` block its last committed check rendered),
    its review findings on the joint and review lines (`shown_findings`: each finding whole, its
    behaviour difference with it), and the withdrawals' reasons; never the source report, which no
    plan session is shown. Only this entry point gives a planning session repair evidence."""
    st = run.label_states[law]
    label = (run.dir / st["evidence"]).read_text(encoding="utf-8") if line != "review" and st.get("evidence") else ""
    why = ["", "## Why the law is planned again", "", "Its repair withdrew the law's records for a new cut (kind `plan`):"]
    why += [f"- `{w['node_id']}`: {w['withdraw'].get('missing', '')}" for w in withdrawals]
    return law_state(run, law, repairs, line, row) + "\n" + label + shown_findings(run, law, line, row) + "\n".join(why) + "\n"


OPERATOR_REPAIR_NOTE = ("The repaired rules must follow every approved entry. An entry that states a standard without a value "
                        "leaves the value to this repair: a parameter proposed from the evidence, under the parameter rules below.")


def operator_block(law: corpus.Law, defs: list[dict]) -> str:
    """The entries of the operator's record that bear on the law's words (`spec_render.operator_entries`,
    as the spec review is shown them), shown on the law and the definitions that apply; "" when none does."""
    from . import spec_render
    sources = {law.id: law.text, **{d["id"]: d.get("text", "") for d in defs if d.get("id")}}
    entries = spec_render.operator_entries({law.id: law.text}, sources)
    if not entries:
        return ""
    return "\n" + "\n".join([spec_render.OPERATOR_HEAD, *spec_render.operator_lines(entries), "", OPERATOR_REPAIR_NOTE]) + "\n"


def law_parts(run, txn, law: corpus.Law, onto) -> dict[str, str]:
    """The parts of a law-level repair's `node_repair.md` prompt that are the law's and the
    vocabulary's own, the same for a label and a review repair: every part but `verdict` and `evidence`;
    the law's part ends with the operator's entries on its words (`operator_block`)."""
    from .plan import parameter_catalogue, declaration_catalogue, definitions_for, FIXED_NODE_KEYS
    view = txn.view
    nodes = law_nodes(view, law.id)
    seg = "\n".join(f"- `{s['id']}` ({s['role']}): {s['text']}" for s in (next(iter(nodes.values()), {}).get("segmentation") or []))
    files = []
    with txn.inside():
        for rel in shown_files(view, law.id):
            files.append(f"```lean\n-- {rel}\n{(paths.LIBRARY / rel).read_text(encoding='utf-8')}\n```")
    reading = txn.reading
    defs = definitions_for(run, [law])
    return {
        "law": f"## The law\n\n**{law.id}** — {law.title}\n\n{law.text}\n\nSpans (the segmentation of its nodes):\n{seg}\n"
               + operator_block(law, defs),
        "definitions": "## Definitions that apply\n\n" + corpus.render_definitions(defs)
                       + definitions_mod.render_sources(definitions_mod.cited_sources(run, [law], [Node(r) for r in nodes.values()]),
                                                        definitions_mod.CITED_HEADING),
        "node": "## The nodes of the law (every one yours to revise)\n\n" + "\n".join(
            f"`{i}`:\n```json\n{json.dumps({k: v for k, v in r.items() if k not in FIXED_NODE_KEYS or k == 'node_id'}, ensure_ascii=False, indent=1)}\n```"
            for i, r in sorted(nodes.items())) + "\n",
        "coder_narrowings": "## What the coder narrowed\n\n(each record carries its narrowings)\n",
        "task_result": coder_notes(run, run.label_states.get(law.id) or {}),
        "final_files": "\n".join(files) or "(no file)", "ontology": onto.text, "formula_language": surface.formula_language(),
        "concept_language": surface.concept_language(), "concepts": surface.concepts_table(view.all_concepts(), surface.current_callers(view)),
        "parameters": "## Parameters\n\n" + parameter_catalogue(reading) + acquisition.standard_note(getattr(run.opts, "acquisition_profile", None))
                      + declaration_catalogue(reading),
        "anchors": ontology.anchors_text(onto), "aggregate_atom": ontology.AGGREGATE}


def where_to_write(d: Path, txn, review_findings: bool = False) -> str:
    return (f"\n\n## Where to write\n\nWorking directory: `{d.resolve()}`. Write there, with the Write tool, what the Output asks "
            "during a law-level label repair: `record.jsonl`, `lean.diff` (its paths as the files are headed above, or as a dependent's "
            "witness is listed under What depends on this law's rules), `change_request.json`, "
            "and `dependency_defect.json` with a `concept` withdrawal"
            + ("; and, during a repair shown review findings, `review_dispute.json`, written alone" if review_findings else "")
            + ". You may read, and not write, the candidate's rules, concepts "
            f"and witnesses under `{txn.library.resolve()}` (`TrafficSpec/Rules`, `TrafficSpec/Concepts`, `TrafficSpecWitness`) "
            f"and every record of the run you may change, with its law or its callers, under `{(txn.area / 'records').resolve()}`. "
            "A record the run inherits is not among them: it is read-only. The shell runs nothing.\n")


OUTPUT_FILES = ("record.jsonl", "lean.diff", "change_request.json", "dependency_defect.json", "review_dispute.json")


def repair_dir(run, law: str) -> Path:
    """The directory of the law's current repair: the active repair's own (`active`), whatever the
    iteration, else a new one (`sessions`, the law's count of repairs begun and ended), so a new
    repair never takes an earlier one's output or completion, and one not ended is resumed in its own
    directory, not paid for again."""
    st = run.label_states.get(law, {})
    if st.get("active"):
        return run.dir / st["active"]["dir"]
    return run.iter / "label_repair" / law / f"repair-{int(st.get('sessions', 0)) + 1:02d}"


def _reask_clean(d: Path, ask: str) -> str:
    """The re-ask of a repair: the first answer is kept whole under `first/`, and every output file
    is cleared, so the second answer is read alone (an output replaces, never adds to, the first)."""
    from .plan import _reask
    keep = d / "first"
    keep.mkdir(exist_ok=True)
    for name in OUTPUT_FILES + ("validation.txt",):
        if (d / name).exists():
            shutil.copy2(d / name, keep / name)
    out = _reask(d, ask)
    for name in OUTPUT_FILES:
        (d / name).unlink(missing_ok=True)
    return out


def record_defects(txn, out: Output) -> list[str]:
    """Why the candidate's validator would refuse the revised records of a readable output, each
    record in the form the repair applies it (`catalogued`) standing in for its current version
    (`Candidate.validate_draft`): every reason of every record it fails. Only an output whose records
    are applied as written is judged: one that withdraws (a gap, a concept report or a re-plan
    decides what the candidate holds), disputes, or revises no record has none. A validator that
    could not run names no defect here; the candidate reports it."""
    if out.dispute is not None or out.withdrawals or not out.records:
        return []
    records = [r if isinstance(r, ConceptRecord) else Node(catalogued(txn, r.raw)) for r in out.records]
    return [why for r in txn.validate_draft(records) if r.status == "fail" for why in r.details]


REJECTED_MAX = 6000


def diff_defect(txn, out: Output, law: str) -> DiffRefused | None:
    """Why the repair would refuse the `lean.diff` of a readable output where it applies it
    (`changes_of`): the same application (`apply_diff`) on a copy of the files shown, before any
    candidate change; it changes nothing and counts nothing. Only a diff the repair applies is judged:
    none beside a dispute or a withdrawal that files a gap or a concept report."""
    if not out.diff.strip() or out.dispute is not None or any(
            w["withdraw"].get("kind") in ("atom", "operator", "concept") for w in out.withdrawals):
        return None
    try:
        with txn.inside():
            apply_diff(out.diff, txn.library, set(editable_files(txn.view, law, txn.reading.path)))
    except DiffRefused as e:
        return e
    return None


def rejected_block(e: DiffRefused) -> str:
    """The hunks patch rejected, shown to the re-asked session with how a hunk is matched."""
    if not e.rejected.strip():
        return ""
    text = e.rejected if len(e.rejected) <= REJECTED_MAX else e.rejected[:REJECTED_MAX] + "\n… (cut)\n"
    return ("\nThe hunks of `lean.diff` that did not apply, as patch rejected them:\n\n```diff\n" + text.rstrip("\n") + "\n```\n\n"
            "A hunk applies where its unchanged lines (those starting with a space) and its removed lines match the file as "
            "shown, line for line. A hunk with fewer unchanged lines after its change than before it is matched only at the "
            "end of the file. Write each hunk against the file as shown, with as many unchanged lines after its change as "
            "before it, unless the change ends at the end of the file.\n")


def run_session(run, txn, law: corpus.Law, onto, repairs: int,
                to_user: list[str] | None = None, line: str = "label", row: dict | None = None, save=None) -> tuple[Path, Output]:
    """The session for a law, with one re-ask on an unreadable output, on revised records the
    candidate's validator refuses (`record_defects`) or on a `lean.diff` the repair would refuse
    (`diff_defect`, shown with the hunks patch rejected); returns its directory and output.
    The law's active repair is taken up while what it was asked on (`input_digest`) is unchanged;
    asked on what a commit has since changed, its answer is set aside, uncharged, and a new session asked.
    The prompt's sections follow the `line` (`review_repair.line_of`) exactly: on the joint and review
    lines the session is shown `row`, the review row standing on findings (`review_repair.evidence_of`),
    and the `review_findings` section, and may answer with a dispute of one of them; on the joint line
    the `joint_repair` section, on the review line the `review_repair_goal` section with the label
    results the law already has as non-regression context (`review_repair.label_context`); on the
    label line none of them. The active repair is saved (`save`, the loop's snapshot) before its session
    is launched, so a stop at any later point takes it up again from its directory."""
    from .plan import _repair_attempts
    from . import review_repair
    st = run.label_states[law.id]
    shown = line in ("joint", "review")
    findings = shown_findings(run, law.id, line, row)
    parts = prompt_parts(run, txn, law, onto, repairs, line, row, findings)
    key = input_digest(run, parts, st, findings)
    with RUN_STATE:
        if st.get("active") and st["active"].get("input") != key:
            old = st["active"]["dir"]
            session_ended(run, st, "set_aside", counted=False)
            if to_user is not None:
                to_user.append(f"`{law.id}`: its unfinished label repair ({old}) was asked on what a commit has since changed; "
                               "its answer is not taken up, a new session is asked")
        d = repair_dir(run, law.id)
        st.setdefault("active", {"dir": str(d.relative_to(run.dir)), "input": key, "stage": "session", "iteration": run.iteration})
    d.mkdir(parents=True, exist_ok=True)
    write_records(txn, {l.id: l for l in corpus.load_laws(run.opts.laws)})
    prompt = render.render("node_repair.md", parts, sections={
        "review_findings": shown,
        "review_repair_goal": line == "review",
        "joint_repair": line == "joint",
    }) + where_to_write(d, txn, review_findings=shown)
    (d / "prompt.md").write_text(prompt, encoding="utf-8")
    if save is not None:
        save()
    ask, attempts = _repair_attempts(d, prompt)
    out = Output(errors=["no session ran"])
    for attempt in attempts:
        if not session.finished(d, "session" + attempt):
            session.run(ask, cwd=d, out_dir=d, opts=run.opts, max_turns=run.opts.plan_turns, effort=run.opts.plan_effort, role="repair",
                        label="session" + attempt, allow=allow(d, txn, coder_reads(run, st)), deny=session.deny_rules("plan", run.opts.run_id),
                        tools=session.REPAIR_TOOLS, env=session.harness_env(),
                        relaunch=lambda: [(d / n).unlink(missing_ok=True) for n in OUTPUT_FILES])
        out = read_output(d, txn.view.all_nodes(), onto, set(txn.view.all_concepts()),
                          finding_keys=None if row is None else [str(f.get("key")) for f in review_repair.findings_of(row)])
        bad_diff = None
        if not out.errors:
            bad_diff = diff_defect(txn, out, law.id)
            out.errors += record_defects(txn, out) + ([str(bad_diff)] if bad_diff else [])
        (d / "validation.txt").write_text("\n".join(out.errors) or "accept", encoding="utf-8")
        if not out.errors or attempt:
            return d, out
        ask = _reask_clean(d, prompt + "\n\n## Defects of your previous output\n\nWrite it again without these defects:\n"
                           + "".join(f"- {e}\n" for e in out.errors) + (rejected_block(bad_diff) if bad_diff else ""))
    return d, out


# ---------------------------------------------------------------------------------------------
# Applying the output to the candidate
# ---------------------------------------------------------------------------------------------
def changes_of(txn, out: Output, law: str) -> tuple[list, list[tuple[str, str]], list[str]]:
    """The candidate changes an output makes: (changes, records left to the coder as (kind, id),
    notes). A Lean change applies to a record whose change is local; a revised record whose change is
    not local, or that no Lean change covers, is the coder's."""
    view, notes = txn.view, []
    current = {**{i: ("node", r) for i, r in view.all_nodes().items()}, **{i: ("concept", r) for i, r in view.all_concepts().items()}}
    revised = {(r.raw.get("concept_id") or r.raw.get("node_id")): ("concept" if isinstance(r, ConceptRecord) else "node", r.raw)
               for r in out.records}
    new_text: dict[str, str] = {}
    if out.diff.strip():
        with txn.inside():
            allowed = set(editable_files(view, law, txn.reading.path))
            new_text = apply_diff(out.diff, txn.library, allowed)
    owner_of = {p: (k, i) for i, (k, _r) in {**current, **revised}.items() for p in nodeid.record_files(k, i)}
    touched: dict[str, dict[str, str]] = {}
    for rel, text in new_text.items():
        touched.setdefault(owner_of[rel][1], {})[rel] = text
    changes, coder = [], []
    for ident, (kind, rec) in revised.items():
        old = current.get(ident, (kind, None))[1]
        why = not_local(kind, old, rec) if old else ["a new record"]
        if why or ident not in touched:
            coder.append((kind, ident))
            notes.append(f"`{ident}`: coded in the candidate ({'; '.join(why) or 'no Lean change covers it'})")
            changes.append(candidate_phase.Change(kind, ident, rec))
        else:
            changes.append(candidate_phase.Change(kind, ident, rec, touched[ident]))
    for ident, fs in touched.items():
        if ident not in revised:                                    # Lean changed under an unchanged record: a body corrected
            kind, rec = current[ident]
            changes.append(candidate_phase.Change(kind, ident, {k: v for k, v in rec.items() if k != "fenced"}, fs))
    return changes, coder, notes


def catalogued(txn, rec: dict) -> dict:
    """A node record with its declared items completed from the candidate's catalogue of declared-fact
    ids, as validation completes a planned record: an item that reuses a catalogued id without its
    meaning takes the catalogue's meaning, and a reused `fact.*` id each term it does not give. A
    meaning or a term the item gives is kept, for the candidate to compare with the catalogue's."""
    from ..model.reading import DECLARING_KEYS, FACT_TERMS
    decls = txn.reading.declarations()

    def full(d):
        have = decls.get(d.get("id")) if isinstance(d, dict) else None
        if have is None:
            return d
        out = dict(d)
        if not str(out.get("meaning") or "").strip():
            out["meaning"] = have.get("meaning")
        if str(out.get("id")).startswith("fact."):
            out.update({k: have[k] for k in FACT_TERMS if have.get(k) is not None and not str(out.get(k) or "").strip()})
        return out
    return {**rec, **{k: [full(d) for d in rec[k]] for k in DECLARING_KEYS if isinstance(rec.get(k), list)}}


def accepted_lean(txn, kind: str, ident: str) -> dict | None:
    """The record the run accepted under `ident` and the two files the run accepted for it, read from
    the production library (`{"record", "files"}`, what `code.prior_block` shows a repair's coder);
    None where the run publishes no such record or lacks one of its files. Read outside the candidate."""
    rec = (txn.run.all_concepts() if kind == "concept" else txn.run.all_nodes()).get(ident)
    files = {rel: paths.LIBRARY / rel for rel in nodeid.record_files(kind, ident)}
    if rec is None or not all(f.is_file() for f in files.values()):
        return None
    return {"record": rec, "files": {rel: f.read_text(encoding="utf-8") for rel, f in files.items()}}


def code_in_candidate(txn, records: list[tuple[str, str]], law: str | None = None, earlier: Path | None = None,
                      replanned: frozenset[str] = frozenset()) -> dict[str, dict]:
    """A coding session for each record, in the candidate (its library, its scope, its task
    directories, a gate run from the session gating there); concepts first. A record the run accepted
    Lean for (`accepted_lean`) starts from its files as the candidate holds them, shown the change from
    its accepted version (`code.prior_block`), so the coder changes only what that change requires; a
    record the candidate planned again (`replanned`) or that the run never accepted starts from the
    skeletons. A node's registry holds
    only the nodes its own law may compose (`Run.usable_nodes`). A coder's report that a
    concept it calls computes what its contract excludes is judged in the candidate (`judge_report`).
    A `SCOPE_VIOLATION` stops the coding there: that session's report is not judged and no later record
    is coded in a candidate it may have changed outside its files (`_code` then refuses the candidate).
    `earlier`: the candidate where the same repair coded before (`take_up`). The doubts a node's coder
    left on a passing gate are recorded in the run's record (`code.coder_doubts`), their lines kept as `doubts`.
    Returns id → {verdict, details, task, report, line, doubts}: the coder's own gate verdict and its
    details, and its task directory."""
    from . import code as code_phase
    from ..loop import concept_deps, reached_concepts, report_of
    view, out = txn.view, {}
    order = sorted(records, key=lambda x: x[0] != "concept")
    priors = {ident: accepted_lean(txn, kind, ident) for kind, ident in order if ident not in replanned}
    with txn.inside(), gate.candidate_scope(txn.scope):
        txn.write_scope()
        reading = txn.reading
        concepts = sorted(view.all_concepts())
        for kind, ident in order:
            if kind == "concept":
                rec = ConceptRecord(view.all_concepts()[ident])
                task, deps = code_phase.concept_dir(view, ident), set(rec.refs())
                take_up(txn, earlier, kind, rec, task, reading)
                v = code_phase.run_code_concept(view, rec, reading, {"nodes": sorted(view.usable_nodes(None, gated=set(txn.changed))), "concepts": concepts},
                                                prior=priors.get(ident))
            else:
                rec = Node(view.all_nodes()[ident])
                task, deps = code_phase.node_dir(view, ident), concept_deps(rec)
                take_up(txn, earlier, kind, rec, task, reading)
                v = code_phase.run_code(view, rec, reading, {"nodes": sorted(view.usable_nodes(rec.law, gated=set(txn.changed))), "concepts": concepts},
                                        prior=priors.get(ident))
            # the candidate's gate checks the copy: a session that changed the production tree is found by the
            # tree hash the commit requires unchanged, before any report is judged or anything else is coded
            if v.verdict == "SCOPE_VIOLATION" or production_moved(txn):
                out[ident] = {"verdict": "SCOPE_VIOLATION", "report": "none", "line": "", "concept": None}
                break
            if v.verdict == "OK":
                keep_sources(txn, kind, ident, task)
                if kind == "concept":                         # its callers, coded after it, read what it reads now
                    txn.stamp({ident: v.extras})
                    txn.write_scope()
            doubts = code_phase.coder_doubts(txn.run, rec, task) if kind == "node" and v.verdict == "OK" else []
            rep = report_of(view, task, reached_concepts(view, deps))
            out[ident] = {"verdict": v.verdict, "details": [str(x) for x in v.details[:8]], "task": str(task), "report": rep.status,
                          "line": rep.line, "concept": rep.concept, "doubts": doubts}
            if rep.status != "none":
                record_report(txn, law, rep, task)
    return out


#: A coding task's result note, and the directory where its files are kept as it left them when its
#: gate refused them (`code._restore`); how much of the note's opening a failure line quotes.
NOTE, FINAL, DIAGNOSIS_SHOWN = "task_result.md", "final", 400


def diagnosis(task: Path) -> str:
    """A coder's own account of why it stopped, as a failure line quotes it: the first paragraph of
    its result note that is not a heading, whitespace collapsed, at most `DIAGNOSIS_SHOWN` characters."""
    try:
        text = (task / NOTE).read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return "(the coding session left no result note)"
    for para in re.split(r"\n\s*\n", text):
        flat = " ".join(" ".join(l for l in para.splitlines() if not l.lstrip().startswith("#")).split())
        if flat:
            return flat[:DIAGNOSIS_SHOWN] + ("…" if len(flat) > DIAGNOSIS_SHOWN else "")
    return "(the coding session's result note is empty)"


def coder_failures(run, reports: dict[str, dict]) -> list[dict]:
    """The coding sessions of a candidate whose own gate refused what they wrote (`code_in_candidate`'s
    reports with a verdict other than `OK`; a session that did not run or went out of scope stopped the
    candidate before), each a row of what the candidate did not pass, of check `coder`: the coder's
    verdict and details, its `diagnosis`, and where its task directory (relative to the run) and the
    files it left there under `final/` are kept."""
    out = []
    for ident, x in sorted(reports.items()):
        if x.get("verdict") in (None, "OK"):
            continue
        task = Path(x["task"]) if x.get("task") else None
        final = task / FINAL if task is not None else None
        out.append({"check": "coder", "subject": ident, "status": x["verdict"], "details": [str(d)[:400] for d in (x.get("details") or [])[:3]],
                    "diagnosis": diagnosis(task) if task is not None else "(no task directory recorded)", "task": _task_where(run, task),
                    "final": sorted(f.relative_to(final).as_posix() for f in final.rglob("*") if f.is_file()) if final is not None and final.is_dir() else []})
    return out


def coder_runs(run, reports: dict[str, dict]) -> list[dict]:
    """Every coding session of a candidate (`code_in_candidate`'s reports), whatever its own gate's verdict:
    its record, its verdict and where its task directory is kept (relative to the run)."""
    return [{"subject": ident, "status": x.get("verdict") or "none", "task": _task_where(run, Path(x["task"]) if x.get("task") else None)}
            for ident, x in sorted(reports.items())]


def _task_where(run, task: Path | None) -> str | None:
    """Where a coding session's task directory is kept: relative to the run, else as stored."""
    if task is None:
        return None
    try:
        return str(task.relative_to(run.dir))
    except ValueError:
        return paths.stored(task)


def _previous_coders(st: dict) -> list[dict]:
    """The coder rows (`coder_failures`) of the law's previous repair that published nothing."""
    return [r for r in (st.get("last_repair") or {}).get("failed", []) if isinstance(r, dict) and r.get("check") == "coder" and r.get("task")]


def coder_reads(run, st: dict) -> list[Path]:
    """The directories of the files the previous repair's failed coders left (`final/`), which the
    law's next repair session may read."""
    return [run.dir / r["task"] / FINAL for r in _previous_coders(st) if (run.dir / r["task"] / FINAL).is_dir()]


def coder_notes(run, st: dict) -> str:
    """The `task_result` part of a law-level repair's prompt: for each coder of the law's previous
    repair whose own gate refused what it wrote, its verdict and details, the files it left (readable
    by path) and its whole result note, and the coders of that repair whose own gate passed; else
    whether that repair ran a coding session (its `coders`), or that the law has no earlier repair that
    published nothing."""
    last = st.get("last_repair") or {}
    rows = _previous_coders(st)
    passed = [c for c in last.get("coders") or [] if isinstance(c, dict) and c.get("status") == "OK"]
    said = ", ".join(f"`{c.get('subject')}` ({c.get('status')})" for c in passed)
    if not rows:
        if passed:
            return (f"The coding sessions of the previous repair's candidate (`{last.get('candidate')}`) ran, and each one's own gate "
                    f"passed what it wrote: {said}. How that candidate ended is under The law's state.")
        if last:
            return f"(the law's previous repair, candidate `{last.get('candidate')}`, ran no coding session)"
        return "(the law has no earlier repair that published nothing, so no coder's note)"
    out = ["The coding sessions of the previous repair's candidate whose own gate refused what they wrote. When each stopped, "
           "its record's files were put back as they were before it started, so that candidate's gate judged the revised "
           "record against that earlier Lean; what each coder found is this:"]
    if passed:
        out.append(f"The other coding sessions of that candidate passed their own gate: {said}.")
    for r in rows:
        task = run.dir / r["task"]
        out += ["", f"### `{r['subject']}`: {r['status']}", ""] + [f"- {d}" for d in r.get("details", [])]
        if r.get("final"):
            out.append("- the files it left, which you may read: " + ", ".join(f"`{(task / FINAL / f).resolve()}`" for f in r["final"]))
        try:
            note = (task / NOTE).read_text(encoding="utf-8").strip()
        except (OSError, UnicodeDecodeError):
            note = "(the coding session left no result note)"
        out += ["", "Its note:", "", note]
    return "\n".join(out)


#: The files a coding task's passing gate judged, kept in its task directory (`keep_sources`).
SOURCES = "sources.json"


def _text_sha(text: str) -> str:
    return sha_bytes(text.encode("utf-8"))


def keep_sources(txn, kind: str, ident: str, task: Path) -> None:
    """A record's two files as its passing gate judged them, with their digests, in its task
    directory: what a later candidate of the same repair restores (`take_up`). The task directory is
    part of a run's handoff, a candidate's library copy is not, so a repair left pending is taken up
    the same way on this machine and on another."""
    kept = {}
    for rel in nodeid.record_files(kind, ident):
        f = txn.library / rel
        if f.is_file():
            text = f.read_bytes().decode("utf-8")
            kept[rel] = {"sha256": _text_sha(text), "text": text}
    jsonl.write_atomic(task / SOURCES, json.dumps(kept, ensure_ascii=False, indent=1))


def take_up(txn, earlier: Path | None, kind: str, rec, task: Path, reading) -> None:
    """A coding task the same repair ran in an earlier candidate, its gate decided on the context this
    one gives the record (`code.task_context`): its directory, and for a passing gate the two files
    it judged (`keep_sources`, each matching its digest), enter this candidate, so its verdict is
    reused and its report judged again from where its adjudication stopped. On another context, or
    a passing verdict whose files are not kept whole, the record is coded again; so it is when the
    restore itself fails, which leaves no task directory behind (the coder rewrites the files)."""
    from . import code as code_phase
    if earlier is None or task.exists():
        return
    old = earlier / candidate_phase.CANDIDATE_ITER / task.relative_to(txn.view.iter)
    v = jsonl.read_json(old / "verdict.json", {}) or {}
    if v.get("verdict") in (None, code_phase.SESSION_FAILED, gate.INFRA, "SCOPE_VIOLATION") or \
            v.get("extras", {}).get("context") != code_phase.task_context(txn.view, kind, rec.id, rec.raw, reading):
        return
    files = {}
    if v.get("verdict") == "OK":
        kept = jsonl.read_json(old / SOURCES, None) or {}
        files = {rel: x["text"] for rel, x in kept.items() if isinstance(x, dict) and _text_sha(str(x.get("text"))) == x.get("sha256")}
        if set(files) != set(nodeid.record_files(kind, rec.id)):
            return
    try:
        for rel, text in files.items():                       # the files first, their directories created: a new record's are not there yet
            (txn.library / rel).parent.mkdir(parents=True, exist_ok=True)
            (txn.library / rel).write_bytes(text.encode("utf-8"))
        shutil.copytree(old, task)
    except OSError as e:
        shutil.rmtree(task, ignore_errors=True)               # never a task directory that looks finished without its files
        print(f"[label_repair] {rec.id}: its earlier coding could not be restored ({e}); coded again")


def take_up_review(txn, earlier: Path | None, ident: str) -> None:
    """The concept review the same repair ran in an earlier candidate on the concept it codes again
    (`candidate.concept_review`'s directory): its saved record enters this candidate, and
    `review.resume_review` adopts its outcome only while its inputs are this review's, else reviews again."""
    if earlier is None:
        return
    name = ident.replace(".", "_")
    old, new = earlier / "review" / name, txn.area / "review" / name
    if old.is_dir() and not new.exists():
        shutil.copytree(old, new)


def judge_report(txn, d: Path, law: str):
    """A label repair's report that a concept the law reaches computes what its contract excludes
    (`dependency_defect.json`), judged on the candidate as every such report is: its form, the
    concept run on its trace, and the concept adjudicator; never shown a
    recording, a trace of one, a label or an Explain report. The report and its ruling's state are
    kept for the law's evidence (`record_report`)."""
    from ..loop import concept_deps, reached_concepts, report_of
    reached = set()
    for r in law_nodes(txn.view, law).values():
        reached |= reached_concepts(txn.view, concept_deps(Node(r)))
    with txn.inside():
        rep = report_of(txn.view, d, reached)
    record_report(txn, law, rep, d)
    return rep


def record_report(txn, law: str | None, rep, task: Path) -> None:
    """What the law's evidence shows of a report on a concept: the stage its execution reached
    (`DependencyReport.execution`), its ruling apart (`upheld`, `dismissed`, `refused` for a report
    refused before any ruling, `not finished` for one still to be judged), and the contract, body and
    dependency version of the concept it names. Every judgment is kept in the law's `report_history`;
    the law's `reports` hold the current state of each report, one row per identity: the active
    repair, the concept, the report's content and the concept's versions. A report judged again
    replaces its row, wherever its candidate; a different counterexample on the same concept, or the
    same one on a changed concept, is a row of its own."""
    from . import review as review_phase
    from .integrate import context_version
    if law is None:
        return
    acc = txn.view.all_concepts().get(rep.concept) or {}
    try:
        with txn.inside():
            deps = context_version(txn.view, "concept", rep.concept, txn.reading, txn.base) if acc else None
    except (ValueError, KeyError):
        deps = None
    try:
        content = review_phase._digest(json.loads((task / "dependency_defect.json").read_text(encoding="utf-8")))
    except (OSError, json.JSONDecodeError):
        content = None
    with RUN_STATE:
        st = txn.run.label_states.setdefault(law, {})
        row = {"concept": rep.concept, "status": rep.status, "execution": rep.execution,
               "ruling": RULING.get(rep.status, "not finished"),
               "contract": review_phase.contract_digest(ConceptRecord(acc)) if acc else None,
               "body": review_phase._digest(acc.get("body_json")) if acc else None, "dependencies": deps,
               "repair": (st.get("active") or {}).get("dir"), "report": content,
               "reasons": list(rep.reasons)[:4], "line": rep.line, "task": str(task), "candidate": txn.id}
        st.setdefault("report_history", []).append(row)        # the law's evidence, whatever the candidate becomes
        current = st.setdefault("reports", [])
        same = next((i for i, r in enumerate(current) if report_identity(r) == report_identity(row)), None)
        if same is None:
            current.append(row)
        else:
            current[same] = row


#: A report's ruling by its status; any other status is a ruling not finished.
RULING = {"upheld": "upheld", "dismissed": "dismissed", "protocol": "refused"}
REPORT_IDENTITY = ("repair", "concept", "report", "contract", "body", "dependencies")


def report_identity(row: dict) -> tuple:
    return tuple(row.get(k) for k in REPORT_IDENTITY)


EXECUTION = {"confirmed": "executed, the concept gives what the report says its contract excludes",
             "not_confirmed": "executed, no disagreement shown", "not_run": "not executed"}


def reports_block(rows: list[dict]) -> str:
    """The current state of each report on a concept the law's evidence shows: its execution, and
    its ruling apart. A refused report has no ruling and puts no obligation on the concept."""
    if not rows:
        return ""
    out = ["", "## Reports on a concept", ""]
    for r in rows:
        ruling = ("report refused, no ruling; the concept takes no obligation from it" if r.get("ruling") == "refused"
                  else f"ruling {r.get('ruling')}")
        out.append(f"- `{r['concept']}`: {EXECUTION.get(r.get('execution'), 'execution unknown')}; {ruling}"
                   f" (contract {str(r['contract'])[:12]}, body {str(r['body'])[:12]}, dependencies {str(r['dependencies'])[:12]})"
                   + (f"; {r['line'][:200]}" if r.get("line") else "") + ("; " + "; ".join(r["reasons"])[:300] if r.get("reasons") else ""))
    return "\n".join(out) + "\n"


#: What each case of the source report means, in the order the block lists them.
SOURCE_CASES = (("iii", "declared observed, yet an entity or relation that should carry it lacks it, or a declaration "
                        "contradicts the entities present"),
                ("i", "declared observed, and the recording holds no entity it applies to (a legally empty list)"),
                ("ii", "declared absent: every read of it is unknown"))


def source_block(run, st: dict) -> str:
    """The source report of the law's plain-labelled recordings its committed check left unknown or
    mismatched, as that check stored it from the run's fixed set (nothing computed again): each
    recording's case iii findings by key, flagged where the atom is one its unknown reasons name, its
    case i and ii counts, or that its report was unreadable. A report for the repair session only; it
    shows no adapter wrong, asks no rule to change, and no status, comparison or coverage reads it."""
    chk = jsonl.read_json(run.dir / st["check"], None) if st.get("check") else None
    rep = (chk or {}).get("source_check") or {}
    rows = [s for s in (chk or {}).get("scored", []) if s.get("label") is not None
            and s.get("status") in ("unknown", "mismatch")]
    if not rep or not rows:
        return ""
    out = ["", "## Source diagnostics (report only)", "",
           "Where the manifest of a recording above that is unknown or a mismatch disagrees with its trace, as the source "
           "check found when the run fixed its comparison set. A finding does not show that the adapter is wrong and puts no "
           "obligation on any rule to change; a recording with no finding is not certified correct. No status, comparison, "
           "coverage or concept contract reads it, and no rule or reading may infer `st.on_way` from geometry (containment "
           "or nearness): it is only the source's record. The cases are kept apart:"]
    out += [f"- case {c}: {what};" for c, what in SOURCE_CASES]
    out.append("- unreadable: the recording's report could not be computed, so nothing is known of its source.")
    per, unreadable = rep.get("per_recording", {}), set(rep.get("unreadable", []))
    for s in rows:
        rid = s["recording_id"]
        out += ["", f"### Recording {label_check.short_id(rid)} (status {s['status']})"]
        if rid in unreadable:
            out.append("- unreadable")
            continue
        r = per.get(rid)
        if r is None:
            out.append("- no source report")
            continue
        tags = [b.get("reason", "").partition(":")[2] for b in s.get("blockers", []) if b.get("reason", "").startswith("absent_atom:")]
        for k in r.get("iii", []):
            lean = k.split(":")[1].replace(".", "_") if ":" in k else ""
            named = lean and any(t == lean or t.startswith(lean + "_") for t in tags)
            out.append(f"- case iii: `{k}`" + (" (its atom is one this recording's unknown reasons name; the entity "
                                               "need not be the one a rule read)" if named else ""))
        if not r.get("iii"):
            out.append("- case iii: none")
        out.append(f"- case i: {r.get('i', 0)} finding(s); case ii: {r.get('ii', 0)} finding(s)")
    return "\n".join(out) + "\n"


#: The run's stored source reports, one per recording of its fixed comparison set, written when the run
#: fixed that set (`label_check.training_context`).
SOURCE_REPORTS = "source_check.json"
#: How much of the recordings that match a repair session is shown: recordings listed one by one (the
#: others counted by label), instants per grounding, groundings per rule, atoms per kind of lack, and
#: recordings named per atom.
MATCHES_SHOWN, INSTANTS_SHOWN, GROUNDINGS_SHOWN, LACKS_SHOWN, NAMED_SHOWN = 12, 3, 2, 12, 4
#: The margins shown per rule of a recording that matches.
MARGINS_SHOWN = 4
#: What the section on the recordings that match asks of a repair, and how to read it.
MATCHING_GOAL = ("The repaired rules must keep every recording that matches now matching and decided, and must not come "
                 "to depend on an atom these recordings lack.")
MATCHING_HOW = ("Each line gives a recording's plain label, the law's verdict, and per rule its verdict with the instants "
                "(milliseconds on the trace's clock) at which a grounding that judges the subject held that verdict; a rule "
                "that never engaged the subject shows none, and an instant marked unknown is one where the rule gives no "
                "verdict already. Where the check has them, the line ends with the margins of each rule's deciding grounding "
                "(per comparison site, over the label window or the whole trace: the deepest violation and where the same "
                "comparison came closest to its bound, or the closest a compliant comparison came to its bound), both sides' values as Core computes them and their difference: "
                "how far a changed value or bound may move before the recording stops matching. No trace, video or "
                "mapping is shown.")
MATCHING_LACKS = ("What the source report finds these recordings lack (a report computed when the run fixed its comparison "
                  "set: it shows no adapter defect and obliges no rule change). Where a rule comes to read an atom a "
                  "recording lacks, that recording's verdict there is unknown:")


def _instants(segments: list, verdict: str) -> list[str]:
    """The stretches of a grounding's segments that held `verdict`, and those unknown with their reasons."""
    out = []
    for g in segments or []:
        a, z, v = g.get("from"), g.get("to"), g.get("verdict")
        at = f"{a} ms" if a == z else f"{a}–{z} ms"
        if v == "unknown":
            out.append(f"unknown at {at} ({', '.join(g.get('reasons') or []) or 'no reason'})")
        elif v == verdict and v != "not_applicable":
            out.append(f"{v} at {at}")
    return out


def _rule_line(rule: str, x: dict) -> str:
    """One rule's verdict on a matching recording, with the instants its groundings held it."""
    verdict = x.get("verdict")
    parts, judged = [], x.get("judged") or []
    for g in judged[:GROUNDINGS_SHOWN]:
        segs = g.get("segments") if g.get("segments") is not None else g.get("timeline")
        got = _instants(segs, verdict)
        if got:
            bind = ", ".join(f"{k}={v}" for k, v in (g.get("binding") or {}).items())
            more = f", +{len(got) - INSTANTS_SHOWN} more" if len(got) > INSTANTS_SHOWN else ""
            parts.append(f"{bind}: {'; '.join(got[:INSTANTS_SHOWN])}{more}")
    if len(judged) > GROUNDINGS_SHOWN:
        parts.append(f"+{len(judged) - GROUNDINGS_SHOWN} more grounding(s)")
    shown = f" ({'; '.join(parts)})" if parts else (" (never engaged the subject)" if verdict == "not_applicable" else "")
    absent = f", reads absent {', '.join(f'`{a}`' for a in x['absent'])}" if x.get("absent") else ""
    return f"{rule} {verdict}{shown}{absent}"


def _margins(entries: list) -> str:
    """The margins of a matched recording's deciding groundings (the check's `margins` of it), at most
    `MARGINS_SHOWN` per rule, each with its rule, kind, instant, both sides and their difference."""
    parts = []
    for e in entries or []:
        if not isinstance(e, dict):
            continue
        for m in [m for m in e.get("margins") or [] if isinstance(m, dict)][:MARGINS_SHOWN]:
            parts.append(f"{e.get('rule')}: {label_check.MARGIN_KINDS.get(m.get('kind'), m.get('kind'))} at {m.get('at_ms')} ms, "
                         f"{(m.get('lhs') or {}).get('text')} {m.get('op')} {(m.get('rhs') or {}).get('text')} "
                         f"(difference {m.get('difference')})")
    return f" — margins: {'; '.join(parts)}" if parts else ""


def _named(rids: list[str], of: int) -> str:
    """The recordings `rids` among `of`, by their short ids (at most `NAMED_SHOWN`), or `all` of them."""
    if len(rids) == of:
        return f"all {of} recording(s)"
    names = ", ".join(label_check.short_id(r) for r in rids[:NAMED_SHOWN])
    return names + (f", +{len(rids) - NAMED_SHOWN} more" if len(rids) > NAMED_SHOWN else "") + f" ({len(rids)} of {of})"


def matching_block(run, st: dict) -> str:
    """The plain-labelled recordings the law's committed check matches, for a repair session to keep:
    the goal (`MATCHING_GOAL`); per recording (at most `MATCHES_SHOWN`, the rest counted by label) its
    label, the law's verdict and each rule's verdict with the instants that decided it, and the margins
    the check kept for it (`_margins`); and, from the
    run's stored source reports (`SOURCE_REPORTS`, nothing computed again), the atoms these recordings'
    source declares absent (case ii) and those it declares observed yet lacks on some entity (case iii),
    atoms lacking on the same recordings on one line (at most `LACKS_SHOWN` lines of each case). Empty
    when the law has no committed check or no match. A derived summary: no trace, video or mapping."""
    chk = jsonl.read_json(run.dir / st["check"], None) if st.get("check") else None
    eligible = [s for s in (chk or {}).get("scored", []) if s.get("label") is not None]
    matches = [s for s in eligible if s.get("status") == "match"]
    if not matches:
        return ""
    out = ["", "## Recordings that match now", "", MATCHING_GOAL, "",
           f"{len(matches)} of the law's {len(eligible)} plain-labelled recording(s) match now. {MATCHING_HOW}"]
    for s in matches[:MATCHES_SHOWN]:
        rules = "; ".join(_rule_line(r, x) for r, x in sorted((s.get("rules") or {}).items()))
        out.append(f"- `{label_check.short_id(s['recording_id'])}`: label {s['label']}, the law's verdict {s['verdict']} — {rules}"
                   + _margins(((chk or {}).get("margins") or {}).get(s["recording_id"])))
    rest = matches[MATCHES_SHOWN:]
    if rest:
        by: dict[str, int] = {}
        for s in rest:
            by[s["label"]] = by.get(s["label"], 0) + 1
        out.append(f"- and {len(rest)} more, each a match: " + ", ".join(f"label {k} {v}" for k, v in sorted(by.items())))
    reports = (jsonl.read_json(run.dir / SOURCE_REPORTS, None) or {}).get("recordings") or {}
    absent: dict[str, set] = {}
    missing: dict[str, set] = {}
    none = []
    for s in matches:
        rid = s["recording_id"]
        rep = reports.get(rid)
        if not rep or rep.get("error"):
            none.append(rid)
            continue
        for f in rep.get("findings", []):
            if f.get("case") == "ii":
                absent.setdefault(f"`{f['atom']}`", set()).add(rid)
            elif f.get("case") == "iii":
                missing.setdefault(f"`{f['atom']}` ({f.get('entity') or 'scene'}: {f.get('check')})", set()).add(rid)
    if absent or missing or none:
        out += ["", MATCHING_LACKS]
        for head, found in (("declared absent by the source (every read unknown)", absent),
                            ("declared observed, yet missing on some entity", missing)):
            groups: dict[tuple, list[str]] = {}
            for what, rids in found.items():
                groups.setdefault(tuple(sorted(rids)), []).append(what)
            ordered = sorted(groups.items(), key=lambda g: (-len(g[0]), sorted(g[1])))
            for rids, whats in ordered[:LACKS_SHOWN]:
                out.append(f"- {head}: {', '.join(sorted(whats))} — {_named(list(rids), len(matches))}")
            if len(ordered) > LACKS_SHOWN:
                out.append(f"- {head}: {sum(len(w) for _r, w in ordered[LACKS_SHOWN:])} more atom(s), each on fewer recordings")
        if none:
            out.append(f"- no source report (nothing is known of their source): {_named(sorted(none), len(matches))}")
    return "\n".join(out) + "\n"


def concept_fix(txn, rep, d: Path, defs: list[dict]) -> tuple[list, list[tuple[str, str]]]:
    """A concept found defective (upheld) repaired inside the same candidate: its repair session,
    shown the upheld counterexample, revises it under its id (body only, the same-id rule holding) and
    the coder writes it; a split or a withdrawal is no repair here (its callers are planned again)."""
    from .plan import run_repair, read_repair
    rec = ConceptRecord(txn.view.all_concepts()[rep.concept])
    users = [r for r in txn.view.all_nodes().values() if rep.concept in Node(r).claimed_concepts()]
    with txn.inside():
        rd = run_repair(txn.view, rec, [f"upheld: {rep.line}"] + list(rep.reasons), d, defs, users)
    r = read_repair(rd, concept=True)
    if r.kind != "revised" or not r.records:
        return [], []
    new = r.records[0].raw
    return [candidate_phase.Change("concept", rep.concept, {**{k: v for k, v in txn.view.all_concepts()[rep.concept].items()
                                                                 if k == "callers"}, **new})], [("concept", rep.concept)]


def replan(run, txn, law: corpus.Law, to_user: list[str], evidence: str, line: str) -> tuple[list, list[tuple[str, str]]]:
    """A law planned again inside the candidate: a plan session over the law alone, shown `evidence`
    (`replan_evidence`, what the repair that withdrew it was shown) and the plan rules of that repair's
    `line`, its new cut and every node (and
    new concept), the law's old nodes the plan does not keep withdrawn; every record of the plan is
    the coder's. What the plan writes for the operator joins `to_user`, once per note."""
    from .feedback import deliver_operator_notes
    from .plan import operator_notes, run_plan
    with txn.inside():                                 # its validator, run from the session, reads the candidate
        txn.write_scope()
        plan_dir = run_plan(txn.view, [law], tag=f"label-{law.id}", evidence=evidence, line=line)
    deliver_operator_notes(run, to_user, operator_notes(plan_dir))
    nodes = [n for n in blueprint.load(plan_dir / "blueprint.jsonl") if n.raw.get("law_refs", [None])[0] == law.id]
    if not nodes:
        raise ValueError(f"the plan of `{law.id}` written in the candidate has no node: a law's duties are never withdrawn by a re-plan")
    concepts = [c for c in blueprint.load_concepts(plan_dir / "blueprint.jsonl") if c.id not in txn.view.all_concepts()]
    old = set(law_nodes(txn.view, law.id))
    changes = [candidate_phase.Change("concept", c.id, c.raw) for c in concepts]
    changes += [candidate_phase.Change("node", n.id, catalogued(txn, n.raw)) for n in nodes]
    changes += [candidate_phase.Change("node", i, None) for i in sorted(old - {n.id for n in nodes})]
    return changes, [("concept", c.id) for c in concepts] + [("node", n.id) for n in nodes]


# ---------------------------------------------------------------------------------------------
# One repair, and the repairs of an iteration
# ---------------------------------------------------------------------------------------------
def awaiting(run, ledger) -> list[str]:
    """The planned laws with a repair to make now (`review_repair.repairable`: a law with a repair line,
    `review_repair.line_of`), in ledger order; a law whose active repair waits on a law not yet accepted (`waits_on`)
    is not one until that law is, and a law outside the active stage's scope is not one in that stage."""
    from ..loop import label_scope
    scope = label_scope(run)
    return [law for law in ledger.entries if awaits(run, ledger, law, scope)]


def awaits(run, ledger, law: str, scope) -> bool:
    """Whether `law` has a repair to make now (`awaiting`), under the active stage's `scope` (`loop.label_scope`)."""
    from ..loop import in_scope
    from . import review_repair
    return (ledger.entries[law].state == "planned" and in_scope(scope, law) and not waits_on(run, ledger, law)
            and review_repair.repairable(run, ledger, law))


def used(run) -> int:
    return sum(int(st.get("repairs", 0)) for st in run.label_states.values())


def granted(st: dict) -> int:
    """The attempts the operator gave back to a law (`grants`, each `{n, by, authorization, evidence,
    at}`): the sum of their `n`. A grant raises that law's own attempt limit and the run's repair count
    limit by its `n` (`budget`), so it takes nothing from another law; it changes no count, no attempt
    row and no dollar cap. A grant without a positive whole `n` and an authorization stops the run."""
    total = 0
    for g in st.get("grants") or []:
        n = g.get("n") if isinstance(g, dict) else None
        if not isinstance(n, int) or isinstance(n, bool) or n < 1 or not str(g.get("authorization") or "").strip():
            raise ValueError(f"a label state's grant {g!r} is not a positive whole `n` with an `authorization`")
        total += n
    return total


def budget(run, opts=None) -> int:
    """The run's repair count limit: `--label_repair_budget` (of the launch's `opts`, the run's by
    default) and every attempt the operator gave back to a law (`granted`)."""
    return int((opts or run.opts).label_repair_budget) + sum(granted(st) for st in run.label_states.values())


#: The label-state fields that count a law's repairs and record each repair session that ended, with
#: the attempts the operator gave back: a new check or route of the law keeps them (`loop.label_state`),
#: and a commit never sets another law's.
COUNTS = ("repairs", "sessions", "attempts", "grants")
#: The results that end a repair as one of the law's attempts (a commit is one as well).
COUNTED = ("rolled_back", "refused", "requested", "gap", "dependency_report", "dispute")


def attempt_row(run, st: dict, result: str, counted: bool, kept: bool = False, candidate: str | None = None) -> dict:
    """The row of the law's attempt record (`attempts`) for its active repair session ending now: the
    session's number and directory, its iteration and candidate, what became of it, whether it counted
    against the law's attempts and whether it was kept, how it ended in words where the repair stated it
    (`last_outcome`), and why an earlier pass of it stopped unfinished."""
    act = st.get("active") or {}
    return {"session": int(st.get("sessions", 0)) + 1, "dir": act.get("dir"), "iteration": run.iteration, "candidate": candidate,
            "result": result, "counted": counted, "kept": kept, **({"outcome": st["last_outcome"]} if st.get("last_outcome") else {}),
            **({"interrupted": act["interrupted"]} if act.get("interrupted") else {})}


def session_ended(run, st: dict, result: str, counted: bool, candidate: str | None = None) -> None:
    """The law's active repair session ended without a commit: its row appended to the law's attempt
    record, its count of sessions advanced (the next repair is asked in a new directory and is never given
    this one's directory, but is shown what it changed and how it ended, `attempts_block`), the attempt
    counted when `counted`, and the active repair removed."""
    st["attempts"] = list(st.get("attempts") or []) + [attempt_row(run, st, result, counted, candidate=candidate)]
    st["sessions"] = int(st.get("sessions", 0)) + 1
    if counted:
        st["repairs"] = int(st.get("repairs", 0)) + 1
    st.pop("active", None)


def interrupted(run, law: str, txn, e: BaseException, save) -> None:
    """A repair stopped by an exception no outcome names (a defect, a stop): nothing of it is counted or
    decided; its active repair, with its directory, its candidate and why it stopped, is saved with the
    law's counts as they stand, so a resume takes it up from its session's answer. Past a commit point the
    commit's own snapshot holds the repair, and nothing is saved over it; with repairs running at once,
    only its own candidate's commit point counts."""
    with RUN_STATE:
        pending = candidate_phase.pending()
        if (txn is not None and txn.status in ("committing", "committed")) or \
                (pending is not None and (parallel_of(run) is None or (jsonl.read_json(pending, {}) or {}).get("candidate") == getattr(txn, "id", None))):
            return
        act = (run.label_states.get(law) or {}).get("active")
        if act:
            act["interrupted"] = {"error": f"{type(e).__name__}: {str(e)[:300]}", "candidate": txn.id if txn is not None else None,
                                  "stage": act.get("stage")}
        try:
            save()
        except Exception as err:                          # the stop is what propagates; the snapshot keeps its last commit
            print(f"[label_repair] `{law}`: its unfinished repair could not be saved ({err})")


class Unavailable(RuntimeError):
    """A part of a repair that did not run (a session, the planner, a coder, a toolchain): nothing of
    the law is judged and nothing is charged; the repair's directory is kept, so its session's answer
    is taken up again, not asked for again. `review_only` marks a part that is only the rule
    reviewer's re-check, whose own retries and holds bound it (`behaviour_review.hold_reason`)."""

    def __init__(self, message: str, review_only: bool = False):
        super().__init__(message)
        self.review_only = review_only


def unavailable_checks(results) -> Unavailable:
    """The `Unavailable` of a candidate's checks some of which did not run: review-only when every one
    that did not run is the spec reviewer's re-check (`review_non_regression`)."""
    down = [r for r in results if r.status == "unavailable"]
    return Unavailable("; ".join(f"{r.check} {r.subject}: {(r.details or [''])[0]}" for r in down)[:400],
                       review_only=all(r.check == "review_non_regression" for r in down))


class Waiting(RuntimeError):
    """A change that composes a node not usable for building it yet (`candidate.unavailable_compositions`:
    not yet published, its law planned again or held for the operator): no coder runs, nothing is
    charged, and the repair stays active, taken up again from its session's answer once every node it
    waits on is usable."""

    def __init__(self, waits: dict[str, dict[str, str]]):
        super().__init__("; ".join(f"`{i}` composes " + ", ".join(f"`{d}` ({c})" for d, c in sorted(ds.items())) for i, ds in waits.items())
                         + ", not usable for building yet")
        self.nodes = sorted({d for ds in waits.values() for d in ds})


class Stale(RuntimeError):
    """A saved answer whose composition was valid when it was written, made unusable since by another
    commit (its provider superseded, missing or fenced): the answer is set aside and a new session is
    asked, nothing charged."""


def wait_states(run, ledger, law: str) -> dict[str, str]:
    """Each law whose node a law's active repair waits on (`Waiting`, by node) and which is still not
    usable for building it (`Availability.code`), with that law's ledger state: `planned` (a pending
    law, its node not yet published or judged) or a state only the operator ends (`blocked`, `failed`)."""
    from ..store.state import Availability, USABLE
    w = (run.label_states.get(law, {}).get("active") or {}).get("waits") or []
    if not w:
        return {}
    av, out = Availability(run, entries=ledger.entries), {}
    for d in w:
        if av.code(d, law) == USABLE:
            continue
        rec = run.all_nodes().get(d)
        owner = Node(rec).law if rec else nodeid.law_of(d)[0]
        if owner in ledger.entries:
            out[owner] = ledger.entries[owner].state
    return out


def waits_on(run, ledger, law: str) -> list[str]:
    """The laws whose nodes a law's active repair waits on (`Waiting`) and which are still not usable."""
    return list(wait_states(run, ledger, law))


class OutOfScope(RuntimeError):
    """A session in the candidate went out of scope: a coder's `SCOPE_VIOLATION` (`idents`, the records
    it coded), or a production tree moved after a session (`production_watch`; `where`, that session's
    directory). Never the repair's defect: the candidate is rolled back unpublished and no label repair
    is counted (`scope_failure`)."""

    def __init__(self, idents: list[str], where: Path | None = None):
        super().__init__(f"a session of the candidate went out of scope ({idents}{f', in {where}' if where else ''})")
        self.idents, self.where = list(idents), where


def scope_failure(run, ledger, law: str, txn, idents: list[str], to_user: list[str]) -> str:
    """A candidate rolled back out of scope (`OutOfScope`), recorded in the production run: one count
    in the ledger entry of the law whose repair opened it, under that law (`Ledger.scope_violation`),
    whichever session went out of scope (a coder, a planner, a concept repair, a judge: `idents` name
    it in the notes and the evidence only), once per candidate (the active repair keeps the candidate it
    counted, saved with the ledger in the same snapshot, so a restart neither loses nor repeats it); and
    a production tree the candidate's sessions changed recorded for the run's dirty pause
    (`production_stray`; scheduling was drained, so only they could move it), which the rollback,
    discarding only the copy, never lifts. Returns `scope_budget` when the law reached `SCOPE_BOUND`
    (held for the operator), else `scope` (the repair waits for its next pass)."""
    from ..store.ledger import SCOPE_BOUND
    act = run.label_states[law].setdefault("active", {})
    if act.get("scope_candidate") != txn.id:
        act["scope_candidate"] = txn.id
        ledger.scope_violation(law, law)
    if parallel_of(run) is None:
        production_stray(run, law, txn, to_user)
    n = ledger.entries[law].scope_violations.get(law, 0)
    if n >= SCOPE_BOUND:
        why = (f"scope_budget: sessions of its label repair went out of scope {n} times (last: {idents}); "
               "this says nothing of the repair")
        ledger.block(law, [f"decision:{law}"], [why])
        to_user.append(f"`{law}` held for you, no label repair counted: {why} (python -m harness reopen {run.opts.run_id} --laws {law} "
                       "clears the count; it does not lift a pause on files left changed)")
        return "scope_budget"
    to_user.append(f"`{law}`: a session of its label repair went out of scope ({idents}); the candidate was rolled back "
                   "unpublished, no label repair counted; the repair is taken up again on a later pass")
    return "scope"


_WATCH: ContextVar[tuple | None] = ContextVar("production_watch", default=None)
_WATCHING: dict = {"n": 0, "real": None}
_WATCH_LOCK = threading.Lock()


@contextmanager
def production_watch(txn, law: str):
    """Every session the candidate runs (a label repair session and its re-ask, a plan, a concept
    repair, a coder, a judge) is followed, before its output is read and before anything else starts,
    by a check of the production tree (`production_moved`). A moved tree raises `OutOfScope`: later
    sessions would read what the session changed, and the candidate never publishing does not undo
    that. The session's spend and records stay as it left them.
    It assumes what a candidate already requires: scheduling paused and every task that may write the
    production tree drained (refused otherwise, `NotDrained`). `session.run` is replaced while any
    candidate is watched, and each call is checked for the candidate of its own thread's context, so
    repairs running beside one another each watch their own. The original is restored once the last
    watch ends, however it ends, and a session that raises is checked all the same."""
    why = txn.scheduling.drained()
    if why:
        raise candidate_phase.NotDrained("a candidate's sessions are watched only while scheduling is paused and drained: " + "; ".join(why))
    with _WATCH_LOCK:
        if _WATCHING["n"] == 0:
            _WATCHING["real"] = session.run
            session.run = _watched
        _WATCHING["n"] += 1
    token = _WATCH.set((txn, law))
    try:
        yield
    finally:
        _WATCH.reset(token)
        with _WATCH_LOCK:
            _WATCHING["n"] -= 1
            if _WATCHING["n"] == 0:
                session.run, _WATCHING["real"] = _WATCHING["real"], None


def _watched(*a, **k):
    real, watch = _WATCHING["real"], _WATCH.get()
    if watch is None:
        return real(*a, **k)
    txn, law = watch
    where = Path(k.get("out_dir") or k.get("cwd") or ".")
    try:
        out = real(*a, **k)
    except BaseException as e:
        if production_moved(txn):
            raise OutOfScope([law], where) from e
        raise
    if production_moved(txn):
        raise OutOfScope([law], where)
    return out


def production_stray(run, law: str, txn, to_user: list[str]) -> bool:
    """Whether a session of candidate `txn` changed the production tree, by the commit's own check
    (`production_baseline`'s tree hash against the one the candidate opened on); when it did, every
    production file changed is named against the per-file digest the candidate kept
    (`PRODUCTION_DIGEST`) and written as a scope violation of the run (`baseline.json` that digest,
    `stray` the files), so the run's dirty-library pause holds until each is restored. A moved tree
    that cannot be named (no digest kept, or none of its files differs) is written as the whole tree
    (`code.WHOLE_TREE`, the recorded hash), which pauses until the operator restores the whole
    production tree to that hash. Written once per candidate."""
    if candidate_phase.production_baseline(run).get("tree") == txn.baseline.get("tree"):
        return False
    from .code import WHOLE_TREE
    d = run.iter / "code" / f"candidate__{txn.id}"
    if (d / "verdict.json").exists():
        return True
    before = jsonl.read_json(txn.area / candidate_phase.PRODUCTION_DIGEST, None)
    now = gate.repo_digest(paths.LIBRARY.parent)
    stray = sorted(k for k in set(before) | set(now) if before.get(k) != now.get(k)) if isinstance(before, dict) else []
    if not stray:                                     # moved, and no file to name: the whole tree, at its recorded hash
        before, stray = {WHOLE_TREE: txn.baseline.get("tree")}, [WHOLE_TREE]
    write_stray(d, before, stray, f"a session of candidate {txn.id}", to_user, f"`{law}`: ")
    return True


def write_stray(d: Path, before: dict, stray: list[str], who: str, to_user: list[str], prefix: str = "") -> None:
    """A production tree a session changed, written as a scope violation of the run (`baseline.json`
    the digests to restore, `stray` the files), so the run's dirty-library pause holds until each is restored."""
    from .code import WHOLE_TREE
    d.mkdir(parents=True, exist_ok=True)
    jsonl.write_atomic(d / "baseline.json", json.dumps(before))
    jsonl.write_atomic(d / "verdict.json", json.dumps({"verdict": "SCOPE_VIOLATION", "details": [
        f"{who} changed the production tree: {stray[:8]}"], "extras": {"stray": stray}}))
    to_user.append(f"{prefix}{who} changed the production tree ({stray[:8]}); "
                   f"restore those files to the digests in {d / 'baseline.json'} (for {WHOLE_TREE!r}: the whole tree to "
                   "that hash): no coding session starts until they are")


class Pending(RuntimeError):
    """A coder's report on a concept that the adjudication has not decided (`review.NOT_JUDGED`): the
    candidate is not published, nothing is charged, and the repair is taken up again from its coding."""


def repair_law(run, ledger, training, law: corpus.Law, defs: list[dict], onto, gap_ledger, gaps_filed: list, to_user: list[str],
               prog: dict | None = None, persist=None, par: Parallel | None = None) -> str:
    """One label repair of `law` (see the module's description). `prog` is the loop's progress of the
    iteration (`to_user` and `gaps_filed` its own lists): a kept repair commits it, with the lines it
    says, in the same snapshot as its state. `persist` saves the run's snapshot: the active repair is
    saved before its session is launched and when its coding starts, and a repair stopped by an
    exception no outcome names, in its candidate or in its filings after it (`_settle`), is saved
    unfinished (`interrupted`) before the exception goes on (a committed one's requests stay recorded in
    its commit's snapshot, filed by the next launch: `file_unfiled`); the
    caller saves each ended repair (`run_repairs`). Returns what became of it:
    `committed` (the law routed again, and every other law the repair checked again), `rolled_back`,
    `requested`, `gap`, `dependency_report` (a report on a concept, judged; when its ruling, or that
    of a coder's report, is not finished, the repair stays active and is taken up again without a new
    session), `refused` (an unreadable output), `unavailable` (a part did not run; nothing charged),
    `review_unavailable` (only the spec reviewer's re-check did not run; nothing charged),
    `waiting` (a change composes a node of a law not yet accepted; nothing charged, `Waiting`), and,
    on the joint and review lines (`review_repair.line_of`), `dispute` (the session disputed a review
    finding: the law is held for the operator). A law with no repair line is refused (`ValueError`)
    before anything opens. A candidate whose review leaves an old finding's target
    pending or uncovered is `rolled_back` like any other: one attempt counted, and the targets not
    confirmed, with why, kept in its `last_repair` (`coverage`) and shown to the next session.
    Under `review: required` the review side re-reviews, on every line, the target and every law it
    reaches that holds a review credential or a finding result (`review_repair.review_check`), and a
    regression there fails the candidate. On the label line the label hook judges the target's goal
    and the candidate is kept on it; on the joint line the label hook keeps every law's label results
    with no goal of its own and a candidate that passes both is kept only by `review_repair.keep`; on
    the review line the target's labels, where it has training data, and every reached law's are kept
    with no goal, and the candidate is kept only by `review_repair.keep`.
    Every production write holds the commit token (`TOKEN`): the candidate's opening, its publication
    (`_publish`) and its settlement with what follows a commit. With `par` (the repairs of several laws
    running at once) a kept candidate may also end `superseded` (`_publish`: nothing charged, its law
    asked again in the same pass), its lines are said under the token, after the commits before it, and
    a production file no repair accounts for halts every repair (`Halted`).
    Every way out closes or rolls back its candidate."""
    from contextlib import ExitStack
    from types import SimpleNamespace
    from .candidate import SCHEDULING, Candidate, ChangeRefused, CommitRefused, concept_review
    from . import behaviour_review, review_repair, training_data
    from ..store import owner
    st = run.label_states[law.id]
    with RUN_STATE:
        (st.get("active") or {}).pop("waits", None)
    run.law_entries = ledger.entries                    # the transaction copies the caller's live ledger
    repairs = int(st.get("repairs", 0))
    line = review_repair.line_of(run, ledger, law.id)
    if line is None:
        raise ValueError(f"`{law.id}` has no repair line: its review stands on no finding and its labels on no evidence to repair")
    box: dict = {}

    def checks_for(k: int = 0):
        """The candidate's hooks and keep rule against what is established now: when it opens (`k` 0),
        or at its commit's `k`-th re-verification on a newer production, under its own review initiator
        round, the target keeping the plan the candidate gave it."""
        prior = label_check.committed_checks(run.dir, run.label_states)
        plans = {e.law: list(e.nodes) for e in ledger.entries.values()}      # every law's authoritative final plan
        if k:
            plans[law.id] = list(box["plans"][law.id])
        now = run.label_states[law.id]
        lgoal = label_check.goal_for(now["outcome"]) if line == "label" or now.get("outcome") in ("mismatch", "undecided") else None
        if line == "label":
            hook = label_check.label_hook(training, prior, plans, target=law.id, goal=lgoal)
        elif line == "joint":                           # the label side's progress is judged with the review's (`keep`)
            hook = label_check.label_hook(training, prior, plans, target=law.id, goal=None)
        else:                                           # no label goal; the target, with training data, and every law it reaches keep their labels
            hook = label_check.label_hook(training, prior, plans, target=law.id if training_data.has_training_data(run.dir, law.id) else None,
                                          goal=None)
        hooks, record = (concept_review, hook), {}
        if behaviour_review.required(run):              # every line keeps the review results of the target and of each law it reaches
            first = review_repair.initiator(law.id, line, repairs + 1)
            hooks += (review_repair.review_check(run, ledger, plans, law.id, review_repair.review_of(run, ledger, law.id).get("row")
                                                 if line != "label" else None, first + (f":r{k}" if k else ""), record,
                                                 adopt=tuple([first] + [f"{first}:r{j}" for j in range(1, k)] if k else ())),)

        def keeps(txn) -> tuple[bool, str]:
            cmp = (label_check.compare(prior.get(law.id), txn.label_checks[law.id], lgoal, training.data_side)
                   if line == "joint" and lgoal and law.id in txn.label_checks else None)
            return review_repair.keep(line, record, cmp)
        return SimpleNamespace(hooks=hooks, keeps=None if line == "label" else keeps, plans=plans, record=record)
    checks = box["checks"] = checks_for()
    box["plans"] = checks.plans
    row = review_repair.review_of(run, ledger, law.id).get("row") if line != "label" else None
    lines = to_user if par is None else []              # with repairs at once, said under the token in commit order
    out, gaps, notes, result, stopped = Output(), [], [], "", None
    scoped, where, section, held = None, None, ExitStack(), []

    def save() -> None:
        if persist is not None:
            with RUN_STATE:
                persist()

    def take() -> None:
        TOKEN.acquire()
        held.append(1)
        if par is not None:                             # what it writes is expected; any other production change halts the repairs
            section.enter_context(par.writing(box["txn"].write_set))
            par.check()

    def flush() -> None:
        if par is not None:
            with RUN_STATE:
                to_user.extend(lines); lines.clear()

    def give() -> None:
        try:
            section.close()
        finally:
            flush()
            held.pop()
            TOKEN.release()
    try:
        with SCHEDULING.pause(timeout=600):
            # a label or joint repair in training may change any parameter value (`Candidate.tunes`); a review repair never does
            with TOKEN:
                txn = box["txn"] = Candidate.open(run, hooks=checks.hooks, tunable=line in ("label", "joint"),
                                                  slots=1 if par is None else par.workers + 1)
            box["after"] = len(par.written) if par is not None else 0
            box["evidence"] = (st.get("check_sha"), ((run.review_states.get(law.id) or {}).get("last") or {}).get("row"))
            try:
                try:
                    training.bind(txn)
                except ValueError as e:                       # the harness's own versions, not the repair: nothing to charge
                    raise Unavailable(f"its candidate could not be bound to the run's label versions: {e}") from e
                with owner.working_in(txn.id), production_watch(txn, law.id):
                    result = _repair(run, txn, law, defs, onto, repairs, checks.plans, out, gaps, notes, lines,
                                     line=line, row=row, keeps=checks.keeps, save=save)
                    if result == "kept":
                        take()
                        result = _publish(run, ledger, training, law, line, box, checks_for, out, notes, lines, to_user, prog, par)
            except Waiting as e:
                result = "waiting"
                with RUN_STATE:
                    run.label_states[law.id]["active"]["waits"] = e.nodes
                lines.append(f"`{law.id}`: its label repair waits: {e}; no coder ran, nothing charged, taken up again once they are usable")
            except Stale as e:
                result = "stale"
                with RUN_STATE:
                    session_ended(run, run.label_states[law.id], "stale", counted=False, candidate=box["txn"].id)
                lines.append(f"`{law.id}`: its label repair's saved answer no longer holds ({str(e)[:240]}); set aside, a new session is "
                             "asked, nothing charged")
            except OutOfScope as e:
                result, scoped, where = "scope", e.idents, e.where
            except Pending as e:
                result = "pending"
                lines.append(f"`{law.id}`: {e}; its candidate is not published, the repair is taken up again, nothing charged")
            except (session.SessionUnavailable, Unavailable) as e:
                result = "review_unavailable" if getattr(e, "review_only", False) else "unavailable"
                lines.append(f"`{law.id}`: part of its label repair did not run ({str(e)[:240]}); the law waits, nothing charged")
            except (ChangeRefused, CommitRefused, DiffRefused, ValueError) as e:
                result = "rolled_back"
                with RUN_STATE:
                    st["last_outcome"] = f"refused: {str(e)[:300]}"
                lines.append(f"`{law.id}`: label repair refused ({str(e)[:240]}); the law awaits its next repair")
            except BaseException as e:                        # no outcome: the repair is saved unfinished once its candidate ends
                stopped = e
                raise
            finally:
                for t in {id(x): x for x in (txn, box["txn"])}.values():
                    if t.status == "open":                    # no way out leaves a candidate open
                        (t.rollback if t.changed else t.close)(f"the repair ended: {result or 'stopped'}")
                if stopped is not None:
                    flush()                                   # what it said is saved with it
                    interrupted(run, law.id, box["txn"], stopped, save)
        try:
            if not held:
                take()
            with RUN_STATE:
                result = _settle(run, ledger, box["txn"], law, out, gaps, box["checks"].record, result, scoped, where, gap_ledger, gaps_filed, lines)
                if par is not None:
                    if result == "committed":
                        after_commit(run, ledger, law.id, lines)
                    par.written.append(law.id)
                    flush()
                    save()
            return result
        except BaseException as e:                            # its filings are not done: the repair stays unfinished, taken up again
            flush()
            interrupted(run, law.id, box["txn"], e, save)
            raise
    finally:                                              # the token is never left held, however the repair ends
        if held:
            give()


def after_commit(run, ledger, law: str, to_user: list[str]) -> None:
    """What follows a committed repair, before any other: the aggregate view rewritten from the records
    it changed, and, under `review: required`, the target routed again if it has no training data
    (`review_repair.route_without_data`)."""
    from .aggregate import write_current_view
    from . import review_repair
    write_current_view(run, closure=True)
    review_repair.route_without_data(run, ledger, to_user, laws=[law])


def _publish(run, ledger, training, law, line: str, box: dict, checks_for, out: Output, notes: list, to_user: list[str],
             shared: list[str], prog: dict | None, par: Parallel | None) -> str:
    """A kept candidate (`box["txn"]`) published, under the commit token: committed (`_commit`) on the
    production it opened on, which is always the case one repair at a time. With repairs running at
    once, on a production another commit has moved since it opened:
    - one that rewrote what production rewrote since (`Candidate.conflicts`), or whose change set
      production no longer admits, is `superseded`: rolled back, nothing charged;
    - any other is re-opened on production as it is now with the same change set (`Candidate.reopen`)
      and verified there against the results established now (`checks_for`, the next round), its
      gate verdicts, label checks, review answers and concept reviews reused where their inputs are
      unchanged, and kept by the same rule; it is then committed, or rolled back as a counted attempt
      (`superseded` instead when the target's own established label check or review row changed
      since it opened, so the session answered evidence that is no longer the law's).
    Every supersession and re-verification is said with its reason."""
    from .candidate import ChangeRefused, unavailable_compositions
    from ..store import owner
    from ..store.state import FENCED, MISSING, SUPERSEDED, base_code
    txn = box["txn"]
    reopened = ""
    if par is not None and txn.moved():
        after = "the repair of " + (", ".join(f"`{x}`" for x in par.written[box["after"]:]) or "another law")
        clash = txn.conflicts()
        if clash:
            txn.rollback(f"superseded: production rewrote {clash[:6]} since it opened")
            to_user.append(f"`{law.id}`: its kept candidate {txn.id} is superseded on production as {after} left it: both rewrote "
                           f"{', '.join(clash[:4])}; not counted, its law is asked again in this pass")
            return "superseded"
        k = box["round"] = box.get("round", 0) + 1
        checks = checks_for(k)
        try:
            new = txn.reopen(checks.hooks, slots=par.workers + 1)
        except ChangeRefused as e:
            txn.rollback(f"superseded: its change set is refused on production now ({str(e)[:300]})")
            to_user.append(f"`{law.id}`: its kept candidate {txn.id} is superseded on production as {after} left it: production refuses "
                           f"its change set there ({str(e)[:200]}); not counted, its law is asked again in this pass")
            return "superseded"
        box["txn"], box["checks"] = new, checks
        with owner.working_in(new.id):
            training.bind(new)
            unusable = unavailable_compositions(new.view, [i for i, kind in new.changed.items() if kind == "node"], gated=set(new.changed))
            if any(base_code(c) in (FENCED, MISSING, SUPERSEDED) for ds in unusable.values() for c in ds.values()):
                to_user.append(f"`{law.id}`: its kept candidate {txn.id} is superseded on production as {after} left it: a record it composes "
                               f"is no longer usable ({unusable}); not counted, its law is asked again in this pass")
                return "superseded"
            if unusable:
                raise Waiting(unusable)
            results = new.verify()
        txn.rollback(f"re-opened as candidate {new.id} on production as {after} left it")
        if any(r.status == "unavailable" for r in results):
            raise unavailable_checks(results)
        reused = lambda check: sum(r.check == check and any("reused from candidate" in str(d) for d in r.details) for r in results)
        said = (f"re-verified as candidate {new.id} on production as {after} left it (gate verdicts reused "
                f"{reused('gate')} of {sum(r.check == 'gate' for r in results)}, label checks reused {reused('label_non_regression')} of "
                f"{sum(r.check == 'label_non_regression' for r in results)})")
        st = run.label_states[law.id]
        failed = _judge(run, new, law.id, results, checks.keeps, notes, to_user)
        if failed:
            now = (st.get("check_sha"), ((run.review_states.get(law.id) or {}).get("last") or {}).get("row"))
            if now != box["evidence"]:
                to_user.append(f"`{law.id}`: its kept candidate {txn.id}, {said}, failed there, and its own established label check or "
                               "review changed since it opened: superseded, not counted, its law is asked again in this pass")
                return "superseded"
            to_user.append(f"`{law.id}`: its kept candidate {txn.id} was {said} and failed there")
            return failed
        txn, reopened = new, said
    with RUN_STATE:
        return _commit(run, ledger, txn, law, box["checks"].plans, out, notes, to_user, shared, prog, line, par, reopened)


def failure_line(row: dict) -> str:
    """One thing a candidate did not pass, as the operator and the law's state are told it: a check's
    result, or a coder's own verdict with its diagnosis (`coder_failures`)."""
    first = (row.get("details") or [""])[0]
    if row.get("check") == "coder":
        return f"coder {row['subject']}: {row['status']} ({first}); its diagnosis: {row.get('diagnosis', '')}"
    return f"{row['check']} {row['subject']}: {row['status']} ({first})"


def _judge(run, txn, law: str, results: list, keeps, notes: list, to_user: list[str], coders: list[dict] = ()) -> str | None:
    """`rolled_back` (the candidate rolled back, what it did not pass kept for the law's next repair)
    unless every check passed and, on the joint and review lines, the keep rule (`keeps`) keeps it;
    None when it is kept. A coder whose own gate refused what it wrote (`coders`, `coder_failures`)
    had its record's files put back as they were before it started (`code._restore`), so the
    candidate's gate on that record judged the revised record against that earlier Lean: the coder's
    verdict and diagnosis are reported in that result's place, first."""
    st = run.label_states[law]
    restored = {c["subject"] for c in coders}
    if not all(r.status == "pass" for r in results):
        rows = list(coders) + [{"check": r.check, "subject": r.subject, "status": r.status, "details": [str(x)[:400] for x in r.details[:3]]}
                               for r in results if r.status != "pass" and not (r.check == "gate" and r.subject in restored)]
        bad = [failure_line(x) for x in rows]
        txn.rollback("; ".join(bad[:4]))
        with RUN_STATE:
            st["last_outcome"] = "rolled back: " + "; ".join(bad[:3])
            st["last_failed"] = rows[:12]
        to_user.append(f"`{law}`: label repair rolled back ({'; '.join(bad[:2])}); the law awaits its next repair")
        return "rolled_back"
    if coders:                                       # the earlier Lean passed with the revised record: what the coder found is said
        notes += [f"{failure_line(c)}; the Lean put back for its record passed the gate" for c in coders]
    if keeps is not None:                            # joint and review lines: kept only when one side improved
        ok, why = keeps(txn)
        if not ok:
            txn.rollback(why[:400])
            with RUN_STATE:
                st["last_outcome"] = f"rolled back: {why[:300]}"
                st["last_failed"] = list(coders) + [{"check": "repair_progress", "subject": law, "status": "fail", "details": [why[:400]]}]
            to_user.append(f"`{law}`: repair rolled back ({why[:240]}); the law awaits its next repair")
            return "rolled_back"
        notes.append(f"kept: {why[:300]}")
    return None


def _settle(run, ledger, txn, law, out: Output, gaps: list, record: dict, result: str, scoped, where, gap_ledger, gaps_filed: list,
            to_user: list[str]) -> str:
    """What becomes of a repair once its candidate is closed: a scope outcome routed; the change
    requests and gaps it asked for filed (each filing finds a repeat of itself); then the ledger blocks
    they and a dispute call for, and the session ended and counted. Nothing of the law's state changes
    before its filings are done, so an exception among them leaves the repair as unfinished as before.
    A committed repair is ended and counted by its commit, whose snapshot also holds the requests it
    asked for (`unfiled_requests`), removed here once they are filed: an exception among them leaves
    them recorded, and the next launch files them (`file_unfiled`)."""
    from . import review_repair
    st = run.label_states[law.id]
    if result not in ("scope", "committed") and parallel_of(run) is None and production_stray(run, law.id, txn, to_user):
        # a production tree moved under a candidate that did not commit (the commit's own refusal among them): a scope
        # outcome, never the repair's (with repairs at once, a production change no repair accounts for halts them all)
        result, scoped, where = "scope", [law.id], None
        st.pop("last_outcome", None); st.pop("last_failed", None); st.pop("last_coders", None)
    if result == "scope":                                # after the rollback, in the production run
        gaps.clear(); out.requests = []                  # nothing a candidate that went out of scope asked for is filed
        result = scope_failure(run, ledger, law.id, txn, scoped, to_user)
        act = st.get("active") or {}
        if result == "scope" and where is not None and act.get("dir") and Path(where).resolve() == (run.dir / act["dir"]).resolve():
            # the repair session itself went out of scope: its answer is kept on disk, never read again; a new one is asked
            session_ended(run, st, "scope", counted=False, candidate=txn.id)
    file_requests(run, law.id, out.requests, to_user)
    st.pop("unfiled_requests", None)                     # a committed repair's requests, recorded in its commit, are filed
    from ..loop import _file_gap
    filed = []
    for w in gaps:
        n = Node(txn.view.all_nodes().get(w["node_id"]) or {"node_id": w["node_id"], "law_refs": [law.id]})
        span = w["withdraw"].get("span")
        gid, _decided = _file_gap(gap_ledger, {**validate_a.withdrawal_gap(w["withdraw"]), "span_text": n.spans().get(span, {}).get("text", ""),
                                               "law_refs": [law.id], "node_id": n.id}, run.opts.run_id, run.iteration, gaps_filed)
        filed.append((gid, span, w))
    if result == "requested":
        ledger.block(law.id, [f"decision:{law.id}"], [f"label repair filed change request(s): {[r['object'] for r in out.requests]}"])
    for gid, span, w in filed:
        ledger.block(law.id, [gid], [f"label repair withdrew span {span}: {w['withdraw'].get('missing', '')}"])
    coverage = review_repair.coverage_evidence(record.get("progress")) if result == "rolled_back" else None
    if result == "dispute":
        st["dispute"] = {**out.dispute.to_dict(), "iteration": run.iteration, "label": review_repair.label_context(run, law.id)}
        st["last_outcome"] = f"dispute of finding {out.dispute.finding} ({out.dispute.kind})"
        ledger.block(law.id, [f"decision:{law.id}"], [f"its repair disputes review finding {out.dispute.finding} ({out.dispute.kind}): "
                                                      f"{out.dispute.why[:200]}"])
        to_user.append(f"`{law.id}`: its repair disputes review finding {out.dispute.finding} ({out.dispute.kind}); held for you")
    if result == "superseded":                           # another commit made the kept candidate's change set stale: nothing of it stands
        st.pop("last_outcome", None); st.pop("last_failed", None); st.pop("last_coders", None)
    if result not in ("unavailable", "review_unavailable", "pending", "waiting", "committed", "scope", "stale"):   # decided: its session is spent, the next one is new (a commit counted it)
        session_ended(run, st, result, counted=result in COUNTED, candidate=txn.id)
    if result in COUNTED:
        st.update(last_repair={"iteration": run.iteration, "candidate": txn.id,
                                                    "outcome": st.pop("last_outcome", result), "failed": st.pop("last_failed", []),
                                                    "coders": st.pop("last_coders", []),
                                                    **({"coverage": coverage} if coverage else {})})
    return "dependency_report" if result == "pending" else result


def _repair(run, txn, law, defs, onto, repairs, plans, out: Output, gaps: list, notes: list, to_user: list[str],
            line: str = "label", row: dict | None = None, keeps=None, save=None) -> str:
    """The repair's work in its candidate, up to its verdict: `kept` for a candidate every check passed
    and the keep rule keeps (published by `_publish`), else how the repair ended."""
    st = run.label_states[law.id]
    with RUN_STATE:
        st.pop("last_coders", None)
    d, read = run_session(run, txn, law, onto, repairs, to_user, line=line, row=row, save=save)
    out.__dict__.update(read.__dict__)
    out.records = [r if isinstance(r, ConceptRecord) else Node(catalogued(txn, r.raw)) for r in out.records]
    if out.errors:
        with RUN_STATE:
            st["last_outcome"] = "refused: " + "; ".join(out.errors[:3])
        to_user.append(f"`{law.id}`: its label repair output was refused ({'; '.join(out.errors[:2])})")
        return "refused"
    if out.dispute is not None:                       # a dispute is the whole output: nothing is applied
        return "dispute"
    kinds = {w["withdraw"].get("kind") for w in out.withdrawals}
    changes, coder = [], []
    if "concept" in kinds:
        rep = judge_report(txn, d, law.id)
        if rep.status in review.NOT_JUDGED:         # no ruling yet: the same report is judged again, no new session
            with RUN_STATE:
                st["active"]["stage"] = "report"
            to_user.append(f"`{law.id}`: its report on a concept is not finished ({rep.status}); judged again later, nothing charged")
            return "pending"
        if rep.status != "upheld":
            with RUN_STATE:
                st["last_outcome"] = f"report on `{rep.concept}`: {rep.status}"
            to_user.append(f"`{law.id}`: its label repair reported a concept defect: {rep.status}")
            return "dependency_report"
        changes, coder = concept_fix(txn, rep, d, defs)
        if not changes:
            with RUN_STATE:
                st["last_outcome"] = f"concept `{rep.concept}` upheld defective; its repair did not revise it under its id"
            return "dependency_report"
        notes.append(f"concept `{rep.concept}` found defective (upheld) and repaired in the candidate")
        kinds, out.records, out.diff = set(), [], ""
    if kinds & {"atom", "operator"}:
        gaps += [w for w in out.withdrawals if w["withdraw"].get("kind") in ("atom", "operator")]
        return "gap"
    replanned: frozenset[str] = frozenset()
    if "plan" in kinds:
        more, coder = replan(run, txn, law, to_user, replan_evidence(
            run, law.id, repairs, line, row, [w for w in out.withdrawals if w["withdraw"].get("kind") == "plan"]), line)
        replanned = frozenset(i for _k, i in coder)
        changes = changes + more
        plans[law.id] = sorted(c.ident for c in more if c.kind == "node" and c.record is not None)
        notes.append("the law was planned again in the candidate")
    if out.records or out.diff.strip():
        more, more_coder, more_notes = changes_of(txn, out, law.id)
        changes, coder, notes[:] = changes + more, coder + more_coder, notes + more_notes
    if not changes:
        return "requested"
    txn.apply(changes)
    unusable = candidate_phase.unavailable_compositions(txn.view, [c.ident for c in changes if c.kind == "node"], gated=set(txn.changed))
    if unusable:
        from ..store.state import base_code, FENCED, MISSING, SUPERSEDED
        before = run.all_nodes()
        terminal = {i: {d: c for d, c in ds.items() if base_code(c) in (FENCED, MISSING, SUPERSEDED)} for i, ds in unusable.items()}
        new = {i: {d: c for d, c in ds.items() if d not in {str(x.get("rule")) for x in Node(before.get(i) or {}).dependencies()}}
               for i, ds in terminal.items()}
        if any(new.values()):                         # the repair itself composed a record that cannot be used: its output's defect
            raise ValueError("the repair composes records not usable for building: " + "; ".join(
                f"`{i}` → " + ", ".join(f"`{d}` ({c})" for d, c in ds.items()) for i, ds in new.items() if ds))
        if any(terminal.values()):                    # a composition it kept, made unusable by another commit since its answer
            raise Stale("; ".join(f"`{i}` → " + ", ".join(f"`{d}` ({c})" for d, c in ds.items()) for i, ds in terminal.items() if ds))
        raise Waiting(unusable)
    coded = dict(_code(txn, coder, law.id, to_user, save=save, replanned=replanned) or {})
    results = txn.verify()
    failed = [r.subject for r in results if r.check == "gate" and r.status == "fail" and r.subject in txn.changed
              and (txn.changed[r.subject], r.subject) not in coder]
    if failed:                                       # Lean the repair wrote that the gate refused: the coder's, in the same candidate
        coded.update(_code(txn, [(txn.changed[i], i) for i in failed], law.id, to_user, save=save) or {})
        notes.append(f"coded in the candidate after the gate refused the repair's Lean: {failed}")
        results = txn.verify()
    with RUN_STATE:                                  # how the repair ends, its coders are said to the next one (`coder_notes`)
        st["last_coders"] = coder_runs(run, coded)
    if any(r.status == "unavailable" for r in results):
        raise unavailable_checks(results)
    return _judge(run, txn, law.id, results, keeps, notes, to_user, coders=coder_failures(run, coded)) or "kept"


def _commit(run, ledger, txn, law, plans: dict, out: Output, notes: list, to_user: list[str], shared: list[str], prog: dict | None,
            line: str, par: Parallel | None = None, reopened: str = "") -> str:
    """A kept candidate committed, under the commit token and the run's state lock: its route, the label states of the target
    (its count advanced, its session ended) and of every law it checked again, and the lines it says
    (`shared`, the iteration's, with the repair's own `to_user` when they differ) in its snapshot. With
    repairs running at once, its place in the commit order is said with it, and how it was re-verified
    (`reopened`)."""
    from ..loop import label_state
    from . import review_repair
    review_repair.drop_without_data(txn)             # a law without training data is never routed by a label check
    chk = txn.label_checks.get(law.id)
    nodes = sorted(plans[law.id])
    routed = txn.route(law.id if chk is not None else None, nodes if chk is not None else [])   # every route the commit carries
    # the label states, merged at the commit onto their values then: the check's own fields; the target's counts
    # take this commit's one increment, and its session ends; another law keeps its counts and its session
    from ..loop import context_base, label_key, semantic_inputs
    # each state is keyed on the candidate it was checked on, never on the run before it: its records, its
    # reading and its library's files (in force inside it), under the run's own context base
    base = context_base(run.opts, semantic_inputs(run.opts))

    def keyed(l, ns):
        with txn.inside():
            return label_key(run, l, list(ns), base=base, view=txn.view, reading=txn.reading)
    now = run.label_states.get(law.id, {})
    own = label_state(run, law.id, chk, nodes, txn.area / "label", txn.id, key=keyed(law.id, nodes)) if chk is not None else {}
    if own.get("state") == "accepted" and routed.entries[law.id].state != "accepted":
        # the route held the target (its review does not allow it) or revoked it: its state is the route's, never an acceptance
        by_route = (getattr(routed, "label_changes", None) or {}).get(law.id) or {"state": "awaiting_review"}
        own.update({k: by_route[k] for k in ("state", "review", "waiting_on", "revoked_reason") if k in by_route})
    updates = {law.id: {**own, "repairs": int(now.get("repairs", 0)) + 1, "sessions": int(now.get("sessions", 0)) + 1, "active": None,
                        "attempts": list(now.get("attempts") or []) + [attempt_row(run, now, "committed", True, kept=True, candidate=txn.id)]}}
    if out.requests:                                 # filed after the commit; in its snapshot until then (`file_unfiled`)
        updates[law.id]["unfiled_requests"] = {"iteration": run.iteration, "requests": list(out.requests)}
    for other, c in txn.label_checks.items():
        if other != law.id and other in run.label_states and other in ledger.entries:
            old = run.label_states[other]
            updates[other] = {k: v for k, v in label_state(run, other, c, old["nodes"], txn.area / "label", txn.id,
                                                            key=keyed(other, old["nodes"])).items() if k not in COUNTS}
    # what the commit says, from what it publishes: a law's outcome is its update's, its state the route's
    said = list(routed.said) + [f"`{other}`: checked again by the repair of `{law.id}`: {updates[other]['outcome']}; "
                                f"its law is {(routed.entries.get(other) or ledger.entries[other]).state}" for other in updates if other != law.id]
    said.append(f"`{law.id}`: label repair kept (goal met); the law is {chk.outcome}" + "".join(f"; {n}" for n in notes) if line == "label"
                else f"`{law.id}`: repair kept" + (f"; its labels are {chk.outcome}" if chk is not None else "; no training data")
                + "".join(f"; {n}" for n in notes))
    if par is not None:                              # the commit order, as made: first ready, first committed
        said.append(f"`{law.id}`: commit {len(par.commits) + 1} of the repairs running at once (candidate {txn.id}"
                    + (f"; {reopened}" if reopened else "; on the production it opened on") + ")")
    # the iteration's progress, with these lines, in the commit's snapshot: a stop past its commit point resumes with them said
    from ..store.state import prog_paths
    txn.commit(routed=routed, label_updates=updates, extra_state=None if prog is None else {
        "prog": prog_paths({**prog, "to_user": (to_user if shared is to_user else shared + to_user) + said}, paths.stored)})
    if par is not None:
        par.commits.append(law.id)
        print(f"[label_repair] {said[-1]}")
    for l, e in routed.entries.items():               # the ledger in memory as committed
        if l in ledger.entries:
            ledger.entries[l].__dict__.update({k: getattr(txn.published["ledger"][l], k) for k in candidate_phase.LEDGER_SEMANTIC}
                                              if l in txn.published["ledger"] else {})
    to_user.extend(said)
    return "committed"


def _code(txn, records: list[tuple[str, str]], law: str, to_user: list[str] | None = None, save=None,
          replanned: frozenset[str] = frozenset()) -> dict[str, dict]:
    """The coder for these records in the candidate (`replanned`: those the candidate planned again,
    coded from the skeletons), taking up what the same repair coded in an
    earlier candidate (`take_up`); a coder that did not run, or whose report on a concept no one
    decided, is no failed repair. A coding session that ended `SCOPE_VIOLATION` stops the candidate
    (`OutOfScope`): it is rolled back, never committed, and nothing of it is published. Returns each
    coder's report (`code_in_candidate`), so a coder whose own gate refused what it wrote is the
    candidate's reported cause (`coder_failures`)."""
    from . import code as code_phase
    from ..checks import gate as gate_mod
    if not records:
        return {}
    act = txn.run.label_states[law].get("active") or {}
    earlier = txn.run.dir / act["candidate"] if act.get("candidate") and txn.run.dir / act["candidate"] != txn.area else None
    with RUN_STATE:
        act.update(stage="coding", candidate=str(txn.area.relative_to(txn.run.dir)))
    if save is not None:                             # a stop during the coding takes it up from this candidate
        save()
    reports = code_in_candidate(txn, records, law, earlier, replanned=replanned)
    for kind, ident in records:
        if kind == "concept":
            take_up_review(txn, earlier, ident)
    if to_user is not None:                          # each doubt a coder left on a passing gate, said whatever becomes of the candidate
        to_user.extend(x for r in reports.values() for x in r.get("doubts", []) if x not in to_user)
    scope = [i for i, x in reports.items() if x.get("verdict") == "SCOPE_VIOLATION"]
    if scope:
        raise OutOfScope(scope)
    down = [i for i, x in reports.items() if x.get("verdict") in (code_phase.SESSION_FAILED, gate_mod.INFRA)]
    if down:
        raise Unavailable(f"the coding session or the toolchain did not run for {down}")
    undecided = {i: x["report"] for i, x in reports.items() if x.get("report") in review.NOT_JUDGED}
    if undecided:                                    # a coder's report no one decided: the candidate waits for its ruling
        raise Pending(f"a coder's report on a concept is not decided ({undecided})")
    upheld = [x for x in reports.values() if x.get("report") == "upheld"]
    if upheld:                                       # a coder showed a concept it calls wrong: the callers wait for its repair
        raise ValueError(f"a coder's dependency-defect report was upheld: {upheld[0].get('line', '')[:200]}")
    return reports


def file_requests(run, law: str, requests: list[dict], to_user: list[str], iteration: int | None = None) -> None:
    """Each change request into the outer loop's request file or the operator's queue, by its object,
    once: a request of the same law, object, target and words is one entry, a repeat adding its
    evidence and iteration (`iteration`, else the run's) to it. Every request a repair files is
    announced, a repeat included, once among the lines said so far: a repair taken up again after a
    stop files it again and says so, since what it said before the stop was not saved."""
    it = run.iteration if iteration is None else iteration
    for r in requests:
        name = OUTER_FILE if r["object"] in OUTER else OPERATOR_FILE
        rows = jsonl.read_strict(run.dir / name)
        key = (law, r["object"], r["target"], r["words"])
        same = next((x for x in rows if (x.get("law"), x.get("object"), x.get("target"), x.get("words")) == key), None)
        seen = {"evidence": r["evidence"], "iteration": it}
        if same is None:
            rows.append({**r, "law": law, "run": run.opts.run_id, "iteration": it, "seen": [seen]})
        elif seen not in same.setdefault("seen", []):
            same["seen"].append(seen)
        jsonl.write_rows(run.dir / name, rows)
        line = f"`{law}`: change request on {r['object']} `{r['target']}` filed in {name}"
        if line not in to_user:                       # a repair taken up again with the same answer says it once
            to_user.append(line)


def file_unfiled(run) -> list[str]:
    """The change requests of a committed repair that a stop kept from being filed after its commit:
    the commit's snapshot holds them in the law's label state (`unfiled_requests`, with the iteration
    they were asked in); each is filed as `file_requests` files it, so a request filed before the stop
    is found as itself and none is filed twice, and the record is removed. Run at a launch, before
    anything rewrites a label state. Returns what it said."""
    said: list[str] = []
    for law, st in sorted(run.label_states.items()):
        rec = st.get("unfiled_requests")
        if rec:
            file_requests(run, law, list(rec.get("requests") or []), said, iteration=rec.get("iteration"))
        st.pop("unfiled_requests", None)
    return said


#: The key of an iteration's progress that holds the pass of label repairs under way (`repair_pass`).
PASS = "label_pass"


def repair_pass(prog: dict | None) -> dict:
    """The pass of label repairs under way in the iteration, kept in its progress (`prog`) so that a
    resume takes it up where it stopped: `done`, the laws whose turn has come in this pass, in the order
    they came; `turn`, the law whose turn is under way with the count of its ended sessions when the turn
    began (`{"law", "sessions"}`), or None. A progress without it (a new iteration, or one saved before
    the pass was kept) begins a first pass; without a progress the pass is kept in memory only."""
    rp = prog.get(PASS) if prog is not None else None
    if not isinstance(rp, dict) or not isinstance(rp.get("done"), list):
        rp = {"done": [], "turn": None}
        if prog is not None:
            prog[PASS] = rp
    return rp


def next_turn(run, ledger, rp: dict, rested: set[str]) -> str | None:
    """The law whose turn comes next in the pass `rp`, or None when every law has had its turn in it.
    A turn under way when the run stopped goes on first while the law still holds an active repair or no
    session of the turn has ended; a turn whose session ended at its commit is done. Then the laws of the
    ledger whose turn has not come in this pass and that do not rest (`rested`), those holding an active
    repair first (its answer stands on the library as it was, and another law's commit could set it
    aside), then the others, each in ledger order. Turns a run of repairs at once left under way
    (`turns`) are taken up first, one at a time."""
    if rp.get("turns") and not rp.get("turn"):
        rp["turn"] = rp["turns"].pop(0)
    if "turns" in rp and not rp["turns"]:
        rp.pop("turns")
    t = rp.get("turn")
    if t:
        st = run.label_states.get(t["law"]) or {}
        if st.get("active") or int(st.get("sessions", 0)) == int(t["sessions"]):
            return t["law"]
        rp["done"].append(t["law"]); rp["turn"] = None
    done = set(rp["done"]) | rested
    left = [law for law in ledger.entries if law not in done]
    active = [law for law in left if (run.label_states.get(law) or {}).get("active")]
    return (active or left or [None])[0]


def run_repairs(run, ledger, training, by_id: dict, defs: list[dict], onto, gap_ledger, gaps_filed: list, to_user: list[str],
                prog: dict | None = None, persist=None) -> dict[str, list[str]]:
    """Every law with a repair to make (`awaiting`), repaired in passes while its attempts and the run's
    budget allow: in each pass every law has one turn (`next_turn`), and a law whose turn comes while it
    has a repair to make gets one repair (one session and its candidate); a law that has none at its turn
    (accepted, blocked, waiting, or out of the stage's scope, also because of another law's kept repair
    earlier in the pass) is passed over until its turn in the next pass. Passes repeat while a law not
    resting has a repair to make. Each law has one attempt counter (`review_repair.attempt_limit`), and a
    law whose turn comes with it spent is held for the operator; the run's budget spent, the laws left
    wait; a production tree a session left changed (`code.scope_unrestored`) starts none. A repair that
    did not end (`unavailable`, `review_unavailable`, `stale`, a scope outcome, or an active repair still held) rests its law:
    it has no further turn in these repairs, and a later iteration or launch takes it up again. Under
    `review: required` the laws without training data are routed first and the target again after each
    kept repair (`review_repair.route_without_data`: accepted on a clean review, or sent to their review
    repair). `prog`, the loop's progress, holds the pass (`repair_pass`) and is committed with each kept
    repair. `persist` (the loop's) saves the run's snapshot after the routing and after every repair,
    whatever became of it, so a later exception or stop loses no ended attempt, no count and no turn
    (`repair_law` saves the unfinished one, with the turn under way). With `--workers` above one, up to
    that many repairs of different laws run at once (`_run_parallel`). Returns law → the result of each
    repair."""
    from ..loop import label_scope
    from . import code as code_phase, review_repair
    out: dict[str, list[str]] = {}
    if code_phase.scope_unrestored(run):
        return out
    def save() -> None:
        if persist is not None:
            with RUN_STATE:
                persist()
    rp, rested, scope = repair_pass(prog), set(), label_scope(run)
    review_repair.route_without_data(run, ledger, to_user)
    save()
    workers = int(getattr(run.opts, "workers", 1) or 1)
    if workers > 1:
        return _run_parallel(run, ledger, training, by_id, defs, onto, gap_ledger, gaps_filed, to_user, prog, save, workers, rp, scope)
    while True:
        law = next_turn(run, ledger, rp, rested)
        if law is None:                                     # the pass is over: another while a law not resting has a repair
            if not [x for x in awaiting(run, ledger) if x not in rested]:
                return out
            rp["done"], rp["turn"] = [], None
            continue
        why = turn_ends(run, ledger, law, scope, to_user)
        if why is not None:
            if why == "budget":
                rested.add(law)
            rp["done"].append(law); rp["turn"] = None
            if why != "none":
                save()
            continue
        if (rp.get("turn") or {}).get("law") != law:
            rp["turn"] = {"law": law, "sessions": int(run.label_states[law].get("sessions", 0))}
        r = repair_law(run, ledger, training, by_id[law], defs, onto, gap_ledger, gaps_filed, to_user, prog, persist=save)
        out.setdefault(law, []).append(r)
        rp["done"].append(law); rp["turn"] = None
        if r in ("unavailable", "review_unavailable", "stale", "scope", "scope_budget") or run.label_states.get(law, {}).get("active"):
            rested.add(law)                                 # not ended: taken up again in a later launch or iteration
        if r == "committed":                                # its candidate is closed: the records it changed are the run's now
            after_commit(run, ledger, law, to_user)
        save()
        if code_phase.scope_unrestored(run):                # a production tree left dirty stops every law
            return out


def turn_ends(run, ledger, law: str, scope, to_user: list[str], in_flight: int = 0) -> str | None:
    """Why the turn of `law` ends without a repair, said to the operator: `none` (no repair to make
    now), `spent` (its attempts are spent: held for the operator), `budget` (the run's repair budget,
    the repairs `in_flight` counted, is spent: it waits); None when it gets one."""
    from . import review_repair
    if not awaits(run, ledger, law, scope):
        return "none"
    limit = review_repair.attempt_limit(run, law)
    if int(run.label_states[law].get("repairs", 0)) >= limit:
        if review_repair.line_of(run, ledger, law) == "label":
            ledger.block(law, [f"decision:{law}"], [f"its own label repair attempts are spent (--label_repair_attempts, {limit}); "
                                                     "the law still disagrees with its labels"])
            to_user.append(f"`{law}`: its label repairs are spent and it still disagrees with its labels; held for you")
        else:
            ledger.block(law, [f"decision:{law}"], [f"its repair attempts are spent ({limit}); its labels or its review still "
                                                     "disagree with its rules"])
            to_user.append(f"`{law}`: its repairs are spent and its labels or its review still disagree with its rules; held for you")
        return "spent"
    if used(run) + in_flight >= budget(run):           # it waits; the pass goes on, so a law after it whose attempts are spent is held
        to_user.append(f"`{law}`: the run's label repair budget ({budget(run)}) is spent; the law waits")
        return "budget"
    return None


def next_parallel(run, ledger, rp: dict, rested: set[str], busy: set[str], again: list[str]) -> str | None:
    """The law whose turn comes next among repairs running at once, or None while none can start: a
    turn under way when the run stopped (`turns`) first while its law still holds an active repair or
    no session of the turn has ended, then as `next_turn` gives them, the laws whose kept candidate was
    superseded in this pass (`again`) last; never a law in flight (`busy`)."""
    for t in list(rp["turns"]):
        st = run.label_states.get(t["law"]) or {}
        if t["law"] in busy:
            continue
        if st.get("active") or int(st.get("sessions", 0)) == int(t["sessions"]):
            return t["law"]
        rp["turns"].remove(t); rp["done"].append(t["law"])
    done = set(rp["done"]) | rested | busy | {t["law"] for t in rp["turns"]}
    left = [law for law in ledger.entries if law not in done and law not in again]
    active = [law for law in left if (run.label_states.get(law) or {}).get("active")]
    return (active or left or [law for law in again if law not in done] or [None])[0]


def _run_parallel(run, ledger, training, by_id: dict, defs: list[dict], onto, gap_ledger, gaps_filed: list, to_user: list[str],
                  prog: dict | None, save, workers: int, rp: dict, scope) -> dict[str, list[str]]:
    """`run_repairs` with up to `workers` repairs at once, each of a different law, on its own thread and
    in its own candidate, every production write under the commit token (`repair_law`, `Parallel`). The
    passes stay as they are: a law has one turn per pass, and a new pass begins only once every turn of
    the current one has ended. The turns under way (the pass's `turns`, each `{law, sessions}`) are
    saved, so a resume takes each up first; a turn whose kept candidate was superseded is not counted,
    does not rest its law, and comes again at the end of the same pass. The run's repair budget counts
    the repairs in flight. A pause or a stop in one repair starts no other; those running end (a kept
    candidate still commits), then the pause or stop goes on. A production file no repair accounts for
    halts them all (`Halted`): nothing charged, the files written for the operator (`write_stray`), and
    the run pauses on its dirty library."""
    import contextvars
    from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
    from . import code as code_phase
    out: dict[str, list[str]] = {}
    par = _PARALLEL[run.opts.run_id] = Parallel(run, workers)
    if rp.get("turn"):                                    # a turn one repair at a time left under way
        rp.setdefault("turns", []).insert(0, rp["turn"])
    rp["turn"] = None
    rp.setdefault("turns", [])
    rested, again, running, stop, dirty = set(), [], {}, None, False

    def one(law: str) -> str:
        return repair_law(run, ledger, training, by_id[law], defs, onto, gap_ledger, gaps_filed, to_user, prog, persist=save, par=par)
    try:
        with candidate_phase.SCHEDULING.pause(timeout=600), ThreadPoolExecutor(max_workers=workers) as pool:
            while True:
                while stop is None and not par.stray and not dirty and len(running) < workers:
                    law = next_parallel(run, ledger, rp, rested, set(running.values()), again)
                    if law is None:
                        break
                    with TOKEN, RUN_STATE:
                        why = turn_ends(run, ledger, law, scope, to_user, in_flight=len(running))
                        if why is None and law not in {t["law"] for t in rp["turns"]}:
                            rp["turns"].append({"law": law, "sessions": int(run.label_states[law].get("sessions", 0))})
                        elif why is not None:
                            if why == "budget":
                                rested.add(law)
                            rp["turns"] = [t for t in rp["turns"] if t["law"] != law]
                            rp["done"].append(law)
                        if law in again:
                            again.remove(law)
                        save()
                    if why is None:                       # each repair in a fresh context: nothing of another's is in force
                        running[pool.submit(contextvars.Context().run, one, law)] = law
                if not running:
                    if stop is not None or par.stray or dirty or not [x for x in awaiting(run, ledger) if x not in rested]:
                        break
                    rp["done"] = []                       # every turn of the pass has ended: the next pass
                    continue
                finished, _ = wait(running, return_when=FIRST_COMPLETED)
                for f in finished:
                    law = running.pop(f)
                    try:
                        r = f.result()
                    except Halted:
                        r = None
                    except BaseException as e:            # its turn stays under way: a resume takes it up first
                        r, stop = None, stop or e
                    if r is None:
                        continue
                    with RUN_STATE:
                        rp["turns"] = [t for t in rp["turns"] if t["law"] != law]
                        if r == "superseded":
                            again.append(law)
                        else:
                            out.setdefault(law, []).append(r)
                            rp["done"].append(law)
                            if r in ("unavailable", "review_unavailable", "stale", "scope", "scope_budget") or run.label_states.get(law, {}).get("active"):
                                rested.add(law)
                        save()
                dirty = dirty or bool(code_phase.scope_unrestored(run))
    finally:
        _PARALLEL.pop(run.opts.run_id, None)
    if par.stray:
        write_stray(run.iter / "code" / f"repairs__{time.strftime('%Y%m%d-%H%M%S')}", par.tree, par.stray,
                    "a session of the repairs running at once", to_user)
        to_user.append("the repairs running at once were halted: every candidate in flight was rolled back unpublished and "
                       "no law was charged; each is taken up again once the files are restored")
        save()
    if stop is not None:
        raise stop
    return out
