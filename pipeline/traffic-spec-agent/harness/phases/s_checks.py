"""Checks of one answer of the rule reviewer S beyond its schema, the deterministic derivation of
findings and holes from its ratings, the disposition of the answer under the run's coverage policy,
and whether a new answer still covers the conditions an earlier answer's findings stood on. No model
is called here.

Reason: the harness, not the model, decides what an S answer establishes; these fixed rules turn a
rating into a finding or a hole and a set of them into a disposition, the same way for every law.

The context `ctx` is the `s_context` of the rendering of the call: `sources` ({source id: text},
every source a `quote_source` or `grounding_source` may name: the law, each definition, each atom
contract, each entry of ontology sections 8 and 9 and each catalogue row), `kinds` ({source id:
"law" | "definition" | "atom" | "convention"}, the kind of each source), `index` (every rendered
location, `{"rule": node id, "path": path}`), `approved` ({entry id: text}, the approved
abstractions and scope readings that may permit a minor deviation), `law_id`, `version` and
`closure` (the nodes rendered for the law; recorded with the review, not read here). The answer
given to `answer_problems`, `derive` and `covers` is assumed to validate against the output schema
(`check_answer` checks that first); these functions read it without raising on optional fields.

Quotes are located after normalisation (`norm`): Unicode NFC, typographic quote marks to straight
ones, markdown bold markers removed, every run of whitespace to one space; matching is otherwise
exact and case-sensitive. Occurrences are counted overlapping, the first being 1.

`check_answer(raw, status, ctx)` reads one received answer in a fixed order, each step only when
the one before found nothing: the response status must be `completed` and the answer at most
`MAX_ANSWER_BYTES` UTF-8 bytes (`response_problems`); the text must be one JSON object; it must
validate against the output schema; and `answer_problems` must find nothing. Any problem makes the
whole answer invalid; nothing of it is truncated or adopted.

`answer_problems` (an empty list means the answer is valid):
- every obligation id and every condition id is unique in one namespace for the whole answer, so an
  obligation and a condition never share an id;
- the context gives `kinds`, and every source an obligation, a condition or a law context is quoted
  from has a kind there;
- every quote is found in its named source, which must be a key of `sources`: an obligation's and a
  condition's `quote` in its `quote_source`, and an extra condition's `law_context.quote` in its
  `quote_source`. Each of these sources is of kind law or definition: S decomposes the law from its
  words, and a condition is quoted from the law or a shown definition. These quotes locate what they
  quote: one that occurs more than once in its source must give its `occurrence`, and a given
  `occurrence` must not exceed the number of matches. The non-empty `event_quote` and `quote` of an
  occasion and `anchor_quote` of an order are evidence, not identity: they are looked up in their
  condition's `quote_source`, so they come from the source of the conduct's own quote, and need no
  occurrence;
- every grounded term's `grounding` is found in its `grounding_source`, which must be a key of
  `sources`: a claimed source or quote that does not exist invalidates the answer. The kind of that
  source is not checked here: a grounding in a source that is not of kind definition or atom is a
  hole (`derive`), never a problem. A grounding is evidence and carries no occurrence, so a repeated
  one is no problem; an ungrounded or gap term's grounding is not checked;
- every location other than "missing" (of a condition, its occasion and order ratings, a
  combination and an extra condition), and every related location, is an entry of `index`;
- the answer has at most `MAX_CONDITIONS` conditions in all.
The quote of an `approved_abstraction` is not checked here: an unsupported one is a finding.

`derive` turns ratings into findings and holes. Each assessment (a condition's main rating, the
occasion and order ratings of a required conduct, an obligation's combination) is judged so:
- full_match: nothing;
- minor_deviation: supported only when its `approved_abstraction.section` is the id of an entry of
  `approved`, written exactly ("§8.1") or in the bracketed form of the prompt's entry heading
  ("[§8.1]"), and its quote, normalised and non-empty, is found in that same entry; there is no
  minimum quote length. A supported minor is listed in `minor_under_abstraction`. Any other minor (a
  section that is not approved, a section that is unknown or written in any other form, such as
  "8.1", "§ 8.1", " §8.1" or "§8.1 Operationalization", or a quote not in the section's entry, even
  when it is found in another approved entry) is a finding of kind `unsupported_minor`;
- major_deviation: a finding. For a condition, kind `missing_condition` when its location is
  "missing", else `deviation`; for a combination, `combination`; for an occasion or order rating,
  `occasion` or `order` (its location may be "missing"). A main or combination major that names a
  location and `distinction_changed: none` is an unapproved difference that changes no distinction,
  and is a finding of kind `unsupported_minor`; a major whose location is "missing" keeps its kind
  whatever distinction it names, since a missing condition is never without effect;
- cannot_rate: a hole.
Every term of a condition that is ungrounded or a gap is a hole of its own, whatever the rating:
a full or supported minor match over such a term is never clear, and a finding on the same
condition is kept beside the hole. A term marked grounded whose `grounding_source` is not of kind
definition or atom (the law's own words, a convention, or a source without a kind) is treated as
ungrounded: a hole of kind `ungrounded` located at its condition, whose reason names that source.
For a required conduct whose main rating is a major deviation located "missing", the occasion and
order ratings give no finding and no hole; they are attached to the `missing_condition` finding as
evidence. Otherwise they are judged as above and a deviation of time or order enters only them.
An extra condition whose `distinction_changed` is not `none` is a finding of kind `added_condition`
located at its location, with the law context's quote and source, or null for both when the law
context is null; one with `none` is listed in `extra_none`. No finding is merged with another: an
occasion finding and an added condition at the same location are both kept. `assessed` counts the
judged assessments rated other than cannot_rate.

Every finding carries `kind`, `item` (condition, occasion, order, combination or extra), `location`,
`related_locations`, `law_quote`, `quote_source`, `obligation`, `condition` (null where none
applies), `distinction_changed` (`none` for an unsupported minor that names none, `time_or_order`
for an occasion or order), `reading_dependent` (true when the assessment gives a
`rating_under_proposed_reading` whose rating differs from the main rating; that conditional rating
never changes the outcome and is attached as `proposed_reading`), `reason`, `target`, `at` and
`key`. The law quote of a condition finding is its quote, of a combination its obligation's quote,
of an occasion finding the occasion's `event_quote` (else the condition's quote), of an order
finding the order's `anchor_quote` (else the condition's quote); the source is the condition's or
obligation's. `target` is what the finding stands on in the law's decomposition: `{"of":
"condition" | "obligation", "kind": the condition's kind or null, "quote", "quote_source"}` with
the condition's or obligation's own quote, null for an added condition. Every hole carries `kind`
(cannot_rate, ungrounded or gap), `item` (condition, occasion, order, combination or term),
`obligation`, `condition`, `law_quote`, `quote_source`, `location`, `related_locations`, `reason`,
`term` for a term hole, `at` and `key`.

Identity. `at` is where the harness located the quote a finding or hole stands on: `[source id,
start, end]`, the character span of the quote's chosen occurrence in the normalised source text,
or null where there is none (an added condition without law context). The quote is the
condition's own for a condition, occasion, order or term item, the obligation's for a
combination, the law context's for an added condition. `key` is the SHA-256 of a canonical JSON
of fields the harness bound, never of a model's ids, reasons or array positions:
- a finding: the law id, its kind, its item, the condition's kind (null for a combination or an
  added condition), `at`, and its rule location (`[rule, path]` or "missing");
- a hole: the law id, its kind, its item, the condition's kind, `at`, and for a term hole the
  term's words, normalised and case-folded. A hole's key names no rule location: a hole is a part
  of the law's words left unassessed, and keeps its identity when the rules that express it change.
Within one answer a key that repeats an earlier one is suffixed `#2`, `#3`, ... in answer order, so
keys are unique in an answer and a second hole on the same words is a new key.

`disposition(problems, derived, policy)`, the policy being the run's coverage policy:
- `s_failed` when there are problems (or nothing was derived);
- else `s_finding` when there is a finding;
- else `s_clear` when there is no hole;
- else, under `strict`, `s_incomplete`;
- else, under `bounded`, `s_conditional` when every hole is bounded (of kind cannot_rate or
  ungrounded, located: `at` given, and explained: a non-empty reason) and at least one assessment
  was rated other than cannot_rate; otherwise `s_incomplete`. A gap term is never bounded: it is a
  vocabulary gap for the operator.
An answer that is invalid, a call that failed and an input too large to send never reach a bounded
outcome: the first two are `s_failed`, the last is `s_incomplete` given by the stage without a call.
`not_applicable_permission` is given by the stage to a law whose every node is a permission, never
by `disposition`.

`covers(old_row, new_answer, ctx)` decides whether a new valid answer still assesses what every
finding of an earlier review stood on. It reads `old_row["findings"]` (the findings `derive` gave,
with their `target` and `at`) and, when given, `old_row["law_id"]`, which must be the context's.
The old findings' distinct targets (a target together with the span its quote was located at, so
two conditions quoting the same words at two places are two) are paired one to one with the new
answer's conditions and obligations: a condition pairs with a condition of the same kind whose
located quote contains the entire old interval in the same source; an obligation pairs so with
an obligation. A repeated quote must be the same occurrence. The narrowest containing interval
is preferred, then old and new order; a new target is used only once. Word overlap cannot show
coverage: it can lose the very qualifier the old finding identified.
An old finding is covered when its target is paired and the partner is assessed: for a condition
item its main rating, for an occasion or order item that rating of the partner, for a combination
the partner obligation's combination, rated other than cannot_rate. An added condition stands on
the rules, not on the law's decomposition, and is covered without a partner: the new answer lists
the rules' extra conditions afresh. A finding with no `target` cannot be paired and is uncovered.
The result is true only when every old finding is covered, and lists the uncovered keys.
"""
from __future__ import annotations

