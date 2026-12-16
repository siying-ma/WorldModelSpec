"""The repair of a law's rule-review findings in the labels stage (`review_repair`, through
`label_repair`), on the line its training data, its review and its label state fix: a law with
findings and label evidence to repair answers both in one session with one attempt counter, kept
only when neither side regresses and one improves, accepted only when both are clean; a law with
label evidence and no finding has the ordinary label repair, shown no finding, its review kept by
the review hook; a law with findings and no label evidence is repaired on its findings alone, its
labels kept, a candidate kept short of the complete goal when it resolves a finding with every other
old target covered and nothing new, which accepts nothing; a law without training data is never label-checked and is accepted, on a clean review,
as `accepted_without_training_data`. An old finding
whose target the new review leaves pending or uncovered rolls the candidate back as one attempt, its
evidence shown to the next session, with no operator hold; a dispute holds it.

The library, the candidate, the label check, the ledger and the routing are the real ones (the
world of the label repair's tests); the reviewer is a stand-in with the production interfaces: rows
of schema `review_spec/1` written to the run's evidence file and pointed at by `review_states` (staged
in a candidate's view, published with its commit); `review_hook(run, ledger, prior, plans, target,
goal, initiator)` stages the target's row as a re-check gives it (`scripted_recheck`: the listed findings
the re-check did not resolve, and its judgment `recheck`, the correspondence scripted by finding key,
`keyed_changes`, every new finding or hole on the rule part the repair changed) and judges it by
`repair_goal` when `goal` is `finding`, else by `non_regression`; `own_status` reads the pointers; the
real re-check is exercised in `RealCorrespondence`. `repair_goal`, `hole_keys`, `CARRIED` and `CERTIFIED`
are the review stage's, as written here."""
import json
import re
import unittest
from contextlib import ExitStack, contextmanager
from pathlib import Path
from unittest import mock

from harness.agents import session
from harness.model import nodeid
from harness.model.reading import Reading
from harness.phases import behaviour_review as br
from harness.phases import candidate as cand
from harness.phases import label_repair, review_repair, training_data
from harness.store.gaps import GapLedger
from scripts.tests.test_candidate import Base, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_label_repair_session import repairing, set_verdict


def rule_diff(nid: str, a: int = 1) -> str:
    p = nodeid.rule_path(nid)
    return f"--- {p}\n+++ {p}\n@@ -3 +3 @@\n--- v{a}\n+-- v{a + 1}\n"


def revise(nid: str, a: int = 1) -> dict[str, str]:
    return {"record.jsonl": json.dumps({k: v for k, v in node_rec(nid).items() if k != "segmentation"}), "lean.diff": rule_diff(nid, a)}


class Turns(dict):
    """The sessions' answers of one law, one per session in turn: each revises the rule the last kept."""

    def __init__(self, law: str, nid: str, n: int):
        super().__init__({law: None})
        self.turns = [revise(nid, a) for a in range(1, n + 1)]

    def get(self, k, d=None):
        return self.turns.pop(0) if k in self and self.turns else d


def spec_row(disposition: str, findings=(), holes=(), policy: str = "strict", law: str = L[5]) -> dict:
    return {"disposition": disposition, "policy": policy, "law": law,
            "findings": [{"key": k, "kind": "deviation", "location": {"rule": N[5], "path": "obligation"}, "law_quote": "proceed slowly",
                          "quote_source": law, "obligation": "o1", "condition": "c1", "distinction_changed": "action",
                          "reading_dependent": False, "target": {"of": "condition", "kind": "required_conduct", "quote_source": law,
                                                                 "quote": "proceed slowly"}} for k in findings],
            "holes": [{"key": h, "reason": "cannot_rate"} for h in holes]}


def keyed_changes(old_row, new_row, unplaced=(), pending=()):
    """A scripted correspondence: an old key in `unplaced` is uncovered, one in `pending` pending; every
    other old key is covered, reviewed when the new row repeats its key and resolved when not; a new
    key the old row lacks is new."""
    from harness.phases import spec_checks
    olds = [str(f["key"]) for f in (old_row or {}).get("findings") or []]
    news = [str(f["key"]) for f in (new_row or {}).get("findings") or []]
    placed = [k for k in olds if k not in unplaced and k not in pending]
    return spec_checks.Changes(new=tuple(k for k in news if k not in olds), resolved=tuple(k for k in placed if k not in news),
                            reviewed=tuple(k for k in placed if k in news), pending=tuple(k for k in olds if k in pending),
                            uncovered=tuple(k for k in olds if k in unplaced),
                            targets={json.dumps(["scripted", k]): {"state": "pending" if k in pending else "uncovered", "partner": None,
                                                "reason": f"scripted {'pending' if k in pending else 'uncovered'}", "findings": [k],
                                                "involved": []} for k in olds if k in pending or k in unplaced})


def scripted_recheck(old_row, new_row, unplaced=(), pending=()):
    """The candidate's row of a target re-checked as `new_row` scripts it, against its row `old_row`: the
    listed findings the scripted correspondence (`keyed_changes`) does not resolve, and the re-check's
    judgment (`recheck`), in which every new finding and every hole the old row lacks lies on the rule part
    the repair changed (a regression)."""
    ch = keyed_changes(old_row, new_row, unplaced, pending)
    old_holes = hole_keys(old_row)
    reg = [{"entry": "finding", **f} for f in (new_row or {}).get("findings") or [] if str(f["key"]) in ch.new]
    reg += [{"entry": "hole", **h} for h in (new_row or {}).get("holes") or [] if str(h.get("key")) not in old_holes]
    left = [f for f in (old_row or {}).get("findings") or [] if str(f["key"]) not in ch.resolved]
    rc = {"resolved": list(ch.resolved), "reviewed": list(ch.reviewed), "uncovered": list(ch.uncovered), "pending": list(ch.pending),
          "unconfirmed": ch.evidence(), "regressions": reg}
    return {**new_row, "findings": left, "recheck": rc}


#: The review stage's dispositions and goals (its interface), as the stand-in uses them.
CARRIED = ("spec_clear", "spec_conditional", "spec_finding", "spec_incomplete")
CERTIFIED = ("spec_clear", "spec_conditional", "not_applicable_permission")


def hole_keys(row):
    return {str(h.get("key")) if isinstance(h, dict) and h.get("key") else json.dumps(h, sort_keys=True) for h in ((row or {}).get("holes") or [])}


def repair_goal(was, row):
    now = row["disposition"]
    if now == "spec_clear":
        return True, "the finding is cleared: spec_clear"
    if now == "spec_conditional" and row.get("policy") == "bounded":
        new = sorted(hole_keys(row) - hole_keys(was.get("row")))
        return (not new), (f"the repair opened new holes {new}" if new else "the finding is cleared: spec_conditional")
    return False, f"the finding is not cleared: the review is now {now}"


def non_regression(was, row):
    now = row["disposition"]
    if not was.get("ok"):
        return True, f"no review credential before ({was.get('class')}); now {now}"
    if was["class"] == "spec_clear":
        return now == "spec_clear", f"its review was spec_clear and is now {now}"
    return True, ""


class Rows:
    """The committed rows of the run, by law: written to its evidence file and pointed at."""

    def __init__(self, fake):
        self.fake = fake

    def __setitem__(self, law, row):
        self.fake.n += 1
        full = {"schema": "review_spec/1", "source": br.SOURCE, "credential": "production", "kind": "review", "where": {"stage": "r"},
                "check_key": f"ck{self.fake.n}", "operation": f"stage:r:{law}:{self.fake.n}|{law}|s0", "answer_sha": f"a{self.fake.n}",
                "request_sha": f"req:{law}", **row}
        br.emit(br.evidence_file(self.fake.run), self.fake.run.review_states, law, full)

    def __getitem__(self, law):
        return self.fake.own_status(self.fake.run, None, law)["row"]

    def __delitem__(self, law):
        self.fake.run.review_states.pop(law, None)


