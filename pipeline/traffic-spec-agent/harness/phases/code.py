"""Code: one session per accepted node writes the rule and the witness; the harness gates it.

The session starts from two files the harness wrote (`skeleton.py`): every declaration the gate
compares, the parameters as terms, the four scenarios with their verdicts. It is shown the Core
surface, the contracts of what its record claims and of what those read, the run's reading (the values its witnesses must be built against), and the most recent node of a
formally accepted law as a worked example. Core is readable, not writable; the harness is neither.
A repair that codes again a record the run accepted Lean for starts instead from the files as they
are (`prior_block`): it is shown the change from the accepted record, the skeletons only as the
reference for the declarations, and is asked to change only what the record's change requires.
"""
from __future__ import annotations
import json
from pathlib import Path
from ..checks import gate
from ..lean import index_sync, lean, skeleton, surface
from ..model import acquisition, definitions as definitions_mod, nodeid, ontology
from ..store import jsonl, paths
from ..store.gaps import GapLedger
from ..agents import render, session
from ..model.blueprint import Node, ConceptRecord
from ..model.reading import Reading
from ..store.state import Run, base_view
from . import validate as validate_phase

PLACEHOLDERS = ("node", "files", "core_surface", "contracts", "reading", "example", "skeletons", "gate", "rule_path", "witness_path", "node_id",
                "core_dir", "anchors", "aggregate_atom", "prior")
PLACEHOLDERS_CONCEPT = ("concept", "files", "core_surface", "contracts", "example", "skeletons", "gate", "concept_path", "witness_path", "concept_id",
                        "mode", "core_dir", "anchors", "prior")
SESSION_FAILED = "SESSION_FAILED"     # the session never ran; not a verdict on the node


def _files_digest(rels: tuple[str, ...]) -> str | None:
    """The digest of a candidate's two files as they are in the library, or None when one is missing."""
    import hashlib
    h = hashlib.sha256()
    for rel in rels:
        p = paths.LIBRARY / rel
        if not p.exists():
            return None
        h.update(rel.encode()); h.update(p.read_bytes())
    return h.hexdigest()


def task_context(run: Run, kind: str, ident: str, raw: dict, reading: Reading, catalogue: dict | None = None) -> str | None:
    """The admission key a task's gate ran on: the candidate record's context (what it calls and
    composes, the reading values it reads, Core and the ontology) and the gate's implementation,
    computed from the candidate as given, before it is accepted. In a candidate transaction, Core and
    the ontology are the production digests it opened on (`base`), so the key does not depend on
    where the candidate lies. `catalogue` (`{"nodes", "concepts"}`) is the view the task is coded in,
    by default the published records: in the loop, its own law's siblings gated in the same iteration
    and not yet published are in it, so their records and files are part of the key."""
    from . import integrate as integrate_phase
    from ..loop import semantic_inputs
    try:
        base = getattr(run, "base", None) or {k: v for k, v in semantic_inputs(run.opts).items() if k in ("core", "ontology")}
        return integrate_phase.admission_key(run, kind, ident, reading, base,
                                             record=raw, catalogue=catalogue or {"nodes": run.all_nodes(), "concepts": run.all_concepts()})
    except (ValueError, KeyError, OSError):
        return None


#: The composed nodes a task's key was computed with, beside its verdict (`run_code`).
COMPOSED = "composed.json"
#: The digest of the skeletons the harness wrote for a task's session (`_record_skeleton`).
SKELETON = "skeleton.json"
#: How many of a task's session gate runs were not counted against its budget (`_gate_from_cli`).
UNCOUNTED = "gate_runs_uncounted.txt"


def _record_skeleton(work: Path, rels: tuple[str, ...]) -> None:
    """Keep the digest of the skeletons just written, so the session's gate can tell a run on the
    untouched skeletons."""
    (work / SKELETON).write_text(json.dumps({"digest": _files_digest(rels)}), encoding="utf-8")


def _finished_verdict(d: Path, rels: tuple[str, ...], context: str | None = None, required=()) -> gate.Verdict | None:
    """The verdict a task directory already holds, when the loop was interrupted after the gate:
    the task is finished and a resume applies its outcome instead of coding it again. A failing
    verdict rolled its files back already. A verdict is reused only on the context its gate ran on
    (`context`, the task's admission key); `OK` only while both candidate files are in the library
    as the gate passed them. `SESSION_FAILED` (the session never ran) and `INFRA` (the toolchain or the
    run's own stop kept the gate from judging the candidate) decide nothing, and are not reused. A
    verdict whose key was computed without one of the nodes the record composes (`required`, against
    the `composed.json` beside it) has no whole dependency key and is not reused either."""
    f = d / "verdict.json"
    if not f.exists():
        return None
    if required:
        try:
            had = set(json.loads((d / COMPOSED).read_text(encoding="utf-8")))
        except (OSError, ValueError, TypeError):
            had = set()
        if not set(required) <= had:
            return None
    try:
        v = json.loads(f.read_text(encoding="utf-8"))
    except json.JSONDecodeError:
        return None
    if v.get("verdict") in (SESSION_FAILED, gate.INFRA):
        return None
    extras = v.get("extras", {})
    if extras.get("context") != context:
        return None
    if v.get("verdict") == "OK" and (not extras.get("candidate_digest") or extras.get("candidate_digest") != _files_digest(rels)):
        return None
    return gate.Verdict(v["verdict"], v.get("details", []), extras=extras)


def _save_verdict(d: Path, v: gate.Verdict, rels: tuple[str, ...], context: str | None = None) -> None:
    v.extras["context"] = context
    if v.verdict == "OK":
        v.extras["candidate_digest"] = _files_digest(rels)
    (d / "verdict.json").write_text(json.dumps(v.to_dict(), ensure_ascii=False, indent=1), encoding="utf-8")


