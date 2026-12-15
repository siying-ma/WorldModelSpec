"""The input of the single-scorer rule reviewer S for one law: the law, the posted definitions that apply
to it, the modelling conventions, the table of atoms and the law's rules as Lean evaluates them, with the
readings those rules disclose; and the context S's answer is checked against. No model runs here.

What is rendered (the whitelist). The rules are the law's plan closure (its plan's nodes and every node
they reach along execution compositions, `loop.plan_closure`) and, where a rule reads a rule-set
operator (`requiredBy`, `lawful`), every rule Core selects as a member of that set, with the rules those
members reach (`RuleSet.dependencies` over the run's registered rules, concepts expanded, the library the
monitor evaluates against). Each rule is the gate's export of its value, `Rule.toJson
(Concept.expandRule allConcepts r)`, printed by a Lean program run on the view's library (`export`); no
Lean source, doc comment or definition name reaches S. A rule is shown under its id, roots first (the
plan's nodes that are not permissions), each under a line naming it a root, a composed node (and which
rule composes it), or a member of a rule set (and which rule reads that set). A node the law's verdict
does not read (`rated_nodes`: a permission of the plan that no rule reached from a root composes, and what
only it composes) is shown by its heading and the line "not composed: not rated" only: none of its parts
is shown or indexed. Of a rated rule's value S sees the fields `S_FIELDS` only: the binder classes, the
applicability and the obligation as formula trees, every case (`case[i]`, named by its position; every
`rule_case` reference to a shown rule's case rewritten to that position), and the header fields. Every
formula node carries a path (`node id` + path is a location); the index of the context lists every
rendered location, and a location is valid only through it. A line whose node is the expanded body of a
concept call ends with that concept's id (`concept_marks`, from the rule as exported before expansion and
each concept's body); the paths do not change. The rules block opens with a fixed note on how Core
judges each time operator on a finite trace (`TIME_NOTE`).

Narrowings are the node record's followed by those the rule value adds, one per gate narrowing key
(`gate.narrowing_key`); each is shown by its kind, its category or abstraction id and the words of its
span, taken from the node's own segmentation and shown only when they occur in the text of one of the
node's own laws, and marked by its approval: the entry it invokes with its operator status (an
abstraction's catalogue row), or declared by the rule. Each judgement standard the node's record
operationalizes (`operationalizations`) is shown by the words of its span (the same rule as a
narrowing's), the ids that carry it and the names of the parameters it reads, as declared by the rule. No
narrowing why, no residue, no segmentation role, no operationalization convention or standard text. A
rule that reads a rule set lists each set with Core's selection rule and its members. The grounding lists
the atom-table rows of every atom, measure, primitive and quantified kind the rated rules use, and the
posted definitions whose terms occur in the law or whose ids an aggregate names. The readings, after a
fixed note on what a status and an approval are (`READINGS_NOTE`): each parameter the rated rules name
(name, value, unit, status; no convention, no source), each declaration they read (id, meaning, status),
each aggregate (id, included, unresolved) and each approved abstraction they declare with its catalogue
row; a status is proposed or approved by the operator. Then the operator's entries (`operator_entries`):
each entry of the operator's record of rulings and open readings (the file `operator_readings.PATH`; an
absent file has none) that the record's module (`operator_readings.entries_for`) finds to bear on the law
or a law a rated rule serves, on the sources shown (each law and definition shown, checked against its
posted text: a part of the provision shown by some of its words is checked against its whole posted text,
which is what the entry's digest was taken of), under its id and status (approved by the operator, or pending: a
question the operator has not decided), with the words it is about (its law, source, quote and
occurrence) and its text; none of its basis, dates or location hints. After the law come the other laws a
rated rule of the closure is written for (its laws and its record's law references, those in the run's
corpus), each under its source id, then the law's place in its provision (`provision_lines`): along the
chain of the law's ancestors, by citation, each level's lead-in once and each neighbouring part by the own
words of its item only (a neighbour's own parts listed by citation, never expanded; no supplementary part of
its text and no display mark), the law marked, so that the words
it shares with its neighbours, the connectives the corpus carries and what its words refer to can be read.

The law block opens, after its heading, with a fixed note (`LAW_NOTE`) on the display marks `[item: <citation>]`
and `[supplementary: <citation>]` of a text that joins several posted parts: they are no words of the law, never
quoted, and no quotation crosses from one part to another. Every text is shown with its marks.

The conventions are ontology sections 8 and 9 in full, every entry under a heading naming its id
(`§<section>.<k>`, the k-th bold-titled paragraph, `§<section>.0` the paragraphs before the first), and
each catalogue row by the id in its first cell. The entries S may cite as permitting a minor deviation
(`approved`) are those whose titles the operator approved for that ontology file, keyed by its
sha256 (`APPROVED_TITLES_BY_ONTOLOGY`), and every catalogue row; an ontology without a list refuses.
The atoms are ontology sections 1-7, 10 and 11 with the names Core's decoder accepts.

The context (`Rendered.context`): `sources` (every id S may cite: the law, each other law shown, each
definition shown, each atom row, each convention entry and catalogue row, each declaration shown with its
shown meaning as its text; a later id replaces an earlier one), `kinds` (each source's kind: law,
definition, atom, convention or declaration), `index` ([{rule, path}] of every
rendered location), `aliases` ([{rule, alias, path}]: each quantifier or time-wrapper node at path P is
also named `P.<construct>`, as `P.exists_region(lane l)` or `P.holds_for`, unless that name is a
canonical path of the rule or names two nodes), `params` ([{name, shown}] of every parameter line with a
value, `shown` its value and unit as the line shows them), `approved` ({id: text}), `operator_entries`
({id: {status, text, law, quote}} of every operator entry shown), `law_id`, `version` (`<law>@<run id>`),
`closure` (roots, the rendered nodes, the plan closure's permissions, the rule sets read with their
members) and `concepts` ({concept id: digest of its body before expansion} of every concept whose
expanded body a shown rule marks).

Changed parts (`changed_parts`). What a change of the library changed of the rules a law's review is
shown is read from two rules blocks of the law (`rule_parts`), the one rendered before the change and
the one rendered on the candidate, with their contexts: the indexed paths of the second whose rendered
subtree differs or that are new, every path of a rule whose head changed or that reads a concept whose
body changed, the paths that name a parameter or a declaration whose shown value or meaning changed,
and the paths that refer to a changed rule, directly or through a rule set.

Refusals (`RenderRefused(code)`), each made before any call: `permission_exempt` for a law whose plan
is all permissions (`loop.permission_only`: never rendered; whether it holds the exemption is the
review's `behaviour_review.exempt_row`, no S call); `render_defect` for anything the render cannot
show as the whitelist says (a narrowing or a standard whose words are not its node's law's, a case
reference out of the shown rules, an abstraction without a catalogue row, a construct written as raw
JSON, a node without a record or an export, a rule set whose members Core did not report, an exported
rule no shown rule composes or selects); `input_too_large` for a prompt over the reviewer's input bound (`s_review.INPUT_BYTES`);
`no_approved_list` for an ontology without approved titles; `export_failed` when the Lean program did not
run; `operator_readings_refused` when the operator's record refuses (its schema, a duplicate id, an
approved entry without its basis, a pending entry with an answer, conflicting approved rulings, or an
entry bearing on a shown law whose source text changed or whose quote is not found there). The
template's placeholders are filled in one pass, each exactly once, so a block's text is never
substituted again.

Anchored re-review. The template may hold a section that only a re-review anchored on an earlier
answer is shown: from the line `ANCHOR_BEGIN` to the line `ANCHOR_END`, each once and on a line of its
own, with the placeholder `{earlier}` inside it and nowhere else (`anchored_section`). A render given
earlier items (`render(..., earlier=)`, `s_checks.earlier_items` of that answer with its `answer_sha`)
locates them on the sources it shows (`s_checks.locate_earlier`); when any is shown, the prompt keeps
the section without its two marker lines and fills `{earlier}` with the items shown, as JSON without
their spans (`earlier_block`, `s_checks.shown_items`), and the context carries them with their spans,
the dropped ones and the `answer_sha` as `earlier`. Every other render removes the section with its
marker lines, so its prompt is the template's text without the section. `plain_sha` is the digest of
the prompt the same render gives without earlier items: what decides whether an input changed. The
anchored review is offered only while both the template holds the section and the output schema
admits withdrawals and added-condition ids (`anchoring_available`).
"""
from __future__ import annotations

import hashlib
import json
import re
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

from ..model import corpus
from ..store import paths

#: The template of S's prompt and the output schema S is shown and validated against.
TEMPLATE = paths.PROMPTS / "s_review.md"
SCHEMA = paths.REPO / "harness" / "phases" / "review_schemas" / "s_review.schema.json"
#: The Core whose decoder names the atoms block lists.
CORE = paths.CORE
#: The placeholders of every render of S's template, each filled once.
BASE_PLACEHOLDERS = ("law", "definitions", "conventions", "atoms", "rules", "readings", "output_schema")
#: The placeholder of the anchored section, and the marker lines that delimit that section.
EARLIER = "earlier"
ANCHOR_BEGIN = "<!-- anchored re-review: begin -->"
ANCHOR_END = "<!-- anchored re-review: end -->"
CODES = ("permission_exempt", "render_defect", "input_too_large", "no_approved_list", "export_failed",
         "operator_readings_refused")


class RenderRefused(ValueError):
    """No input is rendered: `code` (one of CODES) says why, `detail` how; `defects` lists what a
    `render_defect` could not show."""

    def __init__(self, code: str, detail: str = "", defects: list | None = None, nbytes: int | None = None):
        if code not in CODES:
            raise ValueError(f"no refusal code {code!r}")
        super().__init__(f"{code}: {detail}" if detail else code)
        self.code, self.detail, self.defects, self.bytes = code, detail, list(defects or []), nbytes


@dataclass(frozen=True)
class Rendered:
    """S's input for one law: the prompt, the context its answer is checked against, the prompt's
    sha256 and size in bytes, the defects found (always empty: a defect refuses the render), and the
    rules block of the prompt (`rules`: what a repair of its findings is shown to resolve the indexed
    locations), and the digest of the prompt the same render gives without earlier items (`plain_sha`;
    the prompt's own digest when it was given none)."""
    prompt: str
    context: dict
    request_sha: str
    bytes: int
    defects: list = field(default_factory=list)
    rules: str = ""
    plain_sha: str = ""


def sha(b) -> str:
    return hashlib.sha256(b.encode() if isinstance(b, str) else b).hexdigest()


def flat(text) -> str:
    """The text with every run of whitespace written as one space."""
    return " ".join(str(text).split())


# ---------------------------------------------------------------------------------------------
# Formulas: a readable tree with a stable path on every node
# ---------------------------------------------------------------------------------------------
# A path is the root name (`bind[i]`, `app`, `obl`, `case[i].when`, `case[i].shown`) followed by one step
# per edge, each naming the parent's construct and the child it selects: `and[i]`, `or[i]` (the i-th
# operand of a flattened chain of one connective), `implies[0|1]`, `not`, `always`, `eventually`,
# `until[0|1]`, `since[0|1]`, `exists_region(<kind> <var>).body` and the other quantifiers,
# `holds_for.body`, `within.body`, `once_within.body`, `at_last.when|body`, `until_within.hold|reach`,
# `duration_within.body`, `rises`, `defined_when.when|body`. Atoms, comparisons, declared facts, primitives,
# concepts, rule and rule-set references are leaves; a term is written inline.

#: A `derived` leaf whose name has this prefix is a primitive (concepts are expanded before rendering).
PRIMITIVE_PREFIX = "prim_"
QUANT_KIND = ("exists_region", "forall_region", "exists_device", "forall_device")
QUANT_USER = ("exists_user", "forall_user")
CMP = {"lt": "<", "le": "<=", "gt": ">", "ge": ">=", "eq": "="}
#: The label of `definedWhen pre body` (Core's `definedWhenR`): both parts are children, so each is shown and indexed.
DEFINED_WHEN = "DEFINED_WHEN: the body where the condition (when) holds; unknown where the condition fails or is unknown"


def _num(q):
    if isinstance(q, dict) and set(q) == {"num", "den"}:
        return str(q["num"]) if q["den"] == 1 else f"{q['num']}/{q['den']}"
    return json.dumps(q, sort_keys=True, ensure_ascii=False)


def arg(a):
    if isinstance(a, dict) and set(a) == {"var"}:
        return a["var"]
    if isinstance(a, dict) and set(a) == {"lit"}:
        return json.dumps(a["lit"], ensure_ascii=False)
    if isinstance(a, dict) and set(a) == {"nat"}:
        return str(a["nat"])
    return json.dumps(a, sort_keys=True, ensure_ascii=False)


def term(t):
    """A term as one line of text."""
    if not isinstance(t, dict):
        return json.dumps(t, ensure_ascii=False)
    if "measure" in t:
        return f"{t['measure']}({', '.join(arg(a) for a in t.get('args', []))})"
    if "lit" in t and "unit" in t:
        return f"{_num(t['lit'])} {t['unit']}"
    if set(t) == {"param"}:
        return f"param<{t['param']}>"
    if "quantity" in t:
        ps = t.get("params") or []
        return f"{t['quantity']}({', '.join(arg(a) for a in t.get('args', []))}" + (f"; {', '.join(term(p) for p in ps)}" if ps else "") + ")"
    for op, sym in (("add", "+"), ("sub", "-"), ("mul", "*"), ("div", "/")):
        if op in t and isinstance(t[op], list) and len(t[op]) == 2:
            return f"({term(t[op][0])} {sym} {term(t[op][1])})"
    if "neg" in t:
        return f"-({term(t['neg'])})"
    if "abs" in t:
        return f"|{term(t['abs'])}|"
    if "cond" in t:
        return f"(if {inline(t['cond'])} then {term(t['then'])} else {term(t['else'])})"
    if "since_rise" in t:
        return f"time_since_rise({inline(t['since_rise'])})"
    if "distance_while" in t:
        return f"distance_while({t['distance_while']}; {inline(t['holds'])})"
    if "heading_since" in t:
        return f"heading_since({t['heading_since']}; max_step {term(t['max_step'])}; onset {inline(t['onset'])})"
    if "aggregate" in t:
        return f"{t['aggregate']} over {t['var']} where {inline(t['where'])} of {term(t['of'])}"
    return json.dumps(t, sort_keys=True, ensure_ascii=False)


