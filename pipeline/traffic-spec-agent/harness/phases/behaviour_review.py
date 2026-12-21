"""The spec review of a run whose acceptance policy says `review: required`: every law's rules are
reviewed by the registered reviewer, after generation and before the law is label-checked, and a law
is accepted only when its review and its label route both allow it.

Reason: the label check judges a rule only on the recordings the data has; the review compares the
rules with the law's own words, so a rule that fits its recordings and misreads its law is not
accepted.

The reviewer (production v1: the spec reviewer, `review_spec`). A call of a second vendor's model is shown the law,
its definitions, the conventions, the atom table and the law's rules as Lean evaluates them, and
answers with a decomposition and ratings; the harness judges the answer by fixed rules
(`reviewer.judge`). A review in the review stage takes the reviewer's `samples` (the spec reviewer: two): the first a
plain review, the second (`second_sample`) a re-review anchored on the first answer's items, never shown
its ratings; the review's findings and holes are those both samples hold at the same place, every other
finding or hole of either a note (`spec_checks.combine_samples`), and the row records both samples
(`samples`) while its operation, answer and kept evidence are the first's, the decomposition a later
re-check is anchored on. A first answer that fails validation is the review's (`spec_failed`); a second one
that fails, or that cannot be asked, leaves the review incomplete: no row, an infrastructure failure
retried under the law's limit. The judgment is invalid as a whole (`spec_failed`), or findings and holes and a disposition:
`spec_clear` (no finding, no hole), `spec_conditional` (no finding, at least one substantive assessment,
and only holes the review may leave open, `spec_checks.bounded_hole`), `spec_finding`, `spec_incomplete`
(another hole, or a request not sent: a render defect, an input beyond the reviewer's bound),
`spec_failed`. The coverage policy of every new run is `bounded`; `strict`, under which any hole is
`spec_incomplete`, is the policy of runs fixed before it was retired, read and replayed as they were. A
permission-only law is not reviewed: its exemption is `not_applicable_permission`. Certified:
`spec_clear`, `spec_conditional`, `not_applicable_permission` (`CERTIFIED`); `spec_conditional` is counted
apart and carried, as a condition, to every law that reaches it.

A finding is a behaviour difference the spec reviewer describes: a situation the words and the rules decide
differently, its quotes, locations, parameters and approved readings valid against what the spec reviewer was shown;
it is never a confirmed counterexample, and the review is a model assessment. The disposition, the
credentials, acceptance and repair stand on the findings and holes alone. The row keeps beside them
what the judgment gives apart (`JUDGED_LISTS`): notes, approved minor differences and warnings
(recorded only); parameter disputes (listed for the operator's parameter review); corpus questions
(listed once for the run by their source and question, `corpus_questions`); clusters (the findings
are kept in cluster order, every finding present); the candidate findings of an answer that
failed validation, which are never findings; and the conditional differences, which hold only on a
reading the shown material leaves open (`reading_dependent`): listed for the operator, grouped by the
pending readings entry or the open question they depend on (`conditional_groups`), never repaired.
That the spec reviewer gives under the open premise's other meaning a verdict other than the words' is a necessary
check only: it does not show that the other meaning is one the words reasonably bear. Each
conditional difference also adds a hole (`spec_checks.CONDITIONAL_HOLE`) that keeps the row from clear,
and so does an open premise whose other meaning gives the words' own verdict, a contradiction inside
the answer (`spec_checks.INCONSISTENT_HOLE`, listed with the other holes and never bounded); a repair is
never shown either hole nor measured on it (`repair_holes`, `repair_disposition`).

Keys. `check_key`: what the review of a law depends on, cheap to compute: the law's roots and plan,
the dependency context of every node of its plan closure (records, files, concepts, reading values),
the library of a rule-set operator, the reviewer's implementation digest and, when any applies, the
digest of the operator's readings entries on the laws of its plan closure (`readings_digest`). `spec_input_key`: what one
call is asked on: the rendered request's digest, the model, the effort, the output bound, the
implementation digest (the prompt, the schema, the renderer and the checks among it), Core and the
ontology. A stale row (its `check_key` changed) is rendered again; when its `spec_input_key` is the last
row's, a `carried` row reuses that row's judgment (`spec_clear`, `spec_conditional`, `spec_finding` or
`spec_incomplete`), with no call: it names the row it carries and the original call's kept evidence (its
call directory, response, rules and context), and it is a reuse of that one answer, never a new
sample. When the last row's key differs only by the implementation digest (`request_unchanged`: the request
the same byte for byte, which holds the law's rendering, the operator's entries shown, the prompt and the output
schema, and the model, effort, output bound, Core and ontology the same), the review stage judges the stored
answers it rests on again by today's checks (`recheck_stored`), with no call: when each is valid today and the
row has the reviewer's samples, a `carried` row holds the judgment derived again (two samples combined as a
review's are, the second judged on its anchored request rendered again today, which must be the one it was asked
on byte for byte) and records the implementation digests it was made and judged under (`rechecked`); a first
answer that failed validation and is valid today is adopted as the first sample of a review of two samples,
whose second is asked; anything else is reviewed afresh. An implementation that differs from the row's is that
of another run (a source run whose evidence a subset run copied): a run's own rows share its implementation.
An operator's `rereview` of a law (`rereview`, recorded with who and why in the law's state)
makes its next review, in the review stage or in a candidate's check, send a fresh call instead.

Rows. `review_evidence.jsonl` in the run's directory holds rows of `schema` `review_spec/1` and `source`
`behaviour_property`, of the kinds `review` (a review's judgment, a candidate's re-check, or a request not sent), `carried`
(an unchanged input: it names the `review` row it carries) and `exempt` (a permission-only law); no
other row is read. A law's committed snapshot points at its last row (`review_states[law]["last"]`)
and, when that row certifies, at it as its certificate. A row counts only through those pointers and
only while its key equals the key computed now. A candidate stages its rows and pointers in its own
copies, published with its commit in one journal, or never.

Copied evidence. A subset run's entry (`copy_entry`) brings each copied law's last carryable row (or its last
row of a first answer that failed validation, which only `recheck_stored` reads) from its
source run, with the row it carries, the operations they rest on and those calls' files, and points the
law's state at it; each such row, operation and pointer is marked `copied_from` (the source run), the
operations renamed `copied:<source>:<id>` and their files kept under `COPIED_DIR` at their paths in the
source. A copied row is never a credential (`own_status` reads it as `not_run`): the run's review stage
carries its judgment, as it carries the run's own last row, when its input key equals the key computed now
and it was judged under the run's coverage policy and credential (`carry_fits`), judges its stored answers
again when only the implementation digest differs (`recheck_stored`, under the same `carry_fits`), and reviews
the law afresh otherwise. A copied call's answer is read as kept (`stored_answer`): it was settled in its own run.

Operations. Every call is an operation of the run's operations log (`review_operations.jsonl` of
each iteration directory, read as one), append only, never rolled back with a candidate, its call's
files beside it (`review_calls/`): its id names its initiator (`stage:<stage>:<law>:<n>`, or a
repair's `repair:<target>:review:<n>` or `repair:<target>:label:<n>`), the law reviewed and the sample;
it is bound to its request digest and input key before anything is sent. A slot with a stored answer
is adopted, never sent again; a slot whose outcome is not known waits for the operator's reconcile; a
slot asked again on another input is failed and counted, never resent under its id.

The candidate's review check (`review_hook`). For every law a change reaches that holds a
credential, an exemption or a finding result: an unchanged `check_key` passes; otherwise the law is
rendered on the candidate, an unchanged input carried, a changed input re-checked inside the candidate
by one call, and by a second call of the same request when the first reports a regression and the
reviewer takes two samples (`recheck_second`), and the law's review must be preserved. Where the
reviewer offers it (`anchoring`), the re-check is anchored on the law's committed row: the reviewer is shown the items of that row's answer
(`earlier_for`: the first answer of the law's review) and assesses them again under their ids; whether the
input changed is decided on the request without those items (`plain_input_key`), which an anchored row
records beside its own key (`plain_input_key`, read by `input_key_of`). The first sample of a review in
the review stage is never anchored. The re-check judges only the row's findings (the law's repair list) and the rule
parts the candidate changed (`recheck`, `changed_since`: the paths whose rendered subtree differs, a head
alone changing none, `changed_parts`): a finding or a hole it reports on a changed part that the law did not
hold is a regression (`non_regression`), unless the law's row already rated it a deviation or a hole
(`pre_existing`: on an item the row rated, as a finding, a hole or a note of any sample, by the item's ids in
the anchored re-check; at the same span of the law's words with the same distinction as such an entry or a
listed finding the re-check resolves, whatever its id; or on a condition a still-listed added condition is
rated as; never in the item of a finding an earlier re-check resolved), or it is a hole the run's coverage
policy lets an `spec_conditional` credential carry (under `bounded`, `spec_checks.bounded_hole`); anything else it
reports is a note. A regression
must be confirmed as a review's finding is: the second sample, asked on the same request anchored on the same
row, must hold a finding or a hole at its place, a new added condition at the same path
(`spec_checks.combine_samples`, `confirm_regressions`); one the first sample alone holds is a note. The listed findings are resolved by the first sample alone, and no second
sample is asked when the first reports no regression. The second sample's operation is the slot beside the
first's (`second_op`), its answer stored and adopted like any call's, and the row's re-check records both
samples (`recheck.samples`) and the regressions of the first sample only (`single_sample_regressions`); a
second call that did not run is handled as the first's (`recheck_second`). An answer of either sample that
fails validation is no re-check and judges nothing of the candidate (`invalid_recheck`): its slot is
recorded failed, the failure counted in the law's infrastructure count, and the same request asked again
from a new slot within that limit. The
candidate's row of the law (`after_recheck`) keeps the listed findings the re-check did not resolve and
the law's holes, keeps those it resolved as `resolved_findings`, and appends the re-check's notes: the
repair list never grows from a re-check. An
exemption stays. A failed, unknown or unsent review keeps the candidate from committing. A law
with no prior result is not reviewed there: it becomes stale with the commit and returns to the review
stage's work.

Limits (persistent): `property_failures` (answers judged `spec_failed`, or an answered operation failed
on a changed input: `property_attempts`), in `review_states`; the infrastructure count (a call not
executed or of unknown outcome, a stored answer lost, a request the export or the renderer's
infrastructure could not build, a second sample of a review that could not be asked or whose answer
failed validation, a candidate's re-check answer that failed validation: `infra_attempts` beyond the
first), `review_states`' `infra_failures`
plus the law's rows of the run's append-only infrastructure log (`review_infra.jsonl`), which no
resume, candidate or rollback resets (`infra_failures`). A render defect or an input beyond the bound
is no infrastructure failure: it is the row `spec_incomplete`. An answer from another model, and a
request the API rejected as such (400, 404, 422, not executed: `api_rejected`), stop every send of
the run (one stop row of the usage file), never a law's failure, until the operator acknowledges the
stop; the rejected slot is settled at what its evidence shows and never resent under its id, and the
law's next review sends from a new slot, its law unchanged. A rejection whose execution is not known
is an unknown outcome: the operator reconciles it.

The reviewer is an implementation registered by name (`register`), built on the run's reviewer model
(`--reviewer_model`), fixed when the run first enters a review stage and kept for the run's life
(`fix_reviewer`, `entry_refusal`): the digest it fixes is of that model, so a run never moves to another
model; the first stage's policy
fixes the coverage policy and the limits and no reviewer. A run whose first stage fixed `strict` keeps it
once anything of its review exists; at its first review entry, with nothing of the review yet, the
operator may move it to `bounded` (`migrate_coverage`), the stage recording the policy left, the policy
entered and the operator's basis. A finding is repaired in the labels stage
(`review_repair`) on the law's one repair counter; `repair_attempts` is the limit of a law without
training data."""
from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Callable

from ..store import jsonl
from ..store.budget import RunPaused
from ..store.common import now as _now, sha_json as _sha