import hashlib
import json
import re
import unicodedata
from collections import Counter
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

#: The output schema S is shown and its answer is validated against, one file for both.
SCHEMA_PATH = Path(__file__).resolve().parent / "review_schemas" / "s_review.schema.json"
#: At most this many conditions in one answer; the schema alone admits obligations × conditions more.
MAX_CONDITIONS = 400
#: At most this many UTF-8 bytes in one received answer.
MAX_ANSWER_BYTES = 131072
#: The response status of an answer that may be read.
COMPLETED = "completed"
#: The kinds of source an obligation, a condition or a law context may be quoted from.
QUOTE_KINDS = ("law", "definition")
#: The kinds of source a grounded term may be grounded in.
GROUNDING_KINDS = ("definition", "atom")
QUOTE_MARKS = str.maketrans({"“": '"', "”": '"', "„": '"', "‟": '"', "″": '"',
                             "‘": "'", "’": "'", "‚": "'", "‛": "'", "′": "'"})
POLICIES = ("strict", "bounded")
#: The hole kinds a bounded policy may leave open.
BOUNDED_HOLES = ("cannot_rate", "ungrounded")
FINDING_KINDS = ("deviation", "missing_condition", "unsupported_minor", "combination", "added_condition",
                 "occasion", "order")
DISPOSITIONS = ("s_clear", "s_conditional", "s_incomplete", "s_finding", "s_failed", "not_applicable_permission")
#: The dispositions that are a review credential.
CERTIFIED = ("s_clear", "s_conditional", "not_applicable_permission")