def _flat(op, node):
    out = []
    for c in node[op]:
        if isinstance(c, dict) and set(c) == {op}:
            out.extend(_flat(op, c))
        else:
            out.append(c)
    return out


def set_id(f) -> str | None:
    """The id Core gives a rule-set leaf (`RuleSet.idOf`), from its JSON; None for any other formula."""
    if not isinstance(f, dict):
        return None
    if "required_by" in f:
        return "#requiredBy:" + str(f["required_by"])
    if "lawful" not in f:
        return None
    s = f["lawful"]
    if s == "every":
        return "#lawful:every"
    if isinstance(s, dict) and set(s) == {"subject_class"}:
        return "#lawful:class:" + str(s["subject_class"])
    if isinstance(s, dict) and set(s) == {"as_class"}:
        return "#lawful:as:" + str(s["as_class"])
    if isinstance(s, dict) and set(s) == {"purpose"}:
        return "#lawful:purpose:" + str(s["purpose"])
    if isinstance(s, dict) and set(s) == {"as_class", "purpose"}:
        return f"#lawful:aspurpose:{s['purpose']}:{s['as_class']}"
    return None


def _binds(f):
    return ", ".join(f"{i} is {o}" for i, o in (f.get("map") or {}).items())


def leaf(f):
    """The text of a leaf formula, or None when the node has children."""
    if isinstance(f, str):
        return {"tt": "TRUE", "ff": "FALSE"}.get(f, json.dumps(f))
    if not isinstance(f, dict):
        return json.dumps(f, ensure_ascii=False)
    if "atom" in f:
        ps = f.get("params") or []
        return f"{f['atom']}({', '.join(arg(a) for a in f.get('args', []))}" + (f"; params {', '.join(term(p) for p in ps)}" if ps else "") + ")"
    if "cmp" in f:
        return f"{term(f['lhs'])} {CMP.get(f['cmp'], f['cmp'])} {term(f['rhs'])}"
    if "asm" in f:
        return f"declared assumption {f['asm']}"
    if "int" in f:
        return f"declared intention {f['int']}({', '.join(arg(a) for a in f.get('args', []))})"
    if "same" in f:
        return f"same({', '.join(arg(a) for a in f['same'])})"
    if "fact" in f:
        return f"declared fact {f['fact']}({', '.join(arg(a) for a in f.get('args', []))})"
    if "derived" in f and str(f["derived"]).startswith(PRIMITIVE_PREFIX):
        ps = f.get("params") or []
        return f"primitive {f['derived']}({', '.join(arg(a) for a in f.get('args', []))}" + \
            (f"; params {', '.join(term(p) for p in ps)}" if ps else "") + ")"
    if "derived" in f:
        return f"concept {f['derived']}({', '.join(arg(a) for a in f.get('args', []))})"
    if "rule_case" in f and "case" in f:
        binds = _binds(f)
        return f"case {f['case']} of rule {f['rule_case']} holds" + (f" (its binder {binds})" if binds else "")
    if "rule_applies" in f and "map" in f:
        binds = _binds(f)
        return f"rule {f['rule_applies']} is engaged (its binders' classes and its applicability hold)" + \
            (f" (its binder {binds})" if binds else "")
    if "rule" in f and "map" in f:
        binds = _binds(f)
        return f"rule {f['rule']} is complied with" + (f" (its binder {binds})" if binds else "") + \
            "; a rule not engaged counts as complied with"
    if "required_by" in f and set_id(f):
        return f"rule set {set_id(f)}: a case requiring {f['required_by']} of some member holds, with {f.get('who')} its subject"
    if "lawful" in f and set_id(f):
        return f"rule set {set_id(f)}: {f.get('who')} complies with every member engaged for it"
    if "count" in f:
        return f"count of {inline(f['count'])} since {inline(f['since'])} {CMP.get(f['op'], f['op'])} {f['n']}"
    return None


def children(f):
    """[(step, child formula)] of a non-leaf formula, and its label; ([], None) for an unknown construct."""
    for op in ("and", "or"):
        if set(f) == {op}:
            return [(f"{op}[{i}]", c) for i, c in enumerate(_flat(op, f))], ("ALL OF" if op == "and" else "ANY OF")
    if set(f) == {"implies"}:
        return [("implies[0]", f["implies"][0]), ("implies[1]", f["implies"][1])], "IF [0] THEN [1]"
    if set(f) == {"not"}:
        return [("not", f["not"])], "NOT"
    for q in QUANT_KIND:
        if q in f:
            k = f[q].get("lit") if isinstance(f[q], dict) else f[q]
            word = "EXISTS" if q.startswith("exists") else "FOR ALL"
            sort = q.split("_")[1]
            return [(f"{q}({k} {f['var']}).body", f["body"])], f"{word} {sort} {f['var']} of kind {k}:"
    for q in QUANT_USER:
        if q in f:
            word = "EXISTS" if q.startswith("exists") else "FOR ALL"
            return [(f"{q}({f[q]}).body", f["body"])], f"{word} road user {f[q]}:"
    if set(f) == {"always"} or set(f) == {"eventually"}:
        op = next(iter(f))
        return [(op, f[op])], op.upper()
    if set(f) in ({"until"}, {"since"}):
        op = next(iter(f))
        return [(f"{op}[0]", f[op][0]), (f"{op}[1]", f[op][1])], f"[0] {op.upper()} [1]"
    for op in ("holds_for", "within", "once_within"):
        if op in f:
            return [(f"{op}.body", f["body"])], f"{op.upper()} {f[op]} length {term(f['length'])} (subject {f['subject']}):"
    if "at_last" in f:
        return [("at_last.when", f["when"]), ("at_last.body", f["body"])], f"AT_LAST {f['at_last']} length {term(f['length'])} (subject {f['subject']}):"
    if "until_within" in f:
        return [("until_within.hold", f["hold"]), ("until_within.reach", f["reach"])], \
            f"UNTIL_WITHIN {f['until_within']} length {term(f['length'])} (subject {f['subject']}):"
    if "duration_within" in f:
        return [("duration_within.body", f["duration_within"])], \
            (f"DURATION_WITHIN length {term(f['length'])} step {term(f['step'])}: the time the body held in the window "
             f"behind, as the samples show it, {CMP.get(f['op'], f['op'])} {term(f['bound'])}")
    if set(f) == {"rises"}:
        return [("rises", f["rises"])], "RISES"
    if "defined_when" in f:
        return [("defined_when.when", f["defined_when"]), ("defined_when.body", f["body"])], DEFINED_WHEN
    return [], None


def inline(f):
    """A formula as compact one-line text (used inside terms)."""
    t = leaf(f)
    if t is not None:
        return t
    kids, label = children(f)
    if label is None:
        return json.dumps(f, sort_keys=True, ensure_ascii=False)
    return f"{label} (" + "; ".join(inline(c) for _, c in kids) + ")"


def _flat_marked(op, node, marks, carry):
    """[(operand, concept ids)] of a flattened chain of one connective: an operand inherits the concepts whose
    body is an inner link of the chain it was flattened out of (that link has no line of its own)."""
    out = []
    for c in node[op]:
        if isinstance(c, dict) and set(c) == {op}:
            out.extend(_flat_marked(op, c, marks, carry + marks.get(id(c), [])))
        else:
            out.append((c, carry))
    return out


def concept_mark(ids) -> str:
    """The text a line ends with when its node is the expanded body of concepts (outermost first)."""
    return ("  [body of concept " + "; body of concept ".join(ids) + "]") if ids else ""


def _walk(f, path, depth, lines, idx, marks, carry=()):
    idx[path] = f
    mark = concept_mark(list(carry) + marks.get(id(f), []))
    t = leaf(f)
    if t is not None:
        lines.append(f"{'  ' * depth}{path}  {t}{mark}")
        return
    kids, label = children(f)
    if label is None:
        lines.append(f"{'  ' * depth}{path}  {json.dumps(f, sort_keys=True, ensure_ascii=False)}{mark}")
        return
    lines.append(f"{'  ' * depth}{path}  {label}{mark}")
    op = next(iter(f)) if set(f) in ({"and"}, {"or"}) else None
    inherited = [c for _c, c in _flat_marked(op, f, marks, [])] if op else [()] * len(kids)
    for (step, c), inh in zip(kids, inherited):
        _walk(c, f"{path}.{step}", depth + 1, lines, idx, marks, inh)


def render_formula(f, root, marks=None):
    """(text, {path: node}) of one formula tree under the root name; a node `marks` names (by `id`, see
    `concept_marks`) has the concepts whose expanded body it is written at the end of its line."""
    lines, idx = [], {}
    _walk(f, root, 0, lines, idx, marks or {})
    return "\n".join(lines), idx


def concept_marks(plain, expanded, bodies: dict, names: dict) -> dict[int, list[str]]:
    """{id(node): [concept ids]} of the nodes of `expanded` (a formula with its concept calls expanded, as
    the export prints it) that are the expanded body of a concept call, outermost concept first. `plain` is
    the same formula before expansion, `bodies` each concept's body before expansion ({concept id: formula})
    and `names` the concept id of each Lean name. The two trees are walked together: where `plain` calls a
    concept that `expanded` replaced, that node of `expanded` is the call's body, and the walk goes on in
    the concept's own body for the calls it makes; a call left unexpanded, a body that is a constant (TRUE,
    FALSE: no node of its own), or a part whose shapes differ, marks nothing."""
    marks: dict[int, list[str]] = {}

    def align(u, e):
        if isinstance(u, dict) and isinstance(u.get("derived"), str) and not u["derived"].startswith(PRIMITIVE_PREFIX):
            cid = names.get(u["derived"])
            if cid is None or not isinstance(e, dict) or e.get("derived") == u["derived"]:
                return
            marks.setdefault(id(e), []).append(cid)
            if cid in bodies:
                align(bodies[cid], e)
            return
        if isinstance(u, dict) and isinstance(e, dict) and set(u) == set(e):
            for k in u:
                align(u[k], e[k])
        elif isinstance(u, list) and isinstance(e, list) and len(u) == len(e):
            for a, b in zip(u, e):
                align(a, b)
    align(plain, expanded)
    return marks


#: The time operators whose node an alias may name by its construct: the ones whose child steps carry a
#: suffix (`.body`, `[0]`, `.when`, ...), so `<path>.<construct>` is no canonical path. `always`,
#: `eventually`, `rises` and `not` step to their child by the bare construct name and get no alias.
TIME_WRAPPERS = ("until", "since", "holds_for", "within", "once_within", "at_last", "until_within", "duration_within")


def alias_step(f) -> str | None:
    """The construct an alias appends to a quantifier or time-wrapper node's path (`exists_region(lane l)`,
    `exists_user(v)`, `holds_for`, ...), or None for any other node."""
    if not isinstance(f, dict):
        return None
    for q in QUANT_KIND:
        if q in f and "body" in f:
            k = f[q].get("lit") if isinstance(f[q], dict) else f[q]
            return f"{q}({k} {f['var']})"
    for q in QUANT_USER:
        if q in f and "body" in f:
            return f"{q}({f[q]})"
    if set(f) in ({"until"}, {"since"}):
        return next(iter(f))
    for op in TIME_WRAPPERS[2:]:
        if op in f:
            return op
    return None


def aliases(rid: str, idx: dict) -> list[dict]:
    """[{rule, alias, path}] of a rule's rendered nodes (`idx`, {path: node}): each quantifier or time-wrapper
    node at path P is also named `P.<construct>`; an alias equal to a canonical path of the rule, or shared
    by two nodes, is dropped."""
    got: dict[str, list[str]] = {}
    for p, f in idx.items():
        step = alias_step(f)
        if step:
            got.setdefault(f"{p}.{step}", []).append(p)
    return [{"rule": rid, "alias": a, "path": ps[0]} for a, ps in got.items() if len(ps) == 1 and a not in idx]


#: The fields of a rule value S is shown; `render_node` renders these and no other.
S_FIELDS = ("id", "laws", "binders", "applicability", "obligation", "cases", "permission", "purposes", "assumptions",
            "intentions", "facts", "surrogate", "abstractions", "sampled_duration")
#: A `rule_case` reference to a case of a rule that is not rendered: the case's position is unknown.
CASE_UNKNOWN = "case[?]"


def case_names(rules):
    """{rule id: {case name: "case[i]"}} of the rendered rules, i the case's position in the rule's cases."""
    return {r.get("id"): {c.get("name"): f"case[{i}]" for i, c in enumerate(r.get("cases") or [])} for r in rules}


def rename_cases(x, names, unresolved):
    """A copy of a formula whose `rule_case` references name the case by position; a reference to a case no
    rendered rule has is written CASE_UNKNOWN and its (rule, case) is added to `unresolved`."""
    if isinstance(x, list):
        return [rename_cases(v, names, unresolved) for v in x]
    if not isinstance(x, dict):
        return x
    out = {k: rename_cases(v, names, unresolved) for k, v in x.items()}
    if "rule_case" in x and "case" in x:
        got = names.get(x["rule_case"], {}).get(x["case"])
        if got is None:
            unresolved.append((x["rule_case"], x["case"]))
        out["case"] = got or CASE_UNKNOWN
    return out


