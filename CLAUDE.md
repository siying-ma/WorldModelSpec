# CLAUDE.md

Guidance for Claude Code in this repository. The working pipeline is
`pipeline/traffic-spec-agent/` (see its `README.md`); its design documents are under
`pipeline/DesignFile/` (`PIPELINE_V2_DESIGN.md` for the loop, `CORE_V2_FILES.md` for the Lean
library). The CARLA-first generation of this project lives on the branch
`archive/carla-first-2026-09-15`; nothing on `main` depends on it.

## Working agreement

### Project objective and modeling scope

Autoformalization serves two downstream tasks: detecting traffic-rule violations during autonomous
driving and assessing whether a driving plan is feasible under the modeled rules. It does not aim
to encode every word or every distinction in statutory language. Judge a proposed atom, mechanism
or audit finding by whether it materially improves those tasks within the operator's declared
scope, rather than by word-level coverage alone.

The operator may explicitly approve an abstraction of an incidental qualifier. Record that
convention in the rule's disclosed reading and assess the rule under that approved scope. Do not
reopen the same distinction as a vocabulary gap merely because it has no dedicated atom. An
approved abstraction is a modeling choice, not evidence that the source observed the omitted
property; planners and reviewers must not invent such evidence or grant themselves new exceptions.

Only a distinction of the driving task warrants a new atom, a gap or a structural finding:
- the action the law requires or forbids;
- where it is required (which stopping point or place governs);
- its time or order;
- the road users it concerns (whom to yield to or keep clear of);
- whether a plan can be carried out.

That a word has no atom of its own is never, by itself, such a reason, and a gap states which of
these distinctions it would change.

An approved abstraction covers a kind of word across the corpus, never one law's word. It is
written once, in the ontology's section on what is not an atom, where every planning and repair session sees it; it is never made by editing one atom's contract for the words of one law. No abstraction relaxes
the checks of the distinctions above.

An approved abstraction that the operator designates as a limitation to be signalled downstream with
each verdict is listed, with its id and scope, in the ontology's catalogue of approved abstractions;
a rule that omits words under one names it, and every verdict that rule gives, and every verdict of
a rule that reads it, is reported as partial coverage, kept apart from full statutory compliance in
every count. A scope reading the operator approves within the task scope without that designation is
written in the ontology's section on what is not an atom and is not catalogued: the rule is reported
complete within the approved task scope, which never means that every qualifier of the words was
verified.

### Training and testing (operator, 2026-11-02)

The pipeline runs in two modes, as a learned model does.
- **Training.** A rule is aligned with the meaning the downstream task needs by running it on
  labelled recordings of the training laws and comparing its verdict with each recording's label.
  The training recordings are the `demo-train` recordings of the training datasets the run names,
  each built from one data delivery into its own dataset folder by `recorded/dataset.py` (see
  "Driving data"). A mismatch goes back to the
  planner as evidence, and the rule is repaired until its verdicts agree with the labels. This is
  how the formalization is aligned with the CARLA domain.
- **What is trusted.** Lean's evaluation is deterministic: the verdict Core computes for a rule on a
  trace is what that rule says about that trace. A disagreement with a label is therefore never a
  defect of the evaluator. It lies in the library (a rule, a concept, a reading), in the trace (the
  adapter misreports the scene), or in the label (the operator decides).
- **What training builds.** The product of training is the library as a whole, not one rule at a
  time: the rules and concepts of the run are built and repaired until their verdicts agree with the
  training recordings of every law they serve. Where a mismatch cannot be removed inside its own
  node, the repair session may change any rule, concept, witness or reading of the run's library
  (see "Who does what"). Every change is gated, and the label check then runs again on every law
  whose rules read the changed file, so a repair that fixes one law and breaks another is not
  accepted.
- **Testing.** The finished rules are run once on recordings no training session has seen: the
  `demo-test` recordings of a delivery and every other dataset under `pipeline/datasets/`. Nothing learned
  from a test recording changes the pipeline.

The downstream task is to decide whether a real autonomous-driving scene breaks a traffic rule.
Where agreement with labelled real scenes and word-level fidelity to the statute pull apart, the
labelled scenes decide; some statutory precision may be given up for it. Agreement is never bought
by a condition that singles out a recording, a scene or a law: a mismatch is answered by a reading
that would decide every recording of its kind the same way.

### Change discipline

**The repository is incomplete by design and updated continuously.** Only the artifacts named
frozen below are finished; elsewhere a missing piece is work not yet done, not a decision taken.

