"""The amendment of a run's active stage: its code baseline replaced in place, at any point of the run, by
code that changes none of the run's semantic inputs.

- The stage record: `amend` rows only for the open stage, ids unique; the active stage read with its
  latest amendment's code baseline and effects and the list of amendments; a record extended by
  amendments only recognised as such.
- `stage amend` on a synthetic repository: a tool, gate or unclassified file taken only with the
  amendment digest over every changed code file approved, mid-iteration included; forbidden, scoring and prompt
  files, a semantic input or the run version changed, uncommitted code, no change, a transition in
  progress and a library owned elsewhere refused with nothing written; the same amendment run again
  reports its row, the same id with other arguments is refused; a later `stage enter` classifies
  against the amended code.
- The handoff (real export, verify and launch check): the amended code accepted, the code it replaced
  refused, a checkpoint exported before the amendment still the stage's but not for a transition.
- The launcher's `amend` on a run stopped inside an iteration, with its work uncommitted and the new
  launcher checked out by hand: the harness asked on the new code, a refusal putting back the code held
  before, one commit holding only the code paths and the stage record, pushed to a remote that lacked
  the run branch, a stop at every step continued, and `resume` anchored on the amendment commit."""
import json
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from harness import loop
from harness.store import jsonl, owner, paths, stages
from harness.tools import handoff, stage
from harness.phases import behaviour_review as br
from harness.store.state import stage_policy_refusal
from scripts.tests import fake_reviewer, s24_helpers, test_s24_d_launcher as staged_launcher, test_split_launcher as legacy
from scripts.tests.test_s24_a1_stage_pins import launch as launch_of, open_row as pin_row, options_semantic, write_stages
from scripts.tests.test_s24_a2_stage import fake_export, git, tree_bytes, world
from scripts.tests.test_split_handoff import Pinning


def amend_row(sid, aid, code, effects=None, commit=None):
    return {"event": "amend", "stage_id": sid, "amendment_id": aid, "code_baseline": {"source_commit": commit or f"c-{aid}", "code": code},
            "effects": effects if effects is not None else {"gate": aid}, "changed_files": [], "approved": None, "amended_at": "x"}


CODE = {"files": {"a.py": "1"}, "digest": "d1"}


class Record(unittest.TestCase):
    """The `amend` row in the stage record and the active stage it folds."""

    def rd(self):
        t = tempfile.TemporaryDirectory()
        self.addCleanup(t.cleanup)
        return Path(t.name)

    def write(self, rd, *rows):
        (rd / stages.STAGES_FILE).write_text("".join(json.dumps(r) + "\n" for r in rows))

    def g0(self, **over):
        return {"event": "open", "stage_id": "G0", "stage_kind": "generation", "previous_stage_id": None, "transition_id": "t0",
                "code_baseline": {"source_commit": "c0", "code": {"files": {"a.py": "0"}, "digest": "d0"}}, "effects": {"gate": "g0"}, **over}

    def test_the_active_stage_holds_its_latest_amendment(self):
        rd = self.rd()
        a1, a2 = amend_row("G0", "a1", CODE), amend_row("G0", "a2", {"files": {"a.py": "2"}, "digest": "d2"})
        self.write(rd, self.g0())
        self.assertNotIn("amendments", stages.active_stage(rd))                    # an unamended stage is its row as written
        self.write(rd, self.g0(), a1, a2)
        st = stages.active_stage(rd)
        self.assertEqual((st["code_baseline"], st["effects"], st["amendments"]), (a2["code_baseline"], a2["effects"], [a1, a2]))
        self.assertEqual((st["stage_id"], st["transition_id"]), ("G0", "t0"))
        g1 = self.g0(stage_id="G1", previous_stage_id="G0", transition_id="t1")
        self.write(rd, self.g0(), a1, {"event": "close", "stage_id": "G0", "transition_id": "t1"}, g1)
        self.assertEqual(stages.active_stage(rd), g1)                              # a closed stage's amendments end with it

    def test_an_amendment_names_the_open_stage_once(self):
        close = {"event": "close", "stage_id": "G0", "transition_id": "t1"}
        for name, rows in (("before any stage", [amend_row("G0", "a1", CODE), self.g0()]),
                           ("of another stage", [self.g0(), amend_row("G9", "a1", CODE)]),
                           ("between a close and an open", [self.g0(), close, amend_row("G0", "a1", CODE)]),
                           ("repeated id", [self.g0(), amend_row("G0", "a1", CODE), amend_row("G0", "a1", CODE)]),
                           ("no code", [self.g0(), {**amend_row("G0", "a1", CODE), "code_baseline": {"source_commit": "c"}}]),
                           ("no effects", [self.g0(), {**amend_row("G0", "a1", CODE), "effects": None}])):
            with self.subTest(name):
                rd = self.rd()
                self.write(rd, *rows)
                with self.assertRaises(jsonl.DataIntegrityError):
                    stages.read_stages(rd)

    def test_a_record_extended_by_amendments_only(self):
        rd = self.rd()
        self.write(rd, self.g0())
        was = stages.stages_sha256(rd)
        self.assertFalse(stages.amended_since(rd, was))                            # the same record: nothing amended
        self.write(rd, self.g0(), amend_row("G0", "a1", CODE))
        self.assertTrue(stages.amended_since(rd, was))
        self.assertFalse(stages.amended_since(rd, "0" * 64))
        self.write(rd, self.g0(), {"event": "close", "stage_id": "G0", "transition_id": "t1"},
                   self.g0(stage_id="G1", previous_stage_id="G0", transition_id="t1"), amend_row("G1", "a1", CODE))
        self.assertFalse(stages.amended_since(rd, was))                            # a transition in between