def _case_kind(k):
    if isinstance(k, dict) and set(k) == {"requires"}:
        return f"REQUIRES {k['requires']}"
    return "PERMITS" if k == "permits" else json.dumps(k, sort_keys=True, ensure_ascii=False)


def _listed(xs):
    return ", ".join(map(str, xs)) or "none"


def render_node(rule, names=None, plain=None, bodies=None, cnames=None):
    """(text, {path: node}, unresolved case references) of one rule value under S_FIELDS: its header
    fields, the binder classes, the applicability and the obligation, and its cases, each `case[i]` (its
    kind) with the trees `case[i].when` and `case[i].shown`. With `plain` (the rule before its concepts were
    expanded), `bodies` and `cnames` (`concept_marks`), each line whose node is a concept's expanded body
    ends with that concept's id."""
    names = case_names([rule]) if names is None else names
    unresolved, idx, out = [], {}, []
    plain = plain or {}

    def marks(f, u):
        return concept_marks(u, f, bodies or {}, cnames or {}) if u is not None else {}
    out.append(f"Rule {rule.get('id')}")
    for key, title in (("laws", "laws"), ("permission", "permission (it only permits; its obligation is TRUE)"),
                       ("surrogate", "surrogate"), ("purposes", "purposes"), ("sampled_duration", "sampled_duration"),
                       ("abstractions", "abstractions"), ("assumptions", "declared assumptions read"),
                       ("intentions", "declared intentions read"), ("facts", "declared facts read")):
        if key in rule:
            v = rule[key]
            out.append(f"{title}: " + (str(v).lower() if isinstance(v, bool) else _listed(v) if isinstance(v, list) else str(v)))
    out.append("")
    out.append("Binders (the first is the subject, the road user whose conduct is judged):")
    for i, b in enumerate(rule.get("binders", [])):
        pb = plain.get("binders") or []
        u = pb[i] if i < len(pb) else None
        f = rename_cases(b["cls"], names, unresolved)
        t, ix = render_formula(f, f"bind[{i}]", marks(f, (u or {}).get("cls")))
        out.append(f"- {b['name']}:")
        out.extend("  " + l for l in t.split("\n"))
        idx.update(ix)
    for key, root, title in (("applicability", "app", "Applicability (the rule judges a grounding only where this holds)"),
                             ("obligation", "obl", "Obligation (violated where applicability holds and this does not)")):
        out.append("")
        out.append(f"{title}:")
        f = rename_cases(rule[key], names, unresolved)
        t, ix = render_formula(f, root, marks(f, plain.get(key)))
        out.append(t)
        idx.update(ix)
    if "cases" in rule:
        out.append("")
        out.append("Cases (each a situation the rule provides for under its applicability: `when` is the situation, `shown` the "
                   "conduct the subject shows there):")
        for i, c in enumerate(rule["cases"] or []):
            when, shown = rename_cases(c.get("when"), names, unresolved), rename_cases(c.get("shown"), names, unresolved)
            out.append(f"case[{i}]  {_case_kind(c.get('kind'))}")
            idx[f"case[{i}]"] = {"kind": c.get("kind"), "when": when, "shown": shown}
            pc = (plain.get("cases") or [])[i] if i < len(plain.get("cases") or []) else {}
            for part, f in (("when", when), ("shown", shown)):
                t, ix = render_formula(f, f"case[{i}].{part}", marks(f, pc.get(part)))
                out.extend("  " + l for l in t.split("\n"))
                idx.update(ix)
        if not rule["cases"]:
            out.append("- none")
    return "\n".join(out), idx, unresolved


def rule_set_leaves(rule) -> list[str]:
    """The ids of the rule-set leaves of a rule value's formulas, each once, in order."""
    out = []

    def walk(x):
        if isinstance(x, dict):
            i = set_id(x)
            if i and ("who" in x) and i not in out:
                out.append(i)
            for v in x.values():
                walk(v)
        elif isinstance(x, list):
            for v in x:
                walk(v)
    walk([b.get("cls") for b in rule.get("binders") or []] + [rule.get("applicability"), rule.get("obligation")]
         + [f for c in rule.get("cases") or [] for f in (c.get("shown"), c.get("when"))])
    return out


# ---------------------------------------------------------------------------------------------
# The ontology and Core's decoder names
# ---------------------------------------------------------------------------------------------
ROW = re.compile(r"^\| `((?:ru|kin|st|dev|sig|env|rel|prim)\.[a-z_]+)` \| (.*)$")
UNIT_ROW = re.compile(r"^\| `([a-z]+\.[a-z_]+)` \| `([a-z_]+)` \| ([^|]+) \|$")
#: A paragraph of ontology sections 8 and 9 that opens an entry: it starts with a bold title.
ENTRY_TITLE = re.compile(r"^\*\*(.+?)\*\*")
#: A row of the catalogue of approved abstractions in section 9: its id in the first cell.
CATALOGUE_ROW = re.compile(r"^\| `([a-z][a-z0-9_]*)` \| .*\|$")


def ontology(path: Path) -> dict:
    """{sha256, sections: {n: text}, rows: {table id: row}, units: {measure: (table id, unit)}} of an
    ontology file: its numbered sections, the rows of sections 1-7 and 10, and section 11's units."""
    text = Path(path).read_text(encoding="utf-8")
    sections, cur, buf = {}, None, []
    for line in text.split("\n"):
        m = re.match(r"^## (\d+)\.", line)
        if m:
            if cur is not None:
                sections[cur] = "\n".join(buf).strip()
            cur, buf = int(m.group(1)), [line]
        elif cur is not None:
            buf.append(line)
    if cur is not None:
        sections[cur] = "\n".join(buf).strip()
    rows = {}
    for n in list(range(1, 8)) + [10]:
        for line in sections[n].split("\n"):
            m = ROW.match(line)
            if m and m.group(1) not in rows:
                rows[m.group(1)] = line
    units = {}
    for line in sections[11].split("\n"):
        r = UNIT_ROW.match(line)
        if r:
            units[r.group(2)] = (r.group(1), r.group(3).strip())
    return {"sha256": sha(text), "sections": sections, "rows": rows, "units": units}


def _enum_strings(text, typename):
    a = text.index(f"namespace {typename}\ndef ofString")
    b = text.index("| _ =>", a)
    return re.findall(r'\| "([a-z_]+)" => some', text[a:b])


def _lean_list(text, name):
    a = text.index(f"{name} : List String := [")
    b = text.index("]", a)
    return re.findall(r'"([a-z_]+)"', text[a:b])


def core_names(core: Path) -> dict:
    """What Core's decoder accepts: boolean atom names (with the class names), measure names, the kinds
    a quantifier ranges over, the explicit argument sorts of `atomArgSorts`, and the unit names."""
    rd = lambda *p: Path(core, *p).read_text(encoding="utf-8")
    sem = rd("Language", "Semantics.lean")
    attrs = _lean_list(sem, "boolAtomNames")
    measures = _lean_list(sem, "measureNames")
    kinds = {"region": _enum_strings(rd("Vocab", "Ontology", "Structure.lean"), "StructureKind"),
             "device": _enum_strings(rd("Vocab", "Ontology", "Device.lean"), "DeviceKind"),
             "road_user": _enum_strings(rd("Vocab", "Ontology", "RoadUser.lean"), "RoadUserClass")}
    classes = {"st_" + k for k in kinds["region"]} | {"dev_" + k for k in kinds["device"]} | {"ru_" + k for k in kinds["road_user"]}
    a = sem.index("def atomArgSorts")
    b = sem.index("| n =>", a)
    sorts = {}
    for names, lst in re.findall(r'((?:\|\s*"[a-z_]+"\s*)+)=>\s*some\s*\[([^\]]*)\]', sem[a:b]):
        for n in re.findall(r'"([a-z_]+)"', names):
            sorts[n] = [s.strip() for s in lst.split(",")]
    exp = rd("Language", "Export.lean")
    a = exp.index("def PUnit'.toJson")
    units = re.findall(r'=> "([a-z_]+)"', exp[a:exp.index("def Q.toJson", a)])
    return {"bool": set(attrs) | classes, "measures": set(measures), "kinds": kinds, "arg_sorts": sorts, "units": units}


def table_id(name, onto):
    """The table id of a Core name: the measure table's id for a measure name, else the longest table id
    whose Lean name is the name or a prefix of it followed by `_`; None when none is."""
    if name in onto["units"]:
        return onto["units"][name][0]
    best = None
    for i in onto["rows"]:
        ln = i.replace(".", "_")
        if (name == ln or name.startswith(ln + "_")) and (best is None or len(i) > len(best)):
            best = i
    return best


def names_in(ast):
    """(atom names, measure names, quantity names, quantified kinds as class names) of a formula; a
    `derived` leaf (after concept expansion a primitive) is counted with the atoms."""
    atoms, measures, quantities, kinds = set(), set(), set(), set()

    def walk(x):
        if isinstance(x, dict):
            if "atom" in x and isinstance(x["atom"], str):
                atoms.add(x["atom"])
            if "derived" in x and isinstance(x["derived"], str):
                atoms.add(x["derived"])
            if "measure" in x and isinstance(x["measure"], str):
                measures.add(x["measure"])
            if "quantity" in x and isinstance(x["quantity"], str):
                quantities.add(x["quantity"])
            for q, fam in (("exists_region", "st_"), ("forall_region", "st_"), ("exists_device", "dev_"), ("forall_device", "dev_")):
                if q in x and isinstance(x[q], dict) and isinstance(x[q].get("lit"), str):
                    kinds.add(fam + x[q]["lit"])
            for v in x.values():
                walk(v)
        elif isinstance(x, list):
            for v in x:
                walk(v)
    walk(ast)
    return atoms, measures, quantities, kinds


def _paragraphs(text):
    return [p for p in re.split(r"\n[ \t]*\n", text.strip("\n")) if p.strip()]


def entry_id(section: int, k: int) -> str:
    """The id of the k-th bold-titled entry of an ontology section (0: the paragraphs before the first)."""
    return f"§{section}.{k}"


def convention_entries(onto):
    """[(section, entry id, title, text)] of ontology sections 8 and 9, in order: an entry opens at each
    paragraph that starts with a bold title (id `§<section>.<k>`, k from 1) and holds every paragraph up to
    the next; the paragraphs before the first title are `§<section>.0`, titled by the section."""
    out = []
    for n in (8, 9):
        _head, _sep, body = onto["sections"][n].partition("\n")
        k, cur = 0, None
        for para in _paragraphs(body):
            m = ENTRY_TITLE.match(para)
            if m or cur is None:
                k += bool(m)
                cur = [n, entry_id(n, k), m.group(1).strip().rstrip(".:") if m else f"opening of section {n}", []]
                out.append(cur)
            cur[3].append(para)
    return [(n, i, title, "\n\n".join(paras)) for n, i, title, paras in out]


def catalogue_rows(onto):
    """{abstraction id: its whole row} of the catalogue of approved abstractions in ontology section 9."""
    return {m.group(1): line for line in onto["sections"][9].split("\n") for m in [CATALOGUE_ROW.match(line)] if m}


#: The titles of the entries of ontology sections 8 and 9 that permit a difference between a law's
#: words and a rule (an operationalization of a standard, a surrogate, a legal region class, a declared
#: intention or fact, an observable reading, a feature's legal status, a scope reading), by the sha256 of
#: the ontology file the operator approved them for. The openings of the sections, the entries on
#: concepts and dataset fields and the catalogue's opening permit none: they are shown, never approved.
_APPROVED_202FF016 = ("Operationalization", "Two kinds of rule follow", "One kind of standard has only a surrogate",
                      "Legal region classes", "Declared intentions", "Purpose, perception and imminent movement",
                      "Legal status of a feature on the road", "A clearly marked stop line",
                      "Lawfulness of another road user's conduct")
_APPROVED_SMOKE34 = ("Operationalization", "Two kinds of rule follow", "One kind of standard has only a surrogate",
                     "Legal region classes", "Declared intentions", "Declared facts",
                     "Purpose, perception and imminent movement", "Legal status of a feature on the road",
                     "Identity of a road user and the legal kind it carries", "A clearly marked marking",
                     "A state of the road surface marked by a barrier or a warning", "The posture of a hand signal",
                     "Lawfulness of another road user's conduct", "The exceptions a defined act carries",
                     "An act due at a place before an event: the approach")