def norm(text):
    return re.sub(r"\s+", " ", unicodedata.normalize("NFC", str(text)).translate(QUOTE_MARKS).replace("**", "")).strip()


def _starts(hay, needle):
    """Start offsets of every occurrence of `needle` in `hay`, both normalised, overlapping ones included."""
    h, n = norm(hay), norm(needle)
    if not n:
        return []
    out, i = [], h.find(n)
    while i >= 0:
        out.append(i)
        i = h.find(n, i + 1)
    return out


def count(hay, needle):
    """Occurrences of `needle` in `hay`, both normalised, overlapping ones included."""
    return len(_starts(hay, needle))


def span(ctx, src, quote, occurrence=None):
    """[src, start, end] of the quote's occurrence (the first when none is given) in the normalised
    text of source `src`, or None when the source is not shown or the occurrence is not there."""
    sources = ctx.get("sources", {})
    if not isinstance(src, str) or src not in sources or not isinstance(quote, str):
        return None
    starts, k = _starts(sources[src], quote), occurrence if isinstance(occurrence, int) else 1
    if k < 1 or k > len(starts):
        return None
    return [src, starts[k - 1], starts[k - 1] + len(norm(quote))]


def _sha(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode("utf-8")).hexdigest()


def _loc_key(loc):
    return (loc.get("rule"), loc.get("path")) if isinstance(loc, dict) else None


