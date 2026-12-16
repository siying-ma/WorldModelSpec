"""The review row against the reviewer's full judgment, with the scripted S-shaped reviewer and a local
judge that gives every list a judgment may give beside its findings and holes: the lists are kept in
the row and carried with it; notes, approved minor differences, parameter disputes and corpus
questions change no disposition, credential or repair; a repair is shown the findings alone, in
cluster order, every finding present; the findings of an answer that failed validation are candidates,
never findings, never in the correspondence of old findings and never repaired; parameter disputes
are listed for the operator's parameter review and corpus questions once for the run; conditional
differences are listed for the operator by what they depend on and never repaired, nor is the hole of
an open premise contradicting its own difference, and the review's key follows the operator's readings entries on the laws it shows."""
import json
import unittest
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import review_repair, spec_checks
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import review, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L


def judge(text: str, rendered, policy: str, status: str | None = None) -> dict:
    """A judge shaped as S's: the findings and holes decide the disposition; the other lists are given
    as the answer states them; the findings of an answer with problems are its candidates."""
    a = json.loads(text)
    problems, findings, holes = a.get("problems") or [], a.get("findings") or [], a.get("holes") or []
    disp = ("spec_failed" if problems else "spec_finding" if findings else
            ("spec_conditional" if policy == "bounded" else "spec_incomplete") if holes else "spec_clear")
    return {"problems": problems, "findings": [] if problems else findings, "holes": [] if problems else holes, "disposition": disp,
            **{k: list(a.get(k) or []) for k in br.JUDGED_LISTS if k != "candidate_findings"},
            "candidate_findings": [{**f, "candidate": True} for f in findings] if problems else []}


def bd(concerns: str = "rule", **extra) -> dict:
    return {"situation": "a vehicle stops short of the line", "words_verdict": "complies", "rule_verdict": "breaks",
            "rule_basis": [{"rule": "R", "path": "case[0]"}], "parameters": [], "readings": [], "concerns": concerns, **extra}


def note(reason: str = "NOTE-REASON") -> dict:
    return {"kind": "deviation", "item": "condition", "location": {"rule": "R", "path": "case[1]"}, "law_quote": "slowly",
            "reason": reason, "why": "no_behaviour_difference"}


def dispute(reason: str = "DISPUTE-REASON") -> dict:
    return {"kind": "deviation", "item": "condition", "location": {"rule": "R", "path": "case[2]"}, "reason": reason,
            "behaviour_difference": bd("parameter_value", parameters=[{"name": "stop_gap", "value": "0.1 m/s"}])}


def question(reason: str = "Does the posted definition admit trailers?", source: str = "NRS 484A.320") -> dict:
    return {"kind": "deviation", "item": "condition", "location": {"rule": "R", "path": "case[3]"}, "reason": reason,
            "corpus_source": source, "behaviour_difference": bd("corpus", corpus_source=source)}


EXTRA = {"notes": [note()], "approved_minor": [{"item": "extra", "entry": "obs.1", "quote": "MINOR-QUOTE"}],
         "parameter_disputes": [dispute()], "corpus_questions": [question()],
         "warnings": [{"warning": "related_location_dropped", "item": "WARNING-ITEM"}]}


def with_lists(a: dict, **lists) -> dict:
    return {**a, **lists}


