"""The repair of a law's rule-review findings in the labels stage, on the line fixed by the run's
training-data table (`training_data`), the law's own review and its label state.

Reason: a law's review findings and its label mismatches are two kinds of evidence against the same
rules; repaired apart, each repair can undo the other's work and is paid twice. A law that has both
therefore answers both in one session; a law with only one kind answers that kind, and every
candidate keeps the established results of the other.

The lines (`line_of`), under `review: required`:
- `joint`, a law with training data whose review stands on findings and whose label check left
  evidence to repair (a mismatch or an undecided recording): one repair session shown the label
  evidence and the review findings together, with one attempt counter (the label repair's,
  `--label_repair_attempts`). A candidate is kept only when neither the review of the law nor its
  label check regresses and at least one of them improves (`keep`); the law is accepted only when
  both are clean: a clean review (`clean`) and a label check that routes it accepted, `aligned`, or
  `unverified` where every recording that is not a match is unknown only for reasons the data or
  the harness must remove (reported `unverified`, counted apart, never as aligned).
- `label`, a law with training data and label evidence to repair, whose review stands on no
  finding: the ordinary label repair, shown neither findings nor the joint goal, kept on its label
  goal; its candidate is reviewed by the review hook like any other (below), the target included,
  so a candidate whose review of any affected law regresses is never kept.
- `review`, a law whose review stands on findings with no label evidence to repair (one without
  training data, or one whose label check is aligned or unverified): the findings go to the repair
  session alone, counted against the review configuration's `repair_attempts`. A candidate whose
  checks all pass is kept when it resolves at least one listed finding, every other listed finding stays
  assessed, its re-check finds no regression on a rule part it changed, and no law it reaches, the target
  included, loses an established review or label result (`keep`); a kept candidate short of the complete review
  goal (`clean`) leaves the law standing on its remaining findings, its attempts counted as before,
  and never accepts it. A review repair never tunes a parameter: its candidate
  is not tunable, so a proposal that changes a value the operator reviewed or another law proposed is
  refused with its reason (`candidate.ChangeRefused`), as in every candidate that is not tunable; the
  joint line is a label repair and tunes in training as the label line does (`Candidate.tunes`). A law without training data is accepted, with the
  disposition `accepted_without_training_data`, only when its review allows it (`route_without_data`:
  a current credential, `behaviour_review.ready`, which a row standing on findings never is); it is
  never label-checked and never counted as `unverified`.
A law with neither findings nor label evidence to repair has no repair line.
Without `review: required` every repair is a label repair (`label`), as before.

The review side of a candidate (`review_check`). The review hook (`behaviour_review.review_hook`)
re-checks every law the change reaches that holds a credential or finding result, and the target: one
call anchored on the decomposition of the law's review (the items of its first answer), on the
candidate's rules, and, when that call reports a regression, a second call of the same request
(`behaviour_review.recheck_second`). A re-check judges only two things (`behaviour_review.recheck`):
- each listed finding (the law's row's findings, its repair list): resolved when the re-check no longer
  flags its item in its dimension (or its added condition's id), reviewed but not fixed when it still
  does, uncovered (not assessed) when its item is withdrawn, dropped, unrated or cannot_rate, pending
  when a re-check that is not anchored cannot be read by id and the correspondence by span cannot choose;
- each rule part the candidate changed (`spec_render.changed_parts`, from the law's committed rendering
  and the candidate's): a finding or a hole the re-check reports there that is no listed finding and no
  hole of the row, on an item the row did not already rate a deviation or a hole (as a finding, a hole or
  a note of any sample: `spec_checks.rated_items`, by the item's ids; such an entry is pre-existing, a note),
  is a regression when the second sample holds a finding or a hole at the same place
  (`behaviour_review.confirm_regressions`); one the first sample alone holds is a note, and so is a hole
  the run's coverage policy lets an `spec_conditional` credential carry (under `bounded`, a located and
  explained cannot_rate or ungrounded hole).
Everything else the re-check reports is a note. Every reached law's review must be preserved: no
regression (`behaviour_review.non_regression`). The target's staged row (`behaviour_review.after_recheck`:
the listed findings not resolved, the row's holes, the re-check's notes appended) is judged here against
the row the target had when the repair began (`spec_progress`), instead of by the hook's `repair_goal`,
because a kept joint or review-line candidate need not yet be clean:
- it regresses when the review failed or the re-check found a regression;
- it improves when a listed finding is resolved, nothing regressed and no listed finding is pending or
  uncovered; a kept candidate short of clean commits its row, still `spec_finding` on the findings left, as
  the law's review: the next repair is measured against it, the repair list never grows from a re-check,
  and it is no credential; the next repair is shown each listed finding that re-check still found as the
  re-check describes it, under the listed finding's key (`findings_as_rechecked`);
- it is clean when `behaviour_review.repair_goal` holds: every listed finding resolved, no regression,
  and the row's holes leave it `spec_clear`, or under the run's `bounded` policy `spec_conditional`
  (conditional differences aside: a row left with conditional differences only is clean for the repair
  and stays the operator's);
- a pending or uncovered listed finding is neither progress nor regression: the candidate fails its
  check and is rolled back, its content and staged review rows never committed as a credential; it
  counts as one repair attempt, and the next session is shown which listed findings could not be
  confirmed and why (`coverage_evidence`). No operator decision is asked for: when the attempts are
  spent the law takes the ordinary path of a law whose repairs are spent. No model rules on the
  correspondence.
A label conflict the session sees is reported in a dispute (`Dispute`: of kind words, reading or
parameter, the conflicting label evidence cited in its `why`), which ends the repair and holds the law
for the operator."""
from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from pathlib import Path

