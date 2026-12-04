"""The rule review of a run whose acceptance policy says `review: required`: every law's rules are
reviewed by the registered reviewer, after generation and before the law is label-checked, and a law
is accepted only when its review and its label route both allow it.

Reason: the label check judges a rule only on the recordings the data has; the review compares the
rules with the law's own words, so a rule that fits its recordings and misreads its law is not
accepted.

The reviewer (production v1: S, `s_review`). One call of a second vendor's model is shown the law,
its definitions, the conventions, the atom table and the law's rules as Lean evaluates them, and
answers with a decomposition and ratings; the harness judges the answer by fixed rules
(`reviewer.judge`): invalid as a whole (`s_failed`), or its findings and holes and a disposition:
`s_clear` (no finding, no hole), `s_conditional` (no finding, at least one substantive assessment,
and only holes the review may leave open, `s_checks.bounded_hole`), `s_finding`, `s_incomplete`
(another hole, or a request not sent: a render defect, an input beyond the reviewer's bound),
`s_failed`. The coverage policy of every new run is `bounded`; `strict`, under which any hole is
`s_incomplete`, is the policy of runs fixed before it was retired, read and replayed as they were. A
permission-only law is not reviewed: its exemption is `not_applicable_permission`. Certified:
`s_clear`, `s_conditional`, `not_applicable_permission` (`CERTIFIED`); `s_conditional` is counted
apart and carried, as a condition, to every law that reaches it.

A finding is a behaviour difference S describes: a situation the words and the rules decide
differently, its quotes, locations, parameters and approved readings valid against what S was shown;
it is never a confirmed counterexample, and the review is a model assessment. The disposition, the
credentials, acceptance and repair stand on the findings and holes alone. The row keeps beside them
what the judgment gives apart (`JUDGED_LISTS`): notes, approved minor differences and warnings
(recorded only); parameter disputes (listed for the operator's parameter review); corpus questions
(listed once for the run by their source and question, `corpus_questions`); clusters (the findings
are kept in cluster order, every finding present); the candidate findings of an answer that
failed validation, which are never findings; and the conditional differences, which hold only on a
reading the shown material leaves open (`reading_dependent`): listed for the operator, grouped by the
pending readings entry or the open question they depend on (`conditional_groups`), never repaired.
That S gives under the open premise's other meaning a verdict other than the words' is a necessary
check only: it does not show that the other meaning is one the words reasonably bear. Each
conditional difference also adds a hole (`s_checks.CONDITIONAL_HOLE`) that keeps the row from clear,
and so does an open premise whose other meaning gives the words' own verdict, a contradiction inside
the answer (`s_checks.INCONSISTENT_HOLE`, listed with the other holes and never bounded); a repair is
never shown either hole nor measured on it (`repair_holes`, `repair_disposition`).

Keys. `check_key`: what the review of a law depends on, cheap to compute: the law's roots and plan,
the dependency context of every node of its plan closure (records, files, concepts, reading values),
the library of a rule-set operator, the reviewer's implementation digest and, when any applies, the
digest of the operator's readings entries on the laws of its plan closure (`readings_digest`). `s_input_key`: what one
call is asked on: the rendered request's digest, the model, the effort, the output bound, the
implementation digest (the prompt, the schema, the renderer and the checks among it), Core and the
ontology. A stale row (its `check_key` changed) is rendered again; when its `s_input_key` is the last
row's, a `carried` row reuses that row's judgment (`s_clear`, `s_conditional`, `s_finding` or
`s_incomplete`), with no call: it names the row it carries and the original call's kept evidence (its
call directory, response, rules and context), and it is a reuse of that one answer, never a new
sample. An operator's `rereview` of a law (`rereview`, recorded with who and why in the law's state)
makes its next review, in the review stage or in a candidate's check, send a fresh call instead.

Rows. `review_evidence.jsonl` in the run's directory holds rows of `schema` `s_review/1` and `source`
`behaviour_property`, of the kinds `review` (one call's judgment, or a request not sent), `carried`
(an unchanged input: it names the `review` row it carries) and `exempt` (a permission-only law); no
other row is read. A law's committed snapshot points at its last row (`review_states[law]["last"]`)
and, when that row certifies, at it as its certificate. A row counts only through those pointers and
only while its key equals the key computed now. A candidate stages its rows and pointers in its own
copies, published with its commit in one journal, or never.

Operations. Every call is an operation of the run's operations log (`review_operations.jsonl` of
each iteration directory, read as one), append only, never rolled back with a candidate, its call's
files beside it (`review_calls/`): its id names its initiator (`stage:<stage>:<law>:<n>`, or a
repair's `repair:<target>:review:<n>` or `repair:<target>:label:<n>`), the law reviewed and the sample;
it is bound to its request digest and input key before anything is sent. A slot with a stored answer
is adopted, never sent again; a slot whose outcome is not known waits for the operator's reconcile; a
slot asked again on another input is failed and counted, never resent under its id.

The candidate's review check (`review_hook`). For every law a change reaches that holds a
credential, an exemption or a finding result: an unchanged `check_key` passes; otherwise the law is
rendered on the candidate, an unchanged input carried, a changed input reviewed again inside the candidate, and the
row must not regress. Where the reviewer offers it (`anchoring`), that re-review is anchored on the law's
committed row: the reviewer is shown the items of that row's answer (`earlier_for`) and assesses them
again under their ids, and the new row is compared with the old one by id (`s_checks.anchored_changes`);
whether the input changed is decided on the request without those items (`plain_input_key`), which an
anchored row records beside its own key (`plain_input_key`, read by `input_key_of`). A first review, in
the review stage, is never anchored. Regression (`non_regression`): `s_clear` stays `s_clear`, `s_conditional` gains no new hole,
one of the same kind on an overlapping span of the same words or with the same key being no new hole
(`new_holes`), an exemption stays. A failed, unknown or unsent review keeps the candidate from committing. A law
with no prior result is not reviewed there: it becomes stale with the commit and returns to the review
stage's work.

Limits (persistent): `property_failures` (answers judged `s_failed`, or an answered operation failed
on a changed input: `property_attempts`), in `review_states`; the infrastructure count (a call not
executed or of unknown outcome, a stored answer lost, a request the export or the renderer's
infrastructure could not build: `infra_attempts` beyond the first), `review_states`' `infra_failures`
plus the law's rows of the run's append-only infrastructure log (`review_infra.jsonl`), which no
resume, candidate or rollback resets (`infra_failures`). A render defect or an input beyond the bound
is no infrastructure failure: it is the row `s_incomplete`. An answer from another model, and a
request the API rejected as such (400, 404, 422, not executed: `api_rejected`), stop every send of
the run (one stop row of the usage file), never a law's failure, until the operator acknowledges the
stop; the rejected slot is settled at what its evidence shows and never resent under its id, and the
law's next review sends from a new slot, its law unchanged. A rejection whose execution is not known
is an unknown outcome: the operator reconciles it.

The reviewer is an implementation registered by name (`register`), fixed when the run first enters a
review stage and kept for the run's life (`fix_reviewer`, `entry_refusal`); the first stage's policy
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
import time
from pathlib import Path
from typing import Callable

from ..store import jsonl

SCHEMA = "s_review/1"
SOURCE = "behaviour_property"
EVIDENCE_FILE = "review_evidence.jsonl"
#: The operations log, one per iteration directory (`iter-NNN/review_operations.jsonl`), read in
#: iteration order as one log; with the calls' directories (`iter-NNN/review_calls/`) it lies where no
#: candidate's rollback and no check of the production tree reaches.
OPERATIONS_FILE = "review_operations.jsonl"
CALLS_DIR = "review_calls"
#: Beside each call's files: the rules block of the request as S was shown it, and the context its
#: answer is judged on (`Rendered.rules`, `Rendered.context`), kept for the repair that answers it.
RULES_FILE = "rules.md"
CONTEXT_FILE = "s_context.json"
#: The run's append-only log of the review's infrastructure failures that no call records.
INFRA_FILE = "review_infra.jsonl"
#: The stop reason of a request the API rejected as such.
REJECTED_STOP = "api_rejected"
CERTIFIED = ("s_clear", "s_conditional", "not_applicable_permission")
DISPOSITIONS = ("s_clear", "s_conditional", "s_incomplete", "s_finding", "s_failed", "not_applicable_permission")
#: The dispositions a later row may carry when its input did not change: a judgment of the words
#: against the same request; a failed or unsent review is never carried.
CARRIED = ("s_clear", "s_conditional", "s_finding", "s_incomplete")
#: The outcomes of an operation whose execution is not known: its law waits for the operator's reconcile.
UNRESOLVED = ("pending", "unknown")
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
                 "implementation": lambda v: v is None or (isinstance(v, dict) and set(v) == {"s"} and isinstance(v["s"], str)
                                                           and bool(v["s"])),
                 "coverage": lambda v: v in COVERAGE_POLICIES,
                 "test_only": lambda v: isinstance(v, bool),
                 "repair_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 0,
                 "property_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 1,
                 "infra_attempts": lambda v: isinstance(v, int) and not isinstance(v, bool) and v >= 1}

#: The reviewer implementations this harness knows, by name: a factory giving an object with
#: `test_only`, `model`, `effort`, `max_output_tokens`, `input_bytes`, `digest() -> str`, `refusal() ->
#: str | None`, `prepare(view, reading, ledger, law, base) -> rendered` (`prompt`, `context`,
#: `request_sha`, `bytes`, `defects`; or `RenderRefused`), `send(run, rendered, call_dir, label, stop_fields) ->
#: outcome` (`state` answered|not_executed|unknown|wrong_model, `text`, `served_model`, `cost_usd`,
#: `response_path`, `response_sha`, `usage_request`, `invalid`, `rejected`, `detail`), `recover(call_dir, opts) ->
#: outcome | None` and
#: `judge(text, rendered, policy, status) -> {problems, findings, holes, disposition}` and, optionally, the
#: lists of `JUDGED_LISTS`. S registers `s` and its stand-in `s-test` (`s_review.register`).
IMPLEMENTATIONS: dict[str, Callable[[], object]] = {}

#: The lists a judgment may give beside its findings and holes, each kept in the review row as given and
#: none of them read by a disposition, a credential, an acceptance, a repair or the correspondence of old
#: findings: `notes` (differences S assessed without establishing a behaviour difference),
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
LIMITATION = ("that S gives under the open premise's other meaning a verdict other than the words' is a necessary check "
              "only: it does not show that the other meaning is one the words reasonably bear")


class ReviewerUnavailable(RuntimeError):
    """The reviewer or the check did not run. `executed` is False when nothing was sent (another
    attempt may be made), None when that is not known (never sent again: the operator reconciles it)."""

    def __init__(self, msg: str, executed: bool | None = False):
        super().__init__(msg)
        self.executed = executed


class WrongChannel(ReviewerUnavailable):
    """An answer from another model (`wrong_model`) or channel (`wrong_channel`) than the run fixed:
    executed and settled, never adopted and never sent again; every real send of the run stops,
    persistently, until the operator acknowledges the stop. `stop` is the stop row the reviewer wrote
    with the call's settlement (`budget.Budget.settle`), or None when the harness writes it."""

    def __init__(self, msg: str, reason: str = "wrong_model", stop: dict | None = None):
        super().__init__(msg, executed=True)
        self.reason = reason if reason in ("wrong_model", "wrong_channel") else "wrong_model"
        self.stop = stop


