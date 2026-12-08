"""Validate: A (deterministic) over a plan, and the tool-less sessions the reviews share.

Validator A runs on the blueprint before any code and decides `accept`, `return` or `fail` per
node. `_session` runs one tool-less session with a schema check (the reviewers and the
adjudicators of `review.py` use it); it goes through `session.run`, so a session the account or
the API refused is relaunched and, if it still does not run, raises `SessionUnavailable` for the
loop to defer the law without counting an attempt.
"""
from __future__ import annotations
import json
from dataclasses import dataclass, field
from pathlib import Path
from ..model import blueprint, corpus, ontology
from ..agents import render, session
from ..checks import validate_a
from ..model.blueprint import Node, ConceptRecord, no_effect_checks
from ..model.mapping import MappingIndex
from ..model.reading import Reading, declared_items
from ..store.state import Run
from ..store import jsonl
from ..store.gaps import GapLedger
from ..store import paths



@dataclass
class NodeVerdict:
    node: Node
    kind: str                     # accept | return | fail
    reasons: list[str] = field(default_factory=list)
    filed: list[dict] = field(default_factory=list)   # gaps the harness files for the record (a `scope` gap): filed like its own
    notes: list[str] = field(default_factory=list)    # findings for the operator's review that return nothing and change no verdict


# ---------------------------------------------------------------------------------------------
# Validator A, in the run's context
# ---------------------------------------------------------------------------------------------
def _law_entries(run: Run) -> dict:
    from ..store.ledger import Entry, _load
    return run.law_entries if run.law_entries is not None else _load(run.ledger_file, Entry, "law")


def _superseded(entries: dict, nid: str, rec: dict) -> bool:
    e = entries.get(Node(rec).law)
    return e is not None and e.state in ("planned", "accepted") and nid not in e.nodes


def _other_plans(run: Run, entries: dict, nodes: list[Node], given: list[Node] | None) -> list[Node]:
    """The active plan records of the other planned laws (held, or under a node repair), not yet
    published: a plan may compose them, and its record is coded once they are published."""
    from ..loop import active_plan_records
    from ..store.ledger import NodeLedger
    skip = {n.id for n in nodes} | {n.id for n in given or []} | set(run.all_nodes())
    plan_laws = {n.law for n in nodes}
    recs = active_plan_records(run, NodeLedger(run.node_ledger_file, run.opts.node_attempts))
    out = []
    for i, r in recs.items():
        n = Node(r)
        e = entries.get(n.law)
        if i not in skip and n.law not in plan_laws and e is not None and e.state == "planned" and i in e.nodes:
            out.append(n)
    return out


