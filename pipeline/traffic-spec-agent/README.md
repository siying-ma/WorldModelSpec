# traffic-spec-agent — law-facing autoformalization of traffic law into Lean 4

The pipeline formalizes posted traffic law as Lean 4 rules that a monitor evaluates on driving
traces. A rule gives one of four verdicts at each observation: `violated`, `compliant`,
`not_applicable` or `unknown`.

- **Inputs.**
  - The corpus (`laws/`): Nevada traffic law, scoped to ordinary urban Las Vegas driving and judged
    for a vehicle driver. Each line holds its posted text, with the posted definitions beside it.
  - The frozen vocabulary: the ontology (`ontology/ATOMS.md`) and the Core library
    (`library/TrafficSpec/Core/`).
  - The frozen prompts (`prompts/`).
  - The operator's reading, which holds the parameter values (`library/TrafficSpec/Readings/`), and
    the operator's definition precedence, acquisition profiles and readings record (`config/`).
- **Outputs.**
  - For each obligation of a law, a *node*: a rule file and a witness file under `library/`, which
    the harness's gate must pass. Every training launch runs with `--label_repair` under the policy
    `review: required`: a law is accepted when it holds a current review credential (for a law whose
    every node is a permission, its exemption) and its label check routes it there (a law without
    training data, on its review alone). Only a test run accepts a node on its gate alone.
  - *Concepts*: reusable derived predicates that rules call, each reviewed against its own
    contract.
  - Per run, the ledgers, rulings and records under `results/<run>/`.
- **Roles.**
  - The *planner*, a Claude session, segments a law and maps each span to atoms or concepts. It
    also decides open readings and proposes parameters.
  - The *coder*, a Claude session, writes the Lean the record states.
  - The *reviewer*, a model of another vendor (a GPT model through the OpenAI API), writes situations
    as traces in which a concept's body and its contract decide differently. The harness executes
    them, and the concept adjudicator rules on them.
  - The *harness* validates, gates, executes and routes; it decides nothing a role above decides.
  - The *operator* decides gaps, parameter values and definition precedence.
- **The loop.** Each iteration runs repair → plan → validate → code (gate, review) → integrate →
  feedback. The run ends when every law is accepted, blocked on a gap or failed, or when the
  iteration bound is reached. Its state lives in one snapshot, `results/<run>/state.json`, so a
  stopped run resumes where it stopped.
- **Out of scope.** No scene-graph schema, adapter or perception manifest is part of this pipeline:
  what a data source can observe is a run-time manifest for the monitor. Evaluation on driving data
  lives in `../evaluation/`, outside the pipeline.

The design documents are kept locally, unversioned, under `../DesignFile/`; the loop's design is
in `PIPELINE_V2_DESIGN.md`.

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

## Layout