# -- stage amend ---------------------------------------------------------------------------------------

class Amend(unittest.TestCase):

    def mid_iteration(self, w):
        snap = json.loads((w.rd / "state.json").read_text())
        (w.rd / "state.json").write_text(json.dumps({**snap, "iteration": 2, "prog": {"stage": "integrate"}}))

    def refused(self, w, words, *args, **kw):
        before = tree_bytes(w.root)
        with self.assertRaises(SystemExit) as e:
            stage.amend("r", *args, **kw)
        for x in [words] if isinstance(words, str) else words:
            self.assertIn(x, str(e.exception))
        self.assertIn("nothing was written", str(e.exception))
        self.assertEqual(tree_bytes(w.root), before)
        return str(e.exception)

    def head(self, w):
        return git(w.root, "rev-parse", "HEAD")

    def digest(self, w):
        """The amendment digest of every code file that differs between the active stage's baseline and the tree."""
        was, now = stages.active_stage(w.rd)["code_baseline"]["code"]["files"], handoff.code_digest()["files"]
        rows = sorted([p, was.get(p), now.get(p)] for p in set(was) | set(now) if was.get(p) != now.get(p))
        import hashlib
        want = hashlib.sha256(json.dumps(rows).encode()).hexdigest()
        self.assertEqual(stage.amendment_digest([{"path": r[0], "class": "any"} for r in rows], was, now), want)
        return want

    def test_a_tool_file_is_taken_approved_inside_an_iteration_and_the_same_amendment_reports_its_row(self):
        with world() as w:
            self.mid_iteration(w)
            w.change("scripts/run-generation.sh")
            head, want = self.head(w), self.digest(w)
            self.refused(w, ["needs the operator's approval", f"--approved {want}", "scripts/run-generation.sh (tool"], "a1", head)
            row = stage.amend("r", "a1", head, approved=want)
            self.assertEqual((row["stage_id"], row["approved"]), ("G0", want))
            self.assertEqual(row["changed_files"], [{"path": "scripts/run-generation.sh", "class": "tool"}])
            self.assertEqual(row["code_baseline"], {"source_commit": head, "code": handoff.code_digest()})
            self.assertEqual(row["effects"], stage.effects_at(paths.REPO, loop.semantic_inputs(stage._options("r"))))
            st = stages.active_stage(w.rd)
            self.assertEqual((st["code_baseline"], st["amendments"]), (row["code_baseline"], [row]))
            self.assertEqual([r["event"] for r in stages.read_stages(w.rd)], ["open", "amend"])
            before = tree_bytes(w.root)
            self.assertEqual(stage.amend("r", "a1", head, approved=want), row)     # run again: reported, nothing written
            self.assertEqual(tree_bytes(w.root), before)
            self.refused(w, "recorded with other arguments", "a1", head)
            w.change("scripts/run-generation.sh", "# again\n")
            self.refused(w, "recorded with other arguments", "a1", self.head(w), approved=want)
            self.refused(w, "is not its code", "a1", head, approved=want)           # the same arguments on other code
            self.assertEqual(stage.amend("r", "a2", self.head(w), approved=self.digest(w))["code_baseline"]["source_commit"],
                             self.head(w))
            self.assertEqual([a["amendment_id"] for a in stages.active_stage(w.rd)["amendments"]], ["a1", "a2"])

    def test_a_gate_or_unclassified_file_needs_the_amendment_digest(self):
        for rel, cls in (("harness/loop.py", "unclassified"), ("harness/checks/gate.py", "gate")):
            with self.subTest(rel), world() as w:
                old = handoff.code_digest()["files"][rel]
                w.change(rel)
                new = handoff.code_digest()["files"][rel]
                want = stage.amendment_digest([{"path": rel, "class": cls}], {rel: old}, {rel: new})
                import hashlib
                self.assertEqual(want, hashlib.sha256(json.dumps([[rel, old, new]]).encode()).hexdigest())
                msg = self.refused(w, ["needs the operator's approval", f"--approved {want}", rel, cls], "a1", self.head(w))
                self.assertIn(old[:12], msg)
                self.refused(w, ["is not the digest of this amendment", want], "a1", self.head(w), approved="0" * 64)
                row = stage.amend("r", "a1", self.head(w), approved=want)
                self.assertEqual((row["approved"], row["changed_files"]), (want, [{"path": rel, "class": cls}]))

    def test_the_digest_covers_every_changed_file(self):
        with world() as w:
            w.change("scripts/run-generation.sh")
            w.change("harness/loop.py")
            want = self.digest(w)
            msg = self.refused(w, "is not the digest of this amendment", "a1", self.head(w), approved="abc")
            self.assertIn("scripts/run-generation.sh (tool", msg); self.assertIn("harness/loop.py (unclassified", msg)
            only_loop = stage.amendment_digest([{"path": "harness/loop.py", "class": "unclassified"}],
                                               stages.active_stage(w.rd)["code_baseline"]["code"]["files"], handoff.code_digest()["files"])
            self.refused(w, "is not the digest of this amendment", "a1", self.head(w), approved=only_loop)   # the tool file is approved too
            row = stage.amend("r", "a1", self.head(w), approved=want)
            self.assertEqual(row["changed_files"], [{"path": "harness/loop.py", "class": "unclassified"},
                                                    {"path": "scripts/run-generation.sh", "class": "tool"}])

    def test_files_no_amendment_takes_are_refused_even_approved(self):
        for rel, cls in (("harness/phases/review.py", "forbidden"), ("recorded/scoring.py", "scoring"),
                         ("prompts/plan.md", "generated_text"), ("ontology/ATOMS.md", "forbidden")):
            with self.subTest(rel), world() as w:
                w.change(rel)
                code = handoff.code_digest()["files"]
                g0 = stages.active_stage(w.rd)["code_baseline"]["code"]["files"]
                digest = stage.amendment_digest([{"path": rel, "class": cls}], g0, code)
                self.refused(w, ["an amendment may not change", f"{rel} ({cls})"], "a1", self.head(w), approved=digest)

    def test_a_semantic_input_or_the_run_version_changed_is_refused(self):
        with world() as w:
            w.change("scripts/run-generation.sh")
            (w.root / "laws.jsonl").write_text('{"id": "L"}\n')                      # the corpus: no code file, still an input
            self.refused(w, "semantic inputs differ from the stage's (corpus)", "a1", self.head(w))
            (w.root / "laws.jsonl").write_text("")
            with mock.patch.object(loop, "RUN_VERSION", 99):
                self.refused(w, "semantic inputs differ from the stage's (run_version)", "a1", self.head(w))

    def test_other_refusals(self):
        with world() as w:
            self.refused(w, "nothing to amend", "a1", self.head(w))
            w.change("scripts/run-generation.sh", commit=False)
            self.refused(w, "differs from the baseline commit", "a1", self.head(w))
            git(w.root, "commit", "-q", "-am", "code")
            (w.rd / stages.TRANSITION_FILE).write_text(json.dumps({"transition_id": "t9", "status": "applied"}))
            self.refused(w, "stopped at `applied`", "a1", self.head(w))
            (w.rd / stages.TRANSITION_FILE).unlink()
            with mock.patch.object(owner, "acquire_for_command", side_effect=SystemExit("another process owns the library")):
                with self.assertRaisesRegex(SystemExit, "another process owns the library"):
                    stage.amend("r", "a1", self.head(w))
            self.assertEqual([r["event"] for r in stages.read_stages(w.rd)], ["open"])

    def test_the_library_is_taken_as_a_command_and_refused_while_any_transition_is_unfinished(self):
        with world() as w:
            w.change("scripts/run-generation.sh")
            other = paths.run_dir("other")
            other.mkdir(parents=True)
            (other / stages.TRANSITION_FILE).write_text(json.dumps({"transition_id": "t9", "status": "committed"}))
            with s24_helpers.real_ownership():
                with self.assertRaisesRegex(SystemExit, "run `other`"):
                    stage.amend("r", "a1", self.head(w))
            self.assertEqual([r["event"] for r in stages.read_stages(w.rd)], ["open"])

    def test_a_later_transition_classifies_against_the_amended_code(self):
        with world() as w:
            w.change("harness/loop.py")
            stage.amend("r", "a1", self.head(w), approved=self.digest(w))
            w.change("scripts/run-generation.sh")
            with self.assertRaisesRegex(SystemExit, "export the run first"):        # its last export holds the record before the amendment
                stage.enter("r", "generation", "G0", "t1", source_commit=self.head(w))
            fake_export("r")
            rec = stage.enter("r", "generation", "G0", "t1", source_commit=self.head(w))
            self.assertEqual(rec["status"], "exported")
            g1 = stages.active_stage(w.rd)
            self.assertEqual(g1["changed_files"], [{"path": "scripts/run-generation.sh", "class": "tool"}])   # not harness/loop.py
            self.assertNotIn("amendments", g1)
            self.assertEqual([r["event"] for r in stages.read_stages(w.rd)], ["open", "amend", "close", "open"])

    def test_show_lists_amendments(self):
        with world() as w:
            w.change("scripts/run-generation.sh")
            want = self.digest(w)
            stage.amend("r", "a1", self.head(w), approved=want)
            with mock.patch("builtins.print") as p:
                stage.show("r")
            out = "\n".join(str(c.args[0]) for c in p.call_args_list)
            self.assertIn(f"amend  G0   a1  baseline {self.head(w)}  changed 1 file(s)  approved {want}", out)

    def test_the_command_line(self):
        got = []
        with mock.patch.object(stage, "amend", lambda *a: got.append(a)):
            self.assertEqual(stage.main(["amend", "r", "--amendment", "a1", "--source_commit", "c"]), 0)
            self.assertEqual(stage.main(["amend", "r", "--amendment", "a1", "--source-commit", "c", "--approved", "d"]), 0)
        self.assertEqual(got, [("r", "a1", "c", None), ("r", "a1", "c", "d")])