class Lists(Base):

    def world(self, **cfg):
        w = rworld(kind="review", **cfg)
        run, ledger, fake, persist = w.__enter__()
        self.addCleanup(w.__exit__, None, None, None)
        fake.judge = judge
        return run, ledger, fake, persist

    def test_the_lists_are_kept_in_the_row_and_carried_with_it(self):
        run, ledger, fake, persist = self.world()
        a = with_lists(answer(finding("f1"), finding("f2")), clusters=[["f2", "f1"]], **EXTRA)
        script(fake, L[1], a)
        self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
        row = br.own_status(run, ledger, L[1])["row"]
        for k, v in EXTRA.items():
            self.assertEqual(row[k], v, k)
        self.assertEqual(row["clusters"], [["f2", "f1"]])
        self.assertEqual(row["candidate_findings"], [])
        self.assertEqual(sorted(f["key"] for f in row["findings"]), ["f1", "f2"])
        prev = row
        carried = br._carried_row(run, L[1], {"stage": "R1"}, "R1", list(ledger.entries[L[1]].nodes), [], [], "k", prev["impl"],
                                  prev["policy"], prev["spec_input_key"], prev, br.row_sha(prev))
        for k in br.JUDGED_LISTS:
            self.assertEqual(carried[k], prev[k], k)
        self.assertEqual(spec_checks.finding_changes(prev, carried, None, None).reviewed, ("f1", "f2"))   # the correspondence: findings only

    def test_notes_disputes_and_corpus_questions_change_no_disposition_credential_or_repair(self):
        run, ledger, fake, persist = self.world()
        script(fake, L[1], with_lists(CLEAR, **EXTRA))
        script(fake, L[2], CLEAR)
        script(fake, L[3], with_lists(answer(finding("f1")), **EXTRA))
        self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
        self.assertEqual(review(run, ledger, L[2], persist), "spec_clear")
        self.assertEqual(review(run, ledger, L[3], persist), "spec_finding")
        one, two = br.own_status(run, ledger, L[1]), br.own_status(run, ledger, L[2])
        self.assertEqual((one["ok"], one["class"]), (two["ok"], two["class"]))
        self.assertTrue(br.ready(run, ledger, L[1]))
        self.assertEqual(br.status(run, ledger, L[1])["class"], br.status(run, ledger, L[2])["class"])
        w = br.work(run, ledger)
        self.assertNotIn(L[1], w["review"] + w["repair"])
        self.assertEqual(br.repair_goal({"row": None}, one["row"]), (True, "the finding is cleared: spec_clear"))

    def test_holes_still_decide_beside_notes(self):
        run, ledger, fake, persist = self.world()
        script(fake, L[1], with_lists(answer(holes=[hole("h1")]), **EXTRA))
        self.assertEqual(review(run, ledger, L[1], persist), "spec_conditional")
        self.assertEqual([h["key"] for h in br.own_status(run, ledger, L[1])["row"]["holes"]], ["h1"])

    def test_a_repair_is_shown_the_findings_alone_in_cluster_order(self):
        run, ledger, fake, persist = self.world()
        a = with_lists(answer(finding("f1"), finding("f2"), finding("f3")), clusters=[["f3", "f1"]], **EXTRA)
        script(fake, L[1], a)
        review(run, ledger, L[1], persist)
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual([f["key"] for f in row["findings"]], ["f1", "f3", "f2"])
        text = review_repair.evidence_of(run, row)
        shown = review_repair.render_findings(row)
        self.assertEqual([f["key"] for f in shown["findings"]], ["f1", "f3", "f2"])
        self.assertEqual(set(shown) - {"rules", "label_context"}, {"findings", "holes", "policy"})
        for word in ("NOTE-REASON", "DISPUTE-REASON", "MINOR-QUOTE", "WARNING-ITEM", "trailers"):
            self.assertNotIn(word, text, word)
        self.assertIn("f1, f3, f2", review_repair.review_verdict(row, 1, 2, True))

    def test_a_repair_is_shown_each_findings_behaviour_difference(self):
        """The repair's evidence shows each finding whole, its behaviour difference included: the
        situation, both verdicts, the rule locations that decide the rules' verdict, the parameters with
        their values and the approved readings."""
        run, ledger, fake, persist = self.world()
        diff = bd(situation="SITUATION-WORDS", parameters=[{"name": "PARAM-NAME", "value": "0.1 m/s"}], readings=["READING-ID"],
                  rule_basis=[{"rule": "RULE-ID", "path": "case[0].obl"}])
        script(fake, L[1], answer({**finding("f1"), "behaviour_difference": diff}))
        review(run, ledger, L[1], persist)
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual(review_repair.render_findings(row)["findings"][0]["behaviour_difference"], diff)
        text = review_repair.evidence_of(run, row)
        shown = json.loads(text.split("Findings:\n```json\n", 1)[1].split("\n```", 1)[0])
        self.assertEqual(shown[0]["behaviour_difference"], diff)
        for word in ("SITUATION-WORDS", '"words_verdict": "complies"', '"rule_verdict": "breaks"', "RULE-ID", "case[0].obl",
                     "PARAM-NAME", "0.1 m/s", "READING-ID"):
            self.assertIn(word, text, word)

    def test_the_cluster_order_keeps_every_finding_once(self):
        fs = [{"key": k} for k in ("a", "b", "c", "d")] + [{"no": "key"}, {"key": ["odd"]}]
        for clusters in ([], [["d", "a"]], [["d", "b"], ["c", "a"]], [["x", "c"], ["b", "b"], "junk", ["a", "d"], ["d", "c"]]):
            with self.subTest(clusters=clusters):
                got = br.in_cluster_order(fs, clusters)
                self.assertEqual(sorted(map(json.dumps, got)), sorted(map(json.dumps, fs)))
        self.assertEqual([f.get("key") for f in br.in_cluster_order(fs, [["d", "b"]])][:4], ["a", "b", "d", "c"])

    def test_the_candidates_of_a_failed_answer_are_never_findings(self):
        run, ledger, fake, persist = self.world(property_attempts=3)
        script(fake, L[1], answer(finding("f1")))
        review(run, ledger, L[1], persist)
        old = br.own_status(run, ledger, L[1])["row"]
        run.review_states[L[1]]["rereview"] = {"record_sha": "x", "by": "operator", "reason": "again"}
        script(fake, L[1], answer(finding("f9"), problems=["a quote is not in the law"]))
        self.assertEqual(review(run, ledger, L[1], persist), "spec_failed")
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual(row["findings"], [])
        self.assertEqual([(f["key"], f["candidate"]) for f in row["candidate_findings"]], [("f9", True)])
        ch = spec_checks.finding_changes(old, row, None, None)
        self.assertEqual((ch.new, ch.reviewed), ((), ()))                     # a candidate is never a new or a matched finding
        self.assertNotIn(L[1], br.work(run, ledger)["repair"])
        self.assertIn(L[1], br.work(run, ledger)["review"])                     # the review is incomplete: asked again
        self.assertNotIn("f9", review_repair.evidence_of(run, row))
        self.assertIn("review is spec_failed", review_repair.spec_progress(old, row).why)

    def test_a_finding_marked_candidate_in_a_valid_judgment_is_kept_among_the_candidates(self):
        run, ledger, fake, persist = self.world()
        fake.judge = lambda text, rendered, policy, status=None: {**judge(text, rendered, policy, status),
                                                                    "findings": [finding("f1"), {**finding("f2"), "candidate": True}]}
        script(fake, L[1], answer(finding("f1")))
        review(run, ledger, L[1], persist)
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual([f["key"] for f in row["findings"]], ["f1"])
        self.assertEqual([f["key"] for f in row["candidate_findings"]], ["f2"])


