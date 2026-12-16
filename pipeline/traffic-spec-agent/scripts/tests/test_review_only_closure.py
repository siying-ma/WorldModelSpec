"""The review-only repair closed end to end in a labels stage under `review: required`, through the
loop's own pass (`loop.label_route`, then `label_repair.run_repairs`): a law whose review stands on
findings and that has no label evidence to repair is repaired on its findings alone (`review_repair`
line `review`), its candidate re-reviewed anchored on the law's committed row (the earlier answer's
items shown again and the new answer read by id, `spec_checks.anchored_changes`), kept when it improves
and nothing regresses, and accepted once the review goal is met:
- a law without training data is never label-checked and is accepted as
  `accepted_without_training_data`;
- a law with training data whose plain labels are matched or unknown only for reasons the data must
  remove (an `absent_atom` of an atom its source manifest declares absent) is routed `unverified` by
  its label check, has no label repair, still has its review findings repaired, and is accepted with
  the outcome `unverified`, counted apart from aligned;
- a candidate whose re-review regresses is rolled back as one counted attempt, the law's review row,
  library, label state and ledger state left as they were, and the next attempt is allowed until the
  review line's limit, after which the law is held for the operator.

The world is the review stage's label repair world (`test_behaviour_review_stage.labelled`): the
library, the candidate, the snapshot, the ledger, the routing, the label check, the review hook and
the anchored correspondence are the real ones; the reviewer is the scripted S-shaped stand-in, here
offering an anchored re-review whose context shows the earlier items on fixed spans; the repair
sessions are scripted per law."""
import functools
import hashlib
import json
import unittest
from contextlib import ExitStack, contextmanager
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness import loop
from harness.agents import session
from harness.model import nodeid
from harness.phases import behaviour_review as br
from harness.phases import label_repair, review_repair, spec_checks, training_data
from harness.store.gaps import GapLedger
from scripts.tests import fake_reviewer
from scripts.tests import test_label_repair as tlr
from scripts.tests.test_behaviour_review_stage import persist_of, review, script, stage
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N, RECS
from scripts.tests.test_label_repair_session import repairing
from scripts.tests.test_review_spec_repair import law_sessions, revise

QUOTE = "proceed slowly"
ATOM = "st.lane_direction"
#: L-5's recordings: two plain labels unknown only because the source declares an atom absent, one a match.
DATA_UNKNOWN = [["unknown", {"x": 1}, [f"absent_atom:{ATOM.replace('.', '_')}"]]]
RECS_U = [r for r in RECS if r[1] != L[5]] + [("r5a", L[5], "compliant", False, {N[5]: DATA_UNKNOWN}),
                                              ("r5b", L[5], "violation", False, {N[5]: DATA_UNKNOWN}),
                                              ("r5c", L[5], "compliant", False, {N[5]: [["compliant", {"x": 1}]]})]


def at(law: str) -> list:
    """The span the stand-in shows the law's quoted words on, in every render."""
    return [law, 0, len(QUOTE)]


def spec_finding(law: str, key: str, condition: str = "C1") -> dict:
    return {"key": key, "kind": "deviation", "item": "condition", "obligation": "O1", "condition": condition, "at": at(law),
            "law_quote": QUOTE, "quote_source": law, "distinction_changed": "action", "reason": "the rule decides another action"}


def spec_answer(law: str, *findings) -> dict:
    """An S-shaped answer: the law's one obligation and condition, rated, and `findings`."""
    return {"obligations": [{"id": "O1", "quote": QUOTE, "quote_source": law,
                             "conditions": [{"id": "C1", "kind": "required_conduct", "quote": QUOTE, "quote_source": law,
                                             "rating": "deviation" if findings else "match"}]}],
            "rule_extra_conditions": [], "findings": list(findings), "holes": [], "problems": []}


