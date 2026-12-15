"""Checks of one answer of the rule reviewer S beyond its schema, the deterministic derivation of
findings, notes and holes from its ratings, the disposition of the answer under the run's coverage
policy, and whether a new answer still covers the conditions an earlier answer's findings stood on.
No model is called here.

Reason: the harness, not the model, decides what an S answer establishes; these fixed rules turn a
rating into a finding, a note or a hole and a set of them into a disposition, the same way for every
law. What they establish is a behaviour difference S describes with quotes, rule locations,
parameters and approved readings that are valid against what S was shown; they do not prove that the
situation can occur, that S listed every necessary condition, or that S placed the cause correctly.

The context `ctx` is the `s_context` of the rendering of the call: `sources` ({source id: text},
every source a `quote_source`, a `grounding_source` or a `corpus_source` may name: the law and every
other law text the rendering shows, each definition, each atom contract, each entry of the ontology's
reading sections and each catalogue row, and each displayed declaration with its shown meaning as
text), `kinds` ({source id: "law" | "definition" | "atom" | "convention" | "declaration"}, the kind of
each source),
`index` (every rendered location, `{"rule": node id, "path": path}`), `aliases` (a list of `{"rule",
"alias", "path"}`: another name S may use for a rendered quantifier or time-wrapper node, mapped to
that node's location in `index`), `params` (a list of `{"name", "shown"}`, one per parameter line the
rendering shows, `shown` the value and unit as that line displays them), `approved` ({entry id:
text}, the approved abstractions and scope readings that may permit a difference), `operator_entries`
({entry id: {"status": "approved" | "pending", "text", "law", "quote"}}, the operator's rulings and open
readings shown for the law; a context without it has none), `law_id`,
`version` and `closure` (the nodes rendered for the law; recorded with the review, not read here).
A context without `aliases` or `params` has none. The answer given to `answer_problems`, `derive` and
`covers` is assumed to validate against the output schema (`check_answer` checks that first); these
functions read it without raising on optional fields. `candidates` takes any text and never raises.

Quotes are located after normalisation (`norm`): Unicode NFC, typographic quote marks to straight
ones, markdown bold markers and backticks removed, every run of whitespace to one space. Matching is
then exact and case-sensitive. A quote with no exact match is matched with the first character of
the normalised quote in the other case (a quote begun with a capital locates words written in lower
case, and the reverse); any other difference of case fails. A quote that has an exact match is
located at its exact matches only, so the first-character rule never adds an occurrence to a quote
that matched before; a quote matched only by that rule counts the matches of that rule. This holds
wherever a quote is located: an obligation's, a condition's, an occasion's and an order's, a law
context's, a grounding, an explicit or open premise, an approval's and an approved premise's. Occurrences
are counted overlapping, the first being 1. Spans, counts, parameter values and keys are all
computed with this one normalisation (a parameter value is compared whole, without the
first-character rule).

A text that joins several posted parts carries a display mark before each, `[item: <citation>]` or
`[supplementary: <citation>]` (`corpus.PART_MARK`); a mark is no word of the law. Wherever a quote is
located, it is located only at a match that lies wholly inside one part of its source
(`corpus.in_one_part`, on the normalised text): a match that crosses from one part to another, or
takes in a mark wholly or partly (a quote that is a mark included), is no occurrence, and a quote
with no other match is located nowhere, as a quote that is not there. Occurrences keep the whole
text's order and numbering: the k-th occurrence is the k-th such match in the whole text, never
counted again from 1 in a later part. A text without a mark is one part, and its quotes are located
as before. Which rule a quote located nowhere breaks is the rule for a quote not found: an
obligation's, a condition's, a law context's, an occasion's, an order's and a grounding's make the
whole answer invalid (`answer_problems`, which names the cause); an explicit or an open premise's
makes its behaviour difference a note (`premise_quote`); an approval's credits nothing.

Locations are resolved before anything reads them (`canonical_answer`): a location whose rule and
path are an alias of `aliases` is replaced by the node's indexed location; any other location is
kept as written. An alias is used only when it is not itself an indexed location of its rule, its
path is indexed, and no other entry gives the same rule and alias another path (an ambiguous alias
resolves to nothing). Every check, span, key, cluster and correspondence below reads the resolved
locations, the locations of a behaviour difference's `rule_basis` included.

`check_answer(raw, status, ctx)` reads one received answer in a fixed order, each step only when
the one before found nothing: the response status must be `completed` (an answer cut off by the
output bound is not) and the answer at most `review_spec.ANSWER_BYTES` UTF-8 bytes
(`response_problems`); the text must be one JSON object; it must validate against the output
schema; and `answer_problems` must find nothing. Any problem makes the whole answer invalid: the
review is not complete, nothing of the answer is truncated or adopted, and its findings are only
candidates (`candidates`).

`answer_problems` (an empty list means the answer is valid):
- every obligation id is unique among the answer's obligations, and every condition id is unique
  among the conditions of its obligation: a condition is identified by the pair (obligation id,
  condition id), and two obligations may number their conditions alike. Every map, reference and
  key below that names a condition (a `rated_as`, an occasion or order row, a cluster, a partner of
  the correspondence) names it by that pair, never by its condition id alone;
- the context gives `kinds`, and every source an obligation, a condition or a law context is quoted
  from has a kind there;
- every quote is found in its named source, which must be a key of `sources`: an obligation's and a
  condition's `quote` in its `quote_source`, and an extra condition's `law_context.quote` in its
  `quote_source`. Each of these sources is of kind law or definition: S decomposes the law from its
  words, and a condition is quoted from the law or a shown definition. These quotes locate what they
  quote: one that occurs more than once in its source must give its `occurrence`, and a given
  `occurrence` must not exceed the number of matches. No occurrence is ever assumed for them: a
  missing one invalidates the whole answer. The non-empty `event_quote` and `quote` of an
  occasion and `anchor_quote` of an order are evidence, not identity, and have no occurrence: they
  are looked up in their condition's `quote_source`, so they come from the source of the conduct's
  own quote;
- every grounded term's `grounding` is found in its `grounding_source`, which must be a key of
  `sources` or, when it is none, name an approved entry of `operator_entries` (exactly or in square
  brackets), the grounding then being found in that entry's text: a claimed source or quote that does
  not exist invalidates the answer, and so does a grounding source naming a pending or an unknown
  operator entry; a declaration's grounding is thus found in its shown meaning. The kind of a source
  is not checked here: a grounding in a source that is not of kind definition, atom or declaration,
  nor an approved entry of ontology section 9 or an approved operator entry, is a hole (`derive`),
  never a problem. A grounding is evidence and carries no occurrence, so a repeated
  one is no problem; an ungrounded or gap term's grounding is not checked;
- every main location other than "missing" (of a condition, its occasion and order ratings, a
  combination and an extra condition), once resolved, is an entry of `index`;
- the answer has at most `MAX_CONDITIONS` conditions in all.
Everything else is handled where it occurs, in `derive`, and leaves the answer valid: a related
location that is not indexed, an approval that is not credited, a behaviour difference that fails
its checks (a premise's quote, occurrence or approval, and an open premise contradicting its own
difference, among them), an open premise that names an unknown entry and a `rated_as` that names no
deviating condition.

`derive` turns ratings into findings, approved minors, notes, parameter disputes, corpus questions,
holes and warnings. Each assessment (a condition's main rating, the occasion and order ratings of a
required conduct, an obligation's combination) and each extra condition is judged so:
- full_match: nothing;
- cannot_rate: a hole;
- minor_deviation: credited when its `approved_abstraction.section` is the id of an entry of
  `approved`, written exactly as that id or as the id in square brackets (the form of the prompt's
  entry heading), and its quote, normalised and non-empty, is found in that same entry; there is no
  minimum quote length. A credited minor is listed in `approved_minor` with its entry id, its quote,
  its reason and its behaviour difference when it gives one, and is no finding even where that
  difference changes a verdict. Any other minor (a section that is not approved, unknown or written
  in another form, such as the id without its section sign, with a space before or after it, or
  followed by the entry's title, or a quote not in that section's entry, even when it is found in
  another approved entry) gives the warning `approval_not_credited` and is judged further as an
  unapproved difference. A claim the rules declare is no entry of `approved` and credits nothing;
- major_deviation: an unapproved difference;
- an extra condition that gives an `approved_abstraction` is credited or not by the same rule; one
  credited is an approved minor; any other extra condition is an unapproved difference.
An unapproved difference is a formal finding only when its behaviour difference is valid, that is,
the answer gives one and:
1. its `words_verdict` and `rule_verdict` differ;
2. every location of its `rule_basis`, once resolved, is an entry of `index`;
3. every parameter it names is a name of `params` and its `value`, normalised, equals the `shown`
   text of an entry of that name, normalised;
4. every entry of its `readings` is the id of an entry of `approved` (exactly or in square brackets);
5. every `explicit` and every `open` premise of its `words_premises` quotes a source of `sources`
   of kind law or definition (never a declaration or an atom contract) in which its quote is found,
   giving its `occurrence` where the quote occurs more than once there, and no occurrence beyond the
   number of matches;
6. every `approved` premise names, exactly or in square brackets, an entry of `approved` or an
   approved entry of `operator_entries`, and its quote is found in that entry's text;
7. no `open` premise gives as its `verdict_under_alternative` the difference's own `words_verdict`:
   an open premise states that the words decide otherwise under its other meaning, and one whose
   other meaning gives the same verdict contradicts the answer's own difference;
8. a difference that `concerns` parameter_value names at least one parameter, and one that concerns
   corpus names as `corpus_source` a source of `sources` whose kind is definition or atom;
9. the distinction the assessment says changed is not none (an occasion or order rating changes the
   time or order; a minor that names no distinction changes none).
The first condition that fails, in this order, is the `why` of a note: `no_behaviour_difference`
when there is none, then `verdicts_equal`, `rule_basis_not_indexed`, `parameter_not_shown`,
`parameter_value_mismatch`, `reading_not_approved`, `premise_quote`, `premise_approval`,
`open_premise_inconsistent`, `parameter_value_without_parameter`, `corpus_source_invalid`,
`distinction_none`. A premise that fails thus invalidates only its behaviour difference, never the
answer. A note keeps the assessment's rating, reason, location, law quote and behaviour difference;
it neither drives repair nor changes the disposition, with one exception. Apart from the choice of a
note's `why`, every behaviour difference with an open premise whose `verdict_under_alternative` is
the difference's own `words_verdict` marks its row `open_premise_inconsistent: true` and adds a hole
of kind `open_premise_inconsistent` (below), whatever its difference concerns and whatever other
condition fails first: the answer contradicts itself on that row and its review is unfinished, and
no other defect of the row hides that. The answer's other rows are judged as ever, and a finding
among them still makes the disposition `s_finding`. An `open` premise's `entry`, when given, must name a pending entry of
`operator_entries` (exactly or in square brackets), and is written as that entry's id in the row's
behaviour difference; any other is dropped from it with the warning `open_entry_unknown`, and the
premise stays open.
A valid behaviour difference that concerns rule is a finding when it has no open premise. With an
open premise its row is listed in `reading_dependent`: it is never a finding, never drives repair and
never becomes clear, and it adds a hole of kind `conditional_difference` (below). This rests on a
limitation: that the words' verdict under the premise's other meaning differs from the words'
verdict under the premise is a necessary check only; it does not show that the other meaning is one
the quoted words reasonably bear. A valid behaviour difference that concerns parameter_value is a
parameter dispute, for the operator's review of parameter values (`parameter_disputes`), and one that
concerns corpus is a corpus question about a posted definition or the atom table
(`corpus_questions`, carrying `corpus_source`), whatever their premises. Neither drives repair or
changes the disposition.
A finding's kind is `missing_condition` for a condition's main rating located "missing", else
`deviation`; `combination`, `occasion` or `order` for those ratings; `added_condition` for an extra
condition. Conditional rows, notes, parameter disputes and corpus questions carry the kind the
finding would have had.

Every term of a condition that is ungrounded or a gap is a hole of its own, whatever the rating: a
full or credited minor match over such a term is never clear, and a finding or note on the same
condition is kept beside the hole. A term marked grounded whose `grounding_source` is not of kind
definition, atom or declaration, nor an approved entry of ontology section 9 (`approved_grounding`),
nor an approved operator entry in whose text its grounding is found (`operator_grounding`), is
treated as ungrounded: a hole of kind `ungrounded` located at its condition, whose reason names that
source. That covers the law's own words, a source without a kind, and every convention but those
entries: an entry of section 8, a catalogue row, and an entry of section 9 the context does not show
approved for its ontology. An approved section-9 entry grounds a term as the project's reading of the
kind of words it names; the check proves only that the entry is approved for the frozen ontology and
that the grounding's words are in it, not that the term is a word of that kind. An approved operator
entry grounds a term as the operator's ruling on the words it is about, under the same limit: the
check proves only that the entry is shown approved and that the grounding's words are in its text. A
pending operator entry grounds nothing. A declaration grounds
a term only as what a source declares, never as an approved reading. A
note is an assessed doubt S could not support with a behaviour difference; a hole is necessary
evidence that is missing or cannot be assessed; a note never replaces a hole. Each conditional row
adds one hole of kind `conditional_difference`, with the row's item, obligation, condition, law
quote, source, location, related locations and `at`, the reason "the difference the words and the
rules give rests on an open reading premise", the row's own key, and `bound_to`: for a row of an
assessment (a condition, its occasion or order, a combination) its own obligation and condition
(null for a combination); for an added condition the obligation and condition its kept `rated_as`
names; null for an added condition with no kept `rated_as`, which a law context alone binds only to
words (`at`). Each row marked `open_premise_inconsistent` (a note, whatever its `why`) adds one hole
of kind `open_premise_inconsistent`, located, keyed and bound the same way from its row, whose reason
quotes the question of the first open premise whose verdict under its other meaning is the words'
verdict.
For a required conduct whose main rating gives a `missing_condition` finding, the occasion and order
ratings give no finding, note or hole; they are attached to that finding as evidence (`attached`).
Otherwise (the main rating located "missing" but only a note, a dispute or a question) they are
judged as above, and a deviation of time or order enters only them.
A main rating that gives a `rating_under_proposed_reading` whose rating differs from the main rating
marks the row it gives `reading_dependent`, with that conditional rating attached as
`proposed_reading`; the conditional rating never adds, removes or moves a row.
Related locations that are not indexed once resolved are dropped from the row, each with the warning
`related_location_dropped`. An extra condition's `rated_as` is kept on its row only when it names an
obligation of the answer and a condition of that obligation whose main rating is minor_deviation or
major_deviation; otherwise only the link is dropped, with the warning `rated_as_dropped`. A warning is
`{"kind", "item", "obligation", "condition", "location", "detail"}`. No row is merged with another: an
occasion finding and an added condition at the same location are both kept. `assessed` counts the
judged assessments rated other than cannot_rate.

`clusters` lists, for presentation only, the keys of findings that belong together: an added
condition and the findings of the condition its kept `rated_as` names, and findings with the same
resolved main location (not "missing"), the same distinction and the same pair of verdicts. Only
groups of two or more are listed. A cluster never removes a finding, merges findings or changes a
count.

Every finding carries `kind`, `item` (condition, occasion, order, combination or extra), `location`,
`related_locations`, `law_quote`, `quote_source`, `obligation`, `condition` (null where none
applies), `distinction_changed` (`time_or_order` for an occasion or order), `reading_dependent`,
`reason`, `behaviour_difference` (resolved), `target`, `at` and `key`; an assessment's row also its
`rating`, an extra condition's its `effect` and any kept `rated_as`. The law quote of a condition
finding is its quote, of a combination its obligation's quote, of an occasion finding the occasion's
`event_quote` (else the condition's quote), of an order finding the order's `anchor_quote` (else the
condition's quote), of an added condition the law context's quote (null without one); the source is
the condition's, the obligation's or the law context's. `target` is what the finding stands on in
the law's decomposition: `{"of": "condition" | "obligation", "kind": the condition's kind or null,
"quote", "quote_source"}` with the condition's or obligation's own quote, null for an added
condition. Every hole carries `kind` (cannot_rate, ungrounded, gap, conditional_difference or
open_premise_inconsistent),
`item` (condition, occasion, order, combination, extra or term), `obligation`, `condition`,
`law_quote`, `quote_source`, `location`, `related_locations`, `reason`, `term` for a term hole, `at` and `key`.

Identity. `at` is where the harness located the quote a finding or hole stands on: `[source id,
start, end]`, the character span of the quote's chosen occurrence in the normalised source text,
or null where there is none (an added condition without law context). The quote is the
condition's own for a condition, occasion, order or term item, the obligation's for a
combination, the law context's for an added condition. `key` is the SHA-256 of a canonical JSON
of fields the harness bound, never of a model's ids, reasons, scenarios or array positions:
- a finding, a conditional row or a row marked `open_premise_inconsistent`: the law id, its kind, its
  item, the condition's kind (null for a combination or an added condition), `at`, and its resolved
  rule location (`[rule, path]` or "missing"); these rows are keyed in one sequence, in answer order,
  and the hole such a row adds carries the row's key;
- a hole: the law id, its kind, its item, the condition's kind, `at`, and for a term hole the
  term's words, normalised and case-folded. A hole's key names no rule location: a hole is a part
  of the law's words left unassessed, and keeps its identity when the rules that express it change.
Within one answer a key that repeats an earlier one is suffixed `#2`, `#3`, ... in answer order, so
keys are unique in an answer and a second hole on the same words is a new key.

`candidates(answer, ctx)` gives the findings `derive` would give for an answer that parses to one
JSON object valid against the schema, each marked `"candidate": true`; it is read for an answer
that failed another check, whose review stays incomplete: a candidate is evidence only, pairs with
nothing, drives no repair and proves no coverage. It is [] for text that is no JSON object or fails
the schema, and on any error.

`disposition(problems, derived, policy)`, the policy being the run's coverage policy, reads only the
problems, the findings and the holes:
- `s_failed` when there are problems (or nothing was derived);
- else `s_finding` when there is a finding;
- else `s_clear` when there is no hole;
- else, under `strict`, `s_incomplete`;
- else, under `bounded`, `s_conditional` when every hole is bounded (of kind cannot_rate or
  ungrounded, located: `at` given, and explained: a non-empty reason; or of kind
  conditional_difference, explained and bound, so that the scope of the unfinished review is known:
  bound to the law's words by `at`, or to an obligation by `bound_to`) and at least one assessment
  was rated other than cannot_rate; otherwise `s_incomplete`. A gap term is never bounded: it is a
  vocabulary gap for the operator. A hole `open_premise_inconsistent` is never bounded: the answer
  contradicts itself on its row, so neither `s_clear` nor `s_conditional` is possible while it stands.
An answer that is invalid, a call that failed and an input too large to send never reach a bounded
outcome: the first two are `s_failed`, the last is `s_incomplete` given by the stage without a call.
`not_applicable_permission` is given by the stage to a law whose every node is a permission, never
by `disposition`.

Earlier findings against a new answer. One correspondence (`correspond`) maps each distinct target
an earlier review's findings stood on (a condition of its kind or an obligation, the dimension
assessed, and the span `at` its quote was located at) to the new valid answer's items, with exactly
one result each: covered (with its partner), pending (the correspondence is ambiguous: several items
span it, the one item spanning it spans another such target too, or items only partly overlap it) or
uncovered (it could not be confirmed as still assessed). Ambiguity is never resolved by quote length
or answer order, and a unique match is structural evidence of placement only. `covers` reports that
correspondence per finding; `finding_changes` reads the same correspondence to tell, finding by
finding, what was resolved, what was reviewed but not fixed, what is new, and what waits on a pending
target. An added condition has no words of the law and corresponds by its node instead
(`finding_changes`). Word overlap is never evidence: it can lose the very qualifier the old finding
identified.

Anchored re-review. A context may carry `earlier`: the items of an earlier valid answer the reviewer
is asked to assess again (`earlier_items`, re-located on the context by `locate_earlier`: each
obligation and condition by id, kind, quote, source, occurrence and span `at`, each added condition by
id and location; items whose words are not located now are `dropped`, never shown), with that
answer's digest (`answer_sha`). Such an answer must give every shown item again under its id, on the
same words, a condition with the same kind in the same obligation, or withdraw it (`withdrawn`, with a
reason); an earlier added condition is given again under its id or withdrawn (`anchored_problems`;
any breach invalidates the whole answer). New items take ids not shown. Every added condition of any
answer carries an id on its row (`extra`: its own, else `x<k>`, `extra_ids`). An answer anchored on
the old row (`anchored_on`: its `answer_sha` is the row's) is compared by id instead of by span
(`correspond_anchored`, `anchored_changes`): an old target is covered by the item given again under
its ids and rated in its dimension, uncovered when the item was dropped, withdrawn or not rated; a new
finding on that item in that dimension is the old finding reviewed, not fixed, whatever its kind or
distinction; an old added condition is reviewed when a new added-condition finding carries its id, and
resolved otherwise; nothing is pending. The ids decide only which item is which; whether the ratings
answer the old problem is the reviewer's assessment, as in any review. The same ids name the items an
anchored answer shares with the old row (`item_of`: an added condition by its id, a combination by its
obligation, any other assessment or term by its condition), and `rated_items` the shared items the old row
already rated a deviation or a hole, in any of its findings, holes, notes and other unapproved differences.
The same entries give `rated_places`: where in the law's words each stands (`rating_place`: its span and the
distinction it says changed), so an anchored answer that rates an old difference again under a new id is
still read as the old one. `rated_as_items` names the conditions an anchored answer rates the old row's
still-listed added conditions as, and `resolved_items` the items whose findings earlier re-checks resolved
(the row's `resolved_findings`).

Two samples (`combine_samples`). A review in the review stage takes two answers on the same rules: the
first a plain review, the second a re-review anchored on the first (its context's `earlier` taken from
the first answer). Each is judged alone as above; the review's findings and holes are then the first's
that the second also holds at the same place, and every other finding or hole of either is a note:
- a finding of the first is agreed when the second, read by id against it (`anchored_changes`), flags
  the same item in the same dimension, or carries an added-condition finding with its id (the first's
  finding reviewed, not fixed); an agreed finding is kept as the first gave it. A finding of the first
  the second does not flag there (resolved, or its item withdrawn, dropped, unrated or cannot_rate), and
  a finding of the second no finding of the first matches, is a note `single_sample` naming the sample
  that gave it (0 or 1) and whether it was a finding or a hole, with the whole row;
- a hole of the first is kept when the second holds a hole that is the same (`same_hole`): of the same
  kind on the same item (its obligation, condition and item, where the second is anchored on the first),
  or with the same key, or of the same kind on an overlapping span of the same source; every other hole
  of either sample is such a note;
- the disposition is `disposition` of the kept findings and holes, with the first answer's count of
  assessments; the decomposition, the items and every other list are the first answer's.
A second answer not anchored on the first (the first showed no item to assess again) agrees with no
finding, and its holes are matched by key or span only.
"""
from __future__ import annotations