class AmendInLabels(unittest.TestCase):
    """A run with the S line's stage record (G0 strict and no reviewer, R0 entered with the reviewer fixed and
    the coverage moved to bounded, L0 labels) amended inside its labels stage: the earlier rows stay byte for
    byte, the row records the operator's approval of every file's old and new sha256, the stage keeps its
    policy and migration, the run's saved options (still naming strict) pass, and a reviewer file is never
    taken: outside a first review entry it is in its own class, never `first_review`."""

    BASIS = "operator decision: strict retired, bounded the only policy"

    def setUp(self):
        fake_reviewer.install()
        self.addCleanup(fake_reviewer.install)

    def labels_record(self, w):
        o = json.loads((w.rd / "options.json").read_text())
        (w.rd / "options.json").write_text(json.dumps({**o, "label_repair": True, "review_coverage": "strict"}))
        g0 = dict(w.g0)
        strict = {"label_repair": True, "dependency": "build_usable_v1", "review": "required",
                  "review_config": br.config_of({"review_coverage": "strict"})}
        fixed = br.migrate_coverage(br.fix_reviewer(strict["review_config"], fake_reviewer.NAME, model=None), self.BASIS)
        moved = {**strict, "review_config": fixed}
        r0 = {**g0, "stage_id": "R0", "stage_kind": "review", "launch_kinds": list(stages.LAUNCH_KINDS["review"]),
              "previous_stage_id": "G0", "transition_id": "t-R0", "acceptance_policy": moved}
        l0 = {**g0, "stage_id": "L0", "stage_kind": "labels", "launch_kinds": list(stages.LAUNCH_KINDS["labels"]),
              "previous_stage_id": "R0", "transition_id": "t-L0", "acceptance_policy": moved}
        rows = [{**g0, "acceptance_policy": strict}, {"event": "close", "stage_id": "G0", "transition_id": "t-R0"}, r0,
                {"event": "close", "stage_id": "R0", "transition_id": "t-L0"}, l0]
        write_stages(w.rd, *rows)
        fake_export("r")
        self.assertEqual([r["stage_id"] for r in stages.read_stages(w.rd)], ["G0", "G0", "R0", "R0", "L0"])
        return l0

    def test_the_earlier_rows_stay_byte_for_byte_and_the_row_records_the_approval(self):
        with world() as w:
            l0 = self.labels_record(w)
            before = (w.rd / stages.STAGES_FILE).read_bytes()
            w.change("harness/phases/label_repair.py")                                # a reviewer-wiring file: unclassified here
            w.change("scripts/run-generation.sh")
            old, new = l0["code_baseline"]["code"], handoff.code_digest()
            head = git(w.root, "rev-parse", "HEAD")
            want = stage.amendment_digest([{"path": p, "class": "any"} for p in ("harness/phases/label_repair.py",
                                                                                 "scripts/run-generation.sh")], old["files"], new["files"])
            msg = Amend.refused(self, w, ["needs the operator's approval", f"--approved {want}",
                                          "harness/phases/label_repair.py (unclassified", "scripts/run-generation.sh (tool"], "a1", head)
            self.assertNotIn("first_review", msg)
            row = stage.amend("r", "a1", head, approved=want)
            after = (w.rd / stages.STAGES_FILE).read_bytes()
            self.assertTrue(after.startswith(before))                                 # G0, R0 and L0 as they were written
            self.assertEqual(after[len(before):].decode(), json.dumps(row, ensure_ascii=False) + "\n")   # one row appended
            self.assertEqual([r["event"] for r in stages.read_stages(w.rd)], ["open", "close", "open", "close", "open", "amend"])
            # the record alone shows the old and new code and the operator's approval of every changed file
            rows = stages.read_stages(w.rd)
            was_code, now_code = rows[4]["code_baseline"]["code"], rows[5]["code_baseline"]["code"]
            self.assertEqual((was_code, now_code), (old, new))
            self.assertNotEqual(was_code["digest"], now_code["digest"])
            self.assertEqual(rows[5]["approved"], stage.amendment_digest(rows[5]["changed_files"], was_code["files"], now_code["files"]))
            self.assertEqual(rows[5]["changed_files"], [{"path": "harness/phases/label_repair.py", "class": "unclassified"},
                                                        {"path": "scripts/run-generation.sh", "class": "tool"}])
            self.assertEqual((rows[5]["stage_id"], rows[5]["code_baseline"]["source_commit"]), ("L0", head))
            active = stages.active_stage(w.rd)
            self.assertEqual({k: v for k, v in active.items() if k not in ("code_baseline", "effects", "amendments")},
                             {k: v for k, v in l0.items() if k not in ("code_baseline", "effects")})
            self.assertEqual(active["acceptance_policy"]["review_config"]["coverage_migration"]["from"], "strict")
            self.assertIsNone(stage_policy_refusal(active, handoff._options("r")))     # the saved options still name strict

    def test_a_reviewer_file_is_never_taken(self):
        for rel in ("harness/phases/review_spec.py", "harness/phases/spec_render.py", "harness/phases/behaviour_review.py",
                    "harness/phases/review_schemas/review_spec.schema.json", "prompts/review_spec.md"):
            with self.subTest(rel), world() as w:
                l0 = self.labels_record(w)
                w.change(rel)
                was, now = l0["code_baseline"]["code"]["files"], handoff.code_digest()["files"]
                digest = stage.amendment_digest([{"path": rel, "class": "forbidden"}], was, now)
                Amend.refused(self, w, ["an amendment may not change", f"{rel} (forbidden)"], "a1", git(w.root, "rev-parse", "HEAD"),
                              approved=digest)