def anchoring(fake) -> list:
    """The stand-in offering an anchored re-review: every context names its law (`law_id`); given the
    earlier items, its context shows them located on the fixed span with the earlier answer's digest,
    its request names that digest, and its request without them is `plain_sha`. Returns the earlier
    items' digests each render received, by law."""
    seen, orig = [], fake.prepare

    def prepare(view, reading, ledger, law, base, earlier=None):
        r = orig(view, reading, ledger, law, base)
        seen.append((law, (earlier or {}).get("answer_sha")))
        ctx = {**r.context, "law_id": law}
        if earlier is None:
            return SimpleNamespace(**{**vars(r), "context": ctx})
        ctx["earlier"] = {"answer_sha": earlier["answer_sha"], "dropped": [],
                          "rule_extra_conditions": list(earlier.get("rule_extra_conditions") or []),
                          "obligations": [dict(ob, at=at(law), conditions=[dict(c, at=at(law)) for c in ob.get("conditions") or []])
                                          for ob in earlier.get("obligations") or []]}
        prompt = r.prompt + json.dumps({"earlier": earlier["answer_sha"]})
        return SimpleNamespace(**{**vars(r), "context": ctx, "prompt": prompt, "plain_sha": r.request_sha,
                                  "request_sha": hashlib.sha256(prompt.encode()).hexdigest()})
    fake.anchoring = lambda: True
    fake.prepare = prepare
    return seen


@contextmanager
def closing(first: dict, recs=RECS_U, repair_attempts: int = 2):
    """The labels stage of a run that requires the review (L-2 has no recording: no training data;
    L-5's source manifest declares `ATOM` absent), every law with a node reviewed on the library as it
    is (`first`: a law's answer other than clear), each repair session revising its law's rule."""
    fake = fake_reviewer.install()
    seen = anchoring(fake)
    dataset = functools.partial(tlr.make_dataset, manifest={"atoms": {ATOM: "absent"}})
    with mock.patch.object(tlr, "make_dataset", dataset), \
            repairing(recs=recs) as (run, ledger, training, by_id), ExitStack() as s:
        training_data.ensure(run.dir, list(L.values()), training.fixed)
        stage(run, "labels", repair_attempts=repair_attempts)
        persist = persist_of(run, ledger)
        for law in (L[1], L[2], L[3], L[5]):
            script(fake, law, first.get(law, spec_answer(law)))
            review(run, ledger, law, persist)
        s.enter_context(mock.patch.object(session, "run", law_sessions({L[2]: revise(N[2]), L[5]: revise(N[5])})))
        yield run, ledger, training, by_id, fake, seen, persist


def repairs(run, ledger, training, by_id, to_user):
    return label_repair.run_repairs(run, ledger, training, by_id, [], label_repair.ontology.load(run.opts.ontology),
                                    GapLedger.for_run(label_repair.paths.GAPS_DIR, run), [], to_user)


def without_data(run, ledger, law: str) -> None:
    """A law without training data, as generation leaves it: planned, never routed by a label check."""
    ledger.entries[law].state = "planned"
    run.label_states.pop(law, None)


def routed_by_labels(run, ledger, training, law: str, to_user: list) -> None:
    """The label stage's routing of a law whose review stands on findings: its earlier acceptance
    revoked by the review (`revoke_unreviewed`), then its label check on the library as it is."""
    br.revoke_unreviewed(run, ledger, to_user)
    loop.label_route(run, ledger, training, to_user)


def rule_text(law_node: str) -> str:
    return (label_repair.paths.LIBRARY / nodeid.rule_path(law_node)).read_text()