SCHEMA = "review_spec/1"
SOURCE = "behaviour_property"
EVIDENCE_FILE = "review_evidence.jsonl"
#: The operations log, one per iteration directory (`iter-NNN/review_operations.jsonl`), read in
#: iteration order as one log; with the calls' directories (`iter-NNN/review_calls/`) it lies where no
#: candidate's rollback and no check of the production tree reaches.
OPERATIONS_FILE = "review_operations.jsonl"
CALLS_DIR = "review_calls"
#: Where a subset run keeps the review evidence its entry copied from its source run: the copied operations
#: (`COPIED_DIR/review_operations.jsonl`) and their calls' files, each at its path in the source under it.
COPIED_DIR = "copied_review"
#: Beside each call's files: the rules block of the request as the spec reviewer was shown it, and the context its
#: answer is judged on (`Rendered.rules`, `Rendered.context`), kept for the repair that answers it.
RULES_FILE = "rules.md"
CONTEXT_FILE = "spec_context.json"
#: The run's append-only log of the review's infrastructure failures that no call records.
INFRA_FILE = "review_infra.jsonl"
#: The stop reason of a request the API rejected as such.
REJECTED_STOP = "api_rejected"
CERTIFIED = ("spec_clear", "spec_conditional", "not_applicable_permission")
DISPOSITIONS = ("spec_clear", "spec_conditional", "spec_incomplete", "spec_finding", "spec_failed", "not_applicable_permission")
#: The dispositions a later row may carry when its input did not change: a judgment of the words
#: against the same request; a failed or unsent review is never carried.
CARRIED = ("spec_clear", "spec_conditional", "spec_finding", "spec_incomplete")
#: The outcomes of an operation whose execution is not known: its law waits for the operator's reconcile.
UNRESOLVED = ("pending", "unknown")
#: How a hold for review calls of unknown outcome begins (`hold_reason`), the calls named after it.
UNKNOWN_HOLD = "a review call has no known outcome"
#: The ended states of a slot that never ran: never resent under its id, never failed or counted as an answer.
UNSENT = ("not_executed", "rejected")
#: The coverage policies a stage's review configuration may hold: `bounded`, and `strict`, kept for the
#: runs that fixed it before it was retired (`RETIRED_COVERAGE`).
COVERAGE_POLICIES = ("strict", "bounded")
#: The coverage policies no new run fixes: a run that holds one keeps it, or leaves it at its first
#: review entry (`migrate_coverage`).
RETIRED_COVERAGE = ("strict",)
#: The coverage policy of every new run.
DEFAULT_COVERAGE = "bounded"
#: PROVISIONAL (R6 open): the limits' defaults (repairs, property asks, infrastructure failures).
DEFAULT_LIMITS = {"repair_attempts": 2, "property_attempts": 2, "infra_attempts": 3}
#: A run's review configuration in a stage's policy, with the test of a legal value: the first stage fixes the
#: coverage and the limits with no reviewer (None), the first review entry the reviewer, its digest and `test_only`.
CONFIG_FIELDS = {"reviewer": lambda v: v is None or (isinstance(v, str) and bool(v)),
                 "implementation": lambda v: v is None or (isinstance(v, dict) and set(v) == {"spec"} and isinstance(v["spec"], str)
                                                           and bool(v["spec"])),
                 "coverage": lambda v: v in COVERAGE_POLICIES,
                 "test_only": lambda v: isinstance(v, bool),
                 "repair_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 0,
                 "property_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 1,
                 "infra_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 1}

#: The reviewer implementations this harness knows, by name: a factory of the run's reviewer model
#: (`--reviewer_model`, None when the run names none) and the run's model aliases (`session.model_aliases`)
#: giving an object with `test_only`, `model`, `effort`, `max_output_tokens`, `input_bytes`, `digest() -> str`, `refusal() ->
#: str | None`, `prepare(view, reading, ledger, law, base) -> rendered` (`prompt`, `context`,
#: `request_sha`, `bytes`, `defects`; or `RenderRefused`), `send(run, rendered, call_dir, label, stop_fields) ->
#: outcome` (`state` answered|not_executed|unknown|wrong_model, `text`, `served_model`, `cost_usd`,
#: `response_path`, `response_sha`, `usage_request`, `invalid`, `rejected`, `detail`), `recover(call_dir, opts) ->
#: outcome | None` and
#: `judge(text, rendered, policy, status) -> {problems, findings, holes, disposition}` and, optionally, the
#: lists of `JUDGED_LISTS`. The spec reviewer registers `spec` and its stand-in `spec-test` (`review_spec.register`).
IMPLEMENTATIONS: dict[str, Callable[[str | None, dict], object]] = {}

#: The lists a judgment may give beside its findings and holes, each kept in the review row as given and
#: none of them read by a disposition, a credential, an acceptance, a repair or the correspondence of old
#: findings: `notes` (differences the spec reviewer assessed without establishing a behaviour difference),
#: `approved_minor` (differences a shown approved entry permits), `parameter_disputes` (behaviour
#: differences only a parameter's value decides: the operator's parameter review), `corpus_questions`
#: (behaviour differences that lie in a posted definition or the atom table: reported once for the run,
#: `corpus_questions`), `warnings` (parts of the answer dropped or not credited), `clusters` (lists of
#: finding keys, which only order the findings), `candidate_findings` (the findings of an answer that
#: failed validation: the review is incomplete, they are candidates only) and `reading_dependent`
#: (behaviour differences that hold only on a reading the shown material leaves open: an open premise,
#: with its quote, question, other meaning and the words' verdict under it, and, when registered, its
#: pending entry). The last is listed for the operator (`conditional_groups`) and never shown to a repair.
JUDGED_LISTS = ("notes", "approved_minor", "parameter_disputes", "corpus_questions", "warnings", "clusters", "candidate_findings",
                "reading_dependent")
#: What every operator line of a reading-dependent difference states about the check that made it one.
LIMITATION = ("that the spec reviewer gives under the open premise's other meaning a verdict other than the words' is a necessary check "
              "only: it does not show that the other meaning is one the words reasonably bear")


class ReviewerUnavailable(RuntimeError):
    """The reviewer or the check did not run. `executed` is False when nothing was sent (another
    attempt may be made), None when that is not known (never sent again: the operator reconciles it)."""

    def __init__(self, msg: str, executed: bool | None = False):
        super().__init__(msg)
        self.executed = executed


class RenderRefused(RuntimeError):
    """A law's request was not rendered (`code`: why). The renderer's own refusal is taken as well."""

    def __init__(self, code: str, msg: str = ""):
        super().__init__(msg or code)
        self.code = code


def _refused_types() -> tuple:
    try:
        from .spec_render import RenderRefused as theirs
    except ImportError:
        return (RenderRefused,)
    return (RenderRefused, theirs)


def register(name: str, factory: Callable[[str | None, dict], object]) -> None:
    IMPLEMENTATIONS[name] = factory


# -- the run's policy --------------------------------------------------------------------------------

def implementation_digest(name: str | None, *, model: str | None, aliases: dict | None = None) -> dict | None:
    """The registered implementation's digest on the run's reviewer model `model` under the run's model
    aliases `aliases`, as a stage's policy fixes it (`{"spec": digest}`), or None when `name` is not
    registered."""
    if not name or name not in IMPLEMENTATIONS:
        return None
    return {"spec": str(IMPLEMENTATIONS[name](model, aliases or {}).digest())}


def own_refusal(name: str, ontology=None, *, model: str | None, aliases: dict | None = None) -> str | None:
    """Why the registered implementation `name` on the run's reviewer model `model` says it may not be
    used (its `refusal`, given the run's `ontology` when known), or None."""
    why = getattr(IMPLEMENTATIONS[name](model, aliases or {}), "refusal", None)
    return (why(ontology) if ontology is not None else why()) if callable(why) else None


def config_of(opts) -> dict:
    """The review configuration a new run fixes in its first stage from its options: the coverage
    policy and the limits. It fixes no reviewer: the run's first review entry does (`fix_reviewer`)."""
    get = (lambda k, d=None: opts.get(k, d)) if isinstance(opts, dict) else (lambda k, d=None: getattr(opts, k, d))
    return {"reviewer": None, "implementation": None, "coverage": get("review_coverage", DEFAULT_COVERAGE), "test_only": False,
            **{k: get(f"review_{k}", v) for k, v in DEFAULT_LIMITS.items()}}


def fix_reviewer(cfg: dict, name: str, *, model: str | None, aliases: dict | None = None) -> dict:
    """The review configuration `cfg` with the reviewer `name` fixed: its name, the registered
    implementation's digest now on the run's reviewer model `model` under the run's model aliases
    `aliases` and whether it is a test stand-in; the coverage and limits kept."""
    return {**cfg, "reviewer": name, "implementation": implementation_digest(name, model=model, aliases=aliases),
            "test_only": is_test_only(name)}


def entry_refusal(cfg: dict, name: str | None, ontology=None, *, model: str | None, aliases: dict | None = None) -> str | None:
    """Why a review stage may not be entered, naming the reviewer `name` (None: none named), under the
    review configuration `cfg` of the stage it leaves, on the run's reviewer model `model`, or None.
    While the run's reviewer is not fixed, the entry fixes it and must name a registered implementation
    that may be used on `model`; once fixed, a name given must be it, and it must be registered as it
    was fixed, on `model` (`reviewer_refusal_of`)."""
    fixed = cfg.get("reviewer")
    if fixed is None:
        if not name:
            return ("the run's reviewer is fixed when it first enters its review stage, and none is named: give "
                    "--behaviour_reviewer <a registered implementation>")
        if name not in IMPLEMENTATIONS:
            return f"the reviewer `{name}` is not registered in this harness"
        return own_refusal(name, ontology, model=model, aliases=aliases)
    if name and name != fixed:
        return f"a run keeps its reviewer once its review stage fixed it (`{fixed}`, named `{name}`); start a new run id"
    return reviewer_refusal_of(cfg, ontology, model=model, aliases=aliases)


def is_test_only(name: str | None) -> bool:
    """Whether a registered implementation is a test stand-in (`test_only`): its rows carry the test
    credential, which no production run accepts, and a run that names it accepts nothing else."""
    return bool(name and name in IMPLEMENTATIONS and getattr(IMPLEMENTATIONS[name](None, {}), "test_only", False))


def credential(cfg: dict) -> str:
    return "test" if cfg.get("test_only") else "production"


def config_defects(cfg) -> list[str]:
    if not isinstance(cfg, dict):
        return ["`review_config` is not an object"]
    out = [f"`review_config.{k}` is missing" if k not in cfg else f"`review_config.{k}` is {cfg[k]!r}, not a legal value"
           for k, legal in CONFIG_FIELDS.items() if k not in cfg or not legal(cfg[k])]
    m = cfg.get("coverage_migration")
    if "coverage_migration" in cfg and not (isinstance(m, dict) and set(m) == {"from", "to", "authorization"}
                                            and m["from"] in RETIRED_COVERAGE and m["to"] == cfg.get("coverage")
                                            and m["to"] not in RETIRED_COVERAGE
                                            and isinstance(m["authorization"], str) and m["authorization"].strip()):
        out.append(f"`review_config.coverage_migration` is {m!r}, not a migration from a retired policy to the one fixed")
    return out


def migrate_coverage(cfg: dict, authorization: str) -> dict:
    """The review configuration `cfg` of a run whose first stage fixed a retired coverage policy, moved
    at its first review entry to `DEFAULT_COVERAGE`: the coverage replaced, and `coverage_migration`
    recording the policy left, the policy entered and the operator's basis, kept by every later stage
    with the rest of the configuration."""
    if cfg.get("coverage") not in RETIRED_COVERAGE:
        raise ValueError(f"the coverage policy {cfg.get('coverage')!r} is not retired: there is nothing to migrate")
    if not isinstance(authorization, str) or not authorization.strip():
        raise ValueError("a coverage migration needs the operator's authorization text")
    return {**cfg, "coverage": DEFAULT_COVERAGE,
            "coverage_migration": {"from": cfg["coverage"], "to": DEFAULT_COVERAGE, "authorization": authorization.strip()}}


def new_run_coverage_refusal(opts) -> str | None:
    """Why a new run may not fix the coverage policy its options name: a retired policy."""
    asked = config_of(opts)["coverage"]
    if asked in RETIRED_COVERAGE:
        return (f"the coverage policy `{asked}` is retired: a new run reviews under `{DEFAULT_COVERAGE}` (give "
                f"--review_coverage {DEFAULT_COVERAGE}, or none)")
    return None


def config_refusal(fixed: dict, opts) -> str | None:
    """Why a launch's options differ from the review configuration its run fixed (the implementation
    digest is compared with the registered one where the reviewer is used, `reviewer_refusal`). The
    reviewer is never fixed by a launch: while the run's first review entry has not fixed it, a launch
    that names one is refused; once fixed, a launch names it or none. The coverage policy is fixed for
    the run's life, except that options naming the policy a recorded migration left (`migrate_coverage`)
    are the run's options from before it, and change nothing; a limit (`DEFAULT_LIMITS`) is a run limit, which an explicit launch option may raise,
    never below the fixed value (`config`)."""
    now = config_of(opts)
    get = (lambda k: opts.get(k)) if isinstance(opts, dict) else (lambda k: getattr(opts, k, None))
    named = get("behaviour_reviewer")
    if named and fixed.get("reviewer") is None:
        return (f"the run's reviewer is fixed when the run enters its review stage (stage enter --kind review "
                f"--behaviour_reviewer {named}), never by a launch: give no --behaviour_reviewer")
    if named and named != fixed.get("reviewer"):
        return f"a run keeps its reviewer once its review stage fixed it ({fixed.get('reviewer')!r} → {named!r}); start a new run id"
    left = fixed.get("coverage_migration") or {}
    from_before = left.get("from") == now.get("coverage") and left.get("to") == fixed.get("coverage")
    if fixed.get("coverage") != now.get("coverage") and not from_before:
        return f"the run's review configuration is fixed for its life (coverage: {fixed.get('coverage')!r} → {now.get('coverage')!r}); start a new run id"
    lowered = sorted(k for k in DEFAULT_LIMITS if isinstance(now.get(k), int) and isinstance(fixed.get(k), int) and now[k] < fixed[k])
    if lowered:
        return ("a review limit of the run is raised, never lowered below the one its first stage fixed (" + ", ".join(f"review_{k}: {fixed[k]} → {now[k]}" for k in lowered)
                + ")")
    return None


def _stage(run) -> dict | None:
    from ..store import stages
    d = getattr(run, "dir", None)
    try:
        return stages.active_stage(d) if d is not None else None
    except (OSError, jsonl.DataIntegrityError):
        return None


def stage_required(stage: dict | None) -> bool:
    return bool(stage) and (stage.get("acceptance_policy") or {}).get("review") == "required"


def required(run) -> bool:
    """Whether the run's active stage requires the review for acceptance."""
    return stage_required(_stage(run))


def config(run) -> dict:
    """The run's review configuration as its active stage holds it (the coverage and limits its first
    stage fixed, the reviewer its first review entry fixed, or None before), each limit (`DEFAULT_LIMITS`) at
    the value an operator's launch last set for it, as the run's record of limit changes holds it
    (`loop.record_limit_changes`), never below the fixed one. A record that cannot be read raises
    nothing."""
    from ..loop import LIMIT_CHANGES_FILE
    cfg = dict(((_stage(run) or {}).get("acceptance_policy") or {}).get("review_config") or {})
    d = getattr(run, "dir", None)
    try:
        rows = jsonl.read_strict(Path(d) / LIMIT_CHANGES_FILE) if d is not None else []
    except jsonl.DataIntegrityError:
        rows = []
    last = {r.get("option"): r.get("to") for r in rows if isinstance(r, dict)}
    for k in DEFAULT_LIMITS:
        v = last.get(f"review_{k}")
        if isinstance(cfg.get(k), int) and isinstance(v, int) and not isinstance(v, bool) and v > cfg[k]:
            cfg[k] = v
    return cfg


def reviewer_refusal_of(cfg: dict, ontology=None, *, model: str | None, aliases: dict | None = None) -> str | None:
    """Why the reviewer a review configuration fixed cannot be used now on the run's reviewer model
    `model` under the run's model aliases `aliases`: none named, not registered, or another
    implementation than the one fixed (its digest on `model` is not the one fixed: a changed source,
    constant or model)."""
    name = cfg.get("reviewer")
    if not name:
        return "the run's reviewer is not fixed yet: it is fixed when the run first enters its review stage"
    if name not in IMPLEMENTATIONS:
        return f"the run's reviewer `{name}` is not registered in this harness"
    if implementation_digest(name, model=model, aliases=aliases) != cfg.get("implementation"):
        return (f"the registered reviewer `{name}` on the reviewer model {model!r} is another implementation than the run fixed: a run "
                "keeps its reviewer, and its model, for its life")
    if is_test_only(name) != bool(cfg.get("test_only")):
        return f"the reviewer `{name}` is {'a test stand-in' if is_test_only(name) else 'a production reviewer'}, and the run fixed the other"
    return own_refusal(name, ontology, model=model, aliases=aliases)


def run_model(run) -> str | None:
    """The run's reviewer model (`--reviewer_model`), which the reviewer is built on."""
    return getattr(getattr(run, "opts", None), "reviewer_model", None)


def run_aliases(run) -> dict:
    """The run's model aliases (`session.model_aliases`), under which the reviewer names its model."""
    from ..agents.session import model_aliases
    o = getattr(run, "opts", None)
    return model_aliases(o) if o is not None else {}


def reviewer_refusal(run) -> str | None:
    return reviewer_refusal_of(config(run), getattr(getattr(run, "opts", None), "ontology", None), model=run_model(run),
                               aliases=run_aliases(run))


def reviewer_for(run):
    why = reviewer_refusal(run)
    if why:
        raise ReviewerUnavailable(why, executed=False)
    return IMPLEMENTATIONS[config(run)["reviewer"]](run_model(run), run_aliases(run))


def usage_file(run_or_dir) -> Path:
    """The run's usage file, which holds the send gate of every role (`budget`)."""
    return Path(run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir) / "usage.jsonl"


def run_stops(run_or_dir) -> list[dict]:
    """The run's stops no acknowledgement confirms, from its usage file."""
    from ..store import budget
    return budget.open_stops(jsonl.read_strict(usage_file(run_or_dir)))


def stop_run(run, law: str, why: str, reason: str = "wrong_model", **fields) -> dict:
    """Stop every real send of the run (a stop row in its usage file, under the run's usage lock,
    `budget.write_stop`); returns the row. `reason` is one of the budget's stop reasons."""
    from ..store import budget
    return budget.write_stop(usage_file(run), reason, why, law=law, **fields)


def infra_file(run_or_dir) -> Path:
    return Path(run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir) / INFRA_FILE


def infra_events(run_or_dir, law: str) -> list[dict]:
    """The law's rows of the run's infrastructure log."""
    return [r for r in jsonl.read_strict(infra_file(run_or_dir)) if r.get("law") == law]


def note_infra(run, law: str, cause: str, detail: str, where: dict) -> int:
    """Record one infrastructure failure of the law's review that no call records (`cause`: the
    renderer's code, the state of a candidate's call that did not run, or `invalid_answer` for a
    candidate's re-check answer that failed validation), in the run's append-only
    log, written at once and never rolled back; returns the law's count now (`infra_failures`)."""
    f = infra_file(run)
    f.parent.mkdir(parents=True, exist_ok=True)
    jsonl.append_atomic(f, {"law": law, "cause": cause, "detail": str(detail)[:300], "where": where,
                            "iteration": getattr(run, "iteration", None), "at": _now()})
    return infra_failures(run, law)


def infra_failures(run, law: str) -> int:
    """The law's infrastructure count: `review_states`' `infra_failures` (calls of the review stage
    not executed or of unknown outcome, stored answers lost) plus its rows of the infrastructure log."""
    st = (getattr(run, "review_states", None) or {}).get(law) or {}
    return int(st.get("infra_failures", 0)) + len(infra_events(run, law))


def roots_of(view, ledger, law: str) -> list[str]:
    """A law's roots: the nodes of its plan that are not permissions."""
    nodes = view.all_nodes()
    return sorted(i for i in ledger.entries[law].nodes if not (nodes.get(i) or {}).get("permission"))


def check_key(view, reading, law: str, plan: list[str], roots: list[str], act_id: str | None, impl_check: str | None, base: dict,
              kind: str = "check") -> str:
    """The inputs a law's check (or exemption) depends on (see the module's description)."""
    from .integrate import context_version, library_digest
    from ..loop import plan_closure
    closure = plan_closure(view, list(plan))
    nodes = view.all_nodes()

    def ctx(i: str) -> str | None:
        try:
            return context_version(view, "node", i, reading, base)
        except (KeyError, ValueError, OSError):
            return None
    sets = library_digest(view, set(plan)) if any((nodes.get(i) or {}).get("rule_sets") for i in closure) else None
    out = {"kind": kind, "active": act_id, "roots": sorted(roots), "plan": sorted(plan), "contexts": {i: ctx(i) for i in closure},
           "rule_sets": sets, "check": impl_check}
    readings = readings_digest(view, law, closure) if kind == "check" else None
    if readings is not None:                    # a law no entry applies to keeps the key it had without the record
        out["operator_readings"] = readings
    return _sha(out)[:32]


def readings_digest(view, law: str, closure) -> str | None:
    """The digest of the operator's effective readings entries on the laws a review of `law` may show:
    the law and every law a node of its plan closure states (`law_refs`); None when none applies."""
    from ..model import operator_readings as orr
    nodes = view.all_nodes()
    laws = {law} | {str(l) for i in closure for l in ((nodes.get(i) or {}).get("law_refs") or [])}
    entries = orr.for_laws(orr.current(), laws)
    return orr.digest(orr.Record(None, tuple(entries), True)) if entries else None


def row_sha(row: dict) -> str:
    return _sha(row)


def read_rows(f: Path) -> dict[str, dict]:
    """The review rows of an evidence file, by digest: only `schema` review_spec/1 and `source`
    behaviour_property; any other row is not review evidence."""
    try:
        rows = jsonl.read_strict(f)
    except FileNotFoundError:
        return {}
    return {row_sha(r): r for r in rows if isinstance(r, dict) and r.get("schema") == SCHEMA and r.get("source") == SOURCE}


def evidence_file(run) -> Path:
    return Path(getattr(run, "review_evidence_file", None) or (run.dir / EVIDENCE_FILE))


def _row(law: str, kind: str, where: dict, stage_id, cred: str = "production", **fields) -> dict:
    return {"schema": SCHEMA, "source": SOURCE, "credential": cred, "kind": kind, "law": law, "stage_id": stage_id, "where": where,
            **fields, "at": _now()}


def exempt_row(view, reading, ledger, law: str, base: dict, where: dict, stage_id, impl: dict) -> dict:
    """The exemption of a permission-only law: every node of its plan a permission, generated, and
    every segment's text in the law's text; keyed on its closure, with no reviewer call."""
    from ..model import corpus
    plan = list(ledger.entries[law].nodes)
    nodes = view.all_nodes()
    text = next((l.text for l in corpus.load_laws(view.opts.laws) if l.id == law), "") if Path(view.opts.laws).exists() else ""
    flat = " ".join(text.split())
    bad = [] if plan else ["the plan is empty"]
    bad += [i for i in plan if not (nodes.get(i) or {}).get("permission")]
    bad += [f"{i}: segment `{s.get('id')}` not in the law's text" for i in plan for s in (nodes.get(i) or {}).get("segmentation", [])
            if s.get("text") and " ".join(str(s["text"]).split()) not in flat]
    disp = "not_applicable_permission" if not bad else "spec_incomplete"
    return _row(law, "exempt", where, stage_id, credential(config(view)), roots=[], plan=sorted(plan),
                check_key=check_key(view, reading, law, plan, [], None, impl["spec"], base, kind="exempt"),
                impl=impl, disposition=disp, holes=[], findings=[], problems=[], why="; ".join(bad[:3]))


# -- the exemption of a law without checkable behaviour: a basis on the words, a credential on the rules --

def law_text(view, law: str) -> str:
    from ..model import corpus
    return next((l.text for l in corpus.load_laws(view.opts.laws) if l.id == law), "") if Path(view.opts.laws).exists() else ""


def emit(f: Path, states: dict, law: str, row: dict) -> None:
    """Write a row (its new basis first, when it has one) and point the law's state at them."""
    basis = row.pop("_basis", None)
    if basis is not None:
        jsonl.append_atomic(f, basis)
        states.setdefault(law, {})["basis"] = {"row": row_sha(basis), "basis_key": basis["basis_key"]}
    jsonl.append_atomic(f, row)
    publish(states, law, row)


def publish(states: dict, law: str, row: dict) -> None:
    """The law's pointers to a new row: its last row always, its certificate only when the row's
    disposition certifies, else none."""
    st = states.setdefault(law, {})
    ptr = {"row": row_sha(row), "check_key": row["check_key"], "disposition": row["disposition"], "holes": row.get("holes", []),
           "where": row["where"]}
    st["last"] = ptr
    if row["disposition"] in CERTIFIED:
        st["certificate"] = ptr
    else:
        st.pop("certificate", None)


# -- status --------------------------------------------------------------------------------------------

def own_status(run, ledger, law: str, base: dict | None = None, reading=None, rows: dict | None = None) -> dict:
    """A law's own review on `run` (the run, or a candidate's view with its library in force): `class`
    is its last row's disposition, or `not_run` (no committed pointer, or one naming no row), `stale`
    (its plan or its key differ from now, or its implementation is not the run's), `damaged` (a
    carried row whose origin row is gone) or `unavailable` (the reviewer cannot be used); `ok` when
    that row is its certificate."""
    from ..model.reading import Reading
    from ..loop import context_base, semantic_inputs
    st = (getattr(run, "review_states", None) or {}).get(law) or {}
    ptr = st.get("last")
    out = lambda cls, why, **k: {"ok": False, "class": cls, "why": why, **k}
    if not ptr:
        return out("not_run", "no committed review")
    rows = rows if rows is not None else read_rows(evidence_file(run))
    row = rows.get(ptr.get("row"))
    if row is None or row.get("kind") not in ("review", "carried", "exempt"):
        return out("not_run", "its committed pointer names no review row")
    if row.get("copied_from"):
        return out("not_run", f"its last row was copied from `{row['copied_from']}`: the run's review carries it where the law's "
                              "review input is unchanged, else reviews the law afresh")
    if row.get("credential") != credential(config(run)):
        return out("not_run", f"its row carries the {row.get('credential')!r} credential, which this run does not accept")
    e = ledger.entries.get(law)
    if e is None or sorted(e.nodes) != row.get("plan"):
        return out("stale", "the law's plan is not the one reviewed", row=row)
    if row["kind"] == "carried" and (rows.get(row.get("carries")) or {}).get("kind") != "review":
        return out("damaged", "the review row it carries is not in the evidence", row=row)
    why = reviewer_refusal(run)
    if why:
        return out("unavailable", why, row=row)
    impl = implementation_digest(config(run).get("reviewer"), model=run_model(run), aliases=run_aliases(run))
    if row.get("impl") != impl:
        return out("stale", "the reviewer's implementation is not the one the row was made with", row=row)
    base = base or context_base(run.opts, semantic_inputs(run.opts))
    reading = reading or Reading(run.reading_file)
    key = check_key(run, reading, law, list(e.nodes), row.get("roots") or [], None, impl["spec"], base,
                    kind="exempt" if row["kind"] == "exempt" else "check")
    if key != row.get("check_key"):
        return out("stale", "what the review depends on changed since (a rule, a concept, a reading, a composed node)", row=row)
    cert = (st.get("certificate") or {}).get("row") == ptr["row"] and row["disposition"] in CERTIFIED
    return {"ok": cert, "class": row["disposition"], "why": row.get("why", ""), "row": row}


def readers(run, ledger, law: str) -> list[str]:
    """The laws whose plan reaches a node of `law` (none of them permission-only)."""
    from ..loop import permission_only, plan_closure
    mine = set(ledger.entries[law].nodes)
    return sorted(l for l, e in ledger.entries.items() if l != law and e.nodes and not permission_only(run, l, ledger)
                  and mine & set(plan_closure(run, list(e.nodes))))


#: The credentials that say a law has nothing to review, never that something was reviewed.
EXEMPTIONS = ("not_applicable_permission",)


def status(run, ledger, law: str, base: dict | None = None, reading=None) -> dict:
    """Whether the review allows `law` to be accepted: `ok` when it and every law its nodes reach hold
    a current credential (a reached law whose credential is stale, an exemption's included, holds it);
    `strict` when its own is `spec_clear` and no reached law is `spec_conditional`; `inherited_from`, the
    reached laws whose credential is `spec_conditional` (a condition carried to this law). A reached
    exemption (`EXEMPTIONS`) carries no condition: the law's own review renders the exempt law's rules
    in its closure and keys on them. It is listed in `exemption_dependencies` (its type, its
    law, its current credential), and is never counted as strictly reviewed: `strict` speaks of this
    law's own check only."""
    from ..loop import reached_laws
    if not required(run):
        return {"ok": True, "class": "not_required", "strict": False, "inherited_from": [], "exemption_dependencies": []}
    if law not in ledger.entries:
        return {"ok": False, "class": "not_run", "strict": False, "inherited_from": [], "exemption_dependencies": [], "why": "not in the ledger"}
    rows = read_rows(evidence_file(run))
    own = own_status(run, ledger, law, base, reading, rows)
    if not own["ok"]:
        return {**own, "strict": False, "inherited_from": [], "exemption_dependencies": []}
    inherited, exempt = [], []
    for dep in sorted(reached_laws(run, ledger, law)):
        s = own_status(run, ledger, dep, base, reading, rows)
        if not s["ok"]:
            return {"ok": False, "class": "dependency_unreviewed", "strict": False, "inherited_from": [], "exemption_dependencies": [],
                    "waits": dep, "why": f"`{dep}`, which it reaches, holds no current review credential ({s['class']}: {s.get('why', '')[:160]})"}
        if s["class"] == "spec_conditional":
            inherited.append(dep)
        elif s["class"] in EXEMPTIONS:
            exempt.append({"type": s["class"], "law": dep, "credential": row_sha(s["row"]), "check_key": s["row"].get("check_key")})
    return {"ok": True, "class": own["class"], "strict": own["class"] == "spec_clear" and not inherited, "inherited_from": inherited,
            "exemption_dependencies": exempt}


def ready(run, ledger, law: str) -> bool:
    """Whether the review lets `law` be label-checked or accepted (always, without `review: required`)."""
    return not required(run) or status(run, ledger, law)["ok"]


def revoke_unreviewed(run, ledger, to_user: list[str]) -> list[str]:
    """Every accepted law the review no longer allows loses its acceptance (`revoke_law`)."""
    from ..loop import revoke_law
    if not required(run):
        return []
    out = []
    for law, e in sorted(ledger.entries.items()):
        if e.state == "accepted":
            s = status(run, ledger, law)
            if not s["ok"]:
                reason = f"acceptance revoked: its review no longer allows it ({s['class']}: {s.get('why', '')})"
                revoke_law(run, ledger, law, reason, [[law, "review", s["class"]]])
                to_user.append(f"`{law}`: {reason}")
                out.append(law)
    return out


def gate_route(view, routed, said: list[str]) -> list[str]:
    """In a candidate's route (its view with its library in force, its staged pointers): every law
    the route leaves accepted that the review does not allow is left planned before anything is
    published, its label state `awaiting_review`. Returns those laws."""
    if not required(view):
        return []
    out = []
    for law, e in sorted(routed.entries.items()):
        if e.state != "accepted":
            continue
        s = status(view, routed, law)
        if not s["ok"]:
            e.state = "planned"
            st = dict(view.label_states.get(law) or {})
            st.update(state="awaiting_review", review=s["class"])
            view.label_states[law] = st
            said.append(f"`{law}`: not accepted — its review does not allow it ({s['class']})")
            out.append(law)
    return out


def propagate(run, ledger) -> dict[str, list[str]]:
    """The review condition of every accepted law that reaches an `spec_conditional` law
    (`review_states[law]["review_condition"]`), recomputed so it holds exactly while it does. (On a
    merge with the parameter condition this is its second kind, in the same propagation.)"""
    out = {}
    if not required(run):
        return out
    for law, e in ledger.entries.items():
        st = run.review_states.get(law)
        if e.state != "accepted":
            if st and "review_condition" in st:
                st.pop("review_condition")
            continue
        s = status(run, ledger, law)
        if s.get("inherited_from"):
            run.review_states.setdefault(law, {})["review_condition"] = {"inherited_from": s["inherited_from"]}
            out[law] = s["inherited_from"]
        elif st and "review_condition" in st:
            st.pop("review_condition")
    return out


# -- work and routing -------------------------------------------------------------------------------

def _generated(run, ledger, law: str, av) -> bool:
    from ..loop import own_generated, reached_laws
    return own_generated(run, ledger, law, av) and all(own_generated(run, ledger, l, av) for l in reached_laws(run, ledger, law))


def candidates(run, ledger, permissions: bool = False) -> list[str]:
    """The planned laws in the stage's scope whose generation is complete (theirs and of every law
    they reach): the laws a review can judge (the permission-only ones with `permissions`, else the others)."""
    from ..loop import in_scope, label_scope, permission_only
    from ..store.state import Availability
    av = Availability(run, entries=ledger.entries)
    scope = label_scope(run)
    return sorted(e.law for e in ledger.entries.values() if e.state == "planned" and in_scope(scope, e.law)
                  and permission_only(run, e.law, ledger) == permissions and _generated(run, ledger, e.law, av))


def unknown_ops(run, law: str) -> list[str]:
    """The operations of `law` whose outcome is not known (`UNRESOLVED`): the operator reconciles each."""
    return sorted(op for op, o in read_ops(run).items() if o.get("law") == law and o.get("state") in UNRESOLVED)


def hold_reason(run, law: str, s: dict, run_wide: bool = True) -> str | None:
    """Why a law's review waits for the operator, or None while the review can still move it. With
    `run_wide` False the run's open stops are left out: they pause every send of the run and are
    cleared by the operator's acknowledgement, never held law by law."""
    st = (run.review_states or {}).get(law) or {}
    cfg = config(run)
    stops = run_stops(run) if run_wide else []
    if stops:
        return ("the reviewer's calls are stopped for the whole run until the operator acknowledges each open stop: "
                + "; ".join(f"`{x['stop']}` ({x.get('reason')}: {str(x.get('why', ''))[:200]})" for x in stops))
    open_ = unknown_ops(run, law)
    if open_ or st.get("pending_call"):
        return (f"{UNKNOWN_HOLD} ({', '.join(open_) or st['pending_call'].get('workdir')}): reconcile it; "
                "it is never sent again")
    n = infra_failures(run, law)
    if n > cfg.get("infra_attempts", 1):
        return (f"the reviewer did not run {n} time(s): its retries are spent "
                f"(limit {cfg.get('infra_attempts')} beyond the first)")
    cls = s["class"]
    if cls == "spec_failed" and int(st.get("property_failures", 0)) >= cfg.get("property_attempts", 1):
        return (f"its review failed {st.get('property_failures')} time(s) (limit {cfg.get('property_attempts')}): "
                f"{str(s.get('why', ''))[:200]}")
    if cls in ("spec_incomplete", "damaged", "unavailable"):
        return f"its review needs your decision ({cls}): {str(s.get('why', ''))[:240]}"
    return None


def work(run, ledger) -> dict[str, list[str]]:
    """The review work: `review` (a law of the review stage with no current row, a failed review
    with attempts left, or a law the operator asked to be reviewed again, `rereview`), `exempt` (a permission-only law with no current exemption) and `repair` (a
    finding the labels stage has a repair to make for now, `label_repair.awaiting`; before the run's
    training-data table is written, which the labels stage's first launch does before it routes, every
    law of the review whose own review stands on findings and is not held: the labels stage's work, for
    the report and the review stage's hand-over)."""
    from . import label_repair, training_data
    out = {"review": [], "exempt": [], "repair": []}
    if not required(run):
        return out
    findings = []
    for law in candidates(run, ledger):
        s = own_status(run, ledger, law)
        if hold_reason(run, law, s):
            continue
        if s["class"] in ("not_run", "stale", "spec_failed") or ((run.review_states or {}).get(law) or {}).get("rereview"):
            out["review"].append(law)
        elif s["class"] == "spec_finding":
            findings.append(law)
    out["repair"] = ([law for law in label_repair.awaiting(run, ledger) if own_status(run, ledger, law)["class"] == "spec_finding"]
                     if training_data.written(run.dir) else findings)
    out["exempt"] = [law for law in candidates(run, ledger, permissions=True)
                     if own_status(run, ledger, law)["class"] in ("not_run", "stale")]
    return out


def route_holds(run, ledger, to_user: list[str]) -> list[str]:
    """Each law whose review waits for the operator on its own account (`hold_reason` without the
    run's stops, which pause the whole run until acknowledged) is blocked on its decision token, the
    reason kept in its review state (`held`), with the calls of unknown outcome that hold it when
    those are the reason (`held_calls`, which `release_reconciled` releases once they are reconciled).
    Returns the laws blocked."""
    if not required(run):
        return []
    out = []
    for law in candidates(run, ledger) + candidates(run, ledger, permissions=True):
        why = hold_reason(run, law, own_status(run, ledger, law), run_wide=False)
        if why:
            ledger.block(law, [f"decision:{law}"], [f"review: {why}"])
            st = run.review_states.setdefault(law, {})
            st["held"] = why
            calls = unknown_ops(run, law)
            if calls:
                st["held_calls"] = calls
            else:
                st.pop("held_calls", None)
            to_user.append(f"`{law}`: held for you — {why}")
            out.append(law)
    return out


def held_calls(st: dict, law: str, ops: dict[str, dict]) -> list[str]:
    """The review calls of unknown outcome a law's hold (`route_holds`) was set for: its `held_calls`,
    or, for a hold recorded without them, the law's operations its reason names when that reason is
    the unknown-call one (`UNKNOWN_HOLD`). Empty for a hold of any other kind."""
    if st.get("held_calls"):
        return list(st["held_calls"])
    why = str(st.get("held") or "")
    if not why.startswith(f"{UNKNOWN_HOLD} (") or "): reconcile it" not in why:
        return []
    named = set(why[len(UNKNOWN_HOLD) + 2:why.index("): reconcile it")].split(", "))
    return sorted(op for op, o in ops.items() if o.get("law") == law and op in named)


def release_reconciled(run, ledger, to_user: list[str]) -> list[str]:
    """Each law `route_holds` blocked for review calls of unknown outcome (`held_calls`), and for
    nothing else (its ledger entry blocked on its own decision token alone, with that hold's reason
    alone), whose calls the operator has all reconciled (`review_decide reconcile`) and whose review no
    longer waits for the operator (`hold_reason` without the run's stops is None) goes back to
    `planned` (`Ledger.lift`): its plan, attempts and repair counts kept, nothing re-planned or
    charged. A label repair it holds active is taken up again from its own record, as one whose part
    did not run is: a reconciled slot is never sent again, and its re-check asks the slot's numbered
    successor (`RECHECK_ENDED`); what the reconcile recorded (an adopted answer, or a failure counted
    on the law's review) stands. Every other hold is left as it is. Returns the laws released."""
    if not required(run):
        return []
    out = []
    ops = read_ops(run)
    for law, st in sorted((run.review_states or {}).items()):
        calls, e = held_calls(st, law, ops), ledger.entries.get(law)
        if not calls or e is None or e.state != "blocked" or e.reasons != [f"review: {st.get('held')}"]:
            continue
        if unknown_ops(run, law) or st.get("pending_call") or hold_reason(run, law, own_status(run, ledger, law), run_wide=False):
            continue
        settled = ", ".join(f"{op} {(ops.get(op) or {}).get('state', 'unknown')}" for op in calls)
        if not ledger.lift(law, [f"review: its call(s) of unknown outcome were reconciled ({settled}): released"]):
            continue
        st.pop("held", None)
        st.pop("held_calls", None)
        repair = ((run.label_states or {}).get(law) or {}).get("active")
        to_user.append(f"`{law}`: released — the review call(s) that held it were reconciled ({settled}); back to planned with its "
                       "plan, attempts and repair counts kept, nothing re-planned or charged"
                       + (f"; its active label repair ({repair.get('dir')}) is taken up again" if repair else ""))
        out.append(law)
    return out


# -- the review stage -------------------------------------------------------------------------------

def _where(run, txn) -> tuple[dict, str | None]:
    sid = (_stage(run) or {}).get("stage_id")
    return ({"candidate": txn.id} if txn is not None else {"stage": sid}), sid


def _on(run, txn):
    """(records, reading, context manager) the check runs on: a read-only candidate's when given."""
    import contextlib
    from ..model.reading import Reading
    if txn is None:
        return run, Reading(run.reading_file), contextlib.nullcontext()
    return txn.view, txn.reading, txn.inside()


# -- operations: one persistent identity per call ------------------------------------------------------

def operations_files(run_or_dir, copied: bool = True) -> list[Path]:
    """The run's operations logs: the one its subset entry copied, when it has one and `copied`, then its
    own in iteration order."""
    d = Path(run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir)
    mine = [d / COPIED_DIR / OPERATIONS_FILE] if copied and (d / COPIED_DIR / OPERATIONS_FILE).is_file() else []
    return mine + sorted(d.glob(f"iter-*/{OPERATIONS_FILE}"))


def copied_only(st: dict | None) -> bool:
    """Whether a law's review state holds nothing but the pointers a subset run's entry copied (each
    marked `copied_from`): nothing of the run's own review."""
    return bool(st) and set(st) <= {"last", "certificate"} and all(isinstance(st[k], dict) and st[k].get("copied_from") for k in st)


def operations_file(run) -> Path:
    """The operations log a new event of `run` is appended to: its current iteration's."""
    return Path(run.iter) / OPERATIONS_FILE


def op_id(initiator: str, law: str, sample: int = 0) -> str:
    """An operation's id: what initiated it, the law it reviews and the sample."""
    return f"{initiator}|{law}|s{sample}"


def read_ops(run_or_dir) -> dict[str, dict]:
    """The operations of the run by id: the fields bound when it was opened, and its last outcome
    (`state`: `pending` until one is recorded). A missing file holds none."""
    rows = [r for f in operations_files(run_or_dir) for r in jsonl.read_strict(f)]
    out: dict[str, dict] = {}
    for r in rows:
        op = r.get("op")
        if not op:
            continue
        if r.get("event") == "open":
            out.setdefault(op, {**{k: v for k, v in r.items() if k != "event"}, "state": "pending"})
        elif op in out:
            out[op].update({k: v for k, v in r.items() if k not in ("event", "op", "law", "request_sha", "spec_input_key", "call_dir")})
    return out


def _op_event(run, op: str, event: str, **fields) -> None:
    f = operations_file(run)
    f.parent.mkdir(parents=True, exist_ok=True)
    jsonl.append_atomic(f, {"op": op, "event": event, **fields, "at": _now()})


def _call_dir(run, law: str, op: str) -> Path:
    return Path(run.iter) / CALLS_DIR / re.sub(r"[^A-Za-z0-9._-]", "_", op)


def _keep_request(d: Path, rendered) -> None:
    """The rendered request's rules block and context, kept in the call's directory before it is sent."""
    d.mkdir(parents=True, exist_ok=True)
    jsonl.write_atomic(d / CONTEXT_FILE, json.dumps(getattr(rendered, "context", None) or {}, ensure_ascii=False, sort_keys=True))
    rules = getattr(rendered, "rules", "") or ""
    if rules:
        jsonl.write_atomic(d / RULES_FILE, rules)


#: The fields of a judged row that point at its call's kept evidence; a carried row keeps them.
EVIDENCE_FIELDS = ("call_dir", "response_path", "rendered_rules", "spec_context")
#: The other fields a carried row keeps of the row it carries: the samples of its review (`samples`), the
#: first answer's count of substantive assessments (`assessed`), and the rules block and context the law's
#: rules were last rendered with (`current_rules`, `current_context`: a re-check's, else the review's own), and
#: the findings re-checks resolved (`resolved_findings`).
CARRIED_FIELDS = ("samples", "assessed", "current_rules", "current_context", "resolved_findings")


def call_files(run, op: str) -> dict:
    """The kept evidence of the operation `op`, as paths relative to the run: its call directory and
    response (`call_dir`, `response_path`), and its rules block and context (the row's `rendered_rules`
    and `spec_context`), each only when its file exists."""
    o = read_ops(run).get(op) or {}
    rel = o.get("call_dir")
    if not rel:
        return {}
    out = {"call_dir": rel}
    if o.get("response_path") and (Path(run.dir) / o["response_path"]).is_file():
        out["response_path"] = o["response_path"]
    for k, name in (("rendered_rules", RULES_FILE), ("spec_context", CONTEXT_FILE)):
        if (Path(run.dir) / rel / name).is_file():
            out[k] = str(Path(rel) / name)
    return out


def spec_input_key(rendered, reviewer, impl: str, base: dict) -> str:
    """What one call is asked on: the digest of the request's whole text (the rendered prompt sent as
    it is), the model (the name the run records the reviewer's model as, its `identity`, else the name
    its requests name, its `model`), the effort, the output bound, the implementation digest
    (`review_spec.digest`: the prompt, the schema, the renderer, the checks and the reviewer's constants),
    Core and the ontology."""
    model = getattr(reviewer, "identity", None) or getattr(reviewer, "model", None)
    return _sha({"request": rendered.request_sha, "model": model, "effort": getattr(reviewer, "effort", None),
                 "max_output_tokens": getattr(reviewer, "max_output_tokens", None), "impl": impl, "core": base.get("core"),
                 "ontology": base.get("ontology")})[:32]


#: What an outcome says of its cost beside `cost_usd`, recorded with the operation's outcome when given: where
#: the settled cost comes from (`cost_source`: `provider_usage`, or `reservation` when the charge could not be
#: priced) and the price tier of a cost priced from usage (`tier`).
COST_FIELDS = ("cost_source", "tier")


def call(run, reviewer, law: str, rendered, key: str, op: str, send: bool = True) -> tuple[str, object | None]:
    """The outcome of the operation `op` asked on `rendered` (input key `key`): `answered` with its
    outcome (a stored answer is adopted, never asked again), `held` (an earlier outcome not known:
    the operator reconciles it), `failed` (an answered slot was bound to another input: recorded
    failed, never resent), `lost` (its stored answer is gone or changed), or the state the slot already
    ended in (`not_executed` or `rejected`, whatever its input: it never ran; `wrong_model`, `failed`).
    `rejected` is a request the API rejected as such with nothing executed; a rejection whose
    execution is not known stays `unknown`. A slot not opened yet is opened and sent (with `send`):
    bound before anything is sent, its outcome recorded after, with its cost fields (`COST_FIELDS`). An
    answer settled at its reservation because its charge could not be priced is `answered` like any
    other (its validity does not rest on its cost) and is judged and adopted; the `unpriced` stop its
    settlement wrote refuses every later send of the run until the operator acknowledges it. A call the
    transport refused before sending (`session.CallRefused`) is
    `not_executed`: an infrastructure failure, never a finding or a hole. A budget pause (`RunPaused`)
    is raised after the slot is recorded not executed."""
    from ..store.budget import RunPaused
    have = read_ops(run).get(op)
    if have is not None:
        if have["state"] in UNRESOLVED:
            return "held", None
        if have["state"] in UNSENT:                     # it never ran: nothing to adopt or fail; a new slot is the caller's
            return have["state"], None
        if have.get("request_sha") != rendered.request_sha or have.get("spec_input_key") != key:
            if have["state"] != "failed":
                _op_event(run, op, "outcome", state="failed", why="asked again on another input: never resent under its id",
                          was=have["state"])
                return "failed", None
            return "failed", None
        if have["state"] != "answered":
            return have["state"], None
        got = reviewer.recover(Path(run.dir) / have["call_dir"], run.opts)
        if got is None or getattr(got, "state", None) != "answered" or getattr(got, "response_sha", None) != have.get("response_sha"):
            return "lost", None
        return "answered", got
    if not send:
        return "none", None
    d = _call_dir(run, law, op)
    from ..store import budget
    label = f"{run.opts.run_id}{getattr(reviewer, 'label_role', budget.ROLE_BEHAVIOUR_REVIEW)}{law}:{op}"
    _keep_request(d, rendered)
    _op_event(run, op, "open", law=law, request_sha=rendered.request_sha, spec_input_key=key, call_dir=str(d.relative_to(run.dir)),
              label=label)
    from ..agents import session
    refused = getattr(session, "CallRefused", None)
    try:
        got = reviewer.send(run, rendered, d, label, stop_fields={"law": law, "op": op})
    except RunPaused as e:
        _op_event(run, op, "outcome", state="not_executed", why=f"refused before sending: {str(e)[:300]}")
        raise
    except ReviewerUnavailable as e:
        state = "not_executed" if e.executed is False else "unknown"
        _op_event(run, op, "outcome", state=state, why=str(e)[:300])
        return state, None
    except Exception as e:
        if refused is None or not isinstance(e, refused):
            raise
        _op_event(run, op, "outcome", state="not_executed", why=f"refused before sending: {str(e)[:300]}")
        return "not_executed", None
    state = getattr(got, "state", None)
    if state not in ("answered", "not_executed", "unknown", "wrong_model"):
        state = "unknown"
    if getattr(got, "rejected", False) and state == "not_executed":   # the API rejected the request as such, nothing executed
        state = "rejected"
    resp = getattr(got, "response_path", None)
    _op_event(run, op, "outcome", state=state, served_model=getattr(got, "served_model", None), cost_usd=getattr(got, "cost_usd", None),
              response_path=str(Path(resp).resolve().relative_to(Path(run.dir).resolve())) if resp and Path(resp).resolve().is_relative_to(
                  Path(run.dir).resolve()) else resp,
              response_sha=getattr(got, "response_sha", None), usage_request=getattr(got, "usage_request", None),
              invalid=bool(getattr(got, "invalid", False)), detail=str(getattr(got, "detail", "") or "")[:300],
              **{k: getattr(got, k) for k in COST_FIELDS if getattr(got, k, None) is not None})
    return state, got


def _s_row(view, law: str, where: dict, stage_id, plan, roots, closure, ck: str, impl: dict, policy: str, **fields) -> dict:
    return _row(law, "review", where, stage_id, credential(config(view)), roots=roots, plan=sorted(plan), closure=closure, check_key=ck,
                impl=impl, policy=policy, **{"problems": [], "findings": [], "holes": [], "why": "", **fields})


def judge_answer(reviewer, got, rendered, policy: str) -> dict:
    """The reviewer's judgment of an answered call; an answer the call itself marks invalid (its status
    not completed, or cut off) is `spec_failed`, billed and never adopted. The kept response's status is
    judged again by the reviewer's checks (a stand-in's outcome carries none: `completed`)."""
    if getattr(got, "invalid", None):
        return {"problems": [f"the call's answer is invalid: {got.invalid}"], "findings": [], "holes": [], "disposition": "spec_failed"}
    return reviewer.judge(got.text, rendered, policy, status=getattr(got, "status", "completed"))


def stop_for(run, law: str, op: str, got) -> dict:
    """The stop of the run's sends an answer from another model gives: the one its call wrote (naming
    the operation), else one written here."""
    mine = [x for x in run_stops(run) if op in (x.get("op"), x.get("call"))]
    return mine[0] if mine else stop_run(run, law, f"the answer to {op} reports the model {getattr(got, 'served_model', None)!r}",
                                         "wrong_model", call=op, op=op)


def rejection_stop(run, law: str, op: str, got) -> dict:
    """The run-wide stop of a request the API rejected as such (`api_rejected`): one stop for the run,
    the one already open for this operation when there is one; cleared only by the operator's
    acknowledgement once the configuration is fixed."""
    mine = [x for x in run_stops(run) if op in (x.get("op"), x.get("call"))]
    return mine[0] if mine else stop_run(run, law, f"the API rejected the request of {op} as such (nothing executed): "
                                                    f"{str(getattr(got, 'detail', '') or 'rejected')[:200]}", REJECTED_STOP, call=op, op=op)


def in_cluster_order(findings: list, clusters: list) -> list:
    """The findings in cluster order: each in its place, except that the first finding of a cluster
    brings the cluster's other findings right after it, in their own order. A permutation: every
    finding is kept once, whatever the clusters name."""
    keys = [f.get("key") if isinstance(f, dict) and isinstance(f.get("key"), str) else None for f in findings]
    group: dict = {}
    for c in clusters or []:
        members = [k for k in (c if isinstance(c, list) else []) if isinstance(k, str) and k in keys and k not in group]
        for k in members:
            group[k] = members
    out, done = [], set()
    for i in range(len(findings)):
        for j in [i] + sorted(keys.index(k) for k in group.get(keys[i], [])):
            if j not in done:
                done.add(j)
                out.append(findings[j])
    return out


def judged_lists(judged: dict) -> dict:
    """The lists of `JUDGED_LISTS` a judgment gives, each a list (missing: empty)."""
    return {k: list(judged.get(k) or []) for k in JUDGED_LISTS}


def _judged_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, rendered, key, op, got, judged,
                files: dict | None = None) -> dict:
    """The row of one answer's judgment: its findings (in cluster order; a finding marked a candidate,
    or any finding of an answer with problems, is kept among the candidates, never among the findings),
    its holes and disposition, and the judgment's other lists (`JUDGED_LISTS`) as given."""
    problems = list(judged.get("problems") or [])
    lists = judged_lists(judged)
    found = [f for f in (judged.get("findings") or []) if not problems and not (isinstance(f, dict) and f.get("candidate"))]
    lists["candidate_findings"] += [{**f, "candidate": True} if isinstance(f, dict) else f for f in (judged.get("findings") or [])
                                    if problems or (isinstance(f, dict) and f.get("candidate"))]
    return _s_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, spec_input_key=key, operation=op, **(files or {}),
                  request_sha=rendered.request_sha, answer_sha=getattr(got, "response_sha", None),
                  served_model=getattr(got, "served_model", None), problems=problems,
                  findings=in_cluster_order(found, lists["clusters"]), holes=list(judged.get("holes") or []), **lists,
                  assessed=int(judged.get("assessed") or 0), disposition=judged["disposition"],
                  why="; ".join(str(x) for x in problems[:3]))