APPROVED_TITLES_BY_ONTOLOGY = {
    "6d497be00f13395f078b0d043a0d53e99c180f1b6d922573e4bd0aee925dffae": _APPROVED_202FF016,
    "8238931521385d6104c91cdc503eb4a777a1bbb7cbc03074c3598fc0db47436d": _APPROVED_SMOKE34,
    "e6fd31d684700a6cd9c54fce7d800056408e8bd0de8b00e9b0e7fcd8f4ff5bdc": _APPROVED_SMOKE34 + ("A distance read along a carrier",),
    "aa2c83b7251b1adbd288cc99473ea30cb8de72c0e348717960d6412bdd8e1d72": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way"),
    "6358b2bdef7d4cbdc26c7717e2eb44ce9a77ee0bcf530fe3f3d17d0c9c505bca": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian"),
    "c29d29bb6d8ce6e2bcb443eb13126966247bbc15ad910e2071d7a1fece925dc2": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows"),
    "f971d6d30d05205af77199886a4c5af359584b9ebe7b72dd599ab598c7d3b440": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "08069e17be8388e42bb0b09cb6b900fa8f5ff5ab04959c5bc8beb7a2d414c961": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "492f00a4eb0af45e9e0099825b0ea51bb1639cd8db652a14aa43b7d7a7b5e23e": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "948efc9e9595258ee1b1be10f2717e477acb79358157f617d6a3cd4e67f4c745": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "0c605c97c3d595350c4115337f45cf5ff9e26c98e6fbea5a01ca0f987ea0956e": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "1d9cb18f78e6c9b1d160d130b5bd91f2d1d9fb82dbeb871d70358ef184091935": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "1aecd9c45f6304f8f0c77a7361880aeefd310b7da3d1ed8ec731689e6af9c0e4": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "85af3f5427ca85654de9a841b71830eed5a411932e843b10d4bea1871f2a5bcf": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "993f5c62d7a83d6c2607879c5eaf8f2e5e6613e5c7304ced17373c1ddd387eec": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "8de9fefa48dd05d38479c35cbf3a41016763f61688462b0ec1fa4cbbe8ce9165": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "41223f6f8d853eb4f88cbfee68cef48afa31095371c29b28ecf26bfe80612380": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "a1be8ed4d606642ffb6f2c1dada728b77025e0ddca354f75fb3e1558092f9ad7": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "ed1e6d490df174328f22618046971b60d239c2d6468c2196202f0a62a6b83157": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to"),
    "9d342e8631312e67c2772a21de73ac323a13f9de0a6add20ee9afb38fa019630": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to",
                                                                                            "Animals on a way"),
    "048103d68de4b91d3d381a05e3b66f2300e7619f78493cf600323fb15a3bf5ea": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to",
                                                                                            "Animals on a way"),
    "47b944d624c4feef4503575ccc61ec52f970c198f4446ff794ca4fb804973e51": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to",
                                                                                            "Animals on a way"),
    "4921e378ae642603b299d78de509987f9364a9bb41370f765511abdf40885ae1": _APPROVED_SMOKE34 + ("A distance read along a carrier",
                                                                                            "Marks of a blind pedestrian",
                                                                                            "Adjacent intersections along a way",
                                                                                            "Why a device shows what it shows",
                                                                                            "The sign a speed limit beacon belongs to",
                                                                                            "Animals on a way",
                                                                                            "A distance to a fire station",
                                                                                            "A distance to a control device"),
}


def approved_titles(onto) -> tuple[str, ...]:
    """The approved titles of the ontology; RenderRefused `no_approved_list` when its sha256 has no list,
    or when a listed title heads no single entry of its sections 8 and 9."""
    titles = APPROVED_TITLES_BY_ONTOLOGY.get(onto["sha256"])
    if titles is None:
        raise RenderRefused("no_approved_list", f"no approved-entry list for the ontology with sha256 {onto['sha256']}")
    have = [t for _n, _i, t, _x in convention_entries(onto)]
    missing = [t for t in titles if have.count(t) != 1]
    if missing:
        raise RenderRefused("no_approved_list", f"approved titles that head no single entry of the ontology: {missing}")
    return titles


def approved_entries(onto) -> dict:
    """{id: text} of every entry S may cite as permitting a minor deviation: the entries whose title is
    approved for the ontology (chosen by title, never by position), and every catalogue row."""
    titles = approved_titles(onto)
    out = {i: text for _n, i, title, text in convention_entries(onto) if title in titles}
    out.update(catalogue_rows(onto))
    return out


def ontology_refusal(path) -> str | None:
    """Why S may not review under the ontology file at `path` (it has no approved list), or None."""
    try:
        approved_titles(ontology(path))
    except RenderRefused as e:
        return str(e)
    return None


# ---------------------------------------------------------------------------------------------
# The blocks
# ---------------------------------------------------------------------------------------------
CONVENTIONS_NAMING = ("Sections 8 and 9 of the ontology in full. Each entry is headed by its id in brackets, and each row of the "
                      "catalogue of approved abstractions is named by the id in its first cell; name an entry or a row by that id.")
RULES_HEAD = ("### The formalized rules (Lean's evaluated rule values, concepts expanded)\n\n"
              "Cite a part of a rule by the rule's id and the path at the start of its line; the paths shown are the whole index.")
#: The note at the head of the law block, right after its heading: what the display marks of a text that joins
#: several posted parts are, and that a quotation never takes one in or crosses from one part to another.
LAW_NOTE = ("In the law's text, `[item: <citation>]` and `[supplementary: <citation>]` identify where the item "
            "under review and each supplementary provision begin. Supplementary provisions are supplied as "
            "context for the item; determine how their words apply. These display marks neither change the "
            "provisions' scope nor join them into one list. They are not words of the law: never quote them, "
            "and keep each quotation within one part.")
#: The note at the head of the readings block: what a status says, and what an approval is.
READINGS_NOTE = ("A parameter's value is reviewed by the operator apart from this review: proposed means not yet\n"
                 'reviewed, never that the reading is wrong. A claim or reading the rules declare is not an\n'
                 "operator's approval; only an entry shown as approved by the operator is.")
#: The note right after the rules block's head: how Core judges each time operator on a finite trace.
TIME_NOTE = ("Time in the rules. A formula is judged at each observation of the trace, and only the trace's\n"
             'observations count: nothing before the first or after the last is assumed, and the start or end of\n'
             "the trace alone makes nothing unknown. A window's length is a time, or a distance along the path of\n"
             'the named subject. Where a value the operator needs is unknown, the operator is unknown wherever\n'
             'that value could have decided it.\n'
             '- ALWAYS: the body here and at every later observation. False where the body is false at some\n'
             '  observation from here on; true where it is true at every one; otherwise unknown.\n'
             '- EVENTUALLY: the body here or at some later observation. True where the body is true at some\n'
             '  observation from here on; false where it is false at every one; otherwise unknown.\n'
             '- [0] UNTIL [1]: at each observation, [1] OR ([0] AND the UNTIL value at the next observation),\n'
             '  using three-valued AND and OR. The value beyond the last observation is false.\n'
             '- [0] SINCE [1]: at each observation, [1] OR ([0] AND the SINCE value at the previous observation),\n'
             '  using three-valued AND and OR. The value before the first observation is false.\n'
             '- HOLDS_FOR: the body at every observation in the window of the given length behind. False where\n'
             '  less than the length has passed since the first observation (for a path window: where the subject\n'
             '  has travelled less than that distance since it). Unknown where a position in the window is\n'
             '  missing, or where the window reaches back past positions missing at the start of the trace and the\n'
             '  body was observed false nowhere in it. Otherwise unknown where the observations in the window are\n'
             '  more than half its length apart, otherwise the body at every observation.\n'
             '- ONCE_WITHIN: the body at some observation in the window of the given length behind, the window cut\n'
             '  at the first observation. True where the body is true at an observation known to lie in that\n'
             '  window. Otherwise unknown where required positions or sampling are inadequate; false where the\n'
             "  window's recorded part is determined and every body value in it is false; unknown otherwise. False\n"
             "  says the body was not observed in the trace's part of the window, not that it did not hold before\n"
             '  the trace.\n'
             '- WITHIN: the body at some observation in the window of the given length ahead, the window cut at\n'
             '  the last observation. True where the body is true at an observation known to lie in that window.\n'
             "  Otherwise unknown where required positions or sampling are inadequate; false where the window's\n"
             '  recorded part is determined and every body value in it is false; unknown otherwise. False says the\n'
             "  body was not observed in the trace's part of the window, not that it did not hold after the trace.\n"
             '- AT_LAST: the body at the last observation in the window behind at which the condition (when) held.\n'
             '  Unknown where a position in the window is missing, where the condition is unknown at an\n'
             '  observation later than any at which it held, or where the observations in the window are more than\n'
             '  half its length apart. Where the condition held at no observation of the window: false, unless the\n'
             '  window reaches back past positions missing at the start of the trace.\n'
             '- UNTIL_WITHIN: reach at an observation in the window ahead, with hold true at every observation\n'
             '  from here up to but not including that observation. True where reach is true at an observation\n'
             '  known to lie in that window, hold is true at every observation before it, and the stretch from\n'
             '  here to that observation has every coordinate required by the selected window measure observed and\n'
             "  no observation gap over half the window's length. Otherwise unknown where required positions or\n"
             '  sampling are inadequate. It is false when reach is false at every observation from here through\n'
             '  the first false hold in the window, including that observation, or through the end of the window,\n'
             '  unless the window reaches past positions missing at the end of the trace. If neither result is\n'
             '  established, it is unknown.\n'
             '- RISES: the body here and not at the previous observation; it rises at every such observation, not\n'
             '  only the first. At the first observation of the trace it is false.\n'
             'A heading change over a window behind (`prim_heading_change`) whose window reaches before the first\n'
             'observation is the change since the first observation; no rotation before the trace is assumed.\n'
             'The time or heading change since a condition that has never held is undefined, not zero. Where a\n'
             'rule requires such a start, its formula checks that the start exists before relying on the quantity.\n'
             'DURATION_WITHIN and DEFINED_WHEN state their meaning on their own lines.')


#: A law's own citation, the first of its `source` (before any `; with` of the parts appended to it): the
#: code, the section, and the subdivision path, one parenthesized step per level (`<code> <section>(1)(b)`).
CITATION = re.compile(r"^(\S+) ([^\s()]+)((?:\([^()\s]+\))*)$")


def citation(source) -> tuple[str, str, tuple[str, ...]] | None:
    """(code, section, path steps) of a law's own citation, or None when its source names none."""
    m = CITATION.match(str(source or "").split(";", 1)[0].strip())
    return (m.group(1), m.group(2), tuple(re.findall(r"\(([^()]+)\)", m.group(3)))) if m else None


def cite(code: str, section: str, path) -> str:
    """The citation of a part: its code, its section and one parenthesized step per level."""
    return f"{code} {section}" + "".join(f"({x})" for x in path)


def _common_prefix(texts) -> str:
    lo, hi = min(texts), max(texts)
    i = 0
    while i < len(lo) and lo[i] == hi[i]:
        i += 1
    return lo[:i]


def item_words(text: str) -> str:
    """The words of the item a law's text states: the part its `[item: <citation>]` mark opens (`corpus.parts`),
    or the whole text when it carries no mark. The lead-ins of the item are in it; a supplementary part is not."""
    ps = corpus.parts(text)
    return next((text[s:e] for s, e, kind, _c in ps if kind == "item"), text[ps[0][0]:ps[0][1]] if ps else "")


def lead_in(texts) -> str:
    """The words all the texts begin with, up to and including the last colon followed by a space among them:
    the lead-ins, each with its posted label, the corpus writes at the head of every item it cuts from one
    provision, the items parting at their own labels; "" when none."""
    p = _common_prefix(list(texts))
    i = p.rfind(": ")
    return p[:i + 1] if i >= 0 else ""


#: The end of a part's words: a full stop, a semicolon or a colon, or the connective "and" or "or", then whitespace.
PART_END = re.compile(r"(?:[.;:]|\band|\bor)\s+$")


#: A bracketed note the corpus writes after a reference (the id of the law or definition it names, or where
#: the part it names is appended); two laws may note the same words differently.
NOTE = re.compile(r"\s*\[[^\[\]]*\]")


def _unnoted(text: str) -> tuple[str, list[int]]:
    """The text without its bracketed notes, and the position in the text of each character kept."""
    keep, at = [], 0
    for m in NOTE.finditer(text):
        keep += range(at, m.start())
        at = m.end()
    keep += range(at, len(text))
    return "".join(text[k] for k in keep), keep


def appended_start(text: str, peers) -> int | None:
    """Where the parts appended to a law's own words (those its source names after `; with`) begin in a text
    that carries no display mark (a corpus written before the marks): the first part end (PART_END) at or
    after the start of the words the text ends with in common with every peer (the other laws of its section
    that name the same appended parts), bracketed notes set aside; None without a peer or such an end."""
    peers = list(peers)
    if not peers:
        return None
    plain, at = _unnoted(text)
    k = len(plain) - len(_common_prefix([t[::-1] for t in [plain] + [_unnoted(x)[0] for x in peers]]))
    start = at[k] if k < len(at) else len(text)
    for k in range(start, len(text)):
        if not text[k].isspace() and PART_END.search(text[:k]):
            return k
    return None


def _next_label(label: str) -> str:
    return str(int(label) + 1) if label.isdigit() else chr(ord(label) + 1)


def inline_parts(words: str) -> tuple[str, list[str]]:
    """(own words, labels) of a part whose text carries its own parts inline, as the corpus writes them
    (`<own words>: (a) <part>; (b) <part> ...`): its words up to and including the colon before the first
    label, and the labels of the consecutive parts of that level, each after a part end; (words, []) when the
    text carries none."""
    m = re.search(r":\s\(([a-z]|[0-9]+|[A-Z])\)\s", words)
    if not m:
        return words, []
    labels, at = [m.group(1)], m.end()
    while True:
        n = re.compile(r"(?:[.;:,]|\band|\bor)\s\(" + re.escape(_next_label(labels[-1])) + r"\)\s").search(words, at)
        if not n:
            return words[:m.start() + 1], labels
        labels.append(_next_label(labels[-1]))
        at = n.end()


def _appended(source) -> str:
    return str(source or "").split(";", 1)[1].strip() if ";" in str(source or "") else ""


PROVISION_HEAD = (
    "### The law's place in its provision (status: posted)\n\n"
    "The law is one part of a larger provision. Each level of the provision that holds the law is listed below by "
    "its citation, with the words every part of that level begins with (its lead-in, which the corpus writes at the "
    "head of each part; a lead-in of a level whose other parts the corpus does not hold is shown at the first level "
    "below it that has them), then its parts in order. A neighbouring part is shown by its own words only, under its "
    "source id, which may be cited; the parts within it are listed by citation and not shown. Only the part marked "
    "as the law under review is the obligation reviewed; the others are laws of their own, shown for the words they "
    "share with it and for what its words refer to.")