class RenderRefused(RuntimeError):
    """A law's request was not rendered (`code`: why). The renderer's own refusal is taken as well."""

    def __init__(self, code: str, msg: str = ""):
        super().__init__(msg or code)
        self.code = code


def _refused_types() -> tuple:
    try:
        from .s_render import RenderRefused as theirs
    except ImportError:
        return (RenderRefused,)
    return (RenderRefused, theirs)


def register(name: str, factory: Callable[[], object]) -> None:
    IMPLEMENTATIONS[name] = factory


def _sha(x) -> str:
    return hashlib.sha256(json.dumps(x, sort_keys=True, ensure_ascii=False, default=str).encode()).hexdigest()


def _now() -> str:
    return time.strftime("%Y-%m-%dT%H:%M:%S")


# -- the run's policy --------------------------------------------------------------------------------

def implementation_digest(name: str | None) -> dict | None:
    """The registered implementation's digest as a stage's policy fixes it (`{"s": digest}`), or None
    when `name` is not registered."""
    if not name or name not in IMPLEMENTATIONS:
        return None
    return {"s": str(IMPLEMENTATIONS[name]().digest())}


def own_refusal(name: str, ontology=None) -> str | None:
    """Why the registered implementation `name` says it may not be used (its `refusal`, given the
    run's `ontology` when known), or None."""
    why = getattr(IMPLEMENTATIONS[name](), "refusal", None)
    return (why(ontology) if ontology is not None else why()) if callable(why) else None