def _carried_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, key, prev: dict, prev_sha: str) -> dict:
    """A row reusing the judgment of the review row `prev` carries (or `prev` itself): it names that row
    (`carries`), its operation and the original call's kept evidence (`EVIDENCE_FIELDS`), and is marked a
    reuse (`reuse`: no call, no new sample), with the judgment's findings, holes and other lists."""
    origin = prev.get("carries") or prev_sha
    return _s_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, spec_input_key=key, carries=origin,
                  operation=prev.get("operation"), request_sha=prev.get("request_sha"), answer_sha=prev.get("answer_sha"),
                  served_model=prev.get("served_model"), findings=prev.get("findings", []), holes=prev.get("holes", []),
                  **{k: prev[k] for k in JUDGED_LISTS if k in prev},
                  **{k: prev[k] for k in EVIDENCE_FIELDS + CARRIED_FIELDS if prev.get(k) is not None}, reuse=True,
                  disposition=prev["disposition"],
                  why=f"its input is unchanged: it carries row {origin[:16]}") | {"kind": "carried"}


def rereview_pending(states: dict, law: str) -> dict | None:
    """The operator's open request that the law's next review send a fresh call (`rereview`), or None."""
    return ((states or {}).get(law) or {}).get("rereview")


def consume_rereview(states: dict, law: str, row: dict) -> None:
    """A fresh review answered the operator's request: it moves to the law's history with that row."""
    st = states.setdefault(law, {})
    req = st.pop("rereview", None)
    if req is not None:
        st.setdefault("rereviews", []).append({**req, "row": row_sha(row), "operation": row.get("operation"), "done_at": _now()})