class ReviewOnlyClosure(Base):

    def test_without_training_data_finding_repaired_anchored_and_accepted_apart(self):
        with closing({L[2]: spec_answer(L[2], spec_finding(L[2], "f1"))}) as (run, ledger, training, by_id, fake, seen, persist):
            without_data(run, ledger, L[2])
            was = br.own_status(run, ledger, L[2])["row"]
            self.assertEqual(was["disposition"], "spec_finding")
            script(fake, L[2], spec_answer(L[2]))                                   # the re-review clears the finding
            to_user = []
            with mock.patch.object(spec_checks, "anchored_changes", wraps=spec_checks.anchored_changes) as anchored:
                out = repairs(run, ledger, training, by_id, to_user)
            self.assertEqual(out, {L[2]: ["committed"]})
            self.assertEqual([sha for law, sha in seen if law == L[2]][-1], was["answer_sha"])   # anchored on the committed row
            self.assertTrue(anchored.called)                                     # and read by id
            st = run.label_states[L[2]]
            self.assertEqual((st["state"], st["repairs"], ledger.entries[L[2]].state), (review_repair.WITHOUT_DATA, 1, "accepted"))
            self.assertNotIn("check", st)                                        # never label-checked
            s = br.own_status(run, ledger, L[2])
            self.assertEqual((s["ok"], s["class"]), (True, "spec_clear"))
            self.assertEqual(br.input_key_of(s["row"]), s["row"]["plain_input_key"])
            counted = review_repair.accepted_counts(run, ledger)
            self.assertEqual(counted[review_repair.WITHOUT_DATA], [L[2]])
            self.assertNotIn(L[2], counted["aligned"] + counted["unverified"])
            prompt = next(run.dir.glob(f"iter-*/label_repair/{L[2]}/repair-01/prompt.md")).read_text()
            self.assertIn("## Review findings", prompt)
            self.assertNotIn("## Label mismatches", prompt)

    def test_data_unknown_labels_get_no_label_repair_and_the_findings_are_repaired(self):
        with closing({L[5]: spec_answer(L[5], spec_finding(L[5], "f1"))}) as (run, ledger, training, by_id, fake, seen, persist):
            to_user = []
            routed_by_labels(run, ledger, training, L[5], to_user)
            st = run.label_states[L[5]]
            self.assertEqual((st["outcome"], st["state"], ledger.entries[L[5]].state), ("unverified", "awaiting_review", "planned"))
            self.assertEqual(st["coverage"], {"eligible": 3, "matched": 1})
            check = json.loads((run.dir / st["check"]).read_text())
            blockers = [b for x in check["scored"] if x["status"] == "unknown" for b in x["blockers"]]
            self.assertEqual({(b["class"], b["handling"]) for b in blockers}, {("source_unobserved", "data")})
            self.assertTrue(training_data.has_training_data(run.dir, L[5]))
            self.assertFalse(review_repair.label_evidence(run, L[5]))           # no label repair to make
            self.assertEqual(review_repair.line_of(run, ledger, L[5]), "review")
            self.assertEqual(review_repair.attempt_limit(run, L[5]), 2)          # the review configuration's
            self.assertEqual(label_repair.awaiting(run, ledger), [L[5]])
            was = br.own_status(run, ledger, L[5])["row"]
            script(fake, L[5], spec_answer(L[5]))
            with mock.patch.object(spec_checks, "anchored_changes", wraps=spec_checks.anchored_changes) as anchored:
                out = repairs(run, ledger, training, by_id, to_user)
            self.assertEqual(out, {L[5]: ["committed"]})
            self.assertEqual([sha for law, sha in seen if law == L[5]][-1], was["answer_sha"])
            self.assertTrue(anchored.called)
            st = run.label_states[L[5]]
            self.assertEqual((st["state"], st["outcome"], st["repairs"], ledger.entries[L[5]].state),
                             ("accepted", "unverified", 1, "accepted"))
            self.assertIn("candidate", st["check"])                              # its labels checked again in the candidate, kept
            self.assertEqual(st["coverage"], {"eligible": 3, "matched": 1})
            counted = review_repair.accepted_counts(run, ledger)
            self.assertIn(L[5], counted["unverified"])
            self.assertNotIn(L[5], counted["aligned"] + counted[review_repair.WITHOUT_DATA])
            prompt = next(run.dir.glob(f"iter-*/label_repair/{L[5]}/repair-01/prompt.md")).read_text()
            self.assertIn("## Review findings", prompt)
            self.assertIn("Improving labels is not this repair's goal", prompt)
            self.assertIn("### Existing label-check results (non-regression context)", prompt)
            self.assertNotIn("## Label evidence and review findings together", prompt)
            ops = set(br.read_ops(run))
            self.assertIn(br.op_id(f"repair:{L[5]}:review:1", L[5]), ops)

    def test_a_regression_is_rolled_back_counted_and_retried_until_the_limit(self):
        def setup(law, run, ledger, training, to_user):
            if law == L[2]:
                without_data(run, ledger, law)
            else:
                routed_by_labels(run, ledger, training, law, to_user)

        for law, k in ((L[2], 2), (L[5], 5)):
            # f1 resolved, a new finding beside it: on f1's words, in another distinction (f1 rated again would be no regression)
            regress = spec_answer(law, {**spec_finding(law, "f9", condition="C2"), "distinction_changed": "place"})
            for second, want in ((spec_answer(law), ["rolled_back", "committed"]), (regress, ["rolled_back", "rolled_back"])):
                with self.subTest(law=law, second="clear" if second is not regress else "regress"), \
                        closing({law: spec_answer(law, spec_finding(law, "f1"))}) as (run, ledger, training, by_id, fake, seen, persist):
                    to_user = []
                    setup(law, run, ledger, training, to_user)
                    was = br.own_status(run, ledger, law)["row"]
                    before = rule_text(N[k])
                    state0 = review_repair.AWAITING if law == L[2] else "awaiting_review"   # the state its repairs leave it in
                    script(fake, law, regress, second)
                    real = label_repair.repair_law
                    after_first = {}

                    def watch(run_, ledger_, *a, **kw):
                        r = real(run_, ledger_, *a, **kw)
                        if not after_first:                              # the state the first, regressing attempt leaves
                            st = run_.label_states[law]
                            after_first.update(result=r, state=st["state"], repairs=st.get("repairs"), active=st.get("active"),
                                               attempts=list(st.get("attempts") or []), outcome=(st.get("last_repair") or {}).get("outcome"),
                                               ledger=ledger_.entries[law].state, row=br.own_status(run_, ledger_, law)["row"],
                                               rule=rule_text(N[k]), repairable=review_repair.repairable(run_, ledger_, law))
                        return r
                    with mock.patch.object(label_repair, "repair_law", watch):
                        out = repairs(run, ledger, training, by_id, to_user)
                    self.assertEqual(out, {law: want})
                    f = after_first
                    self.assertEqual(f["result"], "rolled_back")
                    self.assertEqual((f["state"], f["repairs"], f["active"], f["ledger"]), (state0, 1, None, "planned"))
                    self.assertEqual([(x["result"], x["counted"], x["kept"]) for x in f["attempts"]], [("rolled_back", True, False)])
                    self.assertIn(f"review_non_regression {law}: fail", f["outcome"])
                    self.assertIn("new findings", f["outcome"])
                    self.assertEqual(f["row"], was)                                 # nothing of the candidate published
                    self.assertEqual(f["rule"], before)
                    self.assertTrue(f["repairable"])                                # the next attempt is allowed
                    shas = [sha for l_, sha in seen if l_ == law][-2:]
                    self.assertEqual(shas, [was["answer_sha"]] * 2)                 # both re-reviews anchored on the committed row
                    st = run.label_states[law]
                    self.assertEqual([x["counted"] for x in st["attempts"]], [True, True])
                    if want[-1] == "committed":
                        self.assertEqual((st["repairs"], ledger.entries[law].state), (2, "accepted"))
                        self.assertEqual(st["state"], review_repair.WITHOUT_DATA if law == L[2] else "accepted")
                    else:                                                           # the review line's limit spent: held
                        self.assertEqual((st["repairs"], st["state"], st.get("active")), (2, state0, None))
                        self.assertEqual(ledger.entries[law].state, "blocked")
                        self.assertEqual(ledger.entries[law].gaps, [f"decision:{law}"])
                        self.assertEqual(br.own_status(run, ledger, law)["row"], was)
                        self.assertEqual(rule_text(N[k]), before)
                        self.assertNotIn(law, label_repair.awaiting(run, ledger))
                        self.assertTrue(any(f"`{law}`: its repairs are spent" in x for x in to_user), to_user)


if __name__ == "__main__":
    unittest.main()
