"""Anchored re-review of the spec reviewer S, the renderer and the review hook: the template's anchored section
(kept without its marker lines for an anchored render, removed whole for every other), the earlier items located on
the sources a render shows and filled into the section, the context's `earlier`, the digest of the prompt without
them (`plain_sha`), whether the anchored review is offered (`anchoring_available`); and in the review hook, the
re-review of a law with a committed row anchored on that row's answer, an unchanged input carried on the request
without the earlier items, and the review stage's first review never anchored. No Lean, no model: the renderer runs
on the smoke34 fixture of `test_spec_render`, the hook on the label repair world of `test_behaviour_review_stage` with
the scripted reviewer offering an anchored review."""
import hashlib
import json
import shutil
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import spec_checks, spec_render
from scripts.tests.test_spec_render import FIX, PARITY, World

SECTION = "## Section\nRe-review the items below.\n{earlier}\n"


def sectioned(template: str) -> str:
    """`template` with a test section inserted before its output heading."""
    at = template.index("## Output\n")
    return template[:at] + spec_render.ANCHOR_BEGIN + "\n" + SECTION + spec_render.ANCHOR_END + "\n" + template[at:]


class Template(unittest.TestCase):
    def test_section_kept_or_removed(self):
        base = "A {law}\n\n## Output\n{output_schema}\n"
        t = sectioned(base)
        self.assertTrue(spec_render.anchored_section(t))
        self.assertEqual(spec_render.section_for(t, False), base)
        self.assertEqual(spec_render.section_for(t, True), "A {law}\n\n" + SECTION + "## Output\n{output_schema}\n")
        self.assertEqual(spec_render.section_for(base, False), base)
        with self.assertRaises(spec_render.RenderRefused):
            spec_render.section_for(base, True)

    def test_malformed_sections_are_none(self):
        b, e = spec_render.ANCHOR_BEGIN, spec_render.ANCHOR_END
        for t in (f"{e}\n{{earlier}}\n{b}\n", f"{b}\nno placeholder\n{e}\n", f"{b}\n{{earlier}}\n{e}\n{{earlier}}\n",
                  f"{b}\n{{earlier}}\n", f"x {b}\n{{earlier}}\n{e}\n"):
            self.assertFalse(spec_render.anchored_section(t), t)

    def test_assemble_fills_earlier(self):
        out = spec_render.assemble(SECTION, {"earlier": spec_render.earlier_block({"obligations": []})})
        self.assertIn('```json\n{\n "obligations": []\n}\n```\n', out)

    def test_offered_only_with_section_and_schema(self):
        tmp = Path(tempfile.mkdtemp(prefix="spec_anch_"))
        self.addCleanup(shutil.rmtree, tmp, True)
        t, s = tmp / "t.md", tmp / "s.json"
        t.write_text(sectioned((FIX / "review_spec.md").read_text()))
        schema = json.loads((FIX / "review_spec.schema.json").read_text())
        s.write_text(json.dumps(schema))
        self.assertFalse(spec_render.anchoring_available(t, s))
        schema["properties"]["withdrawn"] = {"type": "array"}
        schema["$defs"]["extra"]["properties"]["id"] = {"type": "string"}
        s.write_text(json.dumps(schema))
        self.assertTrue(spec_render.anchoring_available(t, s))
        self.assertFalse(spec_render.anchoring_available(FIX / "review_spec.md", s))

    def test_installed_placeholders_follow_the_template(self):
        text = spec_render.TEMPLATE.read_text(encoding="utf-8")
        self.assertEqual(spec_render.PLACEHOLDERS, spec_render.BASE_PLACEHOLDERS + (("earlier",) if spec_render.anchored_section(text) else ()))