#: The renderer's refusals that are no judgment of the law: the export program did not run
#: (`export_failed`), or a permission-only law reached the renderer, whose exemption is `exempt_row`'s
#: alone (`permission_exempt`). Infrastructure: no call, no row, no attempt counted.
INFRA_RENDER = ("export_failed", "permission_exempt")


#: The libraries whose index `index_built` has built, each with the digest of the index it built.
_INDEX_BUILT: set[tuple[str, str]] = set()


def index_built() -> None:
    """Build the index of the library in force (`TrafficSpec.Index`, every accepted rule and concept the
    renderer's export imports), once per library and index text, exclusive of every other evaluation. A
    copy run registers its source's records in the index without building them, and a candidate's library
    is a copy of the production library's build: without this the export finds no object file for a
    record accepted in the source's labels stage. `ReviewerUnavailable` (nothing sent) when the build fails."""
    from ..lean import lean
    from ..store import paths
    lib = paths.LIBRARY
    idx = lib / "TrafficSpec" / "Index.lean"
    key = (str(lib.resolve()), hashlib.sha256(idx.read_bytes()).hexdigest() if idx.is_file() else "")
    if key in _INDEX_BUILT:
        return
    with lean.evaluation_lock(lib, exclusive=True):
        code, out = lean.lake_build(lib, ["TrafficSpec.Index"])
    if code != 0:
        raise ReviewerUnavailable(f"the library's index could not be built (lake build TrafficSpec.Index exited {code}: "
                                  f"{out[-300:]})", executed=False)
    _INDEX_BUILT.add(key)


def render_for(view, reading, ledger, law: str, reviewer, base: dict, earlier: dict | None = None) -> tuple[object | None, str | None]:
    """The law's rendered request on the library in force (anchored on `earlier`, the items of an
    earlier answer, when given: `earlier_for`), its index built first (`index_built`), or None with the
    code of why it is not sent (`spec_incomplete`): a render defect, an input beyond the bound, any other
    refusal of the renderer; `ReviewerUnavailable` for a refusal of `INFRA_RENDER` or an index that does
    not build."""
    if not getattr(reviewer, "test_only", False):
        index_built()
    try:
        rendered = reviewer.prepare(view, reading, ledger, law, base, **({"earlier": earlier} if earlier is not None else {}))
    except _refused_types() as e:
        code = getattr(e, "code", None) or "render_refused"
        if code in INFRA_RENDER:
            raise ReviewerUnavailable(f"the law's rules could not be rendered ({code}: {getattr(e, 'detail', '') or e})",
                                      executed=False) from e
        return None, f"{code}: {getattr(e, 'detail', '') or e}"
    if list(getattr(rendered, "defects", None) or []):
        return None, "render_defect: " + "; ".join(str(x) for x in list(rendered.defects)[:4])
    from .review_spec import size_of
    bound = getattr(reviewer, "input_bytes", None)
    if bound is None or size_of(rendered) > bound:
        return None, f"input_too_large: {size_of(rendered)} bytes, bound {bound}"
    return rendered, None


def plain_input_key(rendered, reviewer, impl: str, base: dict) -> str:
    """`spec_input_key` of the request a review not anchored on an earlier answer would send on the same
    inputs (the render's `plain_sha`; the request itself when it has none): what decides whether a
    law's input changed, so an anchored request on unchanged inputs carries the earlier row."""
    from types import SimpleNamespace
    return spec_input_key(SimpleNamespace(request_sha=getattr(rendered, "plain_sha", None) or rendered.request_sha), reviewer, impl, base)


def input_key_of(row: dict) -> str | None:
    """The input key a row's judgment was asked on, read as `plain_input_key` reads it: the row's
    `plain_input_key` (an anchored call), else its `spec_input_key`."""
    return row.get("plain_input_key") or row.get("spec_input_key")


def earlier_for(run, reviewer, row: dict | None) -> dict | None:
    """The items a re-review of a law whose committed row is `row` is asked to assess again
    (`spec_checks.earlier_items` of the row's answer on the context it was judged on, with the row's
    `answer_sha`), or None, when the reviewer offers no anchored re-review (`anchoring`), the row is no
    judged review or carried row with a credential or finding result (`CARRIED`, no problem), or its
    stored answer or kept context cannot be read back unchanged: the law is then reviewed afresh."""
    anch = getattr(reviewer, "anchoring", None)
    if not callable(anch) or not anch() or not isinstance(row, dict) or row.get("kind") not in ("review", "carried") \
            or row.get("disposition") not in CARRIED or row.get("problems") or not row.get("operation") or not row.get("answer_sha"):
        return None
    got = stored_answer(run, reviewer, read_ops(run).get(row["operation"]) or {})
    f = Path(run.dir) / str(row.get("spec_context") or "")
    if got is None or getattr(got, "response_sha", None) != row["answer_sha"] or not row.get("spec_context") or not f.is_file():
        return None
    try:
        answer, ctx = json.loads(got.text), json.loads(f.read_text(encoding="utf-8"))
    except (TypeError, ValueError):
        return None
    if not isinstance(answer, dict) or not isinstance(ctx, dict):
        return None
    from . import spec_checks
    return {**spec_checks.earlier_items(answer, ctx), "answer_sha": row["answer_sha"]}


def stored_answer(run, reviewer, o: dict):
    """The stored answer of the operation `o` (its record in the operations log), or None: a call of the
    run recovered by the reviewer (`recover`, which settles what a stopped process left); a call a subset
    run's entry copied (`copied_from`) read as kept by the reviewer's `kept`, which neither settles nor
    reads a budget (the call was settled in its own run), and None from a reviewer without one."""
    if not o.get("call_dir"):
        return None
    d = Path(run.dir) / str(o["call_dir"])
    if not o.get("copied_from"):
        return reviewer.recover(d, run.opts)
    kept = getattr(reviewer, "kept", None)
    try:
        return kept(d) if callable(kept) else None
    except (OSError, ValueError):
        return None


def carry_fits(row: dict, cfg: dict) -> bool:
    """Whether a row's judgment may be carried under the run's review configuration `cfg`, beside its
    input key: always for a row of the run's own; for a row a subset run's entry copied, only when it was
    judged under the run's coverage policy and carries the run's credential."""
    return not row.get("copied_from") or (row.get("policy") == cfg.get("coverage") and row.get("credential") == credential(cfg))


def _prev_row(states: dict, law: str, rows: dict) -> tuple[dict | None, str | None]:
    """The law's last row when its judgment may be carried, and its digest."""
    sha = ((states.get(law) or {}).get("last") or {}).get("row")
    row = rows.get(sha) if sha else None
    if row is None or row.get("kind") not in ("review", "carried") or row.get("disposition") not in CARRIED or not row.get("spec_input_key"):
        return None, None
    return row, sha


#: The fields a candidate's re-check writes into a law's row (`after_recheck`): a row holding any was judged against
#: a re-check as well as its own answers, which alone do not give its judgment again.
RECHECK_FIELDS = ("recheck", "resolved_findings", "current_rules", "current_context")
#: The dispositions of a row whose stored answers may be judged again under another implementation
#: (`recheck_stored`): a judgment a review carries, and a first answer that failed validation.
RECHECKED = CARRIED + ("spec_failed",)


def _stored_row(states: dict, law: str, rows: dict) -> tuple[dict | None, str | None]:
    """The law's last row when the stored answers it rests on may be judged again under another implementation
    (`recheck_stored`), and its digest: a `review` or `carried` row of `RECHECKED` with its input key, its
    implementation digest, its operation and answer, no field of a candidate's re-check (`RECHECK_FIELDS`), and,
    when it failed validation, its one sample (a first answer that failed is never followed by a second)."""
    sha = ((states.get(law) or {}).get("last") or {}).get("row")
    row = rows.get(sha) if sha else None
    if row is None or row.get("kind") not in ("review", "carried") or row.get("disposition") not in RECHECKED \
            or not row.get("spec_input_key") or not (row.get("impl") or {}).get("spec") or not row.get("operation") \
            or not row.get("answer_sha") or any(row.get(k) for k in RECHECK_FIELDS) \
            or (row["disposition"] == "spec_failed" and row.get("samples")):
        return None, None
    return row, sha


def request_unchanged(row: dict, rendered, reviewer, base: dict) -> bool:
    """Whether a row's input differs from today's in the reviewer's implementation digest at most: the row's request
    is today's byte for byte (`request_sha`: the law's rendering, the operator's entries shown, the prompt and the
    output schema, all of which the request holds), and its input key recomputed on today's request under the
    row's own implementation digest is its key (the same model, effort, output bound, Core and ontology)."""
    old = (row.get("impl") or {}).get("spec")
    return bool(old) and row.get("request_sha") == rendered.request_sha \
        and input_key_of(row) == plain_input_key(rendered, reviewer, old, base)


def _stored_judged(run, reviewer, op: str, answer_sha: str | None, rendered, policy: str) -> tuple | None:
    """(the stored answer of the operation `op`, its judgment by today's checks on `rendered`), or None: the
    operation holds no answer, the call marked its answer invalid, the answer cannot be read back as the one
    recorded (`answer_sha`), or today's checks fail it."""
    o = read_ops(run).get(op) or {}
    if o.get("state") != "answered" or o.get("invalid"):
        return None
    got = stored_answer(run, reviewer, o)
    if got is None or getattr(got, "state", None) != "answered" or getattr(got, "response_sha", None) != answer_sha:
        return None
    judged = judge_answer(reviewer, got, rendered, policy)
    return None if judged.get("disposition") == "spec_failed" else (got, judged)


def recheck_stored(run, ledger, law: str, reviewer, txn, base: dict, impl: str, cfg: dict, rendered, key: str, rows: dict,
                   common: tuple) -> tuple[dict | None, dict | None]:
    """The law's stored answers judged again by today's checks, with no call, when its last row (`_stored_row`) was
    made by another implementation of the reviewer than the run's (`impl`), fits the run's configuration
    (`carry_fits`), was asked on the request the law has today (`request_unchanged`) and the operator asked for no
    fresh review (`rereview`). Returns (row, None), (None, adopted) or (None, None):
    - row: every sample the row rests on is valid today and the row has the reviewer's samples (a failed first
      answer counts as a row of one sample): a `carried` row of the judgment derived again (`_judged_row`; with
      two samples, the second answer judged on its request rendered again today, anchored on the first answer's
      items, which must be the request it was asked on byte for byte, and the two combined, `two_sample_row`),
      naming the row it carries (`carries`), its operation and kept evidence, and recording the re-check
      (`rechecked`: the implementation digest the row was made under, today's, and the row's disposition);
    - adopted: a first answer that failed validation is valid today and the reviewer takes two samples:
      `{"got", "op", "judged", "slot_of", "rechecked"}`, the answer adopted as the review's first sample, its
      second asked beside `slot_of` (an id fixed by the adopted operation, so a resumed review adopts the same
      second slot);
    - (None, None) otherwise: the law is reviewed afresh."""
    prev, prev_sha = _stored_row(run.review_states, law, rows)
    if prev is None or prev["impl"]["spec"] == impl or not carry_fits(prev, cfg) or rereview_pending(run.review_states, law) \
            or not request_unchanged(prev, rendered, reviewer, base):
        return None, None
    want, failed = samples_of(reviewer), prev["disposition"] == "spec_failed"
    stored = list(prev.get("samples") or [])
    if not failed and len(stored or [None]) != want:
        return None, None
    policy = cfg["coverage"]
    first = _stored_judged(run, reviewer, prev["operation"], prev["answer_sha"], rendered, policy)
    if first is None:
        return None, None
    got, judged = first
    rechecked = {"impl_was": prev["impl"]["spec"], "impl": impl, "row": prev_sha, "disposition_was": prev["disposition"]}
    if failed and want == 2:
        return None, {"got": got, "op": prev["operation"], "judged": judged, "rechecked": rechecked,
                      "slot_of": op_id(f"stage:{common[3]}:{law}:stored-{_sha(prev['operation'])[:12]}", law)}
    if failed and want != 1:
        return None, None
    row = _judged_row(*common, rendered, key, prev["operation"], got, judged, call_files(run, prev["operation"]))
    if want == 2:
        from . import spec_checks
        s1 = stored[1]
        earlier = {**spec_checks.earlier_items(json.loads(got.text), rendered.context), "answer_sha": got.response_sha}
        view, reading, ctx = _on(run, txn)
        try:
            with ctx:
                second, _why = render_for(view, reading, ledger, law, reviewer, base, earlier)
        except (ReviewerUnavailable, OSError, KeyError, ValueError):
            return None, None
        if second is None or second.request_sha != s1.get("request_sha") \
                or plain_input_key(second, reviewer, impl, base) != spec_input_key(rendered, reviewer, impl, base):
            return None, None
        other = _stored_judged(run, reviewer, s1.get("operation"), s1.get("answer_sha"), second, policy)
        if other is None:
            return None, None
        row = two_sample_row(common[0], law, row, second, spec_input_key(second, reviewer, impl, base), s1["operation"], other[0],
                             other[1], call_files(run, s1["operation"]), policy)
    origin = prev.get("carries") or prev_sha
    return ({**row, "kind": "carried", "carries": origin, "reuse": True, "rechecked": rechecked,
             "why": f"its request is unchanged: its stored answer(s) judged again by the checks of implementation {impl[:12]} "
                    f"(made under {prev['impl']['spec'][:12]}, then {prev['disposition']}); it carries row {origin[:16]}"
                    + (f"; {row['why']}" if row.get("why") else "")}, None)