# -- the handoff on the amended code -------------------------------------------------------------------

class Pins(unittest.TestCase):
    repo = Pinning.repo

    def amend_by_hand(self, rd, rel, root):
        f = root / rel
        f.write_text(f.read_text() + "# amended\n")
        g0 = stages.active_stage(rd)
        row = amend_row("G0", "a1", handoff.code_digest(), effects=g0["effects"], commit="commit-a1")
        (rd / stages.STAGES_FILE).write_text((rd / stages.STAGES_FILE).read_text() + json.dumps(row) + "\n")
        return f

    def test_the_amended_code_is_accepted_and_the_code_it_replaced_refused(self):
        with self.repo() as (root, rd):
            write_stages(rd, pin_row("G0", handoff.code_digest(), options_semantic(rd), effects={"gate": "g"}))
            first = handoff.export("r")
            f = self.amend_by_hand(rd, "harness/phases/label_repair.py", root)
            self.assertEqual(handoff.verify("r"), ([], []))                         # the export before the amendment is still the stage's
            refusals, _w = handoff.verify("r", for_transition=True)                 # but not the checkpoint a transition snapshots
            self.assertTrue(any("another stage record" in r for r in refusals), refusals)
            handoff.check_on_launch(launch_of(rd))
            m = handoff.export("r")
            self.assertEqual((m["baseline"], m["stages_sha256"]), (stages.active_stage(rd)["code_baseline"], stages.stages_sha256(rd)))
            self.assertNotEqual(m["baseline"], first["baseline"])
            self.assertEqual(handoff.verify("r"), ([], []))
            f.write_text(f.read_text().replace("# amended\n", ""))                 # back on the code the amendment replaced
            refusals, _w = handoff.verify("r", artifacts=False)
            self.assertTrue(any("active stage `G0`" in r and "label_repair.py" in r for r in refusals), refusals)
            with self.assertRaisesRegex(SystemExit, "baseline of its active stage `G0`"):
                handoff.export("r")
            with self.assertRaisesRegex(SystemExit, "cannot continue here"):
                handoff.check_on_launch(launch_of(rd))

    def test_a_record_changed_otherwise_is_still_refused(self):
        with self.repo() as (root, rd):
            write_stages(rd, pin_row("G0", handoff.code_digest(), options_semantic(rd), effects={"gate": "g"}))
            handoff.export("r")
            self.amend_by_hand(rd, "harness/phases/label_repair.py", root)
            rows = (rd / stages.STAGES_FILE).read_text().splitlines()
            g0 = json.loads(rows[0]); g0["opened_at"] = "edited"
            (rd / stages.STAGES_FILE).write_text("\n".join([json.dumps(g0), rows[1]]) + "\n")
            refusals, _w = handoff.verify("r")
            self.assertTrue(any("another stage record" in r for r in refusals), refusals)

    def test_a_run_never_exported_is_held_to_the_amended_code(self):
        with self.repo() as (root, rd):
            write_stages(rd, pin_row("G0", handoff.code_digest(), options_semantic(rd), effects={"gate": "g"}))
            handoff.check_on_launch(launch_of(rd))
            f = self.amend_by_hand(rd, "harness/phases/label_repair.py", root)
            handoff.check_on_launch(launch_of(rd))
            f.write_text(f.read_text().replace("# amended\n", ""))
            with self.assertRaisesRegex(SystemExit, "baseline of its active stage `G0`"):
                handoff.check_on_launch(launch_of(rd))