def provision_lines(law: dict, laws: dict[str, dict], shown=()) -> tuple[list[str], list[tuple[str, str]]]:
    """(lines, sources) of the law's place in its provision, from the citations and texts of the run's corpus
    (`laws`, in its order). The parts of the provision are the laws whose own citation names the law's code
    and section. From the first level of the law's path whose parts in the corpus fall under two or more
    branches, each ancestor of the law is a line naming it as containing the law, with, where its parts
    branch, its lead-in: the words all its parts begin with (`lead_in`) beyond those shown above it. Under
    each ancestor come its branches in corpus order: the one holding the law (the next ancestor, or the law
    itself, marked as the law under review), and each other branch by its own words only:
    - a law cited at the branch: the words of its item after the ancestor's lead-ins and before its inline
      parts (`inline_parts`), under its source id, with its inline parts listed by citation; a law in `shown`
      is named as shown in full above;
    - a branch the corpus cuts into deeper laws: its lead-in where those laws branch, and its next level of
      parts listed by citation only.
    A law's item is the part of its text its `[item: <citation>]` mark opens (`item_words`), so no lead-in or
    word shown is taken from a supplementary part, and no display mark is shown. A text with no mark (a corpus
    written before the marks) is its own item; where its source names appended parts, they are found as the
    words it ends with in common with the other laws of its section naming the same parts (`appended_start`),
    and where no such law exists its whole text after the lead-ins is shown, said to include them, uncut. The
    text of a part is never rewritten: its posted label and its connective stay in its words. `sources` is
    [(law id, the words shown)] of each part shown by its words, in the order shown. No lines for a law cited
    as a whole section or alone in its provision."""
    me = citation(law.get("source"))
    if not me or not me[2]:
        return [], []
    code, sec, path = me
    same = [(i, c[2]) for i, c in ((i, citation(l.get("source"))) for i, l in laws.items()) if c and c[:2] == (code, sec)]
    text = {i: item_words(laws[i]["text"]) for i, _p in same}

    def under(pre):
        return [(i, q) for i, q in same if len(q) > len(pre) and q[:len(pre)] == pre]

    def branches(pre, group=None):
        return list(dict.fromkeys(q[:len(pre) + 1] for _i, q in (under(pre) if group is None else group)))

    first = next((j for j in range(len(path)) if len(branches(path[:j])) > 1), None)
    if first is None:
        return [], []
    lines, sources, after, above = [], [], [], ""
    for j in range(first, len(path) + 1):
        ind = "  " * (j - first)
        if j == len(path):
            lines.append(f"{ind}- {cite(code, sec, path)}: the law under review (source id `{law['id']}`; its words are shown above)")
            break
        anc, group = path[:j], under(path[:j])
        kids = branches(anc, group)
        head = f"{ind}- {cite(code, sec, anc)}: contains the law under review"
        if len(kids) > 1:
            cum = lead_in([text[i] for i, _q in group])
            words = (cum[len(above):] if cum.startswith(above) else cum).strip()
            head += f"; every part of it begins with \"{words}\"" if words else \
                "; its parts share no lead-in" + (" beyond the one above" if above else "")
            above = cum
        lines.append(head)
        here = kids.index(path[:j + 1])
        later = []
        for n, c in enumerate(kids):
            if n == here:
                continue
            line = f"{ind}  - " + part_line(code, sec, c, [(i, q) for i, q in group if q[:j + 1] == c], text, laws, same, above, shown, sources)
            (lines if n < here else later).append(line)
        after.append(later)
    for later in reversed(after):
        lines += later
    shown_text = "\n".join(lines)
    return lines, sorted(sources, key=lambda x: shown_text.index(f"source id `{x[0]}`:"))


def part_line(code, sec, c, members, text, laws, same, above, shown, sources) -> str:
    """The line of a branch `c` beside the law: a law cited at it by its own words, or its lead-in and its next
    parts by citation (`provision_lines`); a part shown by its words is added to `sources`."""
    exact = [i for i, q in members if q == c]
    if len(members) == 1 and exact:
        i = exact[0]
        if i in shown:
            return f"{cite(code, sec, c)}: source id `{i}`, shown in full above"
        t, w = text[i], _appended(laws[i].get("source"))
        end = len(t) if corpus.PART_MARK.search(laws[i]["text"]) or not w else \
            appended_start(t, [text[x] for x, _q in same if x != i and _appended(laws[x].get("source")) == w])
        start = len(above) if t.startswith(above) and len(above) <= (len(t) if end is None else end) else 0
        if end is None:
            words = t[start:].strip()
            sources.append((i, words))
            return (f"{cite(code, sec, c)}, source id `{i}`: \"{words}\" (its text as the corpus holds it, with the parts appended "
                    f"to it, {w}, which the corpus does not mark apart)")
        words, labels = inline_parts(t[start:end].strip())
        words = words.strip()
        sources.append((i, words))
        out = f"{cite(code, sec, c)}, source id `{i}`: \"{words}\""
        return out + (f"; its parts {', '.join(cite(code, sec, c + (x,)) for x in labels)} are not shown" if labels else "")
    subs = list(dict.fromkeys(q[:len(c) + 1] for _i, q in members if len(q) > len(c)))
    lead = lead_in([text[i] for i, _q in members]) if len(subs) > 1 else ""
    words = lead[len(above):].strip() if lead.startswith(above) else ""
    return f"{cite(code, sec, c)}: " + (f"every part of it begins with \"{words}\"; " if words else "") + \
        f"its parts {', '.join(cite(code, sec, x) for x in subs)} are not shown"


def law_block(law: dict, served: list[dict] = (), provision: list[str] = ()) -> str:
    """The law, then each other law a rule composed into it serves (`served`), each under its source id, then
    the law's place in its provision (`provision`, the lines of `provision_lines`)."""
    out = (f"### The law (status: posted)\n\n{LAW_NOTE}\n\nSource id `{law['id']}`: the law's words, after its title line.\n\n"
           f"**{law['id']}** — {law.get('title', '')} ({law.get('source', '')})\n\n{law['text']}")
    if served:
        out += ("\n\n### The other laws the composed rules serve (status: posted)\n\nA rule composed into this law's verdict "
                "is written for these laws as well. Each is named by its source id, its words after its title line.")
        for l in served:
            out += (f"\n\nSource id `{l['id']}`:\n\n**{l['id']}** — {l.get('title', '')} ({l.get('source', '')})\n\n{l['text']}")
    if provision:
        out += "\n\n" + PROVISION_HEAD + "\n\n" + "\n".join(provision)
    return out


def definitions_block(rows: list[dict], applicable: list[dict]) -> str:
    """The resolution of the law's terms and the text of every posted definition that applies."""
    out = ["### Definitions (status: posted; resolved for this law's words by the operator's declared precedence)", "",
           "Each posted definition is named by its id in backticks (its source id).", ""]
    out.append("Terms of the law and the definition that applies:")
    for r in rows:
        if r.get("status") == "resolved":
            out.append(f"- \"{r['term']}\": {r['definition']}" + (f" (used split: \"{r['words']}\")" if r.get("match") == "split" else ""))
        elif r.get("status") == "ambiguous":
            out.append(f"- \"{r['term']}\": ambiguous between {', '.join(r['candidates'])}")
        else:
            out.append(f"- \"{r['term']}\": no applicable posted definition")
    if not rows:
        out.append("- none")
    out += ["", "Posted definitions that apply (each in full, including the definitions their own words use):", ""]
    for d in applicable:
        out.append(f"- `{d['id']}` ({d.get('source', '')}): {flat(d.get('text', ''))}")
    return "\n".join(out)


def conventions_block(onto) -> str:
    """Ontology sections 8 and 9 in full, each entry under a heading that names its id."""
    out = [f"### Corpus-wide conventions (status: approved ontology text, training split; sha256 {onto['sha256'][:16]})", "",
           CONVENTIONS_NAMING]
    entries = convention_entries(onto)
    for n in (8, 9):
        out += ["", onto["sections"][n].split("\n", 1)[0]]
        for _n, i, title, text in (e for e in entries if e[0] == n):
            out += ["", f"#### [{i}] {title}", "", text]
    return "\n".join(out)


def atoms_block(onto, core) -> str:
    """Ontology sections 1-7, the primitives (10) and the units (11), then the names Core's decoder accepts."""
    secs = onto["sections"]
    out = [f"### Table of atoms (status: approved ontology text, training split; sha256 {onto['sha256'][:16]})", "",
           "Each atom contract is the row of its table id, and is named by that id (the first cell of the row).", ""]
    out += [secs[n] for n in range(1, 8)]
    out.append(secs[10])
    out.append(secs[11])
    out += ["", "#### Names a formula uses (taken from Core's decoder)", "",
            "A formula names an atom `family.name` as `family_name`, and an attribute `a` of it as `family_name_a`. "
            "Boolean names (used as `{\"atom\": ...}`), by table id:", ""]
    by_id = {}
    for n in sorted(core["bool"]):
        by_id.setdefault(table_id(n, onto), []).append(n)
    for i in sorted(k for k in by_id if k):
        out.append(f"- `{i}`: " + ", ".join(f"`{n}`" + (f" [{', '.join(core['arg_sorts'][n])}]" if n in core["arg_sorts"] else "")
                                           for n in by_id[i]))
    out += ["", "Measured names (used as `{\"measure\": ...}`): " + ", ".join(f"`{m}`" for m in sorted(core["measures"])),
            "",
            "Argument sorts in brackets: t a road user, r a region, d a device, none a literal value. A name without "
            "brackets takes its entity first (a road user for `ru_`, `kin_`, `sig_`; a region for `st_`; a device for "
            "`dev_`; none for `env_`), then any literal values its attribute takes.",
            "",
            "Units a numeric literal is written in (`\"unit\"`): " + ", ".join(core["units"]) +
            " (section 11's m, s, m/s, m/s², deg, deg/s and 1/m in that order; its 1 is ratio or count).",
            "",
            "Kinds a region quantifier ranges over: " + ", ".join(core["kinds"]["region"]),
            "",
            "Kinds a device quantifier ranges over: " + ", ".join(core["kinds"]["device"])]
    return "\n".join(out)


def schema_block(text: str) -> str:
    return "```json\n" + text.strip() + "\n```"


def narrowing_key(n: dict) -> tuple[str, str, str]:
    from ..checks.gate import narrowing_key as key
    return key(n)


def disclosed_rule(rule: dict, record: dict) -> tuple[dict, dict]:
    """(rule, counts) S is shown of a node: the exported value under S_FIELDS, its narrowings the node
    record's followed by those of the rule value the record lacks (the coder's additions), one per gate
    narrowing key, each keeping its span, kind, category and abstraction only."""
    out = {k: json.loads(json.dumps(v)) for k, v in rule.items() if k in S_FIELDS}
    rec = [n for n in record.get("narrowings") or [] if isinstance(n, dict)]
    lean = [n for n in rule.get("narrowings") or [] if isinstance(n, dict)]
    seen, kept, added = set(), [], 0
    for k, n in enumerate(rec + lean):
        key = narrowing_key(n)
        if key in seen:
            continue
        seen.add(key)
        added += k >= len(rec)
        kept.append({f: n[f] for f in ("span", "kind", "category", "abstraction") if n.get(f) is not None})
    out["narrowings"] = kept
    return out, {"record": len(rec), "rule_value": len(lean), "rule_value_added": added, "shown": len(kept)}


def span_words(own: dict, span) -> tuple[str | None, str | None]:
    """(words, law id) of a span of a node: its text in the node's own segmentation (`own["segmentation"]`)
    and the first of the node's own laws (`own["law_texts"]`) whose text holds it wholly inside one part
    (`corpus.occurs_in_one_part`: across no part boundary and over no display mark); (words, None) when no
    law's text does, (None, None) when the segmentation has no text for the span."""
    words = {s.get("id"): s.get("text") for s in own.get("segmentation") or [] if isinstance(s, dict)}.get(span)
    if not isinstance(words, str) or not words.strip():
        return None, None
    return words, next((l for l, t in own.get("law_texts", {}).items()
                        if corpus.occurs_in_one_part(flat(t), flat(words))), None)


#: How a narrowing or a claim the rule itself declares is marked: no operator approved it.
DECLARED = "declared by the rule"


def approval(entry, approved: dict) -> str:
    """The marking of a narrowing that invokes an entry: its id and whether the operator approved it."""
    return f"invokes the entry `{entry}` (status: " + ("approved by the operator)" if entry in approved else "no approved entry)")


def narrowing_lines(rule: dict, own: dict, law_id: str, rid: str, approved: dict | None = None) -> tuple[list[str], list[dict]]:
    """(lines, defects) of a node's narrowings: each one's kind, its category or abstraction id, the words
    of its span (`span_words`), named by their law when it is not the law under review, and its approval:
    the entry it invokes with the operator's status (an abstraction's catalogue row), else DECLARED. A
    narrowing whose words are missing or are no law's of the node is a defect."""
    lines, defects = [], []
    for k, n in enumerate(rule.get("narrowings") or []):
        words, hit = span_words(own, n.get("span"))
        if hit is None:
            why = ("the span has no text in the node's segmentation" if words is None
                   else "the span's text is not in the text of the node's own laws")
            defects.append({"kind": "narrowing_not_shown", "rule": rid, "narrowing": k, "span": n.get("span"), "why": why})
            continue
        kind = str(n.get("kind", "reading"))
        extra = (f" (category {n['category']})" if n.get("category") else "") + (f" (abstraction `{n['abstraction']}`)"
                                                                                 if n.get("abstraction") else "")
        of = "" if hit == law_id else f" of {hit}"
        status = approval(n["abstraction"], approved or {}) if n.get("abstraction") else DECLARED
        lines.append(f"- {kind}{extra} on the words{of}: \"{flat(words)}\"; {status}")
    return lines or ["- none"], defects


STANDARDS_HEAD = ("Judgement standards the rule operationalizes (each the words of the standard, the ids that carry it and the "
                  f"parameters it reads; {DECLARED}):")