from . import training_data

FINDING = "spec_finding"
DISPUTE_KINDS = ("words", "reading", "parameter")
DISPUTE_FILE = "review_dispute.json"
WITHOUT_DATA = "accepted_without_training_data"
AWAITING = "awaiting_review_repair"
#: The label-state fields a law keeps when its state changes: its repair history and counts.
KEPT = ("repairs", "sessions", "attempts", "grants", "last_repair", "reports", "report_history", "dispute")


class Dispute(RuntimeError):
    """A repair session's answer that a review finding misreads the law's words (`words`), rests on a
    reading (`reading`) or on a parameter (`parameter`): `finding` the key of the finding disputed,
    `words` the words, reading id or parameter id, `why` the session's paragraph (where a supplied label
    and the finding require incompatible outcomes, it cites that label evidence). The operator decides."""

    def __init__(self, finding: str, kind: str, words: str, why: str):
        super().__init__(why)
        self.finding, self.kind, self.words, self.why = finding, kind, words, why

    def to_dict(self) -> dict:
        return {"finding": self.finding, "kind": self.kind, "words": self.words, "why": self.why}


def read_dispute(d: Path, keys) -> tuple[Dispute | None, list[str]]:
    """The dispute a session wrote in its directory (`review_dispute.json`), or None; with the defects
    that make it unreadable: not one object, a kind not among `DISPUTE_KINDS`, a finding not among the
    finding keys `keys`, empty words or why."""
    f = d / DISPUTE_FILE
    if not f.exists():
        return None, []
    try:
        x = json.loads(f.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return None, [f"{DISPUTE_FILE} is not JSON: {e}"]
    if not isinstance(x, dict):
        return None, [f"{DISPUTE_FILE} is one JSON object"]
    errs = []
    if x.get("kind") not in DISPUTE_KINDS:
        errs.append(f"{DISPUTE_FILE}: kind {x.get('kind')!r} is not one of {list(DISPUTE_KINDS)}")
    if x.get("finding") not in set(keys):
        errs.append(f"{DISPUTE_FILE}: finding {x.get('finding')!r} is not the key of a finding shown")
    for k in ("words", "why"):
        if not isinstance(x.get(k), str) or not x[k].strip():
            errs.append(f"{DISPUTE_FILE}: `{k}` is a non-empty string")
    return (None, errs) if errs else (Dispute(x["finding"], x["kind"], x["words"], x["why"]), [])


# -- the line of a law ---------------------------------------------------------------------------------

def line_of(run, ledger, law: str) -> str | None:
    """The repair line of `law` (see the module's description): `label` without `review: required`;
    under it, from the run's frozen training-data table, the law's own review (`review_of`) and its
    label state, where label evidence to repair is a label state `awaiting_label_repair` of a law with
    training data: `joint` with findings and that evidence, `label` with that evidence and no finding,
    `review` with findings and no such evidence, None with neither."""
    from . import behaviour_review
    if not behaviour_review.required(run):
        return "label"
    labels = training_data.has_training_data(run.dir, law) and label_evidence(run, law)
    if review_of(run, ledger, law).get("class") == FINDING:
        return "joint" if labels else "review"
    return "label" if labels else None


def label_evidence(run, law: str) -> bool:
    """Whether the law's last label check left evidence to repair: its label state awaits its label
    repair (a mismatch or an undecided recording)."""
    return (run.label_states.get(law) or {}).get("state") == "awaiting_label_repair"


def review_of(run, ledger, law: str) -> dict:
    """The law's own review (`behaviour_review.own_status`)."""
    from . import behaviour_review
    return behaviour_review.own_status(run, ledger, law)


def label_checkable(run, ledger, law: str) -> bool:
    """Whether the review lets `law` be label-checked: always without `review: required`; under it,
    only a law with training data, once its review allows it or stands on findings (its findings and its
    label mismatches are repaired together); none before the run's training-data table is written."""
    from . import behaviour_review
    if not behaviour_review.required(run):
        return True
    if not training_data.written(run.dir) or not training_data.has_training_data(run.dir, law):
        return False
    return behaviour_review.ready(run, ledger, law) or review_of(run, ledger, law).get("class") == FINDING


def blocked(run) -> str | None:
    """Why no repair that needs a fresh review can start in the run now (its reviewer's calls stopped,
    or its reviewer not usable), or None."""
    from . import behaviour_review
    if not behaviour_review.required(run):
        return None
    if behaviour_review.run_stops(run):
        return "the reviewer's calls are stopped for the run"
    return behaviour_review.reviewer_refusal(run)


def repairable(run, ledger, law: str) -> bool:
    """Whether `law` (planned) has a repair to make now: without `review: required`, a law awaiting its
    label repair; under it, a law with a repair line (`line_of`): one already active is taken up
    again; on the joint line always; on the label line once its review allows it; on the review line a
    law without training data awaiting its review repair, or one with training data whose label check
    left it awaiting its review. No repair starts while the reviewer cannot be asked, nor before the
    run's training-data table is written."""
    from . import behaviour_review
    st = run.label_states.get(law) or {}
    state = st.get("state")
    if not behaviour_review.required(run):
        return state == "awaiting_label_repair"
    if not training_data.written(run.dir) or state not in ("awaiting_label_repair", "awaiting_review", AWAITING) or blocked(run):
        return False
    line = line_of(run, ledger, law)
    if line is None:
        return False
    if st.get("active") or line == "joint":
        return True
    if line == "label":
        return behaviour_review.ready(run, ledger, law)
    return state == ("awaiting_review" if training_data.has_training_data(run.dir, law) else AWAITING)


def attempt_limit(run, law: str, opts=None) -> int:
    """The law's one attempt limit, by its line (`line_of`), which the label state alone decides here:
    the label repair's `--label_repair_attempts` (of the launch's `opts`, the run's by default) on the
    joint and label lines (without `review: required`, or a law with training data and label evidence
    to repair), the review configuration's `repair_attempts` on the review line (any other law); either
    raised by the attempts the operator gave back to the law (`label_repair.granted`)."""
    from . import behaviour_review
    from .label_repair import granted
    extra = granted(run.label_states.get(law) or {})
    if not behaviour_review.required(run) or (training_data.has_training_data(run.dir, law) and label_evidence(run, law)):
        return int((opts or run.opts).label_repair_attempts) + extra
    return int(behaviour_review.config(run).get("repair_attempts", 0)) + extra


def initiator(law: str, line: str, attempt: int) -> str:
    """The initiator of the reviews a repair attempt sends (the prefix of their operation ids): a label
    or joint repair's `repair:<law>:label:<n>`, a review-only repair's `repair:<law>:review:<n>`."""
    return f"repair:{law}:{'review' if line == 'review' else 'label'}:{attempt}"


# -- the review side of a candidate --------------------------------------------------------------------

def findings_of(row: dict | None) -> list[dict]:
    return list((row or {}).get("findings") or [])


@dataclass
class SProgress:
    """A candidate's re-check of the target against its row when the repair began: what regressed,
    whether it improved, whether it is clean, the listed finding keys that are uncovered or pending, and
    the targets not confirmed, with why (`evidence`, shown to the next session)."""
    regressed: list[str] = field(default_factory=list)
    improved: bool = False
    clean: bool = False
    uncovered: list[str] = field(default_factory=list)
    pending: list[str] = field(default_factory=list)
    evidence: list[dict] = field(default_factory=list)
    why: str = ""


def spec_progress(old: dict, new: dict) -> SProgress:
    """The review side of a candidate (see the module's description), read from the re-check the target's
    staged row `new` records (`recheck`) against its row `old` when the repair began: what regressed, whether
    it improved, whether it is clean, and the listed findings that are uncovered or pending. A pending or
    uncovered listed finding is neither progress nor regression; it keeps the candidate from being kept. A
    row carried on an unchanged input made no re-check: nothing resolved, nothing regressed; a row neither
    carried nor re-checked (a request not sent) assesses no listed finding."""
    from . import behaviour_review
    disp = new.get("disposition")
    rc = new.get("recheck") or {}
    regressed = []
    if disp not in behaviour_review.CARRIED:
        regressed.append(f"the review is {disp}")
    reg = list(rc.get("regressions") or [])
    both = ", held by both re-check samples" if rc.get("samples") else ""
    if reg:
        regressed.append(f"new findings or holes on rule parts the candidate changed{both}: " + "; ".join(
            f"{x.get('entry')} {x.get('kind')} at {behaviour_review._where_in_rules(x.get('location'))}" for x in reg[:4]))
    alone = len(rc.get("single_sample_regressions") or [])
    clean = behaviour_review.repair_goal({"row": old}, new)[0]
    unassessed = rc.get("uncovered") or ([] if rc or new.get("kind") == "carried" else [f.get("key") for f in findings_of(old)])
    p = SProgress(regressed, clean=clean, uncovered=[str(k) for k in unassessed],
                  pending=[str(k) for k in rc.get("pending") or []], evidence=list(rc.get("unconfirmed") or []))
    resolved, reviewed = list(rc.get("resolved") or []), list(rc.get("reviewed") or [])
    p.improved = bool(resolved) and not p.regressed and not p.uncovered and not p.pending
    p.why = (f"review {old.get('disposition')} → {disp}, listed findings {len(findings_of(old))} → {len(findings_of(new))}"
             + (f"; regressed: {'; '.join(regressed)}" if regressed else "")
             + (f"; {alone} regression(s) of the first re-check sample only, not held by the second: notes" if alone else "")
             + (f"; resolved: {resolved[:4]}" if resolved else "")
             + (f"; reviewed, not fixed: {reviewed[:4]}" if reviewed else "")
             + (f"; listed findings pending: {p.pending[:4]}" if p.pending else "")
             + (f"; listed findings not confirmed as still assessed: {p.uncovered[:4]}" if p.uncovered else ""))
    return p


def coverage_evidence(p: SProgress | None) -> dict | None:
    """What the next repair session is shown of a candidate whose listed findings were not all confirmed
    as still assessed: the listed finding keys pending and uncovered and, per target, its result and why;
    None when every listed finding was assessed."""
    if p is None or not (p.pending or p.uncovered):
        return None
    return {"pending": list(p.pending), "uncovered": list(p.uncovered), "targets": list(p.evidence)}


def staged_row(txn, law: str) -> dict | None:
    """The row the candidate's review hook staged last for `law` (its view's pointer), or None."""
    from . import behaviour_review
    ptr = ((txn.view.review_states.get(law) or {}).get("last") or {}).get("row")
    return behaviour_review.read_rows(behaviour_review.evidence_file(txn.view)).get(ptr) if ptr else None


def review_check(run, ledger, plans: dict, law: str, old: dict | None, attempt_initiator: str, record: dict, adopt: tuple[str, ...] = ()):
    """The candidate hook of a repair's review side: the review hook over every law the change reaches
    (`behaviour_review.review_hook`, the operations under `attempt_initiator`), the target `law` re-checked
    whole when its row `old` stands on findings, and that result judged by `spec_progress` (passing when
    nothing regressed and every listed finding is still assessed), kept in `record` (`progress`) for the
    keep rule and the next session's evidence. A target with no finding keeps the hook's own non-regression.
    `adopt`: the initiators of the same attempt's earlier verifications, whose answers on an unchanged
    request are adopted (`behaviour_review.review_hook`)."""
    from . import behaviour_review
    from .candidate import CheckResult
    whole = old is not None and old.get("disposition") == FINDING
    inner = behaviour_review.review_hook(run, ledger, behaviour_review.prior(run, ledger), plans, target=law,
                                         goal="finding" if whole else None, initiator=attempt_initiator,
                                         **({"adopt": tuple(adopt)} if adopt else {}))

    def hook(txn, aff) -> list:
        out = inner(txn, aff)
        if not whole:
            return out
        mine = [r for r in out if r.check == "review_non_regression" and r.subject == law]
        if not mine or mine[0].status == "unavailable":
            return out
        new = staged_row(txn, law)
        if new is None or new.get("disposition") == "spec_failed":
            return out
        p = spec_progress(old, new)
        record["progress"] = p
        ok = not p.regressed and not p.uncovered and not p.pending
        return [r for r in out if r is not mine[0]] + [CheckResult("review_non_regression", law, "pass" if ok else "fail", [p.why[:300]])]
    return hook


def keep(line: str, record: dict, label_cmp: dict | None) -> tuple[bool, str]:
    """Whether a candidate every check passed is kept. Never when its review regressed, a listed finding
    is pending or uncovered, or a label it had is lost or undecided. On the review line when the re-check
    resolved a listed finding with every other listed finding assessed and no regression
    (`SProgress.improved`), or met its complete goal (`clean`): a kept candidate that is not clean
    leaves the law standing on its remaining findings, never accepted; on the joint line when either
    side improved, the review in the same way (`SProgress.improved`) or the labels by meeting their
    goal."""
    p: SProgress | None = record.get("progress")
    spec_up = bool(p and p.improved)
    # compare(..., goal) also sets ok=False when the label goal simply did not improve.
    # That is not a regression: the spec reviewer may improve while the labels stay unchanged.
    l_bad = bool(label_cmp and (label_cmp.get("lost") or label_cmp.get("undecided")))
    l_up = bool(line == "joint" and label_cmp and not l_bad and label_cmp.get("goal_met"))
    why = "; ".join(x for x in ((p.why if p else "no review of the target"),
                                (f"labels: {label_cmp.get('progress')}" if label_cmp else "")) if x)
    if p and (p.regressed or p.uncovered or p.pending):
        return False, why
    if l_bad:
        return False, why
    if line == "review":
        ok = bool(p and (p.improved or p.clean))
        return ok, why if ok else f"the re-check resolved no listed finding ({why})"
    if spec_up or l_up:
        return True, why
    return False, f"neither the review nor the label check improved ({why})"


# -- what the session is shown -------------------------------------------------------------------------

def rendered_rules(run, row: dict) -> str:
    """The rules as the review that made `row` was shown them (the file its `rendered_rules` names,
    relative to the run), or a line saying they were not kept."""
    rel = (row or {}).get("rendered_rules")
    f = Path(run.dir) / str(rel) if rel else None
    if f is not None and f.is_file():
        return f.read_text(encoding="utf-8")
    return "(the rules as the review rendered them were not kept with its row)"


def _recheck_row(run, row: dict) -> dict:
    """The row whose re-check (`recheck`) last judged `row`'s listed findings: `row` itself, or, for a row
    carried on an unchanged input, the row it carries (`carries`, from the run's review evidence) when that
    row lists the same findings."""
    if row.get("recheck") or not row.get("carries"):
        return row
    from . import behaviour_review
    origin = behaviour_review.read_rows(behaviour_review.evidence_file(run)).get(str(row["carries"]))
    same = origin is not None and [str(f.get("key")) for f in findings_of(origin)] == [str(f.get("key")) for f in findings_of(row)]
    return origin if same else row


def _recheck_findings(run, rc: dict, policy: str | None) -> list[dict] | None:
    """The findings of the re-check `rc` as the run's reviewer judges its kept answer (`response_path`,
    whose digest must be the re-check's `answer_sha`) on its kept context (`spec_context`); None when the
    answer, its context or the run's reviewer is not available, or the answer does not validate."""
    import hashlib
    from types import SimpleNamespace
    from . import behaviour_review
    d = Path(run.dir)
    try:
        raw = (d / str(rc["response_path"])).read_bytes()
        if hashlib.sha256(raw).hexdigest() != rc.get("answer_sha"):
            return None
        record = json.loads(raw)
        ctx = json.loads((d / str(rc["spec_context"])).read_text(encoding="utf-8"))
        reviewer = behaviour_review.reviewer_for(run)
    except (KeyError, OSError, ValueError, TypeError, behaviour_review.ReviewerUnavailable):
        return None
    if not isinstance(record, dict) or not isinstance(record.get("text"), str):
        return None
    judged = reviewer.judge(record["text"], SimpleNamespace(context=ctx), policy or behaviour_review.DEFAULT_COVERAGE,
                            status=record.get("status", "completed"))
    if judged.get("problems") or judged.get("disposition") == "spec_failed":
        return None
    return [f for f in judged.get("findings") or [] if isinstance(f, dict) and not f.get("candidate")]


def _rechecked_as(listed: list[dict], reviewed: set[str], fresh: list[dict]) -> dict[str, dict]:
    """{listed key: the re-check's finding} for each listed finding a re-check anchored on the law's review
    still found (`reviewed`), matched as that re-check matched them (`spec_checks.anchored_changes`): a finding
    on an item of the decomposition to the re-check's next finding on the same item (its obligation and, but
    for a combination, its condition id) in the same dimension; an added condition to the re-check's added
    condition with its id, else, for one without an id, in the same node with the same distinction and
    effect; each one to one, in order."""
    from . import spec_checks
    used: set[int] = set()
    out: dict[str, dict] = {}

    def take(k: str, cands: list[dict]) -> bool:
        g = next((g for g in cands if id(g) not in used), None)
        if g is not None:
            used.add(id(g))
            out[k] = g
        return g is not None
    on = [(str(f.get("key")), f) for f in listed if str(f.get("key")) in reviewed]
    for k, f in on:
        if not spec_checks._is_extra(f):
            place = (spec_checks._place_of(f), spec_checks.DIMENSION.get(f.get("item")))
            take(k, [g for g in fresh if not spec_checks._is_extra(g)
                     and (spec_checks._place_of(g), spec_checks.DIMENSION.get(g.get("item"))) == place])
    extras = [g for g in fresh if spec_checks._is_extra(g)]
    for k, f in on:
        if spec_checks._is_extra(f) and f.get("extra"):
            take(k, [g for g in extras if g.get("extra") == f["extra"]])
    for k, f in on:
        if spec_checks._is_extra(f) and not f.get("extra"):
            take(k, [g for g in extras if spec_checks._extra_ident(g) == spec_checks._extra_ident(f)])
    return out


def findings_as_rechecked(run, row: dict) -> tuple[list[dict], dict | None]:
    """The listed findings of `row` as a repair is shown them, and the re-check that described them (None
    when it described none): each listed finding the row's latest re-check, anchored on the law's review,
    assessed again and still found (`reviewed`) is shown as that re-check describes it (its reason,
    behaviour difference, rule locations and ratings, located on the rules that re-check was shown), under
    the listed finding's key; every other listed finding as the law's review gave it."""
    listed = findings_of(row)
    rc = _recheck_row(run, row).get("recheck") or {}
    reviewed = {str(k) for k in rc.get("reviewed") or []}
    rules = Path(run.dir) / str(rc.get("rendered_rules") or "")
    if not reviewed or not rc.get("anchored") or not rc.get("rendered_rules") or not rules.is_file():
        return listed, None
    fresh = _recheck_findings(run, rc, row.get("policy"))
    matched = _rechecked_as(listed, reviewed, fresh or [])
    if not matched:
        return listed, None
    shown = [{**matched[str(f.get("key"))], "key": f.get("key")} if str(f.get("key")) in matched else f for f in listed]
    return shown, {"operation": rc.get("operation"), "keys": [str(f.get("key")) for f in listed if str(f.get("key")) in matched],
                   "rules": rules.read_text(encoding="utf-8")}


def render_findings(row: dict, labels: dict | None = None, rules: str | None = None,
                    rechecked: tuple[list[dict], dict | None] | None = None) -> dict:
    """What a repair is shown of a review: its findings, each whole as the review row keeps it (with its
    behaviour difference: the situation, the verdicts of the words and of the rules, the rule locations
    that decide the rules' verdict, the parameters with their shown values, and the approved readings),
    or, with `rechecked` (`findings_as_rechecked`), each one a later re-check still found as that re-check
    describes it, with that re-check's operation, the keys it describes and the rules it was shown; its
    holes but a conditional difference's (`behaviour_review.repair_holes`) and the run's coverage
    policy, the rules as the review rendered them (to resolve the indexed locations), and with `labels`
    the label check's results the law already has; never a trace, another law's rule, a note, a
    dispute, a conditional difference or a diagnosis."""
    from . import behaviour_review
    shown, rc = rechecked if rechecked is not None else (findings_of(row), None)
    return {"findings": shown, "holes": behaviour_review.repair_holes(row), "policy": row.get("policy"),
            **({"rules": rules} if rules else {}), **({"rechecked": rc} if rc else {}), **({"label_context": labels} if labels else {})}


def label_context(run, law: str) -> dict | None:
    """The label results `law` already has, all computed: its committed label check (outcome, coverage,
    the recordings that mismatch, the files of the check and its evidence, relative to the run) and the
    label checks that refused an earlier candidate of its repairs; None when it has neither."""
    from . import label_check
    st = (getattr(run, "label_states", None) or {}).get(law) or {}
    refused = [x for x in (st.get("last_repair") or {}).get("failed", []) if x.get("check") == "label_non_regression"]
    out = {}
    if st.get("check"):
        rec = label_check.committed_checks(run.dir, {law: st})[law]
        out.update(outcome=st.get("outcome"), coverage=st.get("coverage"), check=st["check"], evidence=st.get("evidence"),
                   mismatches=sorted(r for r, x in label_check.eligible_statuses(rec).items() if x == "mismatch"))
    if refused:
        out["refused_candidates"] = refused
    return out or None


def findings_block(evidence: dict, run_dir: Path) -> str:
    """The review part of a repair's evidence (`render_findings`): the coverage policy, the findings
    (each whole, its behaviour difference included), the recorded holes, the rules as the review
    rendered them, and, when given, the law's label results as context. Findings a later re-check
    described (`rechecked`) are named, and the rules that re-check was shown come first; the rules as the
    review was shown them follow only while a finding or a hole is shown as the review gave it."""
    rc = evidence.get("rechecked") or {}
    keys = list(rc.get("keys") or [])
    others = [x for x, there in (("every other finding", any(str(f.get("key")) not in keys for f in evidence.get("findings", []))),
                                 ("every hole", bool(evidence.get("holes")))) if there]
    out = ["## Review findings", "", f"Coverage policy: {evidence.get('policy')}.", "", "Findings:"]
    if keys:
        out += [f"{len(keys)} of these findings ({', '.join(f'`{k}`' for k in keys)}) a re-check after an earlier repair of this "
                f"law (`{rc.get('operation')}`) assessed again and still found: each is shown as that re-check describes it (its "
                "reason, behaviour difference, rule locations and ratings), under the listed finding's key, and its locations are "
                "those of the rules as that re-check was shown them."
                + (f" {' and '.join(others).capitalize()} is shown as the law's review gave it, its locations those of the rules as "
                   "the review was shown them." if others else ""), ""]
    out += ["```json", json.dumps(evidence.get("findings", []), ensure_ascii=False, indent=1), "```", "",
            "Recorded coverage holes (they must not increase):", "```json",
            json.dumps(evidence.get("holes", []), ensure_ascii=False, indent=1), "```"]
    if keys:
        out += ["", "### The rules as the latest re-check was shown them", "", str(rc.get("rules") or "").rstrip()]
    if evidence.get("rules") and (not keys or others):
        same = keys and evidence["rules"].strip() == str(rc.get("rules") or "").strip()
        out += ["", "### The rules as the review was shown them", "",
                "(the same text as the rules the latest re-check was shown, above)" if same else evidence["rules"].rstrip()]
    labels = evidence.get("label_context")
    if labels:
        out += ["", "### Existing label-check results (non-regression context)", "", "They must not regress."]
        if labels.get("check"):
            cov = labels.get("coverage") or {}
            out.append(f"Label check: {labels.get('outcome')} ({cov.get('matched')} of {cov.get('eligible')} plain label(s) match).")
            f = run_dir / str(labels.get("evidence") or "")
            if labels.get("evidence") and f.is_file():
                out += ["The law's committed label check:", "", re.sub(r"(?m)^(#+) ", r"##\1 ", f.read_text(encoding="utf-8"))]
        if labels.get("refused_candidates"):
            out.append("Label checks that refused an earlier candidate of this law's repairs (diagnostics of rolled-back "
                       "candidates, not rulings on the accepted library):")
            out += [f"- {r.get('check')} `{r.get('subject')}`: {r.get('status')}" + "".join(f"; {x}" for x in r.get("details", []))
                    for r in labels["refused_candidates"]]
    return "\n".join(out) + "\n"


def evidence_of(run, row: dict | None, labels: dict | None = None) -> str:
    """The findings block of a repair of a law whose review row is `row` (empty without one), each listed
    finding a later re-check still found as that re-check describes it (`findings_as_rechecked`)."""
    if not row:
        return ""
    return findings_block(render_findings(row, labels, rendered_rules(run, row), findings_as_rechecked(run, row)), run.dir)


def review_verdict(row: dict, attempt: int, limit: int, own_count: bool) -> str:
    """The review's sentence in a repair's verdict: its findings, the goal, and, when the review line
    counts the attempts (`own_count`), the attempt."""
    keys = [str(f.get("key")) for f in findings_of(row)]
    goal = ("the review-only goal under Review findings" if own_count
            else "the joint goal under Label evidence and review findings together")
    return (f"Review: {row.get('disposition')} (findings {', '.join(keys) or 'none named'}). Repair goal: {goal}."
            + (f" Review repair {attempt} of {limit} for this law." if own_count else "") + "\n")


# -- the laws without training data --------------------------------------------------------------------

def _kept(st: dict) -> dict:
    return {k: st[k] for k in KEPT if k in st}


def route_without_data(run, ledger, to_user: list[str], laws=None) -> dict[str, str]:
    """Under `review: required`, each planned law of the stage's scope that the frozen table says has no
    training data, whose generation and that of every law it reaches is complete, and that is no
    permission (those have their own exemption) and has no repair active: accepted with the
    disposition `accepted_without_training_data` when its review allows it (`behaviour_review.ready`),
    its label state keyed like a label result so a change to its inputs revokes it; awaiting its review
    repair when its review stands on findings; else left to the review stage. Never label-checked.
    Nothing before the run's training-data table is written. Returns law → its new state."""
    from . import behaviour_review
    from ..loop import (Availability, context_base, in_scope, label_key, label_scope, own_generated, permission_only,
                        reached_laws, semantic_inputs, staged)
    if not behaviour_review.required(run) or not training_data.written(run.dir):
        return {}
    scope, av, out, base = label_scope(run), Availability(run, entries=ledger.entries), {}, None
    for e in list(ledger.entries.values()):
        law = e.law
        if (laws is not None and law not in laws) or e.state != "planned" or not e.nodes or not in_scope(scope, law):
            continue
        if training_data.has_training_data(run.dir, law) or permission_only(run, law, ledger):
            continue
        st = run.label_states.get(law) or {}
        if st.get("active") or not own_generated(run, ledger, law, av) \
                or not all(own_generated(run, ledger, l, av) for l in reached_laws(run, ledger, law)):
            continue
        nodes = list(e.nodes)
        if behaviour_review.ready(run, ledger, law):
            new = {**_kept(st), "state": WITHOUT_DATA, "nodes": nodes, "iteration": run.iteration,
                   "reason": "no training data in the run's fixed set: accepted on its review alone, never label-checked"}
            if staged(run):
                base = base or context_base(run.opts, semantic_inputs(run.opts))
                new["key"] = label_key(run, law, nodes, base)
            run.label_states[law] = new
            ledger.accept(law, nodes)
            to_user.append(f"`{law}`: no training data; its review allows it: {WITHOUT_DATA} (counted apart, not label-aligned)")
            out[law] = WITHOUT_DATA
        elif review_of(run, ledger, law).get("class") == FINDING and (st.get("state") != AWAITING or st.get("nodes") != nodes):
            run.label_states[law] = {**_kept(st), "state": AWAITING, "nodes": nodes, "iteration": run.iteration}
            ledger.hold(law, run.iteration)
            to_user.append(f"`{law}`: no training data; its review stands on findings: awaiting its review repair")
            out[law] = AWAITING
    return out


def work(run, ledger) -> list[str]:
    """The laws `route_without_data` would move now (accept, or send to their review repair)."""
    from . import behaviour_review
    from ..loop import Availability, in_scope, label_scope, own_generated, permission_only, reached_laws
    if not behaviour_review.required(run) or not training_data.written(run.dir):
        return []
    scope, av, out = label_scope(run), Availability(run, entries=ledger.entries), []
    for e in ledger.entries.values():
        st = run.label_states.get(e.law) or {}
        if e.state != "planned" or not e.nodes or not in_scope(scope, e.law) or st.get("active") \
                or training_data.has_training_data(run.dir, e.law) or permission_only(run, e.law, ledger) \
                or not own_generated(run, ledger, e.law, av) or not all(own_generated(run, ledger, l, av) for l in reached_laws(run, ledger, e.law)):
            continue
        if behaviour_review.ready(run, ledger, e.law) or (review_of(run, ledger, e.law).get("class") == FINDING
                                                          and (st.get("state") != AWAITING or st.get("nodes") != list(e.nodes))):
            out.append(e.law)
    return out


def drop_without_data(txn) -> list[str]:
    """Under `review: required`, the label checks a candidate made of laws without training data are
    removed before it routes: such a law is never routed by a label check. Returns those laws."""
    from . import behaviour_review
    if not behaviour_review.required(txn.run):
        return []
    gone = [l for l in list(txn.label_checks) if not training_data.has_training_data(txn.run.dir, l)]
    for l in gone:
        txn.label_checks.pop(l)
    return gone


def accepted_counts(run, ledger) -> dict[str, list[str]]:
    """The accepted laws by how their acceptance stands on the labels, for the report: `aligned` (every
    plain label matches), `unverified` (label-checked, with no usable plain label), `accepted_without_training_data`
    (never label-checked: the run's table gives the law no training data), and `other` (a permission's
    exemption, or no review stage). The last three are never counted as aligned."""
    out = {"aligned": [], "unverified": [], WITHOUT_DATA: [], "other": []}
    for law, e in sorted(ledger.entries.items()):
        if e.state != "accepted":
            continue
        st = run.label_states.get(law) or {}
        key = WITHOUT_DATA if st.get("state") == WITHOUT_DATA else st.get("outcome") if st.get("outcome") in ("aligned", "unverified") else "other"
        out[key].append(law)
    return out