def config_of(opts) -> dict:
    """The review configuration a new run fixes in its first stage from its options: the coverage
    policy and the limits. It fixes no reviewer: the run's first review entry does (`fix_reviewer`)."""
    get = (lambda k, d=None: opts.get(k, d)) if isinstance(opts, dict) else (lambda k, d=None: getattr(opts, k, d))
    return {"reviewer": None, "implementation": None, "coverage": get("review_coverage", DEFAULT_COVERAGE), "test_only": False,
            **{k: get(f"review_{k}", v) for k, v in DEFAULT_LIMITS.items()}}


def fix_reviewer(cfg: dict, name: str) -> dict:
    """The review configuration `cfg` with the reviewer `name` fixed: its name, the registered
    implementation's digest now and whether it is a test stand-in; the coverage and limits kept."""
    return {**cfg, "reviewer": name, "implementation": implementation_digest(name), "test_only": is_test_only(name)}


def entry_refusal(cfg: dict, name: str | None, ontology=None) -> str | None:
    """Why a review stage may not be entered, naming the reviewer `name` (None: none named), under the
    review configuration `cfg` of the stage it leaves, or None. While the run's reviewer is not fixed,
    the entry fixes it and must name a registered implementation; once fixed, a name given must be it,
    and it must be registered as it was fixed (`reviewer_refusal_of`)."""
    fixed = cfg.get("reviewer")
    if fixed is None:
        if not name:
            return ("the run's reviewer is fixed when it first enters its review stage, and none is named: give "
                    "--behaviour_reviewer <a registered implementation>")
        if name not in IMPLEMENTATIONS:
            return f"the reviewer `{name}` is not registered in this harness"
        return own_refusal(name, ontology)
    if name and name != fixed:
        return f"a run keeps its reviewer once its review stage fixed it (`{fixed}`, named `{name}`); start a new run id"
    return reviewer_refusal_of(cfg, ontology)


def is_test_only(name: str | None) -> bool:
    """Whether a registered implementation is a test stand-in (`test_only`): its rows carry the test
    credential, which no production run accepts, and a run that names it accepts nothing else."""
    return bool(name and name in IMPLEMENTATIONS and getattr(IMPLEMENTATIONS[name](), "test_only", False))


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


def reviewer_refusal_of(cfg: dict, ontology=None) -> str | None:
    """Why the reviewer a review configuration fixed cannot be used now: none named, not registered,
    or another implementation than the one fixed."""
    name = cfg.get("reviewer")
    if not name:
        return "the run's reviewer is not fixed yet: it is fixed when the run first enters its review stage"
    if name not in IMPLEMENTATIONS:
        return f"the run's reviewer `{name}` is not registered in this harness"
    if implementation_digest(name) != cfg.get("implementation"):
        return f"the registered reviewer `{name}` is another implementation than the run fixed: a run keeps its reviewer for its life"
    if is_test_only(name) != bool(cfg.get("test_only")):
        return f"the reviewer `{name}` is {'a test stand-in' if is_test_only(name) else 'a production reviewer'}, and the run fixed the other"
    return own_refusal(name, ontology)


def reviewer_refusal(run) -> str | None:
    return reviewer_refusal_of(config(run), getattr(getattr(run, "opts", None), "ontology", None))


