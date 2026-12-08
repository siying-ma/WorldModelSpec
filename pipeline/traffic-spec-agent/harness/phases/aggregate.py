"""Legal aggregates of a run: the planner's representation selection and class mappings, and their
admission by one independent semantic gate, before any node may claim one.

Both sessions are shown, beside the definitions an aggregate's resolution reaches, the posted
definitions of the run's corpus that the road-user class contracts cite: a class carries a legal
kind only under the definitions its contract cites, so the mapping and its verification read their
words and may quote them.

1. Select and derive (planner sessions, `prompts/plan_aggregates.md`): for every (posted
   definition, term) the resolution table resolves, a representation — `aggregate` (the definition
   denotes an extensional set of tracked road-user classes), `not_aggregate`, or `gap` — and, for each aggregate,
   a mapping that classifies every road-user class of the ontology with quotes. The pairs are asked
   in batches (`batches`), one session each, in a fixed order: a batch is a run of whole
   definitions, in definition order, of at most `BATCH_PAIRS` pairs, and a definition with more
   pairs is a batch of its own. Membership is fixed by the resolution table alone, so it does not
   move as pairs are selected; a batch with a pair still to select is asked whole, and shown read-only
   only the rows outside it, so its prompt is the same however far an interrupted batch had come.
   Only its pairs still to select are taken from its answer: a batch never rewrites another's rows.
   Each batch's answer, with its defects, is kept on the digest of its full prompt, model and
   effort, and taken back on the same inputs. The answer is
   checked structurally (`checks/aggregates.py`) and asked for once more with its defects. A pair
   still defective holds the laws that use it for the iteration, uncharged, and is asked again in
   the next; a second such failure of the same pair stops the run (`protocol_failure`). The counts
   are the run's state (`Run.aggregate_failures`), so they survive a resume; they are counted once
   every batch is through, so an interrupted preparation counts nothing and its resume counts once.
2. Verify (one second-vendor session per aggregate, `prompts/verify_aggregate.md`, the reviewer's
   model and effort): `supported`, `contradicted` or `underdetermined` per class, never a
   replacement. Supported classes are admitted as proposed; underdetermined ones become
   `unresolved`. A contradiction returns the whole mapping once to the planner with the gate's
   feedback; the new mapping is checked and verified again, and a class still contradicted becomes
   `unresolved` (`gate_contradiction`). A covered class is checked again on the final statuses:
   every class it names in `covered_by` must still be `included` or `unresolved`, the two lists the
   evaluator reads, otherwise it becomes `unresolved` (`cover_target_not_admitted`), since its
   coverage rested on the road users carrying that class being decided by it. A verifier
   answer malformed after its re-ask, like a verifier session that cannot be launched, raises
   `SessionUnavailable`: nothing is admitted, and the resume verifies again under the session's
   retry budget. No admission is ever made from a transport or protocol failure.
3. Persist: `aggregate_certificates.jsonl` keeps the proposal, any retry, the admitted record, the
   exact verifier requests and responses, the model and effort and every input digest; only the
   admitted record enters the run's reading, and `aggregate_input_manifest.json` records, per
   admitted id, the digests of its inputs: the posted definitions its resolution reaches and those
   the class contracts cite (`cited_definitions`), its
   explicit and nested-definition resolution graph, the precedence configuration, the road-user
   classes and their contracts, its
   selection row, the two prompts, and the planner's and verifier's models and efforts. All three are
   written crash-safe, the certificate first.

Admissions are run artifacts, never library code. A new run derives and gates every aggregate. Before
downstream work in every iteration, every admission is checked (`check_admissions`): one whose inputs are unchanged is reused,
so a resumed run repeats no call; a certificate whose reading entry an interruption lost is restored
from it; one whose inputs changed is stale — an invalidation row is appended (the certificate stays),
the entry leaves the reading, the manifest and the selection, and it is derived again, unless a node
of the run already claims it, and then the run stops (`stale_aggregate`): a changed aggregate under
existing nodes requires a new run. A run on a base run takes the base's admissions whose inputs
are unchanged.

A law-local aggregate (`<law id>:<span>::<term>`) comes from a law's own plan and is admitted the
same way, its quotes verbatim in the law; its admission is bound to the record's content, so a
re-plan that writes the same id with another mapping is gated again and replaces it. A plan that claims a definition-scoped id the selection
did not make an aggregate goes back to the selection role once (`correct_claims`); a second such
claim closes the law.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

from ..agents import render
from ..agents.session import SessionUnavailable, model_identity
from ..checks import aggregates as checks
from ..model import corpus, definitions as definitions_mod
from ..model.ontology import Ontology
from ..model.reading import Reading
from ..store import jsonl, paths
from ..store.state import Run
from . import validate as validate_phase

PLACEHOLDERS_PLAN_AGGREGATES = ("definitions", "uses", "classes", "selection", "aggregate_gate_feedback")
BATCH_PAIRS = 20                 # the (definition, term) pairs one selection session is asked at most, but for one larger definition
PLACEHOLDERS_VERIFY_AGGREGATE = ("definition", "classes", "record")
GATE_VERDICTS = ("supported", "contradicted", "underdetermined")


def _ws(s) -> str:
    return " ".join(str(s or "").split())


def selection_file(run: Run) -> Path:
    return run.dir / "aggregate_selection.jsonl"


def certificates_file(run: Run) -> Path:
    return run.dir / "aggregate_certificates.jsonl"


def manifest_file(run: Run) -> Path:
    return run.dir / "aggregate_input_manifest.json"


def load_selection(run: Run) -> dict[tuple[str, str], dict]:
    return {(r["definition"], r["term"]): r for r in jsonl.read_strict(selection_file(run))}


def save_selection(run: Run, rows: dict[tuple[str, str], dict]) -> None:
    jsonl.write_rows(selection_file(run), list(rows.values()))


def _prompt_digest(name: str) -> str:
    return checks.digest((paths.PROMPTS / name).read_text(encoding="utf-8"))


def inputs_of(run: Run, rec_or_entry: dict, table: dict, defs_by_id: dict, onto: Ontology, laws: dict | None,
              selection: dict[tuple[str, str], dict] | None = None) -> dict:
    """The digests of everything an admission depends on, each model as the model it is (`_identity`);
    `selection` is the run's selection unless another is given (a base run's, for an admission taken
    from it)."""
    aid = rec_or_entry.get("aggregate_id") or rec_or_entry.get("id")
    definition = rec_or_entry.get("definition") or ""
    if checks.law_local(aid):
        law_id = aid.split(":", 1)[0]
        sources = ({law_id: _ws(laws[law_id].text)} if laws and law_id in laws else {}) | cited_sources(table, onto, defs_by_id)
        row = None
    else:
        sources = _sources(table, defs_by_id, definition, onto)
        row = next((r for r in (load_selection(run) if selection is None else selection).values() if r.get("target") == aid), None)
    return {"definitions": evidence_digest(sources, table, onto, defs_by_id), "resolution": checks.digest(checks.resolution_of(table, definition)),
            "precedence": definitions_mod.precedence_hash(run), "ontology": checks.ontology_digest(onto), "selection": checks.digest(row),
            "prompts": checks.digest({"plan_aggregates": _prompt_digest("plan_aggregates.md"), "verify_aggregate": _prompt_digest("verify_aggregate.md")}),
            "models": checks.digest({"planner": _identity(run, run.opts.model), "plan_effort": run.opts.plan_effort,
                                     "verifier": _identity(run, verifier_of(run.opts)[0]), "review_effort": verifier_of(run.opts)[1]})}


def _load_manifest(run: Run) -> dict:
    m = jsonl.read_json(manifest_file(run), {})
    m.setdefault("aggregates", {})
    return m


def _save_manifest(run: Run, m: dict) -> None:
    files = {}
    for name, f in (("laws", Path(run.opts.laws)), ("definitions", Path(run.opts.laws).with_name("definitions.jsonl"))):
        if f.exists():
            files[name] = checks.digest(f.read_text(encoding="utf-8"))
    m["files"] = files
    jsonl.write_atomic(manifest_file(run), json.dumps(m, ensure_ascii=False, indent=1) + "\n")


def _set_reading(run: Run, entry: dict | None, remove: str | None = None) -> None:
    data = jsonl.read_json(run.reading_file, {"params": [], "aggregates": []})
    aggs = [a for a in data.get("aggregates", []) if a.get("id") and a.get("id") != remove and (entry is None or a.get("id") != entry["id"])]
    if entry is not None:
        aggs.append(entry)
    data["aggregates"] = aggs
    jsonl.write_atomic(run.reading_file, json.dumps(data, ensure_ascii=False, indent=1) + "\n")


def _record_admission(run: Run, cert: dict, inputs: dict) -> None:
    """The certificate, then the reading entry, then the manifest entry, each written crash-safe."""
    cert = {**cert, "inputs": inputs, "input_digest": checks.digest(inputs), "iteration": run.iteration}
    jsonl.append_atomic(certificates_file(run), cert)
    _set_reading(run, {**cert["admitted"], "admitted": f"{run.opts.run_id}/iter-{run.iteration:03d}"})
    m = _load_manifest(run)
    m["aggregates"][cert["aggregate_id"]] = {"inputs": inputs, "input_digest": cert["input_digest"], "certificate": cert["admitted"]["certificate"]}
    _save_manifest(run, m)


def _effective_certificates(rows: list[dict]) -> dict[str, dict]:
    """Per aggregate id, its latest certificate that no later row invalidated."""
    out: dict[str, dict] = {}
    for r in rows:
        aid = r.get("aggregate_id")
        if r.get("invalidates"):
            if aid in out and out[aid].get("admitted", {}).get("certificate") == r["invalidates"]:
                del out[aid]
        elif r.get("admitted"):
            out[aid] = r
    return out


def certificate_digests(run: Run) -> dict[str, str]:
    """Each effective admitted aggregate's gate digest. The audit file is strict: a damaged
    certificate log is a run-level data-integrity failure, never missing evidence."""
    return {aid: str(rec.get("gate_input_digest", ""))
            for aid, rec in _effective_certificates(jsonl.read_strict(certificates_file(run))).items()}


def _drop_orphan_selections(run: Run, selected: dict[tuple[str, str], dict]) -> set[tuple[str, str]]:
    """Remove aggregate selections whose gate never produced a certificate. This is the crash
    boundary between selection and admission: on resume those pairs are selected and derived
    again instead of being mistaken for completed work."""
    admitted = Reading(run.reading_file).aggregate_ids()
    certified = set(_effective_certificates(jsonl.read_strict(certificates_file(run))))
    orphaned = {key for key, row in selected.items()
                if row.get("representation") == "aggregate"
                and row.get("target") not in admitted
                and row.get("target") not in certified}
    if orphaned:
        for key in orphaned:
            del selected[key]
        save_selection(run, selected)
    return orphaned


def check_admissions(run: Run, laws: dict, defs: list[dict], onto: Ontology, claimants: dict[str, list[str]]) -> tuple[list[str], list[str]]:
    """Before downstream work: reuse the admissions whose inputs are unchanged, restore one whose
    reading entry an interruption lost, take a base run's unchanged admissions, and retire the stale
    ones. Returns (notes, why the run must stop): a stale admission a node already claims stops it."""
    table = definitions_mod.load_table(run)
    defs_by_id = {str(d.get("id")): d for d in defs}
    notes, stop = [], []
    certs = _effective_certificates(jsonl.read_strict(certificates_file(run)))
    reading = Reading(run.reading_file)
    m = _load_manifest(run)
    for aid, cert in certs.items():                              # restore companions an interrupted admission lost
        if cert.get("input_digest") != checks.digest(inputs_of(run, cert["admitted"], table, defs_by_id, onto, laws)):
            continue
        restored = []
        if reading.aggregate(aid) is None:
            _set_reading(run, {**cert["admitted"], "admitted": f"{run.opts.run_id}/iter-{cert.get('iteration', 0):03d}"})
            restored.append("reading")
        have = m["aggregates"].get(aid)
        if not have or have.get("input_digest") != cert["input_digest"] or have.get("certificate") != cert["admitted"]["certificate"]:
            m["aggregates"][aid] = {"inputs": cert["inputs"], "input_digest": cert["input_digest"], "certificate": cert["admitted"]["certificate"]}
            _save_manifest(run, m)
            restored.append("manifest")
        if restored:
            notes.append(f"aggregate `{aid}`: restored its {' and '.join(restored)} from the certificate")
    if run.opts.base_run:
        n2, s2 = import_from(run, run.opts.base_run, laws, defs, onto, claimants, table=table)
        notes += n2
        stop += s2
    m = _load_manifest(run)
    selection = load_selection(run)
    for entry in list(Reading(run.reading_file).data.get("aggregates", [])):
        aid = entry.get("id")
        cur = inputs_of(run, entry, table, defs_by_id, onto, laws)
        have = m["aggregates"].get(aid)
        if have and have.get("input_digest") == checks.digest(cur):
            continue
        changed = sorted(k for k in cur if not have or have.get("inputs", {}).get(k) != cur[k])
        jsonl.append_atomic(certificates_file(run), {"aggregate_id": aid, "invalidates": entry.get("certificate"), "changed": changed,
                                                     "iteration": run.iteration})
        _set_reading(run, None, remove=aid)
        m["aggregates"].pop(aid, None)
        _save_manifest(run, m)
        for key, row in list(selection.items()):
            if row.get("target") == aid:
                del selection[key]
        save_selection(run, selection)
        if claimants.get(aid):
            stop.append(f"aggregate `{aid}` is stale ({', '.join(changed)} changed) and nodes {sorted(claimants[aid])} claim it")
        else:
            notes.append(f"aggregate `{aid}`: stale ({', '.join(changed)} changed); invalidated, derived again")
    write_current_view(run)                                      # an invalidated certificate leaves it; a resume rebuilds it
    return notes, stop


def import_from(run: Run, source: str, laws: dict, defs: list[dict], onto: Ontology, claimants: dict[str, list[str]],
                table: dict | None = None) -> tuple[list[str], list[str]]:
    """Take the stored run `source`'s effective aggregate admissions whose inputs, computed now under
    this run, are unchanged (each compared with the source's own selection row, and taken with it),
    each recorded in this run as admitted from that source (`imported_from`); an aggregate the run's
    reading already holds is left as it is. A base run's are taken at every launch of a run that
    names it; a subset run's source's once, at the run's entry. Returns (notes, why the run must
    stop): an admission whose inputs changed and that a node of the run claims (`claimants`)."""
    table = definitions_mod.load_table(run) if table is None else table
    defs_by_id = {str(d.get("id")): d for d in defs}
    notes, stop = [], []
    role = "base run" if source == run.opts.base_run else "source run"
    base = paths.run_dir(source)
    base_certs = _effective_certificates(jsonl.read_strict(base / "aggregate_certificates.jsonl"))
    base_selection = {(r["definition"], r["term"]): r for r in jsonl.read_strict(base / "aggregate_selection.jsonl")}
    for aid, cert in base_certs.items():
        if Reading(run.reading_file).aggregate(aid) is not None:
            continue
        # the source's admission rests on the source's selection row: it is compared with that row, and taken with it
        cur = inputs_of(run, cert["admitted"], table, defs_by_id, onto, laws, selection=base_selection)
        if cert.get("input_digest") == checks.digest(cur):
            selected = load_selection(run)
            selected.update({k: r for k, r in base_selection.items() if r.get("target") == aid and k not in selected})
            save_selection(run, selected)
            _record_admission(run, {**cert, "imported_from": source}, cur)
            notes.append(f"aggregate `{aid}`: taken from {role} `{source}`'s admission, its inputs unchanged")
        elif claimants.get(aid):
            stop.append(f"aggregate `{aid}` of {role} `{source}` has changed inputs and is claimed by {claimants[aid]}")
        elif source != run.opts.base_run:
            changed = sorted(k for k in cur if (cert.get("inputs") or {}).get(k) != cur[k])
            notes.append(f"aggregate `{aid}` of {role} `{source}` not taken: its inputs changed ({', '.join(changed)})")
    return notes, stop


# ---------------------------------------------------------------------------------------------
# The operator's current view of the aggregate downgrades
# ---------------------------------------------------------------------------------------------
#: The operator's file, beside `TO_USER.md`, that lists the downgrades holding now.
VIEW_NAME = "AGGREGATE_DOWNGRADES.md"


def view_file(run: Run) -> Path:
    return run.dir / VIEW_NAME


def current_admissions(run: Run) -> list[tuple[dict, dict]]:
    """(reading entry, certificate) of each aggregate in the run's reading whose effective
    certificate is the one that entry was admitted from: the certificates that hold now. An entry
    with no such certificate (an operator's base reading, an invalidated or re-verified admission)
    has none."""
    certs = _effective_certificates(jsonl.read_strict(certificates_file(run)))
    out = []
    for entry in Reading(run.reading_file).data.get("aggregates", []):
        cert = certs.get(entry.get("id"))
        if cert and entry.get("certificate") and cert.get("admitted", {}).get("certificate") == entry.get("certificate"):
            out.append((entry, cert))
    return out


def current_plan_nodes(run: Run) -> dict[str, dict]:
    """The accepted nodes in their law's current plan (`state.current_plan_nodes`)."""
    from ..store.state import current_plan_nodes as current
    return current(run)


def reaching_nodes(run: Run, aid: str) -> tuple[list[str], dict[str, str]]:
    """The accepted nodes in their law's current plan (`current_plan_nodes`) that reach aggregate
    `aid` now: (those that claim it directly or through an accepted concept that claims it, those that
    compose one of them, each with the node it composes on the way). A fenced record reaches nothing."""
    from ..model import nodeid
    from ..model.blueprint import ConceptRecord, Node
    atom = f"ru.aggregate={aid}"
    concepts = {i: ConceptRecord(r) for i, r in run.all_concepts().items() if not r.get("fenced")}
    via = {i for i, c in concepts.items() if atom in c.claimed_atoms()}
    grew = True
    while grew:                                                  # a concept that uses one that claims it claims it too
        more = {i for i, c in concepts.items() if i not in via and c.refs() & via}
        grew, via = bool(more), via | more
    nodes = {i: Node(r) for i, r in current_plan_nodes(run).items()}
    direct = sorted(i for i, n in nodes.items() if atom in n.claimed_atoms() or {c for c in n.claimed_atoms() if nodeid.is_concept_id(c)} & via)
    through: dict[str, str] = {}
    reached = set(direct)
    grew = True
    while grew:
        grew = False
        for i, n in sorted(nodes.items()):
            if i in reached:
                continue
            hit = next((str(c.get("rule")) for c in n.compositions_read() if str(c.get("rule")) in reached), None)
            if hit:
                through[i], grew = hit, True
                reached.add(i)
    return direct, through


def _cycles(table: dict, definition: str) -> list[list[str]]:
    return [list(d["cycle"]) for d in checks.resolution_of(table, definition).get("dependencies", []) if d.get("cycle")] if definition else []


def _admitted_record(cert: dict) -> dict:
    """The mapping record a certificate admitted: the planner's re-proposal when it wrote one, else
    its proposal."""
    retry = cert.get("retry") or {}
    return retry.get("record") or cert.get("proposal") or {}


def current_view(run: Run, closure: bool = False) -> str:
    """The operator's view of the aggregate classes unresolved now, rebuilt in full from the
    certificates that hold now (`current_admissions`) and the run's accepted records, never from an
    earlier view: one line per (aggregate, class, certificate digest) the admitted entry holds
    unresolved, saying why: a certificate's downgrade, with the verifier's reason, or the admitted
    mapping's own classification, with the planner's reason; each with the laws that used the pair
    when it was admitted and the accepted nodes that reach it as of this iteration
    (`reaching_nodes`), which later acceptances may extend. The node closure is computed only with `closure` (after the plan and
    after integration); a view written at an admission, before them, says it is not yet computed,
    so a run that stops there shows neither an empty nor an earlier closure as current. An
    aggregate that includes no class, and a nested-definition cycle in its resolution, are listed
    as flags. A downgrade of a certificate since invalidated or replaced is not listed. The view
    reports: it files no gap, holds no law and grants nothing."""
    out = [f"# Aggregate classes unresolved now (as of iteration {run.iteration})", "",
           "Rebuilt in full from each admitted aggregate's current certificate and the run's accepted records each time it "
           "is written. A report: nothing here files a gap, holds a law or grants a change.", ""]
    try:
        admissions = current_admissions(run)
        table = definitions_mod.load_table(run)
    except (jsonl.DataIntegrityError, OSError, ValueError) as e:
        return "\n".join(out + [f"The view cannot be rebuilt: {type(e).__name__}: {str(e)[:300]}", ""])
    lines, flags = [], []
    for entry, cert in sorted(admissions, key=lambda x: x[0]["id"]):
        aid, digest = entry["id"], entry["certificate"]
        direct, through = reaching_nodes(run, aid) if closure else ([], {})
        laws = cert.get("laws_at_admission")
        laws_s = ", ".join(f"`{l}`" for l in laws) if laws else ("none" if laws is not None else "not recorded with the certificate")
        nodes_s = ", ".join([f"`{i}` (directly)" for i in direct] + [f"`{i}` (composes `{through[i]}`)" for i in sorted(through)]) or "none"
        fields = [f"  - laws referencing the pair at admission: {laws_s}",
                  f"  - accepted nodes in their law's current plan referencing it directly or through composition, as of iteration "
                  f"{run.iteration}: {nodes_s}" if closure
                  else f"  - accepted nodes in their law's current plan referencing it directly or through composition: not yet computed (iteration {run.iteration} "
                       "has not reached its plan or its integration since this view was written)"]
        downgrades = {d.get("class"): d for d in cert.get("downgrades", [])}
        planned = {c.get("class"): c for c in _admitted_record(cert).get("classifications", []) if isinstance(c, dict)}
        for c in sorted(set(entry.get("unresolved", [])) | set(downgrades)):
            d = downgrades.get(c)
            why = (f"downgraded to unresolved ({d.get('why')}); the verifier: {_ws(d.get('reason')) or '(no reason given)'}" if d
                   else f"unresolved in the admitted mapping; the planner: {_ws(planned.get(c, {}).get('reason')) or '(no reason given)'}")
            lines += [f"- `{aid}` · class `{c}` · certificate `{digest}`: {why}"] + fields
        if not entry.get("included"):
            flags += [f"- `{aid}` · certificate `{digest}`: includes no class (every class is excluded, covered or unresolved)"] + fields
        for c in _cycles(table, str(cert.get("admitted", {}).get("definition") or cert.get("proposal", {}).get("definition") or "")):
            flags += [f"- `{aid}` · certificate `{digest}`: its nested definitions form a cycle ({' → '.join(c)}); flagged, it decides nothing"]
    out += ["## Classes unresolved", ""] + (lines or ["(none)"]) + ["", "## Flags", ""] + (flags or ["(none)"])
    return "\n".join(out) + "\n"


def write_current_view(run: Run, closure: bool = False) -> None:
    """Write the operator's current view (`current_view`) over the previous one; `closure` after the
    plan and after integration. A view that cannot be computed says why and stops nothing: it is a
    report."""
    try:
        text = current_view(run, closure)
    except Exception as e:                                       # a report never stops the run
        text = f"# Aggregate classes unresolved now\n\nThe view cannot be rebuilt: {type(e).__name__}: {str(e)[:300]}\n"
    jsonl.write_atomic(view_file(run), text)


def _classes_block(onto: Ontology) -> str:
    return "### The classes of road users of the ontology\n\n" + "\n".join(f"- `{c}`: {onto.contract(c)}" for c in checks.road_user_classes(onto)) + "\n"


def _cites(contract: str, source: str) -> bool:
    return bool(source) and re.search(r"(?<![\w.])" + re.escape(source) + r"(?![\w])", contract) is not None


def cited_definitions(onto: Ontology, defs_by_id: dict[str, dict]) -> dict[str, str]:
    """The posted definitions the road-user class contracts cite, id → text: a definition of the
    run's corpus whose source (its `source` field, as `<code> <section>`) a class contract names as a
    whole citation."""
    contracts = " ".join(onto.contract(c) for c in checks.road_user_classes(onto))
    return {i: _ws(d.get("text")) for i, d in sorted(defs_by_id.items()) if _cites(contracts, _ws(d.get("source")))}


def cited_uses(table: dict, onto: Ontology, defs_by_id: dict[str, dict]) -> list[dict]:
    """The meanings of the defined terms the cited definitions use, followed through the meanings
    reached: for each definition read (`from`), each term its words use as the table resolves it from
    that definition's own place, with its precedence step, its status and the definitions it reaches
    (`chain`). `via` is the path of definitions read from a cited one to `from`, and `classes` the
    classes whose contracts cite the first of them. A use the precedence withholds is kept with the
    status `withheld` and never followed; a definition is read once, so a cycle stops."""
    contracts = {c: onto.contract(c) for c in checks.road_user_classes(onto)}
    queue = [(x, [x]) for x in cited_definitions(onto, defs_by_id)]
    read = {x for x, _ in queue}
    out = []
    while queue:
        x, via = queue.pop(0)
        classes = sorted(c for c, k in contracts.items() if _cites(k, _ws(defs_by_id[via[0]].get("source"))))
        for r in definitions_mod.uses_of(table, x):
            if r.get("status") not in ("resolved", "withheld") or not r.get("chain") or not all(d in defs_by_id for d in r["chain"]):
                continue
            out.append({"from": x, "term": r["term"], "status": r["status"], "step": r.get("step"), "chain": list(r["chain"]),
                        "via": via, "classes": classes})
            if r["status"] == "resolved":
                for d in r["chain"]:
                    if d not in read:
                        read.add(d)
                        queue.append((d, via + [d]))
    return out


def cited_sources(table: dict, onto: Ontology, defs_by_id: dict[str, dict]) -> dict[str, str]:
    """The cited definitions, then the definitions their words' meanings reach (`cited_uses`)."""
    return cited_definitions(onto, defs_by_id) | {d: _ws(defs_by_id[d].get("text")) for u in cited_uses(table, onto, defs_by_id)
                                                  if u["status"] == "resolved" for d in u["chain"]}


def _sources(table: dict, defs_by_id: dict[str, dict], definition: str, onto: Ontology) -> dict[str, str]:
    """What an aggregate's mapping may quote: the posted definitions its resolution reaches, then those
    the class contracts cite and the meanings of the words these use."""
    return {d: _ws(defs_by_id[d].get("text")) for d in definitions_mod.source_ids(table, definition)
            if d in defs_by_id} | cited_sources(table, onto, defs_by_id)


def evidence_digest(sources: dict[str, str], table: dict, onto: Ontology, defs_by_id: dict[str, dict]) -> str:
    """The digest of an aggregate's posted evidence: its texts, and which cited definition's word each
    meaning reached through the cited definitions explains."""
    return checks.digest({"sources": sources, "cited_uses": cited_uses(table, onto, defs_by_id)})


def _meanings_block(uses: list[dict], defs_by_id: dict[str, dict], shown: set[str]) -> str:
    """The meanings `cited_uses` reaches, each with the word and the definition it explains, and the
    uses the precedence withholds; the text of a meaning not shown above it is given here."""
    if not uses:
        return ""
    by_def: dict[str, list[str]] = {}
    held = []
    for u in uses:
        whose = (f"cited by {', '.join(f'`{c}`' for c in u['classes'])}" if len(u["via"]) == 1
                 else "itself the meaning of a word listed here")
        if u["status"] == "withheld":
            held.append(f"- \"{u['term']}\" in `{u['from']}` ({whose}): the precedence withholds "
                        f"{', '.join(f'`{d}`' for d in u['chain'])} as its meaning, and no definition here explains it")
            continue
        for d in u["chain"]:
            by_def.setdefault(d, []).append(f"\"{u['term']}\" in `{u['from']}` ({whose})")
    lines = [f"- `{d}`, the meaning of {'; of '.join(fors)}" + ("" if d in shown else f": {_ws(defs_by_id[d].get('text'))}")
             for d, fors in by_def.items()]
    return ("\n### The meanings of the defined words the cited definitions use\n\n"
            "Each definition here is the meaning of the word named, in the definition named, and of no other word: "
            "listed here, it explains nothing in any other definition.\n\n" + "\n".join(lines + held) + "\n")


def _uses_block(pairs: dict[tuple[str, str], list[str]]) -> str:
    out = []
    for (d, t), ls in sorted(pairs.items()):
        out.append(f"- `{d}` / \"{t}\": used by {', '.join(sorted(set(ls)))}")
    return "### The defined terms the laws use\n\n" + ("\n".join(out) or "(none)") + "\n"


def _defs_block(pairs, table, defs_by_id, onto: Ontology) -> str:
    ids = []
    for (d, _t) in pairs:
        for x in definitions_mod.source_ids(table, d):
            if x not in ids:
                ids.append(x)
    cited = {i: v for i, v in cited_definitions(onto, defs_by_id).items() if i not in ids}
    return ("### The posted definitions\n\n" + "\n".join(f"- `{i}`: {_ws(defs_by_id[i].get('text'))}" for i in ids if i in defs_by_id) + "\n"
            + ("\n### The posted definitions the class contracts cite\n\n" + "\n".join(f"- `{i}`: {v}" for i, v in cited.items()) + "\n"
               if cited else "")
            + _meanings_block(cited_uses(table, onto, defs_by_id), defs_by_id, set(ids) | set(cited)))


def _answer_defects(a: dict, pairs, table, defs_by_id, onto, want_pairs: set) -> list[str]:
    errs = []
    if set(a) - {"selection", "aggregates"}:
        errs.append("the answer has exactly the keys `selection` and `aggregates`")
    rows = a.get("selection") if isinstance(a.get("selection"), list) else None
    recs = a.get("aggregates") if isinstance(a.get("aggregates"), list) else None
    if rows is None or recs is None:
        return errs + ["`selection` and `aggregates` are lists"]
    sub = {"laws": {law: [r for r in rs if (r.get("definition"), r.get("term")) in want_pairs] for law, rs in table.get("laws", {}).items()}}
    sel, e = checks.validate_selection(rows, sub, defs_by_id)
    errs += e
    errs += [f"selection {d} / {t!r}: missing" for (d, t) in sorted(want_pairs - set(sel))]
    targets = {r["target"] for r in sel.values() if r["representation"] == "aggregate"}
    by_id = {}
    for rec in recs:
        aid = rec.get("aggregate_id") if isinstance(rec, dict) else None
        if aid not in targets:
            errs.append(f"aggregate `{aid}`: no selection row makes it an aggregate"); continue
        if aid in by_id:
            errs.append(f"aggregate `{aid}`: derived twice"); continue
        by_id[aid] = rec
        row = next(r for r in sel.values() if r["target"] == aid)
        errs += checks.record_defects(rec, onto, _sources(table, defs_by_id, row["definition"], onto))
    errs += [f"aggregate `{t}`: selected but not derived" for t in sorted(targets - set(by_id))]
    return errs


def batches(pairs) -> list[list[tuple[str, str]]]:
    """The selection batches over (definition, term) pairs, in a fixed order: whole definitions in
    definition order, filled up to `BATCH_PAIRS` pairs; a definition's pairs are never split, and one
    with more is a batch of its own."""
    groups: dict[str, list[tuple[str, str]]] = {}
    for p in sorted(set(pairs)):
        groups.setdefault(p[0], []).append(p)
    out, cur = [], []
    for d in sorted(groups):
        if cur and len(cur) + len(groups[d]) > BATCH_PAIRS:
            out.append(cur)
            cur = []
        cur = cur + groups[d]
    return out + ([cur] if cur else [])


def batch_label(batch: list[tuple[str, str]]) -> str:
    """A batch's files are named by its membership, never by its place in the order."""
    return "plan_aggregates_" + checks.digest(sorted(batch))[:12]


def batch_context(run: Run, out_dir: Path, batch, earlier: set) -> dict:
    """The batch's read-only rows, fixed before its first call. Rows newly selected by later batches
    cannot change an interrupted batch's input. A changed row already shown, or a newly selected
    earlier pair, does change it; a new iteration has its own copy. Missing context for a cached
    answer is damaged state, never a reason to silently ask for that answer again."""
    members = set(batch)
    current = {k: r for k, r in load_selection(run).items() if k not in members}
    label = batch_label(batch)
    f = out_dir / f"{label}_context.jsonl"
    if f.exists():
        rows = jsonl.read_strict(f)
        if any(not isinstance(r.get("definition"), str) or not isinstance(r.get("term"), str) for r in rows):
            raise jsonl.DataIntegrityError(f, None, "a context row names its definition and term")
        saved = {(r["definition"], r["term"]): r for r in rows}
        if len(saved) != len(rows) or set(saved) & members:
            raise jsonl.DataIntegrityError(f, None, "the context repeats a pair or contains this batch's own pair")
        if all(current.get(k) == r for k, r in saved.items()) and (set(current) & earlier) <= set(saved):
            return saved
    elif (out_dir / f"{label}_answer.json").exists():
        raise jsonl.DataIntegrityError(f, None, "the cached batch answer has no saved read-only context")
    current = {k: current[k] for k in sorted(current)}
    jsonl.write_rows(f, list(current.values()))
    return current


def select_and_derive(run: Run, table: dict, defs: list[dict], onto: Ontology, want: set[tuple[str, str]], out_dir: Path,
                      feedback: str = "", label: str = "plan_aggregates", shown: dict | None = None,
                      keep_defective: bool = False) -> tuple[dict, list[dict], list[str]]:
    """One planner session over the (definition, term) pairs `want`: (valid selection rows, valid
    mapping records, the defects that remained after the one re-ask). `shown` is the rows it is shown
    read-only (the run's selection unless given); `keep_defective` as in `validate._session`."""
    defs_by_id = {str(d.get("id")): d for d in defs}
    pairs = {p: ls for p, ls in checks.pairs_of(table).items() if p in want}
    if not pairs:
        return {}, [], []
    existing = load_selection(run) if shown is None else shown
    prompt = render.render("plan_aggregates.md", {
        "definitions": _defs_block(pairs, table, defs_by_id, onto),
        "uses": _uses_block(pairs),
        "classes": _classes_block(onto),
        "selection": "### Rows already selected (read-only)\n\n" + ("\n".join(f"- `{r['definition']}` / \"{r['term']}\": {r['representation']}"
                                                                        for r in existing.values()) or "(none)") + "\n",
        "aggregate_gate_feedback": feedback or "(none)"})
    check = lambda a: _answer_defects(a, pairs, table, defs_by_id, onto, set(pairs))
    answer, errs = validate_phase._session(run, out_dir, label, prompt, check=check, model=run.opts.model, effort=run.opts.plan_effort,
                                           role="work", keep_defective=keep_defective)
    if answer is None:
        return {}, [], errs or ["dry run: no selection"]
    sub = {"laws": {law: [r for r in rs if (r.get("definition"), r.get("term")) in set(pairs)] for law, rs in table.get("laws", {}).items()}}
    sel, _e = checks.validate_selection(answer.get("selection") or [], sub, defs_by_id)
    recs = []
    for rec in answer.get("aggregates") or []:
        row = next((r for r in sel.values() if r.get("representation") == "aggregate" and r.get("target") == rec.get("aggregate_id")), None)
        if row and not checks.record_defects(rec, onto, _sources(table, defs_by_id, row["definition"], onto)):
            recs.append(rec)
    return sel, recs, errs


def _verify_defects(a: dict, aid: str, classes: list[str]) -> list[str]:
    errs = []
    if set(a) != {"aggregate_id", "classifications"}:
        errs.append("the answer has exactly the keys `aggregate_id` and `classifications`")
    if a.get("aggregate_id") != aid:
        errs.append(f"`aggregate_id` is `{aid}`")
    cls = a.get("classifications")
    if not isinstance(cls, list):
        return errs + ["`classifications` is a list"]
    got = [c.get("class") for c in cls if isinstance(c, dict)]
    if sorted(got) != sorted(classes) or len(got) != len(set(got)):
        errs.append(f"every class appears exactly once: {classes}")
    for c in cls:
        if not isinstance(c, dict) or set(c) != {"class", "verdict", "reason"}:
            errs.append("each classification has exactly `class`, `verdict` and `reason`"); continue
        if c.get("verdict") not in GATE_VERDICTS:
            errs.append(f"{c.get('class')}: verdict is one of {list(GATE_VERDICTS)}")
        if not _ws(c.get("reason")):
            errs.append(f"{c.get('class')}: a reason")
    return errs


def verifier_of(opts) -> tuple[str | None, str | None]:
    """The aggregate verifier's model, as a request names it, and its effort: its own when given, else
    the reviewer's."""
    return (opts.aggregate_verifier_model or opts.reviewer_model,
            opts.aggregate_verifier_effort or (opts.review_effort if not opts.aggregate_verifier_model else None))


def _identity(run: Run, model: str | None) -> str | None:
    """`model` as the model it is (`session.model_identity` on the run's price table), the form every
    admission input and certificate records, never the route a request names."""
    return model_identity(model, getattr(run.opts, "model_prices", None))


def verify(run: Run, rec: dict, sources: dict[str, str], onto: Ontology, out_dir: Path, label: str,
           uses: list[dict] | None = None) -> tuple[dict | None, dict]:
    """The second-vendor verdicts on a mapping, by class, or None when the answer stayed malformed;
    with the exact request and response for the certificate. `SessionUnavailable` propagates."""
    classes = checks.road_user_classes(onto)
    prompt = render.render("verify_aggregate.md", {
        "definition": "### The posted definition(s)\n\n" + "\n".join(f"- `{k}`: {v}" for k, v in sources.items()) + "\n"
                      + _meanings_block(uses or [], {}, set(sources)),
        "classes": _classes_block(onto),
        "record": "### The proposed classification\n\n```json\n" + json.dumps(rec, ensure_ascii=False, indent=1) + "\n```\n"})
    model, effort = verifier_of(run.opts)
    answer, errs = validate_phase._session(run, out_dir, label, prompt, check=lambda a: _verify_defects(a, rec["aggregate_id"], classes),
                                           model=model, effort=effort)
    exchange = {"request_digest": checks.digest({"prompt": prompt, "model": _identity(run, model), "effort": effort}),
                "prompt_hash": checks.digest(prompt), "response": answer, "defects": errs}
    if answer is None or errs:
        return None, exchange
    return {c["class"]: c for c in answer["classifications"]}, exchange


def _statuses(rec: dict) -> dict[str, str]:
    return {c["class"]: c["status"] for c in rec["classifications"]}


def gate(run: Run, rec: dict, sources: dict[str, str], onto: Ontology, out_dir: Path, retry,
         digests: dict[str, str], uses: list[dict] | None = None) -> tuple[dict, dict]:
    """Admit one mapping: (the reading entry, the certificate row). `retry(rec, feedback)` is the
    planner's one re-proposal after a contradiction (None when it wrote no valid mapping); `uses`
    names, for the verifier, which word of which cited definition each meaning in `sources` explains."""
    aid = rec["aggregate_id"]
    cert = {"aggregate_id": aid, "proposal": rec, "retry": None, "exchanges": [], "downgrades": [],
            "model": _identity(run, verifier_of(run.opts)[0]), "effort": verifier_of(run.opts)[1], **digests}
    verdicts, ex = verify(run, rec, sources, onto, out_dir, f"verify_{checks.slug(aid)}", uses)
    cert["exchanges"].append(ex)
    current = rec
    if verdicts is None:
        raise SessionUnavailable(f"the aggregate gate's answer for `{aid}` stayed malformed; nothing is admitted")
    contradicted = [c for c, v in verdicts.items() if v["verdict"] == "contradicted"]
    if contradicted:
        feedback = "\n".join(f"- `{aid}` class `{c}`: proposed {_statuses(rec)[c]}; the gate found the posted words support "
                             f"another decided status: {_ws(verdicts[c]['reason'])}" for c in contradicted)
        new = retry(rec, feedback)
        cert["retry"] = {"feedback": feedback, "record": new, "model": _identity(run, run.opts.model), "effort": run.opts.plan_effort}
        if new is not None:
            current = new
            verdicts, ex = verify(run, new, sources, onto, out_dir, f"verify_{checks.slug(aid)}_retry", uses)
            cert["exchanges"].append(ex)
            if verdicts is None:
                raise SessionUnavailable(f"the aggregate gate's answer for `{aid}` stayed malformed; nothing is admitted")
    statuses = {}
    for c, s in _statuses(current).items():
        v = verdicts.get(c, {}).get("verdict")
        if v == "supported":
            statuses[c] = s
        else:
            statuses[c] = "unresolved"
            if s != "unresolved":
                cert["downgrades"].append({"class": c, "why": "gate_contradiction" if v == "contradicted" else "underdetermined",
                                           "reason": _ws(verdicts.get(c, {}).get("reason"))})
    by_class = {x["class"]: x for x in current["classifications"]}
    for c in sorted(c for c, s in statuses.items() if s == "covered"):    # a downgrade here changes no included class
        lost = [t for t in by_class[c].get("covered_by") or [None] if statuses.get(t) not in ("included", "unresolved")]
        if lost:
            statuses[c] = "unresolved"
            cert["downgrades"].append({"class": c, "why": "cover_target_not_admitted",
                                       "reason": f"its covering class(es) {lost} are admitted neither as included nor as unresolved"})
    return _finish(cert, current, statuses, digests)


def _finish(cert: dict, rec: dict, statuses: dict[str, str], digests: dict[str, str]) -> tuple[dict, dict]:
    entry = checks.admitted(rec, statuses)
    entry["certificate"] = checks.digest({**digests, "record": rec, "exchanges": cert["exchanges"]})
    cert["admitted"] = entry
    cert["gate_input_digest"] = entry["certificate"]
    return entry, cert


def admit(run: Run, recs: list[dict], table: dict, defs: list[dict], onto: Ontology, out_dir: Path,
          laws: dict[str, corpus.Law] | None = None) -> tuple[list[dict], list[str], list[str]]:
    """Gate every mapping and merge the admitted ones into the run's reading: (entries, notes,
    lines for the operator). A law-local mapping quotes its law (`laws`)."""
    defs_by_id = {str(d.get("id")): d for d in defs}
    selection = load_selection(run)
    precedence_digest = definitions_mod.precedence_hash(run)
    entries, notes, to_user = [], [], []
    certs = _effective_certificates(jsonl.read_strict(certificates_file(run)))
    for rec in recs:
        aid = rec["aggregate_id"]
        if Reading(run.reading_file).aggregate(aid) is not None:
            if not checks.law_local(aid) or checks.digest((certs.get(aid) or {}).get("proposal")) == checks.digest(rec):
                continue                                  # admitted from this very record
            notes.append(f"law-local aggregate `{aid}`: the plan wrote another mapping under its id; gated again")
        if checks.law_local(aid):
            law_id = aid.split(":", 1)[0]
            sources = ({law_id: _ws(laws[law_id].text)} if laws and law_id in laws else {}) | cited_sources(table, onto, defs_by_id)
            row = None
        else:
            sources = _sources(table, defs_by_id, rec.get("definition") or "", onto)
            row = next((r for r in selection.values() if r.get("target") == aid), None)
        digests = {"definition_digest": evidence_digest(sources, table, onto, defs_by_id), "ontology_digest": checks.ontology_digest(onto),
                   "selection_digest": checks.digest(row), "resolution_digest": checks.digest(checks.resolution_of(table, rec.get("definition") or "")),
                   "precedence_digest": precedence_digest}

        def retry(old: dict, feedback: str, aid=aid, row=row) -> dict | None:
            if row is None:
                return None                                   # a law-local mapping is re-planned with its law
            _sel, new_recs, _errs = select_and_derive(run, table, defs, onto, {(row["definition"], row["term"])}, out_dir,
                                                      feedback=feedback, label=f"plan_aggregates_retry_{checks.slug(aid)}")
            return next((r for r in new_recs if r.get("aggregate_id") == aid), None)
        entry, cert = gate(run, rec, sources, onto, out_dir, retry, digests, uses=cited_uses(table, onto, defs_by_id))
        cert["laws_at_admission"] = sorted(set(checks.pairs_of(table).get((row["definition"], row["term"]), []))) if row \
            else [aid.split(":", 1)[0]]
        _record_admission(run, cert, inputs_of(run, rec, table, defs_by_id, onto, laws))
        entries.append(entry)
        down = cert["downgrades"]
        if down or not entry["included"]:
            to_user.append(f"aggregate `{aid}` admitted with " + (f"{len(down)} class(es) downgraded to unresolved "
                           f"({', '.join(d['class'] + ' (' + d['why'] + ')' for d in down)})" if down else "no class included")
                           + f"; what holds now, with the records it reaches, is in `{VIEW_NAME}`")
        notes.append(f"aggregate `{aid}` admitted: included {len(entry['included'])}, covered {len(entry.get('covered', []))}, unresolved {len(entry['unresolved'])}"
                     + (f"; downgraded to unresolved: {', '.join(d['class'] + ' (' + d['why'] + ')' for d in down)}" if down else ""))
    if entries:
        write_current_view(run)
    return entries, notes, to_user


def prepare(run: Run, laws: list[corpus.Law], defs: list[dict], onto: Ontology, out_dir: Path) -> tuple[list[str], list[str], dict[str, str], str]:
    """Before any plan batch: select and derive, batch by batch (`batches`), every resolved pair not
    yet selected, gate each batch's aggregates and merge the admitted ones before the next batch. A
    selected aggregate with no effective certificate is an interrupted admission and is selected and
    derived again. Returns (notes, lines for the operator, laws held this iteration with why: a pair
    whose selection stayed defective, the reason the run stops, or ""): a pair that stays defective a
    second time stops the run. A failure is a pair's own, never its batch's: it is counted once every
    batch is through, for that pair alone."""
    table = definitions_mod.load_table(run)
    selected = load_selection(run)
    _drop_orphan_selections(run, selected)
    want = set(checks.missing_pairs(selected, table))
    if not want:
        return [], [], {}, ""
    out_dir.mkdir(parents=True, exist_ok=True)
    pairs = checks.pairs_of(table)
    all_batches = batches(pairs)
    todo = [b for b in all_batches if want & set(b)]
    notes = [f"selection asked in {len(todo)} batch(es) of at most {BATCH_PAIRS} (definition, term) pairs, a definition never split"]
    to_user, failed, chosen = [], {}, {}
    for i, batch in enumerate(todo, 1):
        members, pending = set(batch), want & set(batch)
        if len({d for d, _t in batch}) == 1 and len(batch) > BATCH_PAIRS:
            notes.append(f"selection batch {i}: definition `{batch[0][0]}` has {len(batch)} pairs, over the {BATCH_PAIRS}-pair target; "
                         "asked whole in one session")
        earlier = {p for b in all_batches[:all_batches.index(batch)] for p in b}
        shown = batch_context(run, out_dir, batch, earlier)
        sel, recs, errs = select_and_derive(run, table, defs, onto, members, out_dir, label=batch_label(batch), shown=shown,
                                            keep_defective=True)
        if run.opts.dry_run:
            continue
        sel = {k: r for k, r in sel.items() if k in pending}
        targets = {r["target"] for r in sel.values() if r["representation"] == "aggregate"}
        recs = [r for r in recs if r.get("aggregate_id") in targets]
        selected = load_selection(run)
        selected.update(sel)
        save_selection(run, selected)
        chosen.update(sel)
        derived = {r.get("aggregate_id") for r in recs}
        for p in sorted(pending - set(sel)):
            failed[p] = "the representation of", errs
        for p in sorted(k for k, row in sel.items() if row.get("representation") == "aggregate" and row.get("target") not in derived):
            failed[p] = "the mapping of", errs
        _entries, n2, user = admit(run, recs, table, defs, onto, out_dir)
        notes += n2
        to_user += user
    if run.opts.dry_run:
        return notes + [f"dry run: the selection prompts for {len(want)} defined term(s) are in {out_dir}"], [], {}, ""
    hold, stop = {}, []
    for p, (what, errs) in sorted(failed.items()):
        key = f"select:{p[0]}::{p[1]}"
        run.aggregate_failures[key] = run.aggregate_failures.get(key, 0) + 1
        why = f"{what} `{p[0]}` / \"{p[1]}\" stayed defective: " + "; ".join(errs)[:300]
        if run.aggregate_failures[key] >= 2:
            stop.append(why + f" (iteration after iteration, {run.aggregate_failures[key]} times)")
        for law in pairs.get(p, []):
            hold[law] = why + "; held, uncharged, and asked again next iteration"
    for p in set(load_selection(run)) - set(failed):
        run.aggregate_failures.pop(f"select:{p[0]}::{p[1]}", None)
    notes.insert(1, f"selection: {sum(1 for r in chosen.values() if r['representation'] == 'aggregate')} aggregate, "
                    f"{sum(1 for r in chosen.values() if r['representation'] == 'not_aggregate')} not an aggregate, "
                    f"{sum(1 for r in chosen.values() if r['representation'] == 'gap')} gap, of {len(want)} defined term(s)")
    return notes, to_user, hold, "; ".join(stop)


def claimed_ids(nodes) -> dict[str, set[str]]:
    """law → the aggregate ids its nodes claim (`ru.aggregate=<id>`)."""
    out: dict[str, set[str]] = {}
    for n in nodes:
        for c in n.claimed_atoms():
            if c.startswith("ru.aggregate="):
                out.setdefault(n.law, set()).add(c.split("=", 1)[1])
    return out


def correct_claims(run: Run, claims: dict[str, set[str]], defs: list[dict], onto: Ontology, ledger, out_dir: Path,
                   to_user: list[str] | None = None) -> tuple[list[str], dict[str, str]]:
    """A plan that claims a definition-scoped id the selection did not make an aggregate: the
    selection role is asked once, per law, to keep its representation or to make it an aggregate
    with quoted support (then derived and gated). Returns (notes, laws to close with why: a second
    such claim); what the admission reports for the operator joins `to_user`."""
    reading = Reading(run.reading_file)
    table = definitions_mod.load_table(run)
    selection = load_selection(run)
    want, notes, close, first_claims = set(), [], {}, set()
    for law, ids in claims.items():
        bad = [i for i in ids if not checks.law_local(i) and reading.aggregate(i) is None]
        if not bad:
            continue
        if ledger.entries[law].selection_corrections:
            close[law] = f"planning_protocol_failure: the plan again claims aggregate id(s) {bad} that the selection does not admit"
            continue
        first_claims.add(law)
        for i in bad:
            d, _, t = i.partition("::")
            pair = next((p for p in checks.pairs_of(table) if p[0] == d and checks.slug(p[1]) == t), None)
            if pair:
                want.add(pair)
            else:
                notes.append(f"`{law}` claims `{i}`, which names no resolved definition and term of this law")
    if not want:
        for law in first_claims:
            ledger.selection_correction(law)
        return notes, close
    feedback = ("Plans claim these aggregate ids, which the selection did not make aggregates. For each, either keep the row as it "
                "is (the plan then maps the words without the aggregate) or make it `aggregate` with quoted support and derive its "
                "mapping:\n" + "\n".join(f"- `{d}` / \"{t}\" (now: {selection.get((d, t), {}).get('representation', 'not selected')})" for d, t in sorted(want)))
    for p in want:
        selection.pop(p, None)
    sel, recs, _errs = select_and_derive(run, table, defs, onto, want, out_dir, feedback=feedback, label="plan_aggregates_correction")
    selection.update(sel)
    save_selection(run, selection)
    _entries, n2, user = admit(run, recs, table, defs, onto, out_dir)
    if to_user is not None:
        to_user += user
    for law in first_claims:
        ledger.selection_correction(law)
    return notes + n2, close