import copy
import hashlib
import json
import re
import unicodedata
from collections import Counter
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

from ..model import corpus

#: The output schema S is shown and its answer is validated against, one file for both.
SCHEMA_PATH = Path(__file__).resolve().parent / "review_schemas" / "review_spec.schema.json"
#: At most this many conditions in one answer; the schema alone admits obligations × conditions more.
MAX_CONDITIONS = 400
#: The response status of an answer that may be read.
COMPLETED = "completed"
#: The kinds of source an obligation, a condition or a law context may be quoted from.
QUOTE_KINDS = ("law", "definition")
#: The kinds of source a grounded term may be grounded in.
GROUNDING_KINDS = ("definition", "atom", "declaration")
#: The ontology section whose entries (ids `§<section>.<k>`, k from 1 for a titled entry) are the only
#: convention entries that ground a term, and only where the context shows them approved.
GROUNDING_SECTION = 9
#: The kinds of source a corpus question may name.
CORPUS_KINDS = ("definition", "atom")
QUOTE_MARKS = str.maketrans({"“": '"', "”": '"', "„": '"', "‟": '"', "″": '"',
                             "‘": "'", "’": "'", "‚": "'", "‛": "'", "′": "'"})
POLICIES = ("strict", "bounded")
#: The hole kinds a bounded policy may leave open.
BOUNDED_HOLES = ("cannot_rate", "ungrounded", "conditional_difference")
#: The hole every conditional row adds, keyed by that row's finding identity.
CONDITIONAL_HOLE = "conditional_difference"
#: The hole every note of an open premise contradicting its own difference adds, keyed the same way; never bounded.
INCONSISTENT_HOLE = "open_premise_inconsistent"
#: The finding kinds. `unsupported_minor` is no longer derived; it names the findings of earlier rows.
FINDING_KINDS = ("deviation", "missing_condition", "unsupported_minor", "combination", "added_condition",
                 "occasion", "order")