def last_task(run: Run, ident: str) -> Path | None:
    """The record's most recent task directory of an earlier iteration that holds a verdict."""
    name = concept_dirname(ident) if nodeid.is_concept_id(ident) else ident
    done = [p.parent for p in run.dir.glob(f"iter-*/code/{name}/verdict.json") if int(p.parent.parent.parent.name[5:]) < run.iteration]
    return max(done, key=lambda p: p.parent.parent.name) if done else None


#: Written into a task directory whose session changed files outside its own once those files are
#: found back at the digests its `baseline.json` holds: that violation no longer pauses the run.
SCOPE_RESTORED = "scope_restored.json"
#: The `stray` entry of a production tree that moved and whose changed files could not be named:
#: restored only when the whole tree's digest is again the recorded one.
WHOLE_TREE = "<the production tree, unnamed>"


def scope_unrestored(run: Run) -> dict[str, list[str]]:
    """The run's coding tasks whose session changed files outside its own (a `SCOPE_VIOLATION` verdict
    naming them under `stray`) and whose library is not yet restored, each with the files still not
    at the digest the task's `baseline.json` recorded before the session (absent where it was absent).
    The task's own rollback restores only its two files; the others are the operator's to restore,
    file by file, never by a restore of the whole tree, which would undo other tasks' work. Only that
    restoration lifts the pause: a task found restored here is marked (`SCOPE_RESTORED`, written by
    this check alone) and never checked again, so a later legitimate change to one of those files
    pauses nothing. Reopening a law clears its scope count (`SCOPE_BOUND`), never this check: it is no
    acceptance of the files as they are. Empty: no coding session starts from a library a session
    left dirty."""
    pending = []
    for f in sorted(run.dir.glob("iter-*/code/*/verdict.json")):
        if (f.parent / SCOPE_RESTORED).exists():
            continue
        try:
            v = json.loads(f.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            continue
        stray = v.get("extras", {}).get("stray") if v.get("verdict") == "SCOPE_VIOLATION" else None
        if stray:
            pending.append((f.parent, stray))
    if not pending:
        return {}
    from .candidate import _sha
    now, out = gate.repo_digest(paths.LIBRARY.parent), {}          # the tree that holds the library, as the candidate's baseline digests it
    digest_of = lambda p: _sha(now) if p == WHOLE_TREE else now.get(p)
    for d, stray in pending:
        before = json.loads((d / "baseline.json").read_text(encoding="utf-8"))
        left = [p for p in stray if digest_of(p) != before.get(p)]
        if left:
            out[str(d)] = left
        else:
            (d / SCOPE_RESTORED).write_text(json.dumps({"files": stray}), encoding="utf-8")
    return out


def _saved_candidate(saved: Path | None, rels: tuple[str, ...], context: str | None, verdict: str = gate.GATE_TIMEOUT) -> Path | None:
    """`saved` when it holds a candidate whose gate ended with `verdict` on this same context, with both
    files kept: gated again as it is, it needs no new coding session. `GATE_TIMEOUT`: the evaluation's
    cost (a deadline, or a resource failure reproduced in isolation; not a panic), in an earlier task;
    `INFRA`: a gate the toolchain or the run's stop kept from judging, in the task's own directory. Its context is the task's admission key (the
    record, what it calls and composes, the reading values it reads, Core, the ontology and the gate's
    implementation), so any change to those codes the record again."""
    if saved is None or context is None:
        return None
    try:
        v = json.loads((saved / "verdict.json").read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return None
    ok = (v.get("verdict") == verdict and not v.get("extras", {}).get("panic")
          and v.get("extras", {}).get("context") == context and all((saved / "final" / r).is_file() for r in rels))
    return saved if ok else None


def _gate_saved(d: Path, rels: tuple[str, ...], saved: Path, context: str | None, run_gate, rollback_) -> gate.Verdict:
    """Gate the saved candidate again, at the same deadline, without a session: its files enter the
    library as they were gated, and the verdict names the task they come from."""
    for rel in rels:
        p = paths.LIBRARY / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes((saved / "final" / rel).read_bytes())
    (d / "rerun_of.txt").write_text(str(saved), encoding="utf-8")
    print(f"[code] {d.name}: gating again the candidate saved in {saved}; no session")
    v = run_gate()
    v.extras["rerun_of"] = str(saved)
    _save_verdict(d, v, rels, context)
    if v.verdict != "OK":
        rollback_()
    return v


def node_dir(run: Run, node_id: str) -> Path:
    return run.iter / "code" / node_id


def _keep_before(work: Path, rels: tuple[str, ...]) -> None:
    """Copy the files a session is about to overwrite into the task directory, so a failure
    restores them rather than deleting them."""
    for rel in rels:
        p = paths.LIBRARY / rel
        if p.exists():
            dst = work / "before" / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(p.read_bytes())


def _restore(work: Path, baseline: dict[str, str], rels: tuple[str, ...], keep_final: bool = True) -> None:
    """Every file back to its state before the session: restored from `before/` when it existed,
    removed when it did not. What a gated candidate left is kept under `final/`, for a repair session
    to read; `final/` is written once, from the candidate, so a second rollback never overwrites it.
    A session that never finished (`keep_final=False`) left no candidate: nothing is kept."""
    for rel in rels:
        p = paths.LIBRARY / rel
        dst = work / "final" / rel
        if keep_final and p.exists() and not dst.exists():
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(p.read_bytes())
    for rel in rels:
        p = paths.LIBRARY / rel
        kept = work / "before" / rel
        if gate.lib_rel(rel) in baseline and kept.exists():
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(kept.read_bytes())
        elif gate.lib_rel(rel) not in baseline and p.exists():
            p.unlink()
    with lean.library_lock(paths.LIBRARY):
        index_sync.write_index()


def _start(work: Path, rels: tuple[str, ...]) -> dict[str, str]:
    """The task's baseline. The first start keeps the files the session will overwrite and opens the
    attempt's gate budget; a later start (a resume of a task whose session did not finish) first puts
    the files back as they were before it, so nothing an earlier launch wrote is taken for the
    baseline, and the gate budget continues."""
    first = not (work / "baseline.json").exists()
    if not first:
        _restore(work, json.loads((work / "baseline.json").read_text(encoding="utf-8")), rels, keep_final=False)
    baseline = gate.repo_digest()
    (work / "baseline.json").write_text(json.dumps(baseline), encoding="utf-8")
    if first:
        (work / "gate_runs.txt").write_text("0", encoding="utf-8")
        _keep_before(work, rels)
    return baseline


def _cut_off_relaunch(work: Path, rels: tuple[str, ...], budget: int) -> str:
    """Before relaunching a coding session that was cut off: its files keep the candidate it left,
    and it may run the gate at least half its budget again (the runs it left, if more). Returns what
    the relaunch's prompt adds: that the files hold that candidate, the budget, and the verdict of
    the last gate run the cut-off launch made. The same text is kept as `relaunch_note.md`."""
    floor = -(-budget // 2)
    f = work / "gate_runs.txt"
    used = int(f.read_text().strip() or 0) if f.exists() else 0
    if used > budget - floor:
        f.write_text(str(budget - floor), encoding="utf-8")
    left = budget - min(used, budget - floor)
    last = work / "last_gate.json"
    try:
        v = json.loads(last.read_text(encoding="utf-8")) if last.exists() else None
    except json.JSONDecodeError:
        v = None
    verdict = ("its last gate run returned " + v["verdict"] + "".join(f"\n  - {x}" for x in v.get("details", [])[:8])
               if v else "it ran no gate")
    files = "".join(f"- `{(paths.LIBRARY / r).resolve()}`\n" for r in rels)
    note = ("\n\n## This is a relaunch after a cut-off\n\n"
            "The previous launch of this session was cut off before it finished. The two files no longer hold what is "
            "shown of them above: they hold the candidate that launch left, which you continue from:\n" + files +
            f"\nThis task has used {used} gate run(s); this launch may run the gate {left} more time(s). "
            f"Before it was cut off, {verdict}\n(the files may have changed after that run).\n")
    (work / "relaunch_note.md").write_text(note, encoding="utf-8")
    return note


def _task_files(work: Path, registry: dict | None) -> None:
    """What a gate run from this task directory registers: the accepted ids plus this task's."""
    if registry is not None:
        (work / "registry.json").write_text(json.dumps(registry), encoding="utf-8")


def tolerate(work: Path, files: list[str], fresh: bool = False) -> None:
    """Files of the pipeline that a gate run from this task directory does not count as changed by
    its session (`concurrent.json`, keyed as the repository digest keys them): those of the other
    tasks running beside it, and those the loop writes for them. `fresh` replaces what an earlier
    launch left; otherwise `files` are added to the list, which the gate reads afresh at every run."""
    work.mkdir(parents=True, exist_ok=True)
    have = set() if fresh else gate.task_concurrent(work)
    jsonl.write_atomic(work / "concurrent.json", json.dumps(sorted(have | set(files))))


def rollback(node_id: str, baseline: dict[str, str], work: Path) -> None:
    _restore(work, baseline, (nodeid.rule_path(node_id), nodeid.witness_path(node_id)))


def gate_cli(run: Run, node_id: str) -> str:
    return f"python -m harness gate --run_id {run.opts.run_id} --node_id {node_id}"


def reading_table(node: Node, reading: Reading) -> str:
    """The node's parameters with the run's values (a witness is evaluated against these), and the aggregates."""
    out = ["| parameter | value | unit | convention |", "|---|---|---|---|"]
    for name in node.params():
        p = reading.params.get(name)
        if p is None:
            out.append(f"| `{name}` | (absent from the reading: the gate reports CHECK_FAIL until the operator adds it) | | |")
        else:
            out.append(f"| `{name}` | {p.get('value')} | {p.get('unit', '')} | {p.get('convention', '')} |")
    claimed = {c.split("=", 1)[1] for c in node.claimed_atoms() if c.startswith("ru.aggregate=")}
    aggs = [a for a in reading.data.get("aggregates", []) if a.get("id") in claimed]
    if aggs:
        out += ["", "Admitted aggregates the node claims (a witness's road user is a member when it carries an included class; "
                "one carrying only an unresolved class makes the atom unknown):", ""]
        out += [f"- `{a['id']}`: included {', '.join(a.get('included', [])) or '(none)'}; unresolved {', '.join(a.get('unresolved', [])) or '(none)'}" for a in aggs]
    out += ["", f"The catalogue is `{reading.path.relative_to(paths.REPO) if reading.path.is_relative_to(paths.REPO) else reading.path}` (read-only). "
            "Values enter a witness's geometry only: a `forbid` scene breaks the bound by a clear margin, a `permit` scene keeps it by one."]
    return "\n".join(out) + "\n"


def contracts_block(run: Run, rec: Node | ConceptRecord, catalogue: dict | None = None) -> str:
    """The contracts a coding session writes by, from the run's ontology and catalogue through the
    one gloss path the concept reviewer and its judges are shown: for a node, every id it claims,
    the atoms its claimed primitives and concepts read, its declared facts and its compositions (each
    from the composed record in `catalogue`, the view the node is coded in); for
    a concept, every atom, primitive and concept its elements map to and the
    atoms those primitives and concepts read."""
    onto = ontology.load(run.opts.ontology)
    if isinstance(rec, Node):
        glosses = validate_phase.glosses_for(rec, onto, run, (catalogue or {}).get("nodes"))
    else:
        concepts = run.all_concepts()
        ids = validate_phase.claimed_closure(rec, onto) | rec.refs()
        for cid in rec.refs():
            ids |= set((concepts.get(cid) or {}).get("reads", []))
        glosses = validate_phase.glosses_of(sorted(ids), onto, run)
    return "### Contracts\n\n" + validate_phase.contracts_table(glosses)


def worked_example(run: Run) -> str:
    """The two files of the most recent unfenced node of a law this run's ledger holds `accepted`, a node
    that acceptance named, as the pattern to follow; the skeletons alone when there is none. A node that
    only passed its gate, or one inherited from a base run, is no example."""
    entries = run.law_entries
    if entries is None:
        from ..store.ledger import Entry, _load
        entries = _load(run.ledger_file, Entry, "law")
    for nid in reversed(list(run.accepted_nodes)):
        e = entries.get(Node(run.accepted_nodes[nid]).law)
        if nid in run.fenced or e is None or e.state != "accepted" or nid not in e.nodes:
            continue
        rp, wp = paths.LIBRARY / nodeid.rule_path(nid), paths.LIBRARY / nodeid.witness_path(nid)
        if rp.exists() and wp.exists():
            return (f"An accepted node of this library, `{nid}` — its header records its reading, its formulas use only "
                    f"claimed names, its witnesses are built scenes:\n\n```lean\n-- library/{nodeid.rule_path(nid)}\n"
                    + rp.read_text(encoding="utf-8") + f"\n```\n\n```lean\n-- library/{nodeid.witness_path(nid)}\n"
                    + wp.read_text(encoding="utf-8") + "\n```\n")
    return "(no node accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)\n"


def write_skeletons(node: Node) -> tuple[str, str]:
    rule_rel, wit_rel = nodeid.rule_path(node.id), nodeid.witness_path(node.id)
    r, w = skeleton.rule_skeleton(node), skeleton.witness_skeleton(node)
    for rel, text in ((rule_rel, r), (wit_rel, w)):
        p = paths.LIBRARY / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")
    return r, w


#: What the files line of a repair's prompt says of the two files (`prior_block`).
REPAIR_FILES = ("- both files exist already and are not the skeletons: they hold the Lean the run accepted for the record "
                "before this repair revised it (below), with the Lean change the repair wrote where one is shown — "
                "your work is the change the revised record asks of them\n")


def _diff(was: str, now: str, was_name: str, now_name: str) -> str:
    import difflib
    return "\n".join(difflib.unified_diff(was.splitlines(), now.splitlines(), was_name, now_name, n=1, lineterm=""))


def prior_block(prior: dict, raw: dict, rels: tuple[str, ...]) -> str:
    """What a repair's coder is shown of the change it codes, beside the files it starts from: the
    change from the record the run accepted (`prior["record"]`) to the revised record `raw`, without
    the fields the harness writes onto a record, and, where the files differ from those the run
    accepted (`prior["files"]`), that difference: the Lean the repair wrote and the gate refused."""
    from ..store.state import NOT_SEMANTIC

    def as_json(rec: dict) -> str:
        return json.dumps({k: v for k, v in rec.items() if k not in NOT_SEMANTIC}, ensure_ascii=False, indent=1, sort_keys=True, default=str)
    rec = _diff(as_json(prior["record"]), as_json(raw), "accepted record", "revised record")
    out = ["### The record's change", "", f"```diff\n{rec}\n```" if rec else "(none: the record is the accepted one)", ""]
    lean = [x for x in (_diff(prior["files"].get(rel, ""), (paths.LIBRARY / rel).read_text(encoding="utf-8"),
                              f"library/{rel} (accepted)", f"library/{rel} (in the file)") for rel in rels) if x]
    if lean:
        out += ["### The Lean change the repair wrote, which the gate refused", "", "```diff\n" + "\n".join(lean) + "\n```", ""]
    return "\n".join(out)


def repair_start(rels: tuple[str, ...], texts: tuple[str, ...]) -> str:
    """The skeletons block of a repair's prompt (`prior_block`): the two files as the task starts
    from them, then the skeletons the harness writes from the revised record, which are not in the
    files and are the reference for every declaration the gate compares."""
    return ("The two files as this task starts from them:\n\n"
            + "".join(f"```lean\n-- library/{rel} (as it is now)\n{(paths.LIBRARY / rel).read_text(encoding='utf-8')}\n```\n\n" for rel in rels)
            + "The skeletons the harness writes from the revised record. They are not in the files; the declarations the gate "
              "compares are theirs:\n\n"
            + "\n".join(f"```lean\n-- library/{rel} (the skeleton, not written)\n{t}\n```\n" for rel, t in zip(rels, texts)))


def run_code(run: Run, node: Node, reading: Reading, registry: dict | None = None, saved: Path | None = None,
             catalogue: dict | None = None, prior: dict | None = None) -> gate.Verdict:
    """One coding session for a node, then the harness's own gate call. `registry` names the ids
    the gate registers (the accepted ones and this node); `saved` an earlier task whose candidate is
    gated again instead of a session when `_saved_candidate` admits it, and so is a candidate the task's
    own directory keeps from a gate that did not judge it (`INFRA`). The files its scope check does
    not count are the caller's to record (`tolerate`). `prior` (`{"record", "files"}`): the record's
    accepted version and the files the run accepted for it, given by a repair that codes the record
    again; the session then starts from the files as they are, not from the skeletons, and is shown
    `prior_block`."""
    d = node_dir(run, node.id)
    d.mkdir(parents=True, exist_ok=True)
    rels = (nodeid.rule_path(node.id), nodeid.witness_path(node.id))
    context = task_context(run, "node", node.id, node.raw, reading, catalogue)
    required = sorted({str(c.get("rule")) for c in node.dependencies() if c.get("rule")})
    done = _finished_verdict(d, rels, context, required)
    if done is not None:                                     # a resume: the session ran and the gate decided
        print(f"[code] {node.id}: reusing the {done.verdict} verdict of the finished session")
        return done
    nodes_now = (catalogue or {}).get("nodes") if catalogue else run.all_nodes()
    (d / COMPOSED).write_text(json.dumps(sorted(r for r in required if r in nodes_now)), encoding="utf-8")
    (d / "node.json").write_text(json.dumps(node.raw, ensure_ascii=False, indent=1), encoding="utf-8")
    _task_files(d, registry)
    only_nodes = None if registry is None else sorted(set(registry.get("nodes", [])) | {node.id})
    only_concepts = None if registry is None else registry.get("concepts")
    baseline = _start(d, rels)
    again = _saved_candidate(saved, rels, context) or _saved_candidate(d, rels, context, gate.INFRA)
    if again is not None:
        return _gate_saved(d, rels, again, context, lambda: gate.run_gate(node, reading, baseline, d, budget_used=0, budget=run.opts.gate_budget + 1,
                                                                           accepted_concepts=run.all_concepts(),
                                                                           acquisition=run.opts.acquisition_profile),
                           lambda: rollback(node.id, baseline, d))
    rule_rel, wit_rel = rels
    if prior is None:
        rule_text, wit_text = write_skeletons(node)
    else:
        rule_text, wit_text = skeleton.rule_skeleton(node), skeleton.witness_skeleton(node)
    _record_skeleton(d, rels)
    if not run.opts.dry_run:
        with lean.library_lock(paths.LIBRARY):
            index_sync.write_index(only_nodes=only_nodes, only_concepts=only_concepts)
            code, out = lean.lake_build(paths.LIBRARY, ["TrafficSpec.Index", nodeid.rule_module(node.id), nodeid.witness_module(node.id)])
        (d / "prewarm.log").write_text(out, encoding="utf-8")
        if code:
            print(f"[code] warning: the skeleton of {node.id} does not build; see prewarm.log")
    rule_abs, wit_abs = (paths.LIBRARY / rule_rel).resolve(), (paths.LIBRARY / wit_rel).resolve()
    files = (f"- rule: `{rule_abs}` — `namespace {nodeid.rule_namespace(node.id)}`, `def rule : Rule`\n"
             f"- witness: `{wit_abs}` — `namespace {nodeid.witness_namespace(node.id)}`, `def scenarios : List Scenario`\n"
             f"- imports: the rule file imports `TrafficSpec.Core.Language.Rule` only; the witness file imports `{nodeid.rule_module(node.id)}` and `TrafficSpec.Core.Evidence.Builders`\n"
             + ("- both files exist already, written by the harness from the node (below); they build, and every declaration the gate compares is filled in — your work is the formulas and the scenes\n"
                if prior is None else REPAIR_FILES))
    skeletons = (f"```lean\n-- library/{rule_rel} (as written by the harness)\n{rule_text}\n```\n\n"
                 f"```lean\n-- library/{wit_rel} (as written by the harness)\n{wit_text}\n```\n") if prior is None else repair_start(rels, (rule_text, wit_text))
    gate_text = (f"Run exactly this command, nothing more and nothing else:\n\n```\n{gate_cli(run, node.id)}\n```\n\nIt prints the verdict and its details. The verdicts on your files: "
                 + ", ".join(gate.VERDICTS) + f". `{gate.INFRA}` is not one: the toolchain or the run did not let the gate judge your files. Budget: {run.opts.gate_budget} runs; the harness re-runs the gate itself after you stop, on the files as they are then.\n")
    prompt = render.render("code.md", {
        "node": json.dumps(node.raw, ensure_ascii=False, indent=1) + "\n\n" + GapLedger.for_run(paths.GAPS_DIR, run).cited_block(node.raw)
                + definitions_mod.render_sources(definitions_mod.source_records(run, node.definition_sources()), definitions_mod.SOURCES_HEADING),
        "files": files, "core_surface": surface.core_surface(run.all_concepts(), claimed=node.claimed_atoms()), "contracts": contracts_block(run, node, catalogue),
        "reading": reading_table(node, reading) + acquisition.standard_note(getattr(run.opts, "acquisition_profile", None)),
        "example": worked_example(run), "skeletons": skeletons, "gate": gate_text,
        "rule_path": str(rule_abs), "witness_path": str(wit_abs), "node_id": node.id,
        "core_dir": str(paths.CORE.resolve()),
        "anchors": ontology.anchors_text(ontology.load(run.opts.ontology), lean=True),
        "aggregate_atom": ontology.AGGREGATE.replace(".", "_"),
        "prior": "" if prior is None else prior_block(prior, node.raw, rels)}, sections={"repair": prior is not None})
    prompt += f"\n\n## Where to write\n\nWorking directory: `{d.resolve()}`. Write `task_result.md` there.\n"
    (d / "prompt.md").write_text(prompt, encoding="utf-8")
    if not run.opts.dry_run:
        try:
            session.run(prompt, cwd=d, out_dir=d, opts=run.opts, max_turns=run.opts.max_turns,
                        effort=run.opts.code_effort, label="session",
                        allow=session.code_allow([rule_abs, wit_abs], d, gate_cli(run, node.id)),
                        deny=session.deny_rules("code", run.opts.run_id), tools=session.CODE_TOOLS,
                        env=session.harness_env(run.opts.session_timeout),
                        relaunch=lambda: (_restore(d, baseline, rels, keep_final=False), write_skeletons(node) if prior is None else None),
                        relaunch_cut_off=lambda: _cut_off_relaunch(d, rels, run.opts.gate_budget))
        except session.SessionUnavailable as e:
            _restore(d, baseline, rels, keep_final=False)
            v = gate.Verdict(SESSION_FAILED, [str(e)])
            _save_verdict(d, v, rels, context)
            return v
    # the harness's own gate call decides; the session's calls were advice to itself
    v = gate.run_gate(node, reading, baseline, d, budget_used=0, budget=run.opts.gate_budget + 1,
                      accepted_concepts=run.all_concepts(), acquisition=run.opts.acquisition_profile)
    _save_verdict(d, v, rels, context)
    if v.verdict != "OK":
        rollback(node.id, baseline, d)
    return v


#: What a node coding session that finished on `OK` writes in its task directory for each doubt it left open.
NODE_REPORT = "node_report.json"
#: The run's record of every such doubt, and of every defect of a report's form, one row each.
DOUBTS = "coder_doubts.jsonl"
DOUBT_FIELDS = ("span", "why", "check")


def _report_doubts(node: Node, report: Path) -> tuple[list[dict], list[str]]:
    """The valid doubts of a node's report, and one problem per defect of its form: not JSON, not an
    object with a `doubts` list, an entry that is not an object, a field of `DOUBT_FIELDS` missing or
    not a non-empty string, a span that is not the node's. A defective entry is left out; the others are kept."""
    try:
        d = json.loads(report.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, ValueError) as e:
        return [], [f"{NODE_REPORT} cannot be read as JSON ({e})"]
    if not isinstance(d, dict) or not isinstance(d.get("doubts"), list):
        return [], [f"{NODE_REPORT} is not an object with a `doubts` list"]
    spans, kept, problems = node.spans(), [], []
    for i, x in enumerate(d["doubts"]):
        if not isinstance(x, dict):
            problems.append(f"doubt {i} is not an object")
            continue
        bad = [f for f in DOUBT_FIELDS if not isinstance(x.get(f), str) or not x[f].strip()]
        if bad:
            problems.append(f"doubt {i} lacks a non-empty string {', '.join(f'`{f}`' for f in bad)}")
        elif x["span"] not in spans:
            problems.append(f"doubt {i} names span `{x['span']}`, which is not a span of the node")
        else:
            kept.append({f: x[f] for f in DOUBT_FIELDS})
    return kept, problems


def coder_doubts(run: Run, node: Node, task: Path) -> list[str]:
    """The doubts a node coding session whose gate passed left in `task` (`NODE_REPORT`), recorded in
    the run's `DOUBTS`, one row per valid doubt and one per defect of the report's form, each once per
    iteration; returns the operator's line for each. No report: nothing. The report changes no
    verdict, record, attempt or budget."""
    report = task / NODE_REPORT
    if not report.is_file():
        return []
    kept, problems = _report_doubts(node, report)
    where = paths.stored(report)
    head = {"run": run.opts.run_id, "iteration": run.iteration, "law": node.law, "node": node.id}
    rows = [{**head, **x, "report": where} for x in kept] + [{**head, "problem": p, "report": where} for p in problems]
    f = run.dir / DOUBTS
    key = lambda r: tuple(r.get(k) for k in ("iteration", "node", "span", "why", "check", "problem"))
    have = {key(r) for r in jsonl.read_strict(f)}
    for r in rows:
        if key(r) not in have:
            jsonl.append_atomic(f, r); have.add(key(r))
    return ([f"`{node.law}` ({node.id}) coder's doubt on span {x['span']}: {x['why'][:240]} — recorded in {DOUBTS}; report {where}" for x in kept]
            + [f"`{node.law}` ({node.id}): its coder's {NODE_REPORT} is defective, not recorded as a doubt: {p}; report {where}" for p in problems])


def gate_from_cli(run_id: str, node_id: str) -> gate.Verdict:
    """The gate as the coding session calls it: counted against the budget, never authoritative, its
    verdict kept as `last_gate.json` for a relaunch after a cut-off, with the digest of the candidate
    it ran on. A run on files identical to the skeletons the harness wrote, or to the candidate of the
    session's previous gate run, is not counted, up to as many such runs as the budget allows; after
    those, it counts like any other, so a session's gate runs are at most twice its budget. `node_id`
    is a node id or a concept id. A session coding in a candidate (its environment names the candidate's directory)
    gates in the candidate: its library, its scope and its task directories."""
    import os
    from .candidate import CANDIDATE_ENV, CANDIDATE_ITER
    from ..store.state import stored_run_refusal
    area = os.environ.get(CANDIDATE_ENV)
    if not area:
        why = stored_run_refusal(run_id)                 # its raw version first: nothing of another version's run is read or written
        if why:
            raise SystemExit(f"run `{run_id}` cannot be gated by this harness: {why} — nothing of it was read or rewritten")
        return _gate_from_cli(run_id, node_id, paths.run_dir(run_id))
    sc = json.loads((Path(area) / "scope.json").read_text(encoding="utf-8"))
    with paths.at_library(Path(sc["tree"]) / "library"), gate.candidate_scope(gate.CandidateScope(Path(sc["tree"]), frozenset(sc["write_set"]))):
        return _gate_from_cli(run_id, node_id, Path(area), CANDIDATE_ITER, Path(sc["reading"]), sc["concepts"])


def _gate_from_cli(run_id: str, node_id: str, root: Path, pattern: str = "iter-*", reading: Path | None = None,
                   concepts: dict | None = None) -> gate.Verdict:
    run_root = paths.run_dir(run_id)
    dirname = concept_dirname(node_id) if nodeid.is_concept_id(node_id) else node_id
    iters = sorted(p for p in root.glob(pattern) if (p / "code" / dirname).exists())
    if not iters:
        return gate.Verdict("SCOPE_VIOLATION", [f"no task directory for {node_id} under {run_root}"])
    d = iters[-1] / "code" / dirname
    baseline = json.loads((d / "baseline.json").read_text(encoding="utf-8"))
    opts = json.loads((run_root / "options.json").read_text(encoding="utf-8"))
    used = int((d / "gate_runs.txt").read_text().strip() or 0)
    rels = ((nodeid.concept_path(node_id), nodeid.concept_witness_path(node_id)) if nodeid.is_concept_id(node_id)
            else (nodeid.rule_path(node_id), nodeid.witness_path(node_id)))
    now = _files_digest(rels)
    free = _uncounted(d, now, used, opts["gate_budget"])
    if free is None:
        (d / "gate_runs.txt").write_text(str(used + 1), encoding="utf-8")
    rd = Reading(reading or paths.local(opts["reading"]))
    catalogue = concepts if concepts is not None else cli_catalogue(run_id)
    if nodeid.is_concept_id(node_id):
        rec = ConceptRecord(json.loads((d / "concept.json").read_text(encoding="utf-8")))
        v = gate.run_concept_gate(rec, rd, baseline, d, used, opts["gate_budget"], mode=opts.get("mode", "train"),
                                  accepted={k: r for k, r in catalogue.items() if k != node_id} if concepts is not None else catalogue)
    else:
        node = Node(json.loads((d / "node.json").read_text(encoding="utf-8")))
        v = gate.run_gate(node, rd, baseline, d, used, opts["gate_budget"], accepted_concepts=catalogue,
                          acquisition=opts.get("acquisition_profile"))
    if free is not None:
        v.details.append(free)
    (d / "last_gate.json").write_text(json.dumps({"verdict": v.verdict, "details": v.details[:8], "candidate": now},
                                                 ensure_ascii=False), encoding="utf-8")
    return v


def _uncounted(d: Path, now: str | None, used: int, budget: int) -> str | None:
    """Whether a session's gate run on files of digest `now` goes uncounted: they are identical
    to the skeletons the harness wrote (`SKELETON`) or to the candidate of the previous gate run
    (`last_gate.json`), the budget is not spent, and fewer such runs than the budget went uncounted
    before. Returns the note the run's verdict carries, and records the run in `UNCOUNTED`; None
    when the run counts."""
    if now is None or used >= budget:
        return None
    def digest(name: str, key: str) -> str | None:
        try:
            return json.loads((d / name).read_text(encoding="utf-8")).get(key)
        except (OSError, ValueError, AttributeError):
            return None
    same = ("the skeletons the harness wrote" if digest(SKELETON, "digest") == now else
            "the files of your previous gate run" if digest("last_gate.json", "candidate") == now else None)
    f = d / UNCOUNTED
    spent = int(f.read_text().strip() or 0) if f.exists() else 0
    if same is None or spent >= budget:
        return None
    f.write_text(str(spent + 1), encoding="utf-8")
    return (f"this run was not counted against the budget: the two files are identical to {same} "
            f"({budget - spent - 1} more such run(s) go uncounted; after that they count)")


def cli_catalogue(run_id: str) -> dict[str, dict]:
    """The accepted concepts the run's own gate is given (`Run.all_concepts`): the run's committed
    snapshot and its base chain (`base_view`), each fenced version carrying `fenced`. Read without
    writing, so a coding session's gate never rewrites a record its owner commits."""
    view = base_view(run_id)
    return {k: {**v, "fenced": view["fenced"][k]} if k in view["fenced"] else v for k, v in view["concepts"].items()}


# ---------------------------------------------------------------------------------------------
# Concepts: one session per accepted concept record writes the concept and its witnesses.
# ---------------------------------------------------------------------------------------------
def concept_dirname(cid: str) -> str:
    return "concept__" + nodeid.concept_lean_name(cid)


def concept_dir(run: Run, cid: str) -> Path:
    return run.iter / "code" / concept_dirname(cid)


def rollback_concept(cid: str, baseline: dict[str, str], work: Path) -> None:
    _restore(work, baseline, (nodeid.concept_path(cid), nodeid.concept_witness_path(cid)))


def concept_example(run: Run, target: str | None = None) -> str:
    """The two files of the most recent concept a review accepted, as the pattern to follow: never a
    fenced version, never `target` (the concept being coded), and inside a candidate never one the
    candidate adds or changes and has not committed (`unverified_concepts`); the skeletons alone when
    there is none."""
    unverified = getattr(run, "unverified_concepts", ())     # set on a candidate's view only
    for cid, rec in reversed(list(run.all_concepts().items())):
        if cid == target or rec.get("fenced") or cid in unverified:
            continue
        cp, wp = paths.LIBRARY / nodeid.concept_path(cid), paths.LIBRARY / nodeid.concept_witness_path(cid)
        if cp.exists() and wp.exists():
            return (f"An accepted concept of this library, `{cid}` — its body uses only claimed names over its formals, "
                    f"its witnesses instantiate the formals with figures of their own:\n\n```lean\n-- library/{nodeid.concept_path(cid)}\n"
                    + cp.read_text(encoding="utf-8") + f"\n```\n\n```lean\n-- library/{nodeid.concept_witness_path(cid)}\n"
                    + wp.read_text(encoding="utf-8") + "\n```\n")
    return "(no concept accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)\n"


def write_concept_skeletons(rec: ConceptRecord, definition_text: str | None = None) -> tuple[str, str]:
    c_rel, w_rel = nodeid.concept_path(rec.id), nodeid.concept_witness_path(rec.id)
    c, w = skeleton.concept_skeleton(rec, definition_text), skeleton.concept_witness_skeleton(rec)
    for rel, text in ((c_rel, c), (w_rel, w)):
        p = paths.LIBRARY / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")
    return c, w


def run_code_concept(run: Run, rec: ConceptRecord, reading: Reading, registry: dict | None = None,
                     saved: Path | None = None, prior: dict | None = None) -> gate.Verdict:
    """One coding session for a concept, then the harness's own gate call; `registry` and `saved` as
    for a node (`run_code`), and so is `prior`: a repair coding again a concept the run accepted Lean
    for starts from the files as they are and is shown `prior_block`."""
    d = concept_dir(run, rec.id)
    d.mkdir(parents=True, exist_ok=True)
    rels = (nodeid.concept_path(rec.id), nodeid.concept_witness_path(rec.id))
    context = task_context(run, "concept", rec.id, rec.raw, reading)
    done = _finished_verdict(d, rels, context)
    if done is not None:
        print(f"[code] {rec.id}: reusing the {done.verdict} verdict of the finished session")
        return done
    (d / "concept.json").write_text(json.dumps(rec.raw, ensure_ascii=False, indent=1), encoding="utf-8")
    _task_files(d, registry)
    only_nodes = None if registry is None else registry.get("nodes")
    only_concepts = None if registry is None else sorted(set(registry.get("concepts", [])) | {rec.id})
    baseline = _start(d, rels)
    again = _saved_candidate(saved, rels, context) or _saved_candidate(d, rels, context, gate.INFRA)
    if again is not None:
        return _gate_saved(d, rels, again, context, lambda: gate.run_concept_gate(rec, reading, baseline, d, budget_used=0,
                                                                                   budget=run.opts.gate_budget + 1, mode=run.opts.mode,
                                                                                   accepted=run.all_concepts()),
                           lambda: rollback_concept(rec.id, baseline, d))
    c_rel, w_rel = rels
    posted = (definitions_mod.source_record(run, rec.get("definition")) or {}).get("text") if rec.get("definition") else None
    if prior is None:
        c_text, w_text = write_concept_skeletons(rec, posted)
    else:
        c_text, w_text = skeleton.concept_skeleton(rec, posted), skeleton.concept_witness_skeleton(rec)
    _record_skeleton(d, rels)
    if not run.opts.dry_run:
        with lean.library_lock(paths.LIBRARY):
            index_sync.write_index(only_nodes=only_nodes, only_concepts=only_concepts)
            code, out = lean.lake_build(paths.LIBRARY, ["TrafficSpec.Index", nodeid.concept_module(rec.id), nodeid.concept_witness_module(rec.id)])
        (d / "prewarm.log").write_text(out, encoding="utf-8")
        if code:
            print(f"[code] warning: the skeleton of {rec.id} does not build; see prewarm.log")
    c_abs, w_abs = (paths.LIBRARY / c_rel).resolve(), (paths.LIBRARY / w_rel).resolve()
    files = (f"- concept: `{c_abs}` — `namespace {nodeid.concept_namespace(rec.id)}`, `def concept : Concept`\n"
             f"- witness: `{w_abs}` — `namespace {nodeid.concept_witness_namespace(rec.id)}`, `def instances : List Concept.Instance`, `def scenarios : List Scenario`\n"
             f"- imports: the concept file imports `TrafficSpec.Core.Language.Concept` only; the witness file imports `{nodeid.concept_module(rec.id)}` and `TrafficSpec.Core.Evidence.Builders`\n"
             + ("- both files exist already, written by the harness from the record (below); they build, and every declaration the gate compares is filled in — your work is the body and the scenes\n"
                if prior is None else REPAIR_FILES))
    skeletons = (f"```lean\n-- library/{c_rel} (as written by the harness)\n{c_text}\n```\n\n"
                 f"```lean\n-- library/{w_rel} (as written by the harness)\n{w_text}\n```\n") if prior is None else repair_start(rels, (c_text, w_text))
    gate_text = (f"Run exactly this command, nothing more and nothing else:\n\n```\n{gate_cli(run, rec.id)}\n```\n\nIt prints the verdict and its details. The verdicts on your files: "
                 + ", ".join(gate.CONCEPT_VERDICTS) + f". `{gate.INFRA}` is not one: the toolchain or the run did not let the gate judge your files. Budget: {run.opts.gate_budget} runs; the harness re-runs the gate itself after you stop, on the files as they are then.\n")
    prompt = render.render("code_concept.md", {
        "concept": json.dumps(rec.raw, ensure_ascii=False, indent=1), "files": files,
        "core_surface": surface.core_surface(run.all_concepts(), claimed=rec.claimed_atoms() | rec.refs()), "contracts": contracts_block(run, rec),
        "example": concept_example(run, rec.id), "skeletons": skeletons,
        "gate": gate_text, "concept_path": str(c_abs), "witness_path": str(w_abs), "concept_id": rec.id,
        "mode": run.opts.mode, "core_dir": str(paths.CORE.resolve()),
        "anchors": ontology.anchors_text(ontology.load(run.opts.ontology), lean=True),
        "prior": "" if prior is None else prior_block(prior, rec.raw, rels)}, sections={"repair": prior is not None})
    prompt += f"\n\n## Where to write\n\nWorking directory: `{d.resolve()}`. Write `task_result.md` there.\n"
    (d / "prompt.md").write_text(prompt, encoding="utf-8")
    if not run.opts.dry_run:
        try:
            session.run(prompt, cwd=d, out_dir=d, opts=run.opts, max_turns=run.opts.max_turns,
                        effort=run.opts.code_effort, label="session",
                        allow=session.code_allow([c_abs, w_abs], d, gate_cli(run, rec.id)),
                        deny=session.deny_rules("code", run.opts.run_id), tools=session.CODE_TOOLS,
                        env=session.harness_env(run.opts.session_timeout),
                        relaunch=lambda: (_restore(d, baseline, rels, keep_final=False),
                                          write_concept_skeletons(rec, posted) if prior is None else None),
                        relaunch_cut_off=lambda: _cut_off_relaunch(d, rels, run.opts.gate_budget))
        except session.SessionUnavailable as e:
            _restore(d, baseline, rels, keep_final=False)
            v = gate.Verdict(SESSION_FAILED, [str(e)])
            _save_verdict(d, v, rels, context)
            return v
    v = gate.run_concept_gate(rec, reading, baseline, d, budget_used=0, budget=run.opts.gate_budget + 1,
                              mode=run.opts.mode, accepted=run.all_concepts())
    _save_verdict(d, v, rels, context)
    if v.verdict != "OK":
        rollback_concept(rec.id, baseline, d)
    return v