def reviewer_for(run):
    why = reviewer_refusal(run)
    if why:
        raise ReviewerUnavailable(why, executed=False)
    return IMPLEMENTATIONS[config(run)["reviewer"]]()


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
    renderer's code, or the state of a candidate's call that did not run), in the run's append-only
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
    """The review rows of an evidence file, by digest: only `schema` s_review/1 and `source`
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
    disp = "not_applicable_permission" if not bad else "s_incomplete"
    return _row(law, "exempt", where, stage_id, credential(config(view)), roots=[], plan=sorted(plan),
                check_key=check_key(view, reading, law, plan, [], None, impl["s"], base, kind="exempt"),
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
    impl = implementation_digest(config(run).get("reviewer"))
    if row.get("impl") != impl:
        return out("stale", "the reviewer's implementation is not the one the row was made with", row=row)
    base = base or context_base(run.opts, semantic_inputs(run.opts))
    reading = reading or Reading(run.reading_file)
    key = check_key(run, reading, law, list(e.nodes), row.get("roots") or [], None, impl["s"], base,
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
    `strict` when its own is `s_clear` and no reached law is `s_conditional`; `inherited_from`, the
    reached laws whose credential is `s_conditional` (a condition carried to this law). A reached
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
        if s["class"] == "s_conditional":
            inherited.append(dep)
        elif s["class"] in EXEMPTIONS:
            exempt.append({"type": s["class"], "law": dep, "credential": row_sha(s["row"]), "check_key": s["row"].get("check_key")})
    return {"ok": True, "class": own["class"], "strict": own["class"] == "s_clear" and not inherited, "inherited_from": inherited,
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
    """The review condition of every accepted law that reaches an `s_conditional` law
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
    open_ = [op for op, o in read_ops(run).items() if o.get("law") == law and o.get("state") in UNRESOLVED]
    if open_ or st.get("pending_call"):
        return (f"a review call has no known outcome ({', '.join(open_) or st['pending_call'].get('workdir')}): reconcile it; "
                "it is never sent again")
    n = infra_failures(run, law)
    if n > cfg.get("infra_attempts", 1):
        return (f"the reviewer did not run {n} time(s): its retries are spent "
                f"(limit {cfg.get('infra_attempts')} beyond the first)")
    cls = s["class"]
    if cls == "s_failed" and int(st.get("property_failures", 0)) >= cfg.get("property_attempts", 1):
        return (f"its review failed {st.get('property_failures')} time(s) (limit {cfg.get('property_attempts')}): "
                f"{str(s.get('why', ''))[:200]}")
    if cls in ("s_incomplete", "damaged", "unavailable"):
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
        if s["class"] in ("not_run", "stale", "s_failed") or ((run.review_states or {}).get(law) or {}).get("rereview"):
            out["review"].append(law)
        elif s["class"] == "s_finding":
            findings.append(law)
    out["repair"] = ([law for law in label_repair.awaiting(run, ledger) if own_status(run, ledger, law)["class"] == "s_finding"]
                     if training_data.written(run.dir) else findings)
    out["exempt"] = [law for law in candidates(run, ledger, permissions=True)
                     if own_status(run, ledger, law)["class"] in ("not_run", "stale")]
    return out


def route_holds(run, ledger, to_user: list[str]) -> list[str]:
    """Each law whose review waits for the operator on its own account (`hold_reason` without the
    run's stops, which pause the whole run until acknowledged) is blocked on its decision token.
    Returns the laws blocked."""
    if not required(run):
        return []
    out = []
    for law in candidates(run, ledger) + candidates(run, ledger, permissions=True):
        why = hold_reason(run, law, own_status(run, ledger, law), run_wide=False)
        if why:
            ledger.block(law, [f"decision:{law}"], [f"review: {why}"])
            run.review_states.setdefault(law, {})["held"] = why
            to_user.append(f"`{law}`: held for you — {why}")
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

def operations_files(run_or_dir) -> list[Path]:
    """The run's operations logs, in iteration order."""
    d = Path(run_or_dir if isinstance(run_or_dir, (str, Path)) else run_or_dir.dir)
    return sorted(d.glob(f"iter-*/{OPERATIONS_FILE}"))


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
            out[op].update({k: v for k, v in r.items() if k not in ("event", "op", "law", "request_sha", "s_input_key", "call_dir")})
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
EVIDENCE_FIELDS = ("call_dir", "response_path", "rendered_rules", "s_context")


def call_files(run, op: str) -> dict:
    """The kept evidence of the operation `op`, as paths relative to the run: its call directory and
    response (`call_dir`, `response_path`), and its rules block and context (the row's `rendered_rules`
    and `s_context`), each only when its file exists."""
    o = read_ops(run).get(op) or {}
    rel = o.get("call_dir")
    if not rel:
        return {}
    out = {"call_dir": rel}
    if o.get("response_path") and (Path(run.dir) / o["response_path"]).is_file():
        out["response_path"] = o["response_path"]
    for k, name in (("rendered_rules", RULES_FILE), ("s_context", CONTEXT_FILE)):
        if (Path(run.dir) / rel / name).is_file():
            out[k] = str(Path(rel) / name)
    return out


def s_input_key(rendered, reviewer, impl: str, base: dict) -> str:
    """What one call is asked on: the digest of the request's whole text (the rendered prompt sent as
    it is), the model, the effort, the output bound, the implementation digest (`s_review.digest`: the
    prompt, the schema, the renderer, the checks and the reviewer's constants), Core and the ontology."""
    return _sha({"request": rendered.request_sha, "model": getattr(reviewer, "model", None), "effort": getattr(reviewer, "effort", None),
                 "max_output_tokens": getattr(reviewer, "max_output_tokens", None), "impl": impl, "core": base.get("core"),
                 "ontology": base.get("ontology")})[:32]


#: What an outcome says of its cost beside `cost_usd`, recorded with the operation's outcome when given: where
#: the settled cost comes from (`cost_source`: `provider_usage`, or `reservation` when the charge could not be
#: priced), the price tier of a cost priced from usage (`tier`), and the input tokens the call was reserved at
#: (`input_tokens_counted`).
COST_FIELDS = ("cost_source", "tier", "input_tokens_counted")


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
    transport refused before sending, a failed token count included (`session.CallRefused`), is
    `not_executed`: an infrastructure failure, never a finding or a hole. A budget pause (`RunPaused`)
    is raised after the slot is recorded not executed."""
    from ..store.budget import RunPaused
    have = read_ops(run).get(op)
    if have is not None:
        if have["state"] in UNRESOLVED:
            return "held", None
        if have["state"] in UNSENT:                     # it never ran: nothing to adopt or fail; a new slot is the caller's
            return have["state"], None
        if have.get("request_sha") != rendered.request_sha or have.get("s_input_key") != key:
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
    _op_event(run, op, "open", law=law, request_sha=rendered.request_sha, s_input_key=key, call_dir=str(d.relative_to(run.dir)),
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
    not completed, or cut off) is `s_failed`, billed and never adopted. The kept response's status is
    judged again by the reviewer's checks (a stand-in's outcome carries none: `completed`)."""
    if getattr(got, "invalid", None):
        return {"problems": [f"the call's answer is invalid: {got.invalid}"], "findings": [], "holes": [], "disposition": "s_failed"}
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
    return _s_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, s_input_key=key, operation=op, **(files or {}),
                  request_sha=rendered.request_sha, answer_sha=getattr(got, "response_sha", None),
                  served_model=getattr(got, "served_model", None), problems=problems,
                  findings=in_cluster_order(found, lists["clusters"]), holes=list(judged.get("holes") or []), **lists,
                  disposition=judged["disposition"], why="; ".join(str(x) for x in problems[:3]))


