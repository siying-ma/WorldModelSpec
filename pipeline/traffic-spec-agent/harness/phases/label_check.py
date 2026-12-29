"""The label check: a law's rules run on the training recordings of that law, their verdicts joined
and compared with the labels, and the evidence for the planner rendered. Deterministic, no model.

Reason: in training mode it is the one semantic signal; it trusts the verdict Lean computes on a
trace and compares it with the recording's label under the label contract (`recorded.labels`).

Per recording, the monitor runs each of the law's expected rules in its own process, under the
budget per rule and recording (a deadline and a memory cap), on the recording's trace with its
source's manifest (one manifest per scene-graph generator or adapter version, never one per
recording); the results are joined and scored by `recorded.scoring` (only the groundings whose
subject binder is the ego are joined). The monitor is asked for those groundings alone
(`--subject-only`): each is evaluated as it would be without the flag, and the groundings of other
road users, which nothing joins, are not evaluated. Explain reads the same trace and manifest.

The expected rules of a law are the nodes of its final plan (the run's ledger), whether or not each
was accepted: a node that was not accepted, or is fenced, is not run, and every recording of the law
reports the rule set incomplete, with each such node's state.

The eligible set of a law is fixed by the labels, never by a status: its recordings with a plain
label (an explicit verdict). A law's outcome over that set:
- `incomplete`: some expected rule is not available (the law's plan was not completed);
- `aligned`: the set is not empty and every recording in it is a match;
- `mismatch`: some recording is a mismatch: the law goes to repair with the evidence;
- `failed`: no mismatch, but some recording passed a rule's deadline or memory cap, crashed,
  reported an incomplete rule set or no single subject: a performance or infrastructure
  question, never a semantic repair; an unknown recording the library could decide is still
  counted in the summary (`library_actionable`), never hidden by the failure;
- `undecided`: none of the above, and some recording is unknown with a blocker whose evidence points
  at the library (`scoring.library_actionable`): the law goes to a coverage repair, whose goal is that more
  recordings are decided; the recording's other blockers stay what they are. An unknown turned into
  a mismatch is that goal met, and the law then goes to a semantic repair;
- `unverified`: none of the above with some recording not a match (unknown, whatever its blockers,
  no_rule), or an empty set. The matches it has are kept and reported with the coverage; a gate
  that passed keeps its product, but the law is not reported aligned.
A law whose rules rest on an approved abstraction (`scoring`, Coverage) is checked and routed like any
other, but its scope is `partial_coverage`, with the abstractions named: its agreement is never
reported as full statutory alignment. Any other law's scope is `full`: complete within the approved
task scope (scope readings are disclosed in the rule's reading); not a word-by-word verification of
every qualifier of the statute.

A repair's candidate is checked against each law's last committed check over the same fixed set
(`compare`): no match may be lost and no decided recording may become undecided, with one excuse. A
recording committed as a mismatch that the candidate leaves unknown with every blocker data-side
(`data_side_blocker`: its handling is `data`, or it is a `value_missing` blocker whose atom has a case
`iii` finding in that recording's own source report, `recorded.source_check`: the source declares the
atom observed and the entity or relation is missing) is excused: the rule no longer gives a wrong
verdict there, and what stays unknown is the data's. The source report is read for this excuse only;
no status, outcome or route reads it.

A label judges the whole recording (`recorded.labels`). The monitor runs on the whole trace with
each grounding's reason-carrying segments (`--segments`), recorded with the groundings the label
judges.

The evidence for an eligible recording that does not match is the Explain report of each of the
law's rules for the groundings that judge the ego, with each grounding's whole binding, at the
observations `--scan` chooses: within the recording's label window (`--from`, `--to`) where its
label has one, else on the whole trace. The groundings whose episode verdict is the rule's joined verdict
decide it and come first, in report order, then the others; at most `Limits.explain_groundings`
are explained per rule, and a cut is stated with how many deciding groundings it left out. A report is pruned at structural boundaries to stay valid JSON, with every pruned list
marked; the whole report is kept as a file when an artifact folder is given. Each report gives, per
grounding, its margins: per comparison site of the rule, the extreme over the scanned stretch (the
deepest violation, or the closest a compliant comparison came to its bound), both sides with their
values and their difference. When the law goes to a label repair, each matched plain-labelled
recording is explained as well, for the first grounding that decides each rule's verdict and over
the same stretch, and only those margins are kept (`LawCheck.margins`): what a repair must keep, in
values. An Explain that fails or passes its own deadline is a diagnostic failure and changes nothing
in the score, the statuses or the outcome.
"""
from __future__ import annotations

import json
import resource
import subprocess
import threading
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from dataclasses import asdict, dataclass, field, replace
from pathlib import Path
from typing import Callable, Iterable

from recorded import dataset as dataset_mod
from recorded import labels, scoring, source_check
from ..store.common import sha_file_or_none as _file_sha, sha_json_strict as _digest

OUTCOMES = ("aligned", "mismatch", "incomplete", "failed", "undecided", "unverified")
FAILED = ("deadline", "crash", "incomplete", "contract_failed")
#: How many recordings the source report reads at once (each streams its trace in little memory).
SOURCE_CHECK_JOBS = 8


@dataclass(frozen=True)
class Limits:
    deadline_s: float = 900          # per rule and recording
    memory_gb: float = 24            # per rule and recording
    explain_s: float = 300           # per Explain call
    explain_groundings: int = 3      # groundings explained per rule and recording
    evidence_chars: int = 20000      # a report's rendered size before it is pruned
    jobs: int = 4


@dataclass
class Evidence:
    recording_id: str
    rule: str
    binding: dict
    ok: bool
    report: dict | None = None      # Explain's JSON (`--scan --json`), possibly pruned
    pruned: bool = False
    artifact: str = ""              # the whole report, when kept
    error: str = ""


@dataclass
class LawCheck:
    law_id: str
    rules: list[str]
    outcome: str
    scored: list[scoring.Scored] = field(default_factory=list)
    evidence: list[Evidence] = field(default_factory=list)
    data_version: str = ""
    notes: list[str] = field(default_factory=list)
    versions: dict = field(default_factory=dict)   # what the check is bound to, when it ran on a candidate library
    source_check: dict = field(default_factory=dict)   # the source report of its recordings (`recorded.source_check`): reported, never scored
    parameters: dict = field(default_factory=dict)     # the reading's parameters its rules read (`law_parameters`)
    margins: dict = field(default_factory=dict)        # matched recording id → [{rule, binding, margins}]: evidence only, never scored

    @property
    def summary(self) -> dict:
        return scoring.summary(self.scored)

    @property
    def coverage(self) -> dict:
        eligible = [s for s in self.scored if s.label is not None]
        return {"eligible": len(eligible), "matched": sum(s.status == "match" for s in eligible)}

    @property
    def abstractions(self) -> list[str]:
        """The approved abstractions the law's verdicts rest on, over every recording."""
        return sorted({a for s in self.scored for a in s.abstractions})

    @property
    def sampled_duration(self) -> bool:
        """Whether the law's verdicts rest, on some recording, on a duration read from the samples."""
        return any(s.sampled_duration for s in self.scored)

    @property
    def scope(self) -> str:
        """`partial_coverage` where the law's verdicts rest on an approved abstraction, else `full`:
        complete within the approved task scope (scope readings are disclosed in the rule's
        reading); not a word-by-word verification of every qualifier of the statute."""
        return "partial_coverage" if self.abstractions else "full"

    def to_dict(self) -> dict:
        return {"law_id": self.law_id, "rules": self.rules, "outcome": self.outcome, "data_version": self.data_version,
                "scope": self.scope, "abstractions": self.abstractions, "sampled_duration": self.sampled_duration,
                "coverage": self.coverage, "summary": self.summary, "notes": self.notes,
                "scored": [s.to_dict() for s in self.scored], "evidence": [_evidence_dict(e) for e in self.evidence],
                **({"versions": self.versions} if self.versions else {}),
                **({"source_check": self.source_check} if self.source_check else {}),
                **({"parameters": self.parameters} if self.parameters else {}),
                **({"margins": self.margins} if self.margins else {})}


def _evidence_dict(e: Evidence) -> dict:
    """An evidence record."""
    return asdict(e)


class LabelsDeferred(Exception):
    """A training-data entry point (the training context, the label monitor, Explain on a recording)
    was called while this process defers its label checks (`deferred`): a defect of the caller, never
    a check that did not run, so no handler that treats an unrun check as a wait catches it."""


_DEFERRED: list[str] = []


