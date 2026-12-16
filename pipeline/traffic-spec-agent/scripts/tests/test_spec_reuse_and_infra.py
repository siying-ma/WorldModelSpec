"""Three contracts of the review's calls, with the scripted S-shaped reviewer (no model, no Lean):

- infrastructure: a request the export could not build counts in the law's persistent infrastructure
  count (the run's append-only log), never as a repair or a property attempt; no resume and no new
  candidate resets it; once its retries are spent the law is held; a render defect is no
  infrastructure failure (`spec_incomplete`), counted apart;
- reuse: the call's input key binds the request's whole text, the model, the effort, the output bound
  and the implementation digest (prompt, schema, renderer, checks); a row carried on an unchanged input
  (`spec_finding` or `spec_incomplete` too) points at the original call's kept evidence and is a reuse, never
  a new call or sample; the operator's `rereview` makes the next review, in the review stage or a
  candidate's check, send a fresh call, recorded with who and why;
- rejection inside a candidate: a request the API rejected stops every send of the run, the rest of
  the candidate's laws are not sent, and after the acknowledgement the same initiator sends from a new
  slot."""
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import candidate as cand
from harness.phases import review_spec
from scripts.tests.fake_reviewer import CLEAR, answer, finding, hole
from scripts.tests.test_behaviour_review_stage import persist_of, reload, review, rworld, script
from scripts.tests.test_candidate import Base, files, node_rec
from scripts.tests.test_label_repair import L, N
from scripts.tests.test_spec_hb import COMPOSES_1, hb, v2
#: The reviewer model a run names.
M = "gpt-6.1-sol"


def record_only(k: int) -> cand.Change:
    """A change of the record of N[k] that leaves its rendered rules as they are."""
    return cand.Change("node", N[k], node_rec(N[k], narrowings=[{"span": "o1", "why": "w", "kind": "reading"}]), files("node", N[k], "v1"))