**Every change must earn its place.** Before adding or changing an agent, a phase, a script, a
check, an option or a prompt rule, think twice about whether the pipeline needs it. The first
requirement is that the pipeline completes the formalization of its corpus without a hand on it:
no structural defect that only an operator can route around (the corpus has been scanned in full,
so every line is in principle formalizable, and the only legitimate stops are a gap decision, a
parameter review, and a law closed after repeated failure). The second is that the pipeline stays
small: a feature is not better for being there; every agent, script and check must have a reason
to exist that can be stated in one sentence; two checks that catch the same defect are one too
many; a fix that removes a cause beats one that adds a mechanism. A part found without a reason is
removed, not kept.

**Where not to spend (operator, 2026-11-02).** Three things are not done to raise acceptance:
- the old node behaviour review is not brought back: it was removed on 2026-11-09, with its
  Stage A and Stage B judges and the `feedback` option, and runs it could have touched (run
  version 2 and earlier) are refused by this harness. Its successor, the spec review,
  runs in a run's review stage, after generation and before the label check. The concept review
  (reviewer, adjudicator, replay) and the aggregate verifier stay;
- no judge layer is added: a doubtful ruling is fixed at its cause (a convention, a prompt rule,
  a precedent), never by another judge over the judges;
- no exemption is written for a law: a mismatch (a label the rule disagrees with, or a reviewer's
  case) is answered by fixing the rule or the convention it exposes, never by a reading that
  excuses that one law or that one recording.

Before changing anything, in this order:

1. **State the plan first.** Name every file you intend to touch and the change, and for each
   addition say in one sentence why the pipeline cannot do without it and which existing part, if
   any, it replaces.
2. **Separate what exists from what does not** (implemented, partial, absent), naming files.
3. **Make the suggestion concrete**: the file, the function, and every artifact that must change
   with it — a Core change drags the generated tables, the prompts, the doctor and the tests.
4. **Only then edit**, and report what landed against the plan.

**Merging keeps the pipeline whole.** Work developed apart (scratch tracks, branches) is merged so
that every function each part provided still works and the parts stay consistent with one another; a
merge without textual conflicts is no evidence of that. After each merge:
- the merged tree is built under both splits, and the full test suite and the doctor run on it;
- every check a part relied on (its own tests, render and delivery checks, real-gate runs) runs again
  on the merged tree;
- a derived file is regenerated, never merged by hand;
- where two parts change the same contract, text or behaviour, the merge states which governs and
  checks that no part silently lost its effect or its quality.

A result obtained on a branch is never reported as a result of the merged candidate.

**Reporting a finding.** A defect found by a check, an audit or a run is reported to the operator
under three headings, in this order:

Every factual claim in a finding, or in any report, is verified on the code or the recorded run
before it is stated. Fact is kept apart from judgment, and a claim later found wrong is corrected
openly.

1. **Is it sound, and does it matter for the library's quality?** Whether the defect is real
   (verified on the code or the recorded run, not inferred), and what it costs the accepted rules:
   wrong rules accepted, sound rules lost, or only run cost.
2. **A simple example.** The smallest concrete case that shows the cause and its result.
3. **The recommended solution.** The change and where it lies (frozen or not), why it removes
   the cause for every law, and how it is checked offline before a run depends on it.

## Who does what

Each agent of the loop has one responsibility, and a defect is routed back to the role that owns
it, never fixed by the role that found it. Every role, phase and check exists for one stated use: a
feature is not better for being there, and one whose use cannot be stated is removed.

- **The planner** (the plan session, and the node and concept repair sessions, which re-plan)
  decides everything a rule or a concept means: the segmentation, which atoms, concepts and
  operators each span maps to, the readings of open words, the occasion of an act, the parameters
  it proposes, and every concept's contract. Only a planning session changes a mapping or a
  contract. It decides law-local readings, and derives aggregate membership from posted
  definitions: an aggregate denotes an extensional set of tracked road-user classes, not a
  relational role such as who controls a vehicle; for an aggregate it classifies every road-user
  class of the active ontology split as included, excluded, covered or unresolved, quoting the
  controlling definition words, and marks a class unresolved where those words do not decide it.
  Only a planning session proposes that mapping.
  In training mode the repair session answers label mismatches with the whole run library in reach:
  it may revise the record of any node or concept, edit the Lean of the law's rules and witnesses
  and of the concepts they call and the witnesses of the records of other laws that rest on them (a
  parameter they read, a rule they compose, a concept they call), and change the value of any parameter of the reading under its name, unit and
  convention, wherever the mismatch's cause lies. It may not change
  Core, the ontology, the prompts or the corpus: those stay frozen, and a cause that lies there is
  filed for the operator.