def _loc_id(loc):
    return "missing" if loc == "missing" else list(_loc_key(loc)) if isinstance(loc, dict) else None


def _index(ctx):
    return {_loc_key(e) for e in ctx.get("index", [])}


def _conditions(answer):
    for i, ob in enumerate(answer.get("obligations", [])):
        for j, c in enumerate(ob.get("conditions", [])):
            yield i, ob, j, c


# ---------------------------------------------------------------------------------------------
# Whole-answer checks
# ---------------------------------------------------------------------------------------------
def response_problems(raw, status):
    """The problems of a received answer before it is read: a status other than `completed`, an
    answer over MAX_ANSWER_BYTES UTF-8 bytes; [] = none."""
    out = []
    if status != COMPLETED:
        out.append(f"the response status is {status!r}, not {COMPLETED!r}")
    size = len(raw) if isinstance(raw, (bytes, bytearray)) else len(str(raw or "").encode("utf-8"))
    if size > MAX_ANSWER_BYTES:
        out.append(f"the answer is {size} bytes, over the {MAX_ANSWER_BYTES}-byte cap")
    return out


@lru_cache(maxsize=1)
def schema():
    return json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))


@lru_cache(maxsize=1)
def _validator():
    from jsonschema import Draft202012Validator
    return Draft202012Validator(schema())


def schema_problems(answer):
    """Every place the answer departs from the output schema, by path; [] = valid."""
    errs = sorted(_validator().iter_errors(answer), key=lambda e: [str(p) for p in e.absolute_path])
    return [f"{'/'.join(map(str, e.absolute_path)) or '(answer)'}: {e.message[:300]}" for e in errs]


def check_answer(raw, status, ctx):
    """(answer, problems) of one received answer (module docstring): the parsed answer only when no
    step found a problem, else None."""
    out = response_problems(raw, status)
    if out:
        return None, out
    try:
        answer = json.loads(raw.decode("utf-8") if isinstance(raw, (bytes, bytearray)) else raw)
    except (ValueError, TypeError, UnicodeDecodeError) as e:
        return None, [f"the answer is not JSON: {str(e)[:200]}"]
    if not isinstance(answer, dict):
        return None, ["the answer is not one JSON object"]
    out = schema_problems(answer)
    if out:
        return None, out
    out = answer_problems(answer, ctx)
    return (None if out else answer), out


