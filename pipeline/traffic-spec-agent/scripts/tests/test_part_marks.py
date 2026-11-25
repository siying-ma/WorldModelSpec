"""A law's text that joins several posted paragraphs carries a display mark before each part
(`[item: <citation>]`, `[supplementary: <citation>]`). A mark is no word of the law: the coverage
comparison drops it, every span and every definition-reference quote lies wholly inside one part,
no defined term is found across two parts, and offsets stay those of the text as posted. A text
without marks reads as before."""
from __future__ import annotations
import re
import unittest

from harness.store import paths
from harness.checks import aggregates, validate_a
from harness.model import corpus, definitions
from harness.model.blueprint import Node, span_offsets
from harness.phases import review

LAW_ID, SRC_ID = "STA-900A-100-1a", "STA-900A-200-2"
ITEM = "1. The driver of a vehicle: (a) Shall stop at the line; and"
SUPP = "4. As used in this section, “line” means a marked stop line."
TEXT = f"[item: STA 900A.100(1)(a)] {ITEM} [supplementary: STA 900A.100(4)] {SUPP}"
LAW = corpus.Law(LAW_ID, "A duty", TEXT, "STA 900A.100(1)(a); with 900A.100(4)")
GOOD = [{"id": "s1", "text": "1. The driver of a vehicle:", "role": "subject"},
        {"id": "o1", "text": "(a) Shall stop at the line; and", "role": "obligation"},
        {"id": "d1", "text": SUPP, "role": "condition"}]


def seg_errs(segmentation, law=LAW) -> list[str]:
    return validate_a.check_segmentation(Node({"node_id": "STA_900A_100_1a", "law_refs": [law.id], "segmentation": segmentation}), law)


class Parts(unittest.TestCase):
    def test_parts_are_in_the_texts_own_offsets(self):
        ps = corpus.parts(TEXT)
        self.assertEqual([(k, c) for _s, _e, k, c in ps], [("item", "STA 900A.100(1)(a)"), ("supplementary", "STA 900A.100(4)")])
        self.assertEqual([TEXT[s:e] for s, e, _k, _c in ps], [ITEM, SUPP])
        # the marks and the parts, with the spaces between them, are the whole text again
        marks = [m.group(0) for m in corpus.PART_MARK.finditer(TEXT)]
        self.assertEqual(" ".join(x for pair in zip(marks, [ITEM, SUPP]) for x in pair), TEXT)

    def test_a_text_without_marks_is_one_part(self):
        plain = "The driver shall stop [DEF-STA-900A-010] at the line; and (b) shall not proceed."
        self.assertEqual(corpus.parts(plain), [(0, len(plain), None, None)])
        self.assertTrue(corpus.in_one_part(plain, 0, len(plain)))
        self.assertEqual(corpus.parts(""), [(0, 0, None, None)])

    def test_only_the_two_mark_forms_are_marks(self):
        for other in ("[(4) appended below]", "[list appended below]", "[DEF-STA-900A-010]", "[STA-900A-200-2]",
                      "[note: STA 900A.100(4)]", "[Item: STA 900A.100(4)]"):
            text = f"The driver shall stop {other} at the line."
            self.assertEqual(corpus.parts(text), [(0, len(text), None, None)], other)
        self.assertEqual(corpus.bracketed_ids(TEXT), [])

    def test_the_training_corpus_reads_as_before(self):
        laws = corpus.load_laws(paths.REPO / "laws" / "example" / "train" / "laws.jsonl")
        for law in laws:
            ps = corpus.parts(law.text)
            if not corpus.PART_MARK.search(law.text):
                self.assertEqual(ps, [(0, len(law.text), None, None)], law.id)
            else:
                self.assertTrue(law.text.startswith("[") and ps[0][2] is not None, law.id)
                self.assertTrue(all(not corpus.PART_MARK.search(law.text[s:e]) for s, e, _k, _c in ps), law.id)
                self.assertIn("item", [k for _s, _e, k, _c in ps], law.id)