class Infrastructure(Base):

    def test_an_export_failure_counts_persistently_and_is_never_a_repair_attempt(self):
        with rworld(kind="labels", infra_attempts=2) as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_clear")
            fake.refuse[L[1]] = "export_failed"
            for n in (1, 2):                                                          # two candidates, each new
                res, staged = hb(run, ledger, [v2(1)])
                self.assertEqual(res[L[1]].status, "unavailable")
                self.assertIn("never a repair attempt", res[L[1]].details[0])
                self.assertEqual(staged, {})                                         # no row: nothing judged
                self.assertEqual(br.infra_failures(run, L[1]), n)
            fresh = reload(run, ledger)                                              # a resume keeps the count
            self.assertEqual(br.infra_failures(fresh, L[1]), 2)
            self.assertEqual([r["cause"] for r in br.infra_events(fresh, L[1])], ["export_failed", "export_failed"])
            st = fresh.review_states[L[1]]
            self.assertEqual((st.get("property_failures", 0), st.get("spec_calls", 0)), (0, 1))   # no attempt of any other kind
            res, _ = hb(fresh, ledger, [v2(1)])
            self.assertEqual(br.infra_failures(fresh, L[1]), 3)                     # beyond the first: 2 retries spent
            renders = len(fake.renders)
            res, _ = hb(fresh, ledger, [v2(1)])
            self.assertEqual(res[L[1]].status, "unavailable")
            self.assertIn("retries are spent", res[L[1]].details[0])
            self.assertEqual(len(fake.renders), renders)                             # not attempted again
            self.assertIn("retries are spent", br.hold_reason(fresh, L[1], br.own_status(fresh, ledger, L[1])))
            self.assertEqual(br.route_holds(fresh, ledger, []), [L[1]])

    def test_the_review_stage_counts_an_export_failure_in_the_same_count(self):
        with rworld(kind="review", infra_attempts=1) as (run, ledger, fake, persist):
            fake.refuse[L[1]] = "export_failed"
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual(review(reload(run, ledger), ledger, L[1], persist), "unavailable")
            fresh = reload(run, ledger)
            self.assertEqual(br.infra_failures(fresh, L[1]), 2)
            self.assertNotIn(L[1], br.work(fresh, ledger)["review"])
            self.assertEqual(fresh.review_states[L[1]].get("property_failures", 0), 0)

    def test_a_render_defect_is_s_incomplete_and_counted_apart(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            fake.defects[L[2]] = ["an unknown narrowing kind"]
            self.assertEqual(review(run, ledger, L[2], persist), "spec_incomplete")
            fake.refuse[L[1]] = "export_failed"
            self.assertEqual(review(run, ledger, L[1], persist), "unavailable")
            self.assertEqual((br.infra_failures(run, L[2]), br.infra_failures(run, L[1])), (0, 1))
            self.assertIn("render_defect", br.own_status(run, ledger, L[2])["why"])

    def test_a_candidates_call_not_sent_counts_and_its_next_attempt_takes_a_new_slot(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            script(fake, L[1], "not_executed", CLEAR)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-1:label:1")
            self.assertEqual(res[L[1]].status, "unavailable")
            self.assertEqual(br.infra_failures(run, L[1]), 1)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-1:label:1")
            self.assertEqual(res[L[1]].status, "pass")
            ops = br.read_ops(run)
            self.assertEqual(sorted(o["state"] for op, o in ops.items() if op.startswith("repair:")), ["answered", "not_executed"])
            self.assertIn(br.op_id("repair:L-1:label:1", L[1]) + "|r1", ops)


class InputKey(Base):

    def test_the_key_binds_each_part_of_what_is_asked(self):
        rendered = SimpleNamespace(request_sha="a" * 64)
        reviewer = SimpleNamespace(model="m", effort="high", max_output_tokens=10)
        base = {"core": "c", "ontology": "o"}
        k = br.spec_input_key(rendered, reviewer, "impl", base)
        changed = [br.spec_input_key(SimpleNamespace(request_sha="b" * 64), reviewer, "impl", base),
                   br.spec_input_key(rendered, SimpleNamespace(model="m2", effort="high", max_output_tokens=10), "impl", base),
                   br.spec_input_key(rendered, SimpleNamespace(model="m", effort="low", max_output_tokens=10), "impl", base),
                   br.spec_input_key(rendered, SimpleNamespace(model="m", effort="high", max_output_tokens=11), "impl", base),
                   br.spec_input_key(rendered, reviewer, "impl2", base),
                   br.spec_input_key(rendered, reviewer, "impl", {**base, "core": "c2"}),
                   br.spec_input_key(rendered, reviewer, "impl", {**base, "ontology": "o2"})]
        self.assertEqual(len({k, *changed}), 8)

    def test_the_implementation_digest_binds_the_prompt_the_schema_and_the_constants(self):
        d = review_spec.digest(M)
        for rel in ("prompts/review_spec.md", "harness/phases/review_schemas/review_spec.schema.json", "harness/phases/spec_render.py",
                    "harness/phases/spec_checks.py"):
            real = review_spec._file_sha
            with self.subTest(rel), mock.patch.object(review_spec, "_file_sha", lambda r, rel=rel, real=real: "x" if r == rel else real(r)):
                self.assertNotEqual(review_spec.digest(M), d)
        for name, v in (("EFFORT", "low"), ("MAX_OUTPUT_TOKENS", 1), ("SERVED_MODELS", ("gpt-6.1-sol", "other"))):
            with self.subTest(name), mock.patch.object(review_spec, name, v):
                self.assertNotEqual(review_spec.digest(M), d)
        self.assertNotEqual(review_spec.digest("gpt-other"), d)                       # the run's model

    def test_the_request_digest_is_of_the_whole_prompt_sent(self):
        from harness.phases import spec_render
        r = spec_render.Rendered("the whole prompt", {}, spec_render.sha("the whole prompt"), 16)
        self.assertEqual(r.request_sha, __import__("hashlib").sha256(b"the whole prompt").hexdigest())


class Reuse(Base):

    def check(self, run, ledger, fake, orig, row, ops, calls, disposition):
        self.assertEqual((row["kind"], row["disposition"], row["reuse"]), ("carried", disposition, True))
        self.assertEqual(row["carries"], br.row_sha(orig))
        for k in br.EVIDENCE_FIELDS:
            self.assertEqual(row.get(k), orig.get(k), k)
        raw = (run.dir / row["response_path"]).read_bytes()
        self.assertEqual(__import__("hashlib").sha256(raw).hexdigest(), row["answer_sha"])
        self.assertEqual((br.read_ops(run), run.review_states[L[1]]["spec_calls"]), (ops, calls))   # no call, no sample
        self.assertEqual(len(fake.sends), 1)

    def test_a_carried_row_points_at_the_original_evidence_and_is_no_new_sample(self):
        for judged, disposition, coverage in ((answer(finding()), "spec_finding", "bounded"),
                                              (answer(holes=[hole()]), "spec_conditional", "bounded"),
                                              (answer(holes=[hole()]), "spec_incomplete", "strict")):    # a run under the retired strict
            with self.subTest(disposition), rworld(kind="review", coverage=coverage) as (run, ledger, fake, persist):
                script(fake, L[1], judged)
                self.assertEqual(review(run, ledger, L[1], persist), disposition)
                orig = br.own_status(run, ledger, L[1])["row"]
                ops, calls = dict(br.read_ops(run)), run.review_states[L[1]]["spec_calls"]
                self.assertTrue((run.dir / orig["response_path"]).is_file())
                self.assertEqual(review(run, ledger, L[1], persist), disposition)
                self.check(run, ledger, fake, orig, br.own_status(run, ledger, L[1])["row"], ops, calls, disposition)

    def test_a_candidates_carried_finding_points_at_the_original_evidence(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding()))
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            orig = br.own_status(run, ledger, L[1])["row"]
            ops, calls = dict(br.read_ops(run)), run.review_states[L[1]]["spec_calls"]
            _res, staged = hb(run, ledger, [record_only(1)])
            self.check(run, ledger, fake, orig, staged[L[1]], ops, calls, "spec_finding")


class Rereview(Base):

    def setUp(self):
        super().setUp()
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

    def record(self, run, of, **over) -> Path:
        f = Path(self.tmp.name) / f"rec-{len(list(Path(self.tmp.name).iterdir()))}.json"
        f.write_text(json.dumps({"run_id": run.opts.run_id, "law": of, "decision": "rereview", "by": "operator",
                                 "reason": "a second, independent look at the finding", **over}))
        return f

    def test_the_review_stage_sends_a_fresh_call_instead_of_carrying(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            script(fake, L[1], answer(finding()), CLEAR)
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")
            self.assertEqual(review(run, ledger, L[1], persist), "spec_finding")         # unchanged input: carried, no call
            self.assertEqual((br.own_status(run, ledger, L[1])["row"]["kind"], len(fake.sends)), ("carried", 1))
            self.assertNotIn(L[1], br.work(run, ledger)["review"])
            got = br.rereview(run, L[1], self.record(run, L[1]))
            persist()
            self.assertEqual((got["again"], got["request"]["by"]), (False, "operator"))
            fresh = reload(run, ledger)
            self.assertEqual(fresh.review_states[L[1]]["rereview"]["reason"], "a second, independent look at the finding")
            self.assertIn(L[1], br.work(fresh, ledger)["review"])
            self.assertEqual(review(fresh, ledger, L[1], persist_of(fresh, ledger)), "spec_clear")
            self.assertEqual(len(fake.sends), 2)
            st = fresh.review_states[L[1]]
            row = br.own_status(fresh, ledger, L[1])["row"]
            self.assertEqual(row["kind"], "review")
            self.assertNotIn("rereview", st)
            self.assertEqual([(h["by"], h["row"], h["operation"]) for h in st["rereviews"]], [("operator", br.row_sha(row), row["operation"])])

    def test_a_candidates_check_sends_a_fresh_call_and_the_request_waits_for_its_commit(self):
        with rworld(kind="labels") as (run, ledger, fake, persist):
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            br.rereview(run, L[1], self.record(run, L[1]))
            script(fake, L[1], CLEAR)
            res, staged = hb(run, ledger, [record_only(1)])                         # an unchanged request
            self.assertEqual(res[L[1]].status, "pass")
            self.assertEqual((staged[L[1]]["kind"], len(fake.sends)), ("review", 2))
            self.assertIn("rereview", run.review_states[L[1]])                      # rolled back: the request stands

    def test_refusals_and_the_same_record_again(self):
        with rworld(kind="review") as (run, ledger, fake, persist):
            with self.assertRaisesRegex(ValueError, "no review row"):
                br.rereview(run, L[1], self.record(run, L[1]))
            script(fake, L[1], CLEAR)
            review(run, ledger, L[1], persist)
            for over, why in (({"law": L[2]}, "`law`"), ({"by": ""}, "who asks"), ({"reason": " "}, "why"),
                              ({"decision": "reconcile"}, "`decision`")):
                with self.subTest(why):
                    with self.assertRaisesRegex(ValueError, why):
                        br.rereview(run, L[1], self.record(run, L[1], **over))
            rec = self.record(run, L[1])
            self.assertFalse(br.rereview(run, L[1], rec)["again"])
            self.assertTrue(br.rereview(run, L[1], rec)["again"])
            with self.assertRaisesRegex(ValueError, "already has an open request"):
                br.rereview(run, L[1], self.record(run, L[1], reason="another"))
            self.assertEqual(br.run_stops(run), [])                                 # an operator's action, not a stop


class CandidateRejection(Base):

    def test_a_rejection_stops_the_candidates_other_laws_and_resumes_from_a_new_slot(self):
        nodes = {N[1]: node_rec(N[1]), N[2]: node_rec(N[2], compositions=COMPOSES_1), N[3]: node_rec(N[3])}
        with rworld(nodes, kind="labels") as (run, ledger, fake, persist):
            for k in (1, 2):
                script(fake, L[k], CLEAR)
                review(run, ledger, L[k], persist)
            sent = len(fake.sends)
            script(fake, L[1], {"_outcome": "rejected"}, CLEAR)
            script(fake, L[2], CLEAR)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-1:label:1")
            self.assertEqual({k: r.status for k, r in res.items() if k in (L[1], L[2])}, {L[1]: "unavailable", L[2]: "unavailable"})
            self.assertEqual([x[0] for x in fake.sends[sent:]], [L[1]])             # L-2 is never sent
            stops = br.run_stops(run)
            self.assertEqual([x["reason"] for x in stops], [br.REJECTED_STOP])
            self.assertEqual(br.infra_failures(run, L[1]), 0)
            with tempfile.TemporaryDirectory() as t, mock.patch("harness.tools.handoff.check_on_launch", lambda run: None):
                rec = Path(t) / "ack.json"
                rec.write_text(json.dumps({"run_id": run.opts.run_id, "stop": stops[0]["stop"], "decision": "acknowledge",
                                           "reason": "configuration fixed"}))
                br.acknowledge(run, stops[0]["stop"], rec)
            res, _ = hb(run, ledger, [v2(1)], initiator="repair:L-1:label:1")
            self.assertEqual((res[L[1]].status, res[L[2]].status), ("pass", "pass"))
            ops = br.read_ops(run)
            first = br.op_id("repair:L-1:label:1", L[1])
            self.assertEqual((ops[first]["state"], ops[first + "|r1"]["state"]), ("rejected", "answered"))


class IndexBuilt(unittest.TestCase):
    """Before S renders a request, the index of the library in force is built once per library and index text:
    a copy run's source records registered but not built, and a candidate's copy of that build, export nothing."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.lib = Path(self.tmp.name) / "library"
        (self.lib / "TrafficSpec").mkdir(parents=True)
        (self.lib / "TrafficSpec" / "Index.lean").write_text("import A\n")
        br._INDEX_BUILT.clear()
        self.stack = [mock.patch("harness.store.paths.LIBRARY", self.lib),
                      mock.patch("harness.lean.lean.evaluation_lock", mock.MagicMock())]
        for m in self.stack:
            m.start()

    def tearDown(self):
        for m in self.stack:
            m.stop()
        br._INDEX_BUILT.clear()
        self.tmp.cleanup()

    def test_built_once_per_index_and_again_when_it_changes(self):
        with mock.patch("harness.lean.lean.lake_build", return_value=(0, "ok")) as build:
            br.index_built()
            br.index_built()
            self.assertEqual(build.call_args_list, [mock.call(self.lib, ["TrafficSpec.Index"])])
            (self.lib / "TrafficSpec" / "Index.lean").write_text("import A\nimport B\n")
            br.index_built()
            self.assertEqual(build.call_count, 2)

    def test_a_failed_build_is_an_infrastructure_failure_and_is_tried_again(self):
        with mock.patch("harness.lean.lean.lake_build", return_value=(1, "error: object file missing")) as build:
            with self.assertRaises(br.ReviewerUnavailable) as cm:
                br.index_built()
            self.assertIs(cm.exception.executed, False)
            self.assertIn("TrafficSpec.Index", str(cm.exception))
            with self.assertRaises(br.ReviewerUnavailable):
                br.index_built()
            self.assertEqual(build.call_count, 2)

    def test_the_production_reviewer_renders_on_a_built_index_and_the_stand_in_does_not_build(self):
        rendered = SimpleNamespace(prompt="p", defects=[], request_sha="r", bytes=1)
        prod = SimpleNamespace(prepare=mock.Mock(return_value=rendered), input_bytes=10, test_only=False)
        stand_in = SimpleNamespace(prepare=mock.Mock(return_value=rendered), input_bytes=10, test_only=True)
        with mock.patch.object(br, "index_built") as built, mock.patch("harness.phases.review_spec.size_of", return_value=1):
            br.render_for(None, {}, None, "L", stand_in, {})
            self.assertEqual(built.call_count, 0)
            self.assertEqual(br.render_for(None, {}, None, "L", prod, {}), (rendered, None))
            self.assertEqual(built.call_count, 1)


if __name__ == "__main__":
    import unittest
    unittest.main()
