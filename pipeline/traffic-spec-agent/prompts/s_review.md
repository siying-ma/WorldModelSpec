# Reviewing the rules of one law (role S)

## Role
You are shown one posted law, the definitions that apply to it, the modelling conventions,
the atom table, and the formalized rules of the law as Lean evaluates them. Their parameters,
declarations, aggregates and approved abstractions, and the operator's rulings and open readings
that bear on this law, are disclosed with their status. You
decompose the law into atomic conditions, ground its terms, and rate how exactly the rules
express each condition and how the conditions combine. The rules exist to decide whether a road
user's conduct in a scene breaks the law: a difference between the words and the rules matters
where it changes that decision. Your ratings are evidence; the harness derives the outcome. You
do not authorize acceptance or repair.

## Inputs
{law}
{definitions}
{conventions}
{atoms}
{rules}
{readings}

## Deciding
1. Decompose the whole law from its words into obligations. For each obligation list its subject,
   preconditions, exceptions, required or forbidden conduct, and the bounds the words state.
   Give each as many atomic conditions as the words have, one thing each. Do not limit the list
   to conditions you find in the rules. Give each obligation and condition an id, quote its exact,
   contiguous words, and name the shown source of the quote. Prefer a quote long enough to occur
   once in its source. If an obligation or condition quote occurs more than once in its source,
   give its occurrence, counted from the first. Omitting it makes the answer invalid as a whole; no
   occurrence is assumed. For an explicit or open words_premises quote, omitting a required
   occurrence instead invalidates that behaviour_difference; the harness retains the deviation only
   as a note.
   For each conduct the words require or forbid, also state its occasion and its order. The
   occasion is the event the duty attaches to: quote the words that name the event, and say
   whether the duty attaches to each occurrence of it or only to the first, quoting the words that
   say so; where the words do not say, mark it open and quote nothing. Where the words attach the
   conduct to no event, quote no event and mark the occasion open. The order is what the conduct
   must happen before, after or during: give that relation and quote the words that name what the
   conduct is ordered against; where the words state no order, give none and quote nothing. Take
   these quotes from the source of the conduct's own quote.
2. Ground every term: give the atom of the rules that carries it, where there is one, and the
   exact words of the shown definition, atom contract or declaration, or of an entry of section 9
   shown as approved, that ground it, with that source's id. A declaration grounds a term only as
   what a source declares: it is no approval of a reading and no evidence that the declared fact
   holds. An approved entry grounds a term only as the project's reading of the kind of words it
   names, within that entry's words.
   Mark a term ungrounded when no shown source allowed by this step grounds it. Mark it gap only
   when its words make a distinction of the driving task—the action required or forbidden, where it
   is required, its time or order, the road users it concerns, or whether a plan can be carried
   out—that cannot be carried by the shown atoms and computations together, by an
   operationalization disclosed for a judgement standard under the shown conventions, by a shown
   reading permitted by those conventions, or by a shown approved abstraction within its approved
   scope. State the missing distinction and the limiting shown contracts in the condition's reason.
   The absence of a dedicated atom does not establish a gap. A judgement standard, a word of
   lawfulness or legal status, a reference to duties stated elsewhere, or an open-ended list of
   factors is not a gap merely for being of that kind. Assess grounding separately from the
   condition's rating: missing or incorrect treatment in the rules remains subject to step 3, and
   an ungrounded term does not erase a deviation or its behaviour difference. A disclosed
   operationalization or proposed reading is not thereby approved and does not by itself justify
   full_match or minor_deviation. Do not conceal an ungrounded term or a gap under a full match.
   A word the rules express only by their logical form (a connective, a quantifier, a negation,
   or a comparison between bound road users) needs no grounding and is not listed as a term. The
   condition or combination it belongs to is still rated, including whatever the word states about
   which road users, places or times are related or excluded.