class Render(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.world = World()
        cls.tmp = Path(tempfile.mkdtemp(prefix="spec_anch_"))
        cls.template = cls.tmp / "review_spec.md"
        cls.template.write_text(sectioned((FIX / "review_spec.md").read_text()))

    @classmethod
    def tearDownClass(cls):
        cls.world.close()
        shutil.rmtree(cls.tmp, ignore_errors=True)

    def setUp(self):
        self.world.reset()
        self.law = PARITY[0]
        self.text = spec_render._laws(self.world.view)[self.law]["text"]

    def render(self, **kw):
        with self.world.patched(), mock.patch.object(spec_render, "TEMPLATE", self.template):
            return spec_render.render(self.world.view, self.world.reading, self.world.ledger, self.law, {}, exporter=self.world.exporter,
                                   **kw)

    def earlier(self, quote=None):
        q = quote or self.text[:24]
        node = self.world.ledger.entries[self.law].nodes[0]
        return {"answer_sha": "e" * 64,
                "obligations": [{"id": "O1", "quote": q, "quote_source": self.law, "occurrence": 1,
                                 "conditions": [{"id": "C1", "kind": "subject", "quote": q[:12], "quote_source": self.law,
                                                 "occurrence": 1}]}],
                "rule_extra_conditions": [{"id": "x1", "location": {"rule": node, "path": "obl"}}]}

    def test_first_review_is_the_template_without_the_section(self):
        r, plain = self.render(), self.world.render(self.law)
        self.assertEqual(r.prompt, plain.prompt)
        self.assertEqual(r.plain_sha, r.request_sha)
        self.assertNotIn("earlier", r.context)

    def test_anchored_render(self):
        r, plain = self.render(earlier=self.earlier()), self.world.render(self.law)
        self.assertEqual(r.plain_sha, plain.request_sha)
        self.assertNotEqual(r.request_sha, plain.request_sha)
        self.assertNotIn(spec_render.ANCHOR_BEGIN, r.prompt)
        e = r.context["earlier"]
        self.assertEqual(e["answer_sha"], "e" * 64)
        self.assertEqual(e["obligations"][0]["at"], spec_checks.span(r.context, self.law, self.text[:24], 1))
        self.assertEqual(e["dropped"], [])
        shown = spec_checks.shown_items(e)
        self.assertIn(spec_render.earlier_block(shown).rstrip("\n"), r.prompt)
        self.assertNotIn('"at"', r.prompt[r.prompt.index("## Section"):r.prompt.index("## Output")])
        self.assertEqual(r.bytes, len(r.prompt.encode()))

    def test_unlocated_items_dropped_and_nothing_shown_is_a_first_review(self):
        r = self.render(earlier=self.earlier("words no law of the fixture has"))
        self.assertEqual(r.context["earlier"]["obligations"], [])
        self.assertEqual([d["item"] for d in r.context["earlier"]["dropped"]], ["obligation"])
        bare = dict(self.earlier("words no law of the fixture has"), rule_extra_conditions=[])
        r = self.render(earlier=bare)
        self.assertNotIn("earlier", r.context)
        self.assertEqual(r.request_sha, r.plain_sha)


def anchored(fake):
    """The scripted reviewer offering an anchored review: its request names the earlier answer's digest when it is
    given earlier items, and the digest of its request without them is `plain_sha`. Returns the earlier items each
    render received, by law."""
    seen = []
    orig = fake.prepare

    def prepare(view, reading, ledger, law, base, earlier=None):
        r = orig(view, reading, ledger, law, base)
        seen.append((law, earlier))
        if earlier is None:
            return r
        prompt = r.prompt + json.dumps({"earlier": earlier["answer_sha"]})
        return SimpleNamespace(**{**vars(r), "prompt": prompt, "request_sha": hashlib.sha256(prompt.encode()).hexdigest(),
                                  "plain_sha": r.request_sha})
    fake.anchoring = lambda: True
    fake.prepare = prepare
    return seen


class Hook(unittest.TestCase):
    def test_re_review_anchored_on_the_committed_row(self):
        from scripts.tests.test_behaviour_review_stage import labelled, script
        from scripts.tests.test_label_repair_review_hook import fix_labels, repair
        from scripts.tests.test_label_repair import L
        from scripts.tests.fake_reviewer import CLEAR
        with labelled() as (run, ledger, training, by_id, fake, persist):
            was = br.own_status(run, ledger, L[5])["row"]
            seen = anchored(fake)
            script(fake, L[5], CLEAR)
            fix_labels(training)
            self.assertEqual(repair(run, ledger, training, by_id), "committed")
            got = [e for law, e in seen if law == L[5]]
            self.assertEqual([e["answer_sha"] for e in got], [was["answer_sha"]])
            self.assertEqual(got[0]["obligations"], [])
            row = br.own_status(run, ledger, L[5])["row"]
            self.assertEqual(row["kind"], "review")
            self.assertEqual(br.input_key_of(row), row["plain_input_key"])
            self.assertNotEqual(row["plain_input_key"], row["spec_input_key"])

    def test_unchanged_input_carried_on_the_plain_request(self):
        from scripts.tests.test_behaviour_review_stage import labelled
        from scripts.tests.test_label_repair_review_hook import SAME_MARK, _writes, fix_labels, repair
        from scripts.tests.test_label_repair import L, N
        from scripts.tests.test_candidate import node_rec
        from harness.phases import label_repair
        with labelled() as (run, ledger, training, by_id, fake, persist):
            seen = anchored(fake)
            sent = len(fake.sends)
            fix_labels(training)
            with mock.patch.object(label_repair.session, "run", _writes(
                    {"record.jsonl": json.dumps({k: v for k, v in node_rec(N[5]).items() if k != "segmentation"}),
                     "lean.diff": SAME_MARK})):
                self.assertEqual(repair(run, ledger, training, by_id), "committed")
            self.assertEqual(len(fake.sends), sent)
            self.assertTrue(any(law == L[5] and e is not None for law, e in seen))
            self.assertEqual(br.own_status(run, ledger, L[5])["row"]["kind"], "carried")

    def test_the_review_stage_is_never_anchored(self):
        from scripts.tests.test_behaviour_review_stage import labelled, review, rewrite, script
        from scripts.tests.test_label_repair import L, N
        from scripts.tests.fake_reviewer import CLEAR
        with labelled() as (run, ledger, training, by_id, fake, persist):
            seen = anchored(fake)
            sent = len(fake.sends)
            rewrite(N[5], "v9")
            script(fake, L[5], CLEAR)
            review(run, ledger, L[5], persist)
            self.assertEqual(seen, [(L[5], None)])
            self.assertEqual(len(fake.sends), sent + 1)

    def test_a_reviewer_without_anchoring_is_given_no_earlier_items(self):
        fake = SimpleNamespace(anchoring=None)
        self.assertIsNone(br.earlier_for(SimpleNamespace(dir=Path("/nonexistent")), fake, {"kind": "review"}))
        fake = SimpleNamespace(anchoring=lambda: True)
        self.assertIsNone(br.earlier_for(SimpleNamespace(dir=Path("/nonexistent")), fake,
                                         {"kind": "review", "disposition": "spec_failed", "operation": "o", "answer_sha": "a"}))


if __name__ == "__main__":
    unittest.main()