def standard_lines(own: dict, law_id: str, rid: str) -> tuple[list[str], list[dict]]:
    """(lines, defects) of the judgement standards a node's record operationalizes (`own["standards"]`: each
    one's span, the ids carrying it, the parameters it reads): the words of its span (`span_words`, named by
    their law when it is not the law under review), its ids and its parameter names. Nothing else of the
    claim is shown. A standard whose words are missing or are no law's of the node is a defect."""
    lines, defects = [], []
    for k, o in enumerate(own.get("standards") or []):
        words, hit = span_words(own, o.get("span"))
        if hit is None:
            why = ("the span has no text in the node's segmentation" if words is None
                   else "the span's text is not in the text of the node's own laws")
            defects.append({"kind": "standard_not_shown", "rule": rid, "standard": k, "span": o.get("span"), "why": why})
            continue
        of = "" if hit == law_id else f" of {hit}"
        lines.append(f"- on the words{of}: \"{flat(words)}\"; carried by {_listed([f'`{c}`' for c in o['concepts']])}; "
                     f"reads the parameters {_listed(o['params'])}")
    return (["", STANDARDS_HEAD] + lines) if lines else [], defects


def _scope_words(sid: str) -> str:
    if sid == "#lawful:every":
        return "every rule of the run's library"
    for pre, words in (("#lawful:class:", "the rules of the run's library whose subject binder's class names the aggregate `{}`"),
                       ("#lawful:as:", "the rules of the run's library whose subject binder's class names the aggregate `{}`, "
                                       "each read with that class not required of the road user")):
        if sid.startswith(pre):
            return words.format(sid[len(pre):])
    if sid.startswith("#lawful:purpose:"):
        return f"the rules of the run's library that declare the purpose `{sid[len('#lawful:purpose:'):]}`"
    if sid.startswith("#lawful:aspurpose:"):
        p, _sep, a = sid[len("#lawful:aspurpose:"):].partition(":")
        return (f"the rules of the run's library whose subject binder's class names the aggregate `{a}` and that declare the "
                f"purpose `{p}`, each read with that class not required of the road user")
    return sid


def selection_rule(sid: str) -> str:
    """Core's selection of a rule set's members and what its leaf means, in words."""
    if sid.startswith("#requiredBy:"):
        k = sid[len("#requiredBy:"):]
        return (f"the rules of the run's library that declare a case requiring {k} and are no surrogate, no permission, and use "
                f"no rule-set operator themselves or through a rule they compose; the leaf holds where a case of one of them "
                f"requiring {k} holds with the leaf's road user its subject and its other binders any other road users of the "
                f"scene, pairwise distinct; it is unknown where no rule declares such a case")
    return (f"{_scope_words(sid)} that is no surrogate and no permission, those that read `lawful` themselves included; the leaf "
            f"holds where the road user complies with every one of them engaged for it, its other binders any other road users "
            f"of the scene, pairwise distinct; a verdict that depends on itself stays unknown, and the leaf is unknown where "
            f"the scope holds no rule")


def rule_set_lines(rid: str, rule: dict, sets: dict) -> tuple[list[str], list[dict]]:
    """(lines, defects) of the rule sets a rule reads: each set's id, Core's selection rule and the members
    Core reported; a set leaf Core reported no members line for is a defect."""
    leaves = rule_set_leaves(rule)
    if not leaves:
        return [], []
    lines, defects = ["", "Rule sets this rule reads (Core selects each set's members from the run's library; each member is "
                          "shown in full under its own heading):"], []
    for sid in leaves:
        if sid not in sets:
            defects.append({"kind": "rule_set_unreported", "rule": rid, "set": sid})
            continue
        lines.append(f"- `{sid}`: {selection_rule(sid)}. Members: {_listed(sets[sid])}")
    extra = sorted(set(sets) - set(leaves))
    if extra:
        defects.append({"kind": "rule_set_unrendered", "rule": rid, "sets": extra})
    return lines, defects


def rated_nodes(entry: dict, deps: dict[str, list[str]], members: dict[str, list[tuple[str, str]]]) -> list[str]:
    """The shown nodes the law's verdict reads: the roots, and every shown node a rated node composes or
    whose rule set a rated node reads, in shown order. The others (a permission of the plan no such rule
    composes, and what only it composes) decide no verdict of the law: they are not rated."""
    rated, todo = set(entry["roots"]), list(entry["roots"])
    while todo:
        j = todo.pop()
        for i in entry["shown"]:
            if i not in rated and (i in deps.get(j, []) or any(reader == j for _sid, reader in members.get(i, []))):
                rated.add(i)
                todo.append(i)
    return [i for i in entry["shown"] if i in rated]


#: The line under a shown node the law's verdict does not read.
NOT_RATED = ("(not composed: not rated; no rule the law's verdict reads composes it, so it decides no verdict here, and its "
             "parts are neither shown nor indexed")


def role_lines(entry: dict, deps: dict[str, list[str]], members: dict[str, list[tuple[str, str]]]) -> dict[str, str]:
    """{node id: the line under its heading}: a root (the law's verdict joins its verdict), a node a rated
    rule composes or a member of a rule set a rated rule reads (its own verdict does not join the law's),
    or a node no rated rule composes (NOT_RATED); and whether it is a permission."""
    out = {}
    shown, rated = entry["shown"], rated_nodes(entry, deps, members)
    for i in shown:
        by = [j for j in rated if i in deps.get(j, [])]
        sets = [(sid, reader) for sid, reader in members.get(i, []) if reader in rated]
        if i in entry["roots"]:
            line = "(root: the law's verdict joins this rule's verdict"
        elif i not in rated:
            line = NOT_RATED
        else:
            reads = (["read by rule " + ", ".join(by) + " through a composition"] if by else []) + \
                [f"a member of rule set `{sid}` read by rule {reader}" for sid, reader in sets]
            line = ("(composed" if by else "(member") + ": not a root; " + "; ".join(reads) + "; its own verdict does not join the law's"
        out[i] = line + ("; a permission)" if i in entry["permissions"] else ")")
    return out


def _quote_terms(texts, applicable, terms):
    """The applicable definitions whose defined terms occur in the texts (the harness's matcher)."""
    from ..model import definitions as D
    found, joined = [], " \n ".join(t for t in texts if t)
    for d in applicable:
        ts = sorted(terms.get(d["id"], []))
        hit = [t for t, _how, _w in D.matches(joined, ts)] if ts else []
        if hit:
            found.append((d, hit))
    return found


def contract_row(i, onto):
    return onto["rows"][i] if i in onto["rows"] else \
        f"`{i}` (measure; unit {next(u for _m, (t, u) in onto['units'].items() if t == i)})"


def grounding_block(formulas, law, defs, onto, extra_def_ids=()) -> str:
    """The table rows of every name the formulas use and the posted definitions whose terms occur in the
    law's words, or whose ids an aggregate the formulas name carries."""
    atoms, measures, quantities, kinds = set(), set(), set(), set()
    for f in formulas:
        a, m, q, k = names_in(f)
        atoms |= a; measures |= m; quantities |= q; kinds |= k
    ids = []
    for n in sorted(atoms | measures | kinds):
        i = table_id(n, onto)
        if i and i not in ids:
            ids.append(i)
    for q in sorted(quantities):
        i = q.replace("_", ".", 1)
        if i in onto["rows"] and i not in ids:
            ids.append(i)
    unknown = sorted(n for n in atoms | measures | kinds if table_id(n, onto) is None)
    found = _quote_terms([law["text"]], defs["applicable"], defs["terms"])
    seen = {d["id"] for d, _ in found}
    for i in extra_def_ids:
        if i in defs["all"] and i not in seen:
            found.append((defs["all"][i], ["(named by an aggregate id the formula uses)"]))
            seen.add(i)
    out = ["#### Grounding retrieved for the rules (by the tool, from the table of atoms and the posted definitions)", ""]
    out.append("Atom contracts of every name the formula uses:")
    out += [f"  {contract_row(i, onto)}" for i in ids]
    if unknown:
        out.append("Names with no row in the table: " + ", ".join(f"`{n}`" for n in unknown))
    out.append("Posted definitions whose terms occur in the quoted words:")
    out += [f"  - `{d['id']}` (terms: {', '.join(t)}): {flat(d.get('text', ''))}" for d, t in found] or ["  - none"]
    return "\n".join(out)


def _aggregate_defs(ast):
    return sorted({m.group(1) for m in re.finditer(r'"(DEF-[A-Za-z0-9-]+)::', json.dumps(ast))})


def raw_constructs(text: str, rid: str) -> list[dict]:
    """A defect for a rendered rule that writes a construct as compact JSON (one this renderer does not know)."""
    lines = [l.strip() for l in text.split("\n") if '{"' in l]
    return [{"kind": "construct_rendered_as_json", "rule": rid, "lines": lines}] if lines else []


def rules_block(law, rules, own, roles, sets, defs, onto, *, rated=None, approved=None, plain=None, bodies=None, cnames=None):
    """(block, index, aliases, defects) of the shown rules, after RULES_HEAD and TIME_NOTE. Each rated rule
    (`rated`, all by default) under render_node (cases named by position, references rewritten across the
    rules, each concept's expanded body marked with its id, from `plain`, `bodies` and `cnames`), its role
    line, its narrowings with their approval (`approved`), the judgement standards its record
    operationalizes, the rule sets it reads; a rule not rated by its heading and role line only. Then the
    grounding for every formula of the rated rules. The index is [{"rule", "path"}] of every rendered path,
    the aliases `aliases` of every rated rule's rendered nodes."""
    names = case_names(rules)
    rated = [r.get("id") for r in rules] if rated is None else rated
    out, index, alias, defects, formulas = [RULES_HEAD, "", TIME_NOTE], [], [], [], []
    for rule in rules:
        rid = rule.get("id")
        if rid not in rated:
            out += ["", f"#### Rule {rid}", "", roles[rid]]
            continue
        text, idx, unresolved = render_node(rule, names, (plain or {}).get(rid), bodies, cnames)
        lines, bad = narrowing_lines(rule, own[rid], law["id"], rid, approved)
        std_lines, bad_std = standard_lines(own[rid], law["id"], rid)
        set_lines, bad_sets = rule_set_lines(rid, rule, sets.get(rid, {}))
        out += ["", f"#### Rule {rid}", "", roles[rid], "", "```text", text, "```", "",
                "Narrowings shown on the law's words (each one's kind, and the words of its span):"] + lines + std_lines + set_lines
        index += [{"rule": rid, "path": p} for p in idx]
        alias += aliases(rid, idx)
        defects += bad + bad_std + bad_sets + raw_constructs(text, rid) + \
            [{"kind": "case_reference_unresolved", "rule": rid, "target": t, "case": c} for t, c in unresolved]
        formulas += [rule["applicability"], rule["obligation"]] + [b["cls"] for b in rule.get("binders", [])]
        formulas += [f for c in rule.get("cases") or [] for f in (c.get("when"), c.get("shown")) if isinstance(f, dict)]
    shown = [r for r in rules if r.get("id") in rated]
    out += ["", grounding_block(formulas, law, defs, onto, sorted({d for r in shown for d in _aggregate_defs(r)}))]
    return "\n".join(out), index, alias, defects


def _status(entry):
    return "proposed" if entry.get("proposed") else "approved by the operator"


def shown_value(p: dict) -> str:
    """A parameter's value and unit as its line in the readings block shows them."""
    unit = p.get("unit", "")
    return f"{p['value']} {unit}" if unit else f"{p['value']}"


def declarations_read(rules, reading: dict) -> list[dict]:
    """The reading's declarations (assumptions, intentions, facts) the rules read, sorted by id: the reading's
    order is not part of the input."""
    read = {i for r in rules for k in ("assumptions", "intentions", "facts") for i in r.get(k) or []}
    return sorted((d for d in reading.get("declarations", []) or [] if d["id"] in read), key=lambda d: d["id"])


def _part(x, key):
    """A field of an operator entry or of its scope, whether the record gives it as a mapping or an object."""
    return x.get(key) if isinstance(x, dict) else getattr(x, key, None)


def operator_entries(laws: dict[str, str], sources: dict[str, str], path: Path | None = None) -> list[dict]:
    """[{id, status, text, law, source, quote, occurrence}] of the entries of the operator's record (`path`,
    the module's `PATH` by default) that the record's module finds to bear on the shown laws (`laws`, {law id:
    posted text}) on the shown sources (`sources`, {source id: posted text}), sorted by id; [] when the file
    is absent. RenderRefused `operator_readings_refused` when the module refuses the record or an entry."""
    from ..model import operator_readings as R
    path = Path(R.PATH if path is None else path)
    if not path.exists():
        return []
    try:
        got = R.entries_for(R.load(path), laws, sources)
    except R.Refused as e:
        raise RenderRefused("operator_readings_refused", f"{path.name}: {e}") from e
    out = []
    for e in got:
        scope = _part(e, "scope") or {}
        out.append({"id": str(_part(e, "id")), "status": str(_part(e, "status")), "text": str(_part(e, "text")),
                    "law": str(_part(scope, "law")), "source": str(_part(scope, "source")), "quote": str(_part(scope, "quote")),
                    "occurrence": _part(scope, "occurrence")})
    return sorted(out, key=lambda x: x["id"])


#: The status words of an operator entry, by its record status.
OPERATOR_STATUS = {"approved": "approved by the operator", "pending": "pending: a question the operator has not decided"}
OPERATOR_HEAD = ("Operator entries on the words of these laws (the operator's record of rulings and open readings, each "
                 "under its id and status: an approved entry is the operator's ruling on the quoted words; a pending "
                 "entry is an open question on them, its text the question and no answer):")


