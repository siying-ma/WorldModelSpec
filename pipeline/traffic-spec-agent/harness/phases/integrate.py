"""Integrate: registries, whole-library build, the witnesses whose verdict could have changed,
composition DAG. A failure is attributed to the candidates that caused it, never to the newest ones
by default.

The result has a status:
- `verified`: the library builds and every witness whose verdict could have changed holds with the
  kept candidates (`stale_witnesses`); the others hold as their gates found them;
- `candidates_rejected`: some candidates were removed, each for a failure attributed to it (or to a
  candidate it depends on, in which case it is `waiting`, not rejected);
- `infrastructure`: the toolchain or the witness harness did not run, or the reading does not decode;
  nothing is removed and nothing is charged;
- `baseline_broken`: the library without this iteration's candidates does not verify (an accepted
  node's witness fails, or a file outside the candidates breaks the build); nothing is charged.
"""
from __future__ import annotations
import json
import re
import shutil
import time
from pathlib import Path
from ..lean import index_sync, lean, surface
from ..store import paths
from ..checks import gate, validate_a
from ..model import nodeid
from ..model.blueprint import Node
from ..model.reading import Reading
from ..store.state import Run
from .code import rollback, rollback_concept, node_dir, concept_dir, _files_digest
from ..model.nodeid import record_files as _files
from ..store.common import sha_json as _digest


def _witness_harness(reading_json: Path) -> str:
    return f'''import TrafficSpec
import TrafficSpecWitness
import TrafficSpec.Core.Runtime.Decode
open TrafficSpec
def main : IO Unit := do
  let text ← IO.FS.readFile {json.dumps(str(reading_json))}
  match Decode.parse Decode.reading text with
  | .error e => IO.println s!"READING_DECODE\\t{{e}}"
  | .ok ρ => do
    for f in TrafficSpecWitness.failures ρ do IO.println s!"FAIL\\t{{f}}"
    IO.println s!"RULES\\t{{allRules.length}}\\tSCENARIOS\\t{{TrafficSpecWitness.allScenarios.length}}"
    IO.println "DONE"
'''


def _scoped_witness_harness(reading_json: Path, registries: dict[str, dict]) -> str:
    """A witness program that holds each owner's witnesses against that owner's own registry
    (`registries`: owner id -> {"nodes", "concepts"}, ids the library registers), so its cost is the
    sum over owners of their scenarios times their registry, never every scenario times the library.
    It imports what the union of the registries registers (`index_sync.registry_source`, from the
    modules the library build compiled; no generated file is rewritten). Each witness is held as the
    generated witness root holds it, `witnessRun` against the owner's rules and the instances of its
    concepts that have witnesses, with its concepts; a failure is printed as `FAIL\\t<owner>\\t<why>`.
    Every rule a witness's own set members compose that is neither one of them nor in its owner's
    rules is printed as `SETREF\\t<owner>\\t<id>`: the rule-set operators resolve such a rule against
    the rules the witness runs with, so its verdict there depends on what they hold."""
    union = lambda k: sorted({i for r in registries.values() for i in r[k]})
    imports, defs = index_sync.registry_source(union("nodes"), union("concepts"))
    cwit = {c for c in union("concepts") if (paths.LIBRARY / nodeid.concept_witness_path(c)).exists()}
    lean_list = lambda xs, sep=", ": "[" + sep.join(xs) + "]"
    body, rows, wmods = [], [], set()
    for k, (owner, reg) in enumerate(sorted(registries.items())):
        if nodeid.is_concept_id(owner):
            if owner not in cwit:
                continue
            scenarios = f"{nodeid.concept_witness_namespace(owner)}.scenarios"
        else:
            if not (paths.LIBRARY / nodeid.witness_path(owner)).exists():
                continue
            scenarios = f"{nodeid.witness_namespace(owner)}.scenarios"
            wmods.add(nodeid.witness_module(owner))
        instances = " ++ ".join(f"{nodeid.concept_witness_namespace(c)}.instances" for c in reg["concepts"] if c in cwit) or "[]"
        body.append(f"def concepts{k} : List Concept := {lean_list([f'{nodeid.concept_namespace(c)}.concept' for c in reg['concepts']])}\n"
                    f"def rules{k} : List Rule := {lean_list([f'{nodeid.rule_namespace(i)}.rule' for i in reg['nodes']])} ++\n"
                    f"  (({instances}) : List Concept.Instance).filterMap (Concept.asRule concepts{k})\n")
        rows.append(f"({json.dumps(owner)}, rules{k}, concepts{k}, {scenarios})")
    return (imports + "import TrafficSpec.Core.Evidence.Builders\nimport TrafficSpec.Core.Runtime.Decode\n"
            + "".join(f"import {m}\n" for m in sorted(wmods))
            + "".join(f"import {nodeid.concept_witness_module(c)}\n" for c in sorted(cwit)) + defs + "open TrafficSpec\n"
            + index_sync.WITNESS_RUN_DEFS + "".join(body)
            + "def ownedScenarios : List (String × List Rule × List Concept × List Scenario) :=\n  "
            + lean_list(rows, ",\n  ") + "\n"
            + f'''def main : IO Unit := do
  let text ← IO.FS.readFile {json.dumps(str(reading_json))}
  match Decode.parse Decode.reading text with
  | .error e => IO.println s!"READING_DECODE\\t{{e}}"
  | .ok ρ => do
    for (owner, rules, cs, scs) in ownedScenarios do
      for sc in scs do
        if let .error e := witnessRun rules ({{ sc with reading := ρ }} : Scenario) cs then
          IO.println s!"FAIL\\t{{owner}}\\t{{e}}"
        let mine := sc.setMembers.map (·.id)
        for x in (sc.setMembers.flatMap Rule.composes).eraseDups do
          if !mine.contains x && !(rules.any (·.id == x)) then IO.println s!"SETREF\\t{{owner}}\\t{{x}}"
    IO.println s!"OWNERS\\t{{ownedScenarios.length}}\\tSCENARIOS\\t{{(ownedScenarios.flatMap (·.2.2.2)).length}}"
    IO.println "DONE"
''')


def _owner_of_path(line: str) -> str | None:
    """The node or concept whose rule, concept or witness file an error line names, else None."""
    m = re.search(r"(TrafficSpec(?:Witness)?/[\w/.-]+?\.lean)", line)
    if not m:
        return None
    rel = m.group(1)
    if "/Concepts/" in rel:
        return nodeid.concept_id_of_path(rel.replace("TrafficSpecWitness/Concepts/", "TrafficSpec/Concepts/"))
    if rel.startswith("TrafficSpec/Rules/") or (rel.startswith("TrafficSpecWitness/") and "/Concepts/" not in rel):
        return Path(rel).stem
    return None


#: The owners whose witnesses one Lean process runs when a whole library's witnesses are held: the
#: whole library in one process passes the witness deadline once it holds a few hundred nodes.
WITNESS_BATCH = 40