class OperatorLists(Base):

    def test_parameter_disputes_go_to_the_parameter_review_and_drive_no_repair(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            fake.judge = judge
            script(fake, L[1], with_lists(CLEAR, parameter_disputes=[dispute()]))
            said = []
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, said), "spec_clear")
            lines = [x for x in said if x.startswith("parameter dispute for your parameter review")]
            self.assertEqual(len(lines), 1)
            self.assertIn("`stop_gap` = 0.1 m/s", lines[0])
            self.assertIn("R case[2]", lines[0])
            c = br.counts(run, ledger)
            self.assertEqual([(d["law"], d["parameters"]) for d in c["parameter_disputes"]], [(L[1], ["`stop_gap` = 0.1 m/s"])])
            self.assertEqual(br.work(run, ledger)["repair"], [])

    def test_corpus_questions_are_listed_once_for_the_run_with_their_laws(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            fake.judge = judge
            q = question()
            script(fake, L[1], with_lists(CLEAR, corpus_questions=[q, {**q, "reason": "  does the posted DEFINITION admit trailers? "}]))
            script(fake, L[2], with_lists(answer(finding("f1")), corpus_questions=[q, question("Is a moped a vehicle?")]))
            script(fake, L[3], with_lists(CLEAR, corpus_questions=[question(source="NRS 484A.100")]))
            for law in (L[1], L[2], L[3]):
                review(run, ledger, law, persist)
            got = br.counts(run, ledger)["corpus_questions"]
            self.assertEqual([(x["corpus_source"], x["laws"], x["occurrences"]) for x in got],
                             [("NRS 484A.100", [L[3]], 1), ("NRS 484A.320", [L[1], L[2]], 3), ("NRS 484A.320", [L[2]], 1)])
            self.assertEqual(len({(x["corpus_source"], br.question_key({"reason": x["question"]})) for x in got}), len(got))   # each once
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "spec_clear")
            self.assertEqual(br.work(run, ledger)["repair"], [L[2]])              # its finding, never a question, is repaired


def premise_open(question: str, entry: str | None = None) -> dict:
    return {"basis": "open", "premise": "the turn lane is an opposing lane", "quote": "the turn lane", "quote_source": "T-1",
            "question": question, "alternative_meaning": "a lane of the same direction", "verdict_under_alternative": "breaks",
            **({"entry": entry} if entry else {})}


def conditional(key: str, reason: str, premises=()) -> dict:
    """A conditional difference as the checks route it: its behaviour difference with its open premises."""
    return {"key": key, "kind": "deviation", "item": "condition", "location": {"rule": "R", "path": "case[4]"}, "reason": reason,
            "behaviour_difference": bd(words_premises=list(premises))}