class Segmentation(unittest.TestCase):
    def test_spans_inside_parts_cover_the_text_without_its_marks(self):
        self.assertEqual(seg_errs(GOOD), [])

    def test_a_span_across_two_parts_is_refused(self):
        bad = [GOOD[0], {"id": "o1", "text": "(a) Shall stop at the line; and [supplementary: STA 900A.100(4)] 4. As used",
                         "role": "obligation"},
               {"id": "d1", "text": "in this section, “line” means a marked stop line.", "role": "condition"}]
        self.assertTrue(any("crosses from one part" in e for e in seg_errs(bad)))

    def test_a_span_taking_in_part_of_a_mark_is_refused(self):
        bad = [GOOD[0], {"id": "o1", "text": "(a) Shall stop at the line; and [supplementary", "role": "obligation"}, GOOD[2]]
        self.assertTrue(any("crosses from one part" in e for e in seg_errs(bad)))
        lead = [{"id": "m1", "text": "STA 900A.100(1)(a)] 1. The driver of a vehicle:", "role": "subject"}] + GOOD[1:]
        self.assertTrue(any("crosses from one part" in e for e in seg_errs(lead)))

    def test_a_span_that_is_a_mark_is_refused(self):
        bad = [{"id": "m1", "text": "[item: STA 900A.100(1)(a)]", "role": "subject"}] + GOOD
        self.assertTrue(any("crosses from one part" in e for e in seg_errs(bad)))

    def test_a_text_without_marks_validates_as_before(self):
        plain = corpus.Law(LAW_ID, "A duty", f"{ITEM} {SUPP}", "")
        self.assertEqual(seg_errs(GOOD, plain), [])
        self.assertTrue(any("do not cover" in e for e in seg_errs(GOOD[:2], plain)))

    def test_repeated_words_are_counted_over_the_whole_text(self):
        text = "[item: STA 900A.100(2)] 2. Stop at the line. [supplementary: STA 900A.100(3)] 3. Stop at the line."
        law = corpus.Law(LAW_ID, "A duty", text, "")
        seg = [{"id": "a", "text": "2.", "role": "condition"}, {"id": "b", "text": "Stop at the line.", "role": "obligation"},
               {"id": "c", "text": "3.", "role": "condition"}, {"id": "d", "text": "Stop at the line.", "role": "obligation"}]
        self.assertEqual(seg_errs(seg, law), [])
        offs = span_offsets(seg, text)
        first, second = text.find("Stop at the line."), text.rfind("Stop at the line.")
        self.assertEqual((offs["b"], offs["d"]), ((first, first + 17), (second, second + 17)))
        # offsets are the posted text's: each maps back to the words it names, in the part it lies in
        for sid, (i, j) in offs.items():
            self.assertEqual(text[i:j], next(s["text"] for s in seg if s["id"] == sid))
            self.assertTrue(corpus.in_one_part(text, i, j))


class DefinitionQuotes(unittest.TestCase):
    def node(self, quote: str) -> Node:
        return Node({"node_id": "STA_900A_300_1", "law_refs": ["STA-900A-300-1"],
                     "segmentation": [{"id": "r1", "text": "as defined in subsection 1 [STA-900A-100-1a]", "role": "reference"}],
                     "compositions": [{"span": "r1", "as": "definition", "source": LAW_ID, "quote": quote, "why": "borrows the line"}]})

    def errs(self, quote: str) -> list[str]:
        n = self.node(quote)
        return validate_a.check_definition_reference(n, n.definition_references()[0], {LAW_ID: TEXT})

    def test_a_quote_inside_one_part_passes(self):
        self.assertEqual(self.errs("“line” means a marked stop line"), [])
        self.assertEqual(self.errs("Shall stop at the line; and"), [])

    def test_a_quote_across_parts_or_with_a_mark_is_refused(self):
        for q in ("at the line; and [supplementary: STA 900A.100(4)] 4. As used", "[supplementary: STA 900A.100(4)]",
                  "and [supplementary", "STA 900A.100(4)] 4. As used"):
            self.assertTrue(any("only across two of its parts" in e for e in self.errs(q)), q)

    def test_a_quote_absent_from_the_source_is_reported_as_before(self):
        self.assertTrue(any("does not occur verbatim" in e for e in self.errs("a line the text never states")))

    def test_a_repeated_quote_passes_where_one_occurrence_is_inside_a_part(self):
        text = "[item: STA 900A.100(2)] 2. Stop. [supplementary: STA 900A.100(3)] 3. Stop."
        n = self.node("Stop.")
        self.assertEqual(validate_a.check_definition_reference(n, n.definition_references()[0], {LAW_ID: text}), [])


class TermUses(unittest.TestCase):
    def test_no_term_is_found_across_parts(self):
        text = "[item: STA 900A.100(1)] 1. Yield to the stop [supplementary: STA 900A.100(4)] line ahead."
        self.assertEqual(definitions.uses(text, ["stop line"]), [])
        self.assertEqual(definitions.uses(text.replace("[supplementary: STA 900A.100(4)] ", ""), ["stop line"]), ["stop line"])

    def test_mark_words_are_no_use(self):
        self.assertEqual(definitions.uses(TEXT, ["item", "supplementary"]), [])

    def test_terms_inside_parts_are_found_in_the_order_of_before(self):
        terms = ["driver", "vehicle", "stop line", "line"]
        self.assertEqual(definitions.matches(TEXT, terms), definitions._matches(f"{ITEM} {SUPP}", terms))

    def test_a_text_without_marks_matches_as_before(self):
        for law in corpus.load_laws(paths.REPO / "laws" / "example" / "train" / "laws.jsonl"):
            if not corpus.PART_MARK.search(law.text):
                terms = ["driver", "vehicle", "highway", "crosswalk", "intersection", "school crossing guard"]
                self.assertEqual(definitions.matches(law.text, terms), definitions._matches(law.text, terms), law.id)