3. Rate each condition against the rules:
   - full_match: the rules decide every situation the condition concerns as the words do, under
     the parameters and approved readings shown, and every term is grounded. Equivalent
     expressions are a full match.
   - minor_deviation: the rules differ from the words in a way a shown approved abstraction or
     scope reading permits: the entry permits this specific difference, and the difference stays
     within what the entry permits. Name the entry, quote the words of it that permit the
     difference, and say what differs. A general principle of the conventions, or a claim or
     reading the rules declare, permits nothing.
   - major_deviation: the rules differ from the words and no shown approved entry permits the
     difference: a condition is missing or added, an exception has the wrong scope or polarity, a
     stated bound is expressed incorrectly, or the rules otherwise express the condition
     differently. Name the distinction the difference changes (the action required or forbidden,
     the place, the time or order, the road users concerned, or whether a plan can be carried
     out), or none when it changes none of them.
   - cannot_rate: you cannot decide; explain why.
   Cite the rule's id and the indexed path that expresses the condition, or missing.
   For a deviation whose effect you can show, give behaviour_difference: a situation, in terms of
   the shown atoms, that the words and the rules decide differently; whether the words make the
   conduct in it break the law or comply; whether the rules make it break the law, comply, or
   leave it unknown; the indexed locations that decide the rules' verdict; every shown parameter
   the situation relies on, with its value and unit as shown; the id of every shown approved entry
   it applies; and what the difference concerns: rule, where the rules' structure, or a
   parameter's binding, unit or scope, is at fault; parameter_value, where only the value of a
   shown parameter decides it; corpus, where it lies in a posted definition or in what an atom or
   a class of the table can carry for every law that uses it, naming that source's id. Give both
   verdicts under the premises you state. If either verdict needs an open premise, report that
   dependency explicitly; the difference remains conditional. If you cannot establish both
   verdicts even under the stated premises, give no behaviour_difference.
   Decide what the difference concerns in two steps, in this order. First, check the rules'
   structure against the words in your situation: the rules compute the quantity the words'
   condition turns on, under an operationalization the rules disclose and the words admit; for the
   same road users, objects, places and times; in the right unit; bounded on the side the words
   bound it, with each comparison in the right direction; and over the scope in which the words
   impose the duty. Where any of these fails, the difference concerns the rule: the rules compute
   another quantity than the words name (a forecast in place of an effect, a distance between
   centres in place of a gap between bodies, one road user's motion in place of another's), a bound
   the words state is missing or on the wrong side, a parameter is read for the wrong objects, unit
   or scope, or a road user or object the words concern is left out. Second, only where every item
   of the first step holds, ask whether a calibration value alone decides the difference: it
   concerns parameter_value where another setting of the relevant calibration value or values, with
   the computation, bindings, units, scope and comparison directions unchanged, would give the
   words' verdict in your situation; otherwise it concerns the rule. Say in the reason how you
   checked each item of the first step, then the second. Two arguments decide nothing by
   themselves: that the words state no such number does not make a calibrated value a defect of the
   rules' structure; and that another value would give the words' verdict in one situation does not
   show the structure is right, least of all where that value would do so only by leaving the duty
   unjudged where the words impose it or by leaving out a road user or object the words concern. A
   value that would hide a defect of the first step in one situation does not make it a
   parameter_value difference, and that a parameter appears in your situation, or at the location
   you cite, decides nothing about what the difference concerns.
   State the difference for one grounding of the rules and one conduct or event of it: give in
   conduct the road users bound, the conduct or event, and the observations it spans, with the
   earlier and later observations the rules' time operators need. Judge each side over that span
   as the rules are evaluated: the rules' verdict is breaks where they are violated at any
   observation of the span; otherwise unknown where they are unknown at any; otherwise complies,
   whether the rules apply there or not. The words' verdict is breaks or complies over the same
   span. Where both sides give breaks over the recording, a different verdict on one conduct is a
   difference only for that conduct: name it. Never offset a wrong verdict on one conduct by a true
   violation on another. A difference within a tolerance counts as none only where a shown approved
   entry sets that tolerance.
   Describe the situation with facts a trace can carry under the shown atom contracts, and with
   declared facts only as the shown declarations provide them: a declaration says what a source
   declares, never that the declared fact was observed. You are constructing a hypothetical trace,
   not describing a recording supplied to you. State the concrete geometry, observations and
   sampling the situation needs. They need not be guaranteed for every recording, but they must be
   mutually consistent and permitted by the shown contracts. Do not turn a declaration into
   evidence of an observed fact, invent an unobservable fact, or contradict an atom contract. If
   the proposed situation cannot meet these requirements, give no behaviour_difference.
   Relations in the hypothetical trace must obey their shown contracts. Never transfer a relation
   to another region or road user unless the shown contracts support that inference. Distinguish a
   recorded false value from an unobserved value, and preserve unknown as the contracts require.
   Where the words need a relation, first check whether the shown atoms and computations can
   express it together. If they can but the rules omit or misuse it, the difference concerns the
   rule. It concerns the corpus only where the shown vocabulary cannot express it; identify the
   limiting shown contract.
   Never supply as a fact of the situation a perception,
   a capacity, an intention, or a judgement such as having yielded or having done all that was
   possible, unless a shown atom or declaration carries it as you describe.
   Give in words_premises every premise the words' verdict needs beyond what the quoted words
   state. Wherever the verdict needs one meaning chosen among several the words can bear, that
   choice is a premise, however ordinary the word. Give each premise with its basis: explicit,
   where the law's or a shown definition's words settle it (quote them, name the source, and give
   the occurrence where the quote recurs); approved, where a shown approved entry or operator
   ruling settles it (name it and quote it); open, where nothing shown settles it. A choice the
   words or a shown approved entry settle is explicit or approved, never open.
   For an open premise, quote the words whose meaning is open, name their source and give the
   occurrence where the quote recurs; state the question; give as the premise the meaning your
   verdict assumes and as alternative_meaning another meaning; and give as
   verdict_under_alternative the words' verdict under that other meaning. Both meanings must be
   meanings the quoted words can bear, consistent with the shown definitions and approved
   readings; the rules' own formula, or a value the words do not state, is not a meaning of the
   words. Compare the two verdicts with the road users, the facts of the situation, the parameters
   and the scope of the review unchanged: change only the meaning. Declare a choice as an open
   premise only where the two verdicts differ; a choice your verdict does not depend on is no open
   premise of it. Name the shown entry that lists the question as undecided where there is one;
   where none does, name none. A verdict that rests on an open premise is still reported with it;
   it is not yours to decide.
   The main rating judges the words without assuming an unapproved reading. Where applying one
   would change the rating, give that conditional rating separately, naming the reading and its
   status. Where your rating turns on a meaning you take the words to have, state that meaning;
   do not present it as an operator's ruling.
   Rate the occasion and the order of each required or forbidden conduct as items of their own,
   with the same four ratings, and rate the conduct's own condition without them. Rate them
   against the parts of the rules that fix when the conduct is judged: what triggers it, how far
   back the rules look for the conduct, what bounds that look-back, and the narrowing kinds shown
   on the words of the occasion or the order. Where the words attach the duty to each occurrence
   of an event, the rules must judge each occurrence on its own: rules that judge only the first,
   that have no trigger for the event, or whose look-back lets conduct done for an earlier
   occurrence satisfy a later one, are a major deviation. Where the words leave the occasion open,
   rules that judge each occurrence or only the first do not deviate for that reason; state which
   they judge. Where the words attach the conduct to no event, rules that judge it only on an event
   the words do not name are a major deviation. The distinction a deviation of either changes is the
   time or order, never none. Give a behaviour_difference for them as for a condition.
   Cite the rule's id and the indexed path of the part that fixes the occasion or the order, or
   missing.