class Conditional(Base):
    """The conditional differences (`reading_dependent`): kept in the row and carried, listed for the
    operator by the pending entry or the question they depend on, each line stating the limitation of
    the check that made it conditional, never a finding and never shown to a repair; and the review's
    key follows the operator's readings entries on its laws."""

    world = Lists.world

    def test_they_are_kept_in_the_row_and_carried(self):
        run, ledger, fake, persist = self.world()
        rd = [conditional("c1", "READING-REASON", [premise_open("Is the shared lane opposing?", "OR-0003")])]
        script(fake, L[1], with_lists(answer(holes=[hole("cd:c1")]), reading_dependent=rd))
        self.assertEqual(review(run, ledger, L[1], persist), "spec_conditional")
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual((row["reading_dependent"], row["findings"]), (rd, []))
        self.assertNotIn("data_conditional", row)
        carried = br._carried_row(run, L[1], {"stage": "R1"}, "R1", list(ledger.entries[L[1]].nodes), [], [], "k", row["impl"],
                                  row["policy"], row["spec_input_key"], row, br.row_sha(row))
        self.assertEqual(carried["reading_dependent"], rd)

    def test_they_are_listed_for_the_operator_by_entry_or_question(self):
        run, ledger, fake, persist = self.world()
        q = "Is the shared turn lane an opposing lane?"
        script(fake, L[1], with_lists(CLEAR, reading_dependent=[conditional("c1", "R1", [premise_open("Pending text", "OR-0003")]),
                                                                 conditional("c2", "R2", [premise_open(q)])]))
        script(fake, L[2], with_lists(answer(finding("f1")), reading_dependent=[
            conditional("c1", "R3", [premise_open("Pending text, said again", "OR-0003")]),
            conditional("c3", "R4", [premise_open("  is the shared TURN lane an opposing lane? ")]),
            conditional("c4", "R5", [premise_open("Which direction does left name when backing?")])]))
        said = []
        self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, said), "spec_clear")
        self.assertIn("2 reading-dependent difference(s), listed for you by the reading they depend on", said[-1])
        self.assertNotIn("data-conditional", said[-1])
        review(run, ledger, L[2], persist)
        c = br.counts(run, ledger)
        self.assertNotIn("data_conditional", c)
        rd = c["reading_dependent"]
        self.assertEqual([(g["entry"], g["laws"], g["occurrences"]) for g in rd],
                         [("OR-0003", [L[1], L[2]], 2), (None, [L[1], L[2]], 2), (None, [L[2]], 1)])
        self.assertEqual([g["question"] for g in rd][1:], [q, "Which direction does left name when backing?"])
        self.assertEqual([sorted(r) for r in rd[2]["rows"]], [["item", "law", "location", "reason"]])
        lines = br.conditional_lines(c)
        self.assertEqual(len(lines), 3)
        self.assertTrue(lines[0].startswith("open reading entry `OR-0003` for your decision"))
        self.assertIn(f"`{L[1]}` condition at R case[4], `{L[2]}` condition at R case[4]", lines[0])
        self.assertTrue(lines[1].startswith("open reading question (no pending entry) for your decision: \u201cIs the shared turn lane"))
        for line in lines:
            self.assertTrue(line.endswith("a necessary check only: it does not show that the other meaning is one the words "
                                          "reasonably bear"), line)
        self.assertEqual(br.own_status(run, ledger, L[1])["class"], "spec_clear")        # the operator's list changes no disposition

    def test_the_stage_writes_the_operator_lines(self):
        run, ledger, fake, persist = self.world()
        script(fake, L[1], with_lists(CLEAR, reading_dependent=[conditional("c1", "R1", [premise_open("Which lane?", "OR-0007")])]))
        script(fake, L[2], CLEAR)
        script(fake, L[3], CLEAR)
        said = []
        br.review_iteration(run, ledger, persist, said)
        self.assertEqual(sum(x.startswith("open reading entry `OR-0007` for your decision") for x in said), 1)

    def test_they_are_never_repaired(self):
        run, ledger, fake, persist = self.world()
        rd = [conditional("c1", "READING-REASON", [premise_open("QUESTION-WORDS", "OR-0003")])]
        script(fake, L[1], with_lists(answer(holes=[hole("cd:c1")]), reading_dependent=rd))
        script(fake, L[2], with_lists(answer(finding("f1")), reading_dependent=rd))
        self.assertEqual(review(run, ledger, L[1], persist), "spec_conditional")
        self.assertEqual(review(run, ledger, L[2], persist), "spec_finding")
        self.assertNotIn(L[1], br.work(run, ledger)["repair"])
        self.assertNotEqual(review_repair.review_of(run, ledger, L[1])["class"], review_repair.FINDING)   # no repair line
        row = br.own_status(run, ledger, L[2])["row"]
        shown = review_repair.render_findings(row)
        self.assertEqual(set(shown) - {"rules", "label_context"}, {"findings", "holes", "policy"})
        self.assertEqual([f["key"] for f in shown["findings"]], ["f1"])
        text = review_repair.evidence_of(run, row)
        for word in ("READING-REASON", "QUESTION-WORDS", "OR-0003"):
            self.assertNotIn(word, text, word)

    def test_the_review_key_follows_the_readings_entries_on_its_laws(self):
        import tempfile
        from pathlib import Path
        from unittest import mock
        from harness.model import operator_readings as orr
        from scripts.tests.test_operator_readings import entry, record
        from scripts.tests.test_label_repair import N
        run, ledger, fake, persist = self.world()
        path = Path(tempfile.mkdtemp()) / "operator_readings.json"
        orr._CACHE.clear()
        self.addCleanup(orr._CACHE.clear)
        script(fake, L[1], CLEAR)
        plan = list(ledger.entries[L[1]].nodes)
        from harness.model import corpus
        texts = {x.id: x.text for x in corpus.load_laws(Path(run.opts.laws))}

        def on(law, **kw):                              # an entry on the whole posted text of `law`: it resolves on the run's corpus
            return entry("OR-0001", law=law, source=law, source_text=texts[law], quote=texts[law], occurrence=None, **kw)

        def key():
            return br.check_key(run, None, L[1], plan, plan, None, "impl", {})
        with mock.patch.object(orr, "PATH", path):
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            k0 = key()
            path.write_text(json.dumps(record(on(L[2]))))
            self.assertEqual(key(), k0)                                             # an entry on another law: the key it had
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "spec_clear")
            self.assertIsNone(br.readings_digest(run, L[1], plan))
            self.assertIsNotNone(br.readings_digest(run, L[1], plan + [N[2]]))     # a law of the plan closure counts
            path.write_text(json.dumps(record(on(L[1]))))
            k1 = key()
            self.assertNotEqual(k1, k0)
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "stale")
            path.write_text(json.dumps(record(on(L[1], text="another ruling"))))
            self.assertNotEqual(key(), k1)
            path.write_text(json.dumps(record(on(L[1], status="pending", text="Which?"))))
            self.assertNotEqual(key(), k1)
            exempt = br.check_key(run, None, L[1], plan, [], None, "impl", {}, kind="exempt")
            path.unlink()
            self.assertEqual(key(), k0)                                             # the record removed: the key it had
            self.assertEqual(br.check_key(run, None, L[1], plan, [], None, "impl", {}, kind="exempt"), exempt)   # no entry reaches an exemption