def verify_library(work: Path, reading: Reading, only_nodes: list[str] | None = None,
                   only_concepts: list[str] | None = None, witnesses=None,
                   batch: int | None = None) -> tuple[str, list[str], set[str]]:
    """(status, problems, owners): status `verified`, `failed` (owners name the nodes and concepts
    a failing witness or a failing file belongs to; an error no owner explains leaves `owners`
    short) or `infrastructure` (the build or the harness did not run for a reason no node owns,
    or the reading does not decode). With `only_*`, the registries hold those ids alone (a run's own
    accepted records), not every file on disk. Each build and witness run, and the lock, is timed
    in `toolchain.jsonl` beside them.

    The build always covers the whole registry. Without `witnesses`, every registered witness runs.
    `witnesses`, called once the build passed, gives the witnesses to run (`stale_witnesses`:
    `owners`, each with why its verdict could have changed) and, per owner, the registry to run them
    against (`registries`: {"nodes", "concepts"}, or None for the whole registry), appended to
    `witness_scope.jsonl`; an owner the registry does not carry (fenced, or without files) runs
    nothing, as before; with no owner, no witness runs and the library is verified. Each owner's
    witnesses run against its own registry (`_scoped_witness_harness`). An owner one of whose
    witnesses has set members composing a rule that only the whole registry registers (`SETREF`)
    runs again against the whole registry, and for it only that run decides. The generated
    registries stay those of the whole registry: the witness program carries its own.

    `batch` (only without `witnesses`) runs every registered owner's witnesses against the whole
    registry in programs of at most `batch` owners each, one Lean process apiece, instead of one
    process for the whole library; each witness is held against the same rules either way."""
    work.mkdir(parents=True, exist_ok=True)
    with gate._timed(work, "lock", lean.library_lock(paths.LIBRARY)):
        index_sync.write_index(only_nodes=only_nodes, only_concepts=only_concepts)
        t0 = time.monotonic()
        code, out = lean.lake_build(paths.LIBRARY); ok = code == 0
        gate._record(work, "build", code, out, time.monotonic() - t0)
        (work / "build.log").write_text(out, encoding="utf-8")
        if not ok:
            errs = lean.errors(out)
            owners = {o for o in (_owner_of_path(l) for l in errs) if o}
            if not errs:
                return "infrastructure", ["library build did not run"] + out.splitlines()[-4:], set()
            return "failed", ["library build failed"] + errs[:8], owners
        rj = work / "reading.json"; rj.write_text(reading.lean_json(), encoding="utf-8")
        h = work / "witness_harness.lean"
        if witnesses is None and batch:
            nodes_, concepts_ = index_sync.registered(only_nodes, only_concepts)
            whole = {"nodes": list(nodes_), "concepts": list(concepts_)}
            owners = sorted(set(nodes_) | set(concepts_))
            ok, outs = True, []
            for i in range(0, len(owners), batch):
                h.write_text(_scoped_witness_harness(rj, {o: whole for o in owners[i:i + batch]}), encoding="utf-8")
                t0 = time.monotonic()
                code, text = lean.lean_run(paths.LIBRARY, h)
                gate._record(work, "witnesses", code, text, time.monotonic() - t0)
                outs.append(text)
                if not (code == 0 and "DONE" in text):
                    ok = False
                    break
            hout = "\n".join(outs)
        elif witnesses is None:
            h.write_text(_witness_harness(rj), encoding="utf-8")
            t0 = time.monotonic()
            code, hout = lean.lean_run(paths.LIBRARY, h); ok = code == 0
            gate._record(work, "witnesses", code, hout, time.monotonic() - t0)
        else:
            scope = witnesses()
            whole = index_sync.registered(only_nodes, only_concepts)

            def within(reg: dict | None) -> dict:
                keep = None if reg is None else {k: set(reg[k]) for k in ("nodes", "concepts")}
                return {k: [i for i in ids if keep is None or i in keep[k]] for k, ids in zip(("nodes", "concepts"), whole)}

            def held(registries: dict) -> tuple[bool, str]:
                h.write_text(_scoped_witness_harness(rj, registries), encoding="utf-8")
                t0 = time.monotonic()
                code, text = lean.lean_run(paths.LIBRARY, h)
                gate._record(work, "witnesses", code, text, time.monotonic() - t0)
                return code == 0 and "DONE" in text, text

            regs = {o: within(scope["registries"][o]) for o in scope["owners"] if o in set(whole[0]) | set(whole[1])}
            with open(work / "witness_scope.jsonl", "a", encoding="utf-8") as f:
                f.write(json.dumps({"owners": {o: [why] + ([len(regs[o]["nodes"]), len(regs[o]["concepts"])] if o in regs else ["not registered"])
                                               for o, why in scope["owners"].items()}},
                                   ensure_ascii=False) + "\n")
            if not regs:
                (work / "witness_harness.out").write_text("no witness whose verdict could have changed\nDONE\n", encoding="utf-8")
                return "verified", [], set()
            ok, hout = held(regs)
            outside = set(whole[0])
            rerun = {r[1] for r in (l.split("\t") for l in hout.splitlines() if l.startswith("SETREF\t"))
                     if r[1] in regs and r[-1] in outside - set(regs[r[1]]["nodes"])}
            if ok and rerun:
                hout = "\n".join(l for l in hout.splitlines() if not (l.startswith(("FAIL\t", "SETREF\t")) and l.split("\t")[1] in rerun))
                ok, again = held({o: within(None) for o in sorted(rerun)})
                hout += "\n" + again
    (work / "witness_harness.out").write_text(hout, encoding="utf-8")
    decode = [l for l in hout.splitlines() if l.startswith("READING_DECODE\t")]
    if decode:
        return "infrastructure", ["the reading does not decode: " + decode[0].split("\t", 1)[1]], set()
    if not ok or "DONE" not in hout:
        return "infrastructure", ["witness harness did not run"] + lean.errors(hout)[:8], set()
    fails = [l.split("\t", 1)[1] for l in hout.splitlines() if l.startswith("FAIL\t")]
    owners = {f.split("\t", 1)[0] for f in fails}
    return ("verified" if not fails else "failed"), fails, owners


def run_integrate(run: Run, accepted_now: list[Node], reading: Reading, baselines: dict[str, dict],
                  concepts_now: list[str] | None = None, concept_baselines: dict[str, dict] | None = None,
                  concept_refs: dict[str, set[str]] | None = None, held: dict[str, str] | None = None) -> dict:
    """Integrate this iteration's candidates. Returns {"status", "kept", "kept_concepts",
    "rejected": {id: reason}, "waiting": {id: reason}, "problems"}; a rejected or waiting candidate's
    files are rolled back, and its immutable snapshot is kept under `integrate/candidates/`. `held`
    names candidates that wait before anything is verified (one that uses a fenced record), with
    the candidates that depend on them. Each verification builds the whole library and runs only the
    witnesses whose verdict could have changed (`stale_witnesses`) of the candidates in it then."""
    concepts_now = list(concepts_now or [])
    concept_baselines = concept_baselines or {}
    concept_refs = concept_refs or {}
    work = run.iter / "integrate"; work.mkdir(parents=True, exist_ok=True)
    nodes = {n.id: n for n in accepted_now}
    kind = {**{c: "concept" for c in concepts_now}, **{n: "node" for n in nodes}}
    # what each candidate depends on among the candidates: concepts it calls, nodes it composes
    deps: dict[str, set[str]] = {c: set(concept_refs.get(c, set())) & set(concepts_now) for c in concepts_now}
    for n in accepted_now:
        from ..loop import concept_deps
        deps[n.id] = ({c.get("rule") for c in n.dependencies()} & set(nodes)) | (concept_deps(n) & set(concepts_now))
    snap = work / "candidates"
    for ident, k in kind.items():                      # the immutable snapshot of every candidate, taken once
        for rel in _files(k, ident):
            src, dst = paths.LIBRARY / rel, snap / rel
            if src.exists() and not dst.exists():
                dst.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(src, dst)
    rejected: dict[str, str] = {}
    waiting: dict[str, str] = {}

    def remove(ident: str) -> None:
        if kind[ident] == "concept":
            rollback_concept(ident, concept_baselines.get(ident, {}), concept_dir(run, ident))
        else:
            rollback(ident, baselines.get(ident, {}), node_dir(run, ident))

    def restore(ident: str) -> None:
        for rel in _files(kind[ident], ident):
            if (snap / rel).exists():
                (paths.LIBRARY / rel).parent.mkdir(parents=True, exist_ok=True); shutil.copy2(snap / rel, paths.LIBRARY / rel)

    def dependents(ident: str) -> set[str]:
        out, frontier = set(), {ident}
        while frontier:
            frontier = {c for c, ds in deps.items() if ds & frontier and c not in out and c != ident}
            out |= frontier
        return out

    def drop(ident: str, why: str) -> None:
        if ident in rejected or ident in waiting:
            return
        rejected[ident] = why
        remove(ident)
        for d in dependents(ident):
            if d not in rejected and d not in waiting:
                waiting[d] = f"depends on `{ident}`, rejected at integration"
                remove(d)

    for ident, why in (held or {}).items():
        if ident in kind and ident not in waiting:
            waiting[ident] = why
            remove(ident)
            for d in dependents(ident):
                if d not in rejected and d not in waiting:
                    waiting[d] = f"depends on `{ident}`, which waits: {why}"
                    remove(d)
    all_nodes = {k: Node(v) for k, v in run.accepted_nodes.items()}
    all_nodes.update(nodes)
    for why, members in validate_a.acyclic(all_nodes):
        for i in members:
            if i in nodes:
                drop(i, why)

    def verify(present: set[str]) -> tuple[str, list[str], set[str]]:
        """The library verified with the candidates `present` in it: their files, and no other candidate's."""
        return verify_library(work, reading, witnesses=lambda: stale_witnesses(run, reading, {i: kind[i] for i in present}, nodes))

    status, problems = "verified", []
    for _round in range(len(kind) + 1):
        st, problems, owners = verify({i for i in kind if i not in rejected and i not in waiting})
        if st == "verified":
            status = "verified" if not rejected and not waiting else "candidates_rejected"
            break
        if st == "infrastructure":
            status = "infrastructure"
            break
        live = {i for i in kind if i not in rejected and i not in waiting}
        named = owners & live
        if owners - set(kind):                          # an accepted node's witness, or a file outside the candidates
            status = "baseline_broken"
            break
        if named:
            for i in sorted(named):
                drop(i, "library did not verify: " + "; ".join(p for p in problems if p.startswith(f"{i}\t") or i in p)[:300])
            continue
        # nothing names a candidate: rebuild from the verified baseline, one dependency-closed candidate at a time
        for i in live:
            remove(i)
        st0, problems0, _o = verify(set())
        if st0 != "verified":
            for i in live:
                restore(i)
            status = "infrastructure" if st0 == "infrastructure" else "baseline_broken"
            problems = problems0
            break
        # the verified set starts as the baseline and grows by each candidate that verifies when added,
        # in dependency order: a candidate is tried only once everything it depends on is in the set
        verified: set[str] = set()
        pending = [c for c in concepts_now if c in live] + [n.id for n in accepted_now if n.id in live]
        infra = False
        while pending and not infra:
            ready = [i for i in pending if deps.get(i, set()) <= verified]
            if not ready:                                # what is left depends on a candidate that did not verify
                for i in pending:
                    if i not in rejected and i not in waiting:
                        waiting[i] = "a candidate it depends on was rejected at integration"
                break
            for i in ready:
                pending.remove(i)
                if i in waiting or i in rejected:
                    continue
                restore(i)
                st1, problems1, _o = verify(verified | {i})
                if st1 == "infrastructure":
                    status, problems, infra = "infrastructure", problems1, True
                    break
                if st1 != "verified":
                    drop(i, "library did not verify with it added to the verified baseline: " + "; ".join(problems1[:2])[:300])
                else:
                    verified.add(i)
        if not infra:
            status = "candidates_rejected" if (rejected or waiting) else "verified"
        break
    if status in ("infrastructure", "baseline_broken"):
        for i in kind:                                  # nothing is removed for a reason no candidate owns
            if i not in rejected and i not in waiting:
                restore(i)
    kept = [n.id for n in accepted_now if n.id not in rejected and n.id not in waiting]
    kept_concepts = [c for c in concepts_now if c not in rejected and c not in waiting]
    result = {"status": status, "kept": kept, "kept_concepts": kept_concepts, "rejected": rejected, "waiting": waiting,
              "problems": problems[:12]}
    (work / "result.json").write_text(json.dumps(result, ensure_ascii=False, indent=1), encoding="utf-8")
    return result