| path | what it is | frozen? |
|---|---|---|
| `ontology/ATOMS.md`, `ontology/ATOMS_train.md` | the closed set of atoms (143; 141 in the training variant), enumeration values and primitives, each with its contract; the training variant omits what only test lines support. Concepts are not in the ontology: they are records the plan proposes and the library holds (`library/TrafficSpec/Concepts/`) | yes |
| `library/TrafficSpec/Core/**` | the Core library in five layers (see *Core structure*): three-valued semantics, units and time, the vocabulary and primitives, the language and its static check, grounding and the monitor, witness builders and adequacy. `library/splits/{full,train}/` hold the two variants of the files the split touches; `library/splits/ACTIVE` says which one the Core directory holds (`python -m harness split`) | yes |
| `library/TrafficSpec/Rules/<Body>/<NodeId>.lean`, `library/TrafficSpecWitness/<Body>/<NodeId>.lean` | one rule and its witnesses per node; `Index.lean` and `TrafficSpecWitness.lean` are generated registries | agent-written, gate-accepted |
| `laws/full_list/`, `laws/example/{train,test,demo,carla_smoke}/` | the corpus as posted law (`id`, `title`, `text`, `source`) with its definitions; `demo/` and `carla_smoke/` are reference-closed subsets of the training set (a first run; lines with standards of judgement, scored on simulator captures), made with `python -m nrs_tools.subset`, older subsets in git history; `laws/audit_and_scripts/` holds the analysis sidecars and the split record | input |
| `library/TrafficSpec/Readings/<run>.json` | the parameter catalogue: every number a statute did not state, with its unit (the law's own units are accepted: ft, mph, min, …) and the convention its value comes from; `library/TrafficSpec/Readings/lasvegas.json` is this corpus's base reading; it starts empty and is filled by the planner's proposals, which the operator reviews. A figure a statute states is never a reading parameter: it is a literal on its law's span. The doctor's `reading figures` check lists every parameter whose value equals a figure some law states, until the entry carries a `figure_review` note | operator-written input |
| `prompts/*.md` | eleven files: `plan`, `plan_aggregates`, `code`, `code_concept`, `concept_repair`, `node_repair`, the second vendor's `review_concept`, `verify_aggregate` and the spec reviewer's `review_spec`, and the judges `adjudicate_concept` and `recheck_concept` | yes, law-free |
| `harness/` | the loop, its phases and the modules they share, grouped by role (see *Harness structure*) | code |
| `recorded/` | recorded driving data, shared by training and evaluation: the training dataset built from one delivery (`dataset`), the label contract (`labels`), the projection onto the active split (`projection`), verdict joins and scoring (`scoring`), what a manifest lets a rule decide (`decidability`) and the report-only source check (`source_check`); see *The training dataset* | code |
| `scripts/gen_ontology.py`, `scripts/RegionKinds.lean`, `scripts/MaskDependencies.lean`, `scripts/export_deferred_gaps.py`, `scripts/diagnostics/`, `scripts/setup_reviewer.sh` | the ontology generator, the exporter of the region kinds Core declares at each region argument, the exporter of the masks that leave an atom unknown (what a manifest must mask beside an atom for Core to leave it unknown, and which other masks do; derived by evaluating Core, cached under `library/.lake/mask_dependencies/`, and read by validator A's check of the `blind` scenario), the writer of the operator's carried-over gaps (`config/deferred_gaps.jsonl`, from an earlier run's gap ledger at a fixed commit: `python -m scripts.export_deferred_gaps --commit <commit> --run <source run> --ids <id>,…`), the doctor (`prompts vocabulary-free` holds the templates to injected context only: no vocabulary id, parameter or corpus-defined term in a rule) and the reviewer's one-time key setup | code |
| `library/TrafficSpec/Gaps/proposals.jsonl`, `decisions.jsonl` | what the frozen vocabulary cannot carry (kinds `atom` and `operator`, proposed by plan and repair sessions, and `scope`, filed by the harness for a duty only laws outside the corpus give), decided by the operator (`python -m harness gap decide`: `accepted` keeps it open until a revision carries it, `retired` when the ontology or Core now carries it, `rejected` when the span is carried as it is); a new run starts only when no gap is `proposed` or `accepted`; one ledger for every run, each plan shown only the gaps on its own corpus's laws (and its base run's); ids come from `counter.txt` beside it, which only grows. Pending gaps of an earlier run are carried over only through the operator's `config/deferred_gaps.jsonl` (`harness/store/deferred_gaps.py`; an empty file carries none): a new run binds each row on a law of its corpus to that law's text, refuses to start on a row that no longer matches, and fixes the list and its rows in its own directory (`deferred_gaps.json`); every gap view of the run shows each row as a pending context row under its source identity (`<source run>:<source id>`) until the run files the gap itself | operator-decided |
| `results/<run>/` | per-run artifacts: `copy.json` (a subset run's source, its digests and what was copied, written once at the run's first launch), `copied_review/` (a subset run's review evidence copied from its source: the copied operations log and their calls' files), `options.json`, `reading.json` (the run's reading, with the admitted aggregates), `definition_resolution.json`, `aggregate_selection.jsonl`, `aggregate_certificates.jsonl`, `rulings.jsonl`, `review_evidence.jsonl` (the spec review's rows: every row is evidence; only a row the run's state points at, whose key equals the key computed now, is a review credential), `training_data.json` (which laws have training data, written once when the labels stage first fixes its comparison set, then only read and verified on every read), `recheck_answers.jsonl` (each valid concept recheck answer, under the digest of its full prompt, model and effort, taken again in any later iteration or restart of the run instead of a new session; never a ruling), the law, concept and node ledgers (`ledger.jsonl`, `concept_ledger.jsonl`, `node_ledger.jsonl`), `accepted_nodes.jsonl`, `accepted_concepts.jsonl`, `state.json` (the run's authoritative state: the current iteration's progress, the ledgers, the accepted and held records, the aggregate failures and the concept versions found defective), `mapping.json`, `AUTO_NOTES.md`, `TO_USER.md`, `coder_doubts.jsonl` (each doubt a node coder left in its task's `node_report.json` on a passing gate, and each defect of such a report's form, also listed in `TO_USER.md`; recorded only, it changes no verdict), `summary.json`, `review_infra.jsonl` (the spec review's infrastructure failures, append only), `usage.jsonl` (each session's spend, a `pending` row before a reviewer request and a `settled` row after it), `validator_fault.txt` (only when the validator itself failed), `handoff/` (a split run's checkpoint manifest and file list, see *Remote generation, review and local label check*), and per iteration `iter-NNN/{plan,repair,validate,review,code,integrate}` (a coding task's directory keeps its `baseline.json` and `toolchain.jsonl`, each lake or Lean call of its gates with the attribution), with the spec review's operations log `iter-NNN/review_operations.jsonl` and each call's files under `iter-NNN/review_calls/` (append only, never rolled back with a candidate) | run output |

## Harness structure

`harness/` is grouped by role, not by stage: the stages live in `harness/phases/`, and the
modules the stages share sit in one folder each.

| folder | modules | what it holds |
|---|---|---|
| `harness/` | `__main__.py`, `loop.py` | the CLI (`python -m harness …`) and the iteration driver: ledger transitions, dependency order, deferral, stop conditions |
| `harness/phases/` | `plan.py`, `aggregate.py`, `validate.py`, `review.py`, `behaviour_review.py`, `review_spec.py`, `spec_render.py`, `spec_checks.py`, `review_repair.py`, `training_data.py`, `label_check.py`, `label_repair.py`, `candidate.py`, `case_requests.py`, `observable_view.py`, `code.py`, `integrate.py`, `feedback.py` | one module per stage of the loop (`label_check.py` is the label check, deterministic, no model; `label_repair.py` the label repair of one law; `candidate.py` the candidate transaction, a set of changes to the run's library checked on an isolated copy with everything they reach and published whole or not at all; `case_requests.py` the returns asked of a node that does not declare a case another node reads; `observable_view.py` the operator's report of the run's observable readings and identity-class carriers; `behaviour_review.py` is the spec review stage: the registry of reviewer implementations, the review rows and credentials, the operations log, the operator's reconcile and acknowledge, and the review hook of a candidate; the spec reviewer is `review_spec.py` (on the run's reviewer model; its bounds and its implementation digest of that model, registered as `spec` with its stand-in `spec-test`), `spec_render.py` (its request: the law, its definitions, the conventions, the atom table and the law's rules as Lean exports them) and `spec_checks.py` (the answer's checks and the fixed rules that turn its ratings into findings, holes and a disposition); `review_repair.py` is the labels stage's repair of review findings on the two lines `training_data.py`'s frozen table decides; `plan.py` also runs the concept and node repair sessions; `validate.py` also holds the judge sessions' launcher and the contracts table every reviewer and judge is shown; `review.py` is the second vendor's review of concepts, its adjudication, the replay of earlier rulings and the dependency-defect reports) |
| `harness/model/` | `blueprint.py`, `corpus.py`, `definitions.py`, `mapping.py`, `nodeid.py`, `ontology.py`, `reading.py`, `units.py`, `acquisition.py`, `operator_readings.py` | the pipeline's data: blueprint records, the corpus and its mechanically resolved definition graph, the mapping index, derived ids and paths, the closed set, the reading, the units (read from Core: factors, dimensions, spellings) and the parser of the figures a law states, the operator's acquisition profiles (`config/acquisition_profiles.json`) and readings record (`config/operator_readings.json`, read only) |
| `harness/store/` | `paths.py`, `state.py`, `ledger.py`, `gaps.py`, `deferred_gaps.py`, `budget.py`, `owner.py`, `jsonl.py`, `stages.py`, `snapshot.py`, `copy_entry.py`, `shared_failures.py`, `common.py` | where things live and the run's state: options and run directories, the law, concept and node ledgers, the gap ledger, the pending gaps carried over from an earlier run, the durable spend record, the owner of the library and its processes, the append-only JSON-lines files, a run's stages (`stages.jsonl`) and the immutable snapshot of a closed stage, a subset run's entry (what it copies from its source run, once), a gate failure repeated across laws and sessions, and the small helpers every layer shares (content digests, the time a record is written, whitespace folding) |
| `harness/lean/` | `lean.py`, `index_sync.py`, `skeleton.py`, `surface.py`, `render_formula.py`, `relations.py` | everything that reads or writes `library/`: lake calls, the registries, the skeletons, the Core surface, the formula renderer, the check of a trace's supplied relations against Core's computation |
| `harness/agents/` | `runner.py`, `session.py`, `render.py`, `openai_runner.py`, `shell_guard.py` | agent sessions (launch, relaunch on refusal, jail and allow-list), prompt filling and JSON extraction; `shell_guard.py` is the PreToolUse hook that runs a session's shell call only when its whole argument list equals a command of its allow-list; `openai_runner.py` makes one OpenAI Responses API call per tool-less session, in JSON mode, and one request at a time of a reviewer's tool session (`session.run_tools`) |
| `harness/checks/` | `validate_a.py`, `gate.py`, `aggregates.py`, `reuse.py` | the deterministic acceptance checks: validator A, the gate, the aggregate validator, and the gate's structural reuse checks (literal instances of a catalogued body in Core's exported, unexpanded syntax) |
| `harness/tools/` | `split.py`, `score_split.py`, `handoff.py`, `stage.py` | operator commands: the train/full Core swap, the test-run scorer, the export and verification of a split run's checkpoint, and a run's stage transitions and the amendment of its active stage, with the commands that read and restore a closed stage |

At module level, imports point one way. `model/` and `store/` import only each other; `lean/` and
`agents/` build on them; `checks/` builds on `model/`, `store/` and `lean/`; `phases/` uses all
of these, and `loop.py` and `__main__.py` sit on top. Some functions of the lower folders import a
higher one inside the function, to reach a phase or the loop when they run (`store/` reaches
`phases/`, `tools/`, `agents/` and `loop`; `lean/` and `agents/` reach `phases/`). A new module goes
in the folder whose role it has, and imports at module level only from the folders below it.

## Core structure

`library/TrafficSpec/Core/` is grouped into five layers, one folder each; a module's name is its
path (`TrafficSpec.Core.Language.Rule` is `Core/Language/Rule.lean`). `library/README.md` §1 lists
every file.

| folder | files | what it holds |
|---|---|---|
| `library/TrafficSpec/Core/Foundations/` | `Tri`, `Units`, `Time`, `Handles`, `Unknown`, `Temporal`, `Accumulate`, `SampledDuration` | three-valued logic with reasons, exact units, time and windows, the temporal operators, a rate integrated since a condition rose, the sampled time a condition held, the identifiers of tracks, regions, devices and assumptions |
| `library/TrafficSpec/Core/Vocab/` | `Ontology/*`, `World`, `Assumptions`, `Intentions`, `Facts`, `Params`, `Atoms`, `RegionTable`, `Primitives` | the closed vocabulary: the generated enumerations, the scene as data, the declared facts (`asm.*`, `int.*`, `fact.*`), the reading, one accessor per atom, the region tables a quantifier reads, the primitives |
| `library/TrafficSpec/Core/Language/` | `Formula`, `Semantics`, `EvalFast`, `Rule`, `Concept`, `RuleEval`, `Export` | the specification language (with `Term.cond`, a quantity selected by a guard; a comparison over it is decided wherever both selections agree), its meaning, the evaluator with a sub-expression cache, rules and concepts, the static check, JSON export |
| `library/TrafficSpec/Core/Runtime/` | `Identity`, `Admission`, `Grounding`, `Manifest`, `Monitor`, `Decode` | running a rule over data: track re-identification, what a trace must satisfy before any rule runs on it, grounding, source manifests, the monitor, decoding |
| `library/TrafficSpec/Core/Evidence/` | `Builders`, `Adequacy`, `TraceLint`, `Certificate` | witness scenes and scenarios, mutation adequacy, the admission check of a hand-written trace, a reviewer's case and its admission |

A Core file imports only from its own layer and the layers above it in this table. A rule file
imports `TrafficSpec.Core.Language.Rule` only, a concept file `TrafficSpec.Core.Language.Concept`
only, and a witness file its rule or concept and `TrafficSpec.Core.Evidence.Builders`.

## Commands

Run from this directory (`lake` is run inside `library/`, where `lean-toolchain` pins the toolchain).

```bash
bash setup.sh                         # elan + toolchain + Python deps (Python >= 3.11; fire, openai, jsonschema)
source .venv/bin/activate

bash scripts/setup_reviewer.sh            # once: the API key in ~/.config/traffic-spec/openai.env (mode 600), and a test call that is billed
source ~/.config/traffic-spec/openai.env  # in the shell that runs a loop with --reviewer_model

python -m harness init                # library/TrafficSpec/Readings/default.json template, registries, library build
python -m harness init --fresh --snapshot <run>   # first move <run>'s nodes and concepts to results/<run>/library_snapshot/,
                                                  # its unreviewed proposals to reading_proposals.json, resolved gaps to their runs' gaps.jsonl
                                                  # (it refuses while a gap is open)
python -m harness doctor              # hold every generated artifact to its source
python -m harness split --use train   # swap the training-only Core files in (archives the full ones under library/splits/full/)
python -m harness split --use full    # and back; `python -m harness split` reports which is active

# a run: archive the previous run's library and unreviewed proposals, then generate, review and label-check a
# corpus folder (`laws/example/train/` or a subset of it; without --laws and --ontology_file a run uses the
# training split and ATOMS_train.md) in three stages. A new run starts in its generation stage G0, and
# every launch names its stage; a launch that names none is refused. The launcher runs the stages and
# enters each next one itself (see *Remote generation, review and local label check*)
python -m harness init --fresh --snapshot <previous run>
RUN_ID=<run> LAWS=laws/example/<subset>/laws.jsonl MODEL=<claude model> REVIEWER_MODEL=<openai model> WORKERS=<n> \
  CLAUDE_BUDGET=<usd> OPENAI_BUDGET=<usd> REVIEW_BUDGET=<usd> BEHAVIOUR_REVIEWER=spec \
  LABEL_DATASET=<dataset>[,<dataset>...] scripts/run-generation.sh new

# the stage launches the launcher makes (`loop` with the run's options; a resume keeps the saved ones):
#   generation  --label_repair --label_deferred   plans, codes and gates; the concept review and the aggregate
#                                                 verifier run; no training recording is read
#   review      --review_stage                    the spec review of each generated law
#               (with --behaviour_review_budget_usd and --total_budget_usd)
#   labels      --label_stage --label_dataset <dataset>[,<dataset>...]
#               each law whose review allows it is checked on the training recordings in a candidate library
#               and routed by its outcome (a mismatch, or an unknown the rule can remove, goes to a repair;
#               aligned and unverified are accepted); at most --label_repair_attempts repairs per law and
#               --label_repair_budget over the run; attempts the operator gives back to a law (a `grants` row in
#               its label state: n, by, authorization, evidence, at) raise that law's limit and the run's by n,
#               and change no count, attempt row or dollar cap
# a stage is entered at an exported checkpoint (`handoff export`) of the stage before it:
python -m harness stage enter <run> --kind <review|labels|generation> --from <active stage id> --transition <id> \
    [--behaviour_reviewer spec]          # the run's first review entry fixes its reviewer

# build a training dataset from one restored delivery (see *The training dataset*); refuses an existing <out_dir>
python -m recorded.dataset build <delivery_dir> <out_dir> [--split train] [--jobs <n>] [--exclude <file.json>] \
    [--human_labels <file.csv>] [--operator_labels <file.csv>] [--library <dir>]

# the report-only source check of a dataset: each recording's trace against its source's declarations
python -m recorded.source_check <dataset> [--out <file>] [--laws <id>,<id>] [--jobs <n>]

# a test run on top of a training run, or of a test run over one: add-only, the base chain's nodes and concepts
# read-only; a law its laws file lists is planned again, so it lists only the laws to plan
python -m harness loop --run_id <test run> --laws laws/example/test/laws.jsonl --mode test --base_run <training run> \
    --ontology_file ontology/ATOMS_train.md --reading library/TrafficSpec/Readings/lasvegas.json --max_iterations <n> \
    --reviewer_model <openai model> --aggregate_verifier_model <openai model>
python -m harness score_split --run_id <test run>   # gap recall / precision / approximation rate

python -m harness validate --run_id <run> [--blueprint_file <blueprint.jsonl>]   # validator A in the run's context (the plan session runs it on its draft)
python -m harness validate --blueprint_file <blueprint.jsonl> --laws <laws.jsonl> --reading <reading.json>   # context-free: no accepted node, concept or mapping is known
python -m harness gate --run_id <run> --node_id <node>   # the gate for one node or concept id (what a coding session runs)
python -m harness surface                                  # the generated Core surface a coding session is shown
python -m harness verify --run_id <run>                    # today's gates on every record of the run and its base chain, the active library's witnesses (in Lean programs of at most 40 owners each), changed contexts; fenced records reported apart
python -m harness label_check <run> --dataset <dataset>[,<dataset>...]   # once the loop has stopped: the frozen library scored on the labelled training recordings of one or several datasets, each built from one delivery (over several, each law's outcome is also given per dataset); writes results/<run>/label_check/
python -m harness review_decide <run> - acknowledge --stop <stop-id> --record <record.json>
python -m harness review_decide <run> <law> reconcile --record <record.json>
python -m harness review_decide <run> - reconcile --record <record.json>
python -m harness review_decide <run> <law> rereview --record <record.json>
```

`acknowledge` confirms one stop of the run's sends, bound to its record's digest, and is refused
while a review call's outcome is unknown or kept evidence is lost or changed. `reconcile` settles
one review call of unknown outcome, named by its operation slot: `executed: false` is refused while
the call left an answer, a stream or a credential; `executed: true` settles the call at its
`cost_usd` and keeps its stored answer for the next review, or without one ends the slot failed. An
executed call is never sent again. An executed record may say how its cost is known: `cost_source`
(`reservation`, `provider_usage` or `channel`), `basis` (`operator_conservative` or `evidence`) and
`actual_charge` (a number, or `unknown`); a call with no verified cost is recorded as `cost_source:
reservation`, `basis: operator_conservative`, `actual_charge: unknown`, and the budget settles it at
its request's reservation (a `cost_usd` given must be that amount), which keeps occupying the budget
and is reported apart from verified spend; a call with no unresolved request has no reservation, and
`cost_source: reservation` is refused for it. Any other value is refused,
and the record goes to the budget's settlement as it is (a reconciled cost above the reservation
stops the run's sends, `bound_violated`). No stop is cleared by `reconcile`. A law the review held
for calls of unknown outcome alone is released by the run's next launch once each is reconciled:
back to `planned` with its plan, attempts and repair counts kept (no re-plan, nothing charged), its
active label repair taken up again, said in `TO_USER.md`; a hold of any other kind stays. With `-` for the law,
`reconcile` settles one request of the usage file whose outcome is not known, of any role (a planning,
coding or repair session, a verifier, a review request no operation slot holds): its record names
`run_id`, `decision: reconcile`, `request`, `executed`, `reason` (what the cost rests on) and with
`executed` its `cost_usd` (or the same `cost_source`, `basis`, `actual_charge` fields); the settled row
is appended through the budget's reconciled settlement under the request's own label, vendor and model,
and a request already settled, not in the usage file, or held by a review call of unknown outcome (its
slot is reconciled instead) is refused with nothing written. `rereview` (a record with `run_id`, `law`, `decision: rereview`, `by`
and `reason`) makes the law's next review send a fresh call instead of carrying its earlier answer;
it is not a stop. Any other decision is refused.

```bash
python -m harness stage handover <run> --to <review|labels> [--dataset <dataset>] [--behaviour_reviewer <name>]   # may the launcher enter that stage itself now (exit 0), or why the run waits (1) or needs the operator (4)
python -m harness stage verify <run> [<stage id>]          # the immutable snapshot of a closed stage (every closed stage without an id) against its stored export and blobs
python -m harness stage restore <run> <stage id> --into <agent dir>   # write the run as that stage's last export left it into a clean checkout of the stage's baseline commit
python -m harness handoff export <run> [--source_baseline <commit>]   # a split run's checkpoint for the other machine (see *Remote generation, review and local label check*)
python -m harness handoff verify <run>                     # before continuing a handed-over run: its code baseline, semantic inputs and files
python -m harness index                                    # regenerate the registries
python -m harness gap list                                 # every gap of the ledger with its latest decision
python -m harness gap decide <id> --state <accepted|retired|rejected> --decision "<words>" [--retired_by <revision>] [--resolved_by <place>|particular]
                                                 # the operator's decision, appended (the latest stands): a retirement names the revision
                                                 # that carries the span, a rejection where its decision now lives in the pipeline
python -m harness gap archive [--manifest <file.json>]    # end a round by hand, as a new run does: refused while a gap is open; every resolved
                                                 # gap moves to results/<the run that proposed it>/gaps.jsonl
python -m harness status --run_id <run>
python -m harness deliver --reading library/TrafficSpec/Readings/<reading>.json   # the operator's freeze when the library is delivered
                                                 # (default: Readings/default.json): records the day and every parameter's value,
                                                 # unit and convention under the reading's `frozen`; refused while a parameter is
                                                 # still proposed, while the reading has a defect, and when it is delivered already;
                                                 # it takes the library as `init` does. Afterwards every proposal that would change
                                                 # a value is refused, and the doctor's `delivered readings` check fails when a
                                                 # delivered value, unit or convention changed or the parameter is gone
python -m harness reopen --run_id <run> --laws <id>[,<id>]   # a law not accepted and not blocked on a gap back to open with a fresh
                                                             # budget; its held nodes, node-ledger entries and failed concepts are dropped;
                                                             # a law blocked only on its `decision:<id>` reopens with it; a request naming a law
                                                             # blocked on a gap not decided, or not naming a root law that holds one, is refused whole
python -m harness reopen --run_id <run> --laws <id> --admission   # only lets the paused admission rechecks of what the law reaches run again;
                                                             # refused on any operator root, except a dependency fence whose every cause is
                                                             # only such an unjudged gate (a dependent law may recover it; nothing is lifted)

# the monitor: decide accepted rules on a capture (a Core trace and its manifest); run it with the full split active
python -m harness split --use full
cd library && lake build monitor && lake exe monitor --manifest <case>/manifest.json \
    --reading ../results/<run>/reading.json [--rules <node id>,...] [--json] <case>/trace.json; cd ..
python -m harness split --use train                        # before the next training run
```

A gated node is accepted on its gate alone only in a test run. A training run gives `--label_repair` on
every launch and runs under `review: required`: its law is accepted once it holds a current review
credential and the label check routes it there. `loop` refuses an option that `Options` (`harness/store/state.py`) does not define.
Pass the other run options explicitly rather than relying on the defaults: `--workers` is 4 (up to four concepts
or nodes coded, and up to four laws reviewed, at a time; set it to the parallelism wanted), `--max_iterations` is 3, and
`--plan_batch` is 8 (`--plan_batch 1` plans each law in its own session, root laws first, so a law
that names another is shown the other's planned nodes and composes them by id). `--model <id>` pins
the Claude model of every planning, coding and judge session (unset, the CLI's default, which may
change between launches: pin it); `--model_prices` names the operator's price table (default
`config/model_prices.json`).

**Checkpoints and resume.** `results/<run>/state.json` is the run's one authority: after every
transition it is replaced atomically with the current iteration's progress (its stage, the outcome
of every concept and node decided so far, the records it carries from the iteration before, its
notes), the three ledgers, and the accepted and held records; the ledger and accepted files are
then written from it as projections, and a loop start completes them from it first. A loop started
on a run whose current iteration is short of `done` rolls back the sessions that were killed
mid-way (a task directory with no verdict), then resumes that iteration: its registration, repair
outcomes and integration are applied once, decided concepts and nodes keep their outcome (a saved
gate verdict is applied, not coded again), the rest are coded. `--max_iterations` counts iterations,
not launches: an unfinished iteration always resumes, and a new one is allocated only below the
bound. A resume takes the saved options for every option not given, and stops before rewriting
anything when the corpus, ontology, Core, prompts, base reading or base run differ from the saved
run. Those digests do not cover the whole harness, so the run also records the harness's run version
(`RUN_VERSION` in `harness/store/state.py`), raised by a change that makes earlier runs unsafe to continue: a
run started by another version or without a stage record (`results/<run>/stages.jsonl`, a new run's first
file), or one whose `--base_run` chain holds one, is refused by the loop, by
every command that loads it, by `verify` and by a handoff, before anything is touched, and is
continued only from a checkout of the code it started on, or replaced by a new run. The remote and
local stages of a split run run the same version. `--restart` discards the incomplete iteration instead, returning its planned laws to `open`.
One process owns the library at a time: the flock on `library/.run.lock`, whose file never changes,
with the owner's record (its nonce and its live child process groups) in the library's `.run.owner.json`,
replaced atomically. `init`, `split`, `reopen`, `verify` and `index` take it too, and so does a gate
run outside any session; a gate a coding session runs passes only under the owner that started the
session, on the same library. Every session and toolchain run has its own process group and carries
the owner's nonce and the library's path in its environment. A timeout ends the group. A new owner
refuses to start while a process of the previous one is alive, and `--force_takeover` ends them. A
process counts as the previous owner's only when its own environment carries that owner's nonce or
this library's path: a recorded process-group number is a hint, never a reason to end a group.
When the record cannot be read, a process carrying this library's path still blocks the takeover,
and one whose library cannot be told is named and never ended. No session may write these files,
and the gate's scope check ignores them. SIGTERM or SIGINT stops every launch and relaunch and ends every
child. The doctor runs at every loop start and refuses a run on a failure.

**Parallel coding.** `--workers N` runs up to N concepts, then up to N nodes, at once. Each item's
coding session, gate, review and outcome are one task; when a task ends its outcome is applied and
committed at once, and every item that has become ready starts, so a slow session holds up only
the items that depend on it. An item is ready only when every concept it calls and every node it
composes is accepted; a provider returned or failed in the iteration holds or returns its
dependents by the usual routes, and nothing is coded on an unaccepted provider. Every gate
and skeleton build holds a library-wide lock while it regenerates the registries and builds, and
a gate registers only the accepted ids plus its own, so a half-written sibling never enters its
build; the scope check tolerates the files of every task whose run overlaps the session's, and the
files the loop writes for another node meanwhile (the operator's reading and the gap ledger). A gate's evaluation,
and every Lean program of a review, runs after that lock is released, beside the others: each
imports Core and the modules of its own registry (those its gate registered) instead of the
generated one, which another gate may be rewriting, so one slow evaluation holds no other gate up.
They share an evaluation lock that only the isolated rerun of a resource failure takes alone.
Integration holds the library-wide lock throughout. `--plan_turns` caps a plan or
repair session.

**Parallel repairs.** In the labels stage `--workers N` also runs up to N label or review repairs at
once, each of a different law, in its own candidate; `--workers 1` keeps them one at a time. The
passes stay: each law has one turn per pass, a pass begins only once every turn of the one before
has ended, and the repairs in flight count against `--label_repair_budget`. Every production write
(opening a candidate, a commit, the filings and routing that end a repair) holds one commit token,
first come first served, and the order the repairs committed in is said in `TO_USER.md`. A kept
candidate whose production another commit moved since it opened is re-opened on production as it
is now with the same change set and checked again there, against the label and review results
established now; gate verdicts, label checks, review answers and concept reviews whose inputs did
not change are reused. One that rewrote a record, a file or a reading entry another commit rewrote
since is superseded: rolled back, not counted, its law asked again in the same pass. A change to the
production tree that no repair's commit or filing accounts for halts every repair in flight: each
is rolled back unpublished, no law is charged, and the run pauses on the files as on a coding
session's scope violation. Each candidate copies the library with its build outputs, so N repairs
need the disk of N+1 copies. The evaluation lock and the label check's monitor processes are shared
by every candidate.

**Labels and unknowns.** A label judges the ego (the trace's subject) over the whole recording
(label contract v1, the only one: a dataset or a label that states another contract is refused).
The fixed set, the label contract, the scoring code (with `Explain.lean`) and the limits are bound
at the run's start; a change refuses resumption. An unknown recording keeps its reasons as
blockers, each with a class and a handling: only `library` sends the law to a coverage repair
(outcome `undecided`); `data`, `harness`, `aggregate` and `investigate` are reported. Core reads
every observation of a recording, its start and end included, so no reason arises from the
recording's boundary alone. The source check is computed once with the fixed set and stored in
`results/<run>/source_check.json`; it changes no status, and only a label repair is shown it, as
diagnostics. `harness label_check` scores a stopped run's library again on the datasets it names,
outside any stage (`results/<run>/label_check/`); nothing it finds reaches a plan, a repair or the run's notes.

**The training dataset.** The label check and `recorded.source_check` read a dataset folder built
once from one data delivery (`recorded/dataset.py`). Every delivery is independent: a dataset's
traces, manifests, labels and validation all come from one delivery, nothing of another is mixed in,
and a new delivery gives a new dataset folder and a new data version. A delivery is a restored
directory with `recordings.csv` (`recording_id`, `case_id`, `cell_id`, `law_id` and the relative
paths of each recording's `video`, `trace` and `metadata`), `inputs/shared/manifest.json`,
`sets/demo-train/{manifest,scope,selection}.json`, and beside each `trace.json` its `manifest.json`
and `metadata.json` (`expected_label`, `trace_sha256`, `manifest_sha256`, …).
Only the demo-train set is read: a recording whose path lies outside `work/demo-train/` or that the
selection does not list as an accepted training member is refused before any of its files is read.
Each trace and manifest must have the sha256 its metadata states. Recordings are grouped by their
manifest's sha256 into sources (one per scene-graph generator or adapter version), and the monitor
and Explain read each recording's trace with its source's manifest. The folder holds:
- `sources/<manifest sha256>/manifest.json`, projected onto the active split once per source
  (held-out atoms dropped, split atoms it does not list declared absent), and its `projection.json`;
- `recordings/<recording_id>/trace.json` (projected: unchanged but for retired road-user classes)
  and `record.json` (its source, delivery paths, metadata sha256 and the trace's projection record);
- `INDEX.csv`, one row per recording: `recording_id`, `case_id`, `law_id`, `source`, `verdict`
  (normalized), `recorded_label` (as delivered), `scenes`, `trace_sha256`;
- `DATASET.json`: the layout, the data version, the split, the label contract (v1), the delivery's
  path and identity, the sources, the exclusions with their reasons, and the counts.

A label is read from the metadata: `violation`, `violated` and `non_compliant` mean violated,
`compliant` compliant, `not applicable`/`not_applicable` not applicable; null, empty, `unknown`,
`inconclusive` or `Unresolved…` mean no label; so does `judgment call`/`judgment_call`: the
recording awaits its label from the independent human study, outside the pipeline, and is
unlabelled until then (the pipeline keeps no field, output or count of its own for it); any
other label string, or a stated label contract other than v1, refuses the build. `--human_labels`
names the study's labels as a CSV file (`recording_id`, `verdict`, `basis`; verdict `compliant` or
`violated`): each row replaces a judgment call of the delivery, recorded as `human study: <verdict>`,
and counts from then on as a plain label. `--operator_labels` names the operator's rulings, a CSV file
of the same columns (verdict `compliant`, `violated` or `not_applicable`): each row replaces the
recording's label whatever the delivery gave, recorded as `operator ruling: <verdict>`. A recording is
listed in at most one of the two files; the delivery's own label stays in the recording's
`record.json`, and every applied row in `DATASET.json`. The data version is
the sha256 over the delivery's identity (its shared files and every included recording's metadata),
the split's atom ids, the label contract, the exclusions, each source's projected manifest sha256,
each recording's id, source, projected trace sha256 and label fields, and the rows of the two label
files. A dataset folder of
another layout (such as an archive-and-revision-package folder) is refused when read, with the instruction to rebuild it from one delivery.

A run may read several datasets, each built from its own delivery: `--label_dataset` (and
`label_check --dataset`, `LABEL_DATASET`) names their folders joined by a comma. Each is read apart,
with its own `DATASET.json`, `INDEX.csv` labels and source manifests; nothing is merged. A dataset is
named by its key, the first 12 hex digits of its data version, and a recording by
`<dataset key>:<recording id>`, so equal recording ids in two datasets are two recordings. The run's
comparison set then records each dataset's data version, index digest and split (`datasets`), and its
`data_version` and `index` are digests over those, in key order. Two datasets of one delivery, the
same data version twice, or datasets of different splits are refused. One folder reads exactly as before.

**The concept reviewer's session.** `--reviewer_model <model>` is required: a model of another
vendor than the agents', such as an OpenAI model (`--allow_same_vendor` overrides the check;
`OPENAI_API_KEY` must be set in the loop's shell, and no Claude session is launched with it; only
`--dry_run` runs without a reviewer). The spec reviewer calls the same model (see *Status of the
review stage*). The aggregate verifier is configured on its own: `--aggregate_verifier_model` (also
required), `--aggregate_verifier_effort` and `--aggregate_verifier_budget_usd`. A concept the gate
accepts is reviewed in one tool session (`session.run_tools`, from `harness/phases/review.py`) with
two function tools and no other:
- `run_instance` runs one divergence, in a directory of its own under the review directory's
  `checks/`, and returns what the harness makes of it with the messages: `confirmed`,
  `agrees`, `unusable` or `schema defects`. No adjudicator is asked.
- `submit_review` runs the schema checks and the same program on every divergence of the exact
  answer. An answer with a schema defect, or a divergence that cannot be evaluated, comes back while
  submissions remain; the last submission stands.

Both run one Lean program over the divergences they are given (`execute_concept_divergences`). It
decodes each trace, derives the occupancy of every observed track from its footprint and the
boundaries (`TraceLint.completeOccupancy`), runs the trace check (`TraceLint.checkTrace` in
`Core/Evidence/TraceLint.lean`: exact, with no tolerance), and then runs the concept, as the
divergence's instance names it (`Concept.asRule`), at the observation `at`. A fresh trace holding a
key the decoder does not read is refused, naming the key. A relation Core can compute from the scene
is never supplied (`harness/lean/relations.py`): a fresh trace that supplies one is refused, and a
saved trace replayed later has it stripped and is run again.

`--review_checks` (8) and `--review_submissions` (3) are counted apart, so a submission is always
possible once the checks are spent; a session may make up to four requests more than its checks and
submissions, for answers that call no tool. A divergence is run once per session (one with a schema
defect is not run at all): the concept, the reading and Core do not change while the session runs.
Each launch keeps its evidence in its own directories (`checks/L<launch>/`,
`submissions/L<launch>/`). Each request is reserved and recorded on its own
(`review_concept:<concept>:L<launch>.r<n>` in `usage.jsonl`), and the session has one deadline,
`--session_timeout`. A request the API refuses or fails relaunches the whole session, as for any
session, with no retry inside the request (the first relaunch after the API failed a request, a
5xx, a timeout or a lost answer, comes after a minute); the API's reason, sanitized, is kept in the
session's stream.

A review that cannot decide defers the concept, at one of four stages:
- `certificate`: the review's Lean program did not run. The concept is held, nothing is counted, and
  `TO_USER.md` asks for the loop to be run again later.
- `reviewer`: no usable answer came, or a challenge could not be evaluated and no item is upheld;
  `evidence`: a challenge to carry over was not extended. The concept is coded again next
  iteration; after `--session_retries` + 1 consecutive deferrals at one stage, it is held and every
  law that reaches it waits for the operator, uncharged.
- `concept_adjudication`: the adjudicator's answer stays invalid after one re-ask, and an item is
  never upheld by default. A second consecutive deferral closes the concept
  (`judge_protocol_failure`).

A judge's valid answer is kept with the digest of its prompt, model and effort, and the same request
asked again in the same directory takes it back instead of a new session.

**Rulings.** Every concept ruling is kept in `results/<run>/rulings.jsonl` (append-only; a ruling
is identified by its challenge or its structural finding, and a re-judgment appends a row that
supersedes the previous one). The spec review writes no ruling there: its rows are kept in
`review_evidence.jsonl`. An operator who finds a ruling wrongly upheld sets its `ruling` to `retired`.
`--review_effort` (high) sets the reviewer's reasoning effort.

**The concept review.** The second vendor (`prompts/review_concept.md`) reads the contract, the
record with the coder's readings, and the body rendered as prose, and writes every situation in which the body decides differently from the
contract as a trace with an instance (a spelling for each literal formal, a value for each
parameter, a value for each `nat` formal, a track for each track formal) and the observation `at`
the verdict is read at; the harness runs the concept on it as a rule (`Concept.asRule`), so a
divergence counts only where the body's executed verdict at `at` differs from the contract's. The reviewer runs each divergence first with `run_instance`, and submits with
`submit_review`, under the counts above. One on which the body gives the
contract's verdict is an advisory, and a challenge that still cannot be run
(a schema defect, a trace that does not decode, an incomplete trace) defers the concept at stage
`reviewer` unless an item is upheld. The record shown names the literal formals the instance fills
(none: `instance.literals` is `{}`). A concept of kind `quantity` returns a value: its divergence
states the interval the contract's words put the value in (`contract_value`, `lo` and `hi` with
their units, of the value's dimension as inferred from the body), which the harness passes as the
instance's `bounds`, so the value outside the interval confirms it, as a quantity's witnesses are
checked; the value the body computes at `at` is shown beside the interval. A parameter value outside
the domain its meaning states is an advisory. Every ruling on a concept is kept with its instance, so
before a later version of the concept is reviewed its upheld items are run on it again (each formal
matched by its type), each from its effective row. A challenge decided under the current contract
(the same `contract_digest`) is satisfied where the body gives its claim and goes to the adjudicator
where it does not. One decided under another contract, or recorded without a digest, is rechecked
(`prompts/recheck_concept.md`): shown only the current contract, the contracts of the names its
words use, the parameters with their values and the executed facts, never the body or the recorded
claim, it answers what the contract decides there (`holds`, `fails`, an interval for a quantity, or
`undecided`). The body within the answer satisfies the challenge (under a new id, with `lineage` the
old case, when the answer is not the recorded claim). A body outside it sends the case, renewed under
the current contract (the answer as its claim, the recheck's quote as its words), to the concept
adjudicator in the same review. `undecided` becomes the challenge's claim: it is carried to the
reviewer, never compared; the answer may say whether the facts it turns on are missing or the contract
does not decide (`undecided_by`), and the review's outcome counts the two apart. What the recheck
records carries the current digest, so the challenge is not rechecked until the contract changes
again. A challenge that cannot be run on the new version
(its formals, its trace, its history, a unit or its grounding) is shown to the reviewer under
*Challenges to carry over*, as is one whose claim is `undecided`. An extension of it must keep its
trace, each old formal's value and its claim (unless the claim is `undecided`), and its contract words
unless they are no longer verbatim in the contract (new words or a new claim make a new case id with
lineage), and the review defers at stage `evidence` until one comes. Each confirmed divergence, and each valid `not_general` item
(words of the contract or the body tuned to one use), goes to the concept adjudicator (`prompts/adjudicate_concept.md`), with the
executed facts rendered from the trace (`render_formula.trace_facts`, keys the decoder reads only; a
saved trace's other keys are listed apart as unverified annotations) apart from the reviewer's prose.
It rules by the contract's words and by its own earlier rulings on the concept, and an upheld item
returns the concept to concept repair. An upheld `not_general` item is a structural obligation
(`concept_structural/1`), decided again before every later review of the concept's lineage. The
dismissed items and the reviewer's advisories are recorded on the accepted concept and shown in the
catalogue beside its contract. A concept's review runs as part of its task, beside the others. A concept that has
failed in a run stays failed: a plan that names it again is returned
and charged, and only `reopen` of the laws that used it clears it.

**A defect of a concept found by its caller.** A coder (of a node or a concept), or a node repair
withdrawing with kind `concept`, that finds an accepted concept it reaches computing what that
concept's contract excludes writes `dependency_defect.json`: a concept divergence. The harness
checks its form and that the task reaches the concept, runs the concept on it, and sends a
disagreement to the concept adjudicator. Upheld, the concept version is fenced in the run's state
(`fenced`, reason `dependency_defect`: no new record may call it, and a later version is not
fenced), its accepted callers are
listed in `TO_USER.md` with the subset command that re-runs their laws, a reporting node's law
returns to the planner to supersede the concept or map around it, and a reporting concept waits for
the successor. A report that is malformed, names a concept the task does not reach, or shows no
disagreement is noted, and the task's own outcome stands (a repair that withdrew on it returns its
law).

**Dependency contexts.** Each accepted record keeps the version of what it was judged with, built
from:
- the record itself;
- its files;
- the concepts it reaches and the nodes it composes, with their versions and fences;
- its reading values with their units and their reviewed or proposed status;
- its aggregates;
- Core, the ontology and the review configuration.

A coding task stores the version its gate ran on, and a saved verdict is reused only when the
version is unchanged. Before integration, a record whose context changed is checked again (a
concept's upheld challenges run again on its body, a node's definition references read again); one
that fails is fenced (reason `context`), and so is every record that calls it.

**Fences and the active library.** A fenced record (`state.json`, `fenced`: its reason, evidence,
the record version it fenced and the run that accepted that version) stays visible to the planner,
as a repair subject, but is out of the operational library: the library's `.inactive.json`,
rewritten at loop start and whenever a fence changes, keeps it out of every registry build. A fence
applies only while that version is the effective record. A replacement accepted under the same id
is active, and the old fence moves to `fence_history`.

At loop start, before any session, the run:
1. restores its base chain's aggregate admissions;
2. holds each inherited and accepted record to today's gates (the admission recheck). Verdicts are
   cached in `admission.json` under what each rests on: the record's context and the gate's
   implementation. A record the run's own gate accepted is entered there when it is accepted, so it
   is gated again only when something its verdict rests on changes. A node reading a rule-set
   operator also keeps its judged verdict under its key without the library its operators range
   over (`judged_key`): when only that library changed, its gate builds the registry as it is and
   runs only what reads the library (the static check whose clauses read every registered rule, then
   the real-library report), keeping the judged verdict; where a witness's own set members compose a
   rule outside them and the node's closure, the witnesses read the library too and the whole gate runs;
3. checks every record whose context is new or changed against its obligations.

Each admission gate registers only its subject and the records it needs, so an unrelated broken
file cannot stop another record's check. Each record is checked against its own law, from whichever
corpus of the chain holds it. A check that cannot be made because the toolchain does not run stops
the run before any spend. An accepted record whose evaluation exceeds the gate's deadline, or panics
in isolation (named as a Core defect), is not judged: it stays as accepted, with a notice, and is
checked again at the next launch. Notices found
at start are kept in the snapshot until `TO_USER.md` receives them.
- **A failure is fenced** (reason `gate`), and so is every record that calls it (reason
  `dependency`).
- **A kept node that is fenced or calls a fenced record** (one whose law the subset does not list)
  stops the run before any spend, with the exact `scripts/subset_laws` command that adds its law.
  A split run does not stop for one fenced for a cause of its own: in a generation launch a copied
  law joins the subset, uncharged, and a law the run plans goes back to its planner with the
  rejection, one attempt counted (it closes as failed once its attempts are spent); in a review or
  labels launch, which plans nothing, the law is held on `decision:<law>`.
- **A successor of a fenced version** keeps its contract and needs no counterexample: the fence
  stands for it. The gate's duplicate check leaves fenced versions out.
- **A pending candidate that uses a fenced record** is not coded, or is held at integration. Its law
  returns to the planner, uncharged.

Plan validation returns a node or concept record that claims an atom or primitive reading a region (other than a region kind) without claiming, for each of its region arguments, a kind that can bind it: one whose regions include a kind Core declares there (`TraceLint.regionArgKinds`: per atom or primitive and argument index, the named kind lists the trace check holds the field read there to, or any; printed by `scripts/RegionKinds.lean`, cached in `library/.lake/region_kinds/` on the split, Core, the exporter and its schema; a build-time `#guard` holds the table to exactly one entry per region argument of the dispatch tables; a failed export or a missing entry stops the run as a validator fault, never read as any; a probe of Core over admitted traces, among the development tests (not versioned), is a regression test that refutes a table too narrow or too broad and never supplies a constraint). A concept with a region formal is exempt, its caller's quantifier naming that kind. How the region is tied to the road user is the formula's, checked at the gate (`UNANCHORED_VARIABLE`). Validator A returns a concept
whose contract states a figure its `literals` do not declare, and one with a literal formal whose
values are region or device kinds that does not claim the kind atom of each (the body reads them all).
It also returns a node scenario other than `blind` that expects unknown: only `blind` carries masked
atoms into its witness, and `Scenario.run` admits an unknown witness only for an atom its manifest
masks. Whether a `blind` mask leaves the rule unknown is the gate's, on the built witness.

**Do not edit the pipeline tree while a loop runs.** The gate digests the whole tree; an edit to the
harness or the prompts during a coding session is a scope violation of that session, and pauses the run.

**Sessions are isolated, jailed and allow-listed.** Every agent session runs with no settings
file, no CLAUDE.md, no plugin, no MCP server and no skill: its context is its prompt. It acts under
an allow-list (default permission mode, prompts auto-denied) from a working directory that holds
only its own files: a plan session reads and writes its plan directory and runs the validator
command exactly as given; a coding session reads Core by absolute path, edits its own two files,
writes its task directory and runs the gate command exactly as given; readers and judges have no
tool. Shell rules are exact commands, never prefixes. Deny rules on the frozen trees and the gate's
whole-tree digest sit underneath, so a change anywhere outside the node's two files is
`SCOPE_VIOLATION`, the node is rolled back and the stray files are named in `results/<run>/TO_USER.md`,
with the task's `baseline.json`, which holds each library file's digest before the session: only
those files are restored, never the whole tree. A scope violation is the coder's, never the plan's or
the contract's: no report of that session is judged, no repair or plan session sees it, no attempt is
counted, and the record is coded again as it is. Two conditions are independent. While a file a
session changed outside its own is not back at its `baseline.json` digest, no coding session starts
and the run stops `awaiting_operator`; only restoring those files lifts that pause (a reopen does not,
and nothing accepts the files as they are). A record whose sessions reach the scope bound (two
violations) is held for the operator with `scope_budget`; `reopen` clears that count. Inside a label
repair's candidate, every session (repair, re-ask, plan, concept repair, coder, judge) is followed by
the commit's own production-tree check; a scope violation or a moved tree stops the candidate, judges
no report and rolls it back unpublished, filing none of its change requests or gaps. It counts no label
repair, only one scope count of the law that opened the candidate (once per candidate, bound two). A
trusted answer from before the violation is kept (a coder's violation codes the same repair answer
again); the answer of a session that went out of scope is never read again (a repair session's is
kept on disk and a new session is asked). A production file such a session changed pauses the run as
above; the rollback never lifts that pause.

**One library per run.** `library/` holds the rules and concepts of exactly one run (and its base
chain), because `index_sync` registers every file on disk that `.inactive.json` does not exclude. At start (`loop.check_library_isolation`)
a node or concept on disk that neither the run nor its `--base_run` accepted is moved into the
snapshot of the run that accepted it, the base run tried first, never over an archived copy (else
into a dated `results/library_strays_*`); one they accepted that is missing is restored from the
run's snapshot, and the run refuses to start only when it cannot be.

**Subset runs.** A development run that re-formalizes part of a corpus takes its files from
`python -m scripts.subset_laws <run> <source run> <corpus laws.jsonl> <law id>…`, which writes
`results/<run>/laws/laws.jsonl` (the source's corpus with each listed law's current row),
`definitions.jsonl` and `replan.json` (the listed laws; with `--concepts <id>…`, also the source's accepted
concepts an audit found defective, which are planned again rather than copied; with `--drop <law id>…`,
the source laws the named corpus no longer holds, which the run leaves out), and is launched in its generation stage with
`--copy_from <source run>` (the launcher's `new` with `COPY_FROM`). The source's corpus is the one its
active stage was built on: the corpus file as it stands while it digests as the stage recorded, else as
the stage's code baseline commit holds it (a commit missing from the repository must be fetched first), so
a source whose corpus was revised since can be copied from. Before anything is written the
launch refuses a source that is not a staged run at a checkpoint (an active label repair whose
candidates are all ended is no refusal: nothing of labels or repairs is copied), a source law with no complete plan
that is not listed, a source node that composes a listed or dropped law's node, a kept node or concept that reaches a listed concept, a
listed concept the source has not accepted, a source law whose words changed, a source law the run's
corpus lacks that is not dropped, a dropped law the run's corpus still holds,
and a library file that is not the source's committed version, printing the command that passes. Nothing
of a dropped law is copied (its ledger entry, plan, nodes, fences and their rulings), nor a concept only
dropped laws use; `copy.json` records both. At
its first launch the run copies, into its own state and library, every law not listed (an accepted one
as `planned`), with its records and their files, the fences, the concept rulings, the aggregate
admissions whose inputs are unchanged, and the declarations and reading entries they read, and records
the source's identity and digests in `results/<run>/copy.json`, and reads nothing of the source
afterwards. A copied law also brings its review evidence: its last review row when that row is a
judgment a review carries, the row it carries, the operations they rest on (renamed
`copied:<source>:<id>`, in `results/<run>/copied_review/review_operations.jsonl`) with their calls' files
(under `results/<run>/copied_review/`), and its pointer to its last row, each marked `copied_from`. A copied
row is never a credential: the run's review stage carries its judgment, with no call, where the law's
review input is unchanged (and it was judged under the run's coverage policy and credential), as it
carries its own, and reviews the law afresh where the input changed. Nothing of a listed law's review, no
label result and no acceptance is copied. Only listed laws, and a copied law whose record
fails today's gates (it joins the subset), are planned; the review and labels stages then review and
label-check every law. A copied record is the run's own and may be repaired like any other. The
deliverable is the newest run's library: the source may be kept to compare effects, but is not resumed
or rescored in the tree that holds its copy (the loop, `verify`, `reopen`, `index` and `label_check` refuse it).
`summary.json` counts the listed, joined, copied and revised-copied laws apart. A source run needs to
be present only on the machine that launches the copy's first generation: bring its run directory in,
untracked, with `git archive`.
`python -m harness init --fresh --snapshot <run>` moves every rule, concept and witness file,
tree layout kept, into `results/<run>/library_snapshot/` (a timestamped name when `--snapshot`
is omitted) and rebuilds the empty library. Resuming a run with the same `--run_id` needs no
snapshot: its accepted records match what is on disk. `--mode test` requires `--base_run`; such a
run adds concepts and supersedes none (the gate returns `TEST_ADD_ONLY`).

**Editing Core under a split.** The Core directory holds the variant `library/splits/ACTIVE` names.
Edit Core only with `full` active (`python -m harness split --use full`), then switch back with
`--use train`: the switch re-archives the full files and regenerates the training variant from
them. The doctor's `core matches split` check fails when Core drifts from its source.

`--dry_run` renders every prompt and runs the deterministic phases without launching a session.
Session options: `--plan_effort`, `--code_effort` (default `high`), `--judge_effort` (default
`medium`) set `claude --effort` per phase; `--max_turns` (80) caps a session's turns, and its cost
is capped by its role: `--session_budget_usd` ($20) a plan or coding session and the aggregate
selection, `--repair_budget_usd` ($8) a concept or node repair, `--judge_budget_usd` ($2) a tool-less
answer (an adjudication, a recheck); a session past its cap is cut off like one
past its turns; `--session_retries` (2) is each task's operational retry budget within one loop
launch: at most `session_retries + 1` launches per task, counted from the launch records kept in its
directory, each recorded before its call starts, and from the launches that did not run since the task
last ran in its directories of other iterations or candidates (a node's coder is one task whichever
iteration or label-repair candidate it runs in); a new loop launch grants a fresh allowance. The
relaunches are of a session the account or the API refused (a usage limit, an API error, a
timeout with no answer), made `--retry_wait` (900 s) apart for the limit or the outage to clear (the
first relaunch of a reviewer session whose request the API failed comes after a minute), and of a
coding session cut off by its turn cap, budget or timeout, relaunched at once: its files keep the
candidate the cut-off launch left, its prompt says so with the verdict of that launch's last gate
run (`last_gate.json`; the note is kept as `relaunch_note.md`), and it may run the gate at least
half of `--gate_budget` again. A
session the account refused holds its task, uncharged, once its relaunches are spent, and the loop
stops after the iteration (`infrastructure_failure`), in the labels stage too: a label or review repair
a part of which did not run waits uncharged, and the next launch takes it up. A coding session that ran and was cut off at every launch is no outage:
its task is judged by the harness's own gate on what the last launch left (a candidate too slow
to evaluate is `GATE_TIMEOUT`), and the run goes on. A plan session cut off before it wrote a law's node returns
that law once uncharged. A request the API rejects as such (400, 404, 422) is a harness defect,
reported and never sent again until the effective request (its input, model, tools, effort and
output cap) changes. `--plan_batch` (8) is the most laws one plan
session is given; `--workers` (4) the coding sessions run at once, the laws the review stage reviews at once, and
the label or review repairs the labels stage makes at once;
`--plan_turns` (80) the turn cap of a plan or repair session; `--restart` discards an interrupted
iteration; `--gate_budget` (6) the gate runs a coding session gets; `--concept_attempts` (3) the
coding attempts a concept gets, its first and its repairs, separate from the laws' `--plan_attempts`
(2); `--node_attempts` (2) the coding attempts a node gets, its first and one after a node repair
session, before its law is returned to the planner; `--reviewer_model`, `--review_effort`, `--allow_same_vendor` as above. A session the account or the API refused is
never counted as one of the law's attempts: the law is deferred to `open` and the loop stops after
the iteration.
A training or test run needs the training split active (`python -m harness split --use train`);
the doctor's `ontology generated` check follows the active split and its `training split` check
holds the training variant to `ATOMS_train.md` and `split_atoms.json`.

## Remote generation, review and local label check

A training run is generated, reviewed and label-checked, in that order, in stages that never write
the run at the same time, and may be split between two machines. The **remote machine** generates:
it plans, codes and gates laws, with the concept review and the aggregate verifier, and reads no
training recording (`--label_deferred`). The review stage (`--review_stage`) runs on any machine
that holds the reviewer's pinned dependencies and reads no training recording: the spec reviewer
compares each generated law's rules with the law's words. The **local machine** holds the training
recordings: it label-checks every law with training data whose review allows it, repairs review
findings and label mismatches, and accepts a law only when its review and its label check both
hold, or, for a law without training data, on its review alone, counted apart (`--label_stage`). Each finished iteration is exported as a checkpoint, committed to the run's
branch and pushed, and the other machine continues from it.

**Branches.** The code baseline is the branch `remote/full-train-generation`. Each run has its own
branch `runs/<run id>`, created by `scripts/run-generation.sh new` from the baseline's tip; that
branch only appends the run's checkpoint commits on that baseline, and development code is never
merged into an active run. `resume` refuses a run branch that does not descend from its active
stage's code commit (the commit of the stage's latest amendment, else its transition commit, else, for
the first stage, the run's baseline commit) or holds a merge commit after it, and the loop refuses any
change to the code the run is pinned to (below). Newer code enters a run only by a stage transition
(`stage-enter`, at a checkpoint) or an amendment of the active stage (`amend`, for code that does not
change the run's specs); otherwise start a new run from the baseline's new tip.

**What waits.** On the remote machine a law whose nodes all pass the gate is kept, with its
generated nodes, and recorded as not accepted (`awaiting_review`); it is accepted only by its review
and its label check together, by its review alone in the local stage when the run's training-data
table gives it no training data (`accepted_without_training_data`), or, when its every node is a
permission, by its permission exemption in the review stage. Whether a node may be built on another is decided per node, never by its law's formal
acceptance (`Availability.code`): a node is usable for building once it is published (integrated),
its law planned or accepted with the node in its current plan, not fenced, with admission evidence
under its current key, and so is everything it composes and calls. Inside a law, its nodes are built
in dependency order within one iteration; another law's node is composed once it is published, the
next iteration; a law naming a planned law in its text is planned at once. A dependency whose law
is blocked or failed, or a node that is fenced, holds the dependent law for the operator on the
root's token (`decision:<root law>`, `waits_on` the root); a law closed after its dependents were
accepted revokes their acceptance the same way. A record whose admission gate exceeded its deadline
has no evidence (`unjudged`): neither it nor anything on it is usable or work; after two timeouts
under one key its recheck pauses until `harness reopen <run> --laws <law> --admission`. When nothing
runnable is left without a review, the remote stage pauses (status `awaiting_review`) instead of
spending iterations, and the run goes to the review stage; when the review stage has nothing left, it
pauses (status `awaiting_labels`) and the run goes to the local machine. After the local stage has checked and
repaired the waiting laws (status `awaiting_generation`), the run goes back to the remote machine,
where the laws that waited on them continue. A large corpus may need several such handoffs. A
stage hands the run over only when the other stage has work, judged by that stage's own work
(never by a provider's ledger state alone: a planned provider may be generated and awaiting its
labels); otherwise it ends `paused_budget` (the run-wide label repair count, `--label_repair_budget`,
no longer funds a law awaiting its repair; a law whose own `--label_repair_attempts` are spent is held
for the operator instead), `awaiting_operator` (nothing can move an open law but an operator's
decision: a node or an active label repair waiting on a blocked or failed law is no work on either
side, whether or not other laws run: the dependent keeps its plan, its held nodes and its attempts,
and the stop reason names each such law with its state; a law whose plan or node repair is blocked only
because it composes a node of such a law stays blocked, uncharged, and keeps the stage from ending
`complete` as well) or `complete`. A cycle
of laws each waiting on the next is held for the operator (`TO_USER.md` names it); nothing is retried.

**Status of the review stage.** This harness registers one production reviewer, the spec reviewer
(`spec`, `harness/phases/review_spec.py`), and its stand-in `spec-test` for rehearsals and tests (it sends
nothing; its rows carry the test credential, which no production run accepts). A run's reviewer is
fixed when the run first enters its review stage: that `stage enter --kind review` names a registered
implementation (`--behaviour_reviewer`; the launcher passes `BEHAVIOUR_REVIEWER`) and records its name
and implementation digest in the new stage's policy; every later review entry keeps it, registered as
fixed (`stage enter` refuses otherwise). The spec reviewer calls the run's reviewer model (`--reviewer_model`, as the
concept reviewer does, a gateway's model written `openai:<name>`), and its digest is of that model, so
a run never moves to another model: a later entry or launch on another reviewer model is refused. An
answer may report the name requested (less `openai:`) or a name of the spec reviewer's approved list (`SERVED_MODELS`:
`gpt-6.1-sol`), compared exactly; any other name stops the run's sends (`wrong_model`, the stop naming
the reported model). A run that requires the review generates without one and
then waits at its generation stage's checkpoint (`awaiting_review`). The transition that first
enters a review stage may bring the reviewer onto a run generated on code without it: the reviewer's
files, its billing and its wiring into the stages (`FIRST_REVIEW_FILES` of `harness/tools/stage.py`,
and `harness/phases/review_schemas/`) may change in that one transition, and only while the closing
stage fixed no reviewer, the run holds no review row, review operation or review state of its own
(what a subset run's entry copied from its source, marked `copied_from`, is not its own), and the
gate, scoring and generated-prompt digests, Core and the ontology are unchanged. A changed prompt
among them still needs `--prompts-approved` equal to the new prompts' digest (`PROMPTS_APPROVED` of
`scripts/run-generation.sh stage-enter`), so this entry is the operator's, never the launcher's
automatic one. The spec reviewer refuses to be fixed while a file of its implementation is missing, its list of
served model names or its input bound is not set, or the run's ontology has no approved list of
titles. Its input bound (`INPUT_BYTES`, one constant in `harness/phases/review_spec.py`, which the render
applies) is 850,000 bytes, by the operator's rule: well above every prompt measured (the largest so far
426,435 bytes), and the largest prompt the model is sure to accept without counting tokens (one token
per byte of the request, its JSON body allowed 5.5% above the prompt, plus the budget's framing tokens,
stays under the model's 922,000 input tokens).

**The review stage.** `RUN_ID=<run id> STAGE=review scripts/run-generation.sh resume` runs it. For each
law, its two samples remain sequential. Different laws overlap their model calls, up to
`--workers` at once (`--workers 1` keeps serial execution). Rendering, judging, operation
records and progress writes remain serialized on one read-only candidate; the transport shares the
existing reservation and stop gates, so in-flight requests count against the same unchanged budgets.
An interrupted launch keeps completed reviews and stored answers for recovery, without resending them.
For each
generated law in the stage's scope, the spec reviewer makes two calls of a second vendor's model
(`prompts/review_spec.md`, the model, effort, bounds and samples fixed in `review_spec.py`): the first is shown the law,
its definitions, the conventions, the atom table and the law's rules as Lean evaluates them, with
their disclosed contracts and statuses and the operator's readings entries on the laws shown (see
the readings record below), but no planner or coder rationale, label or other ruling; it
decomposes the law into obligations and conditions, rates the rules against each condition and each
obligation's combination, and lists what the rules add. The second is shown, on the same rules, the
first answer's obligations, conditions and added conditions by id (never its ratings: the prompt's
anchored re-review section) and assesses each again. Each answer must validate against
`harness/phases/review_schemas/review_spec.schema.json` (the schema the prompt shows, checked by the
doctor's `spec reviewer schema`), and its quotes, sources and rule locations are checked; the harness
turns each answer's ratings into findings and holes by fixed rules (`spec_checks.py`). The review's
findings are the first answer's that the second flags at the same item and dimension (or the same
added-condition id), its holes those both answers hold at the same place (`spec_checks.combine_samples`);
every other finding or hole of either answer is a `single_sample` note. A second answer that fails
validation, or a second call not sent, leaves the review incomplete: no row, the first answer kept and
adopted on the next attempt, the failure counted in the law's infrastructure retries. The harness
records one row of `review_evidence.jsonl` with both calls (`samples`) and its disposition:
- `spec_clear`: no finding and no hole;
- `spec_conditional`: under the coverage policy `bounded`: no finding, at least one assessment rated
  other than `cannot_rate`, and only holes the review may leave open (`spec_checks.bounded_hole`): a
  `cannot_rate` or `ungrounded` hole located and explained, or a `conditional_difference` hole
  explained and bound to the law's words or to an obligation; it is counted apart from `spec_clear`
  and carried, as a condition, to every law that reaches it. A gap hole, an
  `open_premise_inconsistent` hole, any other hole, or a failed or empty answer never gives it;
- `spec_finding`: a finding; it waits for its repair in the local stage;
- `spec_incomplete`: a hole that is not bounded, or a
  request not sent (a render defect, a request over the input bound); it waits for the operator;
- `spec_failed`: an answer invalid as a whole; the law is reviewed again while its attempts last
  (`REVIEW_PROPERTY_ATTEMPTS`), then waits for the operator.
The coverage policy is fixed in the run's first stage and copied by every transition. `bounded` is
the only policy: `review_coverage` defaults to it, and options or a stage naming any other policy are
refused.
A law whose every node is a permission is not reviewed: it gets the exemption
`not_applicable_permission`, never counted as reviewed. `spec_clear`, `spec_conditional` and
`not_applicable_permission` are credentials. Unknown or ungrounded meaning never counts as a match.
This review is a model assessment, not an execution certificate.

A finding is a behaviour difference the spec reviewer describes: an unapproved difference (a `major_deviation`
rating, a condition the rules add with no shown approval, or a minor rating whose approval does not
hold) for which the answer gives a situation that the
words and the rules decide differently, its quotes, rule locations, parameters and approved readings
valid against what the spec reviewer was shown. It is never reported as a confirmed counterexample. The row keeps
beside the findings and holes what changes neither the disposition, a credential, acceptance nor a
repair:
- `approved_minor`: differences a shown approved entry permits, with the entry and its quote;
- `notes`: differences the spec reviewer assessed without establishing a behaviour difference, each with why;
- `parameter_disputes`: behaviour differences only a parameter's value decides; each is a line of
  `TO_USER.md` for the operator's parameter review, beside the parameter proposals;
- `corpus_questions`: behaviour differences that lie in a posted definition or the atom table;
  `summary.json` lists each once for the run (`review.corpus_questions`: its `corpus_source`, its
  question and the laws it touches), with the current parameter disputes
  (`review.parameter_disputes`);
- `warnings`: parts of the answer dropped or not credited;
- `clusters`: lists of finding keys; the findings are kept in cluster order, every one present, and
  a cluster counts nothing;
- `candidate_findings`: the findings of an answer that failed validation (`spec_failed`): the review is
  incomplete, and they are never findings, never repaired and never read by the correspondence of
  old findings;
- `reading_dependent`: behaviour differences that hold only on a reading the shown material leaves
  open. Its open premise quotes the words whose meaning is open, from the law or a shown definition,
  with their occurrence where they recur (a quote not found makes the difference a note,
  `premise_quote`, as for an explicit premise); it states the question, the meaning the spec reviewer's verdict
  assumes, another meaning and the words' verdict under it, and, when the operator registered it,
  its pending entry of the readings record. Such a difference is not a finding: `summary.json` lists
  them (`review.reading_dependent`, grouped by pending entry id, or by the question's text when no
  entry is named), and `TO_USER.md` has one line per group. That the two verdicts differ is a
  necessary check only: it does not show that the other meaning is one the words reasonably bear.
  Each also adds a hole of kind `conditional_difference`, which keeps the review from `spec_clear`:
  `spec_conditional` when the difference is bound to the law's words or to an obligation,
  `spec_incomplete` otherwise.
An open premise whose other meaning gives the words' own verdict contradicts the difference it is
stated for: that difference is a note (`open_premise_inconsistent`), whatever it concerns, and adds a
hole of kind `open_premise_inconsistent`, listed with the other holes. That hole is never bounded,
so the review is `spec_incomplete` while it stands; a finding elsewhere in the same
answer is kept and makes it `spec_finding`.
A repair is shown the findings and holes only, never a conditional difference nor either of these
two holes: a repair is neither asked to remove such a hole nor charged for one, and a repair that
leaves only such holes meets its goal while the law waits for the operator.

A credential is the pointer the run's state holds to one row whose key equals the key computed now:
any change to the law's rules, the concepts they call, a rule-set's members, the reading values or
parameters they read, the operator's readings entries on the laws its plan closure states, or the
reviewer's implementation makes it stale, and an accepted law that
loses it loses its acceptance. A stale law is rendered again; when its request, model, bounds,
implementation, Core and ontology are unchanged, the new row carries the last judgment (`carried`)
and no call is made. Every call is an operation of the run's operations log, bound to its request
before anything is sent: a call with a stored answer is adopted, never sent again; a call whose
outcome is unknown is never sent again until the operator reconciles it, and a call with a stored
answer or other evidence of execution is never reconciled as not executed. An answer that reports
a model other than the approved ones stops every paid call of the run until the operator
acknowledges that stop (so does an answer that reports no model); reconciling one call clears no
other stop. A request the API confirmed it rejected (400, 404 or 422) writes one run-level stop,
`api_rejected`, which pauses every send of the run; it is cleared by `review_decide acknowledge`,
after which the next review sends from a new slot, and the law is never changed for it. The review's
attempts and the retries of calls not executed are counted in the run's state; a failure of the
export program or the renderer, and a candidate's re-check answer that fails validation, are counted in
the run's append-only `review_infra.jsonl`, never as a repair attempt; both counts survive restarts and stage switches. The operator's `review_decide
rereview` makes a law's next review a fresh call instead of a carried judgment. Every
repair candidate of the local stage re-checks, on the candidate, every law it reaches that holds a
credential, an exemption or a finding: one call anchored on the decomposition of the law's review, and,
when that call reports a regression, a second call of the same request under its own operation, budget
reservation and stored answer (none when the first reports no regression). The re-check judges
only the law's listed findings (resolved when its first call no longer flags their item; kept on the
list otherwise; once resolved, kept in the row as `resolved_findings`) and the rule parts the candidate
changed (`behaviour_review.changed_parts`: the indexed paths whose rendered subtree differs from the law's
committed rendering or that are new, every path of a new rule or of a rule that reads a concept whose
body changed, and the paths that name a parameter or declaration whose shown value changed or refer to
a changed rule; a change of a rule's head alone, such as a standard's list of parameters, changes no
path): a finding or hole there that the law did not hold and that the review did not already rate a
deviation or a hole, and that the second call also holds at the same place (the agreement rule of a
review's two samples; a new added condition only at the same path), is a regression and rolls the
candidate back. A finding or hole the review already rated is pre-existing, a note wherever it lies
(`behaviour_review.pre_existing`): one on an item the review rated a deviation or a hole, whether as a
finding, a hole or a note (one sample's only and a re-check's included), read by the ids the anchored
re-check keeps (an obligation's or condition's id, an added condition's id: `spec_checks.rated_items`);
one on the same words of the law (span) with the same distinction as such an entry or a listed finding
the re-check resolves, whatever id it carries (`spec_checks.rated_places`); and one on a condition that an
added condition the re-check still lists is rated as (`spec_checks.rated_as_items`). A finding flagged
again on the item of a finding an earlier re-check resolved is never pre-existing: what a repair
removed has come back. One only the
first call holds, a hole there that the run's coverage policy lets an `spec_conditional` credential carry (under
`bounded`, a located and explained cannot_rate or ungrounded hole: `spec_checks.bounded_hole`), and
anything else it reports, is a note, and the repair list never grows from a re-check. A listed finding
that the re-check of a kept candidate still found is shown to the law's next repair as that re-check
describes it (its reason, behaviour difference and rule locations, on the rules that re-check was
shown), under the listed finding's key (`review_repair.findings_as_rechecked`). An
exemption must stay, and a failed, unknown or unsent review, the second call's included, rolls the
candidate back. An answer of either call that fails validation is no re-check and judges nothing of
the candidate: the same request is asked again from a new slot, within the law's infrastructure
retries; once they are spent the repair ends as one that did not run (nothing charged) and the law is
held for the operator. A
review launch needs `REVIEW_BUDGET` and `TOTAL_BUDGET`, and so does a repairing labels launch of a
run under `review: required`, whose candidates review again.

**The local stage's two repair lines.** Whether a law has training data is decided once, when the
labels stage first fixes its comparison set: `harness/phases/training_data.py` writes
`results/<run>/training_data.json` (`definition`, `fixed_set`, `digest`, `laws`: each law's answer
and basis) from that fixed recording and label set by the definition in force (a law has training
data when at least one recording of its fixed set has a plain label, a label that names a verdict;
a recording whose label names none counts as unlabelled), and the run reads that table for its life,
verifying it on every read. The
label check, a repair and an acceptance are refused while the table is missing or does not verify;
only the estimate of the work left falls back without it. `summary.json` names the table in force
(`training_data`: its `definition`, `digest` and `fixed_set`). Under `review: required`:
- a law with training data is label-checked once its review allows it or stands on findings; its
  review findings and label mismatches are repaired in one session (the `review_findings` and
  `joint_repair` sections of `prompts/node_repair.md`) with one attempt counter
  (`LABEL_REPAIR_ATTEMPTS`); a candidate is kept only when neither the law's re-check nor its
  label check regresses and at least one improves (a listed finding resolved, or the labels' goal
  met), and the law is accepted only when both are clean (every listed finding resolved);
- a law without training data is never label-checked: its findings go to the repair alone (the
  `review_findings` and `review_repair_goal` sections), counted against `REVIEW_REPAIR_ATTEMPTS`; a
  candidate whose checks all pass is kept when its re-check resolves at least one listed finding,
  every remaining listed finding is still assessed (neither pending nor uncovered), it finds no
  regression (a new finding or hole on a rule part the candidate changed that the review did not
  already rate a deviation or a hole, held by both re-check calls, a hole the conditional credential
  may carry excepted), and no law it reaches loses an established review or label result. Keeping such partial progress does not accept the law: the kept review still stands
  on its remaining findings and is the one the next attempt is measured against. Only once its
  review allows it (the complete review goal met) is the law accepted as
  `accepted_without_training_data`, counted apart from `unverified` and never as aligned. A law with
  training data whose label check left nothing to repair (aligned or unverified) and whose review
  stands on findings is repaired on the same review-only line, its label results kept.
A law whose attempts are spent is held for the operator.
Both lines count against `LABEL_REPAIR_BUDGET`. On either line every old finding must be read again
through one correspondence with the fresh review: an old finding whose target is ambiguous or no
longer confirmed as assessed fails the candidate, which is rolled back and counted as an attempt,
and the next session is shown why. A repair session that disputes a finding writes
`review_dispute.json` (of kind words, reading or parameter), which ends the repair and holds the law
for the operator.

**What the launcher does.** The launcher enters the next stage itself only when that stage has work
and this machine holds its data and dependencies, the last iteration is committed and exported, no
session is active, no paid call is pending, unreconciled or stopped, the scope is fixed, the code is
unchanged, and the switch is not a round trip without progress; it never chooses a partial scope.
While any stop of the run is active (any kind `stops` in `summary.json` lists: a defect pause, a spent
limit, an unacknowledged stop of the sends, a call of unknown outcome, an integrity stop), or the
switch would be a round trip without progress, the run is the operator's (the launcher exits 4) and
no stage is entered.

**A run never changes under later development.** A split run is pinned to the code it started on:
the harness, `recorded/`, the monitor and Explain sources, the prompts, Core with its root module,
the ontology, the configuration, the Lean build files, the region-kind exporter
(`scripts/RegionKinds.lean`), the mask exporter (`scripts/MaskDependencies.lean`), the doctor and the modules it runs, the launcher, and `pyproject.toml`.
The first checkpoint records their digest and the commit the
branch started from, and every handoff and every resume refuses to continue on other code or other
semantic inputs, naming the files that differ. Run both stages from a checkout of the run branch,
never from a production tree that has moved on; to use newer code, start a new run. A checkpoint that
only adds run files is no code change. No Python dependency is locked: `pyproject.toml` states lower
bounds, and the checkpoint records a digest of the installed distributions, which a later stage
compares with its own and reports when it differs.

**The checkout is the whole WorldModelSpec repository.** The doctor, which runs at every loop
start and refuses a run on a failure, checks the training split with the corpus tools
`nrs_tools` (`atoms_train`), which live in `pipeline/ontology_provenance/`, beside this directory,
not in it. A run's checkout is therefore a clone of the whole repository, never this directory
alone: the run branch carries both. `setup.sh` checks that the tools are there, and the launcher
puts `pipeline/ontology_provenance` on `PYTHONPATH` itself and refuses to start without them.
Without them the doctor's training-split check fails, naming where they belong; outside that
layout (a development checkout of this directory alone) put the directory that holds `nrs_tools/`
on `PYTHONPATH`. The tool's file is part of the code a run is pinned to, as are the doctor, the
launcher and `pyproject.toml`; the operator's `USER_HINTS.md` is recorded once at the run's
start (`results/<run>/user_hints.json`, with its digest; a missing file recorded as absent) and every
session of the run, on either machine, reads that record.

**The two accounts.** Each machine uses its own credentials: the remote machine's Claude account
and OpenAI key pay for generation, the local machine's for the label repairs (which also run
planning and coding sessions). The run's spend is one record (`results/<run>/usage.jsonl`) that
travels with the branch, so the run's limits (`CLAUDE_BUDGET`, `OPENAI_BUDGET`, `TOTAL_BUDGET`) count
both machines' sessions together, whatever account paid.

### Connecting Claude

Every planning, coding and repair session is a `claude` CLI process (`harness/agents/runner.py`),
launched with the environment of the shell that runs the loop. Choose one of:
- **An account login.** Run `claude auth login` once and sign in. The login is stored in the
  configuration directory, `~/.claude` unless `CLAUDE_CONFIG_DIR` names another; to use a second
  account on the same machine, `export CLAUDE_CONFIG_DIR=~/.claude-<name>` before logging in and in
  every shell that launches the run.
- **API billing.** `export ANTHROPIC_API_KEY=...` in the shell that launches the run; the CLI then
  uses the key instead of a login.

Check which is active with `claude auth status` (and `echo ${CLAUDE_CONFIG_DIR:-~/.claude}`); the
launcher logs which of the two it found, never the key. Pin the model with `MODEL` (default
`claude-opus-5-5[1m]`): an unpinned CLI default may change between launches.

### Connecting GPT

The concept review and the aggregate verifier are a second vendor's model, called through the
OpenAI Responses API with `OPENAI_API_KEY` (`harness/agents/openai_runner.py`); the Codex CLI is not
used. A ChatGPT or Codex subscription login does not give the harness access: an OpenAI **API key**
from the OpenAI platform is needed. Store it once with `bash scripts/setup_reviewer.sh` (it writes
`~/.config/traffic-spec/openai.env`, mode 600, and makes one test call); the launcher sources that
file (or `OPENAI_KEY_FILE`). The model is a name the API accepts, chosen with `REVIEWER_MODEL` (and
`VERIFIER_MODEL` for the aggregate verifier, by default the same); it must have a row in
`config/model_prices.json`, keyed by exactly that name, or no call is made. A name that does not
begin `gpt-` or an o-series prefix (a routed name such as `openai/openai/gpt-6.1-sol`) is given with
the `openai:` prefix (`openai:openai/openai/gpt-6.1-sol`), which its price key omits. The key is removed from
every Claude session's environment.

### Start the remote generation

```bash
git clone --branch remote/full-train-generation <repository url> wms-run && cd wms-run/pipeline/traffic-spec-agent
bash setup.sh && source .venv/bin/activate
python -m harness split --use train            # if `python -m harness split` does not print train
RUN_ID=<run id> MODEL=<claude model> REVIEWER_MODEL=<openai model> WORKERS=4 \
  CLAUDE_BUDGET=<usd> OPENAI_BUDGET=<usd> scripts/run-generation.sh new
```

`scripts/run-generation.sh` checks, before any model time is spent: git `user.name` and
`user.email`, a clean checkout (no staged change, no change to a tracked file; on `resume`, none outside the
files a checkpoint of the run commits), that the run branch
is new (no `results/<run id>`, or only the law subset `scripts.subset_laws` wrote there) and this
checkout is at the tip of `remote/full-train-generation` (`new`), or that the run
branch is checked out, not behind the remote and free of merges since its baseline (`resume`), a dry-run push, the
Python environment (Python 3.11 or newer; the harness, fire and the OpenAI SDK import), the doctor's split tools (`nrs_tools`), the `claude` and `lake` commands, `OPENAI_API_KEY`,
the training split, the library build (`SKIP_BUILD=1` skips it) and the doctor. It then launches the
loop one iteration at a time (`LAUNCHES`, 20 by default), each iteration's bound taken from the run's
persisted progress, so a restart resumes where the run stopped. A `new` run passes every option the
launcher knows, set or defaulted: every role's effort (`PLAN_EFFORT`, `CODE_EFFORT`, `REVIEW_EFFORT`,
`JUDGE_EFFORT`, `VERIFIER_EFFORT`) and cap (`SESSION_CAP`, `REPAIR_CAP`, `JUDGE_CAP`, `VERIFIER_CAP`),
the models, the budgets and `WORKERS` (4 by default; match the machine's processors and memory),
and the review configuration the run fixes in its first stage: the
per-law review limits `REVIEW_REPAIR_ATTEMPTS`, `REVIEW_PROPERTY_ATTEMPTS` and
`REVIEW_INFRA_ATTEMPTS` (2, 2, 3). `BEHAVIOUR_REVIEWER` (a registered reviewer) is passed to no loop
launch: only to `stage handover --to review` and `stage enter --kind review`, whose first entry fixes
it for the run's life; a launch that generates and names `--behaviour_reviewer` is refused.
`REVIEW_BUDGET` (`--behaviour_review_budget_usd`, the reviewer's calls over the run) has no default:
a review launch needs it. An option whose value is empty is not passed.
`ACQUISITION_PROFILE` (a profile of `config/acquisition_profiles.json`) is passed by `new` only, and only when
set: a run keeps the profile it started with, and a `resume` that sets it is refused. A run without one may
read no `heading_since`.
**A `resume` keeps the run's saved options**: it passes only the variables set in that invocation,
plus the stage, the dataset folder and the iteration bound, so a resume never resets a budget, a model
or an effort to a default. The run's acceptance policy (`--label_repair`) is fixed
for its life: a launch that gives another one, by the launcher, the CLI or `run_loop`, is refused
before anything of the run is touched (a new policy is a new run). A run id is new only while
`results/<run id>` is absent, empty, or holds nothing but the law subset `scripts.subset_laws` wrote
(`laws/` with `laws.jsonl`, `definitions.jsonl` and `replan.json` only); any other run resumes only on its own readable `options.json`
and `state.json` (the snapshot may be missing only if the run never got past its first launch), and is
never initialised again over what it left. To raise a budget or a repair count on resume, set it explicitly; `CLAUDE_BUDGET` or
`OPENAI_BUDGET` on resume needs `TOTAL_BUDGET` set with it. Each change of a run limit (the role,
vendor and total budgets, the label and review repair counts) is recorded with its old and new value
in `results/<run>/limit_changes.jsonl`, and the raised review limits take effect from that record; a
review limit is never set below the value the run's first stage fixed, the coverage policy is fixed
for the run's life, and the reviewer from the run's first review entry on. No limit changes what a reviewer is asked or how its
answer is judged. After each finished iteration it runs `python -m harness
handoff export <run>`, commits exactly the files that export lists (the run's directory, its rules,
concepts and witnesses, the registries, the base reading and the gap ledger; no lock, owner record,
build cache or dataset) and pushes that commit. It goes on only after an iteration that stopped at its
iteration bound with work left; on `awaiting_review` or `awaiting_labels` it enters the next stage
itself when the conditions of *The review stage* hold and this machine can run it (`python -m harness
stage handover` decides; the launcher then runs `stage-enter` on the same code with the transition
`auto-<stage left>-<kind>`, logging that command so that a stop midway is finished by running it
again, and goes on launching in the new stage); otherwise it stops
with status 0 on `awaiting_review`, `awaiting_labels`, `awaiting_generation` or
`complete`; with 4 on a handover that finds a
stop of the run active or would be a round trip without progress, on `paused_budget` ("raise the named limit explicitly and resume": the stop reason
names the option, its used count, its limit and the laws affected), `paused_defect` (find the cause of the
repeated gate failure before resuming) or `awaiting_operator` ("operator
decision needed; see stop_reason and TO_USER.md"), after pushing the checkpoint and handing the run to
neither stage, never continued as an iteration limit; with 5 on `infrastructure_failure` (uncharged:
something the iteration needs did not run, and the stop reason says what: a session the account or the API
refused, the toolchain, the check of accepted records before integration, the integration, or the validator
itself; whether a resume is due depends on that reason); with 1 on any other status
(diagnostics in `.runtime/<run id>/`); and with 3 when a push still fails after its retries: no further
model call is made, and the next `resume` pushes the same commit first. A stop inside an iteration (any of
these statuses, a crash, a killed launcher or a restarted machine) leaves no checkpoint: the iteration's
work stays in the files a checkpoint commits (those `handoff export` lists: the run's directory, every
file under the library's record directories, the registries and the reading; and deletions under those
directories), and `resume` accepts a checkout whose only tracked changes are there, the loop taking the
iteration up. That is no proof that each such file was written by this run: it holds because the checkout
serves one run only. A change to any other tracked file is refused, and `new` needs a clean checkout. Continue an interrupted remote stage with `RUN_ID=<run id> scripts/run-generation.sh resume`
in the same checkout.

**Continuing a run on code that does not change its specs.** A run is held to its active stage's code
baseline; a new stage (`stage-enter`) needs a pushed checkpoint at an iteration's end. To continue a
run on fixed code at any other point, a stop inside an iteration included, the operator amends the
active stage in place, with no process of the run alive:

```bash
RUN_ID=<run id> NEW_BASE=<commit> AMENDMENT=<id> scripts/run-generation.sh amend
RUN_ID=<run id> NEW_BASE=<commit> AMENDMENT=<id> CODE_CHANGE_APPROVED=<digest> scripts/run-generation.sh amend
RUN_ID=<run id> scripts/run-generation.sh resume
```

`amend` replaces the code files by NEW_BASE's and runs `python -m harness stage amend <run>
--amendment <id> --source_commit <NEW_BASE> [--approved <digest>]`. It refuses any change of the run's
semantic inputs (Core, the ontology, the corpus, the definition precedence and its resolver, the
prompts and their generated text, the reading, the acquisition profile, the deferred gaps, the run
version) and any forbidden or scoring file: those need a new run id, or for the prompts a
`stage-enter` at a checkpoint. Any other change (a launcher, stage command, handoff or doctor file, a
gate module, or another harness module: loop routing, evidence rendering, integration) is taken only
with `CODE_CHANGE_APPROVED` equal to the amendment digest, the sha256 over every changed code file's
path, old and new sha256, which the first, refused run prints with each file and its class for the
operator to review (`git diff`). The stage commands and the handoff are approved like the rest: the
amendment's own check runs on the code it takes. Accepted, it adds
an `amend` row to `results/<run>/stages.jsonl` (`python -m harness stage show <run>` lists it),
commits only the code paths and that record as `stage <id> amended: baseline <NEW_BASE>` with a
`Code-Amendment: <id>` line, and pushes it, creating the run branch on the remote when it is not
there; the iteration's other uncommitted files stay for the resume. A refusal puts back the code the
checkout held before; a rerun after a stop takes code files that already are NEW_BASE's as they are.

### The local label check

On the machine with the training recordings, in a checkout of its own (never the production tree):

```bash
git clone --branch runs/<run id> <repository url> wms-<run id> && cd wms-<run id>/pipeline/traffic-spec-agent
bash setup.sh && source .venv/bin/activate
python -m harness handoff verify <run id>      # the code, the semantic inputs and every handed file
RUN_ID=<run id> NEW_BASE=$(git rev-parse HEAD) KIND=labels FROM=<the review stage id> TRANSITION=<id> \
  scripts/run-generation.sh stage-enter        # `python -m harness stage show <run id>` names the active stage
RUN_ID=<run id> STAGE=labels LABEL_DATASET=<dataset folder> scripts/run-generation.sh resume
```

A run handed over from the remote machine is still in its review stage, which allows review launches
only: `STAGE=labels … resume` is refused until a labels stage is entered, either by `stage-enter` as
above, on the checkpoint's own code, or by the launcher itself when a launch of the review stage ends
`awaiting_labels` and `python -m harness stage handover --to labels --dataset <dataset folder>` finds
every condition holds.

The first local launch binds the run to the dataset (its data version, labels and digests, in
`results/<run>/comparison_set.json`); every later launch checks the same data again, and a different
dataset is refused. The local stage plans and codes nothing new: it checks each law with training
data whose review allows it, accepts the aligned ones that hold a valid review credential, accepts a
law without training data on its review alone, and repairs review findings and label mismatches on
the two lines of *Remote generation, review and local label check* through the candidate transaction
(the label repair budget, `LABEL_REPAIR_ATTEMPTS` and `LABEL_REPAIR_BUDGET`, the review repair
attempts, and the spend continue from the run). It ends with `awaiting_generation` (status 0) once no
label or review repair work is left, or `awaiting_review` when a law needs its review, after pushing
its checkpoint.

**Handing back.** The launcher never enters a generation stage itself. On the remote machine, `git pull`
in the run's checkout, enter a generation stage on the checkpoint's code, then resume it:

```bash
RUN_ID=<run id> NEW_BASE=$(git rev-parse HEAD) KIND=generation FROM=<the labels stage id> TRANSITION=<id> \
  scripts/run-generation.sh stage-enter        # `python -m harness stage show <run id>` names the active stage
RUN_ID=<run id> scripts/run-generation.sh resume
```

The laws the label check accepted are now usable, and the laws that waited on them are generated. Repeat the two stages until the remote stage ends
`complete` or the local stage leaves nothing waiting. Before each switch the other machine's launcher
must have exited: only one machine writes the run, and `--force_takeover` never stops a process on
another machine. A machine that pulls a newer checkpoint than the one it last wrote verifies it at its
first launch (`results/<run>/handoff/imported.json` records that, locally).

## The loop, briefly

0. **Repair** (one session per concept, and one per node, the gate or a review returned last
   iteration while it has budget): a concept repair sees the record, the verdict, the coder's result
   note and files, the ontology and the catalogue, no law; a node repair also sees its law and
   segmentation and, read-only, the law's other nodes in the records it is validated with, their
   states, and the nodes the records compose. Each writes a revised record or a withdrawal naming the missing atom or operator;
   a concept repair may also split the concept into new records under new ids. A concept is
   repaired only while a held node claims it, or a returned concept repaired for its own users calls
   it, directly or through others; one nothing uses
   waits, returned, until a plan claims it again. A withdrawn or split concept returns every law
   whose held nodes claim it now to the planner (a withdrawal files a gap for the operator to see,
   which blocks nothing); a concept repair that keeps a defect or withdraws keeps the reasons that
   sent the concept to repair ahead of its own, for the next repair and plan. A concept the gate or
   the commit finds alpha-equivalent to an accepted one (`DUPLICATE_CONCEPT`) is closed with no
   repair session and no gap, and every law reaching it goes back to the planner, no attempt and no
   dependency return counted, told to call the accepted concept instead. A node repair's withdrawn span files a gap, once the withdrawal's reasons
   pass the gap's own check (asked once more with the defects; one that keeps a defect returns the
   law; a label repair's withdrawal is held to the same check). Laws whose
   nodes wait on a repair stay `planned` on hold, uncharged. A repair that keeps a defect returns the
   law with the reasons that sent the node to repair ahead of the repair's own, and the law's held
   nodes go back with it. A revised record the validator returns is asked for once more, with the
   defects; the first attempt's record and verdict (`record_first.jsonl`, `validation_first.txt`)
   and the re-ask's prompt (`prompt_again.md`) stay beside the final `validation.txt`, and a resume
   continues from the re-ask, never launching a repair session that already ran to its end. The
   sessions run in parallel (`--workers`); a law's own node repairs run in its plan's order, each seeing its
   siblings' revised records.
1. **Plan** (one session per batch of at most `--plan_batch` laws, root laws before the laws whose
   text names them; a law naming a planned law waits, and so does one naming a law that waits for the
   operator unless it has no record yet; one naming a failed law is planned (see Composition order); the
   prompt carries the definitions the batch's laws cite or whose defined term they use, not the
   folder's): segments each plannable law's verbatim text into spans with roles,
   maps every substantive span to atoms or derived concepts by quoting their contracts,
   operationalizes standards with named reading parameters (proposing those the reading lacks) and
   reads each factor a standard names by its degree, declares when each trigger, condition and
   exception span is read where the obligation is an act observed over time (`occasion`: where the
   act is recognized, at some moment while it is under way, or throughout it; what marks the act
   under way is an element that reads the road user's motion), plans four witnesses (and, for each
   span read while the act is under way, an `occasion_<span>` witness where it holds for part of the
   act and an `occasion_<span>_outside` witness where it holds only outside it, with different
   verdicts), and proposes a gap where no contract carries a span, still mapping the span to its
   nearest atoms; the gap states the distinction of the driving task it would change, how the
   verdict changes with it, and why each nearest id cannot carry the span, each reason in at least
   five words of its own (no placeholder, no `changes` that only repeats the proposal or the
   distinction, no `why` that only names its id or repeats another's), or the validator returns
   it. An exception, condition or unless composing a rule that declares cases states whether it
   reads one of them or the rule as a whole (`reads`). It is shown the ontology, the catalogue and the formula language: an atom gap may
   not propose an atom the ontology has, nor an operator gap an operator the language has. A law
   planned again is shown every node of its latest plan, those never coded included, with each later
   repaired or coded version, its state (the validator's, the gate's and the review's verdicts,
   accepted or not) and the nodes it composes, each matched by the occurrence of its duty in the
   law, never by its id's ordinal; these records are context, not authority. A condition that refers
   to words stated elsewhere may change its representation (a composition, a concept, the fact in
   full), never its referent or the qualifications its words retain. Writes
   `blueprint.jsonl`, `PLAN.md`, `aggregates.jsonl`.
2. **Validate**: A, deterministic (segmentation is a partition; total accounting; closed set;
   standards have parameters in the reading or proposed; no zero literal declared; plan narrowings
   only on carried obligation or standard spans, except an `observable_reading` — a word with no
   observable counterpart (an intention, a perception or a knowledge, a purpose, the legal status of
   a feature on the road, who or what controls a vehicle) read through the conduct or feature it refers to, of one of those five
   categories, on any carried span, which `TO_USER.md` lists for review; node id derived from the law id; one node per
   obligation span, an accepted node never re-planned; each node of a law segments the law's words
   under roles of its own, so the same words may carry another role in another node of the same law
   (an exception of one duty and a condition of a second), and `sibling` where only the other node
   carries them;
   compositions resolve, no cycles; no residue on a trigger, subject, condition or exception span
   unless it declares `scope: none`; the four witnesses; the occasion of an act observed over time,
   with its witnesses). An obligation carried only by a residue
   fails the law; errors return it; a proposed gap does not block: the node is coded, and the gap is
   filed only when the coder declares the span unexpressible (`UNEXPRESSED`). The same check,
   in the run's context, is the draft validator the planner runs (`python -m harness validate
   --run_id <run>`).
3. **Code** (one session per concept, then per node, up to `--workers` at once, each once what it calls and composes is accepted): a node's
   session starts from the two files the harness wrote from the
   node (`harness/lean/skeleton.py`: every declaration the gate compares, the parameters as terms,
   every planned scenario with its verdict and masked atoms — they build as written), with the generated
   Core surface (`harness/lean/surface.py`: accessors with the field each reads, derived contracts,
   builders, world records, units), the ontology contracts of what the record claims and of the
   atoms its claimed primitives and concepts read (the contracts its reviewer judges by), the
   reading's values for the node's parameters and the most recently accepted node as the worked
   example. A concept's session gets the same contracts for what its elements map to. Writes the formulas and the scenes, runs the gate,
   stops on `OK` or when the budget is spent. The harness re-runs the gate itself. A repair's
   candidate that codes again a node or a concept the run accepted Lean for (one the candidate did
   not plan again) starts its session from that Lean instead of the skeletons: the session is shown
   the change from the accepted record (and the repair's own Lean change the gate refused, where
   there is one), the skeletons only as the declarations the gate compares, and changes only what
   the record's change requires (`code.prior_block`). Core is readable
   in a session and never writable; the harness is neither. **Review**: a concept's review and its
   adjudicator (see above); a node is decided by its gate.
4. **Integrate**: registries, whole-library build, every witness, composition DAG; reverts this
   iteration's nodes newest first, then its concepts, until the library verifies.
5. **Feedback**: `AUTO_NOTES.md` for the next plan (the iteration's notes, returned laws and
   concepts with their reasons, coder narrowings, gaps filed); `results/<run>/TO_USER.md` for the
   operator, one section per iteration, kept across iterations (gaps awaiting a decision, gap
   candidates, compositions, parameter proposals and derived aggregates to review, laws blocked
   for a decision with the `reopen` command, every law that failed in the iteration with its
   reason, scope violations, sessions that did not run); each decision is listed once however often
   it was raised. `summary.json` counts the gaps this run filed and the ledger's total; a gap is one
   occurrence of words in a law, so the same words filed again are the same gap.

**The gate** (`harness/checks/gate.py`) returns one verdict on the coder's files: `SCOPE_VIOLATION`,
`BUILD_FAIL`, `UNSOUND` (sorry, axioms, unsafe constructs, and the commands that run code while the
file is elaborated: `#eval`, `run_cmd`, `initialize`, `elab` — scanned in code only, never in the header comment or the
operationalization strings that carry the law's words), `CHECK_FAIL` (`Rule.check`, which also
rejects a number in an entity position, `Rule.checkReading`, which holds every aggregate id
a rule names to the run's admitted aggregates, the refusal of a definition-scoped aggregate id a concept's body
names itself or gives a callee (membership depends on the definition that governs each calling law, so where a
contract leaves a member's class to the calling law the concept exposes that road user as a track formal and the
calling law states its class with its own admitted aggregate), Core's dimension check of every comparison and call,
no cosine tolerance outside [-1, 1], and no division by a term that reads a measurement, which can be
zero — a comparison is written with products), the claim checks (a formula's atoms are what the evaluator reads: its
leaves, the clock or path length of every window, and the kind of every quantifier with a literal
kind, so a claimed `kin.time` is used by a time window and a claimed `st.lane` by
`existsRegion (.lit "lane")`; the clock needs no claim; a concept's atoms are taken over every
admissible value of its literal formals), `UNANCHORED_VARIABLE` (a quantified region, device or user related to
no binder through an atom, a derived concept or a composition — a feature the rule reads must be
the subject's, not any in the scene), `DECLARATION_MISMATCH` (the node's residues must all be in
the rule and none added; a reading the coder chose on a carried span is a narrowing `{span, why, kind}`,
carried to the review, the feedback and the accepted record under its own key),
`SCOPE_NARROWED` (a narrowing on a trigger, subject, condition or exception span: the rule would
apply where the law does not; an `observable_reading` the plan declared on that span is the plan's
own reading and is not one), `UNEXPRESSED` (a narrowing of kind `no_atom` or `no_operator`: the
coder says the words cannot be stated; the repair withdraws the span as a gap or re-maps it, and a
second such declaration files the gap; a concept with such a narrowing gets the same verdict, and its
repair retypes the formal the body cannot honour or withdraws the concept, which files a gap), `UNCLAIMED_ATOM` / `UNUSED_CLAIM` / `BARE_LITERAL` (the set of literals a formula writes must equal the declared set; a figure counts once however often it is written), `PARAM_MISMATCH` (a concept call passes a
literal for a parameter that is no figure the record declares in the unit the concept declares — a
literal zero included; the units of what a call passes are the dimension check's), `WITNESS_FAIL` (a planned scenario
has no witness, a verdict differs from the planned one, `idle` grounds a binder to a track that never appears, `blind` is unknown for
anything but its masked atoms, or its manifest masks something other than the node's `masked`; a measured relation a witness
supplies that Core, computing it from the same scene, contradicts; a window holding no observation; a witness
`Scenario.run` rejects is reported once by name, with the verdict the rule reached and its unknown reasons, and for a
witness expecting unknown what its manifest masks),
`VACUOUS` (a leaf no decided witness exercises; `blind` does not count), `GATE_TIMEOUT` (the harness
ran out of time evaluating the formulas, the details giving the part it was stopped in, the witnesses
that passed, did not pass or never ran with their times, and for the adequacy check its size, or a
resource failure or a panic recurred in isolation), `OK` (for a node reading a rule-set operator,
each witness that is not decided once the operators range over the run's library instead of the
witness's own members is reported to the operator, with Core's unknown reasons and whether they show a
missing observation in the witness or a member's verdict; the report changes no verdict, runs last within
its own deadline of 300 s (`REAL_SET_DEADLINE`, provisional), apart from the 1800 s of the judged phases,
and reports a witness it did not finish as `real-library check not finished`, never as passed);
a session that spends its gate runs ends `BUDGET_EXHAUSTED`. A `GATE_TIMEOUT` judges the evaluation,
not the mapping: it never accepts and never counts a plan, node or concept attempt. The record is held,
and the next iteration gates its saved candidate again, without a session, at the same deadline (the
gate harness's 1800 s) when the candidate's context (the record, what it calls and composes, the
reading values it reads, Core, the ontology, the gate's implementation) is unchanged, or codes it again
when that changed. A second one holds it for the operator; a panic holds it at once as a Core defect.
A held node blocks its law on `decision:<law>`; a held concept blocks every law whose nodes reach it,
directly or through other concepts, and is not coded again, nor are the concepts that call it, while
it is held. The candidate (`final/`), the gate harness, the reading and the harness's output stay in
the task directory as the evidence, and `summary.json` (`gate_costs`) and `TO_USER.md` count them
apart. `TO_USER.md` names the one `reopen` command for every law a hold paused (a law already blocked
or failed for another reason is not paused, and never keeps the hold); a held concept's counts are
released once none of the laws it paused is still paused, whether they are reopened together or one at
a time, and a `reopen` that leaves it held names the laws it still waits on. A law reopened by a gap
decision starts its counts again as after `reopen`, and releases a concept by the same rule. An
error the build or the harness locates in the candidate's files, or on a line of a generated
registry or harness that names the candidate's declarations, is the candidate's (`BUILD_FAIL`). A
located error elsewhere, a failure with no located error, a missing toolchain, a deadline before
evaluation or the run's stop is `INFRA`, which names no candidate verdict: the law is deferred
without an attempt and the loop stops after the iteration. A resource failure or a panic is run
once more in isolation, and is the candidate's `GATE_TIMEOUT` only when it recurs.
The gate harness runs in two phases of one program. The first evaluates everything up to and
including the witnesses (for a concept, its supersession check too); the gate then runs every check
that comes before adequacy on that output, in the order and with the verdicts above, and only when
none rejects does the second phase run the adequacy check, the costliest part. Both phases share the
1800 s: the second has what the first left. When the first phase is stopped at the deadline, the same
checks run on the rows it printed: a row that already decides a rejection gives that verdict (a
witness that never ran is named and never counted as passed); only when none does is the verdict
`GATE_TIMEOUT`, as it is for a stop in the second phase. Every toolchain call of a gate is recorded in the
task's `toolchain.jsonl`, with its wall time and how long each lock was waited for and held; the
gate harness also prints a `TIME` line per part of its evaluation (the rule checks, the trace lint,
each witness scenario, the witnesses in all, the adequacy check's start and its end), flushed as it
is printed, so a run stopped at its deadline keeps the lines before it. Integration records its build and witness run
the same way.
The witnesses are the node's tests, written by the same session as the rule from the planner's
narratives; they show the formulas are executable and reach every verdict, and never stand as
evidence that the rule says what the law says — that is the review's job.

**Budget and run status.** Every session of either vendor appends a row to `results/<run>/usage.jsonl`
(tokens, reasoning tokens, cost; OpenAI costs from the operator's `config/model_prices.json`, keyed
by the model name the run requests; a name without a price launches no call).
`--openai_budget_usd` limits the second vendor's calls run-wide: each call's worst case (its input
counted at one token per UTF-8 byte of the request, plus the framing tokens) is reserved and written as a `pending` row before it is
sent. `--claude_budget_usd` limits Claude's sessions the same way, each reserved at its role's cap
(above), and `--total_budget_usd` both vendors together; a limit needs every role capped. A request's rows fold into one state:
- **`settled`:** its actual cost, idempotent.
- **`unknown`:** a request that may have run (a timeout after sending, a dropped connection, an
  ambiguous server error, a response without usage), kept at its reservation.
- **Never sent:** a request refused before execution, settled at zero.

A call sent once (the spec reviewer's) is reserved at its request body's byte bound, no input token
counted with the provider: each byte of the body (plus the budget's framing tokens) as an input token
and its output limit, at the model's dearest (long-context) prices, with no cache discount; it is sent
with `service_tier: default`, and settled from its reported usage, priced whole in the tier its
reported `input_tokens` (cached included) fall in, a cost above the reservation stopping the run's
sends (`bound_violated`). Its request body, the exact bytes sent (no header), is kept
gzip-compressed as `request.json.gz` in the call's directory before it is reserved, its SHA-256 after
decompression the intent's `create_sha256`; the bytes sent are read back from it, and a file there
already is reused only when it holds those bytes, never written again, and is otherwise an integrity
stop (`data_integrity_failure`). An answer whose charge the price table cannot give (another service tier or
none, no usage, counts that cannot be priced) is settled at its reservation (`cost_source:
reservation`, `actual_charge: unknown`), never at zero, and writes the `unpriced` stop of every send
of the run until the operator acknowledges it.

A pending request the process did not settle counts at its reservation. A call that does not fit pauses the run (`paused_budget`), resumed under
the same run id once the limit is raised. A reviewer's tool session makes several requests, each
reserved at its whole input (the prompt and everything sent back) and the output limit, and settled
as it returns. `--reviewer_max_output_tokens` (64000) bounds each OpenAI request, reasoning
included. A run continues while any repairable
work has budget left; the attempt budgets and `--max_iterations` bound it. A run ends `complete`,
`incomplete`, `infrastructure_failure` (a session, the toolchain or the validator itself did not
run; uncharged, resumable; a validator fault leaves `validator_fault.txt`), `paused_budget`,
`paused_defect` (one `CHECK_FAIL` line, the node's own id read as `<node>`, in the gates of at least three
different laws whose records at least two different sessions wrote (a plan session or batch, a node
repair session; a held node keeps the session that wrote it), counted over the run's iterations, several
nodes of one law counting once; the nodes of one session share its mistake, which node repair answers, so
they never pause the run alone; every line counts, one that names
another rule or none included, except the notes a gate adds whatever the candidate, on a witness phase stopped
at its deadline and on a session's gate run not counted against its budget: no further session is
submitted, the gates are charged as usual, and the pause is recorded with the raw lines, nodes, sessions and
spend in `shared_failure_pauses.jsonl`; a cause in a shared input is fixed and the resume contract checked
before resuming, and the same line never pauses the run again),
`protocol_failure` (the aggregate selection stayed defective for the same pair twice),
`stale_aggregate` (an aggregate's inputs
changed under nodes that claim it: start a new run) or `data_integrity_failure` (an audit file —
`rulings.jsonl`, the aggregate selection or certificates — cannot be read as written; it is named and
left as it is); a stop of the run's sends that awaits the operator's acknowledgement ends the launch
`awaiting_operator`, never `paused_budget`. `summary.json` records the status that ended the launch, and
the command exits non-zero unless `complete`. Beside it, `stops` lists every stop still active, each
with its `id`, `kind` (`paused_defect`, `budget`, `wrong_model`, `bound_violated`, `api_rejected`,
`unpriced`, `unknown_execution`, `integrity`), `cause` and `clears` (its own clearing
condition), read from its own record; `TO_USER.md` opens with the same list. Each kind is cleared by
its own condition only: a resume answers a `paused_defect` (recorded as an `answered` row in
`shared_failure_pauses.jsonl`), raising the named limit a `budget`, `review_decide acknowledge` one
stop row, `reconcile` a review call of unknown outcome, `review_decide <run> - reconcile` any other
request of the usage file with no settlement (every such request, of any role, is an
`unknown_execution` stop), restoring the file an `integrity` stop; none clears another. A
reserved request reads the send gate again when its transport is about to start: a stop written
meanwhile refuses it, settled at zero as never started; a request already started is settled by what
is known of it.
`summary.json` also lists the run's spend (`spend`) with money apart from the Claude API equivalent:
`cash` (the OpenAI calls at the price table, and Claude sessions billed to `ANTHROPIC_API_KEY`),
`claude_api_equivalent` (the cost the CLI reports for sessions of an account login),
`claude_billing_not_recorded` (Claude requests whose rows never say how they were paid: a request whose
process ended before it was settled) and
`unsettled_requests` (each counted at its reservation, never as zero), and `by_basis`, each vendor's
spend split into `verified` (a known cost), `conservative` (settled at the reservation because the
charge is not known: still spent, reported apart, never read as a confirmed charge) and `unresolved`
(pending or unknown), with `conservative_requests`. Every settled or unknown Claude row
records its `billing` (`api_key` or `account`).

**Definitions and aggregates.** Which posted definition applies to a law's words is resolved
mechanically (`harness/model/definitions.py`) from the run's `laws.jsonl` and the `definitions.jsonl`
beside it, by the operator's declared precedence (`config/definition_precedence.json`, option
`--definition_precedence`): first, for a word the corpus uses but defines nowhere, the posted
definition the operator declares for it (`declared_meanings`: term and definition id; a word a
posted definition defines is refused, and in a corpus that does not post the declared definition the
word stays undefined); then a definition the law cites
inline or a section-only one of its section,
then its own chapter, then its code's general chapter, then the code it falls back to, in the
chapters it declares for that code (`fallback_chapters`, in order, a later chapter searched only when
the one before holds no candidate) or, when the field is absent, that code's general chapter (a
declared `fallback_chapters` is a non-empty list of distinct chapter names on a code that names a
`fallback`; an empty list, any other value, or chapters declared on a code without a fallback are
refused by the loop before a run starts and failed by the doctor); the table is
`results/<run>/definition_resolution.json`, and the doctor reports the training laws' unresolved
and ambiguous terms. The same precedence resolves defined terms used
inside each reached definition from that definition's own place; this finite dependency closure is
shown to planning and judgment and is part of every aggregate's invalidation digest. Before any law is planned, planner sessions
(`prompts/plan_aggregates.md`), one per batch of whole definitions of at most 20 pairs (a larger
definition alone; membership fixed by the table, each batch's answer kept on its full prompt so a
resume asks no answered batch again, its failures counted once all batches are through), mark each (definition, term) `aggregate`, `not_aggregate` or `gap`
(`aggregate_selection.jsonl`) and classifies every road-user class under each aggregate as included,
excluded, covered (admitted only as members of named included classes, so its label adds no
membership evidence) or unresolved, with quotes; one second-vendor session per aggregate
(`prompts/verify_aggregate.md`) checks each class (supported, contradicted, underdetermined), a
contradiction goes back to the planner once, and what it cannot support is admitted as unresolved,
as is a covered class whose covering classes are not all finally included
(`aggregate_certificates.jsonl`). Core reads the included and unresolved classes only. A selection still defective after its re-ask holds the laws that
use the pair for the iteration, uncharged, and is asked again next iteration; a verifier answer that
stays malformed admits nothing and is verified again, like a session that did not run. The admitted aggregate enters the run's reading under its id,
`<definition id>::<term>`; a plan claims `ru.aggregate=<id>` and never expands it, and writes a
law-local aggregate (`<law id>:<span>::<term>`) only where its clause defines its own members; its
admission is bound to the record, and the draft validator treats the draft's own well-formed ones as pending.

**Standards and proposed parameters.** Every operationalization names at least one parameter; the
validator returns a node whose standard is bounded by a structural test with no magnitude behind
it. A parameter the reading lacks is proposed
on the node (`param_proposals`: name, unit, provisional value, convention, source); before the node
is coded the harness enters it in the run's reading and the base reading marked `proposed` (with
the run, iteration and node), the node is coded against it, and the doctor's `reading proposals`
check lists it until the operator reviews it by removing the marker or changing the value. A
catalogued value is named as it is, except one a node of the same law proposed and the operator has
not reviewed, which that law's repair or re-plan may propose again with another value (unless a
node of another law names it). Each factor a standard names is read by its degree — a measured
magnitude enters the bound, a condition selects among bounds — never by one fixed bound that any
factor switches on. A gap is only `atom` or `operator`: the
frozen vocabulary cannot carry the span.

**Acquisition profile.** The step bound of `heading_since` is a sampling standard of the recordings,
not of a law. `config/acquisition_profiles.json` names, per acquisition profile, the reading
parameter that is that bound; a run names its profile (`--acquisition_profile`, kept on resume and
part of the run's semantic inputs), and its loop starts only when the base reading holds that
parameter reviewed, in a unit of time. The node gate requires every `heading_since` step bound of a
rule, its concept calls expanded, to be exactly that parameter (no literal, alias or expression), a
concept takes it through one of its formal parameters, and the validator refuses any proposal of a
parameter a profile names. A run without a profile may not read `heading_since`.

**The operator's readings record.** The file `operator_readings.json` in `config/` holds the operator's rulings on,
and open questions about, the reading of particular words of particular laws; the general approved
conventions stay in the ontology. The operator alone writes it, after reviewing each entry's text
word for word; the harness only reads it, so a reading a rule declares never becomes an approved
entry. The file is optional: absent, it has no entries. It is `{"version": <int ≥ 1>, "entries": [...]}`; an entry is:
- `id` (unique in the file, such as `OR-0001`) and `status`, `approved` or `pending`;
- `scope`: `law`, `source` (the id of the posted law or definition the words are in: the law
  itself, another law shown with it, or a definition), `quote` (the exact words), `occurrence`
  (counted from 1; required when the quote occurs more than once in the source), `source_sha256`
  (the sha256 of the posted text of the source the entry was decided on, in NFC, each run of
  whitespace written as one space: compute it with `operator_readings.source_digest` over the posted
  text; a part of the law's provision the reviewer is shown only in part is still checked against its
  whole posted text), and optionally `node` and `branch`, a location hint that never by itself makes
  the entry apply;
- `text`: an approved entry's ruling, or a pending entry's precise question, never a default answer;
- an approved entry's `basis` (where the ruling is recorded) and `decided_on`, a pending entry's
  `opened_on` (ISO dates); a pending entry carries no answer field;
- optionally `supersedes`, the id of the entry it replaces; only entries no other supersedes apply.
The harness refuses (`harness/model/operator_readings.py`, `Refused`) a file of another schema, a
duplicated id, an approved entry without its basis or date, a pending entry with an answer, a
supersession of no entry or a cycle of them, and two applying approved entries on one law, source,
quote and occurrence with different texts; the file's order decides nothing. An entry whose source
text no longer has its digest (a stale ruling), whose quote is not at its occurrence, or whose source
is no posted law or definition refuses; it is never dropped. A run does not start on a record that
refuses, nor on one with such an entry on a law of its corpus. Its effects:
- its digest is one of a run's semantic inputs when the file exists: adding, changing or removing it
  makes every run started before unresumable, and no stage transition enters it;
- the spec reviewer is shown every applying entry on the law under review or on a law a rated rule
  serves, under its id and status, and its answer may cite an approved entry or name a pending one;
  the module is part of the spec reviewer's implementation digest;
- the digest of the entries on the laws a review shows (the law and the laws its plan closure
  states) enters that review's key, so a changed entry makes the review stale; a law no entry
  reaches keeps its key.
The doctor's `operator readings record` check loads it and resolves every applying entry against the
corpus (`laws/full_list/`); an absent record passes.

**Composition order.** A `definition` reference (`as: "definition"`: a reference span that only
borrows the words another law or posted definition of the run's corpus defines or sets forth) names
its source and the quoted words, never a rule: the validator checks the quote verbatim in the
source, the elements carrying the borrowed words name the span in `source_spans`, and nothing below
applies to it — it is not ordered, held, returned, blocked or fenced with its source, and a re-plan
of a law whose latest records only borrow from a named law does not wait on that law. One that
borrows from a law (not a posted definition) states `why`: which qualifiers it borrows and why that
law's rule need not apply, hold or be complied with.

**Reference admission.** The validator reads a law's references from its posted text, not from the
plan's roles. A `reference` span is carried by compositions or by one residue, never by the node's
own atoms. Words that require compliance with, or apply or except, a law named in brackets in the
same clause (`except as (otherwise) provided in`, `as (otherwise) provided in`, `in compliance with`,
`as required by` / `pursuant to`) are a `reference` span (or another node's, marked `sibling`),
carried by execution compositions or, where the named law is outside the corpus, a residue; never by
a `definition` reference. Other words that mention a law are not forced into a composition. An
execution composition on a span naming laws composes a node of one of them. In a candidate (label or
node repair) a node may not gain a dependency on a node not usable for building
(`Availability.code`, in the transaction's own view of the plans). These checks are what make a dependency the text states mechanically a
declared composition: the cycle and fence checks see declared compositions only. The source,
fetched whole from the corpus with the definitions that apply to it, is shown to the planner, the
repair, the coder and the spec reviewer, and joins the node's dependency context.

**No effect.** A node a normative reference names that provides nothing otherwise for the referring
node's duty is a `no_effect` entry on the reference span (`{span, rule, map, reason, why}`, reason
`disjoint` or `cumulative`), not a composition and not a residue. On each such span every node of
each named law of the corpus the run knows (accepted, inherited or in a current plan; not fenced or
superseded) is disposed of by one or more compositions or by exactly one `no_effect` entry, never by
both (`validate_a.coverage_defects`, `check_no_effect`); an `exception` or `unless` composition on a
`reference` span states `reads`. An entry generates no formula: the gate refuses a rule that reads a
node named only by `no_effect` entries (`.rule`, `.ruleApplies`, `.ruleCase`), and evaluates the
entry's two witnesses with Core for the node and the target under the map (`no_effect_<n>_target` and
`_node` for `disjoint`: the target applies and the node is engaged nowhere, and the reverse;
`no_effect_<n>_complied` and `_broken` for `cumulative`: the target applies and is complied with
throughout, and is violated somewhere, the node applying in one of them). These are controls of the
stated reason, not a proof of no effect. An entry is a dependency like a composition
(`Node.dependencies`: ordering, holds, pins, fences, the dependency context and so the admission
recheck), while what the rule reads is `Node.compositions_read`. A named law whose node set changed
after the record was planned (a node added, withdrawn or renumbered) returns the record to its plan,
uncharged, where its pins are read (`coverage_changes`). A published node of the run's own is held to
the same check whenever acceptance is revalidated (after each integration, at a launch and after the
label repairs; `coverage_returns`), counting only the cited law's usable nodes: on a change its law,
revoked first when accepted, is returned to the planner, uncharged, with the same reason, and the node
is withdrawn from the published view as a candidate withdraws one, so it is planned, coded and
accepted again under its id and nothing is built on it meanwhile; each published record that
composes it is fenced for it (reason `dependency`), no stop and no decision of the operator, until the
admission recheck lifts the fence once it is usable again and gates that record under its new key. An
inherited node is never returned so: a continuation that plans its cited law again refuses to start
unless the citing node's law is planned too.
Every other composition is an execution dependency. A node is coded only after every node it composes is usable for building it (`Availability.code`): its own law's siblings once their gate passed in the iteration, another law's nodes once published, whatever that law's formal acceptance; a law is checked on its labels, and accepted, only once its own nodes and those of every law they reach are usable (`label_ready`); a node whose
composed node is not accepted yet is held in the run's state and coded in a
later iteration without re-planning and without an attempt counted, its law staying `planned`
until every node it was planned with is accepted. A law waits for the operator when it is blocked, closed as
failed, or waits only on such laws (a returned law naming them, a planned law whose held nodes compose
them), directly or through a chain. A node composing a node of such a law, found at validation, at
coding or in a repair's revised record, is not coded and no attempt is counted: its record, the
composition and its map stand, and its law is blocked on what the provider waits on — a blocked
law's gaps or decision tokens, and `decision:<law>` for a law closed as failed. It reopens with them:
a gap decision strikes the gap, and `reopen` of a law decides its `decision:<law>` token, reopening
every law left waiting on nothing. The caller's own defects (a wrong map, a target of a law that
does not wait) are charged as usual. A composition naming a case its target does not declare returns
the caller, and the target goes back to its planner with the request, no attempt counted for either
(a caller with another defect is charged for that one): at most `case_requests.LIMIT` returns per
caller, target, case and target version, then a gap on the caller; while the caller's or the target's
records compose a law that waits for the operator, or the target's own law waits, the target is held
with that wait instead (an accepted one keeps its acceptance), the request counts no return, and a
caller returned only for case requests is held with it. A law with no record yet is planned past a named law that waits
for the operator, with that law's text, since its reference may only borrow words; a law that never
entered planning is listed in `summary.json` (`never_planned`).
Once a law is returned or closed in an iteration, none of its nodes is coded in that iteration; a
sibling's repaired record stays in its repair directory and is shown to the next plan as the
latest version. A node
whose concept was returned is held while the concept is repaired, uncharged; when the concept
fails or cannot be repaired, its law is returned with the concept's reasons. A record names the
version of each other law's node it composes (`planned_on`) and the call interface (kind, formals in
order, parameters, act declaration) of each concept it calls (`planned_on_concepts`), as validated
beside it. Each is read only once that node or concept is usable for building the record: until then
the record waits, uncharged, however often the provider is revised, and a provider that ends with the
operator or the planner routes it as any unusable dependency does. Before it is coded, a usable node
of another version, a called concept whose interface is now another, or a record naming none, returns
its law to the planner, uncharged, naming what changed; a change of the concept's body or
contract wording alone does not. An accepted node is never coded again, save one returned to its
plan on its coverage (above): a returned law re-plans its returned nodes only.

**Per-law termination** (`results/<run>/ledger.jsonl`): `open` → `planned` → `returned` (a fixable
defect; one attempt per law per iteration, however many of its nodes fail; a law returned because a
concept its nodes use failed is charged once per such concept, not once per iteration it waits) → `accepted` | `blocked`
(a gap; waits for the operator, and reopens when every gap is retired or rejected) | `failed`
(budget spent, the obligation itself is not expressible, or a later plan composed a failed law again). A session or toolchain that did
not run defers the law to `open` with no attempt counted. The planner is shown only `open` and `returned` laws.

## Conventions

Before a full library is used for theorem proving, export it and audit its dependencies and reuse with
`pipeline/theorem_proving/dag/` (see its `README.md`).

- Only `laws/**` and `library/TrafficSpec{,Witness}/**` may name a law. Core, the ontology, the
  prompts, the harness and this file are law-free; the doctor enforces it.
- Every table an agent is shown is generated from the artifact it describes (`harness/lean/surface.py`).
- A rule imports `TrafficSpec.Core.Language.Rule` only; a witness imports its rule and `TrafficSpec.Core.Evidence.Builders`.
- Quantities enter a rule as `.param "<name>"`; values live in the reading. The only literals are
  zero, enumeration spellings, and figures the law itself states, declared on their span in the
  blueprint (`literals`) and written through a `Units` constructor. Validator A returns a node whose
  operationalization bounds a span with a parameter whose reading value is a figure that span states.
- `Index.lean` and `TrafficSpecWitness.lean` are generated (`python -m harness index`).
- Always pass `ensure_ascii=False` to `json.dumps`; law text and Lean sources contain Unicode.