#: Why an unapproved difference is a note, in the order its conditions are checked.
NOTE_WHY = ("no_behaviour_difference", "verdicts_equal", "rule_basis_not_indexed", "parameter_not_shown",
            "parameter_value_mismatch", "reading_not_approved", "premise_quote", "premise_approval",
            "open_premise_inconsistent", "parameter_value_without_parameter", "corpus_source_invalid",
            "distinction_none")
#: Why a finding or a hole of one sample of a two-sample review is a note: the other sample holds none at its place.
SINGLE_SAMPLE = "single_sample"
#: The warnings of what `derive` handles where it occurs.
WARNINGS = ("related_location_dropped", "approval_not_credited", "rated_as_dropped", "open_entry_unknown")
DISPOSITIONS = ("s_clear", "s_conditional", "s_incomplete", "s_finding", "s_failed", "not_applicable_permission")
#: The dispositions that are a review credential.
CERTIFIED = ("s_clear", "s_conditional", "not_applicable_permission")
#: The ratings of a condition an extra condition's `rated_as` may name.
DEVIATIONS = ("minor_deviation", "major_deviation")


def answer_bytes() -> int:
    """The answer's bound in UTF-8 bytes: the reviewer's one constant (`review_spec.ANSWER_BYTES`)."""
    from . import review_spec
    return review_spec.ANSWER_BYTES


def norm(text):
    return re.sub(r"\s+", " ", unicodedata.normalize("NFC", str(text)).translate(QUOTE_MARKS)
                  .replace("**", "").replace("`", "")).strip()


def _first_folded(n):
    """The forms of the normalised quote `n` whose first character is in either case (each form as long
    as `n`)."""
    return {n} | {c + n[1:] for c in (n[:1].lower(), n[:1].upper()) if len(c) == 1}


def _find_all(h, n):
    out, i = [], h.find(n)
    while i >= 0:
        out.append(i)
        i = h.find(n, i + 1)
    return out


def _starts(hay, needle):
    """Start offsets, ascending, of every occurrence of `needle` in `hay`, both normalised, overlapping ones
    included: its exact occurrences where it has any, else those of its forms whose first character is
    in the other case; of these, only those that lie wholly inside one part of `hay` (`corpus.in_one_part`:
    no part boundary crossed, no display mark taken in, wholly or partly). Offsets and the order of
    occurrences are the whole text's."""
    h, n = norm(hay), norm(needle)
    if not n:
        return []
    starts = _find_all(h, n) or sorted({i for form in _first_folded(n) for i in _find_all(h, form)})
    return [i for i in starts if corpus.in_one_part(h, i, i + len(n))]


def unparted(hay, needle):
    """True when `needle` occurs in `hay` (as `_starts` matches it) but nowhere wholly inside one part: each
    of its matches crosses a part boundary or takes in a display mark."""
    h, n = norm(hay), norm(needle)
    return bool(n) and not _starts(hay, needle) and \
        bool(_find_all(h, n) or any(_find_all(h, form) for form in _first_folded(n)))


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
    return {_loc_key(e) for e in ctx.get("index", []) if isinstance(e, dict)}


def _conditions(answer):
    for i, ob in enumerate(answer.get("obligations", [])):
        for j, c in enumerate(ob.get("conditions", [])):
            yield i, ob, j, c


# ---------------------------------------------------------------------------------------------
# Locations: aliases resolved before anything reads them
# ---------------------------------------------------------------------------------------------
def aliases(ctx):
    """{(rule, alias): indexed path} of the context's usable aliases (module docstring)."""
    index, paths = _index(ctx), {}
    for e in ctx.get("aliases") or []:
        if not isinstance(e, dict):
            continue
        rule, alias, path = e.get("rule"), e.get("alias"), e.get("path")
        if not all(isinstance(x, str) for x in (rule, alias, path)) or (rule, alias) in index or (rule, path) not in index:
            continue
        paths.setdefault((rule, alias), set()).add(path)
    return {k: next(iter(ps)) for k, ps in paths.items() if len(ps) == 1}


def canonical(loc, table):
    """`loc` with its path replaced by the indexed path its alias names in `table`, else `loc` itself."""
    p = table.get(_loc_key(loc)) if isinstance(loc, dict) else None
    return loc if p is None else dict(loc, path=p)


def canonical_answer(answer, ctx):
    """A copy of `answer` with every location resolved: each assessment's and extra condition's
    location and related locations, and each behaviour difference's rule basis."""
    a, table = copy.deepcopy(answer), aliases(ctx)

    def fix(x):
        if not isinstance(x, dict):
            return
        if "location" in x:
            x["location"] = canonical(x["location"], table)
        if isinstance(x.get("related_locations"), list):
            x["related_locations"] = [canonical(r, table) for r in x["related_locations"]]
        bd = x.get("behaviour_difference")
        if isinstance(bd, dict) and isinstance(bd.get("rule_basis"), list):
            bd["rule_basis"] = [canonical(r, table) for r in bd["rule_basis"]]

    for ob in a.get("obligations") or []:
        if isinstance(ob, dict):
            fix(ob.get("combination"))
            for c in ob.get("conditions") or []:
                if isinstance(c, dict):
                    fix(c)
                    fix(c.get("occasion_rating"))
                    fix(c.get("order_rating"))
    for e in a.get("rule_extra_conditions") or []:
        fix(e)
    return a


# ---------------------------------------------------------------------------------------------
# Whole-answer checks
# ---------------------------------------------------------------------------------------------
def response_problems(raw, status):
    """The problems of a received answer before it is read: a status other than `completed`, an
    answer over the answer's byte bound; [] = none."""
    out, cap = [], answer_bytes()
    if status != COMPLETED:
        out.append(f"the response status is {status!r}, not {COMPLETED!r}")
    size = len(raw) if isinstance(raw, (bytes, bytearray)) else len(str(raw or "").encode("utf-8"))
    if size > cap:
        out.append(f"the answer is {size} bytes, over the {cap}-byte cap")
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


def _parse(raw):
    """The JSON value of a received text, or raises ValueError, TypeError or UnicodeDecodeError."""
    return json.loads(raw.decode("utf-8") if isinstance(raw, (bytes, bytearray)) else raw)


def check_answer(raw, status, ctx):
    """(answer, problems) of one received answer (module docstring): the parsed answer only when no
    step found a problem, else None."""
    out = response_problems(raw, status)
    if out:
        return None, out
    try:
        answer = _parse(raw)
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
    answer = canonical_answer(answer, ctx)
    out, sources, index, seen, seen_in = [], ctx.get("sources", {}), _index(ctx), {}, {}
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
        if k == 0 and unparted(sources[src], q):
            out.append(f"{where}: quote not within one part of {src!r}: it crosses a part boundary or takes in a "
                       "display mark")
        elif k == 0:
            out.append(f"{where}: quote not found in {src!r}")
        elif occ is not None and occ > k:
            out.append(f"{where}: occurrence {occ} but the quote occurs {k} time(s) in {src!r}")
        elif occ is None and locates and k > 1:
            out.append(f"{where}: the quote occurs {k} times in {src!r} and gives no occurrence")

    def loc(where, a):
        if isinstance(a, dict) and a.get("location") != "missing" and _loc_key(a.get("location")) not in index:
            out.append(f"{where}.location {a.get('location')!r} is not a rendered location")

    def uid(where, i, seen):
        if i in seen:
            out.append(f"{where}.id {i!r} repeats {seen[i]}")
        else:
            seen[i] = where

    for i, ob in enumerate(answer.get("obligations", [])):
        w = f"obligations[{i}]"
        uid(w, ob.get("id"), seen)
        quote(f"{w}.quote", ob.get("quote", ""), ob.get("quote_source"), ob.get("occurrence"), True, QUOTE_KINDS)
        loc(f"{w}.combination", ob.get("combination"))
    n = 0
    for i, ob, j, c in _conditions(answer):
        n, w = n + 1, f"obligations[{i}].conditions[{j}]"
        uid(w, c.get("id"), seen_in.setdefault(i, {}))
        src = c.get("quote_source")
        quote(f"{w}.quote", c.get("quote", ""), src, c.get("occurrence"), True, QUOTE_KINDS)
        for t, term in enumerate(c.get("terms", [])):
            if term.get("status") == "grounded":
                g, gsrc = term.get("grounding", ""), term.get("grounding_source")
                entry = _operator_entry(ctx, gsrc)
                if entry is None:
                    quote(f"{w}.terms[{t}].grounding", g, gsrc)
                elif not count(entry, g):
                    out.append(f"{w}.terms[{t}].grounding: quote not found in the operator entry {gsrc!r}")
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
    return out + anchored_problems(answer, ctx)


# ---------------------------------------------------------------------------------------------
# Ratings to findings, notes and holes
# ---------------------------------------------------------------------------------------------
def _entry(sec, approved):
    """The id of `approved` that `sec` names, exactly or in square brackets, or None."""
    if isinstance(sec, str) and sec[:1] == "[" and sec[-1:] == "]":
        sec = sec[1:-1]
    return sec if isinstance(sec, str) and sec in approved else None


def approved_entry(aa, ctx):
    """The id of the approved entry that credits this approved_abstraction, or None: its `section` must be
    the id of an entry of `approved`, exactly or in square brackets, and its quote must be found in that
    same entry."""
    if not isinstance(aa, dict):
        return None
    approved = ctx.get("approved") or {}
    sec = _entry(aa.get("section"), approved)
    return sec if sec is not None and count(approved[sec], aa.get("quote", "")) else None


def _premises(bd):
    return [p for p in bd.get("words_premises") or [] if isinstance(p, dict)]


def _operator_ids(ctx, status):
    """The ids of the shown operator entries of `status` (approved or pending)."""
    return {i for i, e in (ctx.get("operator_entries") or {}).items() if isinstance(e, dict) and e.get("status") == status}


