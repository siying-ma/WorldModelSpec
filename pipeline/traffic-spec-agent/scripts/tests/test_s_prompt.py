"""The prompt of the rule reviewer S: the approved text byte for byte (pinned by its digest, so no design document
is read here), its placeholders, and the doctor's law-free and vocabulary-free checks on it."""
import hashlib
import re
import unittest
from pathlib import Path

from scripts.diagnostics.doctor import Doctor

REPO = Path(__file__).resolve().parents[2]
PROMPT = REPO / "prompts" / "s_review.md"
#: sha256 of the approved single-call prompt, with its two time-and-order additions and the sentence on conduct
#: attached to no event.
PROMPT_SHA256 = "840980e3c1f973650134a5f1c866d43a32270bc8bc840a0775c57e6ca9ee8077"
PLACEHOLDERS = {"law", "definitions", "conventions", "atoms", "rules", "readings", "output_schema"}


class Text(unittest.TestCase):
    def test_bytes_are_the_approved_text(self):
        self.assertEqual(hashlib.sha256(PROMPT.read_bytes()).hexdigest(), PROMPT_SHA256)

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
