"""The review row against the reviewer's full judgment, with the scripted S-shaped reviewer and a local
judge that gives every list a judgment may give beside its findings and holes: the lists are kept in
the row and carried with it; notes, approved minor differences, parameter disputes and corpus
questions change no disposition, credential or repair; a repair is shown the findings alone, in
cluster order, every finding present; the findings of an answer that failed validation are candidates,
never findings, never in the correspondence of old findings and never repaired; parameter disputes
are listed for the operator's parameter review and corpus questions once for the run."""
import json

from harness.phases import behaviour_review as br
from harness.phases import review_repair, s_checks
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import review, rworld, script
from scripts.tests.test_candidate import Base
from scripts.tests.test_label_repair import L


def judge(text: str, rendered, policy: str, status: str | None = None) -> dict:
    """A judge shaped as S's: the findings and holes decide the disposition; the other lists are given
    as the answer states them; the findings of an answer with problems are its candidates."""
    a = json.loads(text)
    problems, findings, holes = a.get("problems") or [], a.get("findings") or [], a.get("holes") or []
    disp = ("s_failed" if problems else "s_finding" if findings else
            ("s_conditional" if policy == "bounded" else "s_incomplete") if holes else "s_clear")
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
        self.assertEqual(review(run, ledger, L[1], persist), "s_finding")
        row = br.own_status(run, ledger, L[1])["row"]
        for k, v in EXTRA.items():
            self.assertEqual(row[k], v, k)
        self.assertEqual(row["clusters"], [["f2", "f1"]])
        self.assertEqual(row["candidate_findings"], [])
        self.assertEqual(sorted(f["key"] for f in row["findings"]), ["f1", "f2"])
        prev = row
        carried = br._carried_row(run, L[1], {"stage": "R1"}, "R1", list(ledger.entries[L[1]].nodes), [], [], "k", prev["impl"],
                                  prev["policy"], prev["s_input_key"], prev, br.row_sha(prev))
        for k in br.JUDGED_LISTS:
            self.assertEqual(carried[k], prev[k], k)
        self.assertEqual(s_checks.finding_changes(prev, carried, None, None).reviewed, ("f1", "f2"))   # the correspondence: findings only

    def test_notes_disputes_and_corpus_questions_change_no_disposition_credential_or_repair(self):
        run, ledger, fake, persist = self.world()
        script(fake, L[1], with_lists(CLEAR, **EXTRA))
        script(fake, L[2], CLEAR)
        script(fake, L[3], with_lists(answer(finding("f1")), **EXTRA))
        self.assertEqual(review(run, ledger, L[1], persist), "s_clear")
        self.assertEqual(review(run, ledger, L[2], persist), "s_clear")
        self.assertEqual(review(run, ledger, L[3], persist), "s_finding")
        one, two = br.own_status(run, ledger, L[1]), br.own_status(run, ledger, L[2])
        self.assertEqual((one["ok"], one["class"]), (two["ok"], two["class"]))
        self.assertTrue(br.ready(run, ledger, L[1]))
        self.assertEqual(br.status(run, ledger, L[1])["class"], br.status(run, ledger, L[2])["class"])
        w = br.work(run, ledger)
        self.assertNotIn(L[1], w["review"] + w["repair"])
        self.assertEqual(br.repair_goal({"row": None}, one["row"]), (True, "the finding is cleared: s_clear"))

    def test_holes_still_decide_beside_notes(self):
        run, ledger, fake, persist = self.world()
        script(fake, L[1], with_lists(answer(holes=[hole("h1")]), **EXTRA))
        self.assertEqual(review(run, ledger, L[1], persist), "s_incomplete")
        self.assertEqual(br.hole_keys(br.own_status(run, ledger, L[1])["row"]), {"h1"})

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
        self.assertEqual(review(run, ledger, L[1], persist), "s_failed")
        row = br.own_status(run, ledger, L[1])["row"]
        self.assertEqual(row["findings"], [])
        self.assertEqual([(f["key"], f["candidate"]) for f in row["candidate_findings"]], [("f9", True)])
        ch = s_checks.finding_changes(old, row, None, None)
        self.assertEqual((ch.new, ch.reviewed), ((), ()))                     # a candidate is never a new or a matched finding
        self.assertNotIn(L[1], br.work(run, ledger)["repair"])
        self.assertIn(L[1], br.work(run, ledger)["review"])                     # the review is incomplete: asked again
        self.assertNotIn("f9", review_repair.evidence_of(run, row))
        self.assertIn("review is s_failed", review_repair.s_progress(old, row, None, None).why)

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
            self.assertEqual(br.review_law(run, ledger, L[1], fake, persist, said), "s_clear")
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
            self.assertEqual(br.own_status(run, ledger, L[1])["class"], "s_clear")
            self.assertEqual(br.work(run, ledger)["repair"], [])


if __name__ == "__main__":
    import unittest
    unittest.main()