def _premise_invalid(p, ctx):
    """True when an explicit, open or approved premise is not supported by what S was shown (module
    docstring): an explicit or open one by its quote in a law or definition source, an approved one by
    its entry."""
    sources, kinds = ctx.get("sources") or {}, ctx.get("kinds") or {}
    quote = p.get("quote", "")
    if p.get("basis") in ("explicit", "open"):
        src, occ = p.get("quote_source"), p.get("occurrence")
        if src not in sources or kinds.get(src) not in QUOTE_KINDS:
            return True
        k = count(sources[src], quote)
        return k == 0 or (occ is None and k > 1) or (occ is not None and occ > k)
    if p.get("basis") == "approved":
        conventions = ctx.get("approved") or {}
        entry = _entry(p.get("entry"), conventions)
        if entry is not None and count(conventions[entry], quote):
            return False
        operator = ctx.get("operator_entries") or {}
        entry = _entry(p.get("entry"), _operator_ids(ctx, "approved"))
        return entry is None or not count(operator[entry].get("text", ""), quote)
    return False


def inconsistent_premise(bd):
    """The first open premise of `bd` whose verdict under its other meaning is the difference's own
    `words_verdict`, or None."""
    return next((p for p in _premises(bd) if p.get("basis") == "open"
                 and p.get("verdict_under_alternative") == bd.get("words_verdict")), None)


def _open_entries_checked(bd, row, ctx, d):
    """`bd` with the `entry` of every open premise resolved: one naming a shown pending operator entry
    (exactly or in square brackets) written as that entry's id, so that the operator's lists group by it;
    any other dropped, each drop warned as `open_entry_unknown`, the premise staying open. `bd` itself is
    not changed."""
    pending, out = _operator_ids(ctx, "pending"), None
    for n, p in enumerate(bd.get("words_premises") or []):
        if not (isinstance(p, dict) and p.get("basis") == "open" and "entry" in p):
            continue
        entry = _entry(p["entry"], pending)
        if entry == p["entry"]:
            continue
        out = out or copy.deepcopy(bd)
        if entry is None:
            out["words_premises"][n].pop("entry")
            _warn(d, "open_entry_unknown", row, f"the open premise names {p['entry']!r}, no shown pending operator entry")
        else:
            out["words_premises"][n]["entry"] = entry
    return out or bd


def scenario_problem(bd, distinction, ctx):
    """Why an unapproved difference with behaviour difference `bd` (resolved) and the assessment's
    `distinction` is no formal finding, by the first failed condition (module docstring), or None."""
    if not isinstance(bd, dict):
        return "no_behaviour_difference"
    if bd.get("words_verdict") == bd.get("rule_verdict"):
        return "verdicts_equal"
    index, basis = _index(ctx), bd.get("rule_basis") or []
    if not basis or any(_loc_key(r) not in index for r in basis):
        return "rule_basis_not_indexed"
    shown = {}
    for e in ctx.get("params") or []:
        if isinstance(e, dict) and isinstance(e.get("name"), str):
            shown.setdefault(e["name"], set()).add(norm(e.get("shown", "")))
    params = bd.get("parameters") or []
    for p in params:
        if p.get("name") not in shown:
            return "parameter_not_shown"
        if norm(p.get("value", "")) not in shown[p["name"]]:
            return "parameter_value_mismatch"
    approved = ctx.get("approved") or {}
    if any(_entry(r, approved) is None for r in bd.get("readings") or []):
        return "reading_not_approved"
    for bases, why in ((("explicit", "open"), "premise_quote"), (("approved",), "premise_approval")):
        if any(_premise_invalid(p, ctx) for p in _premises(bd) if p.get("basis") in bases):
            return why
    if inconsistent_premise(bd) is not None:
        return "open_premise_inconsistent"
    concerns = bd.get("concerns")
    if concerns == "parameter_value" and not params:
        return "parameter_value_without_parameter"
    if concerns == "corpus":
        src, kinds = bd.get("corpus_source"), ctx.get("kinds") or {}
        if src not in (ctx.get("sources") or {}) or kinds.get(src) not in CORPUS_KINDS:
            return "corpus_source_invalid"
    if distinction == "none":
        return "distinction_none"
    return None


def _reading(a):
    p = a.get("rating_under_proposed_reading")
    return p if isinstance(p, dict) and p.get("rating") != a.get("rating") else None


def _warn(d, kind, row, detail):
    d["warnings"].append({"kind": kind, "item": row.get("item"), "obligation": row.get("obligation"),
                          "condition": row.get("condition"), "location": row.get("location"), "detail": detail})


def _related(x, row, ctx, d):
    """The related locations of `x` that are indexed; each other one dropped with a warning."""
    index, kept = _index(ctx), []
    for r in x.get("related_locations") or []:
        if _loc_key(r) in index:
            kept.append(r)
        else:
            _warn(d, "related_location_dropped", row, f"the related location {r!r} is not a rendered location")
    return kept


def _place(row, bd, ctx, d):
    """Enter an unapproved difference: a finding, a conditional row, a parameter dispute or a corpus
    question when its behaviour difference is valid, else a note. A row whose behaviour difference has
    an open premise contradicting it is marked `open_premise_inconsistent`, whatever the note's `why`;
    it and a conditional row are also kept to be keyed with the findings, for the hole each adds.
    Returns the row."""
    if isinstance(bd, dict):
        bd = _open_entries_checked(bd, row, ctx, d)
    if bd is not None:
        row["behaviour_difference"] = bd
    why = scenario_problem(bd, row.get("distinction_changed"), ctx)
    if isinstance(bd, dict) and inconsistent_premise(bd) is not None:
        row["open_premise_inconsistent"] = True
        d["_keyed_rows"].append(row)
    if why is not None:
        row["why"] = why
        d["notes"].append(row)
    elif bd["concerns"] == "rule":
        if any(p.get("basis") == "open" for p in _premises(bd)):
            d["reading_dependent"].append(row)
        else:
            d["findings"].append(row)
        d["_keyed_rows"].append(row)
    elif bd["concerns"] == "parameter_value":
        d["parameter_disputes"].append(row)
    else:
        row["corpus_source"] = bd["corpus_source"]
        d["corpus_questions"].append(row)
    return row


def _judge(a, item, major_kind, base, ctx, d):
    """Judge one assessment; `base` = obligation, condition, law_quote, quote_source, target, at.
    Returns the row it gives as an unapproved difference (in whichever list), or None."""
    rating, location = a.get("rating"), a.get("location")
    row = {"item": item, "location": location, "law_quote": base["law_quote"], "quote_source": base["quote_source"],
           "obligation": base["obligation"], "condition": base["condition"]}
    row["related_locations"] = _related(a, row, ctx, d)
    if rating != "cannot_rate":
        d["assessed"] += 1
    if rating == "full_match":
        return None
    if rating == "cannot_rate":
        d["holes"].append(dict(row, kind="cannot_rate", reason=a.get("cannot_rate_reason", a.get("reason")), at=base["at"]))
        return None
    fixed = "time_or_order" if item in ("occasion", "order") else None
    if rating == "minor_deviation":
        aa = a.get("approved_abstraction")
        entry = approved_entry(aa, ctx)
        if entry is not None:
            ok = dict(row, rating=rating, approved=entry, quote=aa["quote"], reason=a.get("reason"), at=base["at"])
            if isinstance(a.get("behaviour_difference"), dict):
                ok["behaviour_difference"] = a["behaviour_difference"]
            d["approved_minor"].append(ok)
            return None
        _warn(d, "approval_not_credited", row, f"the approval {aa!r} is not credited by an approved entry")
    kind = "missing_condition" if item == "condition" and location == "missing" else major_kind
    p = _reading(a)
    out = dict(row, kind=kind, rating=rating, distinction_changed=fixed or a.get("distinction_changed") or "none",
               reading_dependent=p is not None, reason=a.get("reason"), target=base["target"], at=base["at"])
    if p is not None:
        out["proposed_reading"] = p
    return _place(out, a.get("behaviour_difference"), ctx, d)


def _extra(e, main_ratings, ctx, d, xid=None):
    """Judge one extra condition (module docstring); `xid` is its id (`extra_ids`)."""
    lc = e.get("law_context") if isinstance(e.get("law_context"), dict) else None
    row = {"kind": "added_condition", "item": "extra", "location": e.get("location"),
           "law_quote": lc and lc.get("quote"), "quote_source": lc and lc.get("quote_source"),
           "obligation": None, "condition": None, "extra": xid}
    row["related_locations"] = _related(e, row, ctx, d)
    row.update(effect=e.get("effect"), distinction_changed=e.get("distinction_changed"), reading_dependent=False,
               reason=e.get("reason"), target=None,
               at=span(ctx, lc.get("quote_source"), lc.get("quote"), lc.get("occurrence")) if lc else None)
    ra = e.get("rated_as")
    if isinstance(ra, dict):
        if main_ratings.get((ra.get("obligation"), ra.get("condition"))) in DEVIATIONS:
            row["rated_as"] = dict(ra)
        else:
            _warn(d, "rated_as_dropped", row, f"rated_as {ra!r} names no condition of the answer rated as a deviation")
    aa = e.get("approved_abstraction")
    if aa is not None:
        entry = approved_entry(aa, ctx)
        if entry is not None:
            ok = dict(row, approved=entry, quote=aa["quote"])
            if isinstance(e.get("behaviour_difference"), dict):
                ok["behaviour_difference"] = e["behaviour_difference"]
            d["approved_minor"].append(ok)
            return
        _warn(d, "approval_not_credited", row, f"the approval {aa!r} is not credited by an approved entry")
    _place(row, e.get("behaviour_difference"), ctx, d)


def _finding_identity(f, law):
    t = f.get("target") or {}
    return {"law": law, "kind": f["kind"], "item": f["item"], "condition_kind": t.get("kind"), "at": f.get("at"),
            "location": _loc_id(f.get("location"))}


def _operator_entry(ctx, src):
    """The text of the approved operator entry a grounding source names, exactly or in square brackets, when
    `src` is no key of `sources`; else None."""
    if src in (ctx.get("sources") or {}):
        return None
    entry = _entry(src, _operator_ids(ctx, "approved"))
    return None if entry is None else str(ctx["operator_entries"][entry].get("text", ""))


def operator_grounding(ctx, src, quote) -> bool:
    """True when the source `src` grounds a term as an approved operator entry: no key of `sources`, it names
    an entry of `operator_entries` with status approved (exactly or in square brackets), and `quote` is found
    in that entry's text."""
    text = _operator_entry(ctx, src)
    return text is not None and count(text, quote or "") > 0


def approved_grounding(ctx, src) -> bool:
    """True when the source `src` may ground a term as an approved reading: an entry of ontology section 9
    (`GROUNDING_SECTION`) of kind convention that the context shows approved for its ontology (a key of
    `approved`), with the same text there as among `sources`, where the grounding's words were found."""
    approved = ctx.get("approved") if isinstance(ctx.get("approved"), dict) else {}
    kinds = ctx.get("kinds") if isinstance(ctx.get("kinds"), dict) else {}
    sources = ctx.get("sources") if isinstance(ctx.get("sources"), dict) else {}
    return (isinstance(src, str) and src.startswith(f"§{GROUNDING_SECTION}.") and kinds.get(src) == "convention"
            and src in approved and approved[src] == sources.get(src))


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


def clusters(findings):
    """Lists of the keys of findings presented together (module docstring), in answer order."""
    n = len(findings)
    parent = list(range(n))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    def union(i, j):
        a, b = find(i), find(j)
        if a != b:
            parent[max(a, b)] = min(a, b)

    place = {}
    for i, f in enumerate(findings):
        bd = f.get("behaviour_difference") or {}
        if isinstance(f.get("location"), dict):
            k = json.dumps([_loc_id(f["location"]), f.get("distinction_changed"), bd.get("words_verdict"),
                            bd.get("rule_verdict")])
            if k in place:
                union(place[k], i)
            else:
                place[k] = i
    for i, f in enumerate(findings):
        ra = f.get("rated_as")
        if isinstance(ra, dict):
            for j, g in enumerate(findings):
                if g.get("item") == "condition" and (g.get("obligation"), g.get("condition")) == (ra["obligation"], ra["condition"]):
                    union(i, j)
    groups = {}
    for i in range(n):
        groups.setdefault(find(i), []).append(findings[i]["key"])
    return [g for _r, g in sorted(groups.items()) if len(g) > 1]