def operator_lines(entries: list[dict]) -> list[str]:
    """The lines of the operator entries: each under its id and status, then the words it is about (its law,
    its source, its quote and the quote's occurrence where given) and its text."""
    out = []
    for e in entries:
        occ = f" (occurrence {e['occurrence']})" if e.get("occurrence") is not None else ""
        what = "ruling" if e["status"] == "approved" else "question"
        out += [f"- `{e['id']}` (status: {OPERATOR_STATUS.get(e['status'], e['status'])})",
                f"  on the words of `{e['law']}` in source `{e['source']}`: \"{flat(e['quote'])}\"{occ}",
                f"  {what}: {flat(e['text'])}"]
    return out


def readings_block(rules, reading: dict, onto, entries: list[dict] = ()) -> tuple[str, list[dict], list[dict]]:
    """(block, params, defects) of what the rules' readings disclose, after READINGS_NOTE, each with its
    status (proposed, or approved by the operator): parameters (name, value, unit), declarations (id,
    meaning), aggregates (id, included, unresolved) and the approved abstractions the rules declare with
    their catalogue rows, each list sorted by name or id (the reading's order is not part of the input); then the
    operator entries (`entries`, `operator_lines`) when there are any. No
    convention, source or certificate. `params` is [{name, shown}] of every parameter line with a value,
    `shown` the value and unit as the line shows them."""
    s = json.dumps(rules)
    pnames = sorted(set(re.findall(r'"param": "([^"]+)"', s)))
    params = sorted((p for p in reading.get("params", []) if p["name"] in pnames), key=lambda p: p["name"])
    aggs = sorted((g for g in reading.get("aggregates", []) if f'"{g["id"]}"' in s), key=lambda g: g["id"])
    decl = declarations_read(rules, reading)
    out = ["### The rules' parameters, declarations, aggregates and approved abstractions", "", READINGS_NOTE, "",
           "Parameters the rules name:"]
    defects = []
    shown = [{"name": p["name"], "shown": shown_value(p)} for p in params]
    out += [f"- {p['name']} = {v['shown']} (status: {_status(p)})" for p, v in zip(params, shown)]
    out += [f"- {n} (no value in the reading)" for n in pnames if n not in {p['name'] for p in params}]
    if not pnames:
        out.append("- none")
    out += ["", "Declarations the rules read (assumptions, intentions, facts):"]
    out += [f"- {d['id']}: {d['meaning']} (status: {_status(d)})" for d in decl] or ["- none"]
    out += ["", "Aggregates the rules name:"]
    out += [f"- {g['id']}: included {g.get('included')}; unresolved {g.get('unresolved', [])} (status: admitted by the "
            "aggregate gate)" for g in aggs] or ["- none"]
    out += ["", "Approved abstractions the rules declare (partial coverage), each with its catalogue row:"]
    rows = catalogue_rows(onto)
    ids = sorted({a for r in rules for a in r.get("abstractions") or []})
    for a in ids:
        if a in rows:
            out.append(f"- `{a}`: {rows[a]}")
        else:
            out.append(f"- `{a}` (no row in the catalogue)")
            defects.append({"kind": "abstraction_not_in_catalogue", "abstraction": a})
    if not ids:
        out.append("- none")
    if entries:
        out += ["", OPERATOR_HEAD] + operator_lines(list(entries))
    return "\n".join(out), shown, defects


def source_rows(law, applicable, onto, served=(), parts=(), declarations=()):
    """[(source id, kind, text)] of every source S may cite, in order: the law, each other law a composed
    rule serves (`served`), each other part of its provision shown by its words (`parts`, [(law id, the
    words shown)]), each definition shown, each atom contract, each entry of sections 8 and 9, each
    catalogue row, each declaration shown (`declarations`, its meaning as the readings block shows it)."""
    out = [(law["id"], "law", law["text"])] + [(l["id"], "law", l["text"]) for l in served] + [(i, "law", w) for i, w in parts]
    out += [(d["id"], "definition", flat(d.get("text", ""))) for d in applicable]
    out += [(i, "atom", row) for i, row in onto["rows"].items()]
    out += [(i, "convention", text) for _n, i, _t, text in convention_entries(onto)]
    out += [(i, "convention", row) for i, row in catalogue_rows(onto).items()]
    out += [(d["id"], "declaration", str(d["meaning"])) for d in declarations]
    return out


def anchored_section(template: str) -> bool:
    """Whether `template` holds the anchored section: the lines `ANCHOR_BEGIN` and `ANCHOR_END` once
    each, the first before the second, and `{earlier}` between them and nowhere else."""
    lines = template.split("\n")
    if lines.count(ANCHOR_BEGIN) != 1 or lines.count(ANCHOR_END) != 1:
        return False
    a, b = lines.index(ANCHOR_BEGIN), lines.index(ANCHOR_END)
    inside = "\n".join(lines[a + 1:b])
    return a < b and inside.count("{" + EARLIER + "}") == 1 and template.count("{" + EARLIER + "}") == 1


def section_for(template: str, anchored: bool) -> str:
    """The template a render assembles: with the anchored section's marker lines removed when
    `anchored`, else with the whole section removed, marker lines included; a template without the
    section unchanged when not `anchored`, RenderRefused `render_defect` when `anchored`."""
    if not anchored_section(template):
        if anchored:
            raise RenderRefused("render_defect", "the template holds no anchored section")
        return template
    lines = template.split("\n")
    a, b = lines.index(ANCHOR_BEGIN), lines.index(ANCHOR_END)
    return "\n".join(lines[:a] + (lines[a + 1:b] if anchored else []) + lines[b + 1:])


def _placeholders(template: str) -> tuple[str, ...]:
    return BASE_PLACEHOLDERS + ((EARLIER,) if anchored_section(template) else ())


#: The placeholders of S's template as installed, each filled once: the anchored section's only where
#: the template holds it.
PLACEHOLDERS = _placeholders(TEMPLATE.read_text(encoding="utf-8")) if TEMPLATE.is_file() else BASE_PLACEHOLDERS