def validate_a_for_run(run: Run | None, plan_dir: Path | None, laws: dict[str, corpus.Law], reading: Reading, defs: list[dict],
                       onto: ontology.Ontology | None = None, blueprint_file: Path | None = None,
                       extra_concepts: list[ConceptRecord] | None = None, extra_nodes: list[Node] | None = None,
                       extra_validate_nodes: list[Node] | None = None, known_nodes: list[Node] | None = None,
                       prior_nodes: list[Node] | None = None,
                       revalidated: set[str] | frozenset = frozenset()) -> tuple[list[Node], list[ConceptRecord], list[validate_a.Outcome], list[validate_a.ConceptOutcome]]:
    """Validator A over the concepts and nodes of a blueprint, against everything the run knows:
    its accepted nodes and concepts, its mapping index and its
    mode. The loop, the `validate` command and a candidate transaction (whose view of the run holds
    its own records, reading, mapping index and law ledger) all call this, so a draft is checked by
    the check that will accept it. With no run, nothing is accepted and the mapping index is empty.
    The other planned laws' active plan records are known targets (`_other_plans`); a published node
    its law's current plan no longer lists is marked superseded, which `check_compositions` refuses.
    With no `plan_dir` and no `blueprint_file` only the records given are validated. `revalidated`
    names records of the run validated again as given (a transaction's affected records): none of
    them counts as its own accepted version."""
    bp = blueprint_file or (plan_dir / "blueprint.jsonl" if plan_dir is not None else None)
    nodes = (blueprint.load(bp) if bp else []) + list(extra_validate_nodes or [])   # repaired node records are validated with the plan's
    repaired_ids = {c.id for c in extra_concepts or []}                    # repaired records join the plan's, and a plan
    concepts = [c for c in (blueprint.load_concepts(bp) if bp else []) if c.id not in repaired_ids] + list(extra_concepts or [])  # copy of one is dropped
    users = nodes + list(extra_nodes or [])                               # held nodes may be a concept's users
    if run is not None:
        onto = onto or ontology.load(run.opts.ontology)
        index = MappingIndex(run.mapping_file)
        entries = _law_entries(run)
        # a published node its law's current plan no longer lists is superseded: never a target to compose
        accepted = {k: Node({**v, "superseded": True} if _superseded(entries, k, v) else v) for k, v in run.all_nodes().items()
                    if k not in revalidated}
        known_nodes = list(known_nodes or []) + _other_plans(run, entries, nodes, known_nodes)
        accepted_concepts = {k: v for k, v in run.all_concepts().items() if k not in revalidated}
        mode = run.opts.mode
    else:
        assert onto is not None, "an ontology is required without a run"
        index, accepted, accepted_concepts, mode = MappingIndex(plan_dir / "mapping.json"), {}, {}, "train"
    concept_outcomes = validate_a.validate_concepts(concepts, defs, onto, accepted_concepts, users, mode)
    valid_concepts = [o.concept for o in concept_outcomes if o.kind == validate_a.ACCEPT]
    gap_ledger = GapLedger.for_run(paths.GAPS_DIR, run)
    rejected = gap_ledger.rejected()
    from ..model import definitions as definitions_mod
    sources = (definitions_mod.source_texts(run) if run is not None
               else {**{str(d.get("id")): str(d.get("text", "")) for d in defs}, **{i: l.text for i, l in laws.items()}})
    outcomes = validate_a.validate(nodes, laws, onto, reading, index, accepted, accepted_concepts, valid_concepts,
                                   known_nodes=known_nodes, rejected_gaps=rejected, prior_nodes=prior_nodes, sources=sources,
                                   ledger_gaps=gap_ledger.rows,
                                   resolved_terms=definitions_mod.load_table(run).get("laws", {}) if run is not None else None)
    return nodes, concepts, outcomes, concept_outcomes


def repaired_concepts(run: Run, prog: dict, concept_ledger) -> list[ConceptRecord]:
    """The concept records an iteration validates beside its plan (`extra_concepts`), the same for
    every validator of the iteration (the loop's, a plan session's, a node repair's): first the
    records the concept repairs keep (a revised record that passed its validation and is not
    accepted; a withdrawal's replacement records), then each concept held from the iteration before
    that is not accepted, not among them, and on the concept ledger in a state other than failed.
    Once the repairs are applied the kept records are those `repair_results` saved; before (while
    the node repairs run) they are read from each repair's directory, and their application's
    effect on the ledger (a withdrawal fails the concept, a kept defect returns it, a concept
    calling a failed one fails) is taken on a copy of `concept_ledger`, which is left unchanged."""
    from ..loop import propagate_concept_failures
    from .plan import read_repair
    import copy
    if prog.get("repairs_applied"):
        out = [ConceptRecord(d) for d in prog["repair_results"]["concepts"]]
    else:
        concept_ledger = copy.deepcopy(concept_ledger)
        out = []
        for cid, rdir in prog.get("repairs", {}).items():
            rep = read_repair(Path(rdir), concept=True)
            wd = rep.withdrawal if rep.kind == "withdrawn" else None
            if wd and wd.get("missing"):
                concept_ledger.fail(cid, ["withdrawn by its repair session"])
                out += rep.records
            elif rep.kind != "revised" or not rep.accepted:
                concept_ledger.returned(cid, ["the repaired record kept a defect"])
            elif cid not in run.all_concepts():
                out.append(rep.records[0])
        propagate_concept_failures(concept_ledger)
    for d in prog.get("carried_concepts", []):
        cid = d.get("concept_id")
        e = concept_ledger.entries.get(cid)
        if cid not in run.all_concepts() and cid not in {c.id for c in out} and e is not None and e.state != "failed":
            out.append(ConceptRecord(d))
    return out