# ---------------------------------------------------------------------------------------------
# A candidate's dependency context: what its verdicts were established on
# ---------------------------------------------------------------------------------------------


def semantic_record(rec: dict) -> dict:
    """What a record means, without the fields other records or the harness write onto it."""
    from ..store.state import NOT_SEMANTIC
    return {k: v for k, v in rec.items() if k not in NOT_SEMANTIC}


def context_parts(run: Run, kind: str, ident: str, reading: Reading, base: dict, seen: frozenset = frozenset(),
                  record: dict | None = None, catalogue: dict | None = None, semantic: bool = False, members: bool = True) -> dict:
    """The dependency context of a node or concept, computed from the library and the run as they
    are now: the record itself (without the fields others write onto it) and its files (the
    binders, applicability and obligation, or the body), the versions of the concepts it calls and
    the rules it composes (each with its own context) and whether each is fenced, the reading values
    and units it reads with whether each is reviewed or still proposed, the admitted aggregates it
    claims with their entries, the definition sources it borrows words from as the corpus posts them
    now (each with the definitions that apply to it; a node that borrows none has no such part), and
    `base` (Core, the ontology, the review configuration). `record`
    and `catalogue` (`{"nodes", "concepts"}`) give a candidate not yet accepted and the records it
    may use; a candidate's own files are left out (its session writes them; the gate's candidate
    digest holds them). A node that reads a rule-set operator (`rule_sets`) reads every other node of
    the library the operator may range over, so the records and files of those nodes are part of its
    context too (`set_members`): a member added, changed or fenced changes it; without `members`,
    that part is left out here and in every context it holds (the record's own context). With
    `semantic`, the obligations recorded on it are part of it too. A cycle is rejected before
    expansion."""
    from ..model.blueprint import ConceptRecord
    if ident in seen:
        raise ValueError(f"a dependency cycle through `{ident}`")
    seen = seen | {ident}
    nodes = catalogue["nodes"] if catalogue is not None else run.all_nodes()
    concepts = catalogue["concepts"] if catalogue is not None else run.all_concepts()
    if kind == "node":
        rec = record if record is not None else nodes[ident]
        n = Node(rec)
        from ..loop import concept_deps
        files = (nodeid.rule_path(ident), nodeid.witness_path(ident))
        calls, composed = concept_deps(n), [c.get("rule") for c in n.dependencies() if c.get("rule") in nodes]
        params, claims = n.params(), n.claimed_atoms()
        own = {"record": _digest(semantic_record(rec))}
    else:
        rec = record if record is not None else concepts[ident]
        c = ConceptRecord(rec)
        files = (nodeid.concept_path(ident), nodeid.concept_witness_path(ident))
        calls, composed = {r for r in c.refs() if r in concepts}, []
        params, claims = [], c.claimed_atoms()
        own = {"record": _digest(semantic_record(rec)), "contract": " ".join(str(rec.get("contract", "")).split()),
               "body": _digest(rec.get("body_json"))}
    aggs = sorted(a.split("=", 1)[1] for a in claims if a.startswith("ru.aggregate="))
    fenced = getattr(run, "fenced", {}) or {}
    sub = {"nodes": nodes, "concepts": concepts}
    out = {"files": _files_digest(files) if record is None else None, **own,
           "concepts": {c: context_version(run, "concept", c, reading, base, seen, catalogue=sub, members=members) for c in sorted(calls)
                        if c in concepts},
           "composed": {r: context_version(run, "node", r, reading, base, seen, catalogue=sub, members=members) for r in sorted(composed)},
           "fences": {d: (fenced.get(d) or {}).get("reason") for d in sorted(set(calls) | set(composed)) if d in fenced},
           "reading": {p: [(reading.params.get(p) or {}).get("value"), (reading.params.get(p) or {}).get("unit"),
                           "proposed" if (reading.params.get(p) or {}).get("proposed") else "reviewed"] for p in sorted(set(params))},
           "aggregates": {a: _digest(reading.aggregate(a)) for a in aggs}, **base}
    if kind == "node" and rec.get("rule_sets") and members:
        out["set_members"] = set_members(nodes, fenced, {ident})
    if kind == "node" and Node(rec).definition_sources():
        from ..model import definitions as definitions_mod
        out["sources"] = {s: (definitions_mod.source_digest(r) if (r := definitions_mod.source_record(run, s)) else None)
                          for s in Node(rec).definition_sources()}
    if semantic:
        out["obligations"] = obligations_version(run, ident)
    return out


def borrowed_words_defects(run: Run, n: Node) -> list[str]:
    """A node's `definition` references whose source is no longer in the active corpus, or no longer
    holds the quoted words: the meaning its elements carry is no longer the source's."""
    from ..model import definitions as definitions_mod
    out = []
    for c in n.definition_references():
        rec = definitions_mod.source_record(run, str(c.get("source")))
        if rec is None:
            out.append(f"the definition source `{c.get('source')}` of span {c.get('span')} is no longer in the run's corpus")
        elif " ".join(str(c.get("quote", "")).split()) not in " ".join(rec["text"].split()):
            out.append(f"the definition source `{c.get('source')}` of span {c.get('span')} no longer holds the quoted words")
    return out


def set_members(nodes: dict[str, dict], fenced: dict, exclude: set[str]) -> dict:
    """What a rule-set operator may read of the library: every node but `exclude`, by the digest of its
    record, of its files, and its fence."""
    return {m: [_digest(semantic_record(r)), _files_digest((nodeid.rule_path(m), nodeid.witness_path(m))), (fenced.get(m) or {}).get("reason")]
            for m, r in sorted(nodes.items()) if m not in exclude}


def library_digest(run: Run, exclude: set[str], incomplete: list[str] | None = None) -> str:
    """The digest of `set_members` of the run's library now: what a law reading a rule-set operator was
    checked against. With `incomplete`, the sets the label check counts as incomplete
    (`label_check.run_incomplete`) enter it too, so an open law re-planned so that it could join a set
    changes it, as a member does."""
    members = set_members(run.all_nodes(), getattr(run, "fenced", {}) or {}, exclude)
    return _digest(members if incomplete is None else {"members": members, "incomplete": sorted(incomplete)})[:24]


def context_version(run: Run, kind: str, ident: str, reading: Reading, base: dict, seen: frozenset = frozenset(),
                    record: dict | None = None, catalogue: dict | None = None, semantic: bool = False, members: bool = True) -> str:
    return _digest(context_parts(run, kind, ident, reading, base, seen, record, catalogue, semantic, members))[:24]


def obligations_version(run: Run, ident: str) -> str:
    """The rulings recorded on a record (its subject's effective rows): a ruling added, superseded or
    changed in state changes it."""
    from . import review as review_phase
    try:
        rows = [r for r in review_phase.effective_rows(review_phase._all_rows(run)) if r.get("subject") == ident]
    except (OSError, AttributeError):
        rows = []
    return _digest([(r.get("ruling_id"), r.get("ruling"), r.get("obligation")) for r in rows])[:24]


#: The modules every gate check is made of: a change to any of them is a change to the gate.
GATE_SOURCES = ("harness/checks", "harness/lean", "harness/model/units.py", "harness/model/reading.py", "harness/model/blueprint.py",
                "harness/model/acquisition.py")