def empty():
    """What `derive` gives when nothing is derived: every list empty, nothing assessed."""
    return {"findings": [], "reading_dependent": [], "approved_minor": [], "notes": [],
            "parameter_disputes": [], "corpus_questions": [], "holes": [], "warnings": [], "clusters": [], "assessed": 0}


def _row_hole(row):
    """The hole a conditional row or a row marked `open_premise_inconsistent` adds: located and keyed as the
    row, its reason naming what the row rests on or quoting the inconsistent premise's question, and
    `bound_to` the obligation and condition it is bound to (module docstring), else None."""
    ra = row.get("rated_as")
    bound = ({"obligation": row["obligation"], "condition": row.get("condition")} if row.get("obligation") is not None
             else {"obligation": ra.get("obligation"), "condition": ra.get("condition")} if isinstance(ra, dict) else None)
    if row.get("open_premise_inconsistent"):
        bd = row["behaviour_difference"]
        kind = INCONSISTENT_HOLE
        reason = (f"the open premise on \u201c{inconsistent_premise(bd).get('question')}\u201d gives under its other meaning "
                  f"the words' own verdict ({bd.get('words_verdict')}), contradicting the difference it is stated for")
    else:
        kind, reason = CONDITIONAL_HOLE, "the difference the words and the rules give rests on an open reading premise"
    return {"kind": kind, "item": row.get("item"), "obligation": row.get("obligation"),
            "condition": row.get("condition"), "law_quote": row.get("law_quote"), "quote_source": row.get("quote_source"),
            "location": row.get("location"), "related_locations": list(row.get("related_locations") or []),
            "reason": reason, "at": row.get("at"), "key": row["key"], "bound_to": bound}


def derive(answer, ctx):
    """{"findings", "reading_dependent", "approved_minor", "notes", "parameter_disputes", "corpus_questions",
    "holes", "warnings", "clusters", "assessed"} of a valid answer (module docstring)."""
    answer = canonical_answer(answer, ctx)
    d = dict(empty(), _keyed_rows=[])
    kinds = ctx.get("kinds") if isinstance(ctx.get("kinds"), dict) else {}
    law = ctx.get("law_id")
    hole_kind, main_ratings = {}, {}
    for ob in answer.get("obligations", []):
        ob_target = {"of": "obligation", "kind": None, "quote": ob.get("quote"), "quote_source": ob.get("quote_source")}
        ob_at = span(ctx, ob.get("quote_source"), ob.get("quote"), ob.get("occurrence"))
        for c in ob.get("conditions", []):
            main_ratings[(ob.get("id"), c.get("id"))] = c.get("rating")
            target = {"of": "condition", "kind": c.get("kind"), "quote": c.get("quote"), "quote_source": c.get("quote_source")}
            at = span(ctx, c.get("quote_source"), c.get("quote"), c.get("occurrence"))
            base = {"obligation": ob.get("id"), "condition": c.get("id"), "law_quote": c.get("quote"),
                    "quote_source": c.get("quote_source"), "target": target, "at": at}
            n_holes = len(d["holes"])
            main = _judge(c, "condition", "deviation", base, ctx, d)
            for t in c.get("terms", []):
                hole = {"obligation": base["obligation"], "condition": base["condition"], "law_quote": base["law_quote"],
                        "quote_source": base["quote_source"], "at": at, "item": "term", "term": t.get("term"),
                        "location": c.get("location"), "related_locations": []}
                src = t.get("grounding_source")
                if t.get("status") != "grounded":
                    d["holes"].append(dict(hole, kind=t.get("status"),
                                           reason=f"the term {t.get('term')!r} is {t.get('status')}"))
                elif (kinds.get(src) not in GROUNDING_KINDS and not approved_grounding(ctx, src)
                      and not operator_grounding(ctx, src, t.get("grounding"))):
                    d["holes"].append(dict(hole, kind="ungrounded",
                                           reason=f"the term {t.get('term')!r} is grounded in {src!r}, a source of kind "
                                                  f"{kinds.get(src)!r}, not a definition, an atom contract, a declaration "
                                                  f"or an approved entry of ontology section 9"))
            if c.get("kind") == "required_conduct":
                subs = (("occasion", c.get("occasion_rating"), (c.get("occasion") or {}).get("event_quote")),
                        ("order", c.get("order_rating"), (c.get("order") or {}).get("anchor_quote")))
                if main is not None and main["kind"] == "missing_condition" and any(main is f for f in d["findings"]):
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
    extras = answer.get("rule_extra_conditions", [])
    for e, xid in zip(extras, extra_ids(answer, earlier_extra_ids(ctx))):
        _extra(e, main_ratings, ctx, d, xid)
    keyed = d.pop("_keyed_rows")
    _keyed(keyed, lambda f: _finding_identity(f, law))
    _keyed(d["holes"], lambda h: _hole_identity(h, law, hole_kind.get(id(h))))
    d["holes"] += [_row_hole(r) for r in keyed if not any(r is f for f in d["findings"])]
    d["clusters"] = clusters(d["findings"])
    return d


def candidates(answer, ctx):
    """The findings `derive` gives for `answer` (text, bytes or a parsed object), each marked
    `"candidate": true`; [] when it is no JSON object, fails the schema, or anything raises."""
    try:
        a = answer if isinstance(answer, dict) else _parse(answer)
        if not isinstance(a, dict) or schema_problems(a):
            return []
        return [dict(f, candidate=True) for f in derive(a, ctx if isinstance(ctx, dict) else {})["findings"]]
    except Exception:                                   # noqa: BLE001 - evidence only; never raises
        return []


def bounded_hole(h):
    """True for a hole a bounded policy may leave open: of kind cannot_rate or ungrounded, located and
    explained; or of kind conditional_difference, explained and bound to the law's words or to an
    obligation."""
    located = h.get("at") is not None or (h.get("kind") == CONDITIONAL_HOLE and bool(h.get("bound_to")))
    return h.get("kind") in BOUNDED_HOLES and located and isinstance(h.get("reason"), str) and bool(h["reason"].strip())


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
#: The dimension of an assessment, by a finding's item: a condition's main rating, its occasion or
#: order rating, or an obligation's combination.
DIMENSION = {"condition": "main", "occasion": "occasion", "order": "order", "combination": "combination"}
#: The three results of an old target in a new answer.
COVERED, PENDING, UNCOVERED = "covered", "pending", "uncovered"


def _key(f):
    return str(f.get("key") or _sha(f))


def _target_of(f, ctx):
    """(target key, (of, condition kind, source, [start, end], dimension)) of an old finding that stands
    on the law's decomposition, or None for one that does not (an added condition)."""
    t = f.get("target")
    if not isinstance(t, dict) or f.get("item") not in DIMENSION:
        return None
    at = f.get("at")
    at = list(at) if isinstance(at, (list, tuple)) else None
    kind = t.get("kind") if t.get("of") == "condition" else None
    parts = (t.get("of"), kind, t.get("quote_source"), at, DIMENSION[f["item"]])
    return json.dumps(parts, ensure_ascii=False), parts


def _located(ctx, src, quote, at):
    """Whether the span `at` is the place of `quote` in the source `src` as shown now."""
    return (isinstance(at, list) and len(at) == 3 and at[0] == src and src in ctx.get("sources", {})
            and all(type(n) is int for n in at[1:]) and 0 <= at[1] < at[2]
            and norm(ctx["sources"][src])[at[1]:at[2]] in _first_folded(norm(quote or "")))


def _items(answer, ctx):
    """The new answer's items a law target may correspond to: each condition and each obligation, with
    the span of its quote's resolved occurrence (None when the occurrence is not resolved: a quote that
    occurs more than once and names no occurrence, or one not found)."""
    out = []

    def where(x):
        src, q, occ = x.get("quote_source"), x.get("quote"), x.get("occurrence")
        if not isinstance(src, str) or src not in ctx.get("sources", {}):
            return None
        if occ is None and count(ctx["sources"][src], q or "") != 1:
            return None
        return span(ctx, src, q, occ)

    for _i, ob, _j, c in _conditions(answer):
        out.append({"of": "condition", "kind": c.get("kind"), "ob": ob, "c": c, "at": where(c)})
    for ob in answer.get("obligations", []):
        out.append({"of": "obligation", "kind": None, "ob": ob, "c": None, "at": where(ob)})
    return out


def _partner(item):
    return {"of": item["of"], "obligation": item["ob"].get("id"), "condition": item["c"].get("id") if item["c"] else None}


def _place_key(f):
    """The new-answer place a finding is attached to, in the form of `_partner` (serialised): its obligation
    id and, unless it judges an obligation's combination, its condition id."""
    comb = f.get("item") == "combination"
    return json.dumps({"of": "obligation" if comb else "condition", "obligation": f.get("obligation"),
                       "condition": None if comb else f.get("condition")}, sort_keys=True)


def _rating(item, dim):
    if dim == "combination":
        return item["ob"].get("combination")
    return item["c"] if dim == "main" else item["c"].get(f"{dim}_rating")


@dataclass(frozen=True)
class Match:
    """The result of one old target: `state` covered, pending or uncovered; `partner` the new item it
    corresponds to (`{"of", "obligation", "condition"}` ids of the new answer) when covered; `reason`
    why it is pending or uncovered; `involved` the new items a pending correspondence could not choose
    among; `findings` the keys of the old findings standing on it; `dimension` the target's."""
    state: str
    partner: dict | None = None
    reason: str = ""
    involved: tuple = ()
    findings: tuple = ()
    dimension: str | None = None

    def to_dict(self):
        return {"state": self.state, "partner": self.partner, "reason": self.reason, "findings": list(self.findings),
                "involved": [dict(p) for p in self.involved]}