- **The coder** (a node or a concept coding session) writes the Lean the record states. Where the
  record leaves the writing open it may choose only among meanings the words already allow, and
  discloses each choice as a `reading`. A span it cannot write with the planned atoms and operators
  it reports (`no_atom`, `no_operator`) and stops; it never approximates, re-maps or plans. Words
  an atom of the ontology can carry but the record does not claim are a defect of the plan's
  mapping, which it reports for the planner, never as `no_atom`.
- **The label check** (training mode; deterministic, no model) runs each rule that passed the gate
  on the training recordings of its law, joins the rule's verdicts per recording, and compares
  them with the labels. It trusts Lean's verdict on the trace and never second-guesses it. It
  sends every mismatch to the planner as evidence: the recording's label, the rule's verdict and
  the instants and unknown reasons that decided it, and the parameters the law's rules read with
  their values (a value is one possible cause of a mismatch), and, so that a repair keeps them, the
  recordings that match with their labels, verdicts and deciding instants and what their source
  report finds they lack; and, over what the label judges, the margins of each rule's comparisons
  (the deepest violation, or the closest a compliant comparison came to its bound) for every
  recording that does not match and, when the law is sent to a label repair, for every one that
  does; never the trace, the video or a mapping. A repair session is also shown what each earlier
  repair of its law changed and how it ended. A label
  judges the ego (the trace's subject), so only the groundings that bind a rule's subject binder to
  the ego are joined. A CARLA label covers the whole recording (label contract v1); a NuRec label
  covers its window of the recording (window-v1, operator 2026-12-26); a dataset or label stating
  any other contract is refused. A rule whose look-back does not fit a
  recording is the planner's to repair, never a request for longer recordings or for an interval. The
  recordings compared are fixed by their labels before the run; a recording that passed its
  deadline, or whose verdict is unknown, keeps its own status in that fixed set and is never counted
  as a match or a mismatch. An unknown recording keeps every reason that made it unknown, each
  classified by what its evidence shows: a reason the rule can remove sends the law to a coverage
  repair (more recordings decided, none undone); a repair is kept only when its goal progressed (a
  mismatch now matches, or more recordings are decided) and no law it reaches regressed (a changed
  parameter value reaches every law whose rules read it); a mismatch the candidate leaves unknown
  only on reasons the data must remove (a reason handled as the data's, or a missing value of an
  atom the source declares observed that the recording's source report finds missing) is no
  regression, and for a semantic repair it is progress, never a match; a reason
  only the data or the
  harness can remove, or one whose cause the tag does not show, is reported and repairs nothing. A
  report-only check of each recording's source declarations against its trace is computed once with
  the fixed set; it changes no status, the non-regression check reads its findings only for the
  excuse above, and a label repair sees it only as diagnostics, which prove
  no adapter defect and oblige no rule change. A judgment-call label (one whose verdict turns on a
  parameter the pipeline chooses) names no verdict and is not compared: such a recording is labelled
  by an independent human study, outside the simulation and formalization pipelines, and its label
  then counts as a plain label. A disputed label is the operator's to decide.
- **The spec reviewer.** After generation, a second vendor's model reviews each law in two
  calls. The first decomposes the law from its words, definitions and conventions, compares the
  rendered rules with each condition, checks their combination, and lists what the rules add. The
  second assesses the first's decomposition again, item by item, without being shown its ratings.
  A deviation both calls find on the same item is a finding of the law. A deviation only one call
  finds is recorded as a note. The same rule applies to a hole. The findings of this review are
  the law's repair list, and no later check adds to it. The model sees the rules; this is not a
  blind decomposition. It sees the rules' operative semantics and disclosed contracts and statuses,
  but not planner or coder rationales, labels or rulings. The harness validates the answer and
  turns ratings into findings or identified holes by fixed rules. A deviation is a finding only when the answer describes a situation that the words and the rules decide differently, with its quotes, rule locations, parameters and approved readings valid against what was shown; the review reports it as a behaviour difference the spec reviewer describes, never as a confirmed counterexample. A difference that a shown approved entry specifically permits, within that permission, is an approved minor deviation and no finding, even where it changes a situation's verdict; a claim the rules declare permits nothing. A suspicion the spec reviewer assessed without establishing a behaviour difference is recorded as a note, which neither drives repair nor blocks acceptance; necessary evidence that is missing or cannot be assessed remains a coverage hole as before. A difference that only a parameter's value decides is a parameter dispute for the operator's parameter review; a question about a posted definition or the atom table is reported once for the run. An answer that fails validation leaves the review incomplete; its findings are candidates only. Unknown or ungrounded
  meaning cannot silently become a match. Quotes, sources and indexed rule locations are checked.
  This review is a model assessment, not an execution certificate. An spec_clear credential means
  that the configured review found no finding or hole. An spec_conditional credential requires at
  least one substantive assessment, no findings, and only holes the review may leave open: located
  and explained cannot_rate or ungrounded holes, or explained conditional_difference holes bound
  to the reviewed words or an obligation. It is counted apart from spec_clear and inherited by
  readers. A gap hole, an open_premise_inconsistent hole, any other non-bounded hole, or a failed
  or empty assessment prevents an spec_conditional credential. An accepted law needs current
  credentials for itself and its dependencies and an accepted label check; permission-only laws
  use their separate exemption in R.

  Whether a law has training data is fixed once from the run's fixed recording and label set,
  using the operator-approved eligibility definition. The table and its basis are recorded
  and remain fixed for the run.

  A law with training data has its review findings and label mismatches addressed in one repair
  session with one attempt counter. A repair's review is one re-check of the law's decomposition
  against the candidate's rules. It judges only two things:
  - each listed finding: resolved when the re-check no longer finds it;
  - each rule part the candidate changed (a part whose rendering differs; an edit of a rule's
    head alone changes no part): a deviation or hole found there that is not a listed finding and
    that the law's review did not already rate a deviation or a hole is a regression when a second
    sample of the re-check also finds it at the same place (a new added condition at the same
    path). A deviation or hole is pre-existing, and a note, when it stands on an item the review
    rated so, by the ids the anchored re-check keeps, whether as a finding or as a note (one
    sample's only included); when it stands on the same words of the law with the same distinction
    as a difference the review rated or a listed finding the re-check resolves, whatever its id; or
    when it stands on a condition that an added condition still listed is rated as. A finding a
    repair resolved is kept as the row's history; flagged again on its item, it is a regression,
    never pre-existing. One only the first sample finds is a note, and so is a hole the conditional
    credential may carry (a located cannot_rate or ungrounded hole, under the bounded policy).

  Anything else the re-check reports is a note. A candidate may be kept when neither check
  regresses and at least one improves. The law is accepted only when both are clean: every listed
  finding is resolved, and the label check is clean. A clean label check
  requires every plain label to be a decided match, apart from recordings left unknown only for
  reasons the data or the harness must remove; a law accepted with such recordings is reported
  `unverified`, counted apart, never as aligned.

  A law without training data has no label check of its own. Its review findings are repaired
  under the review-only goal. A review-only candidate may be kept when all required checks pass,
  at least one listed finding is resolved, every remaining listed finding remains assessed, and no
  affected law's established review or label result regresses. Keeping partial progress
  does not accept the law: acceptance still requires the complete review goal and all other
  acceptance conditions. Once that goal and the other acceptance requirements are met, it is
  accepted as accepted_without_training_data, counted apart from unverified and never as
  aligned. Its review coverage status remains explicit.

  Every candidate must preserve the established review and label results of every affected
  law before commit. A review is preserved when its re-check, anchored on that law's own review,
  finds no regression on a rule part the candidate changed: a deviation or hole that review already
  rated a deviation or a hole (on the same item, or on the same words with the same distinction) is
  pre-existing, and a hole the conditional credential
  may carry (a located cannot_rate or ungrounded hole, under the bounded policy) is a note there,
  not a regression.

  Review inputs that have not changed reuse their valid evidence; a stored answer whose request is
  unchanged is re-validated and re-derived under the current checks and carried when it remains
  valid, even when the reviewer implementation changed; a changed request, prompt, schema or model
  is reviewed afresh, and changed inputs are reviewed within the candidate. A dispute goes to the operator, with no added judge. Review implementation,
  model, prompts, schemas, sampling and bounds are fixed at the first R entry. A review in the
  review stage takes two samples, the second anchored on the first's decomposition. A re-check
  after a repair takes one sample, anchored on the decomposition of the law's review; when that
  sample reports a regression, it takes a second sample of the same request, and a regression
  stands only when both samples hold it at the same place, as a review's finding does. Status
  documentation must name the actual registered implementation and available commands: a
  prototype, a planned interface or a pending review is never described as production acceptance.
  **Status:** the harness registers the spec reviewer as `spec` (with the test stand-in `spec-test`,
  whose credential no production run accepts); its input bound is 850,000 bytes. A
  run's reviewer is fixed at its first review entry, the one transition that may bring the
  reviewer's files onto a run generated on code without them: only while nothing of the review
  exists and the gate, scoring and generated-prompt digests, Core and the ontology are unchanged,
  and a changed prompt needs `--prompts-approved`. Of the operator's `review_decide` decisions
  `acknowledge`, `reconcile` and `rereview` exist (see `README.md`).
- **The concept reviewer.** The concept reviewer stays, with the concept adjudicator and the replay of
  upheld items (operator, 2026-11-03), because the labels reach a shared concept only through the
  laws that use it. It checks that a concept's code meets its contract, never that the contract
  suits the driving task: that is the label check's and the planner's. Every change to a concept,
  by a coding session or by a training repair, passes the concept review before it is committed,
  and its rulings belong to the change that produced them. The reviewer shows, as executable
  traces, situations in which the concept's code and its contract decide differently. It proposes
  neither a fix nor a replacement contract. The one exception to traces is a **generality item**
  (`not_general`): words of the contract or the code's rendering, quoted verbatim, that name a
  figure, a place, a class list, a device or a side the notion does not need, so that it fits one
  use and no other; no trace is needed, and the words are validated against the contract and the
  rendering.
- **The concept adjudicator** rules each confirmed divergence and each generality item upheld or
  dismissed, by the contract's words, on the executed facts of each situation and the earlier
  rulings on the concept. It does not judge the code, propose a fix or look for further items.
- **The harness** validates, gates, executes and routes each outcome to the role that owns it; it
  decides nothing a role above decides. Before any node may use an aggregate, it validates the
  aggregate's provenance, completeness and representation and obtains an independent semantic
  verification of every decided classification. It decides no membership itself: a classification
  the gate cannot verify is downgraded to `unresolved`, never changed to included or excluded. An
  unrepresentable member is filed as a gap for the operator.
- **The operator** decides gaps, reviews every parameter value a run proposed or changed, freezes
  the values when the library is delivered (`harness deliver`), and decides the corpus's definition precedence
  (which posted definition governs a law: its own section's or chapter's, then its code's general
  chapter, then a fallback code), declared once in `pipeline/traffic-spec-agent/config/` and never
  by the harness or the planner. An aggregate mapping that cannot
  faithfully represent a posted definition becomes a gap for the operator; the operator does not
  otherwise choose or override the membership of a legally defined aggregate.

## What is frozen, and what that means

- `ontology/ATOMS.md` (and the derived `ATOMS_train.md`), `library/TrafficSpec/Core/**`, and
  `prompts/*.md` are fixed before the pipeline sees a law. They carry no statutory text, no law
  id, no rule named by its subject, no worked value, no threshold. `python -m harness doctor`
  enforces this; extend its patterns rather than arguing an exception.
- The corpus under `laws/**` is posted law only: `id`, `title`, `text`, `source`. Every analysis
  field (tier, theme, references, overlap pairs) lives in `laws/audit_and_scripts/` sidecars.
  The one exception to verbatim text is a scope edit the operator decides: words naming an item
  outside the scope are removed by the generator from
  `pipeline/ontology_provenance/nrs_tools/tiers.py` (`SCOPE_EDITS`), recorded as `scope_edit` in
  the sidecar and listed in `laws/README.md` (Laws changed for the scope). Never edit a corpus
  line by hand.
- The reading (`library/TrafficSpec/Readings/<run>.json`) is the only place a number the statute did not state may
  appear. A rule names parameters; it never carries a value. A parameter the reading lacks is
  proposed by the plan (`param_proposals`: name, unit, a provisional value, its convention and
  source) and the harness enters it in the reading marked `proposed`, where it stays until the
  operator reviews it; the doctor lists every unreviewed proposal, and `init --fresh` archives
  the unreviewed ones with the run's library, so a new run is never guided by the last run's
  guesses. In training the parameter values are tunable: a label repair may change the value of
  any parameter under its name, unit and convention; the entry records each change (old value, new
  value, origin) and is marked `proposed` again until the operator reviews it, and a reviewed value
  it replaced is kept beside it. When the library is delivered the operator freezes the parameter
  values in the reading (`harness deliver`): no value changes after that, every proposal that would
  change one is refused, and the doctor fails if a delivered value changed. The reading also holds `declarations`, the one catalogue of declared-fact ids
  (assumptions `asm.*`, declared intentions `int.*` and declared facts `fact.*`) with their meanings: a plan proposes an id
  with its meaning, the harness enters it marked `proposed` when the node is coded, and the doctor
  lists it and `init --fresh` archives it like a parameter until the operator reviews it. A figure the statute states is
  declared on its span in the blueprint and written through a `Units` constructor.
- The Core directory holds either the full or the training variant of the split files
  (`library/splits/ACTIVE`); swap with `python -m harness split --use train|full`, never by hand.
  Edit Core only while `full` is active, then switch back: the switch re-archives and
  regenerates, and the doctor's `core matches split` check catches an edit made under `train`.
- The test split (`laws/example/test/`: its laws and definitions) is held out from development:
  a development session does not read it, and never shapes a prompt, an ontology rule or Core
  around a test law. The held-out atoms' rows of `ontology/ATOMS.md` are
  frozen in `laws/audit_and_scripts/split_atoms.json` and the doctor fails when one changes; they
  change only by regenerating the split. The harness defaults to the training split.
  The driving data under `pipeline/datasets/**` is test data in the same sense, with one
  exception: the training recordings named in "Training and testing" are read by the dataset
  builder, the label check and the report-only source check, and by nothing else. No model session reads a recording, a trace, a video or a label; it sees only the
  mismatch the label check renders. The one other use (operator, 2026-11-04): a development or
  diagnostic session outside the loop may run the monitor on training recordings, only to profile
  its time and memory and to compare a Core change's output byte for byte with the output before
  it (deterministic: the same recording, manifest, reading, rule closure and toolchain on both
  sides, the whole output compared, both logs kept; a side that passed its deadline is a missing
  control, never a pass; a representative subset first, widened only to cover a gap); what it
  measures enters no prompt and no repair evidence, and no rule, reading or label is changed
  because of it. No change to the prompts, the ontology or Core is made because
  of what one recording contains; a change the training mismatches call for holds for every
  recording of its kind. Every other dataset is read only by `pipeline/evaluation/` after a run.
  A defect a recording reveals is fixed where it lies: in the adapter when the trace misreports the
  scene, in the pipeline when the rule misreads it.
- Everything that evaluates a run lives in `pipeline/evaluation/`, outside the pipeline: the
  scripts that run the monitor on driving data, and `evaluation_scenario/`, the instruction set for
  the developers of the adapter (what a trace must show before each law can be judged). Nothing in
  the pipeline reads `pipeline/evaluation/`. Development sessions of the pipeline do not read or
  edit `evaluation_scenario/`, with two exceptions: its `README.md` and its `adapter/` folder (the
  trace format and the adapter's contract), which a development session may read and edit when a
  change to Core or the ontology changes what a trace carries, and where the changes the pipeline
  requires of the adapter are recorded. **The pipeline's contracts govern.** The ontology, Core's
  scene types and decoder, and the trace check set the trace format and every atom's meaning. The
  adapter's guide only describes them: where it disagrees, the pipeline is right, the guide is
  corrected, and the adapter is changed to fit the specs the pipeline formalizes. A data source's
  limits never change the pipeline.
- The corpus covers ordinary urban Las Vegas driving, judged for a vehicle driver. A law leaves
  only by the rule in `laws/README.md` (Scope), recorded in
  `pipeline/ontology_provenance/nrs_tools/tiers.py` (`EXCLUDED`);
  the corpus before the scope is that of commit `300f115`.
- Legal aggregate words ("vehicle", "traffic") are the atom `ru.aggregate`. Its argument is a
  definition-scoped aggregate id, `<definition id>::<term>`, or `<law id>:<span>::<term>` for a
  genuinely law-local definition. A rule never expands a word into classes.
  - **Membership is derived from the posted corpus definition** that applies to the law, resolved
    from the posted corpus by the operator's declared definition precedence, never from the audit
    sidecars under `laws/audit_and_scripts/`.
    It is never invented by a rule, never freely overridden in the reading, and never chosen by the
    planner among competing definitions.
    A defined term used inside that definition is resolved mechanically by the same precedence
    from the definition's own place; its posted definition joins the mapping evidence and digest.
  - **Every class is classified.** Every road-user class of the active ontology split is included,
    excluded, covered or unresolved, quoting the deciding definition words. Excluded means the
    definition leaves the class out. Covered means the definition admits members of the class only
    as members of named classes the mapping includes or leaves unresolved, which a trace lists beside
    it: the class's own label adds no membership evidence, and a road user carrying an unresolved
    covering class stays unknown. A covered class names its covering classes and quotes the class
    contracts that make the coverage complete; it is never inferred from a class's name. The
    evaluator reads only the included and unresolved classes. A covered class is in neither list, and
    becomes unresolved when a class covering it is finally admitted neither as included nor as
    unresolved.
  - **Digests.** The accepted mapping records its definition and ontology digests. A change to
    either invalidates the mapping and every affected review, including the witnesses of accepted
    nodes that reference it.
  - **Context is not membership.** A contextual condition that a class list cannot express is not
    discarded: it becomes a predicate the rule or a concept carries, an unresolved classification,
    or a gap.
- A node is two files, `Rules/<Body>/<NodeId>.lean` and `TrafficSpecWitness/<Body>/<NodeId>.lean`,
  with the node id derived from the law id. Acceptance is the harness's own gate call, never an
  agent's claim.

## Development runs

**What they are for.** Every smoke and demo is part of the training phase: its purpose is to
find the pipeline's defects and remove them, until the pipeline is complete enough to run on the
whole training split and then on the held-out and test splits. A development run's acceptance
count is a diagnostic, not a result. In training mode a node is accepted when the gate passes, its
law holds a valid review credential on its current rules, and its verdicts agree with the labels of
its law's training recordings; a law with no usable labelled recording is accepted on the gate and
its review credential alone and reported as not aligned (`accepted_without_training_data` when the run's table gives it no training data); a law whose every node is a permission is
accepted on its permission exemption. The figures a run reports are
agreement with the training labels (training fit) and, once, agreement on the test recordings.
demo14 is a fresh run (`init --fresh`): no record built by an earlier pipeline enters it.

To save budget, a restart between full runs reruns only a subset, until the pipeline issues it
exposes are fixed:
- **Which laws.** The laws the previous run did not accept (failed, blocked, returned or still
  planned), plus every accepted law whose node an audit found defective. The review missed those
  defects, so they are how a change to the review is measured.
- **When the subset is most of the corpus.** When the laws to rerun, with the nodes that compose a
  defective accepted node, cover most of the corpus, the restart is a fresh full run.
- **How.** Launch the run's generation stage with `--copy_from <previous run>`. At its first launch
  the run copies from the previous run, into its own state and library, every law the subset does not
  list with its plan, its nodes and concepts and their files, fences, concept rulings, aggregate
  admissions, declarations and reading entries; it records the previous run's identity and digests
  once, and reads nothing of it afterwards. Only the listed laws are planned. Every law of the corpus,
  listed or copied, is then reviewed and label-checked in the run's own stages. A copied law brings
  its review evidence (its rows, the calls they rest on and its pointer to its last row), and the
  run's review carries that judgment where the law's review input is unchanged, as it carries its
  own, and reviews it afresh where the input changed. The previous run's label results and
  acceptances are never read or counted: every law is label-checked in the run's own labels stage.
  A repair may change any
  record of the run, a copied one included; the previous run's directory and committed files are
  never written. A new run id starts a new `rulings.jsonl`. No ruling of a law the subset re-plans
  carries over; the upheld obligations of a copied concept come with it.
- **The deliverable.** The library a development run delivers is that of the newest run. The
  previous run is only a source: it may be kept to compare the change's effect, rescored only in a
  tree copy of its own, and a later subset run copies from the newest run.
- **The subset files.** `laws.jsonl` (the previous run's corpus, with the current row of every law to
  re-plan), `definitions.jsonl` and `replan.json` (the laws to re-plan) are written by
  `scripts/subset_laws` into `results/<run>/laws/`, never by hand and never under `laws/`.
- **After a change to Core or the ontology.** The run's first generation launch holds every copied
  record to today's gates before any session; a law whose record no longer builds or passes its
  witnesses joins the subset and is planned again in this run.
- **A fix covers the records already accepted.** Each revision states what it means for the
  accepted nodes and concepts a later run may reuse, and for their callers, and how that is
  checked. A record confirmed defective is re-planned, repaired or fenced before it is reused;
  that it predates the revision is no exemption. A record is not judged defective by its form
  alone, and the check need not replay every record at a cost: records are grouped by how the
  revision affects them, and the evidence for each group is kept.
- **Full runs.** Acceptance counts of subset runs are not comparable between runs. A full fresh
  run is made before any figure is reported and before the test split is run.
- **Before a bigger corpus, minimize the returns to fix the pipeline.** Moving from a smoke to the
  demo or the training split multiplies the cost of every pipeline defect. A defect found mid-run
  that needs a change to Core, a prompt or the harness means relaunching the whole corpus. Every
  fix made before such a run:
  - removes the cause for every law, not only for the case that exposed it;
  - is checked offline on the sessions already recorded (saved reviewer answers re-certified,
    saved prompts replayed against a new model) before a run depends on it.

  A smoke is run on the changed pipeline before the larger run is launched.

## Editing Lean files

- Change the code, and a doc comment only when the contract it states changes. Never write a
  history of past defects, a rationale block or a "previously …" note into a `.lean` file: that
  belongs in the commit message or `pipeline/DesignFile/CORE_V2_FILES.md`. `Core/**` is read by
  the plan and code agents; keep every file short, organized and tidy.

## Editing while a run is live

- Change nothing under `pipeline/traffic-spec-agent/` while a `harness loop` process runs. That
  covers the harness, the prompts, the ontology, the library, the corpus, the readings, the
  config, the scripts and the README. The coding gate digests the whole tree around each coding
  session, so any edit there is a scope violation, charged to the law being coded.
- Queue the change, and land it once the loop has exited or been stopped. Then run the tests and
  the doctor, and resume the run with the same command.
- Documents under `pipeline/DesignFile/` lie outside that tree and may be written at any time.

## Documents and comments

- A header or comment in a `.lean` or `.py` file never cites a markdown file or a section of one:
  it states the contract the code implements, in full, in its own words.
- The documents under `pipeline/DesignFile/` are local and unversioned; the history of a defect
  and its fix goes to the commit message.
- A design or audit document under `pipeline/DesignFile/` is written for a reviewer who reads it
  alone: every fact it relies on (what a check does, what a rule requires, what a phase is shown)
  is stated in the document, never delegated to another document or a section number. Code
  locations (`path:line`) are the only cross-references.

## Never

- Special-case a law in Core, the ontology, the prompts, the harness or the doctor.
- Approximate a span the ontology cannot carry with a neighbouring atom: file a gap. The one
  exception is a word with no observable counterpart (an imminent movement, a perception or a
  knowledge, a purpose, the legal status of a feature on the road, who or what controls a vehicle):
  it is read through the conduct or the feature it refers to and disclosed as an
  `observable_reading` narrowing (`ontology/ATOMS.md`, the section on what is not an atom), because
  the rules exist to check conduct on traces. Words that the rule's subject intends, or is
  preparing, to turn are no such exception: they are carried by a declared intention the trace
  supplies. The same words about another road user are such an exception (a driving system never
  knows another road user's plan): they are read through its signal or its turn under way.
  Separately, apply the operator-approved scope abstractions stated above: do not demand a new
  atom solely to restore an incidental distinction the operator has explicitly left out of scope.
- Decompose below an obligation span, or re-plan a law the ledger has closed.
- Copy from the archived prototype; borrow ideas, cite nothing from it.

## Commands

From `pipeline/traffic-spec-agent/`: `python -m harness init | doctor | loop | validate | gate |
surface | verify | label_check | review_decide | index | status | reopen | gap | split | score_split` (see `README.md`). Run `lake` only inside `library/`.
Regenerate the ontology's Lean files with `python -m scripts.gen_ontology`; regenerate the
corpus and its split from `pipeline/ontology_provenance/nrs_tools/` (`make_laws`, `publish`,
`split`, `atoms_train`), never by hand.

## Lean library

`library/TrafficSpec/Core/**` is the frozen Core. Rules import
`TrafficSpec.Core.Language.Rule` only; evaluation, checking and grounding are in files no rule may import.
`Index.lean` and `TrafficSpecWitness.lean` are generated.

## Driving data

The CARLA dataset is built top-down and problem-driven: its scenarios are designed from the laws
the pipeline formalizes, not collected and then matched to laws, and they are added gradually
until the dataset covers most of the corpus. Each delivery from the data producer is independent:
a training dataset is built from one delivery only (`python -m recorded.dataset build <delivery>
<out>`), and its traces, manifests and labels all come from that delivery, never mixed with an
earlier one; a new delivery gives a new dataset folder and data version. A run may read several
training datasets together: each stays whole and apart, with its own manifests, labels and data
version; a recording is named by its dataset and its id, and no delivery is read twice. A
judgment-call recording that the independent human study has labelled takes that label when its
dataset is built (`--human_labels`), recorded with its basis and the delivery's own label; it then
counts as a plain label. The dataset holds one
manifest per source (a scene-graph generator or adapter version), since what can be observed
depends on the generator, not on the recording; one trace per recording; and the labels in its
`INDEX.csv`. A manifest states a source's general capability; an entity the source cannot classify
keeps that membership unknown through `unobserved_kinds` or `unobserved_classes`. Such a mark never
stands in for an entity the source missed, a membership known false is never marked unknown, and no
count of marks by itself makes a kind absent. Every dataset is a folder of `pipeline/datasets/`
(not versioned), named after the delivery it was built from; a run names the folders it reads with
`--label_dataset` (several joined by a comma), and the harness has no default dataset.
Other sources (nuPlan, filtered SAVeD) are added the same way.
