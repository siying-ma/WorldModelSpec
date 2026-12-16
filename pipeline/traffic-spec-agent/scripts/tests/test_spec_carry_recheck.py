"""A term grounded in a shown approved operator entry, and stored review answers judged again under a newer
implementation of the reviewer.

- Grounding (`spec_checks.answer_problems`, `derive`): a grounding whose source names an approved entry of
  `operator_entries` (exactly or in square brackets) and whose words are in that entry's text is valid and no
  hole; words not in the text, a pending entry, an unknown id, or a context that shows no operator entries
  invalidate the answer as before.
- Re-check of stored answers (`behaviour_review.recheck_stored`): a law whose last row was made by another
  implementation on the request it has today is judged again from its stored answers by today's checks, with
  no call: carried with the judgment derived again (two samples combined again, each from its stored answer),
  the row recording both implementation digests; an answer today's checks fail, or a changed request, is
  reviewed afresh; a failed first answer valid today is carried by a reviewer of one sample and adopted as the
  first sample by a reviewer of two, whose second sample is asked.
- The operator-entry case: an answer that failed only because it grounded a term in a shown approved operator
  entry becomes valid under today's checks and is carried, in the run itself and in a subset run that copied
  the failed row.
No model, no Lean: the reviewer is the scripted stand-in (`fake_reviewer`); the operator-entry case judges with
S's own checks."""
import json
import unittest
from types import SimpleNamespace
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import spec_checks as K
from harness.phases import review_spec
from scripts.tests import fake_reviewer
from scripts.tests.fake_reviewer import CLEAR, answer, finding
from scripts.tests.test_behaviour_review_stage import live_rows, rewrite, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_review_only_closure import spec_answer, spec_finding
from scripts.tests.test_spec_checks import CTX, TERM, conduct, cond
from scripts.tests.test_spec_checks import answer as spec_checks_answer
from scripts.tests.test_spec_two_samples import two_samples

RULING = "A street corner is the point where the curb lines of two roadways meet."
OCTX = dict(CTX, operator_entries={
    "r-corner": {"status": "approved", "text": RULING, "law": "T-1", "quote": "crosswalk"},
    "r-open": {"status": "pending", "text": "Does a corner include the curb ramp?", "law": "T-1", "quote": "crosswalk"}})


def grounded(source: str, words: str = "where the curb lines of two roadways meet") -> dict:
    """A valid S answer whose subject term is grounded in `source` with `words`."""
    return spec_checks_answer([cond("c1", terms=[dict(TERM, grounding=words, grounding_source=source)]), conduct()])


class OperatorGrounding(unittest.TestCase):

    def judged(self, a, ctx=OCTX):
        p = K.answer_problems(a, ctx)
        d = K.derive(a, ctx) if not p else K.empty()
        return p, d, K.disposition(p, None if p else d, "strict")

    def test_a_term_grounded_in_a_shown_approved_operator_entry_is_valid_and_no_hole(self):
        for source in ("r-corner", "[r-corner]"):
            with self.subTest(source=source):
                self.assertTrue(K.operator_grounding(OCTX, source, "where the curb lines of two roadways meet"))
                p, d, disp = self.judged(grounded(source))
                self.assertEqual((p, d["holes"], disp), ([], [], "spec_clear"))

    def test_words_not_in_the_entry_a_pending_or_unknown_entry_or_no_entries_stay_invalid(self):
        where = "obligations[0].conditions[0].terms[0].grounding"
        cases = ((grounded("r-corner", "every person who drives"), OCTX,
                  f"{where}: quote not found in the operator entry 'r-corner'"),
                 (grounded("r-open", "the curb ramp"), OCTX, f"{where}: source 'r-open' is not shown"),
                 (grounded("r-none"), OCTX, f"{where}: source 'r-none' is not shown"),
                 (grounded("r-corner"), CTX, f"{where}: source 'r-corner' is not shown"))
        for a, ctx, problem in cases:
            with self.subTest(problem=problem):
                p, _d, disp = self.judged(a, ctx)
                self.assertEqual((p, disp), ([problem], "spec_failed"))
        self.assertFalse(K.operator_grounding(OCTX, "r-open", "the curb ramp"))

    def test_a_source_among_the_shown_sources_is_checked_there_as_before(self):
        ctx = dict(OCTX, operator_entries=dict(OCTX["operator_entries"], **{"def:driver": OCTX["operator_entries"]["r-corner"]}))
        p, _d, _disp = self.judged(grounded("def:driver"), ctx)
        self.assertEqual(p, ["obligations[0].conditions[0].terms[0].grounding: quote not found in 'def:driver'"])


def by_impl(fake):
    """The stand-in's checks made to depend on its implementation: an answer's `by_impl[<impl>]` replaces its
    findings, holes or problems when judged under that implementation."""
    judge = fake.judge

    def under(text, rendered, policy, status=None):
        a = json.loads(text)
        a.update((a.get("by_impl") or {}).get(fake.impl) or {})
        return judge(json.dumps(a), rendered, policy, status)
    fake.judge = under


