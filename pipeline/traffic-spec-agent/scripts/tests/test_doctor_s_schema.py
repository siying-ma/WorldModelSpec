"""The doctor's check of the spec reviewer's output schema (`spec_schema_consistent`): it passes on the installed
schema, and fails on an open object, a condition bound outside the schema's bounds, a validator of another
draft, and a prompt that shows another schema than the one validated against."""
import contextlib
import copy
import json
import unittest
from pathlib import Path
from unittest import mock

from jsonschema import Draft7Validator, Draft202012Validator

from harness.phases import spec_checks, spec_render
from scripts.diagnostics.doctor import Doctor

REPO = Path(__file__).resolve().parents[2]


class SSchemaConsistent(unittest.TestCase):
    def setUp(self):
        self.doctor = Doctor(REPO, REPO / "library")
        self.schema = json.loads(spec_checks.SCHEMA_PATH.read_text(encoding="utf-8"))

    def check_with(self, schema=None, validator=None, **patches):
        """The check with the schema file read as `schema` and the answer validated by `validator`."""
        text = json.dumps(schema) if schema is not None else None
        real = Path.read_text

        def read_text(p, *a, **k):
            return text if text is not None and p.name == spec_checks.SCHEMA_PATH.name else real(p, *a, **k)

        v = validator or Draft202012Validator(schema if schema is not None else self.schema)
        with contextlib.ExitStack() as stack:
            stack.enter_context(mock.patch.object(Path, "read_text", read_text))
            stack.enter_context(mock.patch.object(spec_checks, "_validator", lambda: v))
            for name, value in patches.items():
                stack.enter_context(mock.patch.object(spec_checks, name, value))
            return self.doctor.spec_schema_consistent()

    def test_installed_schema_passes(self):
        r = self.doctor.spec_schema_consistent()
        self.assertEqual(r.status, "ok", r.detail)

    def test_an_open_object_fails(self):
        for path in (("$defs", "location"), ("$defs", "approval"), ("$defs", "behaviour_difference"),
                     ("$defs", "behaviour_difference", "properties", "parameters", "items"),
                     ("$defs", "extra", "properties", "rated_as"), ("properties", "obligations", "items"),
                     ("$defs", "premise", "oneOf", 2)):
            s = copy.deepcopy(self.schema)
            node = s
            for k in path:
                node = node[k]
            node.pop("additionalProperties")
            r = self.check_with(s)
            self.assertEqual(r.status, "FAIL", path)
            self.assertIn("open object", r.detail)

    def test_an_open_definition_applied_in_place_fails_once_its_closing_parent_opens(self):
        s = copy.deepcopy(self.schema)
        s["$defs"]["condition"].pop("unevaluatedProperties")
        r = self.check_with(s)
        self.assertEqual(r.status, "FAIL")
        self.assertIn("#/$defs/assessment", r.detail)

    def test_condition_bound_outside_the_schema_fails(self):
        for m in (39, 960):
            r = self.check_with(MAX_CONDITIONS=m)
            self.assertEqual(r.status, "FAIL", m)
            self.assertIn("MAX_CONDITIONS", r.detail)

    def test_another_draft_fails(self):
        r = self.check_with(validator=Draft7Validator(self.schema))
        self.assertEqual(r.status, "FAIL")
        self.assertIn("Draft7Validator", r.detail)

    def test_the_prompt_showing_another_schema_fails(self):
        with mock.patch.object(spec_render, "schema_block", lambda t: "```json\n{}\n```"):
            r = self.doctor.spec_schema_consistent()
        self.assertEqual(r.status, "FAIL")
        self.assertIn("prompt shows", r.detail)

    def test_a_validator_of_another_schema_fails(self):
        s = copy.deepcopy(self.schema)
        s["properties"]["obligations"]["maxItems"] = 23
        with mock.patch.object(spec_checks, "_validator", lambda: Draft202012Validator(s)):
            r = self.doctor.spec_schema_consistent()
        self.assertEqual(r.status, "FAIL")
        self.assertIn("validator's schema object", r.detail)


if __name__ == "__main__":
    unittest.main()