def answer_problems(answer, ctx):
    """Every problem of a schema-valid answer beyond the schema (module docstring); [] = valid."""
    out, sources, index, seen = [], ctx.get("sources", {}), _index(ctx), {}
    kinds = ctx.get("kinds")
    if not isinstance(kinds, dict):
        out.append("the context gives no source kinds")
        kinds = None

    def quote(where, q, src, occ=None, locates=False, allowed=None):
        if src not in sources:
            out.append(f"{where}: source {src!r} is not shown")
            return
        if allowed is not None and kinds is not None and kinds.get(src) not in allowed:
            out.append(f"{where}: source {src!r} is of kind {kinds.get(src)!r}, not {' or '.join(allowed)}")
        k = count(sources[src], q)
        if k == 0:
            out.append(f"{where}: quote not found in {src!r}")
        elif occ is not None and occ > k:
            out.append(f"{where}: occurrence {occ} but the quote occurs {k} time(s) in {src!r}")
        elif occ is None and locates and k > 1:
            out.append(f"{where}: the quote occurs {k} times in {src!r} and gives no occurrence")

    def loc(where, a):
        if not isinstance(a, dict):
            return
        if a.get("location") != "missing" and _loc_key(a.get("location")) not in index:
            out.append(f"{where}.location {a.get('location')!r} is not a rendered location")
        for r, rl in enumerate(a.get("related_locations", [])):
            if _loc_key(rl) not in index:
                out.append(f"{where}.related_locations[{r}] {rl!r} is not a rendered location")

    def uid(where, i):
        if i in seen:
            out.append(f"{where}.id {i!r} repeats {seen[i]}")
        else:
            seen[i] = where

    for i, ob in enumerate(answer.get("obligations", [])):
        w = f"obligations[{i}]"
        uid(w, ob.get("id"))
        quote(f"{w}.quote", ob.get("quote", ""), ob.get("quote_source"), ob.get("occurrence"), True, QUOTE_KINDS)
        loc(f"{w}.combination", ob.get("combination"))
    n = 0
    for i, ob, j, c in _conditions(answer):
        n, w = n + 1, f"obligations[{i}].conditions[{j}]"
        uid(w, c.get("id"))
        src = c.get("quote_source")
        quote(f"{w}.quote", c.get("quote", ""), src, c.get("occurrence"), True, QUOTE_KINDS)
        for t, term in enumerate(c.get("terms", [])):
            if term.get("status") == "grounded":
                quote(f"{w}.terms[{t}].grounding", term.get("grounding", ""), term.get("grounding_source"))
        oc, od = c.get("occasion") or {}, c.get("order") or {}
        for key, q in (("occasion.event_quote", oc.get("event_quote")), ("occasion.quote", oc.get("quote")),
                       ("order.anchor_quote", od.get("anchor_quote"))):
            if q:
                quote(f"{w}.{key}", q, src)
        loc(w, c)
        loc(f"{w}.occasion_rating", c.get("occasion_rating"))
        loc(f"{w}.order_rating", c.get("order_rating"))
    for x, e in enumerate(answer.get("rule_extra_conditions", [])):
        w = f"rule_extra_conditions[{x}]"
        loc(w, e)
        lc = e.get("law_context")
        if isinstance(lc, dict):
            quote(f"{w}.law_context.quote", lc.get("quote", ""), lc.get("quote_source"), lc.get("occurrence"), True,
                  QUOTE_KINDS)
    if n > MAX_CONDITIONS:
        out.append(f"{n} conditions; at most {MAX_CONDITIONS} are allowed")
    return out


# ---------------------------------------------------------------------------------------------
# Ratings to findings and holes
# ---------------------------------------------------------------------------------------------
def approved_entry(aa, ctx):
    """The id of the approved entry that supports this approved_abstraction, or None: its `section` must be
    the id of an entry of `approved`, exactly or in brackets ("[§8.1]"), and its quote must be found in that
    same entry."""
    if not isinstance(aa, dict):
        return None
    approved, sec = ctx.get("approved", {}), aa.get("section")
    if isinstance(sec, str) and sec[:1] == "[" and sec[-1:] == "]":
        sec = sec[1:-1]
    if not isinstance(sec, str) or sec not in approved:
        return None
    return sec if count(approved[sec], aa.get("quote", "")) else None