def anchoring_available(template: Path | None = None, schema: Path | None = None) -> bool:
    """Whether an anchored re-review can be asked: the template holds the anchored section and the
    output schema admits an answer's `withdrawn` list and an added condition's `id`."""
    try:
        text = Path(template or TEMPLATE).read_text(encoding="utf-8")
        sch = json.loads(Path(schema or SCHEMA).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return False
    extra = ((sch.get("$defs") or {}).get("extra") or {}).get("properties") or {}
    return anchored_section(text) and "withdrawn" in (sch.get("properties") or {}) and "id" in extra


def earlier_block(items: dict) -> str:
    """The earlier items as the anchored section shows them: one JSON object in a fenced block."""
    return "```json\n" + json.dumps(items, ensure_ascii=False, indent=1) + "\n```\n"


def assemble(template: str, blocks: dict) -> str:
    """The template with each placeholder replaced by its block, in one pass; RenderRefused when the template
    names a placeholder this module does not fill or one is left without a block."""
    filled = BASE_PLACEHOLDERS + (EARLIER,)
    names = re.findall(r"\{([a-z_]+)\}", template)
    unknown = [n for n in names if n not in filled]
    missing = [n for n in names if n not in blocks]
    if unknown or missing:
        raise RenderRefused("render_defect", f"template placeholders unknown {unknown}, unfilled {missing}")
    return re.sub(r"\{(" + "|".join(filled) + r")\}", lambda m: blocks[m.group(1)].rstrip("\n") + "\n", template)


# ---------------------------------------------------------------------------------------------
# The export: the gate's expression, and Core's rule-set members, printed by a Lean program
# ---------------------------------------------------------------------------------------------
#: The program after the registry: for every rule a target reaches (`RuleSet.dependencies`: what it
#: composes and the members of the rule sets it reads, transitively, over the registered rules with
#: their concepts expanded), the gate's expression, the rule before its concepts are expanded, and the
#: members of each rule set it reads; then the body of every concept whose body is a formula, before
#: expansion (what `concept_marks` aligns the expanded rules with).
EXPORT_MAIN = r'''open TrafficSpec Lean

def exportTargets : List String := @TARGETS@

def exportReached (lib : List Rule) : List Rule :=
  (exportTargets.filterMap fun i => lib.find? (·.id == i)).foldl
    (fun acc r => (RuleSet.dependencies lib r).foldl (fun a d => if a.any (·.id == d.id) then a else a ++ [d]) acc) []

def main : IO Unit := do
  let lib := allRules.map (Concept.expandRule allConcepts)
  for i in exportTargets do
    if !(allRules.any (·.id == i)) then IO.println s!"MISSING\t{i}"
  for x in exportReached lib do
    match allRules.find? (·.id == x.id) with
    | none => IO.println s!"MISSING\t{x.id}"
    | some r =>
      IO.println s!"RULEXJSON\t{r.id}\t{(Rule.toJson (Concept.expandRule allConcepts r)).compress}"
      IO.println s!"RULEJSON\t{r.id}\t{(Rule.toJson r).compress}"
      for φ in x.formulas.flatMap Formula.ruleSets do
        match RuleSet.idOf φ with
        | some sid => IO.println s!"RULESET\t{r.id}\t{sid}\t{String.intercalate "," ((RuleSet.membersOf lib φ).map (·.id))}"
        | none => pure ()
  for c in allConcepts do
    match c.body with
    | .formula φ => IO.println s!"CONCEPTBODY\t{c.id}\t{(Formula.toJson φ).compress}"
    | .quantity _ => pure ()
  IO.println "DONE"
'''


def program_text(registry: tuple[str, str], targets: list[str]) -> str:
    """The export program over a registry (`index_sync.registry_source`) for the target node ids."""
    imports, defs = registry
    lst = "[" + ", ".join(json.dumps(t) for t in targets) + "]"
    return imports + "import TrafficSpec.Core.Language.Export\n" + defs + EXPORT_MAIN.replace("@TARGETS@", lst)


def parse_export(text: str) -> dict:
    """{"rules": {id: rule value}, "sets": {rule id: {set id: [member ids]}}, "missing": [ids], "plain": {id:
    rule value before its concepts are expanded}, "concepts": {concept id: body before expansion}} of the
    program's output; RenderRefused `export_failed` unless it ends in DONE and every line is its own."""
    lines = text.rstrip("\n").split("\n")
    if not lines or lines[-1] != "DONE":
        raise RenderRefused("export_failed", "the export program did not finish (no DONE line): " + text[-400:])
    rules, sets, missing, plain, concepts = {}, {}, [], {}, {}
    for line in lines[:-1]:
        parts = line.split("\t")
        if parts[0] == "RULEXJSON" and len(parts) == 3 and parts[1] not in rules:
            rules[parts[1]] = json.loads(parts[2])
        elif parts[0] == "RULEJSON" and len(parts) == 3 and parts[1] not in plain:
            plain[parts[1]] = json.loads(parts[2])
        elif parts[0] == "CONCEPTBODY" and len(parts) == 3 and parts[1] not in concepts:
            concepts[parts[1]] = json.loads(parts[2])
        elif parts[0] == "RULESET" and len(parts) == 4:
            sets.setdefault(parts[1], {})[parts[2]] = [m for m in parts[3].split(",") if m]
        elif parts[0] == "MISSING" and len(parts) == 2:
            missing.append(parts[1])
        else:
            raise RenderRefused("export_failed", f"unexpected export line: {line[:120]}")
    return {"rules": rules, "sets": sets, "missing": missing, "plain": plain, "concepts": concepts}


def export(view, nodes: list[str], timeout: float = 900.0) -> dict:
    """The gate's export of every rule the nodes reach, with the members of the rule sets they read
    (`parse_export`'s value), from a Lean program run on the view's library over the run's accepted
    records (as a review program registers them); RenderRefused `export_failed` when it did not run."""
    from ..lean import index_sync, lean
    reg = index_sync.registry_source(sorted(view.all_nodes()), sorted(view.all_concepts()))
    with tempfile.TemporaryDirectory(prefix="s_export_") as t:
        prog = Path(t) / "s_export.lean"
        prog.write_text(program_text(reg, list(nodes)), encoding="utf-8")
        try:
            with lean.evaluation_lock(paths.LIBRARY):
                code, out = lean.lean_run(paths.LIBRARY, prog, timeout=timeout)
        except lean.LeanUnavailable as e:
            raise RenderRefused("export_failed", str(e)) from e
    if code != 0:
        raise RenderRefused("export_failed", f"lean --run exited {code}: {out[-400:]}")
    return parse_export(out)


# ---------------------------------------------------------------------------------------------
# The render
# ---------------------------------------------------------------------------------------------
def _laws(view) -> dict[str, dict]:
    from ..model import corpus
    p = Path(view.opts.laws)
    return {l.id: {"id": l.id, "title": l.title, "text": l.text, "source": l.source} for l in corpus.load_laws(p)} if p.exists() else {}


def _definitions(view, law_id: str) -> dict:
    """The rows of the law in the run's resolution table, the posted records that apply to it
    (`plan.definitions_for`), every posted record by id, and the defined terms of each record."""
    from ..model import corpus, definitions as D
    from . import plan
    law = next((l for l in corpus.load_laws(Path(view.opts.laws)) if l.id == law_id), None)
    defs = corpus.load_definitions(Path(view.opts.laws))
    terms = {}
    for c in D.extract(defs, D.load_precedence(D.precedence_path(view))):
        terms.setdefault(c.definition, set()).add(c.term)
    return {"rows": D.rows_for(view, law_id), "applicable": plan.definitions_for(view, [law]) if law else [],
            "all": {str(d.get("id")): d for d in defs}, "terms": terms}


def render(view, reading, ledger, law: str, base: dict | None = None, *, exporter=None, max_bytes: int | None = None,
           earlier: dict | None = None) -> Rendered:
    """S's input for `law` on `view` (the run, or a candidate's view with its library in force), its
    readings `reading` (a `Reading` or its data) and its plan in `ledger`. `base` (the run's context base)
    is not read: the render reads Core, the ontology and the corpus itself. `exporter(view, nodes)` stands
    in for `export` (tests); `max_bytes` for the reviewer's input bound (`s_review.INPUT_BYTES` when None); `earlier` the
    items of an earlier answer to assess again, with its `answer_sha` (module docstring). RenderRefused (module docstring)
    when no input may be sent."""
    from ..loop import permission_only, plan_closure
    from ..model.blueprint import Node, concepts_of
    laws = _laws(view)
    if law not in laws:
        raise RenderRefused("render_defect", f"{law} is not in the run's corpus")
    the_law = laws[law]
    if permission_only(view, law, ledger):
        raise RenderRefused("permission_exempt", f"{law}: every node of its plan is a permission: its exemption is the review's")
    onto = ontology(Path(view.opts.ontology))
    approved = approved_entries(onto)
    records = view.all_nodes()
    plan = list(ledger.entries[law].nodes)
    if not plan:
        raise RenderRefused("render_defect", f"{law}: its plan is empty", [{"kind": "plan_empty", "law": law}])
    closure = plan_closure(view, plan)
    roots = sorted(i for i in plan if not (records.get(i) or {}).get("permission"))
    missing = [i for i in closure if i not in records]
    if missing:
        raise RenderRefused("render_defect", f"{law}: closure nodes without a record: {missing}",
                            [{"kind": "record_missing", "node": i} for i in missing])
    got = (exporter or export)(view, closure)
    defects = [{"kind": "export_missing", "node": i} for i in got["missing"]]
    shown = roots + [i for i in closure if i not in roots] + sorted(i for i in got["rules"] if i not in closure)
    defects += [{"kind": "export_missing", "node": i} for i in shown if i not in got["rules"]]
    defects += [{"kind": "record_missing", "node": i} for i in shown if i not in records and i in got["rules"]]
    if defects:
        raise RenderRefused("render_defect", f"{law}: {defects[:4]}", defects)
    deps = {i: [str(c.get("rule")) for c in Node(records[i]).dependencies() if c.get("rule")] for i in shown}
    members: dict[str, list[tuple[str, str]]] = {}
    for reader, sets in sorted(got["sets"].items()):
        for sid, ms in sets.items():
            for m in ms:
                if (sid, reader) not in members.setdefault(m, []):
                    members[m].append((sid, reader))
    unexplained = [i for i in shown if i not in closure and not members.get(i) and not any(i in deps[j] for j in shown)]
    if unexplained:
        raise RenderRefused("render_defect", f"{law}: exported rules no shown rule composes or selects: {unexplained}",
                            [{"kind": "dependency_unexplained", "node": i} for i in unexplained])
    entry = {"roots": roots, "shown": shown, "permissions": [i for i in closure if (records.get(i) or {}).get("permission")]}
    disclosed = [disclosed_rule(got["rules"][i], records[i])[0] for i in shown]
    own = {}
    for r in disclosed:
        ls = list(dict.fromkeys(list(r.get("laws") or []) + list(records[r["id"]].get("law_refs") or [])))
        own[r["id"]] = {"segmentation": [{"id": x.get("id"), "text": x.get("text")} for x in records[r["id"]].get("segmentation") or []
                                         if isinstance(x, dict)],
                        "law_texts": {l: laws[l]["text"] for l in ls if l in laws},
                        "standards": [{"span": o.get("span"), "concepts": concepts_of(o), "params": list(o.get("params") or [])}
                                      for o in records[r["id"]].get("operationalizations") or [] if isinstance(o, dict)]}
    rated = rated_nodes(entry, deps, members)
    served = [laws[l] for l in dict.fromkeys(l for i in rated if i in closure for l in own[i]["law_texts"]) if l != law]
    data = reading.data if hasattr(reading, "data") else reading
    data = {k: data[k] for k in ("params", "aggregates", "declarations") if k in (data or {})}
    defs = _definitions(view, law)
    bodies = got.get("concepts") or {}
    cnames = {c.replace(".", "_"): c for c in list(view.all_concepts()) + list(bodies)}
    rules_blk, index, alias, bad1 = rules_block(the_law, disclosed, own, role_lines(entry, deps, members), got["sets"], defs, onto,
                                                rated=rated, approved=approved, plain=got.get("plain") or {}, bodies=bodies,
                                                cnames=cnames)
    provision, parts = provision_lines(the_law, laws, {l["id"] for l in served})
    rated_rules = [r for r in disclosed if r["id"] in rated]
    rows = source_rows(the_law, defs["applicable"], onto, served, parts, declarations_read(rated_rules, data))
    posted = {**{d["id"]: str(d.get("text", "")) for d in defs["applicable"]},
              **{i: laws[i]["text"] for i, k, _t in rows if k == "law" and i in laws}}
    entries = operator_entries({l["id"]: l["text"] for l in [the_law] + served}, posted)
    readings_blk, params, bad2 = readings_block(rated_rules, data, onto, entries)
    defects = bad1 + bad2
    if defects:
        raise RenderRefused("render_defect", f"{law}: {defects[:4]}", defects)
    blocks = {"law": law_block(the_law, served, provision), "definitions": definitions_block(defs["rows"], defs["applicable"]),
              "conventions": conventions_block(onto), "atoms": atoms_block(onto, core_names(CORE)), "rules": rules_blk,
              "readings": readings_blk, "output_schema": schema_block(SCHEMA.read_text(encoding="utf-8"))}
    template = TEMPLATE.read_text(encoding="utf-8")
    located = None
    if earlier is not None:
        from . import s_checks
        located = s_checks.locate_earlier(earlier, {"sources": {i: t for i, _k, t in rows}, "kinds": {i: k for i, k, _t in rows}})
        if not (located["obligations"] or located["rule_extra_conditions"]):
            located = None
    plain = assemble(section_for(template, False), blocks)
    prompt = plain if located is None else \
        assemble(section_for(template, True), {**blocks, EARLIER: earlier_block(s_checks.shown_items(located))})
    n = len(prompt.encode())
    if max_bytes is None:
        from .s_review import INPUT_BYTES as max_bytes
    limit = max_bytes
    if n > limit:
        raise RenderRefused("input_too_large", f"{law}: the prompt is {n} bytes, over {limit}", nbytes=n)
    context = {"sources": {i: text for i, _k, text in rows}, "kinds": {i: kind for i, kind, _t in rows}, "index": index,
               "aliases": alias, "params": params, "approved": approved,
               "operator_entries": {e["id"]: {k: e[k] for k in ("status", "text", "law", "quote")} for e in entries},
               "law_id": law, "version": f"{law}@{view.opts.run_id}",
               "closure": {"roots": roots, "nodes": sorted(shown), "permissions": entry["permissions"],
                           "sets": {r: dict(s) for r, s in sorted(got["sets"].items())}, "exempt": False}}
    read = {c for part in rule_parts(rules_blk).values() for c in concepts_read(part)}
    context["concepts"] = {c: sha(json.dumps(bodies[c], sort_keys=True, ensure_ascii=False))[:32] for c in sorted(read) if c in bodies}
    if located is not None:
        context["earlier"] = {**located, "answer_sha": earlier.get("answer_sha")}
    return Rendered(prompt, context, sha(prompt), n, [], rules_blk, sha(plain))


# ---------------------------------------------------------------------------------------------
# Changed rule parts: what a change of the library changed of the rules a review was shown
# ---------------------------------------------------------------------------------------------
#: The first step of every indexed path of a rule's formula trees.
PATH_ROOT = re.compile(r"^(?:bind\[\d+\]|app|obl|case\[\d+\])(?:\.|$)")
RULE_HEADING = re.compile(r"^#### Rule (\S+)$")
CONCEPT_MARK = re.compile(r"\[body of concept ([^\[\]]+)\]$")
SET_LINE = re.compile(r"^- `([^`]+)`: .*\. Members: (.*)$")


def rule_parts(rules: str) -> dict[str, dict]:
    """{rule id: {"head": [line], "tree": [(path, text)]}} of a rules block as `rules_block` writes it:
    under each `#### Rule <id>` heading, every line of the formula trees by its path and the rest of its
    line (the node's text and its concept mark), and every other non-empty line of the rule's section
    (its role line, header fields, binder names, narrowings, standards and rule sets read) as its head,
    in order. The grounding after the last rule belongs to no rule."""
    out: dict[str, dict] = {}
    cur = None
    for line in (rules or "").split("\n"):
        if line.startswith("#### "):
            m = RULE_HEADING.match(line)
            cur = out.setdefault(m.group(1), {"head": [], "tree": []}) if m else None
            continue
        s = line.strip()
        if cur is None or not s or s.startswith("```"):
            continue
        p, sep, text = s.partition("  ")
        if sep and PATH_ROOT.match(p):
            cur["tree"].append((p, text))
        else:
            cur["head"].append(s)
    return out


def subtrees(tree: list[tuple[str, str]]) -> dict[str, tuple]:
    """{path: its rendered subtree}: the lines of the path and of every path below it, each by its path
    relative to the path and its text."""
    return {p: tuple((q[len(p):], t) for q, t in tree if q == p or q.startswith(p + ".")) for p, _t in tree}


def concepts_read(part: dict) -> set[str]:
    """The concepts whose expanded body a rule's rendered trees mark (`concept_mark`)."""
    out = set()
    for _p, t in part.get("tree") or []:
        m = CONCEPT_MARK.search(t)
        if m:
            out |= {c.strip() for c in m.group(1).replace("body of concept ", "").split(";") if c.strip()}
    return out


def _sets_read(part: dict) -> dict[str, set[str]]:
    """{set id: member ids} of the rule sets a rule's head lists."""
    out = {}
    for h in part.get("head") or []:
        m = SET_LINE.match(h)
        if m:
            out[m.group(1)] = {x.strip() for x in m.group(2).split(",") if x.strip() and x.strip() != "none"}
    return out


def _mentions(text: str, rule: str) -> bool:
    r = re.escape(rule)
    return bool(re.search(rf"\brule {r} is\b|\bof rule {r} holds\b", text))


def changed_parts(old_rules: str, new_rules: str, old_ctx: dict | None = None, new_ctx: dict | None = None) -> dict[str, list[str]]:
    """{rule id: sorted paths} of the indexed paths of the rules block `new_rules` that a change of the
    library changed against the rules block `old_rules` of the same law (each with the context it was
    rendered with, `old_ctx` and `new_ctx`, when known). A path is changed when:
    - its rule is not in `old_rules`, or its rule's head differs (its role line, header fields, binder
      names, narrowings, standards or the rule sets it reads with their members): a head qualifies every
      part of its rule, so every path of the rule is changed;
    - the path is new, or its rendered subtree (`subtrees`: its line and every line below it, by relative
      path and text) differs: so every path above a changed line is changed too;
    - its rule reads a concept (`concepts_read`, in either block) whose body digest differs between the
      two contexts (`concepts`) or that only one context has: a concept is one meaning read wherever its
      rule reads it, and its marks show only where its expansion aligns with the rule as written, so
      every path of that rule is changed;
    - its subtree names a parameter (`param<name>`) whose shown value differs between the two contexts
      (`params`), or a declaration whose shown meaning differs (a source of kind declaration): the trees
      show the name, the readings block the value;
    - its subtree refers to a rule with a changed path or that left the block (`rule <id> is ...`, `case
      ... of rule <id> holds`), or to a rule set (`rule set <id>`) one of whose members is such a rule:
      the reference reads that rule's meaning. This is applied until nothing more changes.
    A path that left the block is no path of `new_rules`: the path above it is changed."""
    old, new = rule_parts(old_rules), rule_parts(new_rules)
    out = {r: set() for r in new}

    def every(r):
        out[r] |= {p for p, _t in new[r]["tree"]}
    for r, part in new.items():
        if r not in old or part["head"] != old[r]["head"]:
            every(r)
            continue
        was = subtrees(old[r]["tree"])
        out[r] |= {p for p, sig in subtrees(part["tree"]).items() if was.get(p) != sig}
    oc, nc = (old_ctx or {}).get("concepts"), (new_ctx or {}).get("concepts")
    if isinstance(oc, dict) and isinstance(nc, dict):
        moved = {c for c in set(oc) | set(nc) if oc.get(c) != nc.get(c)}
        for r, part in new.items():
            if moved & (concepts_read(part) | concepts_read(old.get(r) or {})):
                every(r)
    texts = {r: {p: " ".join(t for _q, t in sig) for p, sig in subtrees(part["tree"]).items()} for r, part in new.items()}
    if old_ctx is not None and new_ctx is not None:
        op = {p.get("name"): p.get("shown") for p in old_ctx.get("params") or [] if isinstance(p, dict)}
        np_ = {p.get("name"): p.get("shown") for p in new_ctx.get("params") or [] if isinstance(p, dict)}
        names = [f"param<{n}>" for n in set(op) | set(np_) if op.get(n) != np_.get(n)]

        def decl(c):
            return {i: t for i, t in (c.get("sources") or {}).items() if (c.get("kinds") or {}).get(i) == "declaration"}
        od, nd = decl(old_ctx), decl(new_ctx)
        pats = [re.compile(rf"\bdeclared (?:assumption|intention|fact) {re.escape(i)}\b") for i in set(od) | set(nd) if od.get(i) != nd.get(i)]
        for r in new:
            out[r] |= {p for p, t in texts[r].items() if any(n in t for n in names) or any(x.search(t) for x in pats)}
    while True:
        moved = {r for r in new if out[r]} | (set(old) - set(new))
        grew = False
        for r, part in new.items():
            sets = {sid for sid, ms in _sets_read(part).items() if ms & moved}
            got = {p for p, t in texts[r].items() if p not in out[r]
                   and (any(x != r and _mentions(t, x) for x in moved) or any(f"rule set {sid}:" in t for sid in sets))}
            if got:
                out[r] |= got
                grew = True
        if not grew:
            return {r: sorted(ps) for r, ps in out.items() if ps}