def last(run, law):
    return live_rows(run)[run.review_states[law]["last"]["row"]]


class StoredAnswersRechecked(Base):

    def test_an_identical_request_under_another_implementation_is_carried_with_its_judgment_derived_again(self):
        with rworld() as (run, ledger, fake, persist):
            by_impl(fake)
            script(fake, L[1], {**answer(finding()), "by_impl": {"fake-v2": {"findings": []}}})
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_finding")
            first, was = last(run, L[1]), fake.digest()
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            row = last(run, L[1])
            self.assertEqual(len(fake.sends), 1)                                   # no call
            self.assertEqual((row["kind"], row["carries"], row["operation"], row["answer_sha"], row["findings"]),
                             ("carried", br.row_sha(first), first["operation"], first["answer_sha"], []))
            self.assertEqual(row["rechecked"], {"impl_was": was, "impl": fake.digest(), "row": br.row_sha(first),
                                                "disposition_was": "spec_finding"})
            self.assertEqual(row["impl"], {"spec": fake.digest()})
            self.assertNotEqual(row["spec_input_key"], first["spec_input_key"])          # today's key, under today's implementation
            # unchanged since: the carried row is carried as any row is
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            self.assertEqual(len(fake.sends), 1)

    def test_an_answer_todays_checks_reject_is_reviewed_afresh(self):
        with rworld() as (run, ledger, fake, persist):
            by_impl(fake)
            script(fake, L[1], {**CLEAR, "by_impl": {"fake-v2": {"problems": ["a quote is not in the law"]}}}, CLEAR)
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            row = last(run, L[1])
            self.assertEqual((len(fake.sends), row["kind"], "rechecked" in row), (2, "review", False))

    def test_a_changed_request_is_reviewed_afresh(self):
        with rworld() as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR, answer(finding()))
            br.review_law(run, ledger, L[1], fake, persist, [])
            rewrite(N[1], "v2")
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_finding")
            self.assertEqual((len(fake.sends), last(run, L[1])["kind"]), (2, "review"))

    def test_a_changed_model_or_bound_is_reviewed_afresh(self):
        for field, value in (("model", "another-model"), ("max_output_tokens", 200)):
            with self.subTest(field=field), rworld() as (run, ledger, fake, persist):
                script(fake, L[1], CLEAR, CLEAR)
                br.review_law(run, ledger, L[1], fake, persist, [])
                fake.impl = "fake-v2"
                setattr(fake, field, value)
                br.review_law(run, ledger, L[1], fake, persist, [])
                self.assertEqual((len(fake.sends), last(run, L[1])["kind"]), (2, "review"))

    def test_a_review_of_two_samples_is_derived_again_from_both_stored_answers(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            by_impl(fake)
            script(fake, L[1], spec_answer(L[1], spec_finding(L[1], "f1")),
                   {**spec_answer(L[1], spec_finding(L[1], "f1")), "by_impl": {"fake-v2": {"findings": []}}})
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_finding")
            first = last(run, L[1])
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            row = last(run, L[1])
            self.assertEqual(len(fake.sends), 2)                                   # the review's own two calls only
            self.assertEqual(row["kind"], "carried")
            self.assertEqual([s["operation"] for s in row["samples"]], [s["operation"] for s in first["samples"]])
            self.assertEqual([s["answer_sha"] for s in row["samples"]], [s["answer_sha"] for s in first["samples"]])
            self.assertEqual(([f["key"] for f in row["findings"]], [n["key"] for n in row["notes"] if n.get("why") == K.SINGLE_SAMPLE]),
                             ([], ["f1"]))                                         # held by the first sample only now

    def test_a_second_request_no_longer_the_one_asked_is_reviewed_afresh(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            script(fake, L[1], spec_answer(L[1]), spec_answer(L[1]), spec_answer(L[1]), spec_answer(L[1]))
            br.review_law(run, ledger, L[1], fake, persist, [])
            fake.impl = "fake-v2"
            orig = fake.prepare                     # today's anchored request differs from the one the second sample was asked on
            fake.prepare = lambda view, reading, ledger, law, base, earlier=None: (
                orig(view, reading, ledger, law, base) if earlier is None else
                SimpleNamespace(**{**vars(orig(view, reading, ledger, law, base, earlier)), "request_sha": "another"}))
            br.review_law(run, ledger, L[1], fake, persist, [])
            self.assertEqual((len(fake.sends), last(run, L[1])["kind"]), (4, "review"))

    def test_a_failed_first_answer_valid_today_is_adopted_and_only_the_second_sample_asked(self):
        with rworld() as (run, ledger, fake, persist):
            two_samples(fake)
            by_impl(fake)
            script(fake, L[1], {**spec_answer(L[1]), "by_impl": {"fake-v1": {"problems": ["source 'r-x' is not shown"]}}},
                   spec_answer(L[1]))
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_failed")
            failed = last(run, L[1])
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            row = last(run, L[1])
            self.assertEqual(len(fake.sends), 2)                                   # the failed first, then the second sample only
            self.assertEqual((row["kind"], row["operation"], row["samples"][0]["operation"]),
                             ("review", failed["operation"], failed["operation"]))
            self.assertTrue(row["samples"][1]["operation"].endswith("|s1") and ":stored-" in row["samples"][1]["operation"])
            self.assertEqual((row["rechecked"]["disposition_was"], row["rechecked"]["row"]), ("spec_failed", br.row_sha(failed)))
            self.assertEqual(run.review_states[L[1]].get("property_failures"), 1)  # nothing counted for the adopted answer


def real(fake):
    """The stand-in judging with S's own checks on a context that shows the operator's entries."""
    orig = fake.prepare

    def prepare(view, reading, ledger, law, base, earlier=None):
        r = orig(view, reading, ledger, law, base)
        return SimpleNamespace(**{**vars(r), "context": {**OCTX, "law": law, "marks": r.context["marks"]}})
    fake.prepare = prepare
    fake.judge = lambda text, rendered, policy, status=None: review_spec.Spec.judge(fake, text, rendered, policy, status)
    fake.kept = lambda d: fake.recover(d)
    return fake


def old_checks():
    """The checks before an approved operator entry could ground a term."""
    return mock.patch.object(K, "_operator_entry", lambda ctx, src: None)


class OperatorEntryCase(Base):
    """An answer that failed only because it grounded a term in a shown approved operator entry."""

    def test_it_is_valid_under_todays_checks_and_carried(self):
        with rworld() as (run, ledger, fake, persist):
            real(fake)
            script(fake, L[1], grounded("r-corner"))
            with old_checks():
                self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_failed")
            failed = last(run, L[1])
            self.assertEqual(failed["problems"], ["obligations[0].conditions[0].terms[0].grounding: source 'r-corner' is not shown"])
            fake.impl = "fake-v2"
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, []), "spec_clear")
            row = last(run, L[1])
            self.assertEqual((len(fake.sends), row["kind"], row["carries"], row["problems"], row["holes"]),
                             (1, "carried", br.row_sha(failed), [], []))
            self.assertEqual(row["rechecked"]["disposition_was"], "spec_failed")

    def copied(self, f, fake):
        """`S` reviewed under the old checks (its law L-20 failed), and the subset run `N` copied from it."""
        from harness.store import paths
        from scripts.tests.test_copy_runs import A, D, copy_laws, copy_state, launch_copy, reviewed_source
        with old_checks():
            reviewed_source(f, fake, {A: [grounded("r-corner")]})
        src = br.read_rows(paths.run_dir("S") / br.EVIDENCE_FILE)
        self.assertEqual([r["disposition"] for r in src.values()], ["spec_failed"])
        launch_copy(f, copy_laws(f, D))
        st = copy_state()["review_states"]
        self.assertEqual(sorted(st), [A])
        self.assertTrue(br.copied_only(st[A]))
        self.assertNotIn("certificate", st[A])
        fake.sends.clear()

    def test_a_subset_run_copies_the_failed_row_and_carries_it_under_todays_checks(self):
        from scripts.tests.test_copy_runs import A, OPT, Fixture, loaded, reviewing, world
        fake = real(fake_reviewer.install())
        with Fixture(world(), staged=True, **OPT) as f:
            self.copied(f, fake)
            run, ledger, persist = loaded("N")
            fake.impl = "fake-v2"
            with reviewing():
                self.assertEqual(br.own_status(run, ledger, A)["class"], "not_run")   # a copied row is no credential
                self.assertEqual(br.review_law(run, ledger, A, fake, persist, []), "spec_clear")
                self.assertEqual(fake.sends, [])
                row = live_rows(run)[run.review_states[A]["last"]["row"]]
                self.assertEqual(row["kind"], "carried")
                self.assertEqual(live_rows(run)[row["carries"]].get("copied_from"), "S")
                self.assertTrue(row["operation"].startswith("copied:S:"))
                self.assertTrue(br.status(run, ledger, A)["ok"])

    def test_under_the_same_implementation_a_copied_failed_row_is_reviewed_afresh(self):
        from scripts.tests.test_copy_runs import A, OPT, Fixture, loaded, reviewing, world
        fake = real(fake_reviewer.install())
        with Fixture(world(), staged=True, **OPT) as f:
            self.copied(f, fake)
            run, ledger, persist = loaded("N")
            fake.answers[A] = [grounded("r-corner")]
            with reviewing(), old_checks():
                self.assertEqual(br.review_law(run, ledger, A, fake, persist, []), "spec_failed")
            self.assertEqual([s[0] for s in fake.sends], [A])


if __name__ == "__main__":
    unittest.main()
