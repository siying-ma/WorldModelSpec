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
  checks all pass is kept when it resolves at least one old finding, every other old finding's target
  stays covered, it holds no new finding and no new hole, and no law it reaches, the target included,
  loses an established review or label result (`keep`); a kept candidate short of the complete review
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
reviews every law the change reaches that holds a credential or finding result, which must not regress
(`behaviour_review.non_regression`); a target standing on findings is reviewed whole (goal
`finding`) and its fresh row staged in the candidate. That row is judged here against the row the
target had when the repair began (`s_progress`), instead of by the hook's `repair_goal`, because a
kept joint or review-line candidate need not yet be clean:
- the old findings are read against the new answer through one correspondence
  (`s_checks.finding_changes`): each old target is covered, pending (ambiguous) or uncovered (not
  confirmed as still assessed); a new finding is the same as an old one only on the covered partner
  of its target, with the same kind, item and distinction changed, one to one; a new answer anchored
  on the old row (the review hook's re-review, where the reviewer offers it) is read by item id
  instead (`s_checks.anchored_changes`: nothing pending, the same item and dimension being the same
  finding);
- it regresses when the review failed, holds a new finding, or holds a new hole
  (`behaviour_review.new_repair_holes`): a hole that no hole of the old row matches, where an old
  hole matches when it has the same key, or when both are located on spans of the words (`at`:
  source, start, end) and the old one is of the same kind, in the same source, on an overlapping
  span (each starts before the other ends), since the reviewer may quote the same condition with a
  different span on each review and a hole's key includes its span; a hole without a span is matched
  by its key only. A conditional difference's hole and an inconsistent open premise's hole are left
  out on both rows (`behaviour_review.repair_holes`: the first rests on an open reading, which the
  operator decides, the second on a contradiction in the review's own answer, which no rule change
  removes; neither is ever shown to a repair);
- it improves when an old finding is resolved and nothing regressed and no old target is pending or
  uncovered; an old finding that a new one matches is reviewed, not fixed; a candidate kept on an
  improvement short of clean commits its fresh row, still `s_finding`, as the law's review: the next
  repair is measured against it, and it is no credential;
- it is clean when `behaviour_review.repair_goal` holds (`s_clear`, or under the run's `bounded`
  policy an `s_conditional` with no new hole key, conditional differences aside: a row left with
  conditional differences only is clean for the repair and stays the operator's);
- a pending or uncovered old target is neither progress nor regression: the candidate fails its
  check and is rolled back, its content and staged review rows never committed as a credential; it
  counts as one repair attempt, and the next session is shown which old targets could not be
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
from typing import Callable

from . import training_data

FINDING = "s_finding"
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


def changes(old_row: dict, new_row: dict, answer, ctx):
    """The new row's findings against the old row's (`s_checks.finding_changes`), on the answer the new
    row was judged from and its context; a row carried without a new answer passes None for both."""
    from . import s_checks
    return s_checks.finding_changes(old_row, new_row, answer, ctx)


@dataclass
class SProgress:
    """A candidate's review of the target against its row when the repair began: what regressed,
    whether it improved, whether it is clean, the old finding keys whose target is uncovered or
    pending, and the targets not confirmed, with why (`evidence`, shown to the next session)."""
    regressed: list[str] = field(default_factory=list)
    improved: bool = False
    clean: bool = False
    uncovered: list[str] = field(default_factory=list)
    pending: list[str] = field(default_factory=list)
    evidence: list[dict] = field(default_factory=list)
    why: str = ""


def s_progress(old: dict, new: dict, answer, ctx) -> SProgress:
    """The review side of a candidate (see the module's description): what regressed, whether it
    improved, whether it is clean, and the old findings whose target is uncovered or pending. A
    pending or uncovered target is neither progress nor regression; it keeps the candidate from being
    kept."""
    from . import behaviour_review
    disp = new.get("disposition")
    nf, of = len(findings_of(new)), len(findings_of(old))
    ch = changes(old, new, answer, ctx)
    new_holes = behaviour_review.new_repair_holes(old, new)
    regressed = []
    if disp not in behaviour_review.CARRIED:
        regressed.append(f"the review is {disp}")
    if ch.new:
        regressed.append(f"new findings {list(ch.new[:4])}")
    if new_holes:
        regressed.append(f"new holes {new_holes[:4]}")
    clean = behaviour_review.repair_goal({"row": old}, new)[0]
    p = SProgress(regressed, clean=clean, uncovered=[str(k) for k in ch.uncovered], pending=[str(k) for k in ch.pending],
                  evidence=ch.evidence())
    p.improved = bool(ch.resolved) and not p.regressed and not p.uncovered and not p.pending
    p.why = (f"review {old.get('disposition')} → {disp}, findings {of} → {nf}"
             + (f"; reviewed, not fixed: {list(ch.reviewed[:4])}" if ch.reviewed else "")
             + (f"; regressed: {'; '.join(regressed)}" if regressed else "")
             + (f"; old finding targets pending: {p.pending[:4]}" if p.pending else "")
             + (f"; old finding targets not confirmed as still assessed: {p.uncovered[:4]}" if p.uncovered else ""))
    return p


def coverage_evidence(p: SProgress | None) -> dict | None:
    """What the next repair session is shown of a candidate whose old targets were not all confirmed:
    the old finding keys pending and uncovered and, per target, its result and why; None when every
    old target was covered."""
    if p is None or not (p.pending or p.uncovered):
        return None
    return {"pending": list(p.pending), "uncovered": list(p.uncovered), "targets": list(p.evidence)}


def staged_row(txn, law: str) -> dict | None:
    """The row the candidate's review hook staged last for `law` (its view's pointer), or None."""
    from . import behaviour_review
    ptr = ((txn.view.review_states.get(law) or {}).get("last") or {}).get("row")
    return behaviour_review.read_rows(behaviour_review.evidence_file(txn.view)).get(ptr) if ptr else None


def answer_and_context(run, txn, law: str, row: dict) -> tuple[object, object]:
    """The answer a judged row adopted (its operation's stored answer, `reviewer.recover`) and the
    context the answer was judged on (kept with the call, the row's `s_context`: the law is not
    rendered again); (None, None) for a row that carries an earlier one or made no call."""
    from . import behaviour_review
    op = row.get("operation")
    if row.get("kind") != "review" or not op:
        return None, None
    have = behaviour_review.read_ops(run).get(op) or {}
    reviewer = behaviour_review.reviewer_for(run)
    got = reviewer.recover(Path(run.dir) / str(have.get("call_dir")), run.opts) if have.get("call_dir") else None
    if got is None or getattr(got, "response_sha", None) != row.get("answer_sha"):
        raise behaviour_review.ReviewerUnavailable(f"the stored answer of {op} is gone or changed", executed=True)
    f = Path(run.dir) / str(row.get("s_context") or "")
    if not row.get("s_context") or not f.is_file():
        raise behaviour_review.ReviewerUnavailable(f"the context {op} was judged on was not kept with its call", executed=True)
    return json.loads(got.text), json.loads(f.read_text(encoding="utf-8"))


def review_check(run, ledger, plans: dict, law: str, old: dict | None, attempt_initiator: str, record: dict):
    """The candidate hook of a repair's review side: the review hook over every law the change reaches
    (`behaviour_review.review_hook`, the operations under `attempt_initiator`), the target `law` reviewed
    whole when its row `old` stands on findings, and that result judged by `s_progress` (passing when
    nothing regressed and every old target is covered), kept in `record` (`progress`) for the keep
    rule and the next session's evidence. A target with no finding keeps the hook's own non-regression."""
    from . import behaviour_review
    from .candidate import CheckResult
    whole = old is not None and old.get("disposition") == FINDING
    inner = behaviour_review.review_hook(run, ledger, behaviour_review.prior(run, ledger), plans, target=law,
                                         goal="finding" if whole else None, initiator=attempt_initiator)

    def hook(txn, aff) -> list:
        out = inner(txn, aff)
        if not whole:
            return out
        mine = [r for r in out if r.check == "review_non_regression" and r.subject == law]
        if not mine or mine[0].status == "unavailable":
            return out
        new = staged_row(txn, law)
        if new is None or new.get("disposition") == "s_failed":
            return out
        try:
            answer, ctx = answer_and_context(run, txn, law, new)
        except behaviour_review.ReviewerUnavailable as e:
            return [r for r in out if r is not mine[0]] + [CheckResult("review_non_regression", law, "unavailable", [str(e)[:300]])]
        p = s_progress(old, new, answer, ctx)
        record["progress"] = p
        ok = not p.regressed and not p.uncovered and not p.pending
        return [r for r in out if r is not mine[0]] + [CheckResult("review_non_regression", law, "pass" if ok else "fail", [p.why[:300]])]
    return hook


def keep(line: str, record: dict, label_cmp: dict | None) -> tuple[bool, str]:
    """Whether a candidate every check passed is kept. Never when its review regressed, an old target
    is pending or uncovered, or a label it had is lost or undecided. On the review line when the review
    resolved an old finding with every other old target covered, no new finding and no new hole
    (`SProgress.improved`), or met its complete goal (`clean`): a kept candidate that is not clean
    leaves the law standing on its remaining findings, never accepted; on the joint line when either
    side improved, the review in the same way (`SProgress.improved`) or the labels by meeting their
    goal."""
    p: SProgress | None = record.get("progress")
    s_up = bool(p and p.improved)
    # compare(..., goal) also sets ok=False when the label goal simply did not improve.
    # That is not a regression: S may improve while the labels stay unchanged.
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
        return ok, why if ok else f"the review resolved no old finding ({why})"
    if s_up or l_up:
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


def render_findings(row: dict, labels: dict | None = None, rules: str | None = None) -> dict:
    """What a repair is shown of a review: its findings, each whole as the review row keeps it (with its
    behaviour difference: the situation, the verdicts of the words and of the rules, the rule locations
    that decide the rules' verdict, the parameters with their shown values, and the approved readings),
    its holes but a conditional difference's (`behaviour_review.repair_holes`) and the run's coverage
    policy, the rules as the review rendered them (to resolve the indexed locations), and with `labels`
    the label check's results the law already has; never a trace, another law's rule, a note, a
    dispute, a conditional difference or a diagnosis."""
    from . import behaviour_review
    return {"findings": findings_of(row), "holes": behaviour_review.repair_holes(row), "policy": row.get("policy"),
            **({"rules": rules} if rules else {}), **({"label_context": labels} if labels else {})}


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
    rendered them, and, when given, the law's label results as context."""
    out = ["## Review findings", "", f"Coverage policy: {evidence.get('policy')}.", "", "Findings:", "```json",
           json.dumps(evidence.get("findings", []), ensure_ascii=False, indent=1), "```", "",
           "Recorded coverage holes (they must not increase):", "```json",
           json.dumps(evidence.get("holes", []), ensure_ascii=False, indent=1), "```"]
    if evidence.get("rules"):
        out += ["", "### The rules as the review was shown them", "", evidence["rules"].rstrip()]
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
    """The findings block of a repair of a law whose review row is `row` (empty without one)."""
    return findings_block(render_findings(row, labels, rendered_rules(run, row)), run.dir) if row else ""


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