def _reading(a):
    p = a.get("rating_under_proposed_reading")
    return p if isinstance(p, dict) and p.get("rating") != a.get("rating") else None


def _judge(a, item, major_kind, base, ctx, d):
    """Judge one assessment; `base` = obligation, condition, law_quote, quote_source, target, at.
    Returns the finding it gives, or None."""
    rating, location = a.get("rating"), a.get("location")
    where = dict(base, item=item, location=location, related_locations=a.get("related_locations", []))
    where.pop("target")
    if rating != "cannot_rate":
        d["assessed"] += 1
    if rating == "full_match":
        return None
    if rating == "cannot_rate":
        d["holes"].append(dict(where, kind="cannot_rate", reason=a.get("cannot_rate_reason", a.get("reason"))))
        return None
    fixed = "time_or_order" if item in ("occasion", "order") else None
    if rating == "minor_deviation":
        entry = approved_entry(a.get("approved_abstraction"), ctx)
        if entry is not None:
            d["minor_under_abstraction"].append(dict(where, approved=entry, quote=a["approved_abstraction"]["quote"]))
            return None
        kind, dist = "unsupported_minor", fixed or a.get("distinction_changed", "none")
    else:
        dist = fixed or a.get("distinction_changed")
        kind = major_kind
        if item == "condition" and location == "missing":
            kind = "missing_condition"
        elif item in ("condition", "combination") and location != "missing" and dist == "none":
            kind = "unsupported_minor"
    p = _reading(a)
    f = {"kind": kind, "item": item, "location": location, "related_locations": a.get("related_locations", []),
         "law_quote": base["law_quote"], "quote_source": base["quote_source"], "obligation": base["obligation"],
         "condition": base["condition"], "distinction_changed": dist, "reading_dependent": p is not None,
         "reason": a.get("reason"), "target": base["target"], "at": base["at"]}
    if p is not None:
        f["proposed_reading"] = p
    d["findings"].append(f)
    return f


def _finding_identity(f, law):
    t = f.get("target") or {}
    return {"law": law, "kind": f["kind"], "item": f["item"], "condition_kind": t.get("kind"), "at": f.get("at"),
            "location": _loc_id(f.get("location"))}


def _hole_identity(h, law, condition_kind):
    term = h.get("term")
    return {"law": law, "hole": h["kind"], "item": h["item"], "condition_kind": condition_kind, "at": h.get("at"),
            "term": norm(term).casefold() if isinstance(term, str) else None}


def _keyed(rows, identity):
    seen = {}
    for r in rows:
        k = _sha(identity(r))
        seen[k] = seen.get(k, 0) + 1
        r["key"] = k if seen[k] == 1 else f"{k}#{seen[k]}"