def _carried_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, key, prev: dict, prev_sha: str) -> dict:
    """A row reusing the judgment of the review row `prev` carries (or `prev` itself): it names that row
    (`carries`), its operation and the original call's kept evidence (`EVIDENCE_FIELDS`), and is marked a
    reuse (`reuse`: no call, no new sample), with the judgment's findings, holes and other lists."""
    origin = prev.get("carries") or prev_sha
    return _s_row(view, law, where, stage_id, plan, roots, closure, ck, impl, policy, s_input_key=key, carries=origin,
                  operation=prev.get("operation"), request_sha=prev.get("request_sha"), answer_sha=prev.get("answer_sha"),
                  served_model=prev.get("served_model"), findings=prev.get("findings", []), holes=prev.get("holes", []),
                  **{k: prev[k] for k in JUDGED_LISTS if k in prev},
                  **{k: prev[k] for k in EVIDENCE_FIELDS if prev.get(k)}, reuse=True, disposition=prev["disposition"],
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


def render_for(view, reading, ledger, law: str, reviewer, base: dict, earlier: dict | None = None) -> tuple[object | None, str | None]:
    """The law's rendered request on the library in force (anchored on `earlier`, the items of an
    earlier answer, when given: `earlier_for`), or None with the code of why it is not sent
    (`s_incomplete`): a render defect, an input beyond the bound, any other refusal of the renderer;
    `ReviewerUnavailable` for a refusal of `INFRA_RENDER`."""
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
    from .s_review import size_of
    bound = getattr(reviewer, "input_bytes", None)
    if bound is None or size_of(rendered) > bound:
        return None, f"input_too_large: {size_of(rendered)} bytes, bound {bound}"
    return rendered, None


def plain_input_key(rendered, reviewer, impl: str, base: dict) -> str:
    """`s_input_key` of the request a review not anchored on an earlier answer would send on the same
    inputs (the render's `plain_sha`; the request itself when it has none): what decides whether a
    law's input changed, so an anchored request on unchanged inputs carries the earlier row."""
    from types import SimpleNamespace
    return s_input_key(SimpleNamespace(request_sha=getattr(rendered, "plain_sha", None) or rendered.request_sha), reviewer, impl, base)


def input_key_of(row: dict) -> str | None:
    """The input key a row's judgment was asked on, read as `plain_input_key` reads it: the row's
    `plain_input_key` (an anchored call), else its `s_input_key`."""
    return row.get("plain_input_key") or row.get("s_input_key")


def earlier_for(run, reviewer, row: dict | None) -> dict | None:
    """The items a re-review of a law whose committed row is `row` is asked to assess again
    (`s_checks.earlier_items` of the row's answer on the context it was judged on, with the row's
    `answer_sha`), or None, when the reviewer offers no anchored re-review (`anchoring`), the row is no
    judged review or carried row with a credential or finding result (`CARRIED`, no problem), or its
    stored answer or kept context cannot be read back unchanged: the law is then reviewed afresh."""
    anch = getattr(reviewer, "anchoring", None)
    if not callable(anch) or not anch() or not isinstance(row, dict) or row.get("kind") not in ("review", "carried") \
            or row.get("disposition") not in CARRIED or row.get("problems") or not row.get("operation") or not row.get("answer_sha"):
        return None
    have = read_ops(run).get(row["operation"]) or {}
    got = reviewer.recover(Path(run.dir) / str(have.get("call_dir")), run.opts) if have.get("call_dir") else None
    f = Path(run.dir) / str(row.get("s_context") or "")
    if got is None or getattr(got, "response_sha", None) != row["answer_sha"] or not row.get("s_context") or not f.is_file():
        return None
    try:
        answer, ctx = json.loads(got.text), json.loads(f.read_text(encoding="utf-8"))
    except (TypeError, ValueError):
        return None
    if not isinstance(answer, dict) or not isinstance(ctx, dict):
        return None
    from . import s_checks
    return {**s_checks.earlier_items(answer, ctx), "answer_sha": row["answer_sha"]}


def _prev_row(states: dict, law: str, rows: dict) -> tuple[dict | None, str | None]:
    """The law's last row when its judgment may be carried, and its digest."""
    sha = ((states.get(law) or {}).get("last") or {}).get("row")
    row = rows.get(sha) if sha else None
    if row is None or row.get("kind") not in ("review", "carried") or row.get("disposition") not in CARRIED or not row.get("s_input_key"):
        return None, None
    return row, sha


def review_law(run, ledger, law: str, reviewer, persist: Callable[[], None], to_user: list[str], txn=None) -> str:
    """Review one law on the library in force (the read-only candidate `txn` when given): rendered;
    an input unchanged since its last row carried, with no call, unless the operator asked for a fresh
    review (`rereview`); else the stage's operation of the law sent once (its attempt counted and
    committed before the call), or its stored answer adopted; the row appended and its pointers
    committed. A request the export could not build counts in the persistent infrastructure count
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
    impl = {"s": str(reviewer.digest())}
    plan = list(ledger.entries[law].nodes)
    view, reading, ctx = _on(run, txn)
    try:
        with ctx:
            roots = roots_of(view, ledger, law)
            closure = plan_closure(view, plan)
            ck = check_key(view, reading, law, plan, roots, None, impl["s"], base)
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
        row = _s_row(*common, disposition="s_incomplete", why=why)
    else:
        key = s_input_key(rendered, reviewer, impl["s"], base)
        rows = read_rows(evidence_file(run))
        prev, prev_sha = _prev_row(run.review_states, law, rows)
        if prev is not None and input_key_of(prev) == key and not rereview_pending(run.review_states, law):
            row = _carried_row(*common, key, prev, prev_sha)
        else:
            got, op = None, st.get("s_op")
            if op and op != (rows.get((st.get("last") or {}).get("row")) or {}).get("operation"):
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
                n = int(st.get("s_calls", 0)) + 1
                op = op_id(f"stage:{stage_id}:{law}:{n}", law)
                st.update(s_calls=n, s_op=op)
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
            judged = judge_answer(reviewer, got, rendered, cfg["coverage"])
            row = _judged_row(*common, rendered, key, op, got, judged, call_files(run, op))
            if row["disposition"] == "s_failed":
                st["property_failures"] = int(st.get("property_failures", 0)) + 1
    emit(evidence_file(run), run.review_states, law, row)     # nothing until the pointers below are committed
    if row["kind"] != "carried":
        consume_rereview(run.review_states, law, row)
    persist()
    from .s_checks import INCONSISTENT_HOLE
    inconsistent = sum(1 for h in row.get("holes") or [] if isinstance(h, dict) and h.get("kind") == INCONSISTENT_HOLE)
    to_user.append(f"`{law}`: review {row['disposition']}" + (f" — {row['why']}" if row.get("why") else "")
                   + (f"; {len(row['findings'])} finding(s), each a behaviour difference S describes, not a confirmed counterexample"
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


def _where_in_rules(loc) -> str:
    return f"{loc.get('rule')} {loc.get('path')}" if isinstance(loc, dict) else str(loc)


def _parameters(x: dict) -> list[str]:
    bd = x.get("behaviour_difference") if isinstance(x.get("behaviour_difference"), dict) else {}
    return [f"`{p.get('name')}` = {p.get('value')}" for p in bd.get("parameters") or [] if isinstance(p, dict)]


def dispute_lines(law: str, row: dict) -> list[str]:
    """The operator's lines for a judged row's parameter disputes: a behaviour difference S describes
    that only the value of a shown parameter decides, for the operator's parameter review; it drives no
    repair."""
    return [f"parameter dispute for your parameter review: `{law}`, {x.get('item') or x.get('kind')} at {_where_in_rules(x.get('location'))} — "
            f"S describes a behaviour difference that only a parameter's value decides ({', '.join(_parameters(x)) or 'no parameter named'}): "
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
        row = exempt_row(view, reading, ledger, law, base, where, stage_id, {"s": str(reviewer.digest())})
    jsonl.append_atomic(evidence_file(run), row)
    publish(run.review_states, law, row)
    if row["disposition"] == "not_applicable_permission":
        ledger.accept(law, list(ledger.entries[law].nodes))
        run.label_states[law] = {"state": "generated_not_label_aligned", "nodes": list(ledger.entries[law].nodes),
                                 "reason": "every node is a permission: never violated, outside the label check; not reviewed"}
    persist()
    to_user.append(f"`{law}`: {row['disposition']}" + (f" ({row['why']})" if row["why"] else ""))
    return row["disposition"]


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
                for law in w["review"]:
                    done["reviewed"].append(f"{law}:{review_law(run, ledger, law, reviewer, persist, to_user, txn)}")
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


def _hole_key(h) -> str:
    """A hole's stable key (a hole without one by its content)."""
    return str(h.get("key")) if isinstance(h, dict) and h.get("key") else json.dumps(h, sort_keys=True)


def hole_keys(row: dict | None) -> set[str]:
    """A row's holes by their stable keys (a hole without one by its content)."""
    return {_hole_key(h) for h in ((row or {}).get("holes") or [])}


def _hole_span(h) -> tuple | None:
    """A hole's span of the words it is located on, `(source, start, end)` from its `at`, or None when
    it has no such span."""
    at = h.get("at") if isinstance(h, dict) else None
    if isinstance(at, (list, tuple)) and len(at) == 3 \
            and all(isinstance(x, int) and not isinstance(x, bool) for x in at[1:]):
        return at[0], at[1], at[2]
    return None


def new_holes(old_row: dict | None, new_row: dict | None) -> list[str]:
    """The sorted keys of the holes of `new_row` that `old_row` did not have. A hole located on a span
    of words (`at`: source, start, end) is the same as an old hole of the same kind located in the same
    source on an overlapping span (each starts before the other ends): the reviewer quotes a condition
    with a span that may differ from one review to the next, and a hole's key includes that span, so
    a key alone would count the same hole on the same words as new. A hole with the same key as an
    old hole is never new; a hole without a span is new when no old hole has its key."""
    old = list((old_row or {}).get("holes") or [])
    keys = {_hole_key(h) for h in old}
    spans = [(h.get("kind"), s) for h in old if isinstance(h, dict) and (s := _hole_span(h))]
    out = set()
    for h in ((new_row or {}).get("holes") or []):
        k = _hole_key(h)
        if k in keys:
            continue
        s = _hole_span(h)
        if s and any(kind == h.get("kind") and o[0] == s[0] and s[1] < o[2] and o[1] < s[2] for kind, o in spans):
            continue
        out.add(k)
    return sorted(out)


def repair_holes(row: dict | None) -> list:
    """The holes of a row a repair is shown and measured on: every hole but those a conditional
    difference adds (`s_checks.CONDITIONAL_HOLE`) and those an open premise contradicting its own
    difference adds (`s_checks.INCONSISTENT_HOLE`). A conditional difference rests on a reading the
    shown material leaves open, which is the operator's to decide; a contradiction inside the answer
    is the reviewer's, which no change to the rules removes. So no repair is shown either or asked to
    remove it, and each still keeps the row from clear."""
    from .s_checks import CONDITIONAL_HOLE, INCONSISTENT_HOLE
    return [h for h in ((row or {}).get("holes") or [])
            if not (isinstance(h, dict) and h.get("kind") in (CONDITIONAL_HOLE, INCONSISTENT_HOLE))]


def repair_hole_keys(row: dict | None) -> set[str]:
    """`hole_keys` of the holes a repair is measured on (`repair_holes`)."""
    return hole_keys({"holes": repair_holes(row)})


def new_repair_holes(old_row: dict | None, new_row: dict | None) -> list[str]:
    """`new_holes` of the holes a repair is measured on (`repair_holes`): the sorted keys of the new
    row's such holes that no such hole of the old row matches (same key, or same kind on an overlapping
    span of the same source)."""
    return new_holes({"holes": repair_holes(old_row)}, {"holes": repair_holes(new_row)})


def repair_disposition(row: dict) -> str:
    """The disposition a repair is measured on: the row's own, except that a row with no problem and
    no finding whose holes are all ones a repair is not shown (`repair_holes`) counts as `s_clear`.
    The row keeps its own disposition (`s_incomplete` or `s_conditional`): those holes still block
    clear and wait for the operator."""
    now = row.get("disposition")
    holes = list(row.get("holes") or [])
    if now in ("s_incomplete", "s_conditional") and holes and not repair_holes(row) \
            and not row.get("problems") and not row.get("findings"):
        return "s_clear"
    return now


def non_regression(was: dict, row: dict, assessment: tuple | None = None) -> tuple[bool, str]:
    """Whether a new row keeps what the law had: an `s_clear` stays `s_clear`, an `s_conditional`
    becomes `s_clear` or stays `s_conditional` with no hole it did not have (`new_holes`: a hole of the
    same kind on an overlapping span of the same words, or with the same key, is not new), an
    exemption stays. A law standing on findings, read against the new answer and its context
    (`assessment`; None for a row carried without a new answer) through `s_checks.finding_changes`: it
    introduces no new finding, opens no new hole a repair is measured on (`new_repair_holes`), and
    every old target is covered; a target that is pending or
    uncovered is not confirmed as still assessed, so the row does not keep what the law had. No
    other uncredentialed law has a prior result to keep here."""
    now = row["disposition"]
    if was.get("class") == "s_finding":
        from . import s_checks
        if now not in CARRIED:
            return False, f"its review was s_finding and is now {now}"
        ch = s_checks.finding_changes(was.get("row"), row, *(assessment or (None, None)))
        holes = new_repair_holes(was.get("row"), row)
        why = "; ".join(x for x in (
            f"new findings {list(ch.new[:4])}" if ch.new else "", f"new holes {holes[:4]}" if holes else "",
            f"old finding targets not confirmed as still assessed: pending {list(ch.pending[:4])}, uncovered {list(ch.uncovered[:4])}"
            if ch.pending or ch.uncovered else "") if x)
        return not ch.new and not holes and not ch.pending and not ch.uncovered, why
    if not was.get("ok"):
        return True, f"no review credential before ({was.get('class')}); now {now}"
    if was["class"] == "s_clear":
        return now == "s_clear", f"its review was s_clear and is now {now}"
    if was["class"] == "s_conditional":
        if now == "s_clear":
            return True, ""
        if now == "s_conditional":
            new = new_holes(was.get("row"), row)
            return not new, f"new holes {new}" if new else ""
        return False, f"its review was s_conditional and is now {now}"
    if was["class"] in EXEMPTIONS:
        return now == was["class"], f"its exemption ({was['class']}) is now {now}"
    return True, ""


def repair_goal(was: dict, row: dict) -> tuple[bool, str]:
    """The target of a review repair: a fresh review of the whole law with no finding, `s_clear`, or
    under `bounded` (every new run's policy) an `s_conditional` with no hole the finding's row did
    not have (`new_repair_holes`: a hole of the same kind on an overlapping span of the same words,
    or with the same key, is not new); under the retired `strict` only `s_clear`; both read as a
    repair is measured (`repair_disposition`, `repair_holes`): a conditional difference, or an open
    premise contradicting its own difference, is neither asked of the repair nor counted against it,
    and the row it stands in stays the operator's. A finding turned into a hole where the old row had
    no hole of that kind is a new hole: no goal."""
    now = repair_disposition(row)
    if now == "s_clear":
        return True, ("the finding is cleared: s_clear" if now == row["disposition"] else
                      f"the finding is cleared; the review is {row['disposition']} only on holes no repair is shown, "
                      "left to the operator")
    if now == "s_conditional" and row.get("policy") == "bounded":
        new = new_repair_holes(was.get("row"), row)
        return (not new), (f"the repair opened new holes {new}" if new else "the finding is cleared: s_conditional")
    return False, f"the finding is not cleared: the review is now {now}"


def fresh_slot(run, op: str) -> str:
    """The slot an initiator's next call of a law takes: `op` itself, unless it ended without running
    (`UNSENT`: not executed, or rejected by the API), when the first of its numbered successors
    (`op|r1`, `op|r2`, ...) that did not; a slot is never resent under its id."""
    ops, out, k = read_ops(run), op, 0
    while (ops.get(out) or {}).get("state") in UNSENT:
        k += 1
        out = f"{op}|r{k}"
    return out


def _initiator(txn) -> str:
    """The initiator of a candidate's operations when its caller names none: the candidate itself (a
    repair names its attempt's, `review_repair.initiator`)."""
    return f"candidate:{txn.id}"


def review_hook(run, ledger, prior_status: dict[str, dict], plans: dict[str, list[str]], target: str | None = None,
                goal: str | None = None, initiator: str | None = None):
    """The review check of a candidate (`review_non_regression`, a `candidate.Hook`), run with the
    candidate's library in force: for every law the change reaches (and `target`) that holds a
    credential, an exemption or an s_finding result, an unchanged `check_key` passes; otherwise the law
    is rendered on the candidate, an unchanged input carried, a changed one reviewed again under the operation
    `initiator` (its stored answer adopted on a resume, a changed input failed, never resent), and the
    row staged in the candidate's copies, published only with the commit; it must not regress
    (`non_regression`). With `goal` `finding` the target is reviewed whole and must meet
    `repair_goal`. Other laws without a prior result are not reviewed: they become stale with the commit. A
    review that did not run (not sent, unknown, another model, rejected by the API) is `unavailable`, a
    failed one `fail`: neither commits. A request the export could not build, and a call not sent, count
    in the law's persistent infrastructure count (`note_infra`), never as a repair attempt; once its
    retries are spent the law's review is not attempted again here and the review stage holds it
    (`hold_reason`). A request the API rejected stops every send of the run (`rejection_stop`); the
    next attempt after the operator's acknowledgement sends from a new slot (`fresh_slot`). An
    operator's `rereview` is answered here when the law is reviewed: no carried row."""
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
        impl = {"s": str(reviewer.digest())}
        init = initiator or _initiator(txn)
        where, stage_id = {"candidate": txn.id}, (_stage(run) or {}).get("stage_id")
        res = lambda law, status, *why: out.append(CheckResult("review_non_regression", law, status, [str(w)[:300] for w in why if w]))
        for law in laws:
            if law not in plans or law not in txn.ledger.entries:
                res(law, "pass", "not in the ledger: nothing reviewed")
                continue
            was = prior_status.get(law) or {"ok": False, "class": "not_run"}
            whole = law == target and goal == "finding"
            if not whole and not was.get("ok") and was.get("class") != "s_finding":
                res(law, "pass", f"no review credential before ({was.get('class')}): not reviewed here; it returns to the review "
                                 "stage's work once its rules change")
                continue
            plan = list(txn.ledger.entries[law].nodes)
            if run_stops(run):
                res(law, "unavailable", "the run's sends are stopped")
                continue
            assessment = None
            if permission_only(view, law, txn.ledger):
                row = exempt_row(view, txn.reading, txn.ledger, law, base, where, stage_id, impl)
            elif was.get("class") in EXEMPTIONS:            # an exemption lost: a regression, decided with no call
                res(law, "fail", f"its exemption ({was['class']}) is lost: the law is no longer permission-only")
                continue
            else:
                roots = roots_of(view, txn.ledger, law)
                closure = plan_closure(view, plan)
                ck = check_key(view, txn.reading, law, plan, roots, None, impl["s"], base)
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
                    row = _s_row(*common, disposition="s_incomplete", why=why)
                else:
                    key = s_input_key(rendered, reviewer, impl["s"], base)
                    plain = plain_input_key(rendered, reviewer, impl["s"], base)
                    prev = was.get("row") if (was.get("row") or {}).get("kind") in ("review", "carried") else None
                    if prev is not None and input_key_of(prev) == plain and prev.get("disposition") in CARRIED \
                            and not rereview_pending(view.review_states, law):
                        row = _carried_row(*common, plain, prev, row_sha(prev))
                    else:
                        op = fresh_slot(run, op_id(init, law))
                        state, got = call(run, reviewer, law, rendered, key, op)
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
                        row = _judged_row(*common, rendered, key, op, got, judge_answer(reviewer, got, rendered, cfg["coverage"]),
                                          call_files(run, op))
                        if plain != key:
                            row["plain_input_key"] = plain
                        if row["disposition"] != "s_failed":
                            assessment = (json.loads(got.text), rendered.context)
            emit(view.review_evidence_file, view.review_states, law, row)
            if row["kind"] != "carried":
                consume_rereview(view.review_states, law, row)
            txn.review_touched.add(law)
            if row["disposition"] == "s_failed":
                res(law, "fail", f"its review failed: {row.get('why')}")
                continue
            ok, why = repair_goal(was, row) if whole else non_regression(was, row, assessment)
            res(law, "pass" if ok else "fail", why, *[f"{f.get('kind')}: {f.get('reason') or f.get('detail') or ''}" for f in row.get("findings", [])[:2]])
        return out
    return hook


def counts(run, ledger) -> dict[str, list[str]]:
    """The laws by their review standing, for the report: accepted `s_clear` (strict: no
    `s_conditional` reached), accepted under a review condition (its own `s_conditional` or one
    inherited), permission laws generated and not reviewed (with `via_readers`, a derived label only,
    where a reader with an `s_clear` credential reaches it), awaiting review, a finding to repair,
    held for the operator, reviews incomplete or failed; and, for each accepted law, the exemptions it
    reaches (`exemption_dependencies`), never counted among the reviewed. A test stand-in's
    acceptances are counted apart (`test_credentials`) and as nothing else. Under `review: required`
    it adds the operator's lists of the current rows (`operator_lists`): `parameter_disputes`,
    `corpus_questions` and `reading_dependent`."""
    keys = ("s_clear", "s_conditional", "generated_not_reviewed", "via_readers", "awaiting_review", "review_repair",
            "review_held", "s_incomplete", "s_failed", "test_credentials", "exemption_dependencies")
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
                if any(own_status(run, ledger, r)["class"] == "s_clear" for r in readers(run, ledger, law)):
                    out["via_readers"].append(law)
            elif s.get("strict"):
                out["s_clear"].append(law)
            else:
                out["s_conditional"].append(law)
        else:
            cls = own_status(run, ledger, law)["class"] if (run.review_states.get(law) or {}).get("last") else None
            if cls in ("s_incomplete", "s_failed"):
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
        out.append(f"{head} for your decision: \u201c{g['question'][:300]}\u201d — S describes {len(g['rows'])} behaviour difference(s) "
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


from . import s_review as _s_review       # noqa: E402  (the production reviewer and its stand-in register themselves)
_s_review.register()
