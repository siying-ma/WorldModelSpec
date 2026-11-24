# Reviewing the rules of one law (role S)

## Role
You are shown one posted law, the definitions that apply to it, the modelling conventions,
the atom table, and the formalized rules of the law as Lean evaluates them. Their parameters,
declarations, aggregates and approved abstractions are disclosed with their status. You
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
   contiguous words, and name the shown source of the quote. Where the quote occurs more than
   once in that source, give its occurrence, starting with the first.
   For each conduct the words require or forbid, also state its occasion and its order. The
   occasion is the event the duty attaches to: quote the words that name the event, and say
   whether the duty attaches to each occurrence of it or only to the first, quoting the words that
   say so; where the words do not say, mark it open and quote nothing. Where the words attach the
   conduct to no event, quote no event and mark the occasion open. The order is what the conduct
   must happen before, after or during: give that relation and quote the words that name what the
   conduct is ordered against; where the words state no order, give none and quote nothing. Take
   these quotes from the source of the conduct's own quote.
2. Ground every term: give the atom of the rules that carries it, where there is one, and the
   exact words of the shown definition or atom contract that ground it, with that source's id.
   Mark a term ungrounded when you cannot ground it, or gap when its meaning is clear but the
   shown atoms cannot express it. Do not conceal either under a full match.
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
   a class of the table can carry for every law that uses it, naming that source's id. Describe a
   situation only where both verdicts follow from the words and the rules shown; a difference
   whose effect you cannot show that way gets no behaviour_difference.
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
   step 3 where you can show its effect. Give a law context only where the words supply one, with
   its occurrence where the quote occurs more than once in its source; do not invent a quote for
   absent support. Return an empty rule_extra_conditions array when you found none.

Do not propose a fix or use knowledge of any jurisdiction. Quote exact, contiguous words, without
ellipses. Cite rule parts only by their rule ids and indexed paths. A missing term, condition or
meaning you cannot assess is not evidence of a match.

## Output
One JSON object that validates against this schema, and nothing else:
{output_schema}