@contextmanager
def deferred(reason: str):
    """For its duration no training recording may be read by this process: every entry point that
    would read one raises `LabelsDeferred` naming `reason`."""
    _DEFERRED.append(reason)
    try:
        yield
    finally:
        _DEFERRED.remove(reason)


def refuse_if_deferred(what: str) -> None:
    if _DEFERRED:
        raise LabelsDeferred(f"{what} was called while label checks are deferred ({_DEFERRED[-1]}): no training recording is read here")


def _limit(memory_gb: float):
    def set_limit():
        cap = int(memory_gb * (1 << 30))
        resource.setrlimit(resource.RLIMIT_AS, (cap, cap))
    return set_limit


def could_join(entry: dict, versions: list | None) -> bool:
    """Whether a node outside the library could add a rule to the set a rule-set operator `entry`
    (`op`, `conduct`, `scope`, `aggregate`, `purpose`) reads, judged on every recorded version of the
    node (`versions`): it could when any version could, and when no version is known. A version is
    judged on what the gate holds the rule written from it to, against the rules Core's set holds:
    a permission or a surrogate is in no set; a `required_by` holds the rules declaring a case
    requiring its conduct; a `lawful` holds every rule (`every`), the rules declaring its purpose
    (`purpose`), the rules whose subject class names its aggregate (`subject_class`, `as_class`),
    which a rule reads only where its record claims `ru.aggregate=<aggregate>`, or both
    (`as_class_purpose`). A version that is not a node record, or whose field is not of the record's
    shape, could."""
    from ..model.blueprint import Node
    for v in versions or [None]:
        if not isinstance(v, dict) or not isinstance(v.get("binders"), list) \
                or any(not isinstance(v.get(k, []), list) for k in ("cases", "purposes", "operationalizations")):
            return True
        if v.get("permission") is True or any(isinstance(o, dict) and o.get("surrogate") is True for o in v.get("operationalizations", [])):
            continue
        if entry.get("op") == "required_by":
            if any(isinstance(c, dict) and c.get("kind") == "requires" and c.get("conduct") == entry.get("conduct") for c in v.get("cases", [])):
                return True
            continue
        scope = entry.get("scope", "every")
        purposed = scope not in ("purpose", "as_class_purpose") or \
            any(isinstance(p, dict) and p.get("purpose") == entry.get("purpose") for p in v.get("purposes", []))
        classed = scope not in ("subject_class", "as_class", "as_class_purpose") or \
            f"ru.aggregate={entry.get('aggregate')}" in Node(v).claimed_atoms()
        if purposed and classed:
            return True
    return False


def incomplete_sets(ledger: dict[str, dict], accepted: dict[str, dict], versions: dict[str, list[dict]] | None = None) -> list[str]:
    """The rule-set ids (`#requiredBy:<conduct>`, `#lawful:…`) an accepted record reads whose set may
    lack a rule: some law of the run has no node, or has a node that is not accepted or is fenced and
    that could add a rule to the set (`could_join`, on that node's recorded versions in `versions`;
    a node with none listed, or every node when `versions` is None, could). A set no such node could
    add to is complete, whatever else the run left open. The monitor never counts an incomplete set
    as deciding: a `requiredBy` there is never false and a `lawful` never true, unknown instead. An
    operator with no composition id (`rule_set_id`) raises `ValueError`, never a set left out."""
    from ..checks.gate import rule_set_id
    read: dict[str, dict] = {}
    for ident, rec in accepted.items():
        for x in [] if rec.get("fenced") else [x for x in rec.get("rule_sets", []) or [] if isinstance(x, dict)]:
            try:
                read.setdefault(rule_set_id(x), x)
            except ValueError as e:
                raise ValueError(f"accepted record `{ident}`: {e}") from None
    out: set[str] = set()
    for e in ledger.values():
        if not e.get("nodes"):
            return sorted(read)
        for n in e["nodes"]:
            if n not in accepted or accepted[n].get("fenced"):
                vs = None if versions is None else versions.get(n)
                out |= {i for i, x in read.items() if i not in out and could_join(x, vs)}
    return sorted(out)


def node_versions(run, ids) -> dict[str, list[dict]] | None:
    """Every version the run records of each node in `ids`: its held record, its accepted record
    (a fenced one), the record each coding task coded, and its record in each validated plan. None
    when a file that may hold one cannot be read, so that no version is taken to be missing."""
    want = set(ids)
    out: dict[str, list[dict]] = {i: [] for i in want}

    def add(rec) -> None:
        if isinstance(rec, dict) and rec.get("node_id") in want:
            out[rec["node_id"]].append(rec)
    for rec in list(getattr(run, "deferred_nodes", None) or []) + [r for i, r in run.all_nodes().items() if i in want]:
        add(rec)
    try:
        for it in sorted(Path(run.dir).glob("iter-*")):
            for i in sorted(want):
                if (it / "code" / i / "node.json").exists():
                    add(json.loads((it / "code" / i / "node.json").read_text(encoding="utf-8")))
            if (it / "plan" / "blueprint.jsonl").exists():
                for line in (it / "plan" / "blueprint.jsonl").read_text(encoding="utf-8").splitlines():
                    if line.strip():
                        add(json.loads(line))
    except (OSError, ValueError):
        return None
    return out


def run_incomplete(run, live=None) -> list[str]:
    """`incomplete_sets` of a run: its ledger (the loop's `live` ledger, else `state.json`), its accepted
    records, and the recorded versions of every node of its ledger that is not accepted or is fenced
    (`node_versions`)."""
    if live is not None:
        ledger = {law: {"nodes": list(e.nodes)} for law, e in live.entries.items()}
    else:
        f = Path(run.dir) / "state.json"
        ledger = {e["law"]: e for e in (json.loads(f.read_text(encoding="utf-8")).get("ledger") or [])} if f.exists() else {}
    accepted = run.all_nodes()
    open_ = [n for e in ledger.values() for n in e.get("nodes") or [] if n not in accepted or accepted[n].get("fenced")]
    return incomplete_sets(ledger, accepted, node_versions(run, open_))


_SLOTS: list = []
_SLOTS_LOCK = threading.Lock()


def slot(lim: Limits) -> threading.BoundedSemaphore:
    """The process-wide limit on monitor and Explain processes running at once, whatever check runs
    them (several candidates' checks run beside one another): as many as the memory available holds
    at the per-process cap (`jobs_for`), fixed when first asked, never below one check's `jobs`."""
    with _SLOTS_LOCK:
        if not _SLOTS:
            _SLOTS.append(threading.BoundedSemaphore(max(lim.jobs, jobs_for(lim.memory_gb))))
        return _SLOTS[0]


def run_rule(monitor: Path, files: dict[str, Path], rule: str, reading: Path,
             lim: Limits, incomplete: list[str] | tuple = ()) -> tuple[list[str] | None, str | None]:
    """The monitor's JSON lines for one rule on one recording, with the reason-carrying segments of each
    grounding that binds the rule's subject to the trace's subject, or its failure (`deadline` for the time or memory budget, `crash` otherwise). The
    rule-set ids in `incomplete` are passed to the monitor as sets that may lack a rule."""
    refuse_if_deferred("the label monitor")
    cmd = [str(monitor), "--manifest", str(files["manifest"]), "--reading", str(reading), "--rules", rule,
           *(["--incomplete", ",".join(incomplete)] if incomplete else []),
           "--subject-only", "--json", "--segments", str(files["trace"])]
    try:
        with slot(lim):
            p = subprocess.run(cmd, capture_output=True, text=True, timeout=lim.deadline_s, preexec_fn=_limit(lim.memory_gb))
    except subprocess.TimeoutExpired:
        return None, "deadline"
    if p.returncode != 0:
        return None, "deadline" if "out of memory" in p.stderr.lower() or p.returncode in (-9, 137) else "crash"
    return p.stdout.splitlines(), None


def merge_reports(per_rule: dict[str, list[str]]) -> list[str]:
    """One report from the per-rule runs: every rule and grounding line, and one subject line whose
    binders are the union. Runs that name different subjects keep them all, so the scoring sees no
    single subject (a contract failure) rather than a chosen one."""
    out, egos, binders = [], [], {}
    for lines in per_rule.values():
        for line in lines:
            if not line.strip():
                continue
            d = json.loads(line)
            if d.get("kind") == "subject":
                egos.extend(e for e in d.get("ego", []) if e not in egos)
                binders.update(d.get("binders", {}))
            elif d.get("kind") in ("rule", "grounding", "segments"):
                out.append(line)
    out.append(json.dumps({"kind": "subject", "ego": egos, "binders": binders}))
    return out