def session_repaired_concepts(run: Run, where: Path) -> list[ConceptRecord]:
    """`repaired_concepts` for a session's directory, read from the run's committed snapshot (the
    progress and concept ledger the loop saved before it launched the session): the records of the
    snapshot's iteration for a directory under that iteration's `plan` or `repair` directory, and
    none for any other (an earlier iteration's plan, a candidate's area)."""
    from ..store.ledger import ConceptLedger
    from ..store.state import prog_paths
    snap = run.load_state() or {}
    if not snap.get("prog"):
        return []
    top = paths.iter_dir(run.opts.run_id, int(snap.get("iteration", 0))).resolve()
    try:
        rel = Path(where).resolve().relative_to(top)
    except ValueError:
        return []
    if not rel.parts or rel.parts[0] not in ("plan", "repair"):
        return []
    return repaired_concepts(run, prog_paths(snap["prog"], paths.local),
                             ConceptLedger(run.concept_ledger_file, run.opts.concept_attempts))


def run_validate(run: Run, plan_dir: Path, laws: dict[str, corpus.Law], reading: Reading,
                 defs: list[dict] | None = None, extra_concepts: list[ConceptRecord] | None = None,
                 extra_nodes: list[Node] | None = None, extra_validate_nodes: list[Node] | None = None) -> tuple[list[NodeVerdict], list[validate_a.ConceptOutcome]]:
    """Validator A over the plan's concepts and nodes (and the repaired concept records, whose
    users may be nodes held from an earlier iteration). A node's gate comes after its code, since
    the formulas are what is gated."""
    out_dir = run.iter / "validate"
    out_dir.mkdir(parents=True, exist_ok=True)
    _nodes, _concepts, outcomes, concept_outcomes = validate_a_for_run(run, plan_dir, laws, reading, defs or [],
                                                                       extra_concepts=extra_concepts, extra_nodes=extra_nodes,
                                                                       extra_validate_nodes=extra_validate_nodes)
    from ..loop import pin_digest
    verdicts = [NodeVerdict(o.node, o.kind, o.reasons, o.filed, o.notes) for o in outcomes]
    # each row names the version of the record it judged (`record`), by which a later iteration tells a note it already gave
    (out_dir / "verdicts.jsonl").write_text("".join(json.dumps({"node_id": o.node.id, "kind": o.kind, "reasons": o.reasons, "gaps": o.gaps, "proposals": o.proposals, "filed": o.filed, "notes": o.notes, "record": pin_digest(o.node.raw)}, ensure_ascii=False) + "\n" for o in outcomes), encoding="utf-8")
    (out_dir / "concept_verdicts.jsonl").write_text("".join(json.dumps({"concept_id": o.concept.id, "kind": o.kind, "reasons": o.reasons}, ensure_ascii=False) + "\n" for o in concept_outcomes), encoding="utf-8")
    return verdicts, concept_outcomes