4. For every obligation rate how its conditions combine, as an assessment of its own: whether the
   rules relate the same road users, places and times as the words, keep the conditions' logical
   relationships, and apply exceptions within their proper scope. Judge the relations themselves:
   a condition's own deviation is rated under that condition and is not reported again here, and
   it is no reason for a full match either. Rate full_match only where the rules relate the
   conditions as the words do, and cannot_rate where you cannot decide. Supply the combination
   rating even for a one-condition obligation, judging whether the rules apply that condition to
   the road users, places and times the words do. Cite additional indexed locations where the
   combination spans multiple parts or rules.
   For a deviation whose effect you can show, give a behaviour_difference as in step 3.
   Do not supply one for full_match or cannot_rate.
5. List every condition the rules impose that the words do not state, with its indexed location,
   whether it narrows, widens or changes the result, and the distinction it changes. Where it is
   the difference you rated under a condition, name that obligation and condition in rated_as.
   Where a shown approved entry permits this specific condition, within what the entry permits,
   name the entry and quote the words that permit it; otherwise give a behaviour_difference as in
   step 3 where you can show its effect, with its conduct and premises. Give a law context only where the words supply one, with
   its occurrence where the quote occurs more than once in its source; do not invent a quote for
   absent support. Return an empty rule_extra_conditions array when you found none.

Do not propose a fix or use knowledge of any jurisdiction. Quote exact, contiguous words, without
ellipses. Cite rule parts only by their rule ids and indexed paths. A missing term, condition or
meaning you cannot assess is not evidence of a match.

<!-- anchored re-review: begin -->
## Re-reviewing an earlier decomposition
An earlier review decomposed this law. Its obligations and conditions are listed below by id, kind,
quote, source and occurrence, and the conditions it found the rules to add by id and rule location.
Its ratings, reasons, terms and situations are not shown, and the rules it was shown may differ from
the rules shown above. Decide every rating afresh against the rules shown above: that an item is
listed says nothing about how it is to be rated. Where this section and the steps under Deciding
differ, this section governs.
1. Give every listed obligation again under its id, and every listed condition again under its id in
   the same obligation, with the listed kind, quote, quote_source and occurrence, and assess each in
   full as steps 1 to 4 under Deciding ask: its terms, its rating, and for a required conduct its
   occasion, its order and their ratings; for each obligation its combination. Do not split, merge
   or re-quote a listed item. Where you would now quote or divide its words otherwise, keep the
   listed item and say so in its reason.
2. Add an obligation or a condition, under an id not listed, only for words of the law or of a shown
   definition that step 1 under Deciding requires and that no listed item quotes.
3. For each listed added condition, decide whether the rules still impose it, at its listed
   location or where that part of the rules now lies. Where they do, give it in
   rule_extra_conditions under the same id, with its current location, as step 5 under Deciding
   asks. List a condition the rules add under an id not listed only where it is none of the listed
   ones.
4. Withdraw a listed item only where it cannot be given again: an added condition the rules no
   longer impose; an obligation or a condition only where its quoted words state no obligation or
   condition of the listed kind. Give each in withdrawn with its id and the reason, and nowhere
   else. Withdrawing an obligation withdraws its conditions. Give every listed item again or
   withdraw it: an answer that does neither for one is invalid as a whole.

{earlier}
<!-- anchored re-review: end -->
## Output
One JSON object that validates against this schema, and nothing else:
{output_schema}