def gate_digest(root: Path | None = None) -> str:
    """A digest of the gate's implementation: every module it calls, read under the pipeline tree
    `root` (this checkout when None)."""
    root = root or paths.REPO
    files = []
    for rel in GATE_SOURCES:
        p = root / rel
        files += sorted(p.rglob("*.py")) if p.is_dir() else [p]
    return _digest({str(f.relative_to(root)): f.read_text(encoding="utf-8") for f in files if f.exists()})[:24]


def admission_key(run: Run, kind: str, ident: str, reading: Reading, base: dict, record: dict | None = None,
                  catalogue: dict | None = None, gate_value: str | None = None, members: bool = True) -> str:
    """What a gate verdict on a record rests on: the record's context without its obligations,
    the gate's implementation (`gate_value`, when the caller computed `gate_digest` already), and the
    acquisition standard the run holds `heading_since` to. Without `members`, the context leaves out
    the library a rule-set operator ranges over (`timeout_key`)."""
    from ..model import acquisition
    return _digest({"context": context_version(run, kind, ident, reading, base, record=record, catalogue=catalogue, members=members),
                    "gate": gate_value or gate_digest(),
                    "acquisition": acquisition.standard_digest(getattr(run.opts, "acquisition_profile", None))})[:24]


def timeout_key(run: Run, kind: str, ident: str, reading: Reading, base: dict, gate_value: str | None = None) -> str:
    """The key a record's admission timeouts are counted under, and a rule-set reader's judged verdict
    is kept under (`judged_key` in its entry): its admission key without the library a rule-set
    operator ranges over (`set_members`), so it follows the record's own rule, witnesses, the
    concepts and rules it uses, its reading and the gate, and not every member the library gains. The
    witness and adequacy phases run the witnesses with their own set members; what reads the run's
    library (the gate's library and real-library phases, `gate.library_recheck`) runs again whenever
    the library changes, and the report against it never times the gate out. For a record that
    reaches no rule-set operator it is the admission key."""
    return admission_key(run, kind, ident, reading, base, gate_value=gate_value, members=False)


#: Admission timeouts of one record under one timeout key (`timeout_key`) before its recheck at
#: each launch is paused: the record stays without evidence (`unjudged`), an operational pause,
#: never a fence; only `harness reopen --admission` (or a change of the key) lets it be timed again.
ADMISSION_TIMEOUT_BOUND = 2

#: Rounds of rechecks of the rule-set readers whose key changed after an admission recheck's pass
#: (`admission_recheck`): each round holds them to the library the round before left.
READER_RECHECK_ROUNDS = 3


def read_admission(run) -> dict:
    """The admission file of a run (or of a candidate's view): {id: entry}; a file that cannot be read
    is read as empty, as a cache."""
    f = getattr(run, "admission_file", None) or run.dir / "admission.json"
    try:
        d = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {}
    except (OSError, json.JSONDecodeError):
        d = {}
    return d if isinstance(d, dict) else {}


def entry_kind(entry) -> str:
    """What an admission entry is, decided before it is used: `verdict` (it holds a `verdict`; only a
    verdict `OK` under the record's current key is evidence), `timeout` (it holds `timeouts` and no
    verdict: never evidence) or `other` (any other shape: no evidence, the gate is run again and the
    entry overwritten)."""
    if isinstance(entry, dict) and "verdict" in entry:
        return "verdict"
    if isinstance(entry, dict) and isinstance(entry.get("timeouts"), int) and not isinstance(entry.get("timeouts"), bool):
        return "timeout"
    return "other"


def recheck_contexts(run: Run, reading: Reading, base: dict, laws: dict, only: set[str] | None = None,
                     waiting=frozenset()) -> tuple[list[str], list[str], list[str]]:
    """Every accepted record of the run's effective view (its base chain's and its own) whose
    dependency context changed since it was last checked, or that has no recorded context at all (a
    record accepted before contexts were recorded is checked, never assumed sound), mechanically:
    - a node's `definition` references, against the posted sources they quote
      (`borrowed_words_defects`); `laws` must hold the posted law of every node of the view, the
      inherited ones included (`state.chain_laws`);
    - a concept's upheld challenges, run on its body: one the body confirms again, or one that can no
      longer be run as recorded (its record fails today's schema), is a failure;
    - a concept's open structural finding is a failure (it was never discharged).
    A record that passes has its context recorded (on the record for the run's own, in
    `run.rechecked` for an inherited one), only then. A record that fails is fenced (`fenced`, reason
    `context`), never reused silently. A check that could not be made (a node whose law is in no
    corpus, a concept program that did not run) decides nothing: the record is neither fenced nor
    given a context, and it is listed as unresolved. Returns (the ids rechecked
    and found sound; lines for the operator about those fenced; lines about those unresolved). With
    `only`, the records checked are those it names. A record of `waiting` (its admission waits for an
    aggregate the run has still to admit) is not checked: an upheld challenge replayed on a reading
    without that aggregate decides nothing about it; it is checked on its context once admitted."""
    from . import review as review_phase
    from ..model.blueprint import ConceptRecord
    ok, failing, unresolved = [], [], []
    rechecked = getattr(run, "rechecked", None)
    if rechecked is None:
        rechecked = run.rechecked = {}
    rows = review_phase.effective_rows(review_phase._all_rows(run))
    for kind, records in (("concept", run.all_concepts()), ("node", run.all_nodes())):
        own = run.accepted_concepts if kind == "concept" else run.accepted_nodes
        for ident, rec in records.items():
            if ident in run.fenced or (only is not None and ident not in only) or ident in waiting:
                continue
            try:
                now = context_version(run, kind, ident, reading, base, semantic=True)
            except (ValueError, KeyError) as e:
                failing.append(f"`{ident}`: its dependency context cannot be computed: {e}")
                run.fence(ident, kind, "context", evidence=str(e)[:300])
                continue
            was = own[ident].get("context") if ident in own else rechecked.get(ident, rec.get("context"))
            if was == now:
                continue
            problems, undecided = [], []
            if kind == "node":
                n, law = Node(rec), laws.get(Node(rec).law)
                if law is None:
                    unresolved.append(f"`{ident}`: its law `{n.law}` is in no corpus of the run or its base chain, so it cannot "
                                      "be checked; nothing was decided")
                    continue
                problems += borrowed_words_defects(run, n)
            else:
                mine = [r for r in rows if r.get("subject") == ident and r.get("ruling") == "upheld"]
                problems += [f"an open structural finding of iteration {r.get('iteration')} was never discharged"
                             for r in mine if r.get("schema") == review_phase.CONCEPT_STRUCTURAL_SCHEMA and r.get("obligation") in ("open", None)]
                c = ConceptRecord(rec)
                cases = [r for r in mine if r.get("schema") == review_phase.CONCEPT_CASE_SCHEMA]
                if cases:
                    dim = review_phase.body_dim(c, rec.get("body_json")) if c.get("kind") == "quantity" else None
                    divs = [{x: r.get(x) for x in review_phase.CONCEPT_CASE_FIELDS if r.get(x) is not None} for r in cases]
                    try:
                        confirmed, _agree, errors, incomplete = review_phase.execute_concept_divergences(
                            c, {"divergences": divs}, run.iter / "recheck" / ident, dim, reading, saved=True,
                            registry=review_phase._registry(run, ident, None))
                    except review_phase.HarnessFailure as e:
                        confirmed, errors, incomplete = [], [], []
                        undecided.append(f"the concept program did not run: {e}")
                    problems += [f"its body contradicts its contract again on an upheld challenge: {review_phase._shown(x)}" for x in confirmed]
                    problems += [f"an upheld challenge cannot be run on it: {surface.shorten(x, 200)}" for x in errors + incomplete]
            if problems:
                line = (f"`{ident}` ({kind}): its context changed since it was last checked, or was never recorded, and it no "
                        "longer meets its obligations — " + "; ".join(problems[:3]))
                failing.append(line)
                run.fence(ident, kind, "context", evidence=surface.shorten("; ".join(problems[:3]), 600))
            elif undecided:
                unresolved.append(f"`{ident}` ({kind}): its obligations could not be checked — " + "; ".join(undecided[:2]))
            else:
                if ident in own:
                    own[ident]["context"] = now
                else:
                    rechecked[ident] = now
                ok.append(ident)
    return ok, failing, unresolved


# ---------------------------------------------------------------------------------------------
# Admission: every accepted record held to today's gates; a failure is fenced, with its closure
# ---------------------------------------------------------------------------------------------
class AdmissionUnavailable(Exception):
    """A gate that did not judge a record (the toolchain, a deadline): the record is not fenced."""