# -- the launcher's amend ------------------------------------------------------------------------------

AMEND_PART = r'''
if a[:2] == ["stage", "amend"]:
    from harness.store import stages
    from harness.tools.handoff import code_digest
    run = a[2]; rd = Path("results") / run
    aid, src, appr = opt("--amendment"), opt("--source_commit"), opt("--approved")
    ctl = json.loads(os.environ.get("FAKE_AMEND") or "{}")
    with open(os.environ["FAKE_LOG"] + ".amend", "a") as f:
        f.write(json.dumps({"argv": a, "probe": Path("harness/probe.py").read_text()}) + "\n")
    if ctl.get("at") == "start" and ctl.get("kill"):
        os.kill(os.getppid(), 9)
    rows = stages.read_stages(rd)
    same = [r for r in rows if r.get("event") == "amend" and r.get("amendment_id") == aid]
    if same:
        sys.exit(0 if (same[0]["code_baseline"]["source_commit"], same[0]["approved"]) == (src, appr) else 1)
    if appr != "digest-ok":
        print("[stage] stage amend refused: the change needs the operator's approval: give --approved digest-ok"); sys.exit(1)
    row = {"event": "amend", "stage_id": stages.active_stage(rd)["stage_id"], "amendment_id": aid,
           "code_baseline": {"source_commit": src, "code": code_digest()}, "effects": {}, "changed_files": [], "approved": appr,
           "amended_at": "x"}
    (rd / "stages.jsonl").write_text((rd / "stages.jsonl").read_text() + json.dumps(row) + "\n")
    if ctl.get("at") == "written":
        if ctl.get("kill"):
            os.kill(os.getppid(), 9)
        sys.exit(1)
    sys.exit(0)
'''
AMEND_MAIN = staged_launcher.STAGED_MAIN.rstrip()[:-len("sys.exit(2)")] + AMEND_PART + "sys.exit(2)\n"
STOP = {"status": "infrastructure_failure", "stage": "integrate",
        "files": {"library/TrafficSpec/Rules/X/X_1.lean": "-- the iteration's edit\n", "results/t1/iter-002/work.txt": "uncommitted\n"}}