class FakeS:
    """The reviewer's side, by the review stage's interfaces."""

    def __init__(self, run):
        self.run, self.n = run, 0
        self.rows = Rows(self)
        self.next: dict[str, dict] = {}          # law → the row its next review in a candidate gives
        self.unplaced: set[str] = set()          # old finding keys whose target the correspondence leaves uncovered
        self.pending: set[str] = set()           # old finding keys whose target it leaves pending
        self.calls: list[dict] = []

    def own_status(self, run, ledger, law, *a, **k) -> dict:
        ptr = ((getattr(run, "review_states", None) or {}).get(law) or {}).get("last")
        row = br.read_rows(br.evidence_file(run)).get(ptr["row"]) if ptr else None
        if row is None:
            return {"ok": False, "class": "not_run", "why": "no committed review"}
        d = row["disposition"]
        return {"ok": d in CERTIFIED and (d != "spec_conditional" or row["policy"] == "bounded"), "class": d, "row": row}

    def ready(self, run, ledger, law) -> bool:
        return self.own_status(run, ledger, law)["ok"]

    def prior(self, run, ledger) -> dict:
        return {law: self.own_status(run, ledger, law) for law in run.review_states}

    def review_hook(self, run, ledger, prior, plans, target=None, goal=None, initiator=None, adopt=()):
        self.calls.append({"target": target, "goal": goal, "initiator": initiator})

        def hook(txn, aff):
            if target is None or target not in self.next:
                return []
            self.n += 1
            op = f"{initiator}|{target}|s0"
            ctx = Path(run.iter).relative_to(run.dir) / br.CALLS_DIR / str(initiator).replace(":", "_") / br.CONTEXT_FILE
            (run.dir / ctx).parent.mkdir(parents=True, exist_ok=True)
            (run.dir / ctx).write_text(json.dumps({"law_id": target}), encoding="utf-8")
            was = prior.get(target) or {"ok": False, "class": "not_run"}
            row = {"schema": "review_spec/1", "source": br.SOURCE, "credential": "production", "kind": "review", "where": {"candidate": txn.id},
                   "check_key": f"ck{self.n}", "operation": op, "answer_sha": f"sha:{op}", "request_sha": f"req:{target}",
                   "spec_context": str(ctx), **scripted_recheck(was.get("row"), self.next[target], self.unplaced, self.pending)}
            br.emit(txn.view.review_evidence_file, txn.view.review_states, target, row)
            txn.review_touched.add(target)
            ok, why = repair_goal(was, row) if goal == "finding" else non_regression(was, row)
            return [cand.CheckResult("review_non_regression", target, "pass" if ok else "fail", [why])]
        return hook

    def read_ops(self, run_or_dir) -> dict:
        return {f"{c['initiator']}|{c['target']}|s0": {"call_dir": f"calls/{c['initiator']}"} for c in self.calls if c["target"]}

    def reviewer_for(self, run):
        from types import SimpleNamespace
        calls = self.calls

        def recover(call_dir, opts=None):
            init = str(call_dir).split("calls/", 1)[1]
            target = next(c["target"] for c in calls if c["initiator"] == init)
            op = f"{init}|{target}|s0"
            return SimpleNamespace(state="answered", text=json.dumps({"answer_of": target}), response_sha=f"sha:{op}")

        def prepare(*a, **k):
            raise AssertionError("a repair never renders the law again: the context is kept with the call")
        return SimpleNamespace(recover=recover, prepare=prepare)


def law_sessions(outputs: dict[str, dict[str, str]], prompts: dict[str, str] | None = None, calls: list | None = None):
    """Each repair session's answer, by its law."""
    def run(prompt, cwd=None, out_dir=None, label="session", **_k):
        parts = Path(cwd).parts
        if "label_repair" not in parts:
            return
        law = next((l for l in outputs if l in parts), None)
        if calls is not None:
            calls.append((law, str(Path(cwd).relative_to(Path(cwd).parents[2])), label))
        if prompts is not None and law is not None:
            prompts[law] = (Path(cwd) / "prompt.md").read_text()
        for name, text in (outputs.get(law) or {}).items():
            (Path(cwd) / name).write_text(text, encoding="utf-8")
    return run


@contextmanager
def reviewed(outputs: dict[str, dict[str, str]], prompts: dict | None = None, repair_attempts: int = 2, recs=None, calls=None):
    """The label repair's world under `review: required` with the stand-in reviewer, the run's
    training-data table written from its fixed set (L-2 has no recording: no training data), every law
    reviewed clean, and the sessions answering by law."""
    with repairing(**({"recs": recs} if recs is not None else {})) as (run, ledger, training, by_id), ExitStack() as s:
        fake = FakeS(run)
        training_data.ensure(run.dir, list(L.values()), training.fixed)
        for name, f in (("required", lambda run_: True), ("own_status", fake.own_status), ("ready", fake.ready),
                        ("review_hook", fake.review_hook), ("prior", fake.prior), ("read_ops", fake.read_ops),
                        ("reviewer_for", fake.reviewer_for), ("repair_goal", repair_goal), ("hole_keys", hole_keys),
                        ("config", lambda run_: {"coverage": "strict", "repair_attempts": repair_attempts}),
                        ("run_stops", lambda run_: []), ("reviewer_refusal", lambda run_: None),
                        ("gate_route", lambda view, routed, said: []), ("revoke_unreviewed", lambda *a, **k: [])):
            s.enter_context(mock.patch.object(br, name, f, create=True))   # the review stage's names, some not on this branch's
        for name, v in (("SCHEMA", "review_spec/1"), ("CARRIED", CARRIED), ("CERTIFIED", CERTIFIED)):
            s.enter_context(mock.patch.object(br, name, v, create=True))
        s.enter_context(mock.patch.object(session, "run", law_sessions(outputs, prompts, calls)))
        for k in L:
            fake.rows[L[k]] = spec_row("spec_clear", law=L[k])
        yield run, ledger, training, by_id, fake


def repair(run, ledger, training, by_id, law, to_user=None):
    return label_repair.repair_law(run, ledger, training, by_id[law], [], label_repair.ontology.load(run.opts.ontology),
                                   GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user if to_user is not None else [])


def repairs(run, ledger, training, by_id, to_user):
    return label_repair.run_repairs(run, ledger, training, by_id, [], label_repair.ontology.load(run.opts.ontology),
                                    GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user)


def without_data(run, ledger, law: str) -> None:
    """A law without training data, as generation leaves it: planned, never routed by a label check."""
    ledger.entries[law].state = "planned"
    run.label_states.pop(law, None)