def fence_closure(run: Run) -> list[str]:
    """Fence every accepted record that calls or composes a fenced one, directly or through others
    (reason `dependency`, naming the provider), to a fixed point. Returns the ids fenced here."""
    from ..model.blueprint import ConceptRecord
    from ..loop import concept_deps
    concepts, nodes = run.all_concepts(), run.all_nodes()
    uses = {cid: set(ConceptRecord(r).refs()) for cid, r in concepts.items()}
    uses.update({nid: concept_deps(Node(r)) | {c.get("rule") for c in Node(r).dependencies()} for nid, r in nodes.items()})
    added, grown = [], True
    while grown:
        grown = False
        for ident, used in uses.items():
            if ident in run.fenced:
                continue
            hit = sorted(used & set(run.fenced))
            if hit:
                run.fence(ident, "concept" if ident in concepts else "node", "dependency", provider=hit[0],
                          evidence=f"calls or composes the fenced `{hit[0]}`")
                added.append(ident); grown = True
    return added


def set_library(run: Run) -> list[str]:
    """The rules a rule-set operator ranges over in the run, as its label monitor registers them:
    every node of the view that is not fenced."""
    fenced = getattr(run, "fenced", {}) or {}
    return sorted(i for i in run.all_nodes() if i not in fenced)


def admission_selection(run: Run, kind: str, ident: str) -> dict:
    """What one record's admission gate registers: the record, the nodes it composes and, through
    them, theirs, and every concept those nodes or it call, directly or through other concepts.
    Nothing else of the library enters its build, so an unrelated record that does not compile is
    not this record's verdict, except for a node that reads a rule-set operator: its gate evaluates
    its witnesses with the operators ranging over the run's library (`set_library`), so that library
    and every concept are registered too. `missing` names the composed ids the view holds no record
    of: they are never silently dropped, and a caller that needs the whole closure treats them as an
    error."""
    nodes, concepts = run.all_nodes(), run.all_concepts()
    own, called, missing = record_closure(nodes, concepts, kind, ident)
    if kind == "node" and (nodes.get(ident) or {}).get("rule_sets"):
        return {"nodes": sorted(own | set(set_library(run))), "concepts": sorted(concepts), "keep": [ident], "missing": missing}
    return {"nodes": sorted(own), "concepts": sorted(called), "keep": [ident], "missing": missing}


def record_closure(nodes: dict[str, dict], concepts: dict[str, dict], kind: str, ident: str) -> tuple[set[str], set[str], list[str]]:
    """What a record's own rule and witnesses need registered, in the records `nodes` and `concepts`:
    (the record, if a node, with the nodes it composes and, through them, theirs; every concept those
    nodes, or the concept itself, call, directly or through other concepts; the composed ids `nodes`
    holds no record of)."""
    from ..model.blueprint import ConceptRecord
    from ..loop import concept_deps, concept_closure
    refs = {c: set(ConceptRecord(r).refs()) for c, r in concepts.items()}
    if kind == "concept":
        return set(), concept_closure({ident}, refs) & set(concepts), []
    seen, frontier = set(), {ident}
    while frontier:
        seen |= frontier
        frontier = {c.get("rule") for i in frontier if i in nodes for c in Node(nodes[i]).dependencies()} - seen
    used = {c for i in seen if i in nodes for c in concept_deps(Node(nodes[i]))}
    missing = sorted(i for i in seen if i not in nodes and i != ident)
    return seen & (set(nodes) | {ident}), concept_closure(used, refs) & set(concepts), missing