def review_law(run, ledger, law: str, reviewer, persist: Callable[[], None], to_user: list[str], txn=None) -> str:
    """Review one law on the library in force (the read-only candidate `txn` when given): rendered;
    an input unchanged since its last row carried, with no call, unless the operator asked for a fresh
    review (`rereview`); a last row of another implementation on today's request judged again from its stored
    answers (`recheck_stored`: carried, or its failed first answer adopted); else the stage's operation of the law sent once (its attempt counted and
    committed before the call), or its stored answer adopted, and, for a reviewer of two samples, a valid
    first answer followed by its second sample (`second_sample`), the row combining both; the row
    appended and its pointers committed. A request the export could not build counts in the persistent infrastructure count
    (`note_infra`); a request the API rejected stops every send of the run (`api_rejected`). Returns the
    disposition, or `stopped`, `unreconciled`, `unavailable` or `held` when nothing was judged."""
    from ..loop import context_base, plan_closure, semantic_inputs
    st = run.review_states.setdefault(law, {})
    cfg = config(run)
    if run_stops(run):
        return "stopped"
    if any(o.get("law") == law and o.get("state") in UNRESOLVED for o in read_ops(run).values()) or st.get("pending_call"):
        return "unreconciled"
    base = context_base(run.opts, semantic_inputs(run.opts))
    where, stage_id = _where(run, txn)
    impl = {"spec": str(reviewer.digest())}
    plan = list(ledger.entries[law].nodes)
    view, reading, ctx = _on(run, txn)
    try:
        with ctx:
            roots = roots_of(view, ledger, law)
            closure = plan_closure(view, plan)
            ck = check_key(view, reading, law, plan, roots, None, impl["spec"], base)
            rendered, why = render_for(view, reading, ledger, law, reviewer, base)
    except (ReviewerUnavailable, OSError, KeyError, ValueError) as e:
        n = note_infra(run, law, getattr(e.__cause__, "code", None) or getattr(e, "code", None) or type(e).__name__, str(e), where)
        persist()
        to_user.append(f"`{law}`: its review request could not be rendered ({str(e)[:240]}); nothing judged, an infrastructure "
                       f"failure ({n} of {cfg['infra_attempts']} retries beyond the first)")
        return "unavailable"
    row = None
    common = (view, law, where, stage_id, plan, roots, closure, ck, impl, cfg["coverage"])
    if rendered is None:
        row = _s_row(*common, disposition="spec_incomplete", why=why)
    else:
        key = spec_input_key(rendered, reviewer, impl["spec"], base)
        rows = read_rows(evidence_file(run))
        prev, prev_sha = _prev_row(run.review_states, law, rows)
        if prev is not None and input_key_of(prev) == key and carry_fits(prev, cfg) and not rereview_pending(run.review_states, law):
            row, adopted = _carried_row(*common, key, prev, prev_sha), None
        else:
            row, adopted = recheck_stored(run, ledger, law, reviewer, txn, base, impl["spec"], cfg, rendered, key, rows, common)
        if row is None:
            got, op = (adopted["got"], adopted["op"]) if adopted else (None, st.get("spec_op"))
            if adopted is None and op and op != (rows.get((st.get("last") or {}).get("row")) or {}).get("operation"):
                state, got = call(run, reviewer, law, rendered, key, op, send=False)      # the open attempt: its answer, never a resend
                if state == "held":
                    return "unreconciled"
                if state == "lost":                   # a stored answer gone or changed: a recovery, never a new call
                    st["infra_failures"] = int(st.get("infra_failures", 0)) + 1
                    persist()
                    to_user.append(f"`{law}`: the stored answer of {op} is missing or changed; nothing judged")
                    return "unavailable"
                if state == "failed" and not (st.get("failed_ops") or {}).get(op):
                    st.setdefault("failed_ops", {})[op] = state
                    st["property_failures"] = int(st.get("property_failures", 0)) + 1
                    persist()
                if state != "answered":
                    got = None
            if got is None:
                if int(st.get("property_failures", 0)) >= cfg["property_attempts"]:
                    return "held"
                n = int(st.get("spec_calls", 0)) + 1
                op = op_id(f"stage:{stage_id}:{law}:{n}", law)
                st.update(spec_calls=n, spec_op=op)
                persist()                             # the attempt is counted before the call: a stop never gives a free one
                state, got = call(run, reviewer, law, rendered, key, op)
                if state == "wrong_model":
                    stop = stop_for(run, law, op, got)
                    to_user.append(f"`{law}`: its review call was answered by another model; every send of the run is stopped until "
                                   f"you acknowledge stop `{stop['stop']}` (review_decide acknowledge)")
                    persist()
                    return "stopped"
                if state == "rejected":
                    stop = rejection_stop(run, law, op, got)
                    to_user.append(f"`{law}`: the API rejected its review request {op} as such (nothing executed): every send of the "
                                   f"run is stopped until you fix the configuration and acknowledge stop `{stop['stop']}` "
                                   "(review_decide acknowledge); the law is not changed and is sent again from a new slot")
                    persist()
                    return "stopped"
                if state != "answered":
                    st["infra_failures"] = int(st.get("infra_failures", 0)) + 1
                    persist()
                    to_user.append(f"`{law}`: its review call {op} " + ("was not sent" if state == "not_executed" else
                                   "has no known outcome: reconcile it, it is never sent again"))
                    return "unavailable"
            judged = adopted["judged"] if adopted else judge_answer(reviewer, got, rendered, cfg["coverage"])
            row = _judged_row(*common, rendered, key, op, got, judged, call_files(run, op))
            if row["disposition"] == "spec_failed":
                st["property_failures"] = int(st.get("property_failures", 0)) + 1
            elif samples_of(reviewer) > 1:
                state, row, said = second_sample(run, ledger, law, reviewer, txn, base, impl["spec"], cfg, row, got, rendered, op, st, where,
                                                 slot_of=adopted["slot_of"] if adopted else None)
                if row is None:
                    persist()
                    to_user.append(said)
                    return state
            if adopted:
                row["rechecked"] = adopted["rechecked"]
    emit(evidence_file(run), run.review_states, law, row)     # nothing until the pointers below are committed
    if row["kind"] != "carried":
        consume_rereview(run.review_states, law, row)
    persist()
    from .spec_checks import INCONSISTENT_HOLE
    inconsistent = sum(1 for h in row.get("holes") or [] if isinstance(h, dict) and h.get("kind") == INCONSISTENT_HOLE)
    to_user.append(f"`{law}`: review {row['disposition']}" + (f" — {row['why']}" if row.get("why") else "")
                   + (f"; {len(row['findings'])} finding(s), each a behaviour difference the spec reviewer describes, not a confirmed counterexample"
                      if row.get("findings") else "")
                   + (f"; {len(row['candidate_findings'])} candidate finding(s) of an answer that failed validation (the review is "
                      "incomplete)" if row.get("candidate_findings") else "")
                   + (f"; {len(row.get('reading_dependent') or [])} reading-dependent difference(s), listed for you by the "
                      "reading they depend on, never repaired" if row.get("reading_dependent") else "")
                   + (f"; {inconsistent} hole(s) where an open premise's other meaning gives the words' own verdict, a "
                      "contradiction inside the answer that no repair is asked to remove" if inconsistent else ""))
    if row["kind"] != "carried":
        to_user += dispute_lines(law, row)
    return row["disposition"]


def samples_of(reviewer) -> int:
    """The answers a review in the review stage takes: the implementation's `samples`, one when it names none."""
    n = getattr(reviewer, "samples", 1)
    return n if isinstance(n, int) and not isinstance(n, bool) and n >= 1 else 1


def second_op(op: str) -> str:
    """The slot of a review's second sample beside the slot `op` of its first: the same initiator and law, sample 1."""
    return (op[:-len("|s0")] if op.endswith("|s0") else op) + "|s1"


#: The ended states of a second sample's slot that hold no answer to adopt: never resent under its id, the next
#: attempt asks its first numbered successor (`fresh_slot`).
SAMPLE_ENDED = UNSENT + ("failed", "wrong_model")
#: The ended states of a candidate's re-check slot (`review_hook`) that hold no answer to adopt: never resent under
#: its id, the next call asks its first numbered successor (`fresh_slot`); a slot whose answer failed validation is
#: recorded `failed` (`invalid_recheck`).
RECHECK_ENDED = UNSENT + ("failed",)


def sample_record(k: int, row: dict) -> dict:
    """What a review row records of one of its samples: its number, operation, request, input key, answer, served
    model, own disposition, counts of findings and holes, and its call's kept evidence."""
    return {"sample": k, **{f: row.get(f) for f in ("operation", "request_sha", "spec_input_key", "answer_sha", "served_model", "disposition")},
            "findings": len(row.get("findings") or []), "holes": len(row.get("holes") or []),
            **{f: row[f] for f in EVIDENCE_FIELDS if row.get(f)}}


def second_sample(run, ledger, law: str, reviewer, txn, base: dict, impl: str, cfg: dict, first: dict, got, rendered, op: str,
                  st: dict, where: dict, slot_of: str | None = None) -> tuple[str, dict | None, str]:
    """The second sample of a review whose first answer `got` (asked on `rendered` under the slot `op`) was judged
    valid into the row `first`: the law rendered again with the first answer's items to assess again
    (`spec_checks.earlier_items`, with its digest), sent once under the slot beside the first's (`second_op`; beside
    `slot_of` instead when given: a first answer stored by an earlier implementation, `recheck_stored`; a new
    slot after one that ended with no answer to adopt: `SAMPLE_ENDED`), or its stored answer adopted; judged; and
    combined with the first (`spec_checks.combine_samples`). Returns ("answered", the combined row, "") or, when no
    combined row can be given, (the review's outcome, None, the operator's line): the review is incomplete, no
    row is written and nothing of the first answer alone is credited. A request that could not be rendered, or
    whose inputs are no longer the first's, a call not sent or lost, and an answer that fails validation (its
    slot recorded failed, never adopted) count in the law's infrastructure count and are retried under its
    limit; a call of unknown outcome waits for the operator's reconcile; an answer from another model and a
    request the API rejected stop every send of the run."""
    from . import spec_checks
    answer = json.loads(got.text)
    earlier = {**spec_checks.earlier_items(answer, rendered.context), "answer_sha": got.response_sha}
    view, reading, ctx = _on(run, txn)
    try:
        with ctx:
            second, why = render_for(view, reading, ledger, law, reviewer, base, earlier)
    except (ReviewerUnavailable, OSError, KeyError, ValueError) as e:
        why = f"{getattr(e.__cause__, 'code', None) or getattr(e, 'code', None) or type(e).__name__}: {e}"
        second = None
    if second is None or plain_input_key(second, reviewer, impl, base) != spec_input_key(rendered, reviewer, impl, base):
        n = note_infra(run, law, "second_sample", why or "the law's inputs changed between its two samples", where)
        return "unavailable", None, (f"`{law}`: its second review sample could not be asked ({str(why or 'its inputs changed')[:200]}); "
                                     f"nothing judged, an infrastructure failure ({n} of {cfg['infra_attempts']} retries beyond the first)")
    key = spec_input_key(second, reviewer, impl, base)
    beside = second_op(slot_of or op)
    slot = fresh_slot(run, beside, SAMPLE_ENDED)
    state, got1 = call(run, reviewer, law, second, key, slot)
    if state == "failed":                       # a stored answer of another input: never resent; its successor is asked
        slot = fresh_slot(run, beside, SAMPLE_ENDED)
        state, got1 = call(run, reviewer, law, second, key, slot)
    if state == "held":
        return "unreconciled", None, f"`{law}`: its second review sample {slot} has no known outcome: reconcile it, it is never sent again"
    if state == "wrong_model":
        stop = stop_for(run, law, slot, got1)
        return "stopped", None, (f"`{law}`: its second review sample was answered by another model; every send of the run is stopped "
                                 f"until you acknowledge stop `{stop['stop']}` (review_decide acknowledge)")
    if state == "rejected":
        stop = rejection_stop(run, law, slot, got1)
        return "stopped", None, (f"`{law}`: the API rejected its second review sample {slot} as such (nothing executed): every send of "
                                 f"the run is stopped until you acknowledge stop `{stop['stop']}` (review_decide acknowledge)")
    judged = judge_answer(reviewer, got1, second, cfg["coverage"]) if state == "answered" else None
    if judged is None or judged["disposition"] == "spec_failed":
        if judged is not None:
            _op_event(run, slot, "outcome", state="failed", why="the second sample's answer failed validation: never adopted; the next "
                                                                "attempt asks a new slot")
        st["infra_failures"] = int(st.get("infra_failures", 0)) + 1
        what = (f"failed validation ({'; '.join(str(x) for x in judged.get('problems') or [])[:200]})" if judged is not None
                else "was not sent" if state == "not_executed" else f"ended {state}")
        return "unavailable", None, (f"`{law}`: its second review sample {slot} {what}: the review is incomplete, nothing of the first "
                                     f"sample alone is credited (an infrastructure failure, {infra_failures(run, law)} of "
                                     f"{cfg['infra_attempts']} retries beyond the first)")
    return "answered", two_sample_row(view, law, first, second, key, slot, got1, judged, call_files(run, slot), cfg["coverage"]), ""


def two_sample_row(view, law: str, first: dict, second, key: str, slot: str, got1, judged: dict, files: dict, policy: str) -> dict:
    """The row of a review of two valid samples: the first's row `first`, and the second answer `got1` asked on
    `second` (input key `key`, slot `slot`, kept evidence `files`) and judged `judged`, combined
    (`spec_checks.combine_samples`): the findings and holes both hold, every other one a note, both samples recorded."""
    from . import spec_checks
    comb = spec_checks.combine_samples(first, judged, json.loads(got1.text), second.context, policy)
    one = _judged_row(view, law, first["where"], first["stage_id"], first["plan"], first["roots"], first["closure"], first["check_key"],
                      first["impl"], first["policy"], second, key, slot, got1, judged, files)
    alone = sum(1 for n in comb["notes"] if n.get("why") == spec_checks.SINGLE_SAMPLE)
    return {**first, "findings": in_cluster_order(comb["findings"], comb["clusters"]), "holes": comb["holes"],
            "clusters": comb["clusters"], "notes": list(first.get("notes") or []) + comb["notes"],
            "disposition": comb["disposition"], "samples": [sample_record(0, first), sample_record(1, one)],
            "why": f"two samples: {len(comb['agreed'])} finding(s) both hold; {alone} finding(s) or hole(s) of one sample "
                   "only, kept as notes"}


def _where_in_rules(loc) -> str:
    return f"{loc.get('rule')} {loc.get('path')}" if isinstance(loc, dict) else str(loc)


def _parameters(x: dict) -> list[str]:
    bd = x.get("behaviour_difference") if isinstance(x.get("behaviour_difference"), dict) else {}
    return [f"`{p.get('name')}` = {p.get('value')}" for p in bd.get("parameters") or [] if isinstance(p, dict)]


def dispute_lines(law: str, row: dict) -> list[str]:
    """The operator's lines for a judged row's parameter disputes: a behaviour difference the spec reviewer describes
    that only the value of a shown parameter decides, for the operator's parameter review; it drives no
    repair."""
    return [f"parameter dispute for your parameter review: `{law}`, {x.get('item') or x.get('kind')} at {_where_in_rules(x.get('location'))} — "
            f"the spec reviewer describes a behaviour difference that only a parameter's value decides ({', '.join(_parameters(x)) or 'no parameter named'}): "
            f"{str(x.get('reason') or '')[:200]}; it drives no repair"
            for x in row.get("parameter_disputes") or [] if isinstance(x, dict)]


#: The names of the files a call leaves that show it was sent: an answer, a stream, a credential.
EXECUTION_FILES = ("response", "answer", "stream", "credential")


def op_evidence(run, o: dict) -> list[str]:
    """The files in an operation's call directory that show it was sent."""
    d = Path(run.dir) / str(o.get("call_dir") or "")
    return sorted(p.name for p in d.glob("*") if p.is_file() and p.name.split(".")[0] in EXECUTION_FILES) \
        if o.get("call_dir") and d.is_dir() else []


#: The optional fields of a reconcile record that say how an executed call's cost is known, with the
#: test of a legal value: where the amount comes from (`cost_source`, one of the budget's
#: `COST_SOURCES`), on what ground (`basis`, one of its `BASES`), and the provider's charge when known
#: (`actual_charge`, else `unknown`).
RECONCILE_FIELDS = {
    "cost_source": lambda v: v in _budget().COST_SOURCES,
    "basis": lambda v: v in _budget().BASES,
    "actual_charge": lambda v: v == "unknown" or (isinstance(v, (int, float)) and not isinstance(v, bool) and 0 <= v < float("inf")),
}


def _budget():
    from ..store import budget
    return budget


def reconcile_field_defects(rec: dict) -> list[str]:
    """What is wrong with a reconcile record's optional cost fields (`RECONCILE_FIELDS`): a value not
    legal, or one given for a call not recorded as executed (it cost nothing)."""
    out = [f"`{k}` is {rec[k]!r}, not a legal value" for k, legal in RECONCILE_FIELDS.items() if k in rec and not legal(rec[k])]
    out += [f"`{k}` is given for a call not recorded as executed" for k in RECONCILE_FIELDS if k in rec and rec.get("executed") is not True]
    return out


def reconcile(run, op: str, executed: bool, cost_usd: float | None = None, reviewer=None, record: dict | None = None) -> str:
    """The operator's settlement of an operation whose outcome is not known (`review_decide
    reconcile`), naming its slot. `record` is the operator's record (None: one saying only `op` and
    `executed`); it is passed to every settlement as it is (`budget.Budget.settle`, `reconciled`), and
    its optional cost fields (`RECONCILE_FIELDS`: `cost_source`, `basis`, `actual_charge`) must be legal
    (`reconcile_field_defects`). `not executed` is refused while the call left an answer, a stream or
    a credential; its requests are settled at zero and the law's infrastructure count rises.
    `executed` needs the call's cost (`cost_usd`), except that under `cost_source: reservation` the
    amount is the budget's: its one unresolved request is settled at its reservation (a conservative
    amount, which keeps occupying the budget), and a call with no unresolved request has no
    reservation, so that record is refused. Its request still unresolved is settled through the
    budget's reconciled settlement, which checks the record and the amount and writes them; a call
    with none recorded is billed at `cost_usd` by a settled row of its own carrying the record
    (`budget.reconciled_row`). Its stored answer, when it is whole and no stop
    names the slot, is recorded as the slot's answer, adopted by the next review of its initiator and
    never sent again; without one the slot ends failed and counts against the law's attempts. An
    executed call is never sent again under any outcome. No stop is cleared here. Returns what was
    recorded: `not_executed`, `answered`, `wrong_model` or `failed`."""
    from ..store import budget
    o = read_ops(run).get(op)
    if o is None:
        raise ValueError(f"no operation `{op}` in the run's operations log ({OPERATIONS_FILE})")
    if o["state"] not in UNRESOLVED:
        raise ValueError(f"operation `{op}` has a known outcome ({o['state']}): there is nothing to reconcile")
    rec = dict(record) if record is not None else {"op": op, "executed": executed}
    if rec.get("executed") is not executed:
        raise ValueError(f"operation `{op}`: the record says `executed` {rec.get('executed')!r}, not {executed!r}")
    bad = reconcile_field_defects(rec)
    if bad:
        raise ValueError(f"operation `{op}`: " + "; ".join(bad))
    law = o.get("law")
    st = run.review_states.setdefault(law, {})
    rows = jsonl.read_strict(usage_file(run))
    unresolved = budget.fold(rows)[1]
    open_reqs = sorted(q for q in unresolved if any(r.get("request") == q and r.get("label") == o.get("label") for r in rows))
    b = budget.Budget(usage_file(run), None, {})
    if not executed:
        shown = op_evidence(run, o)
        if shown:
            raise ValueError(f"operation `{op}` left {shown}: it cannot be recorded as not executed")
        for q in open_reqs:
            b.settle(q, {**budget.usage_row(o.get("label") or "", "openai", getattr(reviewer, "model", None), None, {}, 0.0),
                         "not_executed": "reconciled by the operator"}, reconciled=rec)
        _op_event(run, op, "outcome", state="not_executed", why="reconciled: not executed")
        st["infra_failures"] = int(st.get("infra_failures", 0)) + 1
        return "not_executed"
    if len(open_reqs) > 1:
        raise ValueError(f"operation `{op}` names {len(open_reqs)} unresolved requests ({', '.join(open_reqs)}): settle them one by one")
    conservative = rec.get("cost_source") == "reservation"
    if conservative and not open_reqs:
        raise ValueError(f"operation `{op}` holds no unresolved request: there is no reservation to settle at; give `cost_usd` "
                         "with another `cost_source`")
    if not (conservative and cost_usd is None) and (isinstance(cost_usd, bool) or not isinstance(cost_usd, (int, float)) or cost_usd < 0):
        raise ValueError(f"operation `{op}`: an executed call is settled at its cost: give `cost_usd` (a non-negative number), "
                         "or `cost_source: reservation` to settle it at its reservation")
    row = budget.usage_row(o.get("label") or "", "openai", getattr(reviewer, "model", None), None, {},
                           None if cost_usd is None else float(cost_usd))
    if open_reqs:
        b.settle(open_reqs[0], row, reconciled=rec)
        cost_usd = next((r.get("cost_usd") for r in jsonl.read_strict(usage_file(run))
                         if r.get("request") == open_reqs[0] and r.get("state") == "settled"), cost_usd)
    elif not any(r.get("label") == o.get("label") and r.get("state") == "settled" for r in rows):
        b.settle(None, budget.reconciled_row(row, rec))
    cost = {"cost_usd": None if cost_usd is None else float(cost_usd), **{k: rec[k] for k in RECONCILE_FIELDS if k in rec}}
    named = [k for k, x in budget.gate_rows(rows)[0].items() if op in (x.get("call"), x.get("op"))]
    got = reviewer.recover(Path(run.dir) / o["call_dir"], run.opts) if reviewer is not None and o.get("call_dir") else None
    if named:
        _op_event(run, op, "outcome", state="wrong_model", why=f"reconciled: named by stop {named}; never adopted")
        return "wrong_model"
    if got is not None and getattr(got, "state", None) == "answered":
        _op_event(run, op, "outcome", state="answered", why="reconciled: executed, its stored answer kept",
                  served_model=getattr(got, "served_model", None), response_sha=getattr(got, "response_sha", None), **cost)
        return "answered"
    _op_event(run, op, "outcome", state="failed", why="reconciled: executed, no stored answer", **cost)
    st.setdefault("failed_ops", {})[op] = "failed"
    st["property_failures"] = int(st.get("property_failures", 0)) + 1
    return "failed"