class RealProducer(Base):
    """The stage on the real checks: S's judge (`review_spec.Spec.judge`, the rules of `spec_checks`) on answers in the
    approved output form, judged on a context that shows an approved and a pending operator entry. Open
    premises (naming the pending entry, plainly or in brackets, an unknown entry, or none) give conditional rows
    the stage keeps and lists for the operator by entry or question. Their holes keep the review from clear
    (`spec_conditional` under bounded, `spec_incomplete` under the retired strict), and so does the hole of an open premise whose other meaning
    gives the words' own verdict (`spec_incomplete` under both); neither is ever shown to a repair or counted
    against it, and a repair that leaves only them meets its goal while the row stays the operator's."""

    def world(self, **cfg):
        from types import SimpleNamespace
        from harness.phases import review_spec
        from scripts.tests import test_spec_checks as C
        self.C = C
        w = rworld(kind="review", **cfg)
        run, ledger, fake, persist = w.__enter__()
        self.addCleanup(w.__exit__, None, None, None)
        fake.judge = lambda text, rendered, policy, status=None: review_spec.Spec().judge(
            text, SimpleNamespace(context=C.CTX2), policy, status=status or "completed")
        return run, ledger, fake, persist

    def answers(self):
        C = self.C
        pend = dict(C.OPEN, entry="OR-0002")
        return {
            "finding_and_open": C.answer([C.cond("c1", r=C.rating("major_deviation", loc=C.L("bind[0]"),
                                                                  scenario=C.bd(words_premises=[pend]))),
                                          C.conduct(r=C.rating("major_deviation"))]),
            "open_only": C.major(C.bd(words_premises=[dict(C.OPEN, entry="[OR-0002]")])),
            "inconsistent_and_open": C.answer([C.cond("c1", r=C.rating("major_deviation", loc=C.L("bind[0]"),
                                                                       scenario=C.bd(words_premises=[C.SAME]))),
                                               C.conduct(r=C.rating("major_deviation", scenario=C.bd(
                                                   words_premises=[dict(C.OPEN, entry="OR-9999",
                                                                        question="which lane is opposing")])))]),
            "inconsistent_only": C.major(C.bd(words_premises=[C.SAME])),
        }

    def test_judge_row_operator_lists(self):
        run, ledger, fake, persist = self.world()
        a = self.answers()
        for law, k in ((L[1], "finding_and_open"), (L[2], "open_only"), (L[3], "inconsistent_and_open")):
            script(fake, law, a[k])
        said = []
        br.review_iteration(run, ledger, persist, said)
        rows = {law: br.own_status(run, ledger, law)["row"] for law in (L[1], L[2], L[3])}
        self.assertEqual([rows[l]["disposition"] for l in (L[1], L[2], L[3])], ["spec_finding", "spec_conditional", "spec_incomplete"])
        self.assertEqual([(len(rows[l]["reading_dependent"]), len(rows[l]["notes"])) for l in (L[1], L[2], L[3])],
                         [(1, 0), (1, 0), (1, 1)])
        self.assertEqual([h["kind"] for h in rows[L[3]]["holes"]], ["open_premise_inconsistent", "conditional_difference"])
        self.assertEqual(rows[L[3]]["notes"][0]["why"], "open_premise_inconsistent")
        self.assertTrue(any(w["kind"] == "open_entry_unknown" for w in rows[L[3]]["warnings"]))
        self.assertTrue(any(x.startswith(f"`{L[3]}`: review spec_incomplete") and "1 hole(s) where an open premise's other "
                            "meaning gives the words' own verdict" in x for x in said), said)
        c = br.counts(run, ledger)
        self.assertNotIn("data_conditional", c)
        self.assertEqual([(g["entry"], g["laws"], g["occurrences"]) for g in c["reading_dependent"]],
                         [("OR-0002", [L[1], L[2]], 2), (None, [L[3]], 1)])
        self.assertEqual(c["reading_dependent"][1]["question"], "which lane is opposing")
        lines = br.conditional_lines(c)
        self.assertEqual([sum(x == y for y in said) for x in lines], [1] * 2)
        self.assertTrue(lines[0].startswith("open reading entry `OR-0002` for your decision"))
        self.assertTrue(lines[1].startswith("open reading question (no pending entry) for your decision: \u201cwhich lane"))
        for law in (L[2], L[3]):
            self.assertNotEqual(br.own_status(run, ledger, law)["class"], "spec_clear", law)
            self.assertNotIn(law, br.work(run, ledger)["repair"])

    def test_repair_evidence_and_goal(self):
        run, ledger, fake, persist = self.world()
        a = self.answers()
        script(fake, L[1], a["finding_and_open"])
        script(fake, L[2], a["open_only"])
        script(fake, L[3], self.C.answer([self.C.cond("c1", r=self.C.rating("cannot_rate", loc=self.C.L("bind[0]"))),
                                          self.C.conduct()]))
        for law in (L[1], L[2], L[3]):
            review(run, ledger, law, persist)
        old, new, other = (br.own_status(run, ledger, law)["row"] for law in (L[1], L[2], L[3]))
        self.assertEqual((old["disposition"], [h["kind"] for h in old["holes"]]), ("spec_finding", ["conditional_difference"]))
        shown = review_repair.render_findings(old)
        self.assertEqual((len(shown["findings"]), shown["holes"]), (1, []))
        text = review_repair.evidence_of(run, old)
        for word in ("conditional_difference", "OR-0002", "near or the far", "open reading premise"):
            self.assertNotIn(word, text, word)
        # the finding resolved, the conditional row left: the goal is met, the row stays spec_conditional, the operator's
        self.assertEqual(new["disposition"], "spec_conditional")
        post = self.post(old, new, a["open_only"])
        self.assertEqual((post["findings"], post["disposition"], br.repair_disposition(post)), ([], "spec_conditional", "spec_clear"))
        ok, why = br.repair_goal({"row": old}, post)
        self.assertTrue(ok, why)
        self.assertIn("left to the operator", why)
        p = review_repair.spec_progress(old, post)
        self.assertEqual((p.regressed, p.clean), ([], True), p.why)
        self.assertEqual(br.non_regression({"class": "spec_finding", "row": old}, post)[0], True)
        # a new located and explained cannot_rate hole on a changed part is one the conditional credential may carry
        # under bounded: a note, no regression, and the goal is met
        self.assertEqual(other["disposition"], "spec_conditional")
        post = self.post(old, other, self.C.answer([self.C.cond("c1", r=self.C.rating("cannot_rate", loc=self.C.L("bind[0]"))),
                                                    self.C.conduct()]))
        self.assertEqual(post["recheck"]["regressions"], [])
        self.assertIn(("hole", br.RECHECK_NOTE), [(n["entry"], n["why"]) for n in post["notes"] if n.get("kind") == "cannot_rate"])
        self.assertTrue(br.repair_goal({"row": old}, post)[0])
        p = review_repair.spec_progress(old, post)
        self.assertEqual(p.regressed, [], p.why)

    def post(self, old, fresh, answer):
        """The candidate's row of a law re-checked by `fresh` against its row `old`, every rule part counted changed
        (no earlier rendering is kept here)."""
        from pathlib import Path
        from types import SimpleNamespace
        return br.after_recheck(SimpleNamespace(dir=Path("/nonexistent")), old, fresh, json.loads(json.dumps(answer)),
                                SimpleNamespace(context=self.C.CTX2, rules=""), "bounded")

    def test_a_contradicting_open_premise_is_never_shown_to_a_repair(self):
        """The hole of an open premise whose other meaning gives the words' own verdict keeps the row
        spec_incomplete under both policies, but a repair is neither shown it nor measured on it."""
        run, ledger, fake, persist = self.world()
        a = self.answers()
        script(fake, L[1], a["finding_and_open"])
        script(fake, L[2], a["inconsistent_only"])
        for law in (L[1], L[2]):
            review(run, ledger, law, persist)
        old, new = (br.own_status(run, ledger, law)["row"] for law in (L[1], L[2]))
        self.assertEqual((new["disposition"], [h["kind"] for h in new["holes"]]), ("spec_incomplete", ["open_premise_inconsistent"]))
        self.assertEqual((br.repair_holes(new), br.repair_disposition(new)), ([], "spec_clear"))
        self.assertEqual(review_repair.render_findings(new), {"findings": [], "holes": [], "policy": "bounded"})
        text = review_repair.evidence_of(run, new)
        for word in ("open_premise_inconsistent", "near or the far", "the far crosswalk"):
            self.assertNotIn(word, text, word)
        post = self.post(old, new, a["inconsistent_only"])
        ok, why = br.repair_goal({"row": old}, post)
        self.assertTrue(ok, why)
        self.assertIn("left to the operator", why)
        p = review_repair.spec_progress(old, post)
        self.assertEqual((p.regressed, p.clean), ([], True), p.why)

    def test_bounded(self):
        run, ledger, fake, persist = self.world(coverage="bounded")
        a = self.answers()
        script(fake, L[1], a["finding_and_open"])
        script(fake, L[2], a["open_only"])
        review(run, ledger, L[1], persist)
        review(run, ledger, L[2], persist)
        old, new = (br.own_status(run, ledger, law)["row"] for law in (L[1], L[2]))
        self.assertEqual((old["disposition"], new["disposition"], new["policy"]), ("spec_finding", "spec_conditional", "bounded"))
        self.assertEqual(br.repair_goal({"row": old}, new)[0], True)
        self.assertEqual(review_repair.render_findings(old)["holes"], [])

    def test_a_run_under_the_retired_strict_replays_as_it_was(self):
        run, ledger, fake, persist = self.world(coverage="strict")
        a = self.answers()
        script(fake, L[1], a["finding_and_open"])
        script(fake, L[2], a["open_only"])
        review(run, ledger, L[1], persist)
        review(run, ledger, L[2], persist)
        old, new = (br.own_status(run, ledger, law)["row"] for law in (L[1], L[2]))
        self.assertEqual((old["disposition"], new["disposition"], new["policy"]), ("spec_finding", "spec_incomplete", "strict"))
        self.assertEqual(br.repair_disposition(new), "spec_clear")
        self.assertEqual(br.repair_goal({"row": old}, new)[0], True)