# ---------------------------------------------------------------------------------------------
# Sessions
# ---------------------------------------------------------------------------------------------
def answer_digest(run: Run, prompt: str, model: str | None = None, effort: str | None = None) -> str:
    """The identity of a tool-less session's answer: the digest of its full prompt, its model and its
    effort, as the session is launched with them, the model as the model it is
    (`session.model_identity` on the run's price table), not the route it is reached by."""
    import hashlib
    ident = session.model_identity(model or run.opts.model, getattr(run.opts, "model_prices", None))
    return hashlib.sha256(json.dumps({"prompt": prompt, "model": ident, "effort": effort or run.opts.judge_effort},
                                     sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()


def _session(run: Run, out_dir: Path, label: str, prompt: str, check=None, model: str | None = None,
             effort: str | None = None, usage_label: str | None = None, role: str = "judge",
             shared: bool = False, keep_defective: bool = False) -> tuple[dict | None, list[str]]:
    """One tool-less session: its JSON and the schema defects that remain. `check(parsed)` names the
    defects of an answer; an answer with defects is asked for once more with the defects appended,
    and the second answer stands whole, with whatever defects it keeps (the caller decides what
    they mean). A session
    that ran and wrote no JSON is asked once more; a second silence returns no answer with that
    defect, which the caller counts against the node. An answer without defects is kept with the
    digest of the prompt, model and effort (`<label>_answer.json`), and the same session asked again
    in the same directory on the same inputs takes it back without a call: a review resumed after a
    pause pays for no judgment it already has. With `shared`, an answer kept in the same directory
    under another label on the same digest is taken back too (and kept under this label), so one
    complete input is answered once however many items ask it. With `keep_defective`, the answer
    that stands after the re-ask is kept too, with its defects (a silence as no answer), and taken
    back with them on the same inputs, so a resumed caller neither pays for nor counts that answer
    again. `usage_label` names the session's rows in
    `usage.jsonl` (its subject included), `label` its files; `role` sets a Claude session's cap
    (`session.ROLES`: a judge's unless the caller plans) and its deadline: a working session has the
    run's `session_timeout`, a judge 900 s. In a dry run `(None, [])`."""
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / f"{label}_prompt.md").write_text(prompt, encoding="utf-8")
    if run.opts.dry_run:
        return None, []
    digest = answer_digest(run, prompt, model, effort)
    kept_file = out_dir / f"{label}_answer.json"
    others = sorted(f for f in out_dir.glob("*_answer.json") if f != kept_file) if shared else []
    for f in [kept_file] + others:
        try:
            kept = json.loads(f.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if f == kept_file and keep_defective and kept.get("digest") == digest and "defects" in kept:
            return kept["answer"], list(kept["defects"])
        if kept.get("digest") == digest and isinstance(kept.get("answer"), dict) and not kept.get("defects") \
                and not (check and list(check(kept["answer"]))):
            if f != kept_file:
                jsonl.write_atomic(kept_file, json.dumps({"digest": digest, "answer": kept["answer"], "taken_from": f.name},
                                                         ensure_ascii=False, indent=1))
            return kept["answer"], []
    ask = prompt
    parsed, errs = None, []
    timeout = run.opts.session_timeout if role == "work" else 900
    for attempt in ("", "_again"):
        record = session.run(ask, cwd=out_dir, out_dir=out_dir, opts=run.opts, max_turns=6,
                             effort=effort or run.opts.judge_effort, role=role, label=label + attempt, timeout=timeout,
                             allow=[], tools=[], model=model or run.opts.model,
                             usage_label=(usage_label + attempt) if usage_label else None)
        text = ((record.get("result") or {}).get("result", "") or "")
        (out_dir / f"{label}{attempt}_result.txt").write_text(text, encoding="utf-8")
        parsed = render.extract_json(text)
        if parsed is None:
            errs = ["no JSON object in the answer"]
        else:
            errs = list(check(parsed)) if check else []
            if not errs:
                jsonl.write_atomic(kept_file, json.dumps({"digest": digest, "answer": parsed}, ensure_ascii=False, indent=1))
                return parsed, []
        ask = prompt + "\n\n## Defects of your previous answer\n\nAnswer again, in the same schema, without these defects:\n" + "".join(f"- {e}\n" for e in errs)
    if parsed is None:
        errs = [f"{label}: no JSON object in the answer, twice"]
    if keep_defective:
        jsonl.write_atomic(kept_file, json.dumps({"digest": digest, "answer": parsed, "defects": errs}, ensure_ascii=False, indent=1))
    return parsed, errs


# ---------------------------------------------------------------------------------------------
# What a reviewer is told the names mean
# ---------------------------------------------------------------------------------------------
def glosses_of(names, onto: ontology.Ontology, run: Run | None = None) -> dict[str, str]:
    """The contract of each id or Lean name: an accessor resolves to its atom as the gate's
    canonical form does (`st_region_geometry_distance` → `st.region_geometry`), a primitive to its
    `prim.*` row, a concept id to the run's catalogue, a declared-fact id (`asm.*`, `int.*`) to its
    meaning in the run's reading. The one path every contract a reviewer or a judge is shown goes
    through. A declared-fact id the reading does not mean is never left out: it breaks the invariant
    that every record is validated against the catalogue, and stops the run."""
    from ..lean import surface
    from ..model.reading import DECLARED_ID
    from ..store.jsonl import DataIntegrityError
    atom_ids = set(onto.atom_ids)
    concepts = run.all_concepts() if run is not None else {}
    declarations = Reading(run.reading_file).declarations() if run is not None else {}
    out: dict[str, str] = {}
    for name in names:
        name = str(name).split("=")[0]
        if DECLARED_ID.match(name):
            if not str((declarations.get(name) or {}).get("meaning") or "").strip():
                raise DataIntegrityError(run.reading_file if run is not None else Path("reading"), None,
                                         f"the declared id `{name}` has no meaning in the run's reading")
            out[name] = " ".join(declarations[name]["meaning"].split())
            continue
        if name in concepts:
            out[name] = " ".join(str(concepts[name].get("contract", "")).split())
            continue
        if name.startswith("drv_"):
            cid = next((c for c in concepts if c.replace(".", "_") == name), None)
            if cid:
                out[cid] = " ".join(str(concepts[cid].get("contract", "")).split())
            continue
        aid = name if "." in name else (name.replace("_", ".", 1) if name.startswith("prim_") else surface.atom_id_of(name, atom_ids))
        if aid and onto.contract(aid):
            out[aid] = onto.contract(aid)
    return out


def glosses_for(node: Node, onto: ontology.Ontology, run: Run, providers: dict[str, dict] | None = None) -> dict[str, str]:
    """Contracts of every id the node claims, what its claimed concepts and primitives read, and
    the nodes its compositions and `no_effect` entries name, each glossed from that rule's record in
    `providers` (the view the node is coded in; by default the run's published nodes)."""
    ids = set(claimed_closure(node, onto))
    for cid, rec in run.all_concepts().items():
        if cid in node.claimed_atoms():
            ids.add(cid)
            ids |= set(rec.get("reads", []))
    ids |= {d.get("id") for d in declared_items(node) if d.get("id")}
    out = glosses_of(sorted(ids), onto, run)
    providers = run.all_nodes() if providers is None else providers
    by_rule: dict[str, list[dict]] = {}
    for c in node.compositions_read():
        by_rule.setdefault(str(c.get("rule", "")), []).append(c)
    unread: dict[str, list[dict]] = {}
    for u in no_effect_checks(node):
        unread.setdefault(u["rule"], []).append(u)
    for rid in dict.fromkeys(list(by_rule) + list(unread)):
        out[rid] = composition_gloss(by_rule.get(rid, []), providers.get(rid), unread.get(rid, []))
    return out


#: The gloss of a composition whose composed rule has no record in the view.
COMPOSITION_UNKNOWN = "another rule of the library; its verdict, or whether it applies, is read here"


#: The gloss of a rule named only by `no_effect` entries whose record is not in the view.
NO_EFFECT_UNKNOWN = ("another rule of the library, marked `no_effect`: no formula of this rule reads it (no `.rule`, `.ruleApplies` or "
                     "`.ruleCase`); its witnesses evaluate it beside this rule")


def composition_gloss(comps: list[dict], provider: dict | None, unread: list[dict] = ()) -> str:
    """What a coder is told of a composed rule, from its record: how each composition reads it (a
    case's name, kind and situation; its applicability; its verdict), its binders with their classes
    and the variables each map binds them to, its applicability, and its obligation where its verdict
    is read. Each `no_effect` entry naming it (`unread`, `no_effect_checks` rows) is said to make no
    call, with the reason, how the binders its map leaves out are read (`no_effect_unmapped_words`)
    and the witnesses it is held to, which need its obligation too where the reason is cumulative. Given only to build witnesses, never to be written into the composing rule.
    A rule with no record in the view, or a case its record does not declare, keeps the generic
    gloss."""
    if not isinstance(provider, dict):
        return COMPOSITION_UNKNOWN if comps else NO_EFFECT_UNKNOWN
    def ws(x) -> str:
        return " ".join(str(x or "").split()).rstrip(". ").replace("|", "\\|")
    cases = {str(k.get("name")): k for k in provider.get("cases") or [] if isinstance(k, dict)}
    spans = {s.get("id"): s.get("text", "") for s in provider.get("segmentation") or [] if isinstance(s, dict)}
    reads, situations, verdict = [], [], False
    for c in comps:
        bound = ", ".join(f"its `{k}` to this rule's `{v}`" for k, v in (c.get("map") or {}).items()) or "none of its binders"
        if c.get("case") or c.get("reads") == "case":
            k = cases.get(str(c.get("case")))
            if k is None:
                return COMPOSITION_UNKNOWN
            reads.append(f"its case `{k.get('name')}` ({k.get('kind')}; it holds where the rule's binders' classes, its applicability "
                         f"and the case's situation hold), binding {bound}")
            words = spans.get(k.get("span"))
            situations.append(f"Situation of `{k.get('name')}`" + (f" (span `{k.get('span')}` “{ws(words)}”)" if words else "")
                              + f": {ws(k.get('situation'))}")
        elif c.get("as") == "compliance":
            verdict = True
            reads.append(f"its verdict (complied with where it is not engaged or its obligation holds), binding {bound}")
        else:
            reads.append(f"whether it applies (its binders' classes and applicability hold), binding {bound}")
    marks = []
    for u in unread:
        bound = ", ".join(f"its `{k}` to this rule's `{v}`" for k, v in u["map"].items()) or "none of its binders"
        free = blueprint.no_effect_unmapped_words(blueprint.no_effect_unmapped(u["map"], provider))
        verdict = verdict or u["reason"] == "cumulative"
        marks.append(f"`no_effect` entry {u['n']} ({u['reason']}), binding {bound}" + (f", its {free}" if free else "")
                     + f": no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses {' and '.join(u['witnesses'])} "
                     "evaluate it beside this rule")
    binders = "; ".join(f"`{b.get('name')}` ({', '.join(b.get('class_elements') or []) or 'no class stated'})"
                        for b in provider.get("binders") or [] if isinstance(b, dict))
    head = (f"another rule of the library, read here through {' and '.join(dict.fromkeys(reads))}" if reads else
            "another rule of the library, read nowhere here") + "".join(f"; {m}" for m in marks)
    out = [head + ". From its record, to build witnesses only (never inline it" + (": this rule reads it through the composition"
           if reads else "") + "). Binders: " + (binders or "(none)"),
           f"Applicability: {ws(provider.get('applicability'))}"]
    if verdict:
        out.append(f"Obligation: {ws(provider.get('obligation'))}")
    return ". ".join(out + list(dict.fromkeys(situations))) + "."


def contracts_table(glosses: dict[str, str]) -> str:
    lines = ["| id | contract |", "|---|---|"]
    lines += [f"| `{k}` | {v} |" for k, v in sorted(glosses.items()) if v]
    return "\n".join(lines) + "\n"


def claimed_closure(n: Node, onto: ontology.Ontology) -> set[str]:
    """Ids the node claims, and the atoms its claimed primitives read."""
    from ..lean import surface
    out = set(n.claimed_atoms())
    reads = surface.primitive_reads()
    for c in list(out):
        for lean_name in reads.get(c.replace(".", "_"), []):
            aid = surface.atom_id_of(lean_name, onto.atom_ids)
            if aid:
                out.add(aid)
    return out