def reconcile_request(run_or_dir, request: str, record: dict) -> dict:
    """The operator's settlement of one request of the run's usage file whose outcome is not known
    (`review_decide <run> - reconcile` with a record naming `request`), of any role: a planning,
    coding or repair session, a concept review, a verifier or a review call. `record` (`executed`,
    with `cost_usd`, and the optional `RECONCILE_FIELDS`, which must be legal) goes to the budget's
    reconciled settlement as it is (`budget.Budget.settle`, `reconciled`), which refuses, with nothing
    written, a request already settled or not in the usage file, a negative cost, a cost on a request
    not executed, and a request a stop names as not executed; a cost above the reservation writes a
    `bound_violated` stop. The settled row is appended under the request's own label, vendor, model and
    billing; no row is changed. A request an operation slot of unknown outcome holds is refused: that
    slot is reconciled (`reconcile`), which also settles its request. Returns the settled row."""
    from ..store import budget
    if not isinstance(record, dict) or not isinstance(record.get("executed"), bool):
        raise ValueError("the record says whether the request was `executed` (true or false)")
    bad = reconcile_field_defects(record)
    if bad:
        raise ValueError(f"request {request}: " + "; ".join(bad))
    f = usage_file(run_or_dir)
    rows = jsonl.read_strict(f)
    own = [r for r in rows if r.get("request") == request and r.get("state") not in budget.GATE_STATES]
    if not own:
        raise budget.ReconcileRefused(f"request {request} is not in the run's usage file")
    label = next((r.get("label") for r in own if r.get("label")), "") or ""
    held = sorted(op for op, o in read_ops(run_or_dir).items() if o.get("state") in UNRESOLVED and o.get("label") == label)
    if held:
        raise ValueError(f"request {request} ({label}) belongs to review call {', '.join(held)} of unknown outcome: reconcile that "
                         f"slot (review_decide <run> {read_ops(run_or_dir)[held[0]].get('law')} reconcile), which settles its request")
    cost = record.get("cost_usd")
    if not record["executed"] and cost is None:
        cost = 0.0
    row = budget.usage_row(label, own[0].get("vendor") or "openai", own[0].get("model"), None, {}, cost)
    billing = next((r["billing"] for r in own if r.get("billing")), None)
    if billing:
        row["billing"] = billing
    budget.Budget(f, None, {}).settle(request, row, reconciled=dict(record))
    return next(r for r in jsonl.read_strict(f) if r.get("request") == request and r.get("state") == "settled")


def kept_files(d: Path) -> dict[str, str]:
    """The files a call left in its directory, by name, with their digests."""
    return {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(Path(d).glob("*")) if p.is_file()} \
        if Path(d).is_dir() else {}


def integrity_defects(run) -> list[str]:
    """What of the review's kept evidence is lost or changed: a file an unusable call left, an answered
    operation's stored answer, or a response a stop names, missing or not the one recorded."""
    out = []
    for law, st in sorted((getattr(run, "review_states", None) or {}).items()):
        for c in st.get("unusable_calls", []):
            now = kept_files(run.dir / c.get("workdir", ""))
            out += [f"`{law}`: {c.get('workdir')}/{name} of an unusable call is {'missing' if name not in now else 'changed'}"
                    for name, sha in sorted((c.get("kept") or {}).items()) if now.get(name) != sha]
    for op, o in sorted(read_ops(run).items()):
        if o.get("state") == "answered" and o.get("response_path") and o.get("response_sha"):
            f = Path(run.dir) / o["response_path"]
            sha = hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else None
            if sha != o["response_sha"]:
                out.append(f"operation `{op}`: its stored answer {o['response_path']} is {'missing' if sha is None else 'changed'}")
    from ..store import budget
    for k, row in budget.gate_rows(jsonl.read_strict(usage_file(run)))[0].items():
        if row.get("response"):
            p = run.dir / row["response"]
            sha = hashlib.sha256(p.read_bytes()).hexdigest() if p.is_file() else None
            if sha != row.get("response_sha"):
                out.append(f"stop `{k}`: the response {row['response']} is {'missing' if sha is None else 'not the one recorded'}")
    return out


def unknown_calls(review_states: dict, rows: list[dict], named: str | None = None, ops: dict | None = None) -> list[dict]:
    """The review's calls whose execution is not known, each `{law, op, text}` or `{request, label,
    text}`: an operation with no recorded outcome or an unknown one (`ops`, cleared by `reconcile` of
    that slot), a reviewer request of the usage file pending or unknown (cleared by a settlement of
    that request), and the request `named` (a stop's) when it is."""
    from ..store import budget
    out = [{"law": o.get("law"), "op": op, "text": f"`{o.get('law')}`: review call {op} has no known outcome"}
           for op, o in sorted((ops or {}).items()) if o.get("state") in UNRESOLVED]
    out += [{"law": law, "op": None, "text": f"`{law}`: property call {st['pending_call'].get('workdir')} has no known outcome"}
            for law, st in sorted((review_states or {}).items()) if st.get("pending_call")]
    _spent, unresolved, _settled, _v = budget.fold(rows)
    labels = {r.get("request"): r.get("label") or "" for r in rows if r.get("request")}
    out += [{"request": q, "label": labels.get(q), "text": f"request {q} ({labels.get(q)}) has no known outcome"} for q in sorted(unresolved)
            if budget.ROLE_BEHAVIOUR_REVIEW in labels.get(q, "") or q == named]
    return out


def unresolved_calls(run, rows: list[dict], stop: dict | None = None) -> list[str]:
    """The review's calls whose execution is not known (`unknown_calls`), the request a stop names included."""
    return [x["text"] for x in unknown_calls(getattr(run, "review_states", None) or {}, rows, (stop or {}).get("request"), read_ops(run))]


def read_record(record_file) -> tuple[dict, str]:
    """The operator's decision record (a JSON object) and the digest of its bytes."""
    raw = Path(record_file).read_bytes()
    try:
        rec = json.loads(raw)
    except json.JSONDecodeError as e:
        raise ValueError(f"the record {record_file} is not JSON ({e.msg})")
    if not isinstance(rec, dict):
        raise ValueError(f"the record {record_file} is not a JSON object")
    return rec, hashlib.sha256(raw).hexdigest()


def rereview(run, law: str, record_file) -> dict:
    """The operator asks that the law's next review send a fresh call instead of carrying its last
    judgment (`review_decide <run> <law> rereview`). The record binds the run (`run_id`), the law
    (`law`) and the decision (`decision: rereview`), and says who asks (`by`) and why (`reason`); it is
    kept, with its digest, as the law's open request (`review_states[law]["rereview"]`), which makes
    the law review work (`work`) and is answered, and moved to the law's history, by the first review
    row judged from a fresh call or a fresh render (`consume_rereview`). The same record again changes
    nothing. It is an operator's action, not a stop: no stop, limit, count, credential or row changes.
    Refused, with nothing written, under a policy other than `review: required` or for a law with no
    review row (its next review is a fresh one already). Returns {request, again}."""
    rec, sha = read_record(record_file)
    bad = [f"`{k}` is {rec.get(k)!r}, not {v!r}" for k, v in (("run_id", run.opts.run_id), ("law", law), ("decision", "rereview"))
           if rec.get(k) != v]
    bad += [f"`{k}` is missing: the record says {what}" for k, what in (("by", "who asks"), ("reason", "why"))
            if not isinstance(rec.get(k), str) or not rec[k].strip()]
    if bad:
        raise ValueError("the record does not bind this request: " + "; ".join(bad))
    if not required(run):
        raise ValueError("the run's policy is not `review: required`: it has no review to ask again")
    st = (run.review_states or {}).get(law) or {}
    if not st.get("last"):
        raise ValueError(f"`{law}` has no review row: its next review sends a fresh call already")
    have = st.get("rereview")
    if have is not None:
        if have.get("record_sha") == sha:
            return {"request": have, "again": True}
        raise ValueError(f"`{law}` already has an open request for a fresh review (record {str(have.get('record_sha'))[:16]})")
    req = {"record_sha": sha, "by": rec["by"].strip(), "reason": rec["reason"].strip(), "at": _now(),
           "last_row": (st.get("last") or {}).get("row")}
    run.review_states.setdefault(law, {})["rereview"] = req
    return {"request": req, "again": False}


def acknowledge(run, stop_id: str, record_file) -> dict:
    """The operator confirms one persisted stop (`review_decide acknowledge`). The record binds the
    run (`run_id`), the stop (`stop`) and the decision (`decision: acknowledge`) and says why (`reason`);
    its digest is written with the acknowledgement, and the same record again changes nothing. It is
    refused, with nothing written, while a review call's execution is not known (reconcile it first:
    an acknowledgement never makes an unknown call known, releases a reservation or says a call did
    not run) or while kept evidence is lost or changed (`integrity_defects`: that needs a real
    recovery). It confirms that stop only: no other stop, no spend, no reservation, no limit, no
    attempt count, no model, channel or reviewer implementation changes, and a call the stop settled
    stays settled and unusable. Then the checks a launch makes are run again and reported
    (`after_acknowledge`); an acknowledgement passes none of them. Returns {row, again, checks, open}."""
    from ..store import budget
    rec, sha = read_record(record_file)
    bad = [f"`{k}` is {rec.get(k)!r}, not {v!r}" for k, v in (("run_id", run.opts.run_id), ("stop", stop_id), ("decision", "acknowledge"))
           if rec.get(k) != v]
    if not isinstance(rec.get("reason"), str) or not rec["reason"].strip():
        bad.append("`reason` is missing: the record says why the stop is confirmed")
    if bad:
        raise budget.AcknowledgeRefused("the record does not bind this acknowledgement: " + "; ".join(bad))

    def refusal(rows, stop):
        why = unresolved_calls(run, rows, stop)
        if why:
            return "reconcile first, nothing written: " + "; ".join(why[:6])
        why = integrity_defects(run)
        if why:
            return "a lost answer or a broken digest needs a real recovery, not a confirmation: " + "; ".join(why[:6])
        return None
    row, again = budget.acknowledge(usage_file(run), stop_id, sha, rec, refusal)
    return {"row": row, "again": again, "checks": after_acknowledge(run), "open": [x["stop"] for x in run_stops(run)]}


def after_acknowledge(run) -> list[str]:
    """The checks a launch makes, run again after an acknowledgement: the run's review configuration
    and the reviewer, model and channel it fixed; the tree and the kept evidence; every budget limit
    (an acknowledgement is never a limit raised); every stop of the run still active, of every kind
    (`feedback.active_stops`, with the status the run's last launch ended on): a defect pause, a limit,
    an unknown call or another stop is never cleared by this acknowledgement."""
    from ..store import budget
    from ..tools import handoff
    out = [f"review configuration: {d}" for d in config_defects(config(run))]
    why = reviewer_refusal(run)
    if why:
        out.append(f"reviewer: {why}")
    try:
        if (run.dir / "handoff" / "manifest.json").exists():
            out += [f"tree: {r}" for r in handoff.verify(run.opts.run_id, artifacts=True)[0]]
        else:
            handoff.check_on_launch(run)
    except SystemExit as e:
        out.append(f"tree: {e}")
    out += [f"evidence: {d}" for d in integrity_defects(run)]
    out += [f"budget: {x}: an acknowledgement raises no limit" for x in budget.spent_limits(usage_file(run), run.opts)]
    from . import feedback
    try:
        saved = jsonl.read_json(run.dir / "summary.json", {}) or {}
    except (OSError, jsonl.DataIntegrityError) as e:
        saved = {}
        out.append(f"summary: the run's summary.json cannot be read ({e}): the stop its last launch ended on is not known")
    status = saved.get("status") or ""
    out += [f"stop `{x['id']}` ({x['kind']}) is still active: {feedback.one_line(x['cause'])[:200]}; cleared by: {x['clears']}"
            for x in feedback.active_stops(run, status, saved.get("stop_reason") or "")
            if not (x["id"] == "budget" and status != "paused_budget") and x["id"] != "integrity-evidence"]   # reported above
    return out


def exempt_law(run, ledger, law: str, reviewer, persist: Callable[[], None], to_user: list[str], txn=None) -> str:
    """Record the exemption of a permission-only law and, once it holds, accept the law
    (PROVISIONAL, R21 open: a permission law is accepted in the review stage). It waits for no reader."""
    from ..loop import context_base, semantic_inputs
    where, stage_id = _where(run, txn)
    base = context_base(run.opts, semantic_inputs(run.opts))
    view, reading, ctx = _on(run, txn)
    with ctx:
        row = exempt_row(view, reading, ledger, law, base, where, stage_id, {"spec": str(reviewer.digest())})
    jsonl.append_atomic(evidence_file(run), row)
    publish(run.review_states, law, row)
    if row["disposition"] == "not_applicable_permission":
        ledger.accept(law, list(ledger.entries[law].nodes))
        run.label_states[law] = {"state": "generated_not_label_aligned", "nodes": list(ledger.entries[law].nodes),
                                 "reason": "every node is a permission: never violated, outside the label check; not reviewed"}
    persist()
    to_user.append(f"`{law}`: {row['disposition']}" + (f" ({row['why']})" if row["why"] else ""))
    return row["disposition"]


class _Halted(RunPaused):
    """A call refused, as a pause, because another review of the launch failed or paused."""


class _ParallelReviewer:
    """Release the stage's state lock only during a transport call. Rendering (which switches
    process-wide library paths), judgment, recovery and persistence remain serialized; the original
    reviewer still receives exactly the same request, options, directory and billing label. A call
    that pauses or fails halts the launch at once: every later call is refused as a pause."""

    def __init__(self, reviewer, lock, halted):
        self.reviewer, self.lock, self.halted = reviewer, lock, halted

    def __getattr__(self, name):
        return getattr(self.reviewer, name)

    def send(self, *args, **kwargs):
        from ..agents import session
        if self.halted.is_set():
            raise _Halted("another review of this launch failed or paused; no further call is sent in it")
        self.lock.release()
        try:
            return self.reviewer.send(*args, **kwargs)
        except BaseException as e:
            if not isinstance(e, (ReviewerUnavailable, getattr(session, "CallRefused", ReviewerUnavailable))):
                self.halted.set()
            raise
        finally:
            self.lock.acquire()


def _review_laws(run, ledger, laws, reviewer, persist, to_user, txn) -> list[str]:
    """Overlap transport waits for up to `--workers` laws at once (the coding worker limit). Each law
    keeps its sequential samples and persistent operation identities. On an exception, queued laws
    are left untouched, already running calls finish and record their outcomes, a law's later call is
    refused as a pause (its slot not executed, no attempt charged), and the first exception escapes."""
    from concurrent.futures import ThreadPoolExecutor
    import threading
    workers = max(1, run.opts.workers)
    if workers == 1:
        return [f"{law}:{review_law(run, ledger, law, reviewer, persist, to_user, txn)}" for law in laws]
    lock, halted, failures = threading.Lock(), threading.Event(), []
    transport = _ParallelReviewer(reviewer, lock, halted)

    def one(law):
        with lock:
            if halted.is_set():
                return None
            try:
                result = review_law(run, ledger, law, transport, persist, to_user, txn)
                print(f"[review] {law}: {result}", flush=True)
                return f"{law}:{result}"
            except BaseException as e:
                halted.set()
                failures.append(e)
                raise

    with ThreadPoolExecutor(max_workers=workers) as pool:
        pending = [pool.submit(one, law) for law in laws]
        for future in pending:
            future.exception()
    if failures:
        raise next((e for e in failures if not isinstance(e, _Halted)), failures[0])
    return [future.result() for future in pending]


def review_iteration(run, ledger, persist: Callable[[], None], to_user: list[str]) -> dict[str, list[str]]:
    """A review launch's iteration: acceptances the review no longer allows are revoked; each law to
    review is reviewed and each permission-only law exempted, the checks run on one read-only
    candidate; the laws only the operator can move are held. Returns what was done, by kind."""
    from .candidate import SCHEDULING, Candidate
    done = {"revoked": revoke_unreviewed(run, ledger, to_user), "reviewed": [], "exempted": [], "held": []}
    try:
        reviewer = reviewer_for(run)
    except ReviewerUnavailable as e:
        to_user.append(f"the review did not run: {e}")
        return done
    w = work(run, ledger)
    if w["review"] or w["exempt"]:
        with SCHEDULING.pause(timeout=600):
            txn = Candidate.open(run, hooks=())
            try:
                done["reviewed"] = _review_laws(run, ledger, w["review"], reviewer, persist, to_user, txn)
                for law in w["exempt"]:
                    done["exempted"].append(f"{law}:{exempt_law(run, ledger, law, reviewer, persist, to_user, txn)}")
            finally:
                txn.close("the review checks of the stage")
    done["held"] = route_holds(run, ledger, to_user)
    to_user += conditional_lines(operator_lists(run, ledger))
    persist()
    return done


# -- the hook every candidate of a required run carries --------------------------------------------------

def prior(run, ledger) -> dict[str, dict]:
    """The production status of every law with a committed row, computed before a candidate opens."""
    if not required(run):
        return {}
    rows = read_rows(evidence_file(run))
    return {law: own_status(run, ledger, law, rows=rows) for law, st in (run.review_states or {}).items()
            if st.get("last") and law in ledger.entries}


def repair_holes(row: dict | None) -> list:
    """The holes of a row a repair is shown and measured on: every hole but those a conditional
    difference adds (`spec_checks.CONDITIONAL_HOLE`) and those an open premise contradicting its own
    difference adds (`spec_checks.INCONSISTENT_HOLE`). A conditional difference rests on a reading the
    shown material leaves open, which is the operator's to decide; a contradiction inside the answer
    is the reviewer's, which no change to the rules removes. So no repair is shown either or asked to
    remove it, and each still keeps the row from clear."""
    from .spec_checks import CONDITIONAL_HOLE, INCONSISTENT_HOLE
    return [h for h in ((row or {}).get("holes") or [])
            if not (isinstance(h, dict) and h.get("kind") in (CONDITIONAL_HOLE, INCONSISTENT_HOLE))]