def correspond(old_row, new_answer, ctx):
    """{target key: Match} of every distinct target the findings of `old_row` stand on in the law's
    decomposition, the one correspondence both `covers` and `finding_changes` read.

    A target is what an old finding was judged on: a condition (with its kind) or an obligation, the
    dimension of the assessment (main, occasion, order, or the obligation's combination), and the span
    `at` the harness located its quote at in its source. Its candidates are the new answer's items of
    the same kind of item, the same condition kind and the same source whose quote, at its resolved
    occurrence, spans the whole old interval (new start at or before old start, old end at or before
    new end). The place a finding names is its obligation id and, unless it is a combination finding,
    its condition id; a target names a place when all its findings name that one place. Then:
    - one candidate is chosen: the only one; or, among two or more, the only one at the place the
      target names; or, failing that, the only one whose span is the old span exactly. Two or more
      candidates with no such choice are pending: the correspondence is never chosen by quote length
      or by the order of the answer;
    - a chosen candidate that also spans another distinct old target of the same kind and dimension
      is this target's only when the target names its place and no such other target has a finding
      naming it; otherwise the target is pending;
    - a chosen candidate that is this target's makes it covered when its rating in the dimension is
      given and is not cannot_rate, and uncovered (not assessed) otherwise. A structural match is
      evidence only that the target is still placed and rated; it does not show that the rating
      answers the old problem;
    - no candidate, but an item of the same kind and dimension whose span overlaps the old one: pending,
      since the target may have been split or merged;
    - no overlap at all, a target whose span is no longer the place of its quote, or a finding with no
      target: uncovered, meaning the old target could not be confirmed as still assessed; this is not
      proof of a regression or of an omission by the reviewer.
    Added conditions are not targets here (see `finding_changes`)."""
    law = old_row.get("law_id")
    if law is not None and law != ctx.get("law_id"):
        raise ValueError(f"the earlier review is of {law!r}, the context of {ctx.get('law_id')!r}")
    targets, keys, places = {}, {}, {}
    for f in old_row.get("findings") or []:
        if _is_extra(f):
            continue
        got = _target_of(f, ctx)
        tk, parts = got if got else (json.dumps(["no target", _key(f)]), None)
        targets.setdefault(tk, parts)
        keys.setdefault(tk, []).append(_key(f))
        places.setdefault(tk, set()).add(_place_key(f))
    items = _items(new_answer, ctx)
    out = {}
    for tk, parts in targets.items():
        fs = tuple(keys[tk])
        if parts is None:
            out[tk] = Match(UNCOVERED, reason="the old finding names no target in the law's decomposition", findings=fs)
            continue
        of, kind, src, at, dim = parts

        def res(state, reason="", partner=None, involved=()):
            return Match(state, partner, reason, tuple(involved), fs, dim)
        quote = next((f.get("target") or {}).get("quote") for f in old_row["findings"] if _key(f) == fs[0])
        if not _located(ctx, src, quote, at):
            out[tk] = res(UNCOVERED, "the old target's span is not the place of its words in the source shown now")
            continue
        same = [x for x in items if x["of"] == of and x["kind"] == kind and x["at"] is not None and x["at"][0] == src]
        cands = [x for x in same if x["at"][1] <= at[1] and at[2] <= x["at"][2]]
        if not cands:
            part = [x for x in same if x["at"][1] < at[2] and at[1] < x["at"][2]]
            out[tk] = (res(PENDING, "new items overlap it without spanning it: it may have been split or merged",
                           involved=[_partner(x) for x in part]) if part
                       else res(UNCOVERED, "no new item of its kind and dimension overlaps its span"))
            continue
        named = places[tk] if len(places[tk]) == 1 else set()

        def at_named(x):
            return json.dumps(_partner(x), sort_keys=True) in named
        x = cands[0] if len(cands) == 1 else None
        if len(cands) > 1:
            by_ids = [c for c in cands if at_named(c)]
            exact = [c for c in cands if (c["at"][1], c["at"][2]) == (at[1], at[2])]
            x = by_ids[0] if len(by_ids) == 1 else exact[0] if len(exact) == 1 else None
        if x is None:
            out[tk] = res(PENDING, f"{len(cands)} new items span it; neither the place its findings name nor an exact "
                                   "span chooses one", involved=[_partner(c) for c in cands])
            continue
        others = [o for o, p in targets.items() if o != tk and p is not None and p[:3] == (of, kind, src) and p[4] == dim
                  and isinstance(p[3], list) and p[3] != at and x["at"][1] <= p[3][1] and p[3][2] <= x["at"][2]]
        claimed = any(json.dumps(_partner(x), sort_keys=True) in places[o] for o in others)
        a = _rating(x, dim)
        if others and not (at_named(x) and not claimed):
            out[tk] = res(PENDING, "the new item chosen for it also spans another old target of the same kind and "
                                   "dimension, and the places the findings name do not give it to this one alone",
                          involved=[_partner(x)])
        elif isinstance(a, dict) and a.get("rating") not in (None, "cannot_rate"):
            out[tk] = res(COVERED, partner=_partner(x))
        else:
            out[tk] = res(UNCOVERED, f"the new item chosen for it gives no {dim} rating, or cannot rate it")
    return out


@dataclass(frozen=True)
class Changes:
    """New against old findings (`finding_changes`): `new`, the new finding keys matched to no old one
    (a regression); `resolved`, old keys whose target is covered and that no new finding matches;
    `reviewed`, old keys whose target is covered and that a new finding matches (reviewed, not fixed);
    `pending` and `uncovered`, old keys whose target is so; `held`, new keys on an item a pending
    correspondence could not choose among (neither the same as an old finding nor new); `targets`,
    {target key: Match.to_dict()} as diagnostic evidence."""
    new: tuple = ()
    resolved: tuple = ()
    reviewed: tuple = ()
    pending: tuple = ()
    uncovered: tuple = ()
    held: tuple = ()
    targets: dict = field(default_factory=dict)

    def evidence(self):
        """The old targets that could not be confirmed, with why: what a later repair is shown."""
        return [dict(m, target=json.loads(t)) for t, m in self.targets.items() if m["state"] != COVERED]


def _is_extra(f):
    return f.get("kind") == "added_condition" and f.get("target") is None


def _extra_ident(f):
    """What makes an added condition the same as an earlier one: the node its location names (any path
    in it), the distinction it changes and its effect."""
    loc = f.get("location")
    return (loc.get("rule") if isinstance(loc, dict) else None, f.get("distinction_changed"), f.get("effect"))


def _extra_place(f):
    """`_extra_ident` and the path its location names: an added condition placed at the same path."""
    loc = f.get("location")
    return _extra_ident(f) + (loc.get("path") if isinstance(loc, dict) else None,)


def _ident(f):
    """What makes a new finding the same as an old one, beside its attachment to the partner: its kind,
    item and the distinction it says changed. The rule location is not part of it (a location shifts
    when another part of the rules changes); it stays in the record as evidence."""
    return (f.get("kind"), f.get("item"), f.get("distinction_changed"))


def finding_changes(old_row, new_row, new_answer=None, ctx=None):
    """`Changes` of `new_row`'s findings against `old_row`'s, on the correspondence `correspond` gives
    between the old targets and the answer `new_answer` that `new_row` was derived from. An answer anchored on
    `old_row` (`anchored_on`) is read by id instead (`anchored_changes`).

    A new finding is the same as an old one only when it is attached to the covered partner of the old
    finding's target (the same new obligation and condition ids), in the same item, with the same kind
    and the same `distinction_changed`; matching is one to one and keeps multiplicity, so two old
    findings and one new one in the same place leave one resolved. An old finding whose target is
    covered is resolved when no new finding matches it, and reviewed but not fixed when one does. A
    pending target's findings are neither: they wait, and a new finding on an item that correspondence
    could not choose among, in the same dimension, is held, not counted new. Every other new finding is
    new. Reasons, model ids and answer order play no part.

    An added condition has no words of the law to stand on, so it corresponds by the node its location
    names, whatever the path within it: an old one is reviewed but not fixed when the new answer has an
    added condition in the same node with the same `distinction_changed` and `effect`, matched one to
    one, and fixed when it has none left to match; a new one left unmatched is new. It is never pending
    or uncovered: every valid answer assesses the whole rendered rule for conditions the law does not
    state, so the rule side is always re-examined. What remains is the reviewer missing an equivalent
    rewrite, the same risk as in any of its ratings. An invalid answer is never coverage.

    A row carried without a new answer (`new_answer` None) is the old review again: its findings are
    reviewed when they are the old row's, else every old finding is uncovered and every new one new."""
    if new_answer is not None and anchored_on(old_row, ctx):
        return anchored_changes(old_row, new_row, new_answer, ctx)
    olds = list((old_row or {}).get("findings") or [])
    news = list((new_row or {}).get("findings") or [])
    if new_answer is None:
        if [_key(f) for f in news] == [_key(f) for f in olds]:
            return Changes(reviewed=tuple(_key(f) for f in olds))
        return Changes(new=tuple(sorted(_key(f) for f in news)), uncovered=tuple(_key(f) for f in olds))
    extra_old = Counter(_extra_ident(f) for f in olds if _is_extra(f))
    extra_new = Counter(_extra_ident(f) for f in news if _is_extra(f))
    corr = correspond(old_row, new_answer, ctx)
    by_place = {}
    for f in news:
        if _is_extra(f):
            continue
        by_place.setdefault((_place_key(f), DIMENSION.get(f.get("item"))), []).append(f)
    new_keys, resolved, reviewed, pending, uncovered, held = [], [], [], [], [], set()
    old_by_key = {_key(f): f for f in olds}
    for m in corr.values():
        if m.state == PENDING:
            pending += m.findings
            for p in m.involved:
                held |= {_key(f) for f in by_place.get((json.dumps(p, sort_keys=True), m.dimension), [])}
        elif m.state == UNCOVERED:
            uncovered += m.findings
    matched_new = set()
    for m in corr.values():
        if m.state != COVERED:
            continue
        there = by_place.get((json.dumps(m.partner, sort_keys=True), m.dimension), [])
        for k in m.findings:
            same = next((f for f in there if _ident(f) == _ident(old_by_key[k]) and _key(f) not in matched_new), None)
            if same is None:
                resolved.append(k)
            else:
                matched_new.add(_key(same))
                reviewed.append(k)
    for f in news:
        k = _key(f)
        if not _is_extra(f) and k not in matched_new and k not in held:
            new_keys.append(k)
    same_extra = extra_old & extra_new                    # one to one within a node, multiplicity kept
    for f in olds:
        if _is_extra(f):
            i = _extra_ident(f)
            (reviewed if same_extra[i] > 0 else resolved).append(_key(f))
            same_extra[i] -= 1
    unmatched = Counter(extra_old)
    for f in news:
        if _is_extra(f):
            i = _extra_ident(f)
            if unmatched[i] > 0:
                unmatched[i] -= 1
            else:
                new_keys.append(_key(f))
    return Changes(new=tuple(sorted(new_keys)), resolved=tuple(sorted(resolved)), reviewed=tuple(sorted(reviewed)),
                   pending=tuple(pending), uncovered=tuple(uncovered), held=tuple(sorted(held)),
                   targets={tk: m.to_dict() for tk, m in corr.items()})


@dataclass(frozen=True)
class Coverage:
    """Whether every old finding's target is covered (its truth value); the keys of those whose target
    is uncovered and of those whose target is pending; for each covered key the new answer's partner
    (`{"of", "obligation", "condition"}` ids); and the reason of each target that is not covered."""
    covered: bool
    uncovered: tuple = ()
    partners: dict = field(default_factory=dict)
    pending: tuple = ()
    reasons: dict = field(default_factory=dict)

    def __bool__(self):
        return self.covered


def covers(old_row, new_answer, ctx):
    """Coverage of the findings of `old_row` by the valid answer `new_answer`, read from `correspond`
    (from `correspond_anchored` for an answer anchored on `old_row`). An added condition is covered without a partner: every valid answer assesses the whole rendered rule
    for conditions the law does not state (`finding_changes` says whether it is fixed)."""
    uncovered, pending, partners, reasons = [], [], {}, {}
    corr = correspond_anchored(old_row, new_answer, ctx) if anchored_on(old_row, ctx) else correspond(old_row, new_answer, ctx)
    for tk, m in corr.items():
        if m.state == COVERED:
            partners.update({k: dict(m.partner) for k in m.findings})
            continue
        (pending if m.state == PENDING else uncovered).extend(m.findings)
        reasons[tk] = m.reason
    return Coverage(not uncovered and not pending, tuple(uncovered), partners, tuple(pending), reasons)


# ---------------------------------------------------------------------------------------------
# Anchored re-review: the earlier answer's items assessed again under their ids
# ---------------------------------------------------------------------------------------------
#: The id the harness gives an added condition the answer names no id for: `x<k>`, k the least positive
#: number whose id no other added condition of the answer and no earlier added condition shown takes.
EXTRA_ID = "x{}"
#: The kinds of item a withdrawal names.
WITHDRAWN_ITEMS = ("obligation", "condition", "extra")


def _earlier(ctx):
    e = ctx.get("earlier") if isinstance(ctx, dict) else None
    return e if isinstance(e, dict) else None


def earlier_extra_ids(ctx) -> list:
    """The ids of the earlier added conditions the context shows (none without `earlier`)."""
    e = _earlier(ctx) or {}
    return [x.get("id") for x in e.get("rule_extra_conditions") or [] if isinstance(x, dict)]


