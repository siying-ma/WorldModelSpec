"""The prompt of the spec reviewer S: the approved text byte for byte (pinned by its digest, so no design document
is read here), its placeholders, the text a first review is shown (the template without its anchored section: the
approved single-call prompt byte for byte), and the doctor's law-free and vocabulary-free checks on it."""
import hashlib
import re
import unittest
from pathlib import Path

from scripts.diagnostics.doctor import Doctor

REPO = Path(__file__).resolve().parents[2]
PROMPT = REPO / "prompts" / "review_spec.md"
#: sha256 of the approved prompt, with its anchored re-review section.
PROMPT_SHA256 = "a691546136082c7691021f9f33e77bb676197618612fb7f4e31fa4d09788a5ea"
#: sha256 of the approved single-call prompt: the template a first review assembles (its anchored section removed).
FIRST_REVIEW_SHA256 = "cf8594525f72cd8585d70dd762f9781c5bee47344cd4d6d0772faa4f62440de1"
PLACEHOLDERS = {"law", "definitions", "conventions", "atoms", "rules", "readings", "output_schema", "earlier"}


class Text(unittest.TestCase):
    def test_bytes_are_the_approved_text(self):
        self.assertEqual(hashlib.sha256(PROMPT.read_bytes()).hexdigest(), PROMPT_SHA256)

    def test_first_review_text(self):
        from harness.phases import spec_render
        text = PROMPT.read_text(encoding="utf-8")
        self.assertTrue(spec_render.anchored_section(text))
        self.assertEqual(hashlib.sha256(spec_render.section_for(text, False).encode()).hexdigest(), FIRST_REVIEW_SHA256)

    def test_placeholders(self):
        text = PROMPT.read_text(encoding="utf-8")
        self.assertEqual(set(re.findall(r"\{([a-z_]+)\}", text)), PLACEHOLDERS)
        self.assertEqual(len(re.findall(r"\{[a-z_]+\}", text)), len(PLACEHOLDERS))     # each exactly once


class DoctorChecks(unittest.TestCase):
    """The doctor's law-free and vocabulary-free checks, run on this prompt alone; they read the prompt, the
    generated prompt blocks, the ontology and the corpus definitions, and need no library build."""

    def setUp(self):
        self.doctor = Doctor(REPO, REPO / "library")
        self.doctor.prompts = [PROMPT]

    def test_law_free(self):
        r = self.doctor.prompts_are_law_free()
        self.assertEqual(r.status, "ok", r.detail)

    def test_vocabulary_free(self):
        r = self.doctor.prompts_are_vocabulary_free()
        self.assertEqual(r.status, "ok", r.detail)


if __name__ == "__main__":
    unittest.main()