class AggregateQuotes(unittest.TestCase):
    """A law-local aggregate quotes its law's text (`aggregates._verbatim`, used for every quote a
    selection or a class mapping makes): the words lie wholly in one part and never touch a mark."""
    LOCAL = "[item: STA 900A.100(1)(a)] 1. The driver shall yield to a pedestrian; and [supplementary: STA 900A.100(4)] 4. As used in this section, “pedestrian” includes a person in a wheelchair."

    def test_a_quote_inside_one_part_passes(self):
        self.assertTrue(aggregates._verbatim("“pedestrian” includes a person in a wheelchair", self.LOCAL))
        self.assertTrue(aggregates._verbatim("As used in this section … a person in a wheelchair", self.LOCAL))

    def test_a_quote_across_parts_or_touching_a_mark_is_refused(self):
        for q in ("yield to a pedestrian; and 4. As used in this section",
                  "yield to a pedestrian; and [supplementary: STA 900A.100(4)] 4. As used",
                  "[supplementary: STA 900A.100(4)]", "STA 900A.100(4)] 4. As used in this section",
                  "shall yield to a pedestrian … a person in a wheelchair"):
            self.assertFalse(aggregates._verbatim(q, self.LOCAL), q)

    def test_a_text_without_marks_reads_as_before(self):
        plain = corpus.PART_MARK.sub("", self.LOCAL)
        self.assertTrue(aggregates._verbatim("yield to a pedestrian; and 4. As used in this section", plain))
        self.assertTrue(aggregates._verbatim("shall yield to a pedestrian … a person in a wheelchair", plain))


class DutyContext(unittest.TestCase):
    """A duty's qualifying context (`review.sentence_around`) is the sentence around it inside its
    own part: it stops at a part boundary and never holds a mark."""
    TEXT = ("[item: STA 900A.350(1)(a)] 1. The driver of a vehicle: (a) Shall stop at the guard's signal; and "
            "[supplementary: STA 900A.350(4)] 4. As used in this section, “guard” means a school crossing guard. It includes a volunteer.")

    def at(self, words: str) -> tuple[int, int]:
        i = self.TEXT.index(words)
        return i, i + len(words)

    def test_the_context_of_an_item_stops_at_its_part(self):
        ctx = review.sentence_around(self.TEXT, *self.at("Shall stop at the guard's signal"))
        self.assertEqual(ctx, "1. The driver of a vehicle: (a) Shall stop at the guard's signal; and")
        self.assertIsNone(corpus.PART_MARK.search(ctx))

    def test_the_context_inside_a_supplementary_part_is_its_own_sentence(self):
        self.assertEqual(review.sentence_around(self.TEXT, *self.at("“guard” means")),
                         "4. As used in this section, “guard” means a school crossing guard.")

    def test_characters_in_two_parts_give_each_parts_sentence_without_the_mark(self):
        a, _ = self.at("Shall stop")
        _, z = self.at("“guard” means")
        ctx = review.sentence_around(self.TEXT, a, z)
        self.assertEqual(ctx.split("\n"), ["1. The driver of a vehicle: (a) Shall stop at the guard's signal; and",
                                            "4. As used in this section, “guard” means a school crossing guard."])
        self.assertNotIn("[", ctx)

    def test_a_subsection_label_begins_its_sentence(self):
        text = "2. A vehicle must not be driven at any time: (a) When approaching a curve. 3. Subsection 2 does not apply."
        i = text.index("When approaching")
        self.assertEqual(review.sentence_around(text, i, i + 5), "2. A vehicle must not be driven at any time: (a) When approaching a curve.")
        i = text.index("does not apply")
        self.assertEqual(review.sentence_around(text, i, i + 5), "3. Subsection 2 does not apply.")
        # a number that ends a sentence is no label
        text = "The driver shall comply with subsection 2. A person who violates this is guilty."
        i = text.index("A person")
        self.assertEqual(review.sentence_around(text, i, i + 5), "A person who violates this is guilty.")

    def test_a_text_without_marks_or_numbered_labels_gives_the_sentence_of_before(self):
        def before(text, start, end):
            breaks = [0] + [m.end() for m in re.finditer(r"(?<=[.?!])\s+(?=[A-Z(\[\u201c\"])", text)] + [len(text)]
            return text[max(b for b in breaks if b <= start):min((b for b in breaks if b >= end), default=len(text))].strip()
        for law in corpus.load_laws(paths.REPO / "laws" / "example" / "train" / "laws.jsonl"):
            if corpus.PART_MARK.search(law.text) or re.match(r"\d{1,3}\. ", law.text) or re.search(r"(?:[.;:,]|\band|\bor) \d{1,3}\. ", law.text):
                continue
            n = len(law.text)
            for a, z in ((0, 0), (0, n), (n // 3, n // 2), (n // 2, n // 2), (n - 1, n)):
                self.assertEqual(review.sentence_around(law.text, a, z), before(law.text, a, z), (law.id, a, z))


if __name__ == "__main__":
    unittest.main()