def derive(answer, ctx):
    """{"findings", "holes", "minor_under_abstraction", "extra_none", "assessed"} of a valid answer
    (module docstring)."""
    d = {"findings": [], "holes": [], "minor_under_abstraction": [], "extra_none": [], "assessed": 0}
    kinds = ctx.get("kinds") if isinstance(ctx.get("kinds"), dict) else {}
    law = ctx.get("law_id")
    hole_kind = {}
    for ob in answer.get("obligations", []):
        ob_target = {"of": "obligation", "kind": None, "quote": ob.get("quote"), "quote_source": ob.get("quote_source")}
        ob_at = span(ctx, ob.get("quote_source"), ob.get("quote"), ob.get("occurrence"))
        for c in ob.get("conditions", []):
            target = {"of": "condition", "kind": c.get("kind"), "quote": c.get("quote"), "quote_source": c.get("quote_source")}
            at = span(ctx, c.get("quote_source"), c.get("quote"), c.get("occurrence"))
            base = {"obligation": ob.get("id"), "condition": c.get("id"), "law_quote": c.get("quote"),
                    "quote_source": c.get("quote_source"), "target": target, "at": at}
            n_holes = len(d["holes"])
            main = _judge(c, "condition", "deviation", base, ctx, d)
            for t in c.get("terms", []):
                hole = dict(base, item="term", term=t.get("term"), location=c.get("location"), related_locations=[])
                hole.pop("target")
                src = t.get("grounding_source")
                if t.get("status") != "grounded":
                    d["holes"].append(dict(hole, kind=t.get("status"),
                                           reason=f"the term {t.get('term')!r} is {t.get('status')}"))
                elif kinds.get(src) not in GROUNDING_KINDS:
                    d["holes"].append(dict(hole, kind="ungrounded",
                                           reason=f"the term {t.get('term')!r} is grounded in {src!r}, a source of kind "
                                                  f"{kinds.get(src)!r}, not a definition or an atom contract"))
            if c.get("kind") == "required_conduct":
                subs = (("occasion", c.get("occasion_rating"), (c.get("occasion") or {}).get("event_quote")),
                        ("order", c.get("order_rating"), (c.get("order") or {}).get("anchor_quote")))
                if main is not None and main["kind"] == "missing_condition":
                    main["attached"] = {"occasion": c.get("occasion"), "occasion_rating": c.get("occasion_rating"),
                                        "order": c.get("order"), "order_rating": c.get("order_rating")}
                else:
                    for item, a, q in subs:
                        if isinstance(a, dict):
                            _judge(a, item, item, dict(base, law_quote=q or c.get("quote")), ctx, d)
            for h in d["holes"][n_holes:]:
                hole_kind[id(h)] = c.get("kind")
        comb = ob.get("combination")
        if isinstance(comb, dict):
            _judge(comb, "combination", "combination",
                   {"obligation": ob.get("id"), "condition": None, "law_quote": ob.get("quote"),
                    "quote_source": ob.get("quote_source"), "target": ob_target, "at": ob_at}, ctx, d)
    for e in answer.get("rule_extra_conditions", []):
        lc = e.get("law_context") if isinstance(e.get("law_context"), dict) else None
        row = {"location": e.get("location"), "related_locations": e.get("related_locations", []),
               "law_quote": lc and lc.get("quote"), "quote_source": lc and lc.get("quote_source"),
               "effect": e.get("effect"), "reason": e.get("reason")}
        if e.get("distinction_changed") == "none":
            d["extra_none"].append(row)
        else:
            at = span(ctx, lc.get("quote_source"), lc.get("quote"), lc.get("occurrence")) if lc else None
            d["findings"].append(dict(row, kind="added_condition", item="extra", obligation=None, condition=None,
                                      distinction_changed=e.get("distinction_changed"), reading_dependent=False,
                                      target=None, at=at))
    _keyed(d["findings"], lambda f: _finding_identity(f, law))
    _keyed(d["holes"], lambda h: _hole_identity(h, law, hole_kind.get(id(h))))
    return d


def bounded_hole(h):
    """True for a hole a bounded policy may leave open: of kind cannot_rate or ungrounded, located and
    explained."""
    return h.get("kind") in BOUNDED_HOLES and h.get("at") is not None and isinstance(h.get("reason"), str) \
        and bool(h["reason"].strip())


def disposition(problems, derived, policy="strict"):
    """s_failed, s_finding, s_clear, s_incomplete or s_conditional of one answer under the coverage
    `policy` (module docstring)."""
    if policy not in POLICIES:
        raise ValueError(f"unknown coverage policy {policy!r}; the policies are {', '.join(POLICIES)}")
    if problems or derived is None:
        return "s_failed"
    if derived["findings"]:
        return "s_finding"
    if not derived["holes"]:
        return "s_clear"
    if policy == "bounded" and derived.get("assessed", 0) > 0 and all(bounded_hole(h) for h in derived["holes"]):
        return "s_conditional"
    return "s_incomplete"