def extra_ids(answer, taken=()) -> list:
    """The id of each added condition of `answer`, in order: its own `id` where it gives one, else the
    least `x<k>` (`EXTRA_ID`) that no given id of the answer, no id already assigned and no id of `taken`
    takes. Deterministic in the answer and `taken`."""
    xs = [e for e in (answer.get("rule_extra_conditions") or []) if isinstance(e, dict)]
    given = [e.get("id") if isinstance(e.get("id"), str) and e.get("id") else None for e in xs]
    used, out, k = {g for g in given if g} | {t for t in taken if isinstance(t, str)}, [], 0
    for g in given:
        if g is None:
            k += 1
            while EXTRA_ID.format(k) in used:
                k += 1
            g = EXTRA_ID.format(k)
            used.add(g)
        out.append(g)
    return out


def earlier_items(answer, ctx) -> dict:
    """What a later anchored re-review is asked to assess again of the valid answer `answer`, judged on
    the context `ctx`: each obligation by its id, quote, quote_source and occurrence (the one the answer
    gave, else 1), with each of its conditions by id, kind, quote, quote_source and occurrence; and each
    added condition by its id (`extra_ids`, the ids `ctx` showed as earlier taken) and its location,
    resolved (`canonical_answer`). Nothing of a rating, a term, an occasion or an order is kept."""
    a = canonical_answer(answer, ctx)

    def place(x):
        return {"quote": x.get("quote"), "quote_source": x.get("quote_source"), "occurrence": x.get("occurrence") or 1}
    obs = [{"id": ob.get("id"), **place(ob),
            "conditions": [{"id": c.get("id"), "kind": c.get("kind"), **place(c)} for c in ob.get("conditions") or []]}
           for ob in a.get("obligations") or []]
    xs = [{"id": i, "location": e.get("location")}
          for e, i in zip(a.get("rule_extra_conditions") or [], extra_ids(a, earlier_extra_ids(ctx)))]
    return {"obligations": obs, "rule_extra_conditions": xs}


def locate_earlier(items, ctx) -> dict:
    """The earlier items (`earlier_items`) as a re-review on the context `ctx` shows them: an obligation or
    a condition is shown, with its span `at` (`span`), when its source is shown in `ctx` with kind law or
    definition and its quote is located there at its occurrence; one that is not is dropped (`dropped`,
    with why), an obligation with all its conditions. Every added condition is shown: whether the rules
    still impose it is the reviewer's to say."""
    kinds, obs, dropped = ctx.get("kinds") or {}, [], []
    for ob in items.get("obligations") or []:
        at = span(ctx, ob.get("quote_source"), ob.get("quote"), ob.get("occurrence")) \
            if kinds.get(ob.get("quote_source")) in QUOTE_KINDS else None
        if at is None:
            dropped.append({"item": "obligation", "obligation": ob.get("id"), "condition": None,
                            "why": "its words are not located in a law or definition shown now"})
            continue
        conds = []
        for c in ob.get("conditions") or []:
            cat = span(ctx, c.get("quote_source"), c.get("quote"), c.get("occurrence")) \
                if kinds.get(c.get("quote_source")) in QUOTE_KINDS else None
            if cat is None:
                dropped.append({"item": "condition", "obligation": ob.get("id"), "condition": c.get("id"),
                                "why": "its words are not located in a law or definition shown now"})
            else:
                conds.append(dict(c, at=cat))
        obs.append(dict(ob, at=at, conditions=conds))
    return {"obligations": obs, "rule_extra_conditions": [dict(x) for x in items.get("rule_extra_conditions") or []],
            "dropped": dropped}


def shown_items(located) -> dict:
    """The earlier items as the prompt shows them: `locate_earlier`'s obligations and added conditions
    without their spans."""
    return {"obligations": [{**{k: v for k, v in ob.items() if k not in ("at", "conditions")},
                             "conditions": [{k: v for k, v in c.items() if k != "at"} for c in ob.get("conditions") or []]}
                            for ob in located.get("obligations") or []],
            "rule_extra_conditions": [dict(x) for x in located.get("rule_extra_conditions") or []]}


def _withdrawals(answer):
    """{("obligation", o) | ("condition", o, c) | ("extra", x): reason} of the answer's withdrawals."""
    out = {}
    for w in answer.get("withdrawn") or []:
        if not isinstance(w, dict):
            continue
        item = w.get("item")
        key = (item, w.get("obligation")) if item == "obligation" else (item, w.get("obligation"), w.get("condition")) \
            if item == "condition" else (item, w.get("extra"))
        out.setdefault(key, w.get("reason"))
    return out


def anchored_problems(answer, ctx) -> list:
    """The problems of an answer against the earlier items its context shows (`ctx["earlier"]`, from
    `locate_earlier`); [] = none. Every answer: an added condition's `id` is given once at most. Without
    earlier items, `withdrawn` must be empty. With them:
    - each withdrawal names an earlier item shown (an obligation by id; a condition by its obligation's
      and its own id; an added condition by id), once;
    - each earlier obligation is given again under its id or withdrawn, not both; given, its quote_source
      is the same and its quote, at its occurrence, has the earlier span `at`;
    - each earlier condition of an obligation given again is given again in that obligation under its id
      or withdrawn (a withdrawn obligation withdraws its conditions), not both; given, with the same kind
      and quote_source, and its quote, at its occurrence, at the earlier span;
    - each earlier added condition is given again under its id or withdrawn, not both."""
    out, e = [], _earlier(ctx)
    given = [x.get("id") for x in answer.get("rule_extra_conditions") or [] if isinstance(x, dict) and x.get("id") is not None]
    out += [f"rule_extra_conditions: the id {i!r} is given {given.count(i)} times" for i in sorted(set(given)) if given.count(i) > 1]
    wd = [w for w in answer.get("withdrawn") or [] if isinstance(w, dict)]
    if e is None:
        return out + (["withdrawn lists items, but the review was shown no earlier items"] if wd else [])
    eobs = {o.get("id"): o for o in e.get("obligations") or []}
    exs = set(earlier_extra_ids(ctx))
    seen = set()
    for k, w in enumerate(wd):
        item, where = w.get("item"), f"withdrawn[{k}]"
        if item == "obligation":
            key, known = (item, w.get("obligation")), w.get("obligation") in eobs
        elif item == "condition":
            key = (item, w.get("obligation"), w.get("condition"))
            known = w.get("condition") in {c.get("id") for c in (eobs.get(w.get("obligation")) or {}).get("conditions") or []}
        else:
            key, known = (item, w.get("extra")), w.get("extra") in exs
        if not known:
            out.append(f"{where}: names no earlier {item} shown")
        elif key in seen:
            out.append(f"{where}: withdraws the earlier {item} {key[1:]!r} again")
        seen.add(key)
    obs = {ob.get("id"): ob for ob in answer.get("obligations") or [] if isinstance(ob, dict)}

    def same_place(x, ex):
        return x.get("quote_source") == ex.get("quote_source") and \
            span(ctx, x.get("quote_source"), x.get("quote"), x.get("occurrence")) == list(ex.get("at") or [])
    for oid, eo in eobs.items():
        ob = obs.get(oid)
        if ("obligation", oid) in seen:
            if ob is not None:
                out.append(f"the earlier obligation {oid!r} is both given again and withdrawn")
            continue
        if ob is None:
            out.append(f"the earlier obligation {oid!r} is neither given again nor withdrawn")
            continue
        if not same_place(ob, eo):
            out.append(f"the earlier obligation {oid!r} is given again on other words than its earlier quote, source and occurrence")
        conds = {c.get("id"): c for c in ob.get("conditions") or [] if isinstance(c, dict)}
        for ec in eo.get("conditions") or []:
            cid, c = ec.get("id"), conds.get(ec.get("id"))
            if ("condition", oid, cid) in seen:
                if c is not None:
                    out.append(f"the earlier condition ({oid!r}, {cid!r}) is both given again and withdrawn")
            elif c is None:
                out.append(f"the earlier condition ({oid!r}, {cid!r}) is neither given again in its obligation nor withdrawn")
            elif c.get("kind") != ec.get("kind"):
                out.append(f"the earlier condition ({oid!r}, {cid!r}) is given again as {c.get('kind')!r}, not {ec.get('kind')!r}")
            elif not same_place(c, ec):
                out.append(f"the earlier condition ({oid!r}, {cid!r}) is given again on other words than its earlier quote, "
                           "source and occurrence")
    for x in sorted(exs):
        if ("extra", x) in seen:
            if x in given:
                out.append(f"the earlier added condition {x!r} is both given again and withdrawn")
        elif x not in given:
            out.append(f"the earlier added condition {x!r} is neither given again nor withdrawn")
    return out


def anchored_on(old_row, ctx) -> bool:
    """Whether the answer judged on `ctx` was asked to assess again the items of the answer `old_row` was
    derived from: the context shows earlier items taken from an answer whose digest is the row's
    `answer_sha`."""
    e = _earlier(ctx)
    return e is not None and bool(e.get("answer_sha")) and (old_row or {}).get("answer_sha") == e.get("answer_sha")


def item_of(entry):
    """The item of the law's decomposition a finding, a hole or a note stands on, by its ids: ("extra", id) for
    an added condition, ("obligation", id) for an obligation's combination, ("condition", obligation id,
    condition id) for a condition, its occasion, its order or one of its terms; None when it names no such
    item (an added condition's hole carries no id)."""
    if not isinstance(entry, dict):
        return None
    item, o, c = entry.get("item"), entry.get("obligation"), entry.get("condition")
    if item == "extra":
        return ("extra", entry["extra"]) if entry.get("extra") else None
    if item == "combination":
        return ("obligation", o) if o is not None else None
    if item in ("condition", "occasion", "order", "term"):
        return ("condition", o, c) if o is not None and c is not None else None
    return None


#: The lists of a row whose entries the row rated a deviation or a hole (`rated_items`, `rated_places`).
RATED_LISTS = ("findings", "holes", "notes", "reading_dependent", "parameter_disputes", "corpus_questions")


def rated_items(old_row, ctx) -> set:
    """The earlier items an answer judged on `ctx`, anchored on `old_row` (`anchored_on`), is shown again
    (`item_of` ids) that `old_row` already rated a deviation or a hole: those its findings, its holes, its
    notes (a sample's own or one sample's only, a re-check's included) and its other unapproved differences
    (reading-dependent rows, parameter disputes, corpus questions) stand on. An item not shown again, or new
    in the answer, is in none; so is every item when the answer is not anchored on the row."""
    if not anchored_on(old_row, ctx):
        return set()
    e = _earlier(ctx)
    shown = {("extra", x) for x in earlier_extra_ids(ctx)}
    for ob in e.get("obligations") or []:
        shown.add(("obligation", ob.get("id")))
        shown |= {("condition", ob.get("id"), c.get("id")) for c in ob.get("conditions") or []}
    rows = [x for k in RATED_LISTS for x in old_row.get(k) or []]
    return {i for i in map(item_of, rows) if i in shown}


def rating_place(entry):
    """Where a deviation or a hole stands in the law's words, whatever item id it carries: its span `at`
    (source, start, end) and the distinction it says changed; a hole, which names no distinction, by its
    kind instead. None for an entry without a span."""
    s = _hole_span(entry)
    if s is None:
        return None
    dc = entry.get("distinction_changed")
    return (s, dc) if dc else (s, None, entry.get("kind"))


def rated_places(old_row, ctx) -> set:
    """The places (`rating_place`) of every deviation and hole `old_row` rated, in the lists `rated_items`
    reads (its listed findings, those a re-check resolves among them, its holes, its notes of any sample, a
    re-check's included, and its other unapproved differences), for an answer judged on `ctx` and anchored on
    the row (`anchored_on`); none otherwise. Unlike `rated_items` it reads no id, so an item of a sample's own
    that the anchored context does not show again, or an old difference rated again under a new id, is read
    by the words it stands on."""
    if not anchored_on(old_row, ctx):
        return set()
    return {p for p in (rating_place(x) for k in RATED_LISTS for x in old_row.get(k) or [] if isinstance(x, dict)) if p is not None}