class SameHole(unittest.TestCase):
    """A hole is the same as another (`spec_checks.same_hole`) when it has its key, or is of the same kind located in
    the same source on an overlapping span; a hole without a span is matched by its key only. A re-check's hole
    the law's row does not hold is a regression only on a rule part the candidate changed, and never for the
    holes no repair is measured on."""

    @staticmethod
    def h(key, kind="cannot_rate", at=("L-1", 41, 60), loc=("N-1", "obl")):
        return {"key": key, "kind": kind, "item": "condition", "at": list(at) if at else None,
                "location": {"rule": loc[0], "path": loc[1]}, "related_locations": []}

    def row(self, disposition, *holes, findings=()):
        return {"disposition": disposition, "policy": "bounded", "holes": list(holes), "findings": list(findings)}

    def test_same_kind_overlapping_span_is_the_same_hole(self):
        for at in (("L-1", 41, 85), ("L-1", 30, 42), ("L-1", 59, 70), ("L-1", 45, 50)):
            self.assertTrue(spec_checks.same_hole(self.h("k1"), self.h("k2", at=at)), at)

    def test_disjoint_span_other_source_or_other_kind_is_another(self):
        for h in (self.h("k2", at=("L-1", 60, 85)), self.h("k2", at=("L-1", 0, 41)), self.h("k2", at=("D-1", 41, 60)),
                  self.h("k2", kind="ungrounded", at=("L-1", 41, 60))):
            self.assertFalse(spec_checks.same_hole(self.h("k1"), h), h)

    def test_a_hole_without_a_span_is_matched_by_its_key(self):
        self.assertTrue(spec_checks.same_hole(self.h("k1", at=None), self.h("k1", at=None)))
        self.assertFalse(spec_checks.same_hole(self.h("k1", at=None), self.h("k2", at=None)))
        self.assertTrue(spec_checks.same_hole(self.h("k3"), self.h("k3", at=("L-1", 90, 95))))

    def test_by_item_matches_the_same_kind_on_the_same_item_only(self):
        a = dict(self.h("k1"), obligation="O1", condition="C1")
        self.assertTrue(spec_checks.same_hole(a, dict(self.h("k2", at=("L-1", 90, 95)), obligation="O1", condition="C1"), by_item=True))
        self.assertFalse(spec_checks.same_hole(a, dict(self.h("k2", at=("L-1", 90, 95)), obligation="O1", condition="C1")))
        self.assertFalse(spec_checks.same_hole(a, dict(self.h("k2", at=("L-1", 90, 95)), obligation="O1", condition="C2"), by_item=True))

    def test_a_recheck_hole_regresses_only_on_a_changed_part(self):
        old = self.row("spec_conditional", self.h("k1"))
        changed = {"N-1": ["obl"]}
        for kind in (spec_checks.CONDITIONAL_HOLE, spec_checks.INCONSISTENT_HOLE):
            rc, notes = br.recheck(old, self.row("spec_conditional", self.h("k2", kind=kind, at=("L-1", 90, 95))), {}, {}, changed, "bounded")
            self.assertEqual((rc["regressions"], [n["key"] for n in notes]), ([], ["k2"]), kind)
        drifted = self.row("spec_conditional", self.h("k2", at=("L-1", 41, 85)))
        moved = self.row("spec_conditional", self.h("k3", at=("L-1", 90, 95)))
        elsewhere = self.row("spec_conditional", self.h("k4", at=("L-1", 90, 95), loc=("N-2", "obl")))
        self.assertEqual(br.recheck(old, drifted, {}, {}, changed, "bounded")[0]["regressions"], [])
        self.assertEqual([x["key"] for x in br.recheck(old, moved, {}, {}, changed, "bounded")[0]["regressions"]], ["k3"])
        rc, notes = br.recheck(old, elsewhere, {}, {}, changed, "bounded")
        self.assertEqual((rc["regressions"], [(n["key"], n["why"]) for n in notes]), ([], [("k4", br.RECHECK_NOTE)]))

    def test_the_review_side_and_the_non_regression_use_it(self):
        old = self.row("spec_finding", self.h("k1"), findings=[{"key": "f1"}])
        reg = {"entry": "hole", **self.h("k3", at=("L-1", 90, 95))}
        drifted = dict(self.row("spec_finding", self.h("k1"), findings=[{"key": "f1"}]), recheck={"regressions": [], "reviewed": ["f1"]})
        moved = dict(self.row("spec_finding", self.h("k1"), findings=[{"key": "f1"}]), recheck={"regressions": [reg], "reviewed": ["f1"]})
        self.assertEqual(review_repair.spec_progress(old, drifted).regressed, [])
        self.assertIn("new findings or holes on rule parts the candidate changed", review_repair.spec_progress(old, moved).regressed[0])
        was = {"ok": True, "class": "spec_conditional", "row": self.row("spec_conditional", self.h("k1"))}
        self.assertEqual(br.non_regression(was, dict(drifted, disposition="spec_conditional")), (True, ""))
        ok, why = br.non_regression(was, dict(moved, disposition="spec_conditional"))
        self.assertFalse(ok)
        self.assertIn("cannot_rate at N-1 obl", why)


if __name__ == "__main__":
    unittest.main()