# ---------------------------------------------------------------------------------------------
# Coverage of earlier findings by a new answer
# ---------------------------------------------------------------------------------------------
def finding_changes(old_row, new_row):
    """(new finding keys, resolved finding keys), matched one to one by harness-bound identity.

    Reasons, model ids and answer order cannot create progress. Multiplicity is retained: removing
    two findings and introducing one is a regression, even though the total decreased. A legacy
    finding without a key is compared conservatively by its complete content.
    """
    def keys(row):
        return Counter(str(f.get("key") or _sha(f)) for f in ((row or {}).get("findings") or []))
    before, after = keys(old_row), keys(new_row)
    return sorted((after - before).elements()), sorted((before - after).elements())


@dataclass(frozen=True)
class Coverage:
    """Whether every old finding is covered (its truth value), the keys of those that are not, and
    for each covered key the new answer's partner (`{"of", "obligation", "condition"}` ids)."""
    covered: bool
    uncovered: tuple = ()
    partners: dict = field(default_factory=dict)

    def __bool__(self):
        return self.covered


def _target_id(f):
    """What a finding stands on: its target and the span the harness located its quote at, so two
    conditions quoting the same words at different places are two targets."""
    t, at = f.get("target"), f.get("at")
    return (t.get("of"), t.get("kind"), t.get("quote_source"), norm(t.get("quote") or ""),
            tuple(at) if isinstance(at, list) else None)


def _rated(a):
    return isinstance(a, dict) and a.get("rating") not in (None, "cannot_rate")


def covers(old_row, new_answer, ctx):
    """Coverage of the findings of `old_row` by the valid answer `new_answer` (module docstring)."""
    law = old_row.get("law_id")
    if law is not None and law != ctx.get("law_id"):
        raise ValueError(f"the earlier review is of {law!r}, the context of {ctx.get('law_id')!r}")
    findings = list(old_row.get("findings") or [])
    targets = []
    for f in findings:
        if isinstance(f.get("target"), dict) and _target_id(f) not in targets:
            targets.append(_target_id(f))
    new = [("condition", ob, c) for _i, ob, _j, c in _conditions(new_answer)] + \
          [("obligation", ob, None) for ob in new_answer.get("obligations", [])]
    cand = []
    for i, (of, kind, src, quote, at) in enumerate(targets):
        if (at is None or len(at) != 3 or at[0] != src or src not in ctx.get("sources", {})
                or not all(type(n) is int for n in at[1:]) or not 0 <= at[1] < at[2]
                or norm(ctx["sources"][src])[at[1]:at[2]] != quote):
            continue
        for j, (nof, ob, c) in enumerate(new):
            x = c if nof == "condition" else ob
            if nof != of or x.get("quote_source") != src or (of == "condition" and x.get("kind") != kind):
                continue
            located = span(ctx, src, x.get("quote"), x.get("occurrence"))
            if located is not None and located[1] <= at[1] and at[2] <= located[2]:
                cand.append((located[2] - located[1], i, j))
    partner, used = {}, set()
    for _length, i, j in sorted(cand):
        if targets[i] not in partner and j not in used:
            partner[targets[i]] = new[j]
            used.add(j)
    uncovered, partners = [], {}
    for f in findings:
        key, t = f.get("key"), f.get("target")
        if f.get("kind") == "added_condition" and t is None:
            continue
        p = partner.get(_target_id(f)) if isinstance(t, dict) else None
        if p is None:
            uncovered.append(key)
            continue
        of, ob, c = p
        item = f.get("item")
        a = ob.get("combination") if of == "obligation" else c.get(f"{item}_rating") if item in ("occasion", "order") else c
        if not _rated(a):
            uncovered.append(key)
            continue
        partners[key] = {"of": of, "obligation": ob.get("id"), "condition": c.get("id") if c else None}
    return Coverage(not uncovered, tuple(uncovered), partners)