P = "pipeline/agent/"
lgit = legacy.git


class LauncherAmend(unittest.TestCase):
    setUp_staged = staged_launcher.Staged.setUp
    launch, loops, py, head = legacy.Launcher.launch, legacy.Launcher.loops, staged_launcher.Staged.py, staged_launcher.Staged.head
    setUp_base, adopt, show, make_base = (legacy.Launcher.setUp, staged_launcher.Staged.adopt, staged_launcher.Staged.show,
                                          staged_launcher.Staged.make_base)

    def setUp(self):
        with mock.patch.object(staged_launcher, "STAGED_MAIN", AMEND_MAIN):
            self.setUp_staged()
        self.amend_base = self.make_amend_base()
        out = self.launch("resume", [STOP])                                          # the run stops inside its iteration 2
        self.assertEqual(out.returncode, 5, out.stdout + out.stderr)
        lgit(self.work, "push", "-q", "origin", "--delete", "runs/t1")              # its branch is not on the remote

    def make_amend_base(self):
        """The fixed code: a harness module changed, one deleted and one added, and the launcher changed; beside
        them a non-code file and a run artifact, which never travel."""
        wt = self.t / "ab"
        lgit(self.work, "worktree", "add", "-q", "--detach", str(wt), self.base)
        a = wt / "pipeline" / "agent"
        (a / "harness" / "probe.py").write_text("v2\n")
        (a / "harness" / "old.py").unlink()
        (a / "harness" / "new_mod.py").write_text("new\n")
        (a / "scripts" / "run-generation.sh").write_text((a / "scripts" / "run-generation.sh").read_text() + "# the new launcher\n")
        (a / "NOTES.txt").write_text("not code v2\n")
        (a / "library" / "TrafficSpec" / "Rules" / "X").mkdir(parents=True, exist_ok=True)
        (a / "library" / "TrafficSpec" / "Rules" / "X" / "X_1.lean").write_text("-- development's rule\n")
        lgit(wt, "add", "-A"); lgit(wt, "commit", "-q", "-m", "the fix")
        sha = lgit(wt, "rev-parse", "HEAD").stdout.strip()
        lgit(self.work, "worktree", "remove", "--force", str(wt))
        return sha

    def bootstrap(self):
        lgit(self.work, "checkout", self.amend_base, "--", P + "scripts/run-generation.sh")

    def amend(self, **env):
        return self.launch("amend", [], **{"NEW_BASE": self.amend_base, "AMENDMENT": "a1", **env})

    def calls(self):
        f = Path(str(self.log) + ".amend")
        return [json.loads(x) for x in f.read_text().splitlines()] if f.exists() else []

    def assert_amended(self):
        """One amendment commit on the remote run branch, holding the code paths and the stage record only; the
        iteration's work still uncommitted beside it."""
        subjects = lgit(self.remote, "log", "--format=%H %P|%s", "runs/t1").stdout.splitlines()
        hits = [s for s in subjects if s.split("|", 1)[1] == f"stage G0 amended: baseline {self.amend_base}"]
        self.assertEqual(len(hits), 1, subjects)
        c, *parents = hits[0].split("|")[0].split()
        self.assertEqual(len(parents), 1)
        self.assertEqual(subjects[0].split("|")[0].split()[0], c)
        self.assertIn("Code-Amendment: a1", lgit(self.remote, "log", "-1", "--format=%B", c).stdout.splitlines())
        changed = set(lgit(self.remote, "show", "--format=", "--name-only", c).stdout.split())
        self.assertEqual(changed, {P + "harness/probe.py", P + "harness/old.py", P + "harness/new_mod.py", P + "scripts/run-generation.sh",
                                   P + "results/t1/stages.jsonl"})
        self.assertEqual(self.show(P + "NOTES.txt", c), "not code v1\n")
        self.assertEqual(self.show(P + "library/TrafficSpec/Rules/X/X_1.lean", c), "-- the run's rule\n")
        rows = [json.loads(x) for x in self.show(P + "results/t1/stages.jsonl", c).splitlines()]
        self.assertEqual([(r["event"], r.get("amendment_id")) for r in rows], [("open", None), ("amend", "a1")])
        self.assertEqual((self.agent / "library/TrafficSpec/Rules/X/X_1.lean").read_text(), "-- the iteration's edit\n")
        self.assertEqual((self.agent / "results/t1/iter-002/work.txt").read_text(), "uncommitted\n")
        self.assertEqual(json.loads((self.agent / "results/t1/state.json").read_text())["prog"]["stage"], "integrate")
        left = {x[3:] for x in lgit(self.work, "status", "--porcelain", "--untracked-files=no").stdout.splitlines()}
        self.assertIn(P + "library/TrafficSpec/Rules/X/X_1.lean", left)                           # the iteration's tracked work, uncommitted
        self.assertTrue(all(x.startswith((P + "results/t1/", P + "library/TrafficSpec/Rules/")) for x in left), left)
        self.assertTrue({x["probe"] for x in self.calls()} <= {"v2\n"})              # the harness was asked on the new code
        self.assertEqual(self.head(), lgit(self.remote, "rev-parse", "runs/t1").stdout.strip())
        return c

    def test_the_bootstrap_on_a_run_stopped_inside_an_iteration(self):
        self.bootstrap()
        out = self.amend()                                                          # refused: the approval is missing
        self.assertEqual(out.returncode, 2, out.stdout + out.stderr)
        self.assertIn("give --approved digest-ok", out.stderr)
        self.assertIn("the code this checkout held before is restored", out.stderr)
        self.assertEqual((self.agent / "harness" / "probe.py").read_text(), "v1\n")
        self.assertTrue((self.agent / "harness" / "old.py").exists())
        self.assertFalse((self.agent / "harness" / "new_mod.py").exists())
        self.assertEqual(lgit(self.work, "show", f"{self.amend_base}:{P}scripts/run-generation.sh").stdout,   # the hand-checked-out launcher stays
                         (self.agent / "scripts" / "run-generation.sh").read_text())
        self.assertEqual((self.agent / "library/TrafficSpec/Rules/X/X_1.lean").read_text(), "-- the iteration's edit\n")
        self.assertEqual(lgit(self.remote, "ls-remote", "--heads", str(self.remote), "runs/t1").stdout, "")
        out = self.amend(CODE_CHANGE_APPROVED="digest-ok")
        self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
        c = self.assert_amended()
        argv = self.calls()[-1]["argv"]
        self.assertEqual(argv, ["stage", "amend", "t1", "--amendment", "a1", "--source_commit", self.amend_base, "--approved", "digest-ok"])
        from harness.tools import stage as real_stage
        got = []
        with mock.patch.object(real_stage, "amend", lambda *a: got.append(a)):
            self.assertEqual(real_stage.main(argv[1:]), 0)
        self.assertEqual(got, [("t1", "a1", self.amend_base, "digest-ok")])
        again = self.amend(CODE_CHANGE_APPROVED="digest-ok")                          # done already: nothing new
        self.assertEqual(again.returncode, 0, again.stdout + again.stderr)
        self.assertEqual(self.assert_amended(), c)
        self.assertEqual(len(self.calls()), 2)

    def test_resume_is_anchored_on_the_amendment_commit(self):
        base_tree = lgit(self.work, "rev-parse", f"{self.base}^{{tree}}").stdout.strip()
        dev = lgit(self.work, "commit-tree", "-p", self.base, "-m", "development", base_tree).stdout.strip()
        lgit(self.work, "merge", "-q", "--no-ff", "-m", "merge development into the run", dev)
        lgit(self.work, "push", "-q", "origin", "HEAD:refs/heads/runs/t1")
        out = self.launch("resume", [{"status": "awaiting_labels"}])                  # the first stage's baseline rule refuses it
        self.assertEqual(out.returncode, 2, out.stdout + out.stderr)
        self.assertIn(f"merge commit after its baseline {self.base}", out.stderr)
        self.bootstrap()
        out = self.amend(CODE_CHANGE_APPROVED="digest-ok")
        self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
        c = self.assert_amended()
        anchor = subprocess.run(["bash", "-c", 'source <(sed -n "/^stage_check() {/,/^}/p" scripts/run-generation.sh); '
                                 'RUN_DIR=results/t1; PYTHON=$0; stage_check resume generation', os.sys.executable],
                                cwd=self.agent, capture_output=True, text=True,
                                env={**os.environ, "PYTHONPATH": str(self.work / "pipeline" / "ontology_provenance")})
        self.assertEqual((anchor.returncode, anchor.stdout.strip()), (0, c), anchor.stderr)
        n = len(self.loops())
        out = self.launch("resume", [{"status": "awaiting_labels"}])
        self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
        self.assertEqual(len(self.loops()), n + 1)
        self.assertIn(P + "results/t1/iter-002/work.txt", set(lgit(self.remote, "ls-tree", "-r", "--name-only", "runs/t1").stdout.split()))

    def test_tracked_changes_other_than_run_files_or_the_new_code_are_refused(self):
        for rel, text in (("NOTES.txt", "edited\n"), ("harness/probe.py", "v3\n")):
            with self.subTest(rel):
                (self.agent / rel).write_text(text)
                out = self.amend(CODE_CHANGE_APPROVED="digest-ok")
                self.assertEqual(out.returncode, 2, out.stdout + out.stderr)
                self.assertIn("neither the run's checkpoint files nor code files already as in NEW_BASE", out.stderr)
                self.assertIn(P + rel, out.stderr)
                lgit(self.work, "checkout", "--", P + rel)
        with self.subTest("not the run branch"):
            lgit(self.work, "switch", "-q", "--detach")
            out = self.amend()
            self.assertEqual(out.returncode, 2); self.assertIn("runs on the checked-out run branch", out.stderr)
            lgit(self.work, "switch", "-q", "runs/t1")
        self.assertEqual(self.calls(), [])
        self.assertEqual((self.agent / "harness" / "probe.py").read_text(), "v1\n")

    def test_a_stop_at_every_step_is_continued_by_the_same_amend(self):
        for name, env, code in (("killed before the harness ran", {"FAKE_AMEND": json.dumps({"at": "start", "kill": True})}, None),
                                ("killed after the harness wrote the row", {"FAKE_AMEND": json.dumps({"at": "written", "kill": True})}, None),
                                ("commit not pushed", {"HOOK": "amended"}, 3)):
            with self.subTest(name):
                self.setUp()
                self.bootstrap()
                self.flag.write_text(env.pop("HOOK", ""))
                out = self.amend(CODE_CHANGE_APPROVED="digest-ok", **env)
                if code is None:
                    self.assertLess(out.returncode, 0, out.stdout + out.stderr)
                else:
                    self.assertEqual(out.returncode, code, out.stdout + out.stderr)
                self.flag.write_text("")
                out = self.amend(CODE_CHANGE_APPROVED="digest-ok")
                self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
                self.assert_amended()


if __name__ == "__main__":
    unittest.main()