def rated_as_items(old_row, new_row, reviewed, ctx) -> set:
    """The items (`item_of` ids) that `new_row`'s findings, judged on `ctx` and anchored on `old_row`, rate the
    row's still-listed added conditions as: for each listed added-condition finding whose key is in
    `reviewed` (flagged again under its id, so still listed), the condition its finding in `new_row` names
    in its kept `rated_as`. The added condition and that condition are one difference the row already
    holds. None for an answer not anchored on the row."""
    if not anchored_on(old_row, ctx):
        return set()
    keep = set(reviewed)
    still = {f.get("extra") for f in old_row.get("findings") or [] if _is_extra(f) and f.get("extra") and _key(f) in keep}
    out = set()
    for g in (new_row or {}).get("findings") or []:
        ra = g.get("rated_as") if isinstance(g, dict) else None
        if _is_extra(g) and g.get("extra") in still and isinstance(ra, dict) and ra.get("obligation") is not None \
                and ra.get("condition") is not None:
            out.add(("condition", ra["obligation"], ra["condition"]))
    return out


def resolved_items(old_row, ctx) -> set:
    """(item id, item) of each finding an earlier re-check resolved (`old_row`'s `resolved_findings`), for an
    answer judged on `ctx` and anchored on the row; none otherwise. Flagging such an item again in the same
    item kind reintroduces what a repair removed."""
    if not anchored_on(old_row, ctx):
        return set()
    return {(i, x.get("item")) for x in old_row.get("resolved_findings") or [] if isinstance(x, dict)
            for i in [item_of(x)] if i is not None}


def _place_of(f):
    """(obligation id, condition id or None for a combination) a finding stands on."""
    return f.get("obligation"), None if f.get("item") == "combination" else f.get("condition")


def correspond_anchored(old_row, new_answer, ctx):
    """{target key: Match} of every distinct target the findings of `old_row` stand on, read by id in
    an answer anchored on that row (`anchored_on`). A target is an earlier item, by its obligation id
    and (but for a combination) its condition id, and the dimension assessed. It is:
    - uncovered when the item was not shown again (its words are not located now: `dropped`), when the
      old finding's span is not the item's span shown now, when the answer withdrew it or its
      obligation (the reason given is kept), or when the item given again gives no rating in the
      dimension or cannot rate it;
    - covered otherwise, its partner the item given again under the same ids.
    Nothing is pending: the ids decide. Added conditions are not targets here (`anchored_changes`)."""
    law = old_row.get("law_id")
    if law is not None and law != ctx.get("law_id"):
        raise ValueError(f"the earlier review is of {law!r}, the context of {ctx.get('law_id')!r}")
    e = _earlier(ctx) or {}
    shown = {}
    for ob in e.get("obligations") or []:
        shown[(ob.get("id"), None)] = ob
        shown.update({(ob.get("id"), c.get("id")): c for c in ob.get("conditions") or []})
    wd = _withdrawals(new_answer)
    obs = {ob.get("id"): ob for ob in new_answer.get("obligations") or [] if isinstance(ob, dict)}
    targets, keys, ats = {}, {}, {}
    for f in old_row.get("findings") or []:
        if _is_extra(f):
            continue
        dim = DIMENSION.get(f.get("item"))
        tk = json.dumps({"obligation": _place_of(f)[0], "condition": _place_of(f)[1], "dimension": dim}, sort_keys=True)
        targets.setdefault(tk, (_place_of(f), dim))
        keys.setdefault(tk, []).append(_key(f))
        ats.setdefault(tk, f.get("at"))
    out = {}
    for tk, ((oid, cid), dim) in targets.items():
        fs = tuple(keys[tk])

        def res(state, reason="", partner=None):
            return Match(state, partner, reason, (), fs, dim)
        anchor = shown.get((oid, cid))
        at = ats[tk]
        if dim is None or anchor is None:
            out[tk] = res(UNCOVERED, "its earlier item was not shown again: its words are not located in what is shown now")
        elif not isinstance(at, (list, tuple)) or list(at) != list(anchor.get("at") or []):
            out[tk] = res(UNCOVERED, "the old target's span is not the place of its earlier item's words shown now")
        elif ("obligation", oid) in wd or ("condition", oid, cid) in wd:
            why = wd.get(("obligation", oid)) or wd.get(("condition", oid, cid))
            out[tk] = res(UNCOVERED, f"the review withdrew its earlier item: {why}")
        else:
            ob = obs.get(oid)
            c = next((x for x in (ob or {}).get("conditions") or [] if isinstance(x, dict) and x.get("id") == cid), None)
            if ob is None or (cid is not None and c is None):
                out[tk] = res(UNCOVERED, "its earlier item is not given again")
                continue
            item = {"of": "condition" if cid is not None else "obligation", "ob": ob, "c": c}
            a = _rating(item, dim)
            out[tk] = (res(COVERED, partner=_partner(item)) if isinstance(a, dict) and a.get("rating") not in (None, "cannot_rate")
                       else res(UNCOVERED, f"its earlier item given again gives no {dim} rating, or cannot rate it"))
    return out


def anchored_changes(old_row, new_row, new_answer, ctx, extra_place: bool = False):
    """`Changes` of `new_row`'s findings against `old_row`'s, for an answer anchored on `old_row`
    (`anchored_on`), read by id through `correspond_anchored`:
    - an old finding whose target is covered is reviewed, not fixed, when a new finding stands on its
      partner in the same dimension (whatever its kind or the distinction it names: the same item of the
      law still differs from the rules), matched one to one; else resolved. An uncovered target's
      findings are uncovered; nothing is pending or held;
    - an old added condition carrying its id (`extra`) is reviewed when a new added-condition finding
      carries the same id, matched one to one, and resolved otherwise (the answer withdrew it, or gives
      it again without a finding). An old added condition without an id is matched as `finding_changes`
      matches one, against the new added-condition findings left, and with `extra_place` only one at the
      same path of the same node (`_extra_place`);
    - every new finding left unmatched is new."""
    olds = list((old_row or {}).get("findings") or [])
    news = list((new_row or {}).get("findings") or [])
    corr = correspond_anchored(old_row, new_answer, ctx)
    by_place = {}
    for f in news:
        if not _is_extra(f):
            o, c = _place_of(f)
            p = {"of": "obligation" if c is None else "condition", "obligation": o, "condition": c}
            by_place.setdefault((json.dumps(p, sort_keys=True), DIMENSION.get(f.get("item"))), []).append(f)
    resolved, reviewed, uncovered, matched = [], [], [], set()
    for m in corr.values():
        if m.state != COVERED:
            uncovered += m.findings
            continue
        there = by_place.get((json.dumps(m.partner, sort_keys=True), m.dimension), [])
        for k in m.findings:
            same = next((f for f in there if _key(f) not in matched), None)
            if same is None:
                resolved.append(k)
            else:
                matched.add(_key(same))
                reviewed.append(k)
    new_x = [f for f in news if _is_extra(f)]
    left = []
    for f in olds:
        if not _is_extra(f):
            continue
        x = f.get("extra")
        same = next((g for g in new_x if x is not None and g.get("extra") == x and _key(g) not in matched), None) if x else None
        if same is not None:
            matched.add(_key(same))
            reviewed.append(_key(f))
        elif x:
            resolved.append(_key(f))
        else:
            left.append(f)
    ident = _extra_place if extra_place else _extra_ident
    for f in left:
        same = next((g for g in new_x if _key(g) not in matched and ident(g) == ident(f)), None)
        if same is not None:
            matched.add(_key(same))
            reviewed.append(_key(f))
        else:
            resolved.append(_key(f))
    new = [_key(f) for f in news if _key(f) not in matched]
    return Changes(new=tuple(sorted(new)), resolved=tuple(sorted(resolved)), reviewed=tuple(sorted(reviewed)),
                   uncovered=tuple(uncovered), targets={tk: m.to_dict() for tk, m in corr.items()})


# ---------------------------------------------------------------------------------------------
# Two samples: the first answer's findings and holes that the second holds at the same place
# ---------------------------------------------------------------------------------------------
def _hole_span(h):
    at = h.get("at") if isinstance(h, dict) else None
    if isinstance(at, (list, tuple)) and len(at) == 3 and all(isinstance(x, int) and not isinstance(x, bool) for x in at[1:]):
        return at[0], at[1], at[2]
    return None


def hole_key(h) -> str:
    """A hole's stable key (a hole without one by its content)."""
    return str(h.get("key")) if isinstance(h, dict) and h.get("key") else json.dumps(h, sort_keys=True)


def same_hole(a, b, by_item: bool = False) -> bool:
    """Whether the holes `a` and `b` are the same hole: the same key; or the same kind located in the same
    source on overlapping spans (each starts before the other ends: a reviewer may quote the same words
    with a different span, and a hole's key includes its span); or, with `by_item` (two answers whose
    items share their ids), the same kind on the same item (obligation, condition and item, the
    obligation given)."""
    if hole_key(a) == hole_key(b):
        return True
    if not isinstance(a, dict) or not isinstance(b, dict) or a.get("kind") != b.get("kind"):
        return False
    s, o = _hole_span(a), _hole_span(b)
    if s and o and s[0] == o[0] and s[1] < o[2] and o[1] < s[2]:
        return True
    return by_item and a.get("obligation") is not None and \
        (a.get("item"), a.get("obligation"), a.get("condition")) == (b.get("item"), b.get("obligation"), b.get("condition"))


def single_note(row, sample: int, entry: str) -> dict:
    """A finding or a hole of one sample that the other sample does not hold, as a note (`SINGLE_SAMPLE`)."""
    return {**row, "why": SINGLE_SAMPLE, "sample": sample, "entry": entry}


def combine_samples(first: dict, second: dict, second_answer, second_ctx, policy: str, extra_place: bool = False) -> dict:
    """{"findings", "holes", "notes", "clusters", "disposition", "agreed"} of a review of two valid samples
    (module docstring): `first` and `second` their judgments (`findings`, `holes`; the first with its
    `answer_sha` and `assessed`), `second_answer` the second answer and `second_ctx` the context it was
    judged on. `notes` are the `single_sample` notes only; `agreed` the keys of the first's findings kept.
    `extra_place` matches an added condition of the first that carries no shared id only to one of the
    second at the same path (`anchored_changes`)."""
    anchored = anchored_on(first, second_ctx)
    f1, f2 = list(first.get("findings") or []), list(second.get("findings") or [])
    if anchored:
        ch = anchored_changes(first, second, second_answer, second_ctx, extra_place)
        agreed, alone = set(ch.reviewed), set(ch.new)
    else:
        agreed, alone = set(), {_key(f) for f in f2}
    findings = [f for f in f1 if _key(f) in agreed]
    notes = [single_note(f, 0, "finding") for f in f1 if _key(f) not in agreed]
    notes += [single_note(f, 1, "finding") for f in f2 if _key(f) in alone]
    h1, h2 = list(first.get("holes") or []), list(second.get("holes") or [])
    holes = [h for h in h1 if any(same_hole(h, g, anchored) for g in h2)]
    notes += [single_note(h, 0, "hole") for h in h1 if not any(h is k for k in holes)]
    notes += [single_note(g, 1, "hole") for g in h2 if not any(same_hole(h, g, anchored) for h in h1)]
    derived = {"findings": findings, "holes": holes, "assessed": int(first.get("assessed") or 0)}
    return {"findings": findings, "holes": holes, "notes": notes, "clusters": clusters(findings),
            "disposition": disposition([], derived, policy), "agreed": sorted(agreed)}