def prune(obj, budget: int):
    """`obj` with every list cut to its first three entries (a cut list ends with
    `{"omitted": n}`), deepest first, until its JSON is within `budget` characters or nothing is
    left to cut. Returns the pruned value and whether anything was cut."""
    def cut(x, depth):
        if isinstance(x, dict):
            return {k: cut(v, depth + 1) for k, v in x.items()}
        if isinstance(x, list):
            kept = [cut(v, depth + 1) for v in x[:3]]
            return kept + ([{"omitted": len(x) - 3}] if len(x) > 3 else [])
        return x
    if len(json.dumps(obj, ensure_ascii=False)) <= budget:
        return obj, False
    out = cut(obj, 0)
    if len(json.dumps(out, ensure_ascii=False)) > budget and isinstance(out, dict):
        out = {k: v for k, v in out.items() if not isinstance(v, (list, dict))} | {"omitted": "every nested part: see the kept report"}
    return out, True


def law_parameters(nodes: dict[str, dict], rules: list[str], reading: Path) -> dict:
    """The reading's parameters a law's rules read: every `p.*` its rules name, and the rules they
    compose name, transitively (a concept names none: its parameters are formals its callers fill),
    each with its value, unit and convention as the reading holds it, whether it is reviewed or
    proposed, and the rules that read it; and whether the reading is delivered (`frozen`)."""
    from ..model.blueprint import Node
    try:
        data = json.loads(reading.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        data = {}
    have = {p.get("name"): p for p in data.get("params", []) if isinstance(p, dict)} if isinstance(data, dict) else {}
    readers: dict[str, list[str]] = {}
    todo, seen = list(rules), set()
    while todo:
        rid = todo.pop(0)
        if rid in seen or rid not in nodes:
            continue
        seen.add(rid)
        n = Node(nodes[rid])
        for name in n.params():
            readers.setdefault(name, []).append(rid)
        todo += [str(c.get("rule")) for c in n.compositions_read() if c.get("rule")]
    out = []
    for name in sorted(readers):
        e = have.get(name) or {}
        out.append({"name": name, "value": e.get("value"), "unit": e.get("unit"), "convention": e.get("convention"),
                    "state": "absent" if not e else "proposed" if e.get("proposed") else "reviewed", "read_by": sorted(readers[name])})
    return {"frozen": bool(isinstance(data, dict) and data.get("frozen")), "params": out}


def parameters_block(ps: dict) -> list[str]:
    """The evidence's lines on the parameters the law's rules read (`law_parameters`)."""
    if not ps.get("params"):
        return []
    out = ["", "### Parameters the rules read", ""]
    if ps.get("frozen"):
        out.append("The reading is delivered: these values are frozen and no repair changes them.")
    else:
        out.append("Each value is one possible cause of a mismatch. In a label repair any of them may be proposed again with "
                   "another value under the same name, unit and convention (`param_proposals`); every law whose rules read it "
                   "is checked again, and the change is kept only when none of them regresses.")
    for p in ps["params"]:
        out.append(f"- `{p['name']}` = {p['value']} {p['unit']} ({p['state']}; read by {', '.join(p['read_by'])}): {p['convention']}")
    return out


def explain_report(explain: Path, files: dict[str, Path], rule: str, binding: dict, reading: Path, lim: Limits,
                   window: tuple | list | None = None) -> tuple[dict | None, str, str]:
    """Explain's whole report of one grounding at the observations `--scan` chooses: within `window`
    ([start, end] trace milliseconds, passed as `--from <floor start> --to <ceil end>`) when given,
    else on the whole trace. Returns the report, Explain's output as printed, and an error (empty when
    the report was read)."""
    import math
    refuse_if_deferred("Explain on a recording")
    cmd = [str(explain), "--manifest", str(files["manifest"]), "--reading", str(reading), "--rule", rule]
    for name, track in binding.items():
        cmd += ["--bind", f"{name}={track}"]
    cmd += ["--scan"]
    if window is not None:
        cmd += ["--from", str(math.floor(window[0])), "--to", str(math.ceil(window[1]))]
    cmd += ["--json", str(files["trace"])]
    try:
        with slot(lim):
            p = subprocess.run(cmd, capture_output=True, text=True, timeout=lim.explain_s, preexec_fn=_limit(lim.memory_gb))
    except subprocess.TimeoutExpired:
        return None, "", f"explain did not finish within {lim.explain_s:.0f} s"
    if p.returncode != 0:
        return None, "", p.stderr.strip()[-400:]
    try:
        return json.loads(p.stdout), p.stdout, ""
    except json.JSONDecodeError as e:
        return None, "", f"explain output is not JSON: {e}"


def margins_of(report) -> list[dict]:
    """The margins Explain gives in a report, over its groundings in report order (a grounding without
    them, as an older Explain prints it, gives none)."""
    groundings = report.get("groundings") if isinstance(report, dict) else None
    return [m for g in groundings or [] if isinstance(g, dict) for m in g.get("margins") or [] if isinstance(m, dict)]


def run_explain(explain: Path, files: dict[str, Path], rule: str, binding: dict, reading: Path, lim: Limits,
                artifacts: Path | None = None, rid: str | None = None, window: tuple | list | None = None) -> Evidence:
    """Explain's report of one grounding at the observations `--scan` chooses, within the label's
    `window` when given, else on the whole trace (`explain_report`). The evidence names the recording
    `rid` (its key among several datasets), by default the trace's folder name."""
    refuse_if_deferred("Explain on a recording")
    rid = rid or files["trace"].parent.name
    report, text, error = explain_report(explain, files, rule, binding, reading, lim, window)
    if error:
        return Evidence(rid, rule, binding, False, error=error)
    kept = ""
    if artifacts is not None:
        artifacts.mkdir(parents=True, exist_ok=True)
        name = f"{rid}__{rule}__{'_'.join(f'{k}{v}' for k, v in binding.items())}.json"
        (artifacts / name).write_text(text, encoding="utf-8")
        kept = str(artifacts / name)
    small, pruned = prune(report, lim.evidence_chars)
    return Evidence(rid, rule, binding, True, small, pruned, kept)


def outcome_of(scored: list[scoring.Scored], complete: bool = True) -> str:
    eligible = [s for s in scored if s.label is not None]
    if not complete:
        return "incomplete"
    if any(s.status == "mismatch" for s in eligible):
        return "mismatch"
    if any(s.status in FAILED for s in eligible):
        return "failed"
    if any(scoring.library_actionable(s) for s in eligible):
        return "undecided"
    return "aligned" if eligible and all(s.status == "match" for s in eligible) else "unverified"


def short_id(key: str) -> str:
    """How evidence names a recording: the first 12 digits of its id, or, for a recording of one of
    several datasets (`<dataset key>:<recording id>`), its dataset key and the first 12 of its id."""
    k, sep, rid = key.partition(":")
    return f"{k}:{rid[:12]}" if sep else key[:12]


def per_dataset(chk: LawCheck) -> dict[str, dict]:
    """For a check over several datasets: per dataset key, the outcome and coverage of the law over
    that dataset's recordings alone, as a check on that dataset by itself gives them; empty for a
    check over one dataset."""
    groups: dict[str, list[scoring.Scored]] = {}
    for s in chk.scored:
        k, sep, _ = s.recording_id.partition(":")
        if not sep:
            return {}
        groups.setdefault(k, []).append(s)
    out = {}
    for k, ss in sorted(groups.items()):
        eligible = [s for s in ss if s.label is not None]
        out[k] = {"outcome": outcome_of(ss, chk.outcome != "incomplete"),
                  "coverage": {"eligible": len(eligible), "matched": sum(s.status == "match" for s in eligible)},
                  "counts": scoring.summary(ss)["counts"]}
    return out


def check_law(law_id: str, rules: list[str], law_of: dict[str, str], ds: dataset_mod.Dataset | dataset_mod.Datasets, monitor: Path,
              explain: Path | None, reading: Path, lim: Limits = Limits(), artifacts: Path | None = None,
              unavailable: dict[str, str] | None = None, incomplete: list[str] | tuple = (),
              permissions: set[str] | frozenset = frozenset()) -> LawCheck:
    """Run the law's expected `rules` (every rule `law_of` maps to the law) on every training
    recording of the law, score each, and explain each eligible recording that does not match.
    `unavailable` maps an expected rule that is not run to its state (not accepted, fenced). A rule
    that fails on a recording is not run again; the rules that finished there keep their results."""
    refuse_if_deferred("the label check of a law")
    expected = sorted(r for r, law in law_of.items() if law == law_id)
    if sorted(rules) != expected:
        raise ValueError(f"{law_id}: the rules given {sorted(rules)} are not the law's expected rules {expected}")
    unavailable = {r: s for r, s in (unavailable or {}).items() if r in expected}
    runnable = [r for r in expected if r not in unavailable and r not in permissions]   # a permission is never violated: outside the check
    rows = [r for r in ds.rows if r["law_id"] == law_id]
    notes: list[str] = [f"{r}: not run ({s})" for r, s in sorted(unavailable.items())]
    notes += [f"{r}: a permission, outside the label check" for r in expected if r in permissions]
    if incomplete:
        notes.append(f"rule sets the run declares incomplete (never deciding where a missing rule could): {', '.join(incomplete)}")
    if not expected:
        notes.append("the law's final plan has no node: nothing was generated for it")

    def one(row: dict):
        rid = row["recording_id"]
        files = ds.files(rid)
        lab = ds.label(rid)
        per_rule, failures = {}, {}
        for r in runnable:
            lines, failure = run_rule(monitor, files, r, reading, lim, incomplete)
            if failure:
                failures[r] = failure
            else:
                per_rule[r] = lines
        results = scoring.rule_results(merge_reports(per_rule)) if per_rule else {}
        declared = json.loads(Path(files["manifest"]).read_text(encoding="utf-8")).get("atoms", {})
        s = scoring.score(rid, law_id, lab.verdict, results, law_of, declared=declared, failed=failures, window=lab.window_ms)
        if lab.window_ms is not None and results:
            results = scoring.windowed(results, lab.window_ms)     # the groundings explained are judged on the window
        if failures:
            s.note = "; ".join(f"{r}: {f}" for r, f in sorted(failures.items()))
        ev: list[Evidence] = []
        if explain is not None and lab.verdict is not None and s.status != "match" and s.failure is None and results:
            for r in expected:
                x = results.get(r)
                if not x or x.support == "unsupported":
                    continue
                deciding = [g for g in x.judged if g.verdict == x.verdict]
                ordered = deciding + [g for g in x.judged if g.verdict != x.verdict]
                for g in ordered[:lim.explain_groundings]:
                    ev.append(run_explain(explain, files, r, g.binding, reading, lim, artifacts, rid, lab.window_ms))
                if len(ordered) > lim.explain_groundings:
                    left = max(0, len(deciding) - lim.explain_groundings)
                    notes.append(f"{short_id(rid)} {r}: {len(ordered) - lim.explain_groundings} of {len(ordered)} groundings "
                                 f"judging the ego not explained ({left} of them deciding the verdict {x.verdict})")
                if not x.judged:
                    notes.append(f"{short_id(rid)} {r}: no grounding binds the ego, so nothing to explain "
                                 "(the rule never engaged the subject)")
        # what a matched recording would give for its margins: each rule's first grounding deciding its verdict
        asks = [] if s.status != "match" or lab.verdict is None or s.failure is not None or not results else \
            [(rid, files, r, g.binding, lab.window_ms) for r in expected
             for x in [results.get(r)] if x and x.support != "unsupported"
             for g in [next((g for g in x.judged if g.verdict == x.verdict), None)] if g is not None]
        return s, ev, asks

    def margin(ask):
        rid, files, r, binding, window = ask
        report, _text, error = explain_report(explain, files, r, binding, reading, lim, window)
        return rid, r, binding, margins_of(report) if not error else [], error

    with ThreadPoolExecutor(max(1, lim.jobs)) as pool:
        out = list(pool.map(one, rows))
        scored = [s for s, _, _ in out]
        complete = bool(expected) and not unavailable
        outcome = outcome_of(scored, complete)
        margins: dict[str, list[dict]] = {}
        if explain is not None and outcome in REPAIR_OUTCOMES:   # evidence for the repair only: no status or outcome reads it
            for rid, r, binding, ms, error in pool.map(margin, [a for _, _, asks in out for a in asks]):
                if error:
                    notes.append(f"{short_id(rid)} {r}: margins of the matched recording unavailable ({error[:200]})")
                elif ms:
                    margins.setdefault(rid, []).append({"rule": r, "binding": binding, "margins": ms})
    return LawCheck(law_id, expected, outcome, scored, [e for _, ev, _ in out for e in ev], ds.data_version, notes,
                    margins=margins)


#: The outcomes that send a law to a label repair; every other outcome gives the law no label repair
#: goal, whatever else it is repaired for.
REPAIR_OUTCOMES = ("mismatch", "undecided")


def goal_for(outcome: str) -> str:
    """The repair goal of a law's outcome: a coverage repair for an undecided law, else a semantic one."""
    return "coverage" if outcome == "undecided" else "labelled semantic"


#: The most lines `deciding_facts` gives a recording.
DECIDING_FACTS_MAX = 8


def deciding_facts(evidence: list[Evidence]) -> list[str]:
    """The facts that decided a recording's derivations, each in one line, taken from the Explain
    reports as they are: every temporal operator with the observation that decides it, the extent its
    deciding operand held there (`held_from_ms`, `held_to_ms`, `held_observations`) and the comparisons of
    that operand as Explain walks it there, both sides with their values (at most `OPERAND_COMPARISONS`),
    the shortest hold first, and every margin Explain gives for the observation it chose (its `choice_notes`). A pruned report is read whole from the
    file the check kept (`artifact`), so the facts do not depend on the pruning. At most
    `DECIDING_FACTS_MAX` lines, two of them kept for margins; nothing is computed from the trace."""
    holds, margins = {}, []

    def walk(node, rule: str):
        if isinstance(node, dict):
            w = node.get("window")
            if isinstance(w, dict) and w.get("held_observations") is not None:
                key = (rule, w.get("op"), w.get("decided_at_ms"), w.get("held_from_ms"), w.get("held_to_ms"))
                holds.setdefault(key, (w["held_observations"], str(node.get("head", ""))[:80], node.get("value"),
                                       operand_comparisons(node.get("children"))))
            for k, v in node.items():
                if k == "choice_notes" and isinstance(v, list):
                    margins.extend(f"- {rule}: {n}" for n in v if "(margin " in str(n) and f"- {rule}: {n}" not in margins)
                elif isinstance(v, (dict, list)):
                    walk(v, rule)
        elif isinstance(node, list):
            for x in node:
                walk(x, rule)

    for e in evidence:
        walk(whole_report(e), e.rule)
    lines = [f"- {rule}: `{op}` = {value}, decided at {at} ms ({head}): its deciding operand held {lo}–{hi} ms, "
             f"{n} observation(s)" + "".join(f"; there `{h}` is {v} ({lt} {o} {rt})" for h, v, lt, o, rt in cmps)
             for (rule, op, at, lo, hi), (n, head, value, cmps)
             in sorted(holds.items(), key=lambda kv: (kv[1][0], kv[0][0], kv[0][2] or 0))]
    margins = margins[:2]
    return lines[:DECIDING_FACTS_MAX - len(margins)] + margins


def whole_report(e: Evidence):
    """An evidence record's report as Explain gave it: a pruned one read whole from the file the check
    kept (`artifact`), else what the record holds."""
    if e.pruned and e.artifact and Path(e.artifact).is_file():
        try:
            return json.loads(Path(e.artifact).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            pass
    return e.report


MARGIN_KINDS = {"deepest_violation": "deepest violation", "closest_in_window": "closest to its bound in the window",
                "closest_compliance": "closest compliance"}
MARGINS_HEAD = ("Margins in the window (per comparison site of each rule, over the label window or the whole trace: the "
                "deepest violation and, for the same comparison, the observation where it came closest to its bound, "
                "whether it held there or not; or, with no violation, the closest a compliant comparison came to its "
                "bound; values as Core computes them for the rule):")


def margin_text(m: dict) -> str:
    """One margin as the evidence states it: its kind, instant, both sides with their terms, and the difference."""
    lhs, rhs = m.get("lhs") or {}, m.get("rhs") or {}
    return (f"{MARGIN_KINDS.get(m.get('kind'), m.get('kind'))} at {m.get('at_ms')} ms: `{lhs.get('term')}` = {lhs.get('text')} "
            f"{m.get('op')} {rhs.get('text')} = `{rhs.get('term')}` (difference {m.get('difference')}, relative {m.get('relative')})")


def margin_lines(evidence: list[Evidence]) -> list[str]:
    """The margins of a recording's Explain reports (`margins_of`), one line each, with the rule and binding."""
    out = []
    for e in evidence:
        bind = ", ".join(f"{k}={v}" for k, v in e.binding.items())
        out += [f"- {e.rule} ({bind}): {margin_text(m)}" for m in margins_of(whole_report(e))]
    return out


#: The most comparisons of a deciding operand a line of `deciding_facts` gives.
OPERAND_COMPARISONS = 2


def operand_comparisons(children) -> list[tuple]:
    """The comparisons of a temporal operator's operand as Explain walks it at the deciding observation
    (its `children`, not those of a temporal operator nested in it): (head, value, left side, operator,
    right side), each side as Explain prints it, at most `OPERAND_COMPARISONS`."""
    out = []

    def walk(node):
        if len(out) >= OPERAND_COMPARISONS:
            return
        if isinstance(node, list):
            for x in node:
                walk(x)
        elif isinstance(node, dict) and "window" not in node:
            c = node.get("cmp")
            if isinstance(c, dict):
                out.append((str(node.get("head", ""))[:120], node.get("value"), (c.get("lhs") or {}).get("text"), c.get("op"),
                            (c.get("rhs") or {}).get("text")))
            walk(node.get("children"))

    walk(children)
    return out


def render_evidence(chk: LawCheck) -> str:
    """The `## Label mismatches` block for the planner: the contract, the goal (`goal_for` of an
    outcome in `REPAIR_OUTCOMES`; for any other outcome, that the check gives the law no label repair
    goal and its results are context only), the fixed comparison set, the parameters the law's rules
    read with their values, and each eligible recording that does not match with its margins
    (`margin_lines`), its deciding facts (`deciding_facts`) and its derivations. No trace, video or
    mapping."""
    eligible = [s for s in chk.scored if s.label is not None]
    if chk.outcome not in REPAIR_OUTCOMES:
        goal = " The label check gives this law no label repair goal: its results are context only."
    else:
        goal = f" Repair goal: {goal_for(chk.outcome)}."
    c = labels.CONTRACT
    windows = {s.recording_id: s.window for s in eligible if s.window is not None}
    out = ["## Label mismatches", "",
           f"Law: {chk.law_id}. Rules checked together: {', '.join(chk.rules)}.{goal}"
           + (f" The rules rest on the approved abstraction(s) {', '.join(chk.abstractions)}: their verdicts are partial "
              "coverage, compared with the labels like any other." if chk.abstractions else "")
           + (" The rules read a duration from the trace's samples (`durationWithin`): their verdicts judge the time the "
              "samples show, not a proof of the continuous state between frames; this is not partial coverage, and these "
              "recordings count in the comparison like any other." if chk.sampled_duration else ""),
           (f"Label contract: a label judges the {c['subject']} (the trace's subject) over the {c['scope']}; "
            "violated = the situation was violated at least once, compliant = every occurrence complied, "
            "not_applicable = the situation never arose for the subject." if not windows else
            f"Label contract (window): a label judges the {c['subject']} (the trace's subject) within its recording's "
            "label window only, given with each recording below in trace milliseconds; the trace before the window is "
            "history the rules read, and a violation outside the window is not compared. violated = the situation was "
            "violated at least once within the window; not_violated = it was not (compliant or not applicable alike, "
            "either verdict agrees). The verdicts below are judged on the window."),
           f"Fixed comparison set: {len(eligible)} labelled recording(s) of this law (data version {chk.data_version[:12]}); "
           f"{chk.coverage['matched']} match. Every match must stay a match and no decided recording may become undecided, "
           "with one exception: a mismatch may become unknown when every reason it is then unknown is the data's (a reason "
           "whose handling is `data`, or a `value_missing` reason whose atom the source declares observed while the "
           "recording's own source report finds the entity or relation missing); that recording is then no longer wrong, "
           "and it is not a match.", ""]
    counts = {k: sum(s.status == k for s in eligible) for k in scoring.STATUSES if any(s.status == k for s in eligible)}
    out.append("Statuses: " + ", ".join(f"{k} {v}" for k, v in counts.items()))
    out += parameters_block(chk.parameters)
    for s in eligible:
        if s.status == "match":
            continue
        out += ["", f"### Recording {short_id(s.recording_id)}: label {s.label}, the law's verdict {s.verdict}, status {s.status}"]
        if s.window is not None:
            out.append(f"Label window: {s.window[0]:g}–{s.window[1]:g} ms.")
        if s.note:
            out.append(s.note)
        if s.partial:
            out.append(f"Partial: {', '.join(f['node'] for f in s.failed)} did not finish, so the law has no verdict here "
                       "and the recording is not compared with its label; the rules below are those that finished.")
        if s.found_violation:
            out.append(f"Found violation, not a verdict: {', '.join(s.found_violation['nodes'])} proved a violation; "
                       f"the recording stays {s.status}.")
        for r, x in sorted(s.rules.items()):
            out.append(f"- {r}: verdict {x.get('verdict')}, support {x.get('support')}"
                       + (f", absent {', '.join(x.get('absent', []))}" if x.get("absent") else ""))
        own = [e for e in chk.evidence if e.recording_id == s.recording_id and e.ok]
        margins = margin_lines(own)
        if margins:
            out += [MARGINS_HEAD] + margins
        facts = deciding_facts(own)
        if facts:
            out.append("Deciding facts (read from the derivations below, shortest hold first; each temporal operator with the "
                       "observation that decides it, how long its operand kept its value there, and the operand's comparisons "
                       "there with both sides):")
            out += facts
        if s.blockers:
            out.append("Why it is unknown (each reason, its kind and who its evidence points at: `library` is a "
                       "repair's to remove; `data`, `harness` and `aggregate` are not removed by "
                       "changing what the rule means; `investigate` is shown to be neither side's):")
            out += [f"  - {b['rule']}: `{b['reason'] or '(no reason)'}` — {b['class']}, {b['handling']}"
                    + (f"; {b['evidence']}" if b.get("evidence") else "")
                    + (f"; {b['observations']} observation(s)" if b.get("observations") else "")
                    for b in s.blockers]
        for e in chk.evidence:
            if e.recording_id != s.recording_id:
                continue
            bind = ", ".join(f"{k}={v}" for k, v in e.binding.items())
            if e.ok:
                head = f"Derivation of {e.rule} for {bind} (Explain, exact values"
                head += "; lists cut where marked `omitted`, the whole report kept by the harness)" if e.pruned else ")"
                out += [head + ":", "```json", json.dumps(e.report, ensure_ascii=False), "```"]
            else:
                out.append(f"Derivation of {e.rule} for {bind} unavailable: {e.error}")
    for n in chk.notes:
        out.append(f"Note: {n}")
    return "\n".join(out) + "\n"


# ---------------------------------------------------------------------------------------------
# Training inside the loop (`label_repair`): the comparison set fixed at the run's start, the check
# of a law on a candidate library, and the non-regression check of a repair transaction
# ---------------------------------------------------------------------------------------------
#: What a repair may set out to improve, each with its own measure of progress (`progress`).
REPAIR_GOALS = ("labelled semantic", "performance", "coverage")
#: The statuses that decide a plain label: agreement or disagreement.
DECIDED = ("match", "mismatch")


def contract_version() -> str:
    return _digest(labels.CONTRACT)


#: The files `scoring_version` digests, by name and content, in this order, relative to the pipeline tree.
SCORING_FILES = ("recorded/scoring.py", "recorded/labels.py", "harness/phases/label_check.py", "library/Explain.lean")


def scoring_version(root: Path | None = None) -> str:
    """The digest of the code that turns monitor reports into statuses and outcomes: the verdict joins
    and statuses, the label reading, this module, and the Explain source whose reports are the
    evidence of a mismatch (`SCORING_FILES`). Read under the pipeline tree `root`; when None, this
    checkout's modules and the Explain source of the library in force."""
    import hashlib
    from ..store import paths
    files = ([root / rel for rel in SCORING_FILES] if root is not None else
             [Path(scoring.__file__), Path(labels.__file__), Path(__file__), paths.LIBRARY / "Explain.lean"])
    h = hashlib.sha256()
    for f in files:
        h.update(f.name.encode()); h.update(f.read_bytes() if f.is_file() else b"(missing)")
    return h.hexdigest()


def bound_limits(lim: Limits) -> dict:
    """The execution limits a score depends on (the scheduling's concurrency is not one)."""
    return {k: v for k, v in asdict(lim).items() if k != "jobs"}


def comparison_set(ds: dataset_mod.Dataset | dataset_mod.Datasets, law_ids: set[str], lim: Limits | None = None) -> dict:
    """What a run's label checks are fixed on, read from the files themselves: every recording of the
    dataset for each of `law_ids`, and among them the eligible ones (a plain label: an explicit
    verdict); per recording its expected verdict, the digest of its label fields in the index, of its
    trace and of its source's manifest; the digest of the index, the dataset's split and the
    library's active split; the data version, the label contract, the scoring version and the
    execution limits. A trace or manifest
    whose digest differs from the one the dataset states is refused (`ValueError`). Over several
    datasets (`Datasets`) the recordings are keyed `<dataset key>:<recording id>`, the data version and
    the index digest are those of the whole, `datasets` holds each dataset's own data version, index
    digest and split, and `dataset` their locations."""
    from ..store import paths
    laws: dict[str, dict] = {}
    cases: dict[str, dict] = {}
    bad = []
    for row in ds.rows:
        if row["law_id"] not in law_ids:
            continue
        rid, files = row["recording_id"], ds.files(row["recording_id"])
        lab = ds.label(rid)
        e = laws.setdefault(row["law_id"], {"recordings": [], "eligible": []})
        e["recordings"].append(rid)
        if lab.verdict is not None:
            e["eligible"].append(rid)
        c = {"law": row["law_id"], "verdict": lab.verdict, "label": _digest([lab.recorded_label, lab.verdict]),
             "trace": _file_sha(files["trace"]), "manifest": _file_sha(files["manifest"])}
        for k, want in ds.expected_sha256(rid).items():
            if want != c[k]:
                bad.append(f"{rid}: its {k} is not the one the dataset states")
        cases[rid] = c
    if bad:
        raise ValueError("the dataset's files differ from its index: " + "; ".join(bad[:6]))
    active = paths.LIBRARY / "splits" / "ACTIVE"
    several = isinstance(ds, dataset_mod.Datasets)
    return {"data_version": ds.data_version, "dataset": ds.paths if several else str(ds.path), "label_contract": contract_version(),
            **({"datasets": ds.identities()} if several else {}),
            "scoring": scoring_version(), "index": ds.index_sha256(), "split": ds.meta.get("split"),
            "library_split": active.read_text(encoding="utf-8").strip() if active.exists() else None,
            "limits": bound_limits(lim or Limits()), "laws": {k: laws[k] for k in sorted(laws)}, "cases": cases}


def jobs_for(memory_gb: float) -> int:
    """How many monitor or Explain processes run at once: as many as the memory available holds at
    the per-process cap, at least one, at most one per processor."""
    import os
    try:
        avail = next(int(l.split()[1]) for l in Path("/proc/meminfo").read_text().splitlines() if l.startswith("MemAvailable:")) / (1 << 20)
    except (OSError, StopIteration, ValueError):
        return 1
    return max(1, min(os.cpu_count() or 1, int(avail // max(memory_gb, 1e-9))))


@dataclass
class Training:
    """What an in-loop label check runs with: the dataset, the run's fixed comparison set, the budgets,
    and the files' sizes and times as this launch hashed them (`check_inputs`)."""
    dataset: dataset_mod.Dataset | dataset_mod.Datasets
    fixed: dict
    limits: Limits = field(default_factory=Limits)
    seen: dict = field(default_factory=dict)
    # recording id → its source report, bound to the fixed set's files: reported, and read by the label
    # non-regression check for its one excuse only (`data_side`)
    sources: dict = field(default_factory=dict)

    def source_summary(self, law: str) -> dict:
        """The source report of the law's recordings in the fixed set (`recorded.source_check.summary`)."""
        return source_check.summary({r: self.sources.get(r) for r in self.fixed["laws"].get(law, {}).get("recordings", [])})

    def data_side(self, rid: str, blocker: dict) -> bool:
        """Whether a blocker of recording `rid` is data-side (`data_side_blocker`), read against that
        recording's own source report."""
        return data_side_blocker(blocker, self.sources.get(rid))

    def versions(self) -> dict:
        """The label versions a candidate is bound to."""
        return {"data": self.fixed["data_version"], "label_contract": self.fixed["label_contract"], "scoring": self.fixed["scoring"],
                "limits": _digest(self.fixed["limits"])}

    def bind(self, txn) -> None:
        """Bind a candidate to the versions its label checks rest on; a candidate bound to others is refused."""
        want = self.versions()
        clash = {k: v for k, v in want.items() if txn.bound.get(k) not in (None, v)}
        if clash:
            raise ValueError(f"candidate {txn.id} is bound to other label versions: {sorted(clash)}")
        txn.bind(**want)

    def check_inputs(self, rids: list[str]) -> None:
        """Before recordings are consumed: the index that holds their labels is the one fixed (its
        digest, read again: small) and each trace and source manifest is the file this launch hashed
        (its size and modification time unchanged); else `ValueError`, nothing is scored."""
        if self.dataset.index_sha256() != self.fixed["index"]:
            raise ValueError("the dataset's index (its labels) changed since the run fixed its comparison set")
        for rid in rids:
            files = self.dataset.files(rid)
            for k in ("trace", "manifest"):
                st = files[k].stat() if files[k].exists() else None
                if (st and (st.st_size, st.st_mtime_ns)) != self.seen.get((rid, k)):
                    raise ValueError(f"{rid}: its {k} changed since this launch checked it")


def training_context(run_dir: Path, law_ids: list[str], dataset_path) -> Training:
    """The comparison set fixed when a run starts (`comparison_set.json` in the run's directory) on the
    dataset or datasets `dataset_path` names (`recorded.dataset.open_datasets`),
    read from the files' content at every launch: the first launch writes it; a later launch whose
    labels, traces, manifests, index, splits, data version, label contract, scoring version or
    execution limits differ is refused before anything runs, and nothing of the run is rewritten.
    The concurrency of the monitor and Explain is set from the memory available (`jobs_for`).
    Each recording of the set gets its source report once (`source_check.json` in the run's
    directory, bound to the trace and manifest digests the set fixes): a report, which no status,
    outcome or route reads; the label non-regression check reads its case `iii` findings for its one
    excuse only (`Training.data_side`)."""
    refuse_if_deferred("the training context")
    from ..store import jsonl
    import dataclasses
    lim = Limits()
    lim = dataclasses.replace(lim, jobs=min(lim.jobs, jobs_for(lim.memory_gb)))
    ds = dataset_mod.open_datasets(dataset_path)
    try:
        now = comparison_set(ds, set(law_ids), lim)
    except ValueError as e:
        raise SystemExit(f"[loop] {e}")
    f = run_dir / "comparison_set.json"
    was = jsonl.read_json(f, None)
    if was is not None:
        # the dataset's location is recorded, not compared: its content is (data version, index, every case's digests),
        # so a clone that keeps the same dataset elsewhere resumes
        changed = [k for k in sorted(set(was) | set(now)) if k not in ("cases", "laws", "dataset") and was.get(k) != now.get(k)]
        changed += ["laws"] if was.get("laws") != now.get("laws") else []
        changed += [f"recording {r}" for r in sorted(set(was.get("cases", {})) | set(now["cases"]))
                    if was.get("cases", {}).get(r) != now["cases"].get(r)][:6]
        if changed:
            raise SystemExit(f"[loop] the run's comparison set was fixed on other inputs ({', '.join(changed)} changed); "
                             "start a new run id — nothing of this run was rewritten")
    else:
        jsonl.write_atomic(f, json.dumps(now, indent=1, ensure_ascii=False))
    seen = {}
    for rid in now["cases"]:
        for k in ("trace", "manifest"):
            p = ds.files(rid)[k]
            seen[(rid, k)] = (p.stat().st_size, p.stat().st_mtime_ns) if p.exists() else None
    fixed = was or now
    sources = source_check.ensure(run_dir / "source_check.json", ds, sorted(fixed["cases"]),
                                  {r: {"trace": c["trace"], "manifest": c["manifest"]} for r, c in fixed["cases"].items()},
                                  jobs=SOURCE_CHECK_JOBS)
    return Training(ds, fixed, lim, seen, sources)


def build_tools(library: Path) -> tuple[Path, Path]:
    """The monitor and Explain of a library, built there."""
    from ..lean import lean
    code, out = lean.lake_build(library, ["monitor", "explain"])
    if code != 0:
        raise RuntimeError("the monitor or explain does not build:\n" + out[-1500:])
    return library / ".lake/build/bin/monitor", library / ".lake/build/bin/explain"


def check_in_candidate(txn, ctx: Training, laws: dict[str, list[str]], unavailable: dict[str, str], out: Path) -> dict[str, LawCheck]:
    """Each law's label check on a candidate library: its registry and monitor built in the
    candidate, each law's expected rules (`laws`, its final plan) run on its recordings, every check
    bound to the candidate's versions (the label versions bound first) and to the run's fixed set,
    which the scored recordings must equal. Each check and its evidence are written under `out`."""
    refuse_if_deferred("the label check in a candidate")
    from ..lean import index_sync
    from ..store import paths
    ctx.bind(txn)
    checks = {}
    with txn.inside():
        index_sync.write_index()
        monitor, explain = build_tools(paths.LIBRARY)
        versions = txn.versions()
        incomplete = run_incomplete(txn.view, live=txn.ledger)
        for law, rules in sorted(laws.items()):
            ctx.check_inputs(ctx.fixed["laws"].get(law, {}).get("recordings", []))
            chk = check_law(law, sorted(rules), {r: law for r in rules}, ctx.dataset, monitor, explain, txn.view.reading_file,
                            ctx.limits, out / "explain", unavailable, incomplete,
                            {i for i, rec in txn.view.all_nodes().items() if rec.get("permission")})
            fixed = ctx.fixed["laws"].get(law, {"recordings": [], "eligible": []})
            scoring.summary(chk.scored, expected=fixed["recordings"])            # the scored set is the fixed set, or nothing is scored
            got = sorted(s.recording_id for s in chk.scored if s.label is not None)
            if got != sorted(fixed["eligible"]):
                raise ValueError(f"{law}: the eligible recordings differ from the run's fixed set")
            chk.versions = versions
            chk.source_check = ctx.source_summary(law)
            chk.parameters = law_parameters(txn.view.all_nodes(), sorted(rules), txn.view.reading_file)
            checks[law] = chk
            write_check(chk, out)
    return checks


def reuse_key(txn, law: str, rules) -> str:
    """What a law's label check on a candidate reads, as one digest: its key (`loop.label_key`: the
    contexts of its plan's closure and its fixed recordings), the rules it runs, those not run with
    why, and the rule sets the candidate's ledger leaves incomplete."""
    from ..loop import context_base, label_key, semantic_inputs
    nodes = txn.view.all_nodes()
    unavailable = {i: ("fenced" if (nodes.get(i) or {}).get("fenced") else "not in the candidate")
                   for i in rules if i not in nodes or (nodes.get(i) or {}).get("fenced")}
    with txn.inside():
        key = label_key(txn.run, law, list(rules), base=context_base(txn.view.opts, semantic_inputs(txn.view.opts)),
                        view=txn.view, reading=txn.reading)
        incomplete = run_incomplete(txn.view, live=txn.ledger)
    return _digest({"label": key, "rules": sorted(rules), "unavailable": unavailable, "incomplete": sorted(incomplete)})


def write_check(chk: LawCheck, out: Path) -> dict[str, str]:
    """A check's record and its evidence block under `out`; returns their paths."""
    paths_ = {"check": out / "laws" / f"{chk.law_id}.json", "evidence": out / "evidence" / f"{chk.law_id}.md"}
    for p in paths_.values():
        p.parent.mkdir(parents=True, exist_ok=True)
    paths_["check"].write_text(json.dumps(chk.to_dict(), indent=1) + "\n", encoding="utf-8")
    paths_["evidence"].write_text(render_evidence(chk), encoding="utf-8")
    return {k: str(v) for k, v in paths_.items()}


def eligible_rows(chk) -> dict[str, dict]:
    """Recording id → scored row (as a record) over the plain labels of a check (a `LawCheck` or its record)."""
    rows = chk.to_dict()["scored"] if isinstance(chk, LawCheck) else chk.get("scored", [])
    return {s["recording_id"]: s for s in rows if s.get("label") is not None}


def eligible_statuses(chk) -> dict[str, str]:
    """Recording id → status over the plain labels of a check (a `LawCheck` or its record)."""
    return {r: s["status"] for r, s in eligible_rows(chk).items()}


def data_side_blocker(blocker: dict, report: dict | None) -> bool:
    """Whether a blocker (`scoring.blockers_of`) is the data's to remove, read against its recording's
    own source report (`recorded.source_check`): its handling is `data` (the source declares the atom
    absent or for the subject only, a declaration, sampling or identity gap, an unsupported rule), or
    it is a `value_missing` blocker (`absent_atom:<accessor>`) whose atom, the longest atom of the
    report's findings the accessor spells (`scoring.atom_of`), has a case `iii` finding there: the
    source declares the atom observed and the entity or relation is missing. A report with no
    findings (none, or unreadable) excuses no `value_missing` blocker."""
    if blocker.get("handling") == "data":
        return True
    kind, _, accessor = str(blocker.get("reason") or "").partition(":")
    if blocker.get("class") != "value_missing" or kind != "absent_atom":
        return False
    findings = [f for f in (report or {}).get("findings") or [] if isinstance(f, dict) and f.get("atom")]
    atom = scoring.atom_of(accessor, dict.fromkeys(f["atom"] for f in findings))
    return atom is not None and any(f["atom"] == atom and f.get("case") == "iii" for f in findings)


def compare(prev, new, goal: str | None = None, data_side: Callable[[str, dict], bool] | None = None) -> dict:
    """A candidate's check of a law against the law's last committed check, over the fixed eligible
    set: no match may be lost and no decided recording may become undecided; with `goal`, the repair's
    own target must be met (`progress`). Progress and alignment are reported apart: meeting a goal does
    not make the law aligned, which only `outcome` says.

    With `data_side` (recording id, blocker → whether the blocker is the data's to remove; the label
    non-regression check gives `Training.data_side`, which reads the recording's source report for
    its case `iii` findings), a recording committed as a `mismatch` whose candidate status is
    `unknown`, with at least one blocker and every blocker data-side, is excused: not undecided, listed
    under `excused` and in `reasons` as information, and resolved for the `labelled semantic` goal.
    Every other decided recording that becomes undecided still fails. Without it (None), no recording
    is excused."""
    rows = eligible_rows(new)
    p, n = eligible_statuses(prev) if prev else {}, {r: s["status"] for r, s in rows.items()}
    limits = lambda c: ((c.versions if isinstance(c, LawCheck) else (c or {}).get("versions", {})) or {}).get("limits")
    if goal == "performance" and limits(prev) != limits(new):
        reasons = ["a performance goal compares runs under the same execution limits; these differ"]
        return {"ok": False, "lost": [], "undecided": [], "excused": [], "goal": goal, "goal_met": False, "progress": reasons[0],
                "outcome": new.outcome if isinstance(new, LawCheck) else new.get("outcome"),
                "coverage": {"eligible": len(n), "matched": sum(s == "match" for s in n.values())}, "reasons": reasons}
    lost = sorted(r for r, s in p.items() if s == "match" and n.get(r) != "match")
    excused = sorted(r for r, s in p.items() if data_side is not None and s == "mismatch" and n.get(r) == "unknown"
                     and rows[r].get("blockers") and all(data_side(r, b) for b in rows[r]["blockers"]))
    undecided = sorted(r for r, s in p.items() if s in DECIDED and n.get(r) not in DECIDED and r not in excused)
    met, why = progress(goal, p, n, excused) if goal else (None, "")
    reasons = [f"match lost: {r}" for r in lost] + [f"decided, now undecided: {r} ({p[r]} → {n.get(r)})" for r in undecided]
    reasons += [f"excused: {r} (mismatch → unknown, every blocker data-side)" for r in excused]
    if goal and not met:
        reasons.append(f"repair goal `{goal}` not met: {why}")
    return {"ok": not lost and not undecided and (goal is None or bool(met)), "lost": lost, "undecided": undecided,
            "excused": excused, "goal": goal, "goal_met": met, "progress": why,
            "outcome": new.outcome if isinstance(new, LawCheck) else new.get("outcome"),
            "coverage": {"eligible": len(n), "matched": sum(s == "match" for s in n.values())}, "reasons": reasons}


def progress(goal: str, p: dict[str, str], n: dict[str, str], excused: Iterable[str] = ()) -> tuple[bool, str]:
    """Whether a repair met its goal, from the eligible statuses before (`p`) and after (`n`):
    - labelled semantic: a recording that was a mismatch is a match, or is `excused` (`compare`: a
      mismatch now unknown on data-side blockers only);
    - performance: a recording that passed a deadline or crashed now completes, every decided one unchanged;
    - coverage: more recordings are decided, every decided one unchanged."""
    if goal not in REPAIR_GOALS:
        raise ValueError(f"unknown repair goal {goal!r}")
    kept = all(n.get(r) == s for r, s in p.items() if s in DECIDED)
    if goal == "labelled semantic":
        fixed = sorted(r for r, s in p.items() if s == "mismatch" and n.get(r) == "match")
        gone = sorted(r for r in excused if p.get(r) == "mismatch" and n.get(r) == "unknown")
        why = f"{len(fixed)} mismatch(es) now match" + (f": {', '.join(fixed)}" if fixed else "")
        if gone:
            why += f"; {len(gone)} mismatch(es) now unknown on data-side blockers only: {', '.join(gone)}"
        return bool(fixed or gone), why
    if goal == "performance":
        done = sorted(r for r, s in p.items() if s in scoring.FAILURES and n.get(r) not in scoring.FAILURES)
        return bool(done) and kept, f"{len(done)} recording(s) now complete" + ("" if kept else "; a decided recording changed")
    before, after = sum(s in DECIDED for s in p.values()), sum(s in DECIDED for s in n.values())
    return after > before and kept, f"decided {before} → {after}" + ("" if kept else "; a decided recording changed")


def committed_checks(run_dir: Path, label_states: dict[str, dict]) -> dict[str, dict]:
    """Each routed law's last committed check (its record), what a repair is compared with. A law
    never checked has none; a check its state names that is missing, unreadable, of another law, or
    not the one recorded (its digest) is a data-integrity failure, never an empty baseline."""
    from ..store import jsonl
    out = {}
    for law, st in label_states.items():
        if not st.get("check"):
            continue
        f = run_dir / st["check"]
        if not f.is_file():
            raise jsonl.DataIntegrityError(f, None, f"the committed label check of `{law}` is missing")
        rec = jsonl.read_json(f, None)
        if not isinstance(rec, dict) or rec.get("law_id") != law:
            raise jsonl.DataIntegrityError(f, None, f"not the committed label check of `{law}`")
        if st.get("check_sha") and st["check_sha"] != _file_sha(f):
            raise jsonl.DataIntegrityError(f, None, f"the committed label check of `{law}` is not the one recorded")
        out[law] = rec
    return out


def label_hook(ctx: Training, prior: dict[str, dict], plans: dict[str, list[str]], target: str | None = None,
               goal: str = "labelled semantic"):
    """The candidate transaction's label non-regression check, for every law the change reaches (and
    `target`, the law under repair): each law's rules, the whole of its authoritative final plan
    (`plans`, law → node ids: never inferred from what the candidate still holds, so a withdrawn node
    leaves the law incomplete), checked on the candidate and compared with its last committed check
    (`prior`, law → record, as `committed_checks` reads it);
    it passes only when no match is lost and no decided recording becomes undecided, a mismatch now
    unknown on data-side blockers only excused (`compare` with `Training.data_side`, which reads the
    recording's source report for its case `iii` findings), and for `target` only when its `goal` is
    met. The candidate must be bound to the run's label versions before it is verified (`Training.bind`). Each check is kept on the candidate (`label_checks`) for the caller
    to publish with its commit. A candidate re-verifying another (`Candidate.reuse`) takes that one's
    check of a law whose inputs are unchanged (`reuse_key`) and compares it again with the check
    established now."""
    from .candidate import CheckResult

    def hook(txn, aff) -> list:
        laws = sorted(set(aff.laws) | ({target} if target else set()))
        want = {k: v for k, v in ctx.versions().items() if k != "limits"}
        if any(txn.bound.get(k) != v for k, v in want.items()):
            return [CheckResult("label_non_regression", law, "unavailable", ["the candidate is not bound to the run's label versions"])
                    for law in laws]
        missing = [law for law in laws if law not in plans]
        if missing:
            return [CheckResult("label_non_regression", law, "unavailable", ["no authoritative plan of the law was given"]) for law in laws]
        nodes = txn.view.all_nodes()
        rules = {law: list(plans[law]) for law in laws}
        unavailable = {i: ("fenced" if (nodes.get(i) or {}).get("fenced") else "not in the candidate")
                       for law in laws for i in rules[law] if i not in nodes or (nodes.get(i) or {}).get("fenced")}
        was = getattr(txn, "reuse", None)              # the candidate this one re-verifies: a check on the same inputs is its
        kept = {law: was.label_checks[law] for law in laws if was is not None and law in was.label_checks
                and reuse_key(was, law, was.label_checks[law].rules) == reuse_key(txn, law, rules[law])}
        try:
            checks = check_in_candidate(txn, ctx, {l: r for l, r in rules.items() if l not in kept}, unavailable, txn.area / "label") \
                if len(kept) < len(laws) else {}
        except (RuntimeError, ValueError) as e:
            return [CheckResult("label_non_regression", law, "unavailable", [str(e)[:500]]) for law in laws]
        for law, chk in kept.items():
            checks[law] = replace(chk, versions=txn.versions())
            write_check(checks[law], txn.area / "label")
        out = []
        for law in laws:
            cmp = compare(prior.get(law), checks[law], goal if law == target else None, ctx.data_side)
            txn.label_checks[law] = checks[law]
            details = cmp["reasons"] + [f"outcome {cmp['outcome']} ({cmp['coverage']['matched']}/{cmp['coverage']['eligible']} match; "
                                        "aligned only when every eligible recording matches)"]
            if cmp["goal"]:
                details.append(f"goal `{cmp['goal']}`: {cmp['progress']}")
            if law not in prior:
                details.append("no committed check of this law before: nothing to keep")
            if law in kept:
                details.append(f"reused from candidate {was.id}: what its label check reads is unchanged")
            out.append(CheckResult("label_non_regression", law, "pass" if cmp["ok"] else "fail", details))
        return out
    return hook


# ---------------------------------------------------------------------------------------------
# The frozen library a run is scored on
# ---------------------------------------------------------------------------------------------

def _library_files() -> list[Path]:
    from ..store import paths
    files = []
    for root in (paths.RULES_DIR, paths.CONCEPTS_DIR, paths.WITNESS_DIR, paths.CORE, paths.READINGS):
        if root.exists():
            files += sorted(p for p in root.rglob("*") if p.is_file())
    for name in ("TrafficSpec/Index.lean", "TrafficSpecWitness.lean", "TrafficSpec.lean", "Main.lean", "Explain.lean",
                 "lakefile.lean", "lean-toolchain", "lake-manifest.json", "splits/ACTIVE"):
        p = paths.LIBRARY / name
        if p.exists():
            files.append(p)
    return files


def frozen_manifest(run_dir: Path) -> dict:
    """The sha256 of every library file a score depends on (rules, concepts, witnesses, Core, the
    registries, the monitor and explain sources, the build files, the active split, the readings)
    and of the run's own reading and state."""
    import hashlib
    from ..store import paths
    sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
    out = {str(p.relative_to(paths.LIBRARY)): sha(p) for p in _library_files()}
    for name in ("reading.json", "state.json"):
        if (run_dir / name).exists():
            out[f"run/{name}"] = sha(run_dir / name)
    return out


def freeze(run_dir: Path) -> Path:
    """Record the library as the run left it: `frozen/manifest.json` and a copy of every file it
    names under `frozen/snapshot/`, from which the library can be restored."""
    import shutil
    from ..store import paths
    fdir = run_dir / "frozen"
    if fdir.exists():
        shutil.rmtree(fdir)
    (fdir / "snapshot").mkdir(parents=True)
    man = frozen_manifest(run_dir)
    for rel in man:
        src = run_dir / rel[4:] if rel.startswith("run/") else paths.LIBRARY / rel
        dst = fdir / "snapshot" / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
    (fdir / "manifest.json").write_text(json.dumps(man, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    return fdir


def drift(run_dir: Path) -> list[str]:
    """How the library and the run's reading and state differ from the run's frozen manifest: a
    missing freeze, and every file added, removed or changed since."""
    f = run_dir / "frozen" / "manifest.json"
    if not f.exists():
        return [f"{run_dir.name} has no frozen library (the loop writes it when it stops)"]
    was, now = json.loads(f.read_text(encoding="utf-8")), frozen_manifest(run_dir)
    return ([f"added since the freeze: {k}" for k in sorted(set(now) - set(was))]
            + [f"removed since the freeze: {k}" for k in sorted(set(was) - set(now))]
            + [f"changed since the freeze: {k}" for k in sorted(k for k in set(was) & set(now) if was[k] != now[k])])