def repair_disposition(row: dict) -> str:
    """The disposition a repair is measured on: the row's own, except that a row with no problem and
    no finding whose holes are all ones a repair is not shown (`repair_holes`) counts as `spec_clear`.
    The row keeps its own disposition (`spec_incomplete` or `spec_conditional`): those holes still block
    clear and wait for the operator."""
    now = row.get("disposition")
    holes = list(row.get("holes") or [])
    if now in ("spec_incomplete", "spec_conditional") and holes and not repair_holes(row) \
            and not row.get("problems") and not row.get("findings"):
        return "spec_clear"
    return now


def non_regression(was: dict, row: dict) -> tuple[bool, str]:
    """Whether a candidate's row of a law keeps what the law had (its review is preserved): an exemption
    stays; a law with a credential or standing on findings keeps a disposition that may be carried, and its
    re-check (`recheck`, kept in the row) finds no finding and no hole on a rule part the candidate changed
    that the law did not hold, on an item its review did not already rate a deviation or a hole
    (`regressions`), confirmed by its second sample when the reviewer takes two
    (`confirm_regressions`); what the re-check reports elsewhere, its first sample alone, or a hole there that
    the run's coverage policy lets an `spec_conditional` credential carry, is a note. A row
    carried on an unchanged input made no re-check: the rules it was shown did not change, so nothing regressed. A
    row that is neither carried nor re-checked (a request not sent: `spec_incomplete`) preserves nothing. No
    other uncredentialed law has a prior result to keep here."""
    now = row["disposition"]
    if was.get("class") in EXEMPTIONS:
        return now == was["class"], f"its exemption ({was['class']}) is now {now}"
    if not was.get("ok") and was.get("class") != "spec_finding":
        return True, f"no review credential before ({was.get('class')}); now {now}"
    if now not in CARRIED:
        return False, f"its review was {was.get('class')} and is now {now}"
    if row.get("kind") != "carried" and not row.get("recheck"):
        return False, f"its review was {was.get('class')} and is now {now}, with no re-check: {str(row.get('why') or '')[:200]}"
    why = regressed(row)
    return not why, why


def regressed(row: dict) -> str:
    """What a candidate's row's re-check found on rule parts the candidate changed that the law did not hold
    (`recheck`'s `regressions`: with a second sample, those both samples hold, `confirm_regressions`), as one
    line; empty when nothing."""
    rc = row.get("recheck") or {}
    reg = list(rc.get("regressions") or [])
    both = ", held by both re-check samples" if rc.get("samples") else ""
    return (f"its re-check finds {len(reg)} new findings or holes on rule parts the candidate changed{both}: "
            + "; ".join(f"{x.get('entry')} {x.get('kind')} at {_where_in_rules(x.get('location'))}" for x in reg[:4])) if reg else ""


def repair_goal(was: dict, row: dict) -> tuple[bool, str]:
    """The target of a review repair, on the candidate's row of the law (`after_recheck`): no regression
    (`regressed`), every finding of the law's repair list resolved (the row keeps the listed findings
    the re-check did not resolve), and the law's own holes leaving it `spec_clear`, or under `bounded` (every
    new run's policy) `spec_conditional`; under the retired `strict` only `spec_clear`; read as a repair is
    measured (`repair_disposition`): a conditional difference, or an open premise contradicting its own
    difference, is neither asked of the repair nor counted against it, and the row it stands in stays the
    operator's."""
    why = regressed(row) or ("" if row.get("disposition") in CARRIED else f"the review is {row.get('disposition')}")
    if why:
        return False, why
    if row.get("findings"):
        return False, f"the finding is not cleared: {len(row['findings'])} listed finding(s) remain"
    now = repair_disposition(row)
    if now == "spec_clear":
        return True, ("the finding is cleared: spec_clear" if now == row["disposition"] else
                      f"the finding is cleared; the review is {row['disposition']} only on holes no repair is shown, "
                      "left to the operator")
    if now == "spec_conditional" and row.get("policy") == "bounded":
        return True, "the finding is cleared: spec_conditional"
    return False, f"the finding is not cleared: the review is now {now}"


#: Why a finding or a hole a re-check reports is a note: it is no listed finding, and it lies on no rule part the
#: candidate changed.
RECHECK_NOTE = "recheck_unchanged_part"
#: Why a finding or a hole a re-check reports is a note: the law's review, on which the re-check is anchored,
#: already rated it a deviation or a hole (`pre_existing`).
RECHECK_RATED = "recheck_rated_before"


def on_changed(entry: dict, changed: dict) -> bool:
    """Whether a finding or a hole lies on a changed rule part: its location or one of its related
    locations is a changed path of its rule (`changed`: {rule: [path]}, or {"*": ...} when every part is
    to be counted changed: then every entry does). An entry located at no rule path (a missing
    condition, which names no place in the rules) lies on a changed part whenever any part of the law's
    rules changed, since the change may be what removed it."""
    if "*" in changed:
        return True
    locs = [l for l in [entry.get("location")] + list(entry.get("related_locations") or [])
            if isinstance(l, dict) and l.get("rule") and l.get("path")]
    if not locs:
        return any(changed.values())
    return any(l["path"] in set(changed.get(l["rule"]) or ()) for l in locs)


def changed_parts(old_rules: str, new_rules: str, old_ctx: dict | None = None, new_ctx: dict | None = None) -> dict:
    """{rule id: sorted paths} of the rule parts a re-check counts changed between the rules block `old_rules`
    and `new_rules` of a law (each with its context): `spec_render.changed_parts` with every rule's head (its role
    line, header fields, binder names, narrowings, standards and the rule sets it reads) taken as the new
    block's. A path is changed only when its rendered subtree differs or is new, or for `spec_render.changed_parts`'
    other reasons (a concept read whose body changed, a shown parameter value or declaration its subtree names,
    a reference to a changed rule); a rule new in the block has every path changed. An edit of a head alone (a
    standard's list of parameters, say) changes no path."""
    from . import spec_render
    old, new = spec_render.rule_parts(old_rules), spec_render.rule_parts(new_rules)
    lines = []
    for r, part in old.items():
        lines += [f"#### Rule {r}", *(new.get(r) or part)["head"], *(f"{p}  {t}" for p, t in part["tree"])]
    return spec_render.changed_parts("\n".join(lines), new_rules, old_ctx, new_ctx)


def changed_since(run, row: dict, rendered) -> dict:
    """The rule parts of the law's rendering `rendered` (on the candidate) that changed since the rendering
    its committed row records (`current_rules` and `current_context`, else the row's own `rendered_rules` and
    `spec_context`; files relative to the run): `changed_parts`. When the earlier rules block is not kept, every
    part is counted changed ({"*": ["*"]})."""
    def kept(*names):
        rel = next((row.get(n) for n in names if row.get(n)), None)
        f = Path(run.dir) / str(rel) if rel else None
        return f.read_text(encoding="utf-8") if f is not None and f.is_file() else None
    rules, ctx = kept("current_rules", "rendered_rules"), kept("current_context", "spec_context")
    if rules is None:
        return {"*": ["*"]}
    return changed_parts(rules, getattr(rendered, "rules", "") or "", json.loads(ctx) if ctx else None,
                         getattr(rendered, "context", None))


def recheck(listed: dict, fresh: dict, answer, ctx, changed: dict, policy: str) -> tuple[dict, list]:
    """(judgment, notes) of a re-check `fresh` (its answer `answer`, judged on `ctx`) against the law's row
    `listed`, whose findings are the law's repair list, on the rule parts the candidate changed (`changed`).
    Each listed finding is read through `spec_checks.finding_changes` (by id when the re-check is anchored on the
    row's answer): `resolved` when the re-check no longer flags its item in its dimension (or its added
    condition's id), `reviewed` (not fixed) when it still does, `uncovered` when its item is withdrawn,
    dropped, unrated or cannot_rate, `pending` when a correspondence by span cannot choose (a re-check not
    anchored). A finding of the re-check that is no listed finding, and a hole the row does not hold
    (`spec_checks.same_hole`), is a regression when it lies on a changed part (`on_changed`) and is not
    pre-existing (`pre_existing`); a pre-existing entry is a note (`RECHECK_RATED`) wherever it lies. A conditional
    difference's and an inconsistent open premise's holes are excepted, and so, under the coverage `policy`
    `bounded`, is a hole an `spec_conditional` credential may carry (`spec_checks.bounded_hole`: a located and
    explained cannot_rate or ungrounded hole). Everything else the re-check reports (its other findings and
    holes, and its own notes) is a note, never a finding."""
    from . import spec_checks
    ch = spec_checks.finding_changes(listed, fresh, answer, ctx)
    by_item = spec_checks.anchored_on(listed, ctx)
    before = pre_existing(listed, fresh, ch.reviewed, ctx)
    new, held, op = set(ch.new), set(ch.held), fresh.get("operation")
    regressions, notes = [], []

    def note(x, entry):
        return {**x, "why": RECHECK_RATED if before(x) else RECHECK_NOTE, "entry": entry, "recheck": op}
    for f in fresh.get("findings") or []:
        k = str(f.get("key"))
        if k in new and on_changed(f, changed) and not before(f):
            regressions.append({"entry": "finding", **f})
        elif k in new or k in held:
            notes.append(note(f, "finding"))
    have = list(listed.get("holes") or [])
    from .spec_checks import CONDITIONAL_HOLE, INCONSISTENT_HOLE
    for h in fresh.get("holes") or []:
        if any(spec_checks.same_hole(g, h, by_item) for g in have):
            continue
        carried = policy == "bounded" and spec_checks.bounded_hole(h)
        if h.get("kind") not in (CONDITIONAL_HOLE, INCONSISTENT_HOLE) and not carried and on_changed(h, changed) and not before(h):
            regressions.append({"entry": "hole", **h})
        else:
            notes.append(note(h, "hole"))
    notes += [{**n, "recheck": op} for n in fresh.get("notes") or [] if isinstance(n, dict)]
    rc = {**{k: fresh.get(k) for k in ("operation", "request_sha", "spec_input_key", "answer_sha", "served_model", "disposition")},
          **{k: fresh[k] for k in EVIDENCE_FIELDS if fresh.get(k)}, "anchored": by_item,
          "resolved": list(ch.resolved), "reviewed": list(ch.reviewed), "uncovered": list(ch.uncovered), "pending": list(ch.pending),
          "unconfirmed": ch.evidence(), "regressions": regressions, "changed": changed}
    return rc, notes


def pre_existing(listed: dict, fresh: dict, reviewed, ctx):
    """Whether an entry (a finding or a hole) of the re-check `fresh`, judged on `ctx`, is one the law's row
    `listed` already rated a deviation or a hole; `reviewed` are the keys of the listed findings the re-check
    flags again. Only a re-check anchored on the row (`spec_checks.anchored_on`) has one; an entry is so when:
    - its item, by the ids the anchored re-check keeps, is an item of the row's findings, holes, notes of any
      sample (a re-check's included) or other unapproved differences that the context shows again
      (`spec_checks.rated_items`);
    - its span in the law's words and the distinction it says changed (for a hole, its kind) are those of
      such an entry of the row, a listed finding the re-check resolves included, whatever item id either
      carries (`spec_checks.rated_places`): an old difference rated again under a new id;
    - its item is a condition that an added condition the re-check still lists (flagged again under its id)
      is rated as in the re-check (`spec_checks.rated_as_items`).
    None of these holds for an entry in the item and item kind of a finding an earlier re-check resolved
    (`spec_checks.resolved_items`): flagged again, it is what the repair removed come back."""
    from . import spec_checks
    ids = spec_checks.rated_items(listed, ctx) | spec_checks.rated_as_items(listed, fresh, reviewed, ctx)
    places, gone = spec_checks.rated_places(listed, ctx), spec_checks.resolved_items(listed, ctx)

    def before(x):
        i = spec_checks.item_of(x)
        if i is not None and (i, x.get("item")) in gone:
            return False
        return (i is not None and i in ids) or spec_checks.rating_place(x) in places
    return before


def _assessed(row: dict) -> int:
    """A row's count of substantive assessments (`assessed`); for a row that does not record it, one when it
    stands on findings or is `spec_conditional` (both rest on an assessment), else none."""
    a = row.get("assessed")
    if isinstance(a, int) and not isinstance(a, bool):
        return a
    return 1 if row.get("findings") or row.get("disposition") == "spec_conditional" else 0


def after_recheck(run, listed: dict, fresh: dict, answer, rendered, policy: str) -> dict:
    """The candidate's row of a law re-checked after a change (`fresh`, its re-check, judged from `answer` on
    `rendered`) against its committed row `listed`: the listed findings the re-check did not resolve, in their
    listed form (the repair list never grows from a re-check), and those it resolved added to the row's
    `resolved_findings` (each naming the re-check, `resolved_by`: no longer listed, kept so a later re-check
    reads a finding flagged again on its item as come back, `pre_existing`), the row's own holes, its
    disposition (`spec_finding` while a listed finding is left; the row's own when it listed none; once every listed finding is resolved,
    `spec_checks.disposition` of its holes with the review's count of assessments), its notes with the
    re-check's appended (`recheck`), and its judgment (`recheck`). It keeps the review's operation, answer,
    samples, lists and kept evidence, so a later re-check is anchored on the same decomposition and a repair
    resolves the listed findings' locations on the rules that review was shown; the re-check's input keys,
    check key and place, and the rendering it was asked on (`current_rules`, `current_context`), against which
    the next change is measured."""
    from . import spec_checks
    rc, notes = recheck(listed, fresh, answer, rendered.context, changed_since(run, listed, rendered), policy)
    resolved = set(rc["resolved"])
    findings = [f for f in listed.get("findings") or [] if str(f.get("key")) not in resolved]
    history = list(listed.get("resolved_findings") or []) + [{**f, "resolved_by": fresh.get("operation")}
                                                             for f in listed.get("findings") or [] if str(f.get("key")) in resolved]
    holes = list(listed.get("holes") or [])
    left = {str(f.get("key")) for f in findings}
    clusters = [g for g in ([k for k in c if k in left] for c in listed.get("clusters") or [] if isinstance(c, list)) if len(g) > 1]
    keep = {k: listed[k] for k in ("operation", "request_sha", "answer_sha", "served_model", "samples") + JUDGED_LISTS + EVIDENCE_FIELDS
            if k in listed}
    if findings or not listed.get("findings"):        # the findings left, or none listed: the row's holes and findings as they were
        disp = "spec_finding" if findings else listed.get("disposition")
    else:
        disp = spec_checks.disposition([], {"findings": [], "holes": holes, "assessed": _assessed(listed)}, policy)
    return {**fresh, **keep, "findings": in_cluster_order(findings, clusters), "holes": holes, "clusters": clusters,
            "notes": list(listed.get("notes") or []) + notes, "candidate_findings": [], "assessed": _assessed(listed),
            "resolved_findings": history,
            "disposition": disp, "current_rules": fresh.get("rendered_rules"), "current_context": fresh.get("spec_context"), "recheck": rc,
            "why": (f"re-check: {len(resolved)} of {len(listed.get('findings') or [])} listed finding(s) resolved, "
                    f"{len(rc['regressions'])} regression(s) on changed rule parts, {len(notes)} note(s)")}


def confirm_regressions(row: dict, first: dict, second: dict, second_answer, ctx) -> dict:
    """The candidate's row `row` of a re-checked law (`after_recheck`, from the re-check's first sample, judged
    into the row `first`) once its regressions are read against the re-check's second sample (`second`, its
    judgment, from the answer `second_answer`), asked on the same request, whose context is `ctx`. A regression
    stands only when the second sample holds a finding or a hole at its place, by the rule of a review's two
    samples (`spec_checks.combine_samples`). Both samples are anchored on the same earlier answer, the one named by
    `ctx`'s earlier items, so they share the ids of its items: the regressions are read as the findings and holes
    of an answer with those ids, and an added condition is matched by its id only when that id is one of the
    earlier added conditions' (an id an answer gives a condition of its own names nothing in the other sample);
    otherwise by its node, distinction, effect and the path its location names. A finding on an item neither
    sample was shown agrees with nothing, and a re-check not anchored (no earlier items) confirms no finding. Each regression the second
    sample does not hold is a note of the first sample only (`spec_checks.single_note`). Resolution of the listed
    findings is the first sample's and is not read again. The row's re-check (`recheck`) keeps the confirmed
    regressions (`regressions`), the others (`single_sample_regressions`) and both samples (`samples`); the
    row's notes gain the unconfirmed ones."""
    from . import spec_checks
    rc = dict(row["recheck"])
    reg = list(rc.get("regressions") or [])
    shared = set(spec_checks.earlier_extra_ids(ctx))
    views = [(x, {**x, "extra": None} if x.get("entry") == "finding" and x.get("extra") and x["extra"] not in shared else x)
             for x in reg]
    anchor = ((ctx or {}).get("earlier") or {}).get("answer_sha") if isinstance(ctx, dict) else None
    one = {"answer_sha": anchor, "assessed": 0, "findings": [v for x, v in views if x.get("entry") == "finding"],
           "holes": [v for x, v in views if x.get("entry") == "hole"]}
    comb = spec_checks.combine_samples(one, second, second_answer, ctx, row.get("policy") or DEFAULT_COVERAGE, extra_place=True)
    held = comb["findings"] + comb["holes"]
    confirmed = [x for x, v in views if any(v is k for k in held)]
    alone = [x for x, v in views if not any(v is k for k in held)]
    notes = [{**spec_checks.single_note(x, 0, x.get("entry")), "recheck": rc.get("operation")} for x in alone]
    rc.update(regressions=confirmed, single_sample_regressions=alone, samples=[sample_record(0, first), sample_record(1, second)])
    return {**row, "recheck": rc, "notes": list(row.get("notes") or []) + notes,
            "why": f"{row.get('why')}; a second sample holds {len(confirmed)} of the {len(reg)} regression(s), "
                   f"{len(alone)} of the first sample only kept as notes"}


def invalid_recheck(run, law: str, slot: str, judged: dict, cfg: dict, where: dict, what: str) -> str:
    """A candidate's re-check answer under `slot` that fails validation (`judged` is `spec_failed`): the re-check
    did not take place, so the answer judges nothing of the candidate, which is neither kept nor rolled back
    for it. The slot is recorded failed, never adopted, and the failure counted in the law's infrastructure
    count (`note_infra`), never as a repair attempt; its cost stays charged. Returns "" while the count is
    within the limit (`infra_attempts` beyond the first), the caller then asking the same request from a new
    slot (`fresh_slot`), else why the review did not run: the law's retries are spent and the review stage
    holds it for the operator (`hold_reason`)."""
    problems = "; ".join(str(x) for x in judged.get("problems") or [])[:200]
    _op_event(run, slot, "outcome", state="failed", why="its answer failed validation: never adopted; a new slot is asked")
    n = note_infra(run, law, "invalid_answer", f"{what} {slot} failed validation ({problems})", where)
    if n <= cfg.get("infra_attempts", 1):
        return ""
    return (f"its review's infrastructure retries are spent ({n} failure(s), limit {cfg.get('infra_attempts')} beyond the first; "
            f"held for the operator, never a repair attempt): {what} {slot} failed validation ({problems})")


