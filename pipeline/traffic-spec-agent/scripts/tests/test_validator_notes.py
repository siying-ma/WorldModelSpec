"""Development regression tests for the validator's notes for the operator (`validate_a.Outcome.notes`:
findings that return nothing): each reaches the iteration's operator lines once, naming the law and
the node, on an accepted or a returned record; the same note on the same version of the record in a
later iteration is not given again, and is given again once the record changed. The validator and
the sessions are stubbed; no model is called."""
import json
import tempfile
import unittest
from contextlib import ExitStack
from unittest import mock

from harness import loop
from harness.checks import validate_a
from harness.phases import validate as validate_phase
from harness.store import paths

from scripts.tests.test_records_and_scheduling import Stop, _iteration_world
from scripts.tests.test_review_routing import ONTO

NOTE = "N_1: composition on span s2 maps `x` (classes ['a']) onto the binder `y` of `M_1` (classes ['b']): for the operator's review"


class ValidatorNotes(unittest.TestCase):

    def iterate(self, run, opts, prog, led, cl, nl, law, outcomes):
        """One iteration from its plan to its committed validation, the validator answering `outcomes`
        through the real `run_validate` (which writes the iteration's `verdicts.jsonl`)."""
        def persist():
            if prog["stage"] == "validated":
                raise Stop()
        with mock.patch.object(validate_phase, "validate_a_for_run", return_value=([], [], outcomes, [])):
            try:
                loop._iteration(run, opts, prog, persist, led, cl, nl, None, {law.id: law}, [law], [], ONTO, [])
            except Stop:
                pass
        return [x for x in prog["to_user"] if "validator note" in x]

    def next_iteration(self, run, prog):
        """The run's next iteration at its `planned` stage, on the same plan."""
        run.iteration += 1
        fresh = loop.new_progress(run)
        fresh.update({k: prog[k] for k in ("repairs_applied", "repair_results", "plan_dir", "batch_laws", "registered",
                                           "aggregates_merged", "contexts_rechecked", "aggregates_prepared")}, stage="planned")
        return fresh

    def test_a_note_on_an_accepted_record_reaches_the_operator_once_and_is_not_repeated_unchanged(self):
        with tempfile.TemporaryDirectory() as t, ExitStack() as st:
            run, opts, prog, led, cl, nl, law, n, _bad = _iteration_world(t, st)
            lines = self.iterate(run, opts, prog, led, cl, nl, law, [validate_a.Outcome(n, "accept", notes=[NOTE, NOTE])])
            self.assertEqual(len(lines), 1, prog["to_user"])
            self.assertTrue(lines[0].startswith("`L` (N_1)") and lines[0].endswith(NOTE.removeprefix("N_1: ")), lines[0])
            self.assertNotIn(lines[0], prog["notes"])                 # the operator's, never the planner's feedback
            row = json.loads((paths.iter_dir(opts.run_id, 1) / "validate" / "verdicts.jsonl").read_text())
            self.assertEqual((row["notes"], row["record"]), ([NOTE, NOTE], loop.pin_digest(n.raw)))
            prog = self.next_iteration(run, prog)
            n.raw["planned_on"] = {"M_1": "pinned"}                     # what the harness writes onto a record is not a new version
            self.assertEqual(self.iterate(run, opts, prog, led, cl, nl, law, [validate_a.Outcome(n, "accept", notes=[NOTE])]), [])

    def test_a_note_on_a_returned_record_is_given_again_once_the_record_changed(self):
        with tempfile.TemporaryDirectory() as t, ExitStack() as st:
            run, opts, prog, led, cl, nl, law, n, _bad = _iteration_world(t, st)
            lines = self.iterate(run, opts, prog, led, cl, nl, law, [validate_a.Outcome(n, "return", ["N_1: scripted defect"], notes=[NOTE])])
            self.assertEqual(len(lines), 1, prog["to_user"])
            self.assertEqual(led.entries["L"].state, "returned")                 # the note changed no verdict
            self.assertFalse(any(NOTE in r for r in led.entries["L"].reasons))
            prog = self.next_iteration(run, prog)
            n.raw["compositions"] = [{"span": "s2", "as": "compliance", "rule": "M_1", "map": {"y": "x"}}]
            self.assertEqual(self.iterate(run, opts, prog, led, cl, nl, law, [validate_a.Outcome(n, "return", ["N_1: scripted defect"], notes=[NOTE])]),
                             lines)

    def test_no_note_gives_no_line(self):
        with tempfile.TemporaryDirectory() as t, ExitStack() as st:
            run, opts, prog, led, cl, nl, law, n, _bad = _iteration_world(t, st)
            self.assertEqual(self.iterate(run, opts, prog, led, cl, nl, law, [validate_a.Outcome(n, "accept")]), [])


if __name__ == "__main__":
    unittest.main()