class Joint(Base):

    def test_one_session_shows_both_and_counts_once(self):
        prompts = {}
        with reviewed({L[5]: revise(N[5])}, prompts) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
            fake.next[L[5]] = spec_row("spec_finding", ["f2"])                 # one finding cleared; the labels as they were
            self.assertEqual(label_repair.awaiting(run, ledger), [L[5]])
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, L[5], to_user), "committed")
            text = prompts[L[5]]
            self.assertIn("## Label mismatches", text)                    # the label evidence ...
            self.assertIn("## Review findings", text)                     # ... and the findings, in one session
            self.assertIn("A second-vendor model decomposed the law's words", text)
            self.assertIn('"key": "f1"', text)
            self.assertIn("## Label evidence and review findings together", text)
            self.assertNotIn("Improving labels is not this repair's goal", text)
            self.assertNotIn("improving labels is not that repair's goal", text)
            self.assertIn("Repair goal: the joint goal", text)
            self.assertNotIn("On the candidate library a fresh complete review must report no finding", text)
            st = run.label_states[L[5]]
            self.assertEqual((st["repairs"], st["sessions"], st["state"]), (1, 1, "awaiting_label_repair"))
            self.assertNotIn("repairs", run.review_states.get(L[5], {}))  # one counter: the review keeps none
            self.assertEqual(fake.calls[-1], {"target": L[5], "goal": "finding", "initiator": f"repair:{L[5]}:label:1"})
            row = fake.rows[L[5]]                                         # the re-check's judgment, kept in the committed row
            self.assertEqual((row["recheck"]["resolved"], [f["key"] for f in row["findings"]]), (["f1"], ["f2"]))
            self.assertEqual(ledger.entries[L[5]].state, "planned")       # both must be clean to accept
            self.assertTrue(any("repair kept" in x for x in to_user), to_user)

    def test_a_candidate_neither_side_improves_is_rolled_back(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            fake.next[L[5]] = spec_row("spec_finding", ["f1"])
            before = (label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text()
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            st = run.label_states[L[5]]
            self.assertEqual(st["repairs"], 1)
            self.assertIn("neither the review nor the label check improved", st["last_repair"]["outcome"])
            self.assertEqual((label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text(), before)

    def test_a_review_regression_is_not_bought_by_a_label_gain(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            fake.next[L[5]] = spec_row("spec_finding", ["f1", "f9"])
            set_verdict(training, "r5a", N[5], "compliant")                # the label side improves
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            self.assertEqual(run.label_states[L[5]]["repairs"], 1)
            self.assertEqual(fake.rows[L[5]]["findings"][0]["key"], "f1")  # nothing staged was kept

    def test_fewer_findings_cannot_hide_a_new_finding_even_with_label_gain(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
            fake.next[L[5]] = spec_row("spec_finding", ["f9"])
            set_verdict(training, "r5a", N[5], "compliant")
            before = (label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text()
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            self.assertEqual([f["key"] for f in fake.rows[L[5]]["findings"]], ["f1", "f2"])
            self.assertEqual((label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text(), before)

    def test_a_matched_label_cannot_become_unknown_when_review_improves(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            fake.next[L[5]] = spec_row("spec_clear")
            set_verdict(training, "r5c", N[5], "unknown")  # previously a decided match
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            self.assertEqual(fake.rows[L[5]]["disposition"], "spec_finding")

    def test_a_label_gain_with_the_review_kept_is_kept_on_the_label_line(self):
        prompts = {}
        with reviewed({L[5]: revise(N[5])}, prompts) as (run, ledger, training, by_id, fake):
            fake.next[L[5]] = spec_row("spec_clear")                             # clear before and after
            set_verdict(training, "r5a", N[5], "compliant")
            set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "label")
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, L[5], to_user), "committed")
            self.assertEqual((run.label_states[L[5]]["outcome"], ledger.entries[L[5]].state), ("aligned", "accepted"))
            self.assertNotIn("## Label evidence and review findings together", prompts[L[5]])
            self.assertNotIn("## Review findings", prompts[L[5]])
            self.assertNotIn("Improving labels is not this repair's goal", prompts[L[5]])
            self.assertNotIn("review_dispute.json", prompts[L[5]])
            self.assertIn("Label repair 1 of", prompts[L[5]])
            self.assertEqual(fake.calls[-1], {"target": L[5], "goal": None, "initiator": f"repair:{L[5]}:label:1"})   # reviewed again
            self.assertTrue(any("label repair kept (goal met)" in x for x in to_user), to_user)

    def test_accepted_only_when_both_are_clean(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            fake.next[L[5]] = spec_row("spec_clear")
            set_verdict(training, "r5a", N[5], "compliant")
            set_verdict(training, "r5b", N[5], "violated")
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "committed")
            self.assertEqual((run.label_states[L[5]]["outcome"], ledger.entries[L[5]].state), ("aligned", "accepted"))

    def test_an_unconfirmed_old_target_rolls_back_as_one_attempt_with_no_hold(self):
        """Pending and uncovered alike: the candidate is not kept, nothing is committed as a credential,
        one attempt is counted, the diagnostics are kept and the next session is shown them; the law is
        never held for the operator."""
        for state in ("pending", "uncovered"):
            prompts = {}
            with self.subTest(state=state), reviewed({L[5]: revise(N[5])}, prompts) as (run, ledger, training, by_id, fake):
                fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
                fake.next[L[5]] = spec_row("spec_clear")
                setattr(fake, "pending" if state == "pending" else "unplaced", {"f2"})
                before = (label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text()
                to_user = []
                self.assertEqual(repair(run, ledger, training, by_id, L[5], to_user), "rolled_back")
                st = run.label_states[L[5]]
                self.assertEqual(st["repairs"], 1)
                self.assertNotIn("hold", st)
                self.assertNotEqual(ledger.entries[L[5]].state, "blocked")
                self.assertNotIn(f"decision:{L[5]}", ledger.entries[L[5]].gaps)
                self.assertEqual(fake.rows[L[5]]["disposition"], "spec_finding")          # the staged spec_clear row is not the credential
                self.assertEqual((label_repair.paths.LIBRARY / nodeid.rule_path(N[5])).read_text(), before)
                cov = st["last_repair"]["coverage"]
                self.assertEqual((cov[state], cov["pending" if state == "uncovered" else "uncovered"]), (["f2"], []))
                self.assertEqual(cov["targets"][0]["state"], state)
                staged = [r for r in br.read_rows(br.evidence_file(run)).values() if r.get("where", {}).get("candidate")]
                self.assertEqual(staged, [])                                           # never published into the run's rows
                self.assertFalse(any("held for you" in x for x in to_user))
                fake.next[L[5]] = spec_row("spec_clear")
                fake.pending, fake.unplaced = set(), set()
                self.assertEqual(repair(run, ledger, training, by_id, L[5]), "committed")
                self.assertIn(f"{state} (findings f2", prompts[L[5]])                  # the evidence reached the next session
                self.assertIn(f"scripted {state}", prompts[L[5]])

    def test_a_finding_with_an_aligned_label_check_is_repaired_on_the_review_line(self):
        prompts = {}
        with reviewed({L[1]: revise(N[1])}, prompts) as (run, ledger, training, by_id, fake):
            fake.rows[L[1]] = spec_row("spec_finding", ["f1"], law=L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"              # its label check aligned, its review not
            self.assertEqual(review_repair.line_of(run, ledger, L[1]), "review")
            self.assertIn(L[1], label_repair.awaiting(run, ledger))
            fake.next[L[1]] = spec_row("spec_clear", law=L[1])
            self.assertEqual(repair(run, ledger, training, by_id, L[1]), "committed")
            self.assertEqual(ledger.entries[L[1]].state, "accepted")
            text = prompts[L[1]]
            self.assertIn("## Review findings", text)
            self.assertIn("Improving labels is not this repair's goal", text)
            self.assertNotIn("## Label evidence and review findings together", text)
            self.assertIn("### Existing label-check results (non-regression context)", text)   # its labels must be kept
            self.assertIn("Review repair 1 of 2 for this law.", text)
            self.assertEqual(fake.calls[-1], {"target": L[1], "goal": "finding", "initiator": f"repair:{L[1]}:review:1"})

    def test_partial_progress_with_aligned_labels_is_kept_and_not_accepted(self):
        with reviewed({L[1]: revise(N[1])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[1]] = spec_row("spec_finding", ["f1", "f2"], law=L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"
            fake.next[L[1]] = spec_row("spec_finding", ["f2"], law=L[1])
            self.assertEqual(repair(run, ledger, training, by_id, L[1]), "committed")
            self.assertEqual((run.label_states[L[1]]["outcome"], ledger.entries[L[1]].state), ("aligned", "planned"))
            self.assertEqual([f["key"] for f in fake.rows[L[1]]["findings"]], ["f2"])
            self.assertEqual(review_repair.line_of(run, ledger, L[1]), "review")     # its next attempt is on the same line

    def test_partial_progress_with_aligned_labels_is_not_kept_when_its_labels_regress(self):
        with reviewed({L[1]: revise(N[1])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[1]] = spec_row("spec_finding", ["f1", "f2"], law=L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"
            fake.next[L[1]] = spec_row("spec_finding", ["f2"], law=L[1])
            set_verdict(training, "r1a", N[1], "violated")                  # a match lost
            self.assertEqual(repair(run, ledger, training, by_id, L[1]), "rolled_back")
            self.assertEqual([f["key"] for f in fake.rows[L[1]]["findings"]], ["f1", "f2"])

    def test_a_finding_with_aligned_labels_is_not_kept_when_its_labels_regress(self):
        with reviewed({L[1]: revise(N[1])}) as (run, ledger, training, by_id, fake):
            fake.rows[L[1]] = spec_row("spec_finding", ["f1"], law=L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"
            fake.next[L[1]] = spec_row("spec_clear", law=L[1])
            set_verdict(training, "r1a", N[1], "violated")                  # a match lost
            self.assertEqual(repair(run, ledger, training, by_id, L[1]), "rolled_back")
            self.assertEqual(fake.rows[L[1]]["disposition"], "spec_finding")


    def test_a_law_with_data_is_label_checked_once_its_review_decided(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            self.assertTrue(review_repair.label_checkable(run, ledger, L[5]))          # clear
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            self.assertTrue(review_repair.label_checkable(run, ledger, L[5]))          # findings: repaired with its labels
            for d in ("spec_incomplete", "spec_failed"):
                fake.rows[L[5]] = spec_row(d)
                self.assertFalse(review_repair.label_checkable(run, ledger, L[5]))
            del fake.rows[L[5]]
            self.assertFalse(review_repair.label_checkable(run, ledger, L[5]))         # not reviewed


PARAM = "p.repair_window"


def with_param(run, readers=()) -> None:
    """The run's readings hold `PARAM` = 3 s, reviewed by the operator, and the nodes `readers` read it."""
    for f in (Path(run.reading_file), Path(run.opts.reading)):
        d = json.loads(f.read_text())
        d.setdefault("params", []).append({"name": PARAM, "value": 3, "unit": "s", "convention": "t", "source": "t"})
        f.write_text(json.dumps(d))
    for n in readers:
        run.accepted_nodes[n]["params"] = [PARAM]


def tune(nid: str, value=5) -> dict[str, str]:
    """A revision of `nid` whose record proposes another value of `PARAM`."""
    rec = {k: v for k, v in node_rec(nid, params=[PARAM]).items() if k != "segmentation"}
    rec["param_proposals"] = [{"name": PARAM, "value": value, "unit": "s", "convention": "t", "source": "t"}]
    return {"record.jsonl": json.dumps(rec), "lean.diff": rule_diff(nid)}


def value_of(run) -> list:
    return [Reading(f).params[PARAM]["value"] for f in (run.reading_file, run.opts.reading)]


class Tuning(Base):
    """A joint repair is a label repair: in training its candidate tunes parameter values, kept only
    when neither check regresses (every law whose rules read a changed value is label-checked again); a
    review repair's candidate never tunes: a value change there is refused with its reason."""

    def test_a_joint_repair_that_tunes_is_kept_with_no_regression(self):
        with reviewed({L[5]: tune(N[5])}) as (run, ledger, training, by_id, fake):
            with_param(run, readers=(N[5], N[1]))
            fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
            fake.next[L[5]] = spec_row("spec_finding", ["f2"])                 # the review improves; the labels as they were
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "joint")
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "committed")
            self.assertEqual(value_of(run), [5, 5])
            e = Reading(run.reading_file).params[PARAM]
            self.assertEqual((e["history"][0]["from"], e["reviewed"]["value"]), (3, 3))
            checked = run.label_states[L[1]]["check"]                     # L-1 reads the value: checked again in the candidate
            self.assertIn("candidate", checked)

    def test_a_joint_repair_that_tunes_is_rolled_back_when_a_reader_regresses(self):
        with reviewed({L[5]: tune(N[5])}) as (run, ledger, training, by_id, fake):
            with_param(run, readers=(N[5], N[1]))
            fake.rows[L[5]] = spec_row("spec_finding", ["f1", "f2"])
            fake.next[L[5]] = spec_row("spec_finding", ["f2"])
            set_verdict(training, "r1a", N[1], "violated")                # L-1, reached only through the value, loses a match
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            self.assertEqual(value_of(run), [3, 3])
            self.assertIn(f"label_non_regression {L[1]}", run.label_states[L[5]]["last_repair"]["outcome"])

    def test_a_joint_repair_that_tunes_is_rolled_back_when_its_review_regresses(self):
        with reviewed({L[5]: tune(N[5])}) as (run, ledger, training, by_id, fake):
            with_param(run, readers=(N[5],))
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            fake.next[L[5]] = spec_row("spec_finding", ["f1", "f9"])           # a new finding
            set_verdict(training, "r5a", N[5], "compliant")               # the label side improves
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "rolled_back")
            self.assertEqual(value_of(run), [3, 3])

    def test_a_review_repair_that_tunes_is_refused_with_its_reason(self):
        with reviewed({L[1]: tune(N[1])}) as (run, ledger, training, by_id, fake):
            with_param(run, readers=(N[1],))
            fake.rows[L[1]] = spec_row("spec_finding", ["f1"], law=L[1])
            ledger.entries[L[1]].state = "planned"
            run.label_states[L[1]]["state"] = "awaiting_review"
            fake.next[L[1]] = spec_row("spec_clear", law=L[1])
            self.assertEqual(review_repair.line_of(run, ledger, L[1]), "review")
            to_user = []
            self.assertEqual(repair(run, ledger, training, by_id, L[1], to_user), "rolled_back")
            outcome = run.label_states[L[1]]["last_repair"]["outcome"]
            self.assertRegex(outcome, rf"^refused: .*proposed parameter `{re.escape(PARAM)}`: .*only a label repair in training")
            self.assertTrue(any(PARAM in x and "refused" in x for x in to_user), to_user)
            self.assertEqual(value_of(run), [3, 3])
            self.assertEqual(fake.rows[L[1]]["disposition"], "spec_finding")


class Disputes(Base):

    DISPUTE = {"finding": "f1", "kind": "words", "words": "proceed slowly",
               "why": "the finding reads a speed bound the words do not state; the label of r5b is a violation of the same conduct"}

    def test_a_dispute_holds_the_law_with_its_label_evidence(self):
        with reviewed({L[5]: {review_repair.DISPUTE_FILE: json.dumps(self.DISPUTE)}}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "dispute")
            st = run.label_states[L[5]]
            self.assertEqual({k: st["dispute"][k] for k in ("finding", "kind", "words", "why")}, self.DISPUTE)
            self.assertEqual(st["dispute"]["label"]["outcome"], "mismatch")
            self.assertEqual((ledger.entries[L[5]].state, st["repairs"]), ("blocked", 1))

    def test_a_dispute_of_another_kind_or_beside_a_change_is_refused(self):
        bad = {**self.DISPUTE, "kind": "label_conflict"}
        for outputs in ({review_repair.DISPUTE_FILE: json.dumps(bad)},
                        {review_repair.DISPUTE_FILE: json.dumps(self.DISPUTE), **revise(N[5])}):
            with self.subTest(outputs=sorted(outputs)), reviewed({L[5]: outputs}) as (run, ledger, training, by_id, fake):
                fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
                self.assertEqual(repair(run, ledger, training, by_id, L[5]), "refused")
                self.assertNotIn("dispute", run.label_states[L[5]])

    def test_no_dispute_is_read_without_findings(self):
        with reviewed({L[5]: {review_repair.DISPUTE_FILE: json.dumps(self.DISPUTE)}}) as (run, ledger, training, by_id, fake):
            self.assertEqual(repair(run, ledger, training, by_id, L[5]), "refused")     # S clear: a label repair alone


class WithoutData(Base):

    def test_never_label_checked_repaired_on_findings_and_accepted_apart(self):
        prompts = {}
        with reviewed({L[2]: revise(N[2])}, prompts) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            fake.rows[L[2]] = spec_row("spec_finding", ["f1"], law=L[2])
            fake.next[L[2]] = spec_row("spec_clear", law=L[2])
            self.assertFalse(review_repair.label_checkable(run, ledger, L[2]))
            to_user = []
            out = repairs(run, ledger, training, by_id, to_user)
            self.assertEqual(out[L[2]], ["committed"])
            st = run.label_states[L[2]]
            self.assertEqual((st["state"], st["repairs"], ledger.entries[L[2]].state), (review_repair.WITHOUT_DATA, 1, "accepted"))
            self.assertNotIn("check", st)                                  # never label-checked
            counted = review_repair.accepted_counts(run, ledger)
            self.assertEqual(counted[review_repair.WITHOUT_DATA], [L[2]])  # counted apart, never as unverified
            self.assertNotIn(L[2], counted["unverified"] + counted["aligned"])
            self.assertNotIn("## Label mismatches", prompts[L[2]])
            self.assertIn("## Review findings", prompts[L[2]])
            self.assertIn("Improving labels is not this repair's goal", prompts[L[2]])
            self.assertNotIn("## Label evidence and review findings together", prompts[L[2]])
            self.assertIn("Review repair 1 of 2 for this law.", prompts[L[2]])
            self.assertEqual([c["initiator"] for c in fake.calls if c["target"] == L[2]], [f"repair:{L[2]}:review:1"])

    def test_a_clean_review_is_accepted_without_a_repair(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            self.assertEqual(review_repair.route_without_data(run, ledger, []), {L[2]: review_repair.WITHOUT_DATA})
            self.assertEqual(ledger.entries[L[2]].state, "accepted")

    def test_nothing_moves_before_the_table_is_written(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            (run.dir / training_data.TABLE_FILE).unlink()
            self.assertEqual(review_repair.route_without_data(run, ledger, []), {})
            self.assertFalse(review_repair.label_checkable(run, ledger, L[5]))
            self.assertEqual(label_repair.awaiting(run, ledger), [])
            with self.assertRaises(training_data.TableError):
                review_repair.line_of(run, ledger, L[5])

    def test_its_attempts_are_the_reviews(self):
        with reviewed({L[2]: revise(N[2])}, repair_attempts=1) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            fake.rows[L[2]] = spec_row("spec_finding", ["f1"], law=L[2])
            fake.next[L[2]] = spec_row("spec_finding", ["f1"], law=L[2])         # no progress
            to_user = []
            out = repairs(run, ledger, training, by_id, to_user)
            self.assertEqual(out[L[2]], ["rolled_back"])
            self.assertEqual(ledger.entries[L[2]].state, "blocked")
            self.assertTrue(any("its repairs are spent" in x for x in to_user))

    def test_partial_progress_is_kept_and_never_accepts(self):
        """One of two findings resolved, the other's target still covered, nothing new: the candidate is
        kept, its fresh row (still on findings) becomes the law's review, one attempt is counted and the
        law is not accepted; the next attempt is measured against the kept row, and when the attempts
        are spent short of the complete goal the law is held as before."""
        with reviewed(Turns(L[2], N[2], 2), repair_attempts=2) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            fake.rows[L[2]] = spec_row("spec_finding", ["f1", "f2"], law=L[2])
            fake.next[L[2]] = spec_row("spec_finding", ["f2"], law=L[2])
            to_user = []
            out = repairs(run, ledger, training, by_id, to_user)
            self.assertEqual(out[L[2]], ["committed", "rolled_back"])       # the second resolves nothing more
            self.assertIn("the re-check resolved no listed finding", run.label_states[L[2]]["last_repair"]["outcome"])
            self.assertEqual([f["key"] for f in fake.rows[L[2]]["findings"]], ["f2"])
            st = run.label_states[L[2]]
            self.assertEqual((st["state"], st["repairs"]), (review_repair.AWAITING, 2))
            self.assertNotIn("check", st)                                  # never label-checked
            self.assertEqual(ledger.entries[L[2]].state, "blocked")         # attempts spent: held, never accepted
            self.assertNotIn(L[2], review_repair.accepted_counts(run, ledger)[review_repair.WITHOUT_DATA])
            self.assertTrue(any("repair kept" in x for x in to_user), to_user)

    def test_partial_progress_then_the_complete_goal_accepts(self):
        with reviewed(Turns(L[2], N[2], 2), repair_attempts=2) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            fake.rows[L[2]] = spec_row("spec_finding", ["f1", "f2"], law=L[2])
            review_repair.route_without_data(run, ledger, [])
            fake.next[L[2]] = spec_row("spec_finding", ["f2"], law=L[2])
            self.assertEqual(repair(run, ledger, training, by_id, L[2]), "committed")
            self.assertEqual(review_repair.route_without_data(run, ledger, [], laws=[L[2]]), {})
            self.assertEqual(ledger.entries[L[2]].state, "planned")         # partial progress accepts nothing
            self.assertTrue(review_repair.repairable(run, ledger, L[2]))
            fake.next[L[2]] = spec_row("spec_clear", law=L[2])
            self.assertEqual(repair(run, ledger, training, by_id, L[2]), "committed")
            self.assertEqual(review_repair.route_without_data(run, ledger, [], laws=[L[2]]), {L[2]: review_repair.WITHOUT_DATA})
            self.assertEqual((ledger.entries[L[2]].state, run.label_states[L[2]]["repairs"]), ("accepted", 2))

    def test_partial_progress_with_anything_new_or_unconfirmed_is_rolled_back(self):
        """A resolved finding does not buy a new hole, a new finding, or an old target left pending or
        uncovered: rolled back, one attempt counted, the old row kept, the law not accepted."""
        cases = {"new hole": (spec_row("spec_finding", ["f2"], ["h9"], law=L[2]), set(), set()),
                 "new finding": (spec_row("spec_finding", ["f2", "f3"], law=L[2]), set(), set()),
                 "uncovered": (spec_row("spec_finding", ["f2"], law=L[2]), {"f2"}, set()),
                 "pending": (spec_row("spec_finding", ["f2"], law=L[2]), set(), {"f2"})}
        for name, (nxt, unplaced, pending) in cases.items():
            with self.subTest(name), reviewed({L[2]: revise(N[2])}) as (run, ledger, training, by_id, fake):
                without_data(run, ledger, L[2])
                fake.rows[L[2]] = spec_row("spec_finding", ["f1", "f2"], law=L[2])
                review_repair.route_without_data(run, ledger, [])
                fake.next[L[2]], fake.unplaced, fake.pending = nxt, unplaced, pending
                before = (label_repair.paths.LIBRARY / nodeid.rule_path(N[2])).read_text()
                self.assertEqual(repair(run, ledger, training, by_id, L[2]), "rolled_back")
                self.assertEqual([f["key"] for f in fake.rows[L[2]]["findings"]], ["f1", "f2"])
                self.assertEqual((label_repair.paths.LIBRARY / nodeid.rule_path(N[2])).read_text(), before)
                self.assertEqual((run.label_states[L[2]]["repairs"], ledger.entries[L[2]].state), (1, "planned"))
                self.assertIn(f"review_non_regression {L[2]}: fail", run.label_states[L[2]]["last_repair"]["outcome"])


class Routing(Base):
    """The line of a law (`line_of`): joint only with findings and label evidence to repair, label with
    the label evidence alone, review with the findings alone, none with neither; and the sections each
    session kind is shown follow its line exactly."""

    def test_the_line_of_each_kind_of_law(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            line = lambda law: review_repair.line_of(run, ledger, law)
            self.assertEqual(run.label_states[L[5]]["state"], "awaiting_label_repair")
            self.assertEqual(line(L[5]), "label")                                     # label evidence, no finding
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            self.assertEqual(line(L[5]), "joint")                                     # both
            run.label_states[L[5]]["state"] = "awaiting_review"
            self.assertEqual(line(L[5]), "review")                                    # findings, the labels aligned
            fake.rows[L[5]] = spec_row("spec_clear")
            self.assertIsNone(line(L[5]))                                             # neither
            self.assertFalse(review_repair.repairable(run, ledger, L[5]))
            self.assertIsNone(line(L[2]))                                             # no training data, no finding
            fake.rows[L[2]] = spec_row("spec_finding", ["f1"], law=L[2])
            self.assertEqual(line(L[2]), "review")
            run.label_states[L[2]] = {"state": "awaiting_label_repair"}              # never label evidence without training data
            self.assertEqual(line(L[2]), "review")
            for st, want in (("spec_incomplete", "label"), ("spec_failed", "label")):     # no finding: the labels alone
                fake.rows[L[5]] = spec_row(st)
                run.label_states[L[5]]["state"] = "awaiting_label_repair"
                self.assertEqual(line(L[5]), want, st)
            with mock.patch.object(br, "required", lambda run_: False):
                self.assertEqual(line(L[1]), "label")

    def test_the_attempt_limit_follows_the_line(self):
        with reviewed({}, repair_attempts=7) as (run, ledger, training, by_id, fake):
            without_data(run, ledger, L[2])
            fake.rows[L[5]] = spec_row("spec_finding", ["f1"])
            self.assertEqual(review_repair.attempt_limit(run, L[5]), run.opts.label_repair_attempts)      # joint
            fake.rows[L[5]] = spec_row("spec_clear")
            self.assertEqual(review_repair.attempt_limit(run, L[5]), run.opts.label_repair_attempts)      # label
            run.label_states[L[5]]["state"] = "awaiting_review"
            self.assertEqual(review_repair.attempt_limit(run, L[5]), 7)                                   # review, with data
            self.assertEqual(review_repair.attempt_limit(run, L[2]), 7)                                   # review, without

    def test_a_clean_law_with_label_evidence_waits_for_its_review_to_allow_it(self):
        with reviewed({}) as (run, ledger, training, by_id, fake):
            fake.rows[L[5]] = spec_row("spec_incomplete")
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "label")
            self.assertFalse(review_repair.repairable(run, ledger, L[5]))              # its review does not allow it
            fake.rows[L[5]] = spec_row("spec_clear")
            self.assertTrue(review_repair.repairable(run, ledger, L[5]))

    def test_a_law_with_no_line_is_never_repaired(self):
        with reviewed({L[5]: revise(N[5])}) as (run, ledger, training, by_id, fake):
            run.label_states[L[5]]["state"] = "awaiting_review"
            with self.assertRaises(ValueError):
                repair(run, ledger, training, by_id, L[5])
            self.assertNotIn("active", run.label_states[L[5]])

    def test_the_sections_of_each_session_kind(self):
        """Rendered per kind: the label line shows none of the review sections; the joint line the
        findings and the joint section, never the review-only goal; the review line the findings and
        the review-only goal, never the joint section."""
        JOINT, GOAL, FINDINGS, DISPUTE = ("## Label evidence and review findings together", "Improving labels is not this repair's goal",
                                          "## Review findings", "`review_dispute.json`, written alone")
        cases = (("label", L[5], None, "awaiting_label_repair", set()),
                 ("joint", L[5], ["f1"], "awaiting_label_repair", {JOINT, FINDINGS, DISPUTE}),
                 ("review", L[1], ["f1"], "awaiting_review", {GOAL, FINDINGS, DISPUTE}),
                 ("review", L[2], ["f1"], None, {GOAL, FINDINGS, DISPUTE}))
        for line, law, keys, state, shown in cases:
            prompts = {}
            k = int(law.rsplit("-", 1)[1])
            with self.subTest(line=line, law=law), reviewed({law: revise(N[k])}, prompts) as (run, ledger, training, by_id, fake):
                if state is None:
                    without_data(run, ledger, law)
                else:
                    ledger.entries[law].state = "planned"
                    run.label_states[law]["state"] = state
                if keys:
                    fake.rows[law] = spec_row("spec_finding", keys, law=law)
                if state is None:
                    review_repair.route_without_data(run, ledger, [])
                self.assertEqual(review_repair.line_of(run, ledger, law), line)
                fake.next[law] = spec_row("spec_clear", law=law)
                repair(run, ledger, training, by_id, law)
                text = prompts[law]
                for part in (JOINT, GOAL, FINDINGS, DISPUTE):
                    (self.assertIn if part in shown else self.assertNotIn)(part, text)
                self.assertEqual(bool(re.search(r"(?m)^## Label mismatches", text)), line in ("label", "joint"))   # the label evidence
                self.assertEqual("Repair goal: the joint goal" in text, line == "joint")

    def test_every_line_asks_again_on_a_diff_that_does_not_apply(self):
        """A `lean.diff` patch cannot apply (a hunk with leading context and none trailing) is asked
        again in the same repair on every line that takes one, with the hunk patch rejected."""
        for line, law, keys, state in (("label", L[5], None, "awaiting_label_repair"), ("joint", L[5], ["f1"], "awaiting_label_repair"),
                                       ("review", L[1], ["f1"], "awaiting_review"), ("review", L[2], ["f1"], None)):
            k = int(law.rsplit("-", 1)[1])
            rp = nodeid.rule_path(N[k])
            bad = {**revise(N[k]), "lean.diff": f"--- {rp}\n+++ {rp}\n@@ -1,3 +1,4 @@\n import TrafficSpec.Core.Language.Rule\n"
                                                f" namespace {nodeid.rule_namespace(N[k])}\n -- v1\n+-- v2\n"}
            answers, calls = Turns(law, N[k], 1), []
            answers.turns.insert(0, bad)
            with self.subTest(line=line, law=law), reviewed(answers, calls=calls) as (run, ledger, training, by_id, fake):
                if state is None:
                    without_data(run, ledger, law)
                else:
                    ledger.entries[law].state = "planned"
                    run.label_states[law]["state"] = state
                if keys:
                    fake.rows[law] = spec_row("spec_finding", keys, law=law)
                if state is None:
                    review_repair.route_without_data(run, ledger, [])
                self.assertEqual(review_repair.line_of(run, ledger, law), line)
                fake.next[law] = spec_row("spec_clear", law=law)
                repair(run, ledger, training, by_id, law)
                self.assertEqual([c[2] for c in calls], ["session", "session_again"])
                d = next(run.dir.glob(f"iter-*/{calls[0][1]}"))
                self.assertIn("lean.diff does not apply to the files shown", (d / "first" / "validation.txt").read_text())
                self.assertIn("+-- v2", (d / "prompt_again.md").read_text().split("did not apply, as patch rejected them")[1])
                self.assertEqual((d / "validation.txt").read_text(), "accept")


class Goal(unittest.TestCase):

    def setUp(self):
        for name, v in (("repair_goal", repair_goal), ("hole_keys", hole_keys), ("CARRIED", CARRIED)):
            p = mock.patch.object(br, name, v, create=True)
            p.start()
            self.addCleanup(p.stop)

    def test_regression_improvement_and_clean(self):
        old = spec_row("spec_finding", ["f1", "f2"], ["h1"], policy="bounded")
        p = review_repair.spec_progress(old, scripted_recheck(old, spec_row("spec_clear")))
        self.assertEqual((p.regressed, p.improved, p.clean), ([], True, True))
        p = review_repair.spec_progress(old, scripted_recheck(old, spec_row("spec_finding", ["f2"], ["h1"])))
        self.assertEqual((p.regressed, p.improved, p.clean), ([], True, False))
        p = review_repair.spec_progress(old, scripted_recheck(old, spec_row("spec_conditional", holes=["h1"], policy="bounded")))
        self.assertTrue(p.clean)
        for new in (spec_row("spec_conditional", holes=["h1", "h2"], policy="bounded"), spec_row("spec_failed"),
                    spec_row("spec_finding", ["f1", "f2", "f3"], ["h1"])):
            p = review_repair.spec_progress(old, scripted_recheck(old, new))
            self.assertTrue(p.regressed and not p.improved, new)
        self.assertEqual(review_repair.spec_progress(old, scripted_recheck(old, spec_row("spec_clear"), {"f2"})).uncovered, ["f2"])
        same = review_repair.spec_progress(old, {**spec_row("spec_finding", ["f1", "f2"], ["h1"]), "kind": "carried"})   # carried: no re-check
        self.assertEqual((same.uncovered, same.improved, same.regressed), ([], False, []))
        unsent = review_repair.spec_progress(old, spec_row("spec_incomplete"))                     # no request sent: nothing assessed
        self.assertEqual((unsent.uncovered, unsent.improved), (["f1", "f2"], False))

    def test_keep(self):
        up = review_repair.SProgress(improved=True)
        flat = review_repair.SProgress()
        self.assertTrue(review_repair.keep("review", {"progress": up}, None)[0])              # partial progress is kept
        self.assertTrue(review_repair.keep("review", {"progress": review_repair.SProgress(clean=True)}, None)[0])
        for bad in (dict(regressed=["new holes ['h9']"]), dict(uncovered=["f2"]), dict(pending=["f2"])):
            self.assertFalse(review_repair.keep("review", {"progress": review_repair.SProgress(improved=True, **bad)}, None)[0], bad)
        self.assertFalse(review_repair.keep("review", {"progress": flat}, None)[0])
        self.assertFalse(review_repair.keep("review", {}, None)[0])                          # no review of the target
        self.assertFalse(review_repair.keep("review", {"progress": flat}, {"goal_met": True, "progress": "1 match"})[0])
        self.assertTrue(review_repair.keep("joint", {"progress": flat}, {"ok": True, "goal_met": True, "progress": "1 match"})[0])
        self.assertFalse(review_repair.keep("joint", {"progress": flat}, {"goal_met": False, "progress": "0"})[0])

    def test_initiators(self):
        self.assertEqual([review_repair.initiator("A", line, 2) for line in ("label", "joint", "review")],
                         ["repair:A:label:2", "repair:A:label:2", "repair:A:review:2"])


class RealCorrespondence(unittest.TestCase):
    """`spec_progress` and `keep` on the real correspondence (`spec_checks.finding_changes`) and the review
    stage's own goals, with S-shaped answers."""

    def row(self, a, ctx):
        from harness.phases import spec_checks
        d = spec_checks.derive(a, ctx)
        return {"law_id": ctx["law_id"], "policy": "strict", "findings": d["findings"], "holes": d["holes"],
                "disposition": spec_checks.disposition(spec_checks.answer_problems(a, ctx), d, "strict")}

    def progress(self, old_a, new_a, ctx=None):
        """The target's progress on its re-check `new_a` against its review `old_a`, every rule part counted changed
        (no earlier rendering is kept here)."""
        from types import SimpleNamespace
        from scripts.tests import test_spec_checks as S
        ctx = ctx or S.CTX
        old = self.row(old_a, ctx)
        new = br.after_recheck(SimpleNamespace(dir=Path("/nonexistent")), old, self.row(new_a, ctx), new_a,
                               SimpleNamespace(context=ctx, rules=""), "strict")
        return review_repair.spec_progress(old, new)

    def test_an_equal_count_swap_regresses_and_is_not_kept(self):
        from scripts.tests.test_spec_checks import L as loc, answer, cond, conduct, rating
        p = self.progress(answer([cond("c1"), conduct(r=rating("major_deviation"))]),
                          answer([cond("c1", r=rating("major_deviation", loc=loc("bind[0]"))), conduct()]))
        self.assertTrue(p.regressed and not p.improved)
        self.assertFalse(review_repair.keep("joint", {"progress": p}, {"ok": True, "goal_met": True, "progress": "1 match"})[0])

    def test_a_shifted_unfixed_finding_is_reviewed_not_new(self):
        from scripts.tests.test_spec_checks import CTX_AND, L as loc, answer, cond, conduct, rating
        p = self.progress(answer([cond("c1", r=rating("major_deviation", loc=loc("bind[0]"))),
                                  conduct(r=rating("major_deviation", loc=loc("obl.and[2]")))]),
                          answer([cond("c1"), conduct(r=rating("major_deviation", loc=loc("obl.and[1]")))]), CTX_AND)
        self.assertEqual((p.regressed, p.improved, p.clean, p.pending, p.uncovered), ([], True, False, [], []))
        self.assertIn("reviewed, not fixed", p.why)
        self.assertTrue(review_repair.keep("joint", {"progress": p}, None)[0])        # one side improved: kept, not yet clean
        self.assertTrue(review_repair.keep("review", {"progress": p}, None)[0])       # review-only: partial progress kept

    def test_a_deleted_added_condition_is_fixed_and_can_be_clean(self):
        from scripts.tests.test_spec_checks import answer, extra
        p = self.progress(answer(extras=[extra("place")]), answer())
        self.assertEqual((p.regressed, p.improved, p.clean, p.pending, p.uncovered), ([], True, True, [], []))
        self.assertTrue(review_repair.keep("review", {"progress": p}, None)[0])
        self.assertIsNone(review_repair.coverage_evidence(p))

    def test_holes_no_repair_is_shown_are_neither_regression_nor_unclean(self):
        """A new answer that fixes the finding but rests another difference on a load-bearing open premise, or
        states an open premise whose other meaning gives the words' own verdict, adds a hole no repair is shown
        (`behaviour_review.repair_holes`): the candidate is kept and clean, the row stays spec_incomplete."""
        from scripts.tests.test_spec_checks import CTX2, OPEN, SAME, L as loc, answer, bd, cond, conduct, rating
        old = answer([cond("c1"), conduct(r=rating("major_deviation"))])
        for premise, kind in ((OPEN, "conditional_difference"), (SAME, "open_premise_inconsistent")):
            new = answer([cond("c1", r=rating("major_deviation", loc=loc("bind[0]"), scenario=bd(words_premises=[premise]))),
                          conduct()])
            n = self.row(new, CTX2)
            self.assertEqual((n["disposition"], [h["kind"] for h in n["holes"]], br.repair_holes(n)), ("spec_incomplete", [kind], []))
            p = self.progress(old, new, CTX2)
            self.assertEqual((p.regressed, p.improved, p.clean), ([], True, True), (kind, p.why))
            self.assertEqual(review_repair.render_findings(n)["holes"], [], kind)

    def test_one_resolved_beside_a_new_finding_or_a_split_target_is_not_kept(self):
        from scripts.tests.test_spec_checks import L as loc, answer, cond, conduct, extra, rating
        two = answer([cond("c1", r=rating("major_deviation", loc=loc("bind[0]"))),
                      conduct(quote="shall stop before entering", r=rating("major_deviation"))])
        p = self.progress(two, answer([cond("c1"), conduct(quote="shall stop before entering", r=rating("major_deviation"))],
                                      extras=[extra("place")]))
        self.assertTrue(p.regressed and not p.improved, p.why)                       # c1 resolved, an added condition new
        self.assertFalse(review_repair.keep("review", {"progress": p}, None)[0])
        p = self.progress(two, answer([cond("c1"), conduct("c2", quote="shall stop"),
                                       conduct("c3", quote="before entering the crosswalk")]))
        self.assertEqual((p.regressed, p.improved, len(p.pending)), ([], False, 1), p.why)   # c1 resolved, the other re-split
        self.assertFalse(review_repair.keep("review", {"progress": p}, None)[0])

    def test_a_pending_target_is_neither_progress_nor_regression(self):
        from scripts.tests.test_spec_checks import answer, cond, conduct, rating
        p = self.progress(answer([cond("c1"), conduct(quote="shall stop before entering", r=rating("major_deviation"))]),
                          answer([cond("c1"), conduct("c2", quote="shall stop"), conduct("c3", quote="before entering the crosswalk")]))
        self.assertEqual((p.regressed, p.improved, len(p.pending), p.uncovered), ([], False, 1, []))
        self.assertFalse(review_repair.keep("joint", {"progress": p}, {"ok": True, "goal_met": True, "progress": "1 match"})[0])
        ev = review_repair.coverage_evidence(p)
        self.assertEqual((ev["pending"], ev["targets"][0]["state"]), (p.pending, "pending"))
        self.assertIn("split or merged", ev["targets"][0]["reason"])


class RecheckedEvidence(unittest.TestCase):
    """What a repair is shown of a listed finding a kept candidate's re-check assessed again and still found: the
    re-check's own description (its reason, behaviour difference and rule locations), as the run's reviewer judges
    the re-check's kept answer on its kept context, under the listed finding's key, with the rules that re-check was
    shown; every other listed finding, and every hole, as the review gave it, with the review's rules. On the real
    anchored correspondence (`behaviour_review.after_recheck`) and S's own judge; nothing is sent."""

    def setUp(self):
        import tempfile
        from scripts.tests.test_spec_checks import extra
        from scripts.tests.test_spec_anchored import anchored_ctx, earlier_answer, row_of
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(__import__("shutil").rmtree, self.dir, True)
        for name, text in (("r0", "OLD RULES"), ("r1", "NEW RULES")):
            (self.dir / name).mkdir()
            (self.dir / name / "rules.md").write_text(text)
        self.old_a = earlier_answer(extras=[extra(reason="OLD-EXTRA")])
        self.old = {**row_of(self.old_a), "policy": "strict", "rendered_rules": "r0/rules.md"}
        self.ctx = anchored_ctx(self.old_a)
        self.run = type("Run", (), {"dir": self.dir})()
        from harness.phases import review_spec
        patch = mock.patch.object(br, "reviewer_for", lambda run: review_spec.Spec())
        patch.start()
        self.addCleanup(patch.stop)

    def recheck(self, c1=None, extra_reason="NEW-EXTRA") -> dict:
        """The target's row after a re-check whose answer gives c1 rated `c1` again (a major deviation with a new
        reason at another location by default) and the added condition again with `extra_reason`."""
        import hashlib
        from types import SimpleNamespace
        from scripts.tests.test_spec_checks import L as loc, answer, cond, conduct, extra, rating
        from scripts.tests.test_spec_anchored import again, row_of
        c1 = c1 or rating("major_deviation", loc=loc("obl.implies[0]"), reason="NEW-REASON")
        new_a = again(answer(conds=[cond("c1", r=c1), conduct()], extras=[extra(reason=extra_reason, loc=loc("obl"))]))
        raw = json.dumps({"text": json.dumps(new_a), "status": "completed"}).encode()
        (self.dir / "r1" / "response.json").write_bytes(raw)
        (self.dir / "r1" / "spec_context.json").write_text(json.dumps(self.ctx))
        fresh = {**row_of(new_a, self.ctx, hashlib.sha256(raw).hexdigest()), "policy": "strict", "operation": "op:recheck",
                 "response_path": "r1/response.json", "spec_context": "r1/spec_context.json", "rendered_rules": "r1/rules.md"}
        return br.after_recheck(self.run, self.old, fresh, new_a, SimpleNamespace(context=self.ctx, rules=""), "strict")

    @staticmethod
    def shown(text: str) -> list[dict]:
        return json.loads(text.split("```json\n", 1)[1].split("\n```", 1)[0])

    def test_a_finding_still_found_is_shown_as_the_recheck_describes_it(self):
        row = self.recheck()
        self.assertEqual(len(row["recheck"]["reviewed"]), 2)
        self.assertEqual([f["key"] for f in row["findings"]], [f["key"] for f in self.old["findings"]])
        self.assertIn("OLD-EXTRA", json.dumps(row["findings"]))                    # the row keeps the listed form
        text = review_repair.evidence_of(self.run, row)
        shown = self.shown(text)
        self.assertEqual([f["key"] for f in shown], [f["key"] for f in self.old["findings"]])   # the listed keys, for a dispute
        self.assertEqual([(f.get("reason"), f["location"]["path"]) for f in shown],
                         [("NEW-REASON", "obl.implies[0]"), ("NEW-EXTRA", "obl")])
        self.assertNotIn("OLD-EXTRA", text)
        self.assertIn("2 of these findings", text)
        self.assertIn("`op:recheck`", text)
        self.assertIn("### The rules as the latest re-check was shown them\n\nNEW RULES", text)
        self.assertNotIn("OLD RULES", text)                                         # nothing is shown in its listed form
        self.assertNotIn("### The rules as the review was shown them", text)

    def test_the_findings_left_after_one_is_resolved_and_the_holes_keep_the_reviews_rules(self):
        from scripts.tests.test_spec_checks import L as loc, rating
        self.old["holes"] = [{"key": "h1", "kind": "cannot_rate", "obligation": "o1", "condition": "c2", "reason": "OLD-HOLE",
                              "location": loc("obl.implies[1]")}]
        row = self.recheck(c1=rating(loc=loc("bind[0]")))                         # c1 fixed: only the added condition is left
        self.assertEqual((len(row["recheck"]["resolved"]), len(row["recheck"]["reviewed"])), (1, 1))
        text = review_repair.evidence_of(self.run, row)
        self.assertEqual([f.get("reason") for f in self.shown(text)], ["NEW-EXTRA"])
        self.assertIn("1 of these findings", text)
        self.assertIn("Every hole is shown as the law's review gave it", text)
        self.assertIn("OLD-HOLE", text)
        self.assertLess(text.index("NEW RULES"), text.index("### The rules as the review was shown them\n\nOLD RULES"))

    def test_the_listed_form_stands_when_the_recheck_cannot_be_read_again(self):
        def listed(row):
            text = review_repair.evidence_of(self.run, row)
            self.assertNotIn("of these findings", text)
            self.assertIn("### The rules as the review was shown them\n\nOLD RULES", text)
            self.assertNotIn("NEW RULES", text)
            return [f.get("reason") for f in self.shown(text)]
        row = self.recheck()
        self.assertEqual(listed({**row, "recheck": {**row["recheck"], "anchored": False}}), ["why", "OLD-EXTRA"])
        self.assertEqual(listed({k: v for k, v in row.items() if k != "recheck"}), ["why", "OLD-EXTRA"])
        with mock.patch.object(br, "reviewer_for", mock.Mock(side_effect=br.ReviewerUnavailable("not fixed", executed=False))):
            self.assertEqual(listed(row), ["why", "OLD-EXTRA"])
        (self.dir / "r1" / "response.json").write_text(json.dumps({"text": "{}", "status": "completed"}))   # not the answer judged
        self.assertEqual(listed(row), ["why", "OLD-EXTRA"])

    def test_a_carried_row_is_shown_as_the_recheck_of_the_row_it_carries(self):
        row = {**self.recheck(), "schema": br.SCHEMA, "source": br.SOURCE}
        (self.dir / br.EVIDENCE_FILE).write_text(json.dumps(row) + "\n")
        carried = {k: v for k, v in row.items() if k != "recheck"} | {"kind": "carried", "carries": br.row_sha(row)}
        self.assertEqual([f.get("reason") for f in self.shown(review_repair.evidence_of(self.run, carried))], ["NEW-REASON", "NEW-EXTRA"])
        other = {**carried, "findings": carried["findings"][:1]}                     # it lists other findings: its own form
        self.assertEqual([f.get("reason") for f in self.shown(review_repair.evidence_of(self.run, other))], ["why"])


if __name__ == "__main__":
    unittest.main()