def stale_witnesses(run: Run, reading: Reading, present: dict[str, str], candidates: dict[str, Node]) -> dict:
    """The registered records whose witnesses an integration runs, each with why its verdict could
    have changed, and the registry each runs against: {"owners": {id: why}, "registries": {id: {"nodes",
    "concepts"} or None}}.
    A witness's verdict rests on its scenario, its own rule, the rules it composes and the concepts it
    calls, the reading values it reads and its own set members; the key of a record digests them, so a
    record whose key and files are those its gate passed under gives the same verdicts again. Stale:
    - a candidate of `present` (its kind; `candidates` holds the nodes) whose task directory holds no
      `OK` verdict, whose key, computed as its coding task computed it (`code.task_context` on the
      record it was coded from, a concept's as its task's `concept.json` holds it, and for a node in
      the published records with its own law's candidates of `present`), is not the one that verdict
      holds, or whose files are not those it passed;
    - an accepted record that is no candidate of `present` and has no `OK` admission entry under its
      admission key; a node that reads a rule-set operator is compared on its timeout key with the
      entry's `judged_key`, since its witnesses' rule-set operators range over their own set members,
      never over the library (a rule a set member composes outside them is resolved against the
      registry: `verify_library` runs such a witness against the whole registry);
    - a registered record no candidate or record owns: no key can be computed for it.
    A stale record's registry is its closure (`record_closure`) in the published records and the
    candidates of `present`; None (the whole registry) for one that has no record to close over."""
    from ..loop import semantic_inputs
    from . import code as code_phase
    reg_nodes, reg_concepts = (set(x) for x in index_sync.registered())
    records, concept_records = run.all_nodes(), run.all_concepts()
    live = {i: candidates[i] for i, k in present.items() if k == "node"}
    view = {**records, **{i: n.raw for i, n in live.items()}}
    owners: dict[str, str] = {}
    kinds = dict(present)
    for ident, kind in present.items():
        if kind == "node":
            n = live[ident]
            raw, d, rels = n.raw, node_dir(run, ident), (nodeid.rule_path(ident), nodeid.witness_path(ident))
            catalogue = {"nodes": {**records, **{m.id: m.raw for m in live.values() if m.law == n.law}}, "concepts": concept_records}
        else:
            d, rels, catalogue = concept_dir(run, ident), (nodeid.concept_path(ident), nodeid.concept_witness_path(ident)), None
            try:
                raw = json.loads((d / "concept.json").read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                raw = None
        try:
            v = json.loads((d / "verdict.json").read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            v = {}
        extras = v.get("extras") or {}
        if v.get("verdict") != "OK" or raw is None:
            owners[ident] = "no passing gate verdict of its coding task"
        elif extras.get("context") is None or extras["context"] != code_phase.task_context(run, kind, ident, raw, reading, catalogue):
            owners[ident] = "its dependency key is not the one its gate passed under"
        elif extras.get("candidate_digest") is None or extras["candidate_digest"] != _files_digest(rels):
            owners[ident] = "its files are not those its gate passed"
    accepted = [(kind, ident, rec) for kind, recs, reg in (("concept", concept_records, reg_concepts), ("node", records, reg_nodes))
                for ident, rec in recs.items() if ident not in present and ident in reg]
    if accepted:
        gd, cache = gate_digest(), read_admission(run)
        base = getattr(run, "base", None) or {k: v for k, v in semantic_inputs(run.opts).items() if k in ("core", "ontology")}
    for kind, ident, rec in accepted:
        kinds[ident] = kind
        hit = cache.get(ident)
        if entry_kind(hit) != "verdict" or hit["verdict"] != "OK":
            owners[ident] = "no passing admission entry"
            continue
        try:
            ok = (hit.get("judged_key") == timeout_key(run, kind, ident, reading, base, gate_value=gd) if kind == "node" and rec.get("rule_sets")
                  else hit.get("key") == admission_key(run, kind, ident, reading, base, gate_value=gd))
        except (ValueError, KeyError):
            ok = False
        if not ok:
            owners[ident] = "no passing admission entry under its current key"
    registries: dict[str, dict | None] = {}
    for ident in owners:
        own, called, _missing = record_closure(view, concept_records, kinds[ident], ident)
        registries[ident] = {"nodes": sorted(own), "concepts": sorted(called)}
    for i in (reg_nodes - set(view)) | (reg_concepts - set(concept_records)):
        owners[i], registries[i] = "registered, but no record of the run and no candidate owns it", None
    return {"owners": owners, "registries": registries}


def record_admitted(run: Run, records: list[tuple[str, str]], reading: Reading, base: dict, iteration: int) -> None:
    """Enter in the admission cache each record (`(kind, id)`) the run's own gate accepted in this
    iteration, under the key the next admission recheck computes, so that recheck runs no gate for it
    while nothing its verdict rests on has changed. A fenced record is left out. A node that reads a
    rule-set operator is entered with its judged verdict only (`judged_key`, no admission key): its
    gate held it to the library its session was given, which the iteration's integration changed, so
    the recheck holds it to the library as it is now, running only what reads that library."""
    from ..store import jsonl
    cache = read_admission(run)
    nodes = run.all_nodes()
    for kind, ident in records:
        if ident in run.fenced:
            continue
        why = [f"accepted by the run's own gate in iteration {iteration}"]
        if kind == "node" and (nodes.get(ident) or {}).get("rule_sets"):
            cache[ident] = verdict_entry(cache.get(ident), None, "OK", why, timeout_key(run, kind, ident, reading, base))
        else:
            cache[ident] = verdict_entry(cache.get(ident), admission_key(run, kind, ident, reading, base), "OK", why)
    jsonl.write_atomic(run.dir / "admission.json", json.dumps(cache, indent=1, ensure_ascii=False))


def verdict_entry(was, key: str | None, verdict: str, details: list[str], judged_key: str | None = None) -> dict:
    """A verdict entry; a pass keeps the record's earlier timeouts as `timeout_history` (history: no
    evidence, and no longer counted towards a pause). A rule-set reader's pass also names the key its
    judged phases passed under (`judged_key`, its `timeout_key`); its `key` is None when it was never
    held to the library as it is (`record_admitted`)."""
    out = {"key": key, "verdict": verdict, "details": details}
    if judged_key is not None and verdict == "OK":
        out["judged_key"] = judged_key
    if verdict == "OK" and entry_kind(was) == "timeout":
        out["timeout_history"] = {"timeouts": was["timeouts"], "timeout_seconds": was.get("timeout_seconds", 0.0),
                                  "resets": list(was.get("resets", []))}
    return out


def dependency_blocker(run: Run, kind: str, ident: str) -> str | None:
    """Of the records a dependency-fenced record uses now (the nodes it composes, the concepts it
    calls, as its record names them), the first that still blocks it: fenced, or not usable
    (`Availability.code`); None when none does."""
    from ..model.blueprint import ConceptRecord
    from ..store.state import Availability, USABLE
    from ..model.nodeid import is_concept_id
    av = Availability(run)
    rec = run.all_concepts().get(ident) if kind == "concept" else run.all_nodes().get(ident)
    if rec is None:
        return None
    if kind == "concept":
        uses = [("concept", c) for c in sorted(ConceptRecord(rec).refs()) if is_concept_id(c)]
    else:
        n = Node(rec)
        uses = [("node", str(c.get("rule"))) for c in n.dependencies() if c.get("rule")] + [("concept", c) for c in sorted(n.claimed_concepts())]
        law = n.law
    for k, p in uses:
        if p in run.fenced:
            return p
        code = av.concept_code(p) if k == "concept" else av.code(p, law)
        if code != USABLE:
            return p
    return None


def lift_fence(run: Run, ident: str, why: str) -> None:
    """A fence that no longer holds goes to `fence_history`, with why it was lifted."""
    f = run.fenced.pop(ident, None)
    if f is not None:
        run.fence_history.append({**f, "id": ident, "lifted": why})


def recheck_reach(order: list[tuple], nodes: dict[str, dict], concepts: dict[str, dict]) -> dict[str, set[str]]:
    """For each record of an admission recheck's `order` ((kind, id, record) rows), the records before
    it whose recheck must have ended before its own begins: those it calls or composes, directly or
    through others. Their fences fence it, their contexts are part of its key and their admission
    evidence decides whether its dependency fence still holds, so on them its recheck begins where a
    recheck one record at a time would begin it. A node reading a rule-set operator registers the
    library as it stands when its recheck begins, and its key is computed on that library (every other
    node's record, files and fence), so it also waits for every record of `order` that reads no
    rule-set operator and calls or composes none that does: their fences are final when it begins. A
    record that calls or composes a reader waits for that reader, so no reader waits for it."""
    from ..model.blueprint import ConceptRecord
    from ..loop import concept_deps
    uses = {cid: set(ConceptRecord(r).refs()) for cid, r in concepts.items()}
    uses.update({nid: concept_deps(Node(r)) | {c.get("rule") for c in Node(r).dependencies()} for nid, r in nodes.items()})
    readers = {i for i, r in nodes.items() if r.get("rule_sets")}
    pos = {ident: i for i, (_k, ident, _r) in enumerate(order)}
    closure = {}
    for _k, ident, _r in order:
        reach, frontier = set(), set(uses.get(ident, set()))
        while frontier:
            reach |= frontier
            frontier = {u for x in frontier for u in uses.get(x, set())} - reach
        closure[ident] = reach
    first = {ident for _k, ident, _r in order if ident not in readers and not closure[ident] & readers}
    return {ident: {x for x in closure[ident] if pos.get(x, len(pos)) < pos[ident]} | (first if ident in readers else set())
            for _k, ident, _r in order}


def _repo_key(path: Path, directory: bool = False) -> str | None:
    """A path as the repository digest keys it, a directory's ending in `/` (as the scope check
    tolerates a task directory, `gate.scope_stray`); None outside the repository."""
    p, root = path.resolve(), paths.REPO.resolve()
    return p.relative_to(root).as_posix() + ("/" if directory else "") if p.is_relative_to(root) else None


def awaited_aggregates(run: Run, kind: str, ident: str, awaiting) -> list[str]:
    """Of the aggregates `awaiting` (those the run's aggregate phase has still to admit), the ones
    the record's admission gate would read: claimed (`ru.aggregate=<id>`) by a record its gate
    registers (`admission_selection`: itself, what it composes and calls and, for a rule-set reader,
    the library its operators range over)."""
    if not awaiting:
        return []
    from ..model.blueprint import ConceptRecord
    nodes, concepts = run.all_nodes(), run.all_concepts()
    sel = admission_selection(run, kind, ident)
    claims = {a for i in sel["nodes"] if i in nodes for a in Node(nodes[i]).claimed_atoms()}
    claims |= {a for c in sel["concepts"] if c in concepts for a in ConceptRecord(concepts[c]).claimed_atoms()}
    if kind == "concept" and ident in concepts:
        claims |= ConceptRecord(concepts[ident]).claimed_atoms()
    return sorted({a.split("=", 1)[1] for a in claims if a.startswith("ru.aggregate=")} & set(awaiting))


def build_waiting(run: Run, records: list[tuple[str, str]]) -> dict[str, list[str]]:
    """Build, under the library lock, the two modules of each record (`(kind, id)`, in dependency
    order) that waits for an aggregate's admission: no gate, no verdict, so that every program that
    imports the run's view (a concept's replay registers every record) finds it compiled. One build
    for all; when it fails, one per record to attribute it. Returns {id: the located errors in its own
    files} for each record whose files do not build (a cause of its own, whatever the reading); a
    record whose build fails only in the files of one of those is left to the fence of its provider.
    Raises `AdmissionUnavailable` when the toolchain did not run or a build failed elsewhere."""
    lib = paths.LIBRARY

    def parts(kind: str, ident: str) -> tuple[list[str], set[str], tuple[str, ...]]:
        if kind == "concept":
            return ([nodeid.concept_module(ident), nodeid.concept_witness_module(ident)],
                    {nodeid.concept_path(ident), nodeid.concept_witness_path(ident)},
                    (nodeid.concept_namespace(ident) + ".", nodeid.concept_witness_namespace(ident) + "."))
        return ([nodeid.rule_module(ident), nodeid.witness_module(ident)], {nodeid.rule_path(ident), nodeid.witness_path(ident)},
                (nodeid.rule_namespace(ident) + ".", nodeid.witness_namespace(ident) + "."))

    def build(recs: list[tuple[str, str]]) -> tuple[int, str]:
        with lean.library_lock(lib):
            try:
                return lean.lake_build(lib, [t for k, i in recs for t in parts(k, i)[0]])
            except lean.LeanUnavailable as e:
                raise AdmissionUnavailable(f"the build of the records waiting for an aggregate did not run: {e}")
    if not records or build(records)[0] == 0:
        return {}
    nodes, concepts = run.all_nodes(), run.all_concepts()
    generated = {g: lib / g for g in gate.GENERATED_LIB}
    bad: dict[str, list[str]] = {}
    for kind, ident in records:
        code, out = build([(kind, ident)])
        if code == 0:
            continue
        _targets, own, namespaces = parts(kind, ident)
        mine, iface, other = gate._located(out, own, namespaces, generated)
        if mine or iface:
            bad[ident] = (mine + iface)[:8]
            continue
        used_nodes, used_concepts, _missing = record_closure(nodes, concepts, kind, ident)
        if (used_nodes | used_concepts) & set(bad):
            continue
        raise AdmissionUnavailable(f"`{ident}`: the build of a record waiting for an aggregate failed outside its files: "
                                   + "; ".join((other or out.splitlines()[-3:])[:4]))
    return bad


def admission_recheck(run: Run, reading: Reading, base: dict, unjudged: list[str] | None = None,
                      notes: list[str] | None = None, awaiting=frozenset(),
                      waiting: dict[str, list[str]] | None = None) -> dict[str, dict]:
    """Rerun today's gates on every accepted record of the effective view, the concepts a record calls
    before it, each gate registering only that record and what it uses (`admission_selection`). Each
    record's entry in `admission.json` is read by its kind (`entry_kind`) before it is used:
    - a verdict entry under the record's current admission key (its context without its obligations,
      the gate's implementation, the acquisition standard) is reused: no gate runs for it;
    - a passing entry of a node reading a rule-set operator whose `judged_key` is its current timeout
      key (only the library its operators range over changed) keeps its judged verdict: its gate runs
      only what reads that library (`gate.library_recheck`), a pass entered under the current key
      with the judged details and today's real-library report;
    - a timeout entry under the record's current timeout key (`timeout_key`: its admission key
      without the library a rule-set operator ranges over) below `ADMISSION_TIMEOUT_BOUND` lets the
      gate run once more; at the bound the record is not timed again (an operational pause: it stays
      without evidence, `unjudged`, and is listed in `unjudged`);
    - an entry under another key, or of another shape (reported in `notes`), is no entry.
    A gate that rejects the record fences it (reason `gate`, its verdict as evidence and the key it
    was rejected under), and everything that calls it (`fence_closure`); the operational selection
    (`.inactive.json`) is rewritten before the next gate. A fence of reason `gate` holds only while the
    record's admission key is the one it names: under another key the current version is held to
    today's gate, and the fence goes to `fence_history` when that gate returns, whatever it says: a
    pass gives it evidence, a rejection fences it under the new key, a timeout or a panic leaves it
    unjudged (never fenced). Until then the fence stands, so no other record's key or registry is
    computed on a library the record has left only for the length of its own gate (its own registry
    keeps it). A fence of reason `dependency` is evaluated again from the record's current
    providers (`dependency_blocker`): it stays, naming the provider that still blocks it, until every
    provider is usable; then it is lifted and the record is held to its own recheck here under its
    current key. Every other fence (`context`, a concept's `dependency_defect`, a fence without a key)
    stays. Returns {id: verdict} of the records fenced here. What a gate that ran reports on a node
    reading a rule-set operator against the run's library (`gate.real_set_notes`) is added to `notes`.

    A record whose gate would read an aggregate of `awaiting` (`awaited_aggregates`: one the run's
    aggregate phase has still to select and admit, so today's reading does not declare it yet) is not
    held to its gate now: a gate on a reading without it rejects it for that alone, and stops before
    its witnesses. It gets no verdict and no fence (a `gate` fence it holds stands), so it has no
    admission evidence (`unjudged`, a waiting code) and is held to its gate under its new key by the
    recheck after the aggregate phase. A line in `notes` names it with those aggregates, and `waiting`
    (when given) receives it with them. Its two modules are built all the same (`build_waiting`), so
    every program importing the view finds them; a record whose own files do not build is fenced
    (`BUILD_FAIL`, a cause of its own) with everything that calls it.

    With `unjudged`, a gate that exceeded its deadline is no judgement: the record gets no evidence
    and is not fenced, its timeout entry counts it (`timeouts` + 1, `timeout_seconds` summed) under its
    current timeout key, and a line naming it is appended to `unjudged`; a panic in isolation is
    reported as a Core defect and counted nowhere. A pass writes a verdict entry, the earlier timeouts
    kept as `timeout_history`. Without `unjudged`, such a gate raises `AdmissionUnavailable`, as does
    a gate that did not judge the record because the toolchain did not run: the gates already running
    end first, and no other begins.

    Up to the run's `workers` gates run at once, as coding gates do: each
    build under the library lock, each evaluation under the shared evaluation lock. A record's
    recheck begins once the rechecks of the records it calls or composes have ended, and a rule-set
    reader's once every record reaching no reader has ended too (`recheck_reach`); its registry is
    the selection as it is then, every id of it kept (`registry.json`), so a fence written while its
    gate runs changes neither what it evaluates nor the key its verdict is entered under. A reader's
    library may still lack the outcome of another reader (or of a record composing one) whose gate
    was running when its recheck began: after the pass, every reader whose entry (a pass, or a `gate`
    fence) names another key than its current one is held to its recheck again, the rechecks of
    those readers side by side as in the pass, until none is left or `READER_RECHECK_ROUNDS` such
    rounds ran; a reader still left then is listed in `unjudged` (in `notes` without it) and is
    rechecked at the next launch. A reader whose gate ended in this pass without a verdict (a
    timeout, a panic) is not held to it again. Each gate's scope check tolerates the task directories of
    the gates running beside it and the admission file. Verdicts, entries and fences are written in
    this thread; the lines added to `notes` and `unjudged` and the result follow the recheck order,
    whatever order the gates end in."""
    from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
    from ..checks import gate
    from ..model.blueprint import ConceptRecord
    from ..loop import concept_order, topological
    from ..store import jsonl
    from . import code as code_phase
    cache = read_admission(run)
    cache_file = run.dir / "admission.json"
    notes = notes if notes is not None else []
    workers = max(1, int(getattr(run.opts, "workers", 1) or 1))
    out: dict[str, dict] = {}
    gd = gate_digest()
    concepts = [ConceptRecord(r) for r in run.all_concepts().values()]
    nodes = [Node(r) for r in run.all_nodes().values()]
    order = [("concept", c.id, c) for c in concept_order(concepts)] + [("node", n.id, n) for n in topological(nodes)]
    reach = recheck_reach(order, run.all_nodes(), run.all_concepts())
    said: dict[str, list[tuple[list, str]]] = {ident: [] for _k, ident, _r in order}
    unsettled: set[str] = set()                               # gates of this recheck that ended without a verdict
    waited: dict[str, list[str]] = waiting if waiting is not None else {}   # records waiting for an aggregate's admission

    def say(ident: str, target: list | None, line: str) -> None:
        if target is not None:
            said[ident].append((target, line))

    def decided(kind: str, ident: str, key: str, verdict: str, details: list[str]) -> None:
        if verdict != "OK":
            run.fence(ident, kind, "gate", verdict=verdict, key=key, evidence=f"{verdict}: " + "; ".join(details[:3])[:500])
            out[ident] = {"verdict": verdict, "details": details}
            index_sync.set_inactive(set(run.fenced), run.opts.run_id)
        else:
            out.pop(ident, None)                              # rejected earlier in this recheck, passing now

    def retire(ident: str, why: str | None) -> None:
        """A `gate` fence whose key changed, once the record's recheck under the new key is decided."""
        if why:
            lift_fence(run, ident, why)
            index_sync.set_inactive(set(run.fenced), run.opts.run_id)

    def waits(kind: str, ident: str) -> bool:
        """Whether the record waits for the admission of an aggregate its gate would read."""
        ids = awaited_aggregates(run, kind, ident, awaiting)
        if not ids:
            return False
        waited[ident] = ids
        say(ident, notes, f"`{ident}`: not held to today's gates yet — its gate reads aggregate(s) {', '.join(f'`{a}`' for a in ids)}, "
                          "which this run's aggregate phase has still to admit; it has no admission evidence until then, and is held "
                          "to today's gates once they are admitted")
        return True

    def prepare(kind: str, ident: str, rec) -> dict | None:
        """The record's recheck up to its gate: None when it is decided without one."""
        if fence_closure(run) or out:
            index_sync.set_inactive(set(run.fenced), run.opts.run_id)
        f = run.fenced.get(ident)
        key, lift = None, None
        if f is not None:
            if f.get("reason") == "gate" and f.get("key"):
                key = admission_key(run, kind, ident, reading, base, gate_value=gd)
                if key == f["key"]:
                    return None                               # rejected under the key it has now
                if waits(kind, ident):
                    return None                               # the fence stands until its gate runs under the new key
                # a rejection holds only for its own key: retired once the new key's gate returns, whatever it says (a pass, a
                # rejection fenced under the new key, or a timeout or panic, which leave the record unjudged)
                lift = "its admission key changed; the earlier rejection held only for its own key"
                say(ident, notes, f"`{ident}`: its admission key changed, so its earlier rejection no longer stands; it is held to "
                                  "today's gate under the new key")
            elif f.get("reason") == "dependency":
                blocker = dependency_blocker(run, kind, ident)
                if blocker is not None:
                    if blocker != f.get("provider"):
                        run.fenced[ident] = {**f, "provider": blocker, "evidence": f"calls or composes `{blocker}`, which is fenced or not usable"}
                    return None
                lift_fence(run, ident, "every record it calls or composes is usable again")
                say(ident, notes, f"`{ident}`: its dependency fence is lifted, every record it uses being usable again; it is held to its "
                                  "own admission and context checks before it is used")
                index_sync.set_inactive(set(run.fenced), run.opts.run_id)
            else:
                return None
        if (f is None or f.get("reason") == "dependency") and waits(kind, ident):
            return None
        key = key or admission_key(run, kind, ident, reading, base, gate_value=gd)
        tkey = timeout_key(run, kind, ident, reading, base, gate_value=gd)
        hit = cache.get(ident)
        k = entry_kind(hit)
        if k == "verdict" and hit.get("key") == key:
            retire(ident, lift)
            decided(kind, ident, key, hit["verdict"], hit.get("details", []))
            return None
        if k == "timeout" and hit.get("key") == tkey and hit["timeouts"] >= ADMISSION_TIMEOUT_BOUND:
            retire(ident, lift)
            say(ident, unjudged, f"`{ident}`: not rechecked — its admission gate exceeded its deadline {hit['timeouts']} times under its "
                                 f"current key ({hit.get('timeout_seconds', 0.0):.0f} s in all); it stays unjudged, an operational pause, "
                                 f"until `python -m harness reopen {run.opts.run_id} --laws <a law waiting on it> --admission`")
            return None
        if hit is not None and k == "other":
            say(ident, notes, f"`{ident}`: its admission entry has no known shape; it is not evidence, the gate runs again and replaces it")
        judged = not (kind == "node" and rec.get("rule_sets") and k == "verdict" and hit.get("verdict") == "OK"
                      and hit.get("judged_key") == tkey)
        sel = admission_selection(run, kind, ident)
        live = {"nodes": [i for i in sel["nodes"] if i not in run.fenced or i == ident],
                "concepts": [c for c in sel["concepts"] if c not in run.fenced or c == ident]}
        registry = {**sel, **live, "keep": sorted(set(live["nodes"]) | set(live["concepts"]) | set(sel["keep"]))}
        accepted = ({k2: r for k2, r in run.all_concepts().items() if k2 != ident} if kind == "concept" else run.all_concepts())
        return {"kind": kind, "ident": ident, "rec": rec, "key": key, "tkey": tkey, "hit": hit, "k": k, "registry": registry,
                "accepted": accepted, "work": run.dir / "admission" / ident.replace(".", "_"), "judged": judged, "lift": lift}

    def gate_of(job: dict):
        t0 = time.monotonic()
        if job["kind"] == "concept":
            v = gate.run_concept_gate(job["rec"], reading, gate.repo_digest(), job["work"], 0, 1, mode="train", accepted=job["accepted"])
        else:
            v = gate.run_gate(job["rec"], reading, gate.repo_digest(), job["work"], 0, 1, accepted_concepts=job["accepted"],
                              acquisition=run.opts.acquisition_profile, **({} if job["judged"] else {"judged": False}))
        return v, time.monotonic() - t0

    def apply(job: dict, result) -> None:
        kind, ident, key, tkey, hit, k = job["kind"], job["ident"], job["key"], job["tkey"], job["hit"], job["k"]
        v, took = result
        retire(ident, job["lift"])
        if v.verdict == gate.GATE_TIMEOUT and unjudged is not None:
            unsettled.add(ident)
            if v.extras.get("panic"):
                say(ident, unjudged, f"`{ident}`: not rechecked at this launch — its evaluation panicked in isolation (a Core defect) "
                                     f"({'; '.join(v.details[:1])[:200]}); it has no admission evidence and is checked again at the next launch")
                return
            was = hit if k == "timeout" and hit.get("key") == tkey else {}
            entry = {"key": tkey, "timeouts": int(was.get("timeouts", 0)) + 1,
                     "timeout_seconds": float(was.get("timeout_seconds", 0.0)) + took, "last": time.strftime("%Y-%m-%dT%H:%M:%S")}
            if was.get("resets"):
                entry["resets"] = list(was["resets"])
            cache[ident] = entry
            jsonl.write_atomic(cache_file, json.dumps(cache, indent=1, ensure_ascii=False))
            say(ident, unjudged, f"`{ident}`: not judged at this launch — its admission gate exceeded its deadline "
                                 f"({'; '.join(v.details[:1])[:200]}); timeout {entry['timeouts']} of {ADMISSION_TIMEOUT_BOUND} under its "
                                 f"current key, {entry['timeout_seconds']:.0f} s in all; it has no admission evidence and is not fenced")
            return
        if v.verdict in (gate.INFRA, gate.GATE_TIMEOUT, "BUDGET_EXHAUSTED"):
            raise AdmissionUnavailable(f"`{ident}`: the gate did not judge it ({v.verdict}: {'; '.join(v.details[:2])})")
        verdict, details = v.verdict, v.details[:6]
        if verdict == "OK" and v.extras.get("judged") is False:          # the judged details, with today's report
            details = ([d for d in hit.get("details", []) if not d.startswith(gate.REAL_SET_DETAILS)]
                       + [d for d in v.details if d.startswith(gate.REAL_SET_DETAILS)])
            say(ident, notes, f"`{ident}`: only the library its rule-set operators range over changed; its judged verdict stands "
                              "and only what reads that library ran again")
        for line in gate.real_set_notes(ident, v.extras.get(gate.REAL_SET, [])):
            say(ident, notes, line)
        reader = kind == "node" and bool(job["rec"].get("rule_sets"))
        cache[ident] = verdict_entry(hit, key, verdict, details, tkey if reader else None)
        jsonl.write_atomic(cache_file, json.dumps(cache, indent=1, ensure_ascii=False))
        decided(kind, ident, key, verdict, details)

    shared = [x for x in [_repo_key(cache_file)] if x]
    running: dict = {}

    def start(job: dict) -> None:
        """The task directory of a gate about to run: the gates running beside it tolerate it, it
        tolerates theirs, its own (whose tolerance list grows as gates start beside it) and the
        admission file, then its registry is written."""
        job["work"].mkdir(parents=True, exist_ok=True)
        own = _repo_key(job["work"], directory=True)
        for other in running.values():
            code_phase.tolerate(other["work"], [own] if own else [])
        dirs = [d for d in (_repo_key(w, directory=True) for w in [job["work"]] + [o["work"] for o in running.values()]) if d]
        code_phase.tolerate(job["work"], dirs + shared, fresh=True)
        (job["work"] / "registry.json").write_text(json.dumps(job["registry"]), encoding="utf-8")

    failure: list[AdmissionUnavailable] = []

    def run_pass(items: list[tuple], reach: dict[str, set[str]]) -> None:
        """The rechecks of `items`, each begun once those `reach` names have ended, up to `workers` gates at once."""
        pending, done = list(items), set()

        def fail(e: AdmissionUnavailable) -> None:
            if not failure:
                failure.append(e)
        with ThreadPoolExecutor(max_workers=workers) as ex:
            while True:
                while not failure and len(running) < workers:
                    item = next((x for x in pending if reach[x[1]] <= done), None)
                    if item is None:
                        break
                    pending.remove(item)
                    job = prepare(*item)
                    if job is None:
                        done.add(item[1])
                        continue
                    start(job)
                    if workers == 1:                          # one at a time: the gate runs in this thread
                        try:
                            apply(job, gate_of(job))
                        except AdmissionUnavailable as e:
                            fail(e)
                        done.add(job["ident"])
                        continue
                    running[ex.submit(gate_of, job)] = job
                if not running:
                    break
                finished, _ = wait(running, return_when=FIRST_COMPLETED)
                for fut in [f for f in running if f in finished]:
                    job = running.pop(fut)
                    try:
                        apply(job, fut.result())
                    except AdmissionUnavailable as e:
                        fail(e)
                    done.add(job["ident"])

    def stale_readers() -> list[tuple]:
        """The rule-set readers whose entry names another key than their current one: a pass (`OK`) or
        a `gate` fence; a reader whose gate ended in this recheck without a verdict, or that waits for
        an aggregate's admission, is not one."""
        rows = []
        for item in order:
            kind, ident, rec = item
            if kind != "node" or not rec.get("rule_sets") or ident in unsettled or ident in waited:
                continue
            f, hit = run.fenced.get(ident), cache.get(ident)
            if f is not None:
                if f.get("reason") != "gate" or not f.get("key"):
                    continue
                stored = f["key"]
            elif entry_kind(hit) == "verdict" and hit.get("verdict") == "OK":
                stored = hit.get("key")
            else:
                continue
            if stored != admission_key(run, kind, ident, reading, base, gate_value=gd):
                rows.append(item)
        return rows

    try:
        run_pass(order, reach)
        rounds = 0
        while not failure:
            fence_closure(run)
            index_sync.set_inactive(set(run.fenced), run.opts.run_id)
            stale = stale_readers()
            if not stale:
                break
            if rounds == READER_RECHECK_ROUNDS:
                for _k, ident, _r in stale:
                    say(ident, unjudged if unjudged is not None else notes,
                        f"`{ident}`: its admission key still changed after {rounds} further recheck(s) of the rule-set readers in "
                        "this recheck (their verdicts change one another's library); it has no admission evidence under its current "
                        "key and is rechecked at the next launch")
                break
            rounds += 1
            run_pass(stale, recheck_reach(stale, run.all_nodes(), run.all_concepts()))
        if waited and not failure:
            kinds = {ident: kind for kind, ident, _r in order}
            try:
                broken = build_waiting(run, [(kinds[i], i) for _k, i, _r in order if i in waited and i not in run.fenced])
            except AdmissionUnavailable as e:
                failure.append(e)
                broken = {}
            for ident, errs in broken.items():
                decided(kinds[ident], ident, admission_key(run, kinds[ident], ident, reading, base, gate_value=gd), "BUILD_FAIL", errs)
                say(ident, notes, f"`{ident}`: waits for an aggregate's admission, but its own files do not build")
            if broken:
                fence_closure(run)
                index_sync.set_inactive(set(run.fenced), run.opts.run_id)
    finally:
        for _k, ident, _r in order:
            for target, line in said[ident]:
                target.append(line)
    if failure:
        raise failure[0]
    return {i: out[i] for _k, i, _r in order if i in out}