def recheck_second(run, reviewer, law: str, rendered, key: str, op: str, cfg: dict, where: dict) -> tuple[str, tuple | None, str]:
    """The second sample of a re-check whose first, asked on `rendered` (input key `key`) under the slot `op`,
    reports a regression: the same request, anchored on the same earlier answer, sent once as an independent
    call under the slot beside the first's (`second_op`, a new slot after one that ended with no answer to
    adopt: `SAMPLE_ENDED`), or its stored answer adopted (a resumed re-check never pays for it twice), then
    judged. Returns ("answered", (slot, outcome, judgment), "") for a valid answer, or (status, None, why) when
    no answer can be judged, handled as the first sample's call is: nothing of the candidate is judged on its
    first sample alone, so the candidate is not kept. An answer that fails validation is no sample: it is
    asked again from a new slot, as the first sample's is (`invalid_recheck`), and once the law's
    infrastructure retries are spent the re-check is `unavailable`. A call not sent counts in the law's
    infrastructure count (`note_infra`) and is `unavailable`; a slot bound to another input is failed, never
    resent, and its successor asked once; a call of unknown outcome, or whose stored answer is lost, is
    `unavailable` (the operator reconciles an unknown one); an answer from another model and a request the
    API rejected stop every send of the run."""
    slot = fresh_slot(run, second_op(op), SAMPLE_ENDED)
    state, got = call(run, reviewer, law, rendered, key, slot)
    if state == "failed":                       # a stored answer of another input: never resent; its successor is asked
        slot = fresh_slot(run, second_op(op), SAMPLE_ENDED)
        state, got = call(run, reviewer, law, rendered, key, slot)
    while state == "answered":
        judged = judge_answer(reviewer, got, rendered, cfg["coverage"])
        if judged["disposition"] != "spec_failed":
            return "answered", (slot, got, judged), ""
        exhausted = invalid_recheck(run, law, slot, judged, cfg, where, "its re-check's second sample")
        if exhausted:
            return "unavailable", None, exhausted
        slot = fresh_slot(run, second_op(op), SAMPLE_ENDED)
        state, got = call(run, reviewer, law, rendered, key, slot)
    if state == "wrong_model":
        stop = stop_for(run, law, slot, got)
        return "unavailable", None, f"its re-check's second sample {slot} was answered by another model: stop `{stop['stop']}`"
    if state == "rejected":
        stop = rejection_stop(run, law, slot, got)
        return "unavailable", None, (f"the API rejected its re-check's second sample {slot} as such: every send of the run is "
                                     f"stopped (stop `{stop['stop']}`) until the operator acknowledges it")
    if state == "failed":
        return "fail", None, f"its re-check's second sample {slot} was bound to another input: failed, never resent"
    if state == "not_executed":
        n = note_infra(run, law, "not_executed", f"its re-check's second sample {slot} was not sent", where)
        return "unavailable", None, (f"its re-check's second sample {slot} was not sent: nothing judged (an infrastructure "
                                     f"failure, {n} of {cfg.get('infra_attempts')} retries beyond the first)")
    return "unavailable", None, (f"its re-check's second sample {slot} {state}: nothing judged"
                                 + (", reconcile it, it is never sent again" if state in ("held", "unknown") else ""))


def fresh_slot(run, op: str, ended: tuple = UNSENT) -> str:
    """The slot an initiator's next call of a law takes: `op` itself, unless it ended in a state of `ended`
    (by default `UNSENT`: not executed, or rejected by the API), when the first of its numbered successors
    (`op|r1`, `op|r2`, ...) that did not; a slot is never resent under its id."""
    ops, out, k = read_ops(run), op, 0
    while (ops.get(out) or {}).get("state") in ended:
        k += 1
        out = f"{op}|r{k}"
    return out


def _initiator(txn) -> str:
    """The initiator of a candidate's operations when its caller names none: the candidate itself (a
    repair names its attempt's, `review_repair.initiator`)."""
    return f"candidate:{txn.id}"


def review_hook(run, ledger, prior_status: dict[str, dict], plans: dict[str, list[str]], target: str | None = None,
                goal: str | None = None, initiator: str | None = None, adopt: tuple[str, ...] = ()):
    """The review check of a candidate (`review_non_regression`, a `candidate.Hook`), run with the
    candidate's library in force: for every law the change reaches (and `target`) that holds a
    credential, an exemption or an spec_finding result, an unchanged `check_key` passes; otherwise the law
    is rendered on the candidate, an unchanged input carried, a changed one reviewed again under the operation
    `initiator` (its stored answer adopted on a resume, a changed input failed, never resent), and the
    row staged in the candidate's copies, published only with the commit. A changed input is re-checked
    against the law's committed row (`after_recheck`); when that sample reports a regression and the reviewer
    takes two samples (`samples_of`), a second sample of the same request is asked (`recheck_second`, under
    the slot beside the first's) and a regression stands only when both hold it (`confirm_regressions`); a
    second sample that did not run is handled as the first's call is. An answer of either sample that fails
    validation is no re-check (`invalid_recheck`): the same request is asked again from a new slot
    (`RECHECK_ENDED`, `SAMPLE_ENDED`) within the law's infrastructure count, and the candidate is judged on
    the valid answer only; once the count is spent the review is `unavailable`. The law's review
    must be preserved: no regression on a rule part the candidate changed (`non_regression`). With `goal`
    `finding` the target is re-checked
    whole and must meet `repair_goal`. Other laws without a prior result are not reviewed: they become stale with the commit. A
    review that did not run (not sent, unknown, another model, rejected by the API) is `unavailable`, a
    failed one `fail`: neither commits. A request the export could not build, a call not sent, and an answer
    that fails validation count in the law's persistent infrastructure count (`note_infra`), never as a repair
    attempt; once its
    retries are spent the law's review is not attempted again here and the review stage holds it
    (`hold_reason`). A request the API rejected stops every send of the run (`rejection_stop`); the
    next attempt after the operator's acknowledgement sends from a new slot (`fresh_slot`). An
    operator's `rereview` is answered here when the law is reviewed: no carried row. A candidate
    re-verified on a newer production names the initiators of its earlier verifications (`adopt`):
    a slot of theirs answered on the very request asked now is adopted, never asked again."""
    from .candidate import CheckResult
    from ..loop import context_base, permission_only, plan_closure, semantic_inputs

    def hook(txn, aff) -> list:
        view, out = txn.view, []
        base = context_base(view.opts, semantic_inputs(view.opts))     # on the candidate's library: Core is named, not located
        laws = sorted(set(aff.laws) | ({target} if target else set()))
        try:
            reviewer = reviewer_for(run)
        except ReviewerUnavailable as e:
            return [CheckResult("review_non_regression", law, "unavailable", [str(e)]) for law in laws]
        cfg = config(run)
        impl = {"spec": str(reviewer.digest())}
        init = initiator or _initiator(txn)
        where, stage_id = {"candidate": txn.id}, (_stage(run) or {}).get("stage_id")
        res = lambda law, status, *why: out.append(CheckResult("review_non_regression", law, status, [str(w)[:300] for w in why if w]))
        for law in laws:
            if law not in plans or law not in txn.ledger.entries:
                res(law, "pass", "not in the ledger: nothing reviewed")
                continue
            was = prior_status.get(law) or {"ok": False, "class": "not_run"}
            whole = law == target and goal == "finding"
            if not whole and not was.get("ok") and was.get("class") != "spec_finding":
                res(law, "pass", f"no review credential before ({was.get('class')}): not reviewed here; it returns to the review "
                                 "stage's work once its rules change")
                continue
            plan = list(txn.ledger.entries[law].nodes)
            if run_stops(run):
                res(law, "unavailable", "the run's sends are stopped")
                continue
            if permission_only(view, law, txn.ledger):
                row = exempt_row(view, txn.reading, txn.ledger, law, base, where, stage_id, impl)
            elif was.get("class") in EXEMPTIONS:            # an exemption lost: a regression, decided with no call
                res(law, "fail", f"its exemption ({was['class']}) is lost: the law is no longer permission-only")
                continue
            else:
                roots = roots_of(view, txn.ledger, law)
                closure = plan_closure(view, plan)
                ck = check_key(view, txn.reading, law, plan, roots, None, impl["spec"], base)
                if not whole and (was.get("row") or {}).get("check_key") == ck:
                    res(law, "pass", "what its review depends on is unchanged")
                    continue
                common = (view, law, where, stage_id, plan, roots, closure, ck, impl, cfg["coverage"])
                spent = infra_failures(run, law)
                if spent > cfg.get("infra_attempts", 1):
                    res(law, "unavailable", f"its review did not run {spent} time(s): its infrastructure retries are spent "
                                            f"(limit {cfg.get('infra_attempts')} beyond the first); held for the operator")
                    continue
                earlier = earlier_for(run, reviewer, was.get("row"))
                try:
                    rendered, why = render_for(view, txn.reading, txn.ledger, law, reviewer, base, earlier)
                except ReviewerUnavailable as e:
                    n = note_infra(run, law, getattr(e.__cause__, "code", None) or "render_infrastructure", str(e), where)
                    res(law, "unavailable", f"{e} (an infrastructure failure, {n} of {cfg.get('infra_attempts')} retries beyond "
                                            "the first; never a repair attempt)")
                    continue
                if rendered is None:
                    row = _s_row(*common, disposition="spec_incomplete", why=why)
                else:
                    key = spec_input_key(rendered, reviewer, impl["spec"], base)
                    plain = plain_input_key(rendered, reviewer, impl["spec"], base)
                    prev = was.get("row") if (was.get("row") or {}).get("kind") in ("review", "carried") else None
                    if prev is not None and input_key_of(prev) == plain and prev.get("disposition") in CARRIED \
                            and not rereview_pending(view.review_states, law):
                        row = _carried_row(*common, plain, prev, row_sha(prev))
                    else:
                        ops = read_ops(run) if adopt else {}
                        op = next((o for o in (fresh_slot(run, op_id(a, law), RECHECK_ENDED) for a in adopt)
                                   if (ops.get(o) or {}).get("state") == "answered" and ops[o].get("request_sha") == rendered.request_sha
                                   and ops[o].get("spec_input_key") == key), None) or fresh_slot(run, op_id(init, law), RECHECK_ENDED)
                        exhausted = ""
                        while True:                   # an answer that fails validation is no re-check: asked again from a new slot
                            state, got = call(run, reviewer, law, rendered, key, op)
                            judged = judge_answer(reviewer, got, rendered, cfg["coverage"]) if state == "answered" else None
                            if judged is None or judged["disposition"] != "spec_failed":
                                break
                            exhausted = invalid_recheck(run, law, op, judged, cfg, where, "its re-check")
                            if exhausted:
                                break
                            op = fresh_slot(run, op_id(init, law), RECHECK_ENDED)
                        if exhausted:
                            res(law, "unavailable", exhausted)
                            continue
                        if state == "wrong_model":
                            stop = stop_for(run, law, op, got)
                            res(law, "unavailable", f"answered by another model: stop `{stop['stop']}`")
                            continue
                        if state == "rejected":
                            stop = rejection_stop(run, law, op, got)
                            res(law, "unavailable", f"the API rejected its review request {op} as such: every send of the run is "
                                                    f"stopped (stop `{stop['stop']}`) until the operator acknowledges it")
                            continue
                        if state == "failed":
                            res(law, "fail", f"its operation {op} was bound to another input: failed, never resent")
                            continue
                        if state == "not_executed":
                            n = note_infra(run, law, "not_executed", f"its review call {op} was not sent", where)
                            res(law, "unavailable", f"its review call {op} was not sent: nothing judged (an infrastructure failure, "
                                                    f"{n} of {cfg.get('infra_attempts')} retries beyond the first)")
                            continue
                        if state != "answered":
                            res(law, "unavailable", f"its review call {op} {state}: nothing judged")
                            continue
                        row = _judged_row(*common, rendered, key, op, got, judged, call_files(run, op))
                        if plain != key:
                            row["plain_input_key"] = plain
                        if was.get("row"):
                            first = row
                            row = after_recheck(run, was["row"], first, json.loads(got.text), rendered, cfg["coverage"])
                            if row["recheck"]["regressions"] and samples_of(reviewer) > 1:
                                state, two, why = recheck_second(run, reviewer, law, rendered, key, op, cfg, where)
                                if two is None:
                                    res(law, state, why)
                                    continue
                                slot, got1, judged1 = two
                                second = _judged_row(*common, rendered, key, slot, got1, judged1, call_files(run, slot))
                                row = confirm_regressions(row, first, second, json.loads(got1.text), rendered.context)
            emit(view.review_evidence_file, view.review_states, law, row)
            if row["kind"] != "carried":
                consume_rereview(view.review_states, law, row)
            txn.review_touched.add(law)
            if row["disposition"] == "spec_failed":
                res(law, "fail", f"its review failed: {row.get('why')}")
                continue
            ok, why = repair_goal(was, row) if whole else non_regression(was, row)
            res(law, "pass" if ok else "fail", why, *[f"{f.get('kind')}: {f.get('reason') or f.get('detail') or ''}" for f in row.get("findings", [])[:2]])
        return out
    return hook


def counts(run, ledger) -> dict[str, list[str]]:
    """The laws by their review standing, for the report: accepted `spec_clear` (strict: no
    `spec_conditional` reached), accepted under a review condition (its own `spec_conditional` or one
    inherited), permission laws generated and not reviewed (with `via_readers`, a derived label only,
    where a reader with an `spec_clear` credential reaches it), awaiting review, a finding to repair,
    held for the operator, reviews incomplete or failed; and, for each accepted law, the exemptions it
    reaches (`exemption_dependencies`), never counted among the reviewed. A test stand-in's
    acceptances are counted apart (`test_credentials`) and as nothing else. Under `review: required`
    it adds the operator's lists of the current rows (`operator_lists`): `parameter_disputes`,
    `corpus_questions` and `reading_dependent`."""
    keys = ("spec_clear", "spec_conditional", "generated_not_reviewed", "via_readers", "awaiting_review", "review_repair",
            "review_held", "spec_incomplete", "spec_failed", "test_credentials", "exemption_dependencies")
    out = {k: [] for k in keys}
    if not required(run):
        return out
    if config(run).get("test_only"):                  # a test stand-in's credentials are never counted as reviews
        out["test_credentials"] = sorted(l for l, e in ledger.entries.items() if e.state == "accepted")
        return {**out, **operator_lists(run, ledger)}
    w = work(run, ledger)
    for law, e in ledger.entries.items():
        if e.state == "accepted":
            s = status(run, ledger, law)
            if not s["ok"]:
                continue                                  # its acceptance no longer holds: revoked at the next acceptance pass
            out["exemption_dependencies"] += [f"{law} <- {d['law']} ({d['type']}, credential {d['credential'][:16]})"
                                              for d in s.get("exemption_dependencies", [])]
            if s["class"] == "not_applicable_permission":
                out["generated_not_reviewed"].append(law)
                if any(own_status(run, ledger, r)["class"] == "spec_clear" for r in readers(run, ledger, law)):
                    out["via_readers"].append(law)
            elif s.get("strict"):
                out["spec_clear"].append(law)
            else:
                out["spec_conditional"].append(law)
        else:
            cls = own_status(run, ledger, law)["class"] if (run.review_states.get(law) or {}).get("last") else None
            if cls in ("spec_incomplete", "spec_failed"):
                out[cls].append(law)
            if (run.review_states.get(law) or {}).get("held") and e.state == "blocked":
                out["review_held"].append(law)
    out["awaiting_review"] = sorted(set(w["review"]) | set(w["exempt"]))
    out["review_repair"] = list(w["repair"])
    return {**{k: sorted(v) for k, v in out.items()}, **operator_lists(run, ledger)}


def _corpus_source(x: dict):
    bd = x.get("behaviour_difference") if isinstance(x.get("behaviour_difference"), dict) else {}
    return x.get("corpus_source") or bd.get("corpus_source")


def question_key(x: dict) -> str:
    """A corpus question's text key: its reason (else its situation), case and spacing ignored."""
    bd = x.get("behaviour_difference") if isinstance(x.get("behaviour_difference"), dict) else {}
    return " ".join(str(x.get("reason") or bd.get("situation") or "").split()).casefold()


def corpus_questions(rows: dict[str, dict]) -> list[dict]:
    """The corpus questions of the laws' rows (`rows`: law → row), each listed once by its source and
    its text key (`question_key`), with the laws it touches and how often it was raised."""
    out: dict[tuple, dict] = {}
    for law, row in sorted(rows.items()):
        for x in row.get("corpus_questions") or []:
            if not isinstance(x, dict):
                continue
            k = (str(_corpus_source(x)), question_key(x))
            q = out.setdefault(k, {"corpus_source": _corpus_source(x), "question": " ".join(str(x.get("reason") or "").split()),
                                   "laws": [], "occurrences": 0})
            q["occurrences"] += 1
            if law not in q["laws"]:
                q["laws"].append(law)
    return [out[k] for k in sorted(out)]


def _flat_key(text) -> str:
    return " ".join(str(text or "").split()).casefold()


def _conditional_row(law: str, x: dict) -> dict:
    return {"law": law, "item": x.get("item") or x.get("kind"), "location": x.get("location"), "reason": x.get("reason")}


def _behaviour(x: dict) -> dict:
    return x.get("behaviour_difference") if isinstance(x.get("behaviour_difference"), dict) else {}


def conditional_groups(rows: dict[str, dict]) -> dict[str, list[dict]]:
    """The conditional differences of the laws' rows (`rows`: law → row), grouped for the operator:
    `reading_dependent` by each open premise's pending entry (`entry`), or by its question's text (case
    and spacing ignored) when it names no entry. A difference is listed under every group it depends
    on. Each group: its key fields, the question as first given, the laws, the differences (`rows`)
    and how often it was raised."""
    reading: dict[tuple, dict] = {}

    def add(groups, k, head, law, x):
        g = groups.setdefault(k, {**head, "laws": [], "rows": [], "occurrences": 0})
        g["occurrences"] += 1
        if law not in g["laws"]:
            g["laws"].append(law)
        g["rows"].append(_conditional_row(law, x))
    for law, row in sorted(rows.items()):
        for x in row.get("reading_dependent") or []:
            if not isinstance(x, dict):
                continue
            opens = [p for p in _behaviour(x).get("words_premises") or [] if isinstance(p, dict) and p.get("basis") == "open"]
            for p in opens or [{}]:
                entry = p.get("entry") if isinstance(p.get("entry"), str) and p.get("entry") else None
                k = ("entry", entry) if entry else ("question", _flat_key(p.get("question")))
                add(reading, k, {"entry": entry, "question": " ".join(str(p.get("question") or "").split())
                                 or "(the difference names no open premise)"}, law, x)
    order = lambda k: (k[0] != "entry", k[0], k[1] or "")
    return {"reading_dependent": [reading[k] for k in sorted(reading, key=order)]}


def conditional_lines(lists: dict) -> list[str]:
    """The operator's lines for the conditional groups (`conditional_groups`), one per group, each
    stating the limitation of the check that made it conditional."""
    def where(g):
        return ", ".join(f"`{r['law']}` {r['item']} at {_where_in_rules(r['location'])}" for r in g["rows"][:6]) + (
            f" and {len(g['rows']) - 6} more" if len(g["rows"]) > 6 else "")
    out = []
    for g in lists.get("reading_dependent") or []:
        head = (f"open reading entry `{g['entry']}`" if g["entry"] else "open reading question (no pending entry)")
        out.append(f"{head} for your decision: \u201c{g['question'][:300]}\u201d — the spec reviewer describes {len(g['rows'])} behaviour difference(s) "
                   f"that hold only on a reading of it: {where(g)}; they are not findings and drive no repair; "
                   f"{LIMITATION}")
    return out


def operator_lists(run, ledger) -> dict[str, list[dict]]:
    """What the current review rows leave to the operator apart from the findings, for the run's report:
    `parameter_disputes` (each with its law, for the parameter review), `corpus_questions` (each once
    for the run, `corpus_questions`), and `reading_dependent` (grouped by what they depend on,
    `conditional_groups`). None drives a repair or changes a disposition."""
    rows = {}
    for law in sorted(ledger.entries):
        if not ((run.review_states or {}).get(law) or {}).get("last"):
            continue
        s = own_status(run, ledger, law)
        if s["class"] in CARRIED and s.get("row"):
            rows[law] = s["row"]
    disputes = [{"law": law, "item": x.get("item") or x.get("kind"), "location": x.get("location"), "parameters": _parameters(x),
                 "reason": x.get("reason")}
                for law, row in rows.items() for x in row.get("parameter_disputes") or [] if isinstance(x, dict)]
    return {"parameter_disputes": disputes, "corpus_questions": corpus_questions(rows), **conditional_groups(rows)}


def transition_refusals(snap: dict, run_dir: Path | None = None) -> list[str]:
    """Why no stage transition may be made on a run's committed snapshot: a review call whose outcome
    is unknown, a stop of the run's sends not acknowledged."""
    out = [f"`{law}`: a property call with no known outcome (reconcile it first)"
           for law, st in sorted((snap.get("review_states") or {}).items()) if st.get("pending_call")]
    if run_dir is not None:
        out += [f"`{o.get('law')}`: review call {op} has no known outcome (reconcile it first)"
                for op, o in sorted(read_ops(Path(run_dir)).items()) if o.get("state") in UNRESOLVED]
        out += [f"the run's sends are stopped run-wide: stop `{x['stop']}` ({x.get('reason')}: {str(x.get('why', ''))[:200]}) "
                "is not acknowledged" for x in run_stops(Path(run_dir))]
    return out


from . import review_spec as _review_spec      # noqa: E402  (the production reviewer and its stand-in register themselves)
_review_spec.register()
