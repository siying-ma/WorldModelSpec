"""A staged subset run that copies its source at entry (`--copy_from`).

The source `S` is a real staged run of the scripted world of `test_recovery` (generation `G0`, stopped
at its checkpoint `awaiting_review`): L-20 has two nodes and the concept they share with L-22, L-21's
node composes L-20's first node, L-22 calls the concept, L-23 stands alone. The copy run `N` lists
L-23 (`scripts.subset_laws N S <corpus> L-23`) and is launched in its generation stage with
`--copy_from S`.

- The copied records are the source's committed records with only `copied_from` added (same record
  digest), and each copied rule, concept and witness file is byte for byte the one in the source's
  `frozen/snapshot/`, whether the library held it or entry wrote it (a fresh clone).
- The source's directory is never written (every file hashed before and after), and after entry the
  copy run resumes with the source's directory gone.
- No label state of the source is copied, nor a review state that points at no review row, nor its
  bookkeeping (a marker written into every such source file is found in no file of the copy run); a
  source acceptance enters as `planned`, its counters at zero, with `inherited` naming the source and
  its state, and is never counted.
- A copied law whose last review row is a judgment a review carries brings that row, the row it
  carries, their operations (renamed `copied:S:<id>`) and calls' files (under `copied_review/`, byte for
  byte) and its pointers, each marked `copied_from`; a listed law brings none. The copied evidence is no
  credential and not the run's own review (its first review entry may still fix the reviewer); the
  run's review carries it with no call where the law's input is unchanged and reviews the law afresh,
  from a slot of its own, where it changed or where the row was judged under another credential. A
  copied call's answer is read as kept, never recovered through the run's budget.
- Entry refuses, before anything beyond the subset files is written and without a session: a source
  not at a checkpoint, a source law with no complete plan that is not listed, a kept node that
  composes a listed law's node; each refusal names the cause and the `subset_laws` command.
- A concept the subset lists (`--concepts`) is not copied, with its files, fences and rulings, and is
  planned again by the listed laws that use it; entry refuses a listed concept that a kept node or a
  kept concept still reaches, or that is no accepted concept of the source, naming the subset that passes.
- A subset that lists no law copies every law and plans none.
- A copied node that fails today's gates in the generation stage (the gate changed, so no admission
  verdict is reused) makes its law join re-planning in that launch, uncharged, never held for the operator, its `inherited` moved to `inherited_history`.
- A source law dropped from the named corpus (`--drop`) is left out: none of its ledger entry, nodes
  or files is copied, nor a concept only dropped laws use; `replan.json` and `copy.json` record the
  drops. A dropped law the named corpus still holds, a source law it lacks that is not dropped, and a
  dropped id that is no source law stop `subset_laws`; a kept node composing a dropped law's node
  refuses the entry, naming the subset that passes.
- A source whose corpus file was revised since its stage was built is read at the stage's code
  baseline commit (the stage's own, else its handoff manifest's for the same stage and code); a
  commit the repository lacks, or none at all, stops `subset_laws`."""
import subprocess
import hashlib
import json
import shutil
import tempfile
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest import mock

from harness.phases import behaviour_review as br
from harness.phases import integrate, label_check
from harness.store import paths, stages
from harness.store.ledger import ConceptLedger, Ledger, NodeLedger
from harness.store.state import READABLE_RUN_VERSIONS, RUN_VERSION, Run, commit_state, record_digest
from harness.model import nodeid
from scripts import subset_laws
from scripts.tests import fake_reviewer
from scripts.tests.fake_reviewer import CLEAR, answer, finding
from scripts.tests.test_recovery import Fixture, World, concept, node

A, B, C, D = "L-20", "L-21", "L-22", "L-23"
OPT = dict(label_repair=True, max_iterations=3)
MARK = "SOURCE-REVIEW-LABEL-MARKER-7f3a"
#: The review and label files of a run (never copied) and its bookkeeping, each carrying the marker.
SOURCE_ONLY_FILES = ("review_evidence.jsonl", "training_data.json", "comparison_set.json", "source_check.json",
                     "usage.jsonl", "label_check/summary.json", "iter-002/review_operations.jsonl")


def world() -> World:
    w = World({A: "shall slow. shall stop.", B: "shall wait.", C: "shall keep right.", D: "shall signal."})
    w.plans = {A: [concept("drv.motion.slow", users=["L_20_o2", "L_22"]), node("L_20_o1", "shall slow. shall stop.", A),
                   node("L_20_o2", "shall slow. shall stop.", A, derived=["drv.motion.slow"])],
               B: [node("L_21", "shall wait.", B, compositions=["L_20_o1"])],
               C: [node("L_22", "shall keep right.", C, derived=["drv.motion.slow"])],
               D: [node("L_23", "shall signal.", D)]}
    return w


def tree(root) -> dict:
    """Every file under `root`, by relative path, with its sha256."""
    return {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(root.rglob("*")) if p.is_file()}


def source(f: Fixture, **over) -> dict:
    """Run `S` to its checkpoint; returns its committed snapshot."""
    statuses = f.drive(1, run_id="S", label_deferred=True, **over)
    assert statuses[-1] in ("awaiting_review", "incomplete"), statuses
    return json.loads((paths.run_dir("S") / "state.json").read_text())


def rewrite_source(st: dict) -> None:
    """Commit an edited snapshot of `S` as the loop would (snapshot, projections) and freeze it again,
    so `S` stays at a checkpoint."""
    rd = paths.run_dir("S")
    (rd / "state.json").write_text(json.dumps(st, ensure_ascii=False))
    (rd / "ledger.jsonl").write_text("".join(json.dumps(e) + "\n" for e in st["ledger"]))
    label_check.freeze(rd)


def with_review_and_labels(st: dict) -> dict:
    """`S` as a run past review and labels: L-22 accepted with charged counters, review and label
    states, and every review, label and bookkeeping file, each carrying the marker."""
    for e in st["ledger"]:
        if e["law"] == C:
            e.update(state="accepted", attempts=1, dependency_returns=1, repeats={"x": 1})
    st["label_states"] = {C: {"state": "accepted", "outcome": "aligned", "nodes": ["L_22"], "repairs": 0, "note": MARK}}
    st["review_states"] = {C: {"state": "spec_clear", "note": MARK}}
    rewrite_source(st)
    rd = paths.run_dir("S")
    for rel in SOURCE_ONLY_FILES:
        (rd / rel).parent.mkdir(parents=True, exist_ok=True)
        (rd / rel).write_text(json.dumps({"law": C, "note": MARK}) + "\n")
    return st


def copy_laws(f: Fixture, *listed: str, concepts=(), dropped=(), corpus=None):
    """`python -m scripts.subset_laws N S <corpus> <law>... [--concepts <id>...] [--drop <id>...]`: the copy
    run's subset files, from the fixture's corpus or `corpus`."""
    return subset_laws.subset_from("N", "S", corpus or f.root / "corpus" / "laws.jsonl", list(listed), list(concepts), list(dropped))


def revised(f: Fixture, *without: str, words: dict | None = None, name: str = "corpus2"):
    """A revision of the fixture's corpus under `name`: the laws `without` removed, the laws of `words`
    with those words; the definitions copied."""
    d = f.root / name
    d.mkdir(exist_ok=True)
    rows = [json.loads(l) for l in (f.root / "corpus" / "laws.jsonl").read_text().splitlines() if l.strip()]
    (d / "laws.jsonl").write_text("".join(json.dumps({**r, "text": (words or {}).get(r["id"], r["text"])}) + "\n"
                                          for r in rows if r["id"] not in without))
    (d / "definitions.jsonl").write_text((f.root / "corpus" / "definitions.jsonl").read_text())
    return d / "laws.jsonl"


def ids_of(laws) -> list[str]:
    return [json.loads(l)["id"] for l in laws.read_text().splitlines() if l.strip()]


def launch_copy(f: Fixture, laws, **over) -> list[str]:
    return f.drive(1, run_id="N", laws=laws, label_deferred=True, copy_from="S", **over)


def resume_copy(f: Fixture, laws, **over) -> list[str]:
    """A resume as `harness loop` makes it: every option not given is the run's saved one, its
    `copy_from` included."""
    return f.drive(1, run_id="N", laws=laws, label_deferred=True, copy_from="S", **over)


def copy_state() -> dict:
    return json.loads((paths.run_dir("N") / "state.json").read_text())


def files_of(ident: str) -> tuple[str, str]:
    if nodeid.is_concept_id(ident):
        return nodeid.concept_path(ident), nodeid.concept_witness_path(ident)
    return nodeid.rule_path(ident), nodeid.witness_path(ident)


COPIED_NODES = ["L_20_o1", "L_20_o2", "L_21", "L_22"]
COPIED_CONCEPTS = ["drv.motion.slow"]


class ByteIdenticalCopy(unittest.TestCase):

    def check_copy(self, f: Fixture, src: dict) -> None:
        st = copy_state()
        for kind, ids in (("accepted_nodes", COPIED_NODES), ("accepted_concepts", COPIED_CONCEPTS)):
            for i in ids:
                with self.subTest(record=i):
                    self.assertIn(i, st[kind])
                    rec = st[kind][i]
                    self.assertIn("copied_from", rec)
                    self.assertEqual({k: v for k, v in rec.items() if k != "copied_from"}, src[kind][i])   # the source's record, field for field
                    self.assertEqual(record_digest(rec), record_digest(src[kind][i]))
                    for rel in files_of(i):
                        committed = paths.run_dir("S") / "frozen" / "snapshot" / rel
                        self.assertEqual((paths.LIBRARY / rel).read_bytes(), committed.read_bytes(), rel)
        self.assertTrue((paths.run_dir("N") / "copy.json").exists())
        from harness.agents import session
        src_opts = json.loads((paths.run_dir("S") / "options.json").read_text())   # the source's names, recorded once at entry
        self.assertEqual(json.loads((paths.run_dir("N") / "copy.json").read_text())["source"]["models"], session.model_names(src_opts))

    def test_records_and_files_are_the_sources_committed_versions_and_the_source_is_untouched(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            src = source(f)
            laws = copy_laws(f, D)
            before = tree(paths.run_dir("S"))
            w.calls.clear()
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual(sorted({k for (kind, k, _it) in w.calls if kind == "plan"}), [D])   # only the listed law is planned
            self.check_copy(f, src)
            self.assertEqual(tree(paths.run_dir("S")), before)                       # the source's directory is never written
            g0 = json.loads((paths.run_dir("N") / "stages.jsonl").read_text().splitlines()[0])
            self.assertEqual((g0["stage_id"], g0["state_schema"], RUN_VERSION, sorted(READABLE_RUN_VERSIONS)), ("G0", 3, 3, [3]))
            # after entry nothing of the source is read: the run resumes with the source's directory gone
            away = f.tmp / "S-away"
            shutil.move(str(paths.run_dir("S")), str(away))
            try:
                self.assertEqual(resume_copy(f, laws), ["awaiting_review"])
            finally:
                shutil.move(str(away), str(paths.run_dir("S")))
            self.assertEqual(tree(paths.run_dir("S")), before)
            self.check_copy(f, src)

    def test_a_fresh_clone_gets_the_files_from_the_sources_frozen_snapshot(self):
        """The library holds none of the source's record files (a fresh clone with the source's run
        directory brought in): entry writes each from the source's `frozen/snapshot/`."""
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            src = source(f)
            for i in COPIED_NODES + COPIED_CONCEPTS:
                for rel in files_of(i):
                    (paths.LIBRARY / rel).unlink()
            laws = copy_laws(f, D)
            before = tree(paths.run_dir("S"))
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.check_copy(f, src)
            self.assertEqual(tree(paths.run_dir("S")), before)


class NoReviewOrLabelState(unittest.TestCase):

    def test_nothing_of_review_or_labels_is_copied_and_no_acceptance_counted(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            src = with_review_and_labels(source(f))
            laws = copy_laws(f, D)
            before = tree(paths.run_dir("S"))
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual(tree(paths.run_dir("S")), before)
            rd = paths.run_dir("N")
            carrying = sorted(p.relative_to(rd).as_posix() for p in rd.rglob("*") if p.is_file() and MARK in p.read_text(errors="replace"))
            self.assertEqual(carrying, [])                                          # no review, label or bookkeeping state of S
            st = copy_state()
            self.assertNotIn(C, st.get("label_states") or {})
            self.assertNotIn(C, st.get("review_states") or {})
            ledger = {e["law"]: e for e in st["ledger"]}
            self.assertEqual(sorted(ledger), [A, B, C, D])
            self.assertNotIn("accepted", {e["state"] for e in ledger.values()})       # no source acceptance counted
            src_ledger = {e["law"]: e for e in src["ledger"]}
            for law in (A, B, C):
                with self.subTest(law=law):
                    e = ledger[law]
                    self.assertEqual(e["state"], "planned")                          # accepted -> planned, planned -> planned
                    self.assertEqual(e["inherited"], {"from": "S", "source_state": src_ledger[law]["state"]})
                    self.assertEqual(e["nodes"], src_ledger[law]["nodes"])
                    self.assertEqual((e["attempts"], e["dependency_returns"], e["repeats"], e["scope_violations"],
                                      e["cost_failures"], e["core_panics"]), (0, 0, {}, {}, {}, []))
            self.assertEqual(ledger[C]["inherited"]["source_state"], "accepted")
            self.assertFalse(ledger[D].get("inherited"))                             # a listed law is no copy
            summary = json.loads((rd / "summary.json").read_text())
            self.assertNotIn(C, json.dumps(summary.get("accepted", [])))


class EmptySubset(unittest.TestCase):

    def test_a_subset_listing_no_law_copies_every_law_and_plans_nothing(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            src = source(f)
            laws = copy_laws(f)
            w.calls.clear()
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual([k for k in w.calls if k[0] == "plan"], [])               # no plan session
            ledger = {e["law"]: e for e in copy_state()["ledger"]}
            src_ledger = {e["law"]: e for e in src["ledger"]}
            self.assertEqual(sorted(ledger), [A, B, C, D])
            for law in (A, B, C, D):
                with self.subTest(law=law):
                    self.assertEqual((ledger[law]["state"], ledger[law]["nodes"]), ("planned", src_ledger[law]["nodes"]))
                    self.assertEqual(ledger[law]["inherited"]["from"], "S")
            from harness.tools import handoff
            self.assertEqual(copy_state()["prog"]["stage"], "done")                    # one iteration, committed
            self.assertEqual(handoff.checkpoint_problems("N", for_transition=True), [])     # the freeze included

    def test_the_freeze_writes_the_whole_registry_first(self):
        """A gate writes the generated registries for its own records; the freeze a launch ends with records
        them for the whole library (an empty subset's iteration codes nothing that would write them again)."""
        from harness import loop
        from harness.lean import index_sync
        from harness.phases import label_check
        calls = []
        with mock.patch.object(index_sync, "write_index", lambda **k: calls.append(("index", k))), \
                mock.patch.object(label_check, "freeze", lambda d: calls.append(("freeze", d.name))):
            loop._freeze("N")
        self.assertEqual(calls, [("index", {}), ("freeze", "N")])


class EntryRefusals(unittest.TestCase):

    def refused(self, f: Fixture, w: World, laws, *words: str) -> None:
        before_source = tree(paths.run_dir("S"))
        subset_files = tree(paths.run_dir("N"))
        w.calls.clear()
        with self.assertRaises(SystemExit) as e:
            launch_copy(f, laws)
        msg = str(e.exception)
        for x in words + ("subset_laws",):                    # names every cause, and the command that would pass
            self.assertIn(x, msg)
        self.assertEqual(tree(paths.run_dir("N")), subset_files)          # nothing beyond the subset files
        self.assertEqual(tree(paths.run_dir("S")), before_source)
        self.assertEqual(dict(w.calls), {})

    def test_a_source_not_at_a_checkpoint(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            sf = paths.run_dir("S") / "state.json"
            sf.write_bytes(sf.read_bytes() + b" ")             # one byte: the snapshot is no longer the frozen one
            self.refused(f, w, copy_laws(f, D), "S")

    def repairing(self, status: str) -> None:
        """`S` with a label repair of L-22 active and its candidate's area in `status`."""
        st = json.loads((paths.run_dir("S") / "state.json").read_text())
        area = "iter-001/candidate/20261210-000000-abcdef"
        st["label_states"] = {C: {"state": "awaiting_label_repair", "outcome": "mismatch", "nodes": ["L_22"], "repairs": 0,
                                  "active": {"dir": "iter-001/label_repair/L-22/repair-01", "stage": "coding", "candidate": area}}}
        rewrite_source(st)
        f = paths.run_dir("S") / area / "status.json"
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(json.dumps({"id": area.rsplit("/", 1)[1], "run": "S", "status": status}))

    def test_an_active_repair_with_its_candidate_open(self):
        for status in ("open", "committing"):
            w = world()
            with self.subTest(status=status), Fixture(w, staged=True, **OPT) as f:
                source(f)
                self.repairing(status)
                self.refused(f, w, copy_laws(f, D), "S", "label repair(s) active", C, "under way")

    def test_an_active_repair_whose_candidate_is_closed_is_copied_without_it(self):
        for status in ("closed", "rolled_back"):
            w = world()
            with self.subTest(status=status), Fixture(w, staged=True, **OPT) as f:
                source(f)
                self.repairing(status)
                before = tree(paths.run_dir("S"))
                self.assertEqual(launch_copy(f, copy_laws(f, D)), ["awaiting_review"])
                self.assertEqual(tree(paths.run_dir("S")), before)
                self.assertNotIn(C, copy_state().get("label_states") or {})          # no label state, repair or acceptance

    def test_a_law_with_no_complete_plan_must_be_listed(self):
        w = world()
        w.gate[("L_23", 1)] = "CHECK_FAIL"                     # L-23 planned, its node unpublished, at the checkpoint
        with Fixture(w, staged=True, **OPT) as f:
            src = source(f, max_iterations=1)
            l23 = {e["law"]: e for e in src["ledger"]}[D]
            self.assertTrue(l23["state"] != "planned" or "L_23" not in src["accepted_nodes"], l23)
            self.refused(f, w, copy_laws(f, C), D)

    def test_a_kept_node_composing_a_listed_laws_node(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            self.refused(f, w, copy_laws(f, A), "L_21", B)       # L_21 composes L_20_o1: list L-21 too


class ListedConcepts(unittest.TestCase):

    def test_a_listed_concept_whose_callers_are_kept_is_refused(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            EntryRefusals.refused(self, f, w, copy_laws(f, D, concepts=COPIED_CONCEPTS), "`L_20_o2` → `drv.motion.slow`",
                                  "`L_22` → `drv.motion.slow`", "--concepts drv.motion.slow", A, C)

    def test_a_concept_the_source_lacks_is_refused(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            EntryRefusals.refused(self, f, w, copy_laws(f, D, concepts=["drv.motion.none"]), "drv.motion.none")

    def test_a_listed_concept_is_not_copied_and_is_planned_again(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            src = source(f)
            self.assertIn("drv.motion.slow", src["accepted_concepts"])
            laws = copy_laws(f, A, B, C, concepts=COPIED_CONCEPTS)
            self.assertEqual(json.loads((paths.run_dir("N") / "laws" / "replan.json").read_text()),
                             {"laws": [A, B, C], "concepts": ["drv.motion.slow"]})
            launch_copy(f, laws)
            record = json.loads((paths.run_dir("N") / "copy.json").read_text())
            self.assertEqual(record["listed_concepts"], ["drv.motion.slow"])
            self.assertNotIn("drv.motion.slow", record["records"])
            self.assertEqual(sorted(record["records"]), ["L_23"])
            st = copy_state()
            self.assertIn("drv.motion.slow", st["accepted_concepts"])                       # planned and accepted here
            self.assertNotIn("copied_from", st["accepted_concepts"]["drv.motion.slow"])
            self.assertIn("L_23", st["accepted_nodes"])

    def test_a_laws_only_subset_writes_the_list_form(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            copy_laws(f, D)
            self.assertEqual(json.loads((paths.run_dir("N") / "laws" / "replan.json").read_text()), [D])


class DroppedLaws(unittest.TestCase):

    def test_a_dropped_law_is_left_out(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            laws = copy_laws(f, dropped=[D], corpus=revised(f, D))
            self.assertEqual(json.loads((paths.run_dir("N") / "laws" / "replan.json").read_text()),
                             {"laws": [], "concepts": [], "dropped": [D]})
            self.assertEqual(ids_of(laws), [A, B, C])
            before = tree(paths.run_dir("S"))
            w.calls.clear()
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual([k for k in w.calls if k[0] == "plan"], [])
            self.assertEqual(tree(paths.run_dir("S")), before)
            st = copy_state()
            self.assertEqual(sorted(e["law"] for e in st["ledger"]), [A, B, C])
            self.assertNotIn("L_23", st["accepted_nodes"])
            self.assertEqual(sorted(st["accepted_nodes"]), COPIED_NODES)
            self.assertEqual(sorted(st["accepted_concepts"]), COPIED_CONCEPTS)     # still used by kept laws
            record = json.loads((paths.run_dir("N") / "copy.json").read_text())
            self.assertEqual((record["dropped"], record["dropped_concepts"]), ([D], []))
            self.assertEqual(sorted(record["records"]), COPIED_NODES + COPIED_CONCEPTS)
            self.assertNotIn(D, record["laws"])

    def test_a_concept_only_dropped_laws_use_is_not_copied(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            laws = copy_laws(f, dropped=[A, B, C], corpus=revised(f, A, B, C))
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            st = copy_state()
            self.assertEqual([e["law"] for e in st["ledger"]], [D])
            self.assertEqual(sorted(st["accepted_nodes"]), ["L_23"])
            self.assertEqual(st["accepted_concepts"], {})
            record = json.loads((paths.run_dir("N") / "copy.json").read_text())
            self.assertEqual((record["dropped"], record["dropped_concepts"]), ([A, B, C], COPIED_CONCEPTS))
            self.assertEqual(sorted(record["records"]), ["L_23"])

    def test_a_kept_node_composing_a_dropped_laws_node_is_refused(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            corpus = revised(f, A)
            laws = copy_laws(f, dropped=[A], corpus=corpus)
            EntryRefusals.refused(self, f, w, laws, "`L_21` → `L_20_o1`", "a law dropped here", f" {B} ", "--drop L-20")

    def test_subset_laws_refuses_a_drop_that_does_not_hold(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            corpus = revised(f, D)
            for dropped, words in (([C], ("dropped laws", C, "still in")), ([], (D, "--drop")), (["L-99"], ("L-99", "no law of")),
                                   ([D, C], (C, "still in"))):
                with self.subTest(dropped=dropped), self.assertRaises(SystemExit) as e:
                    copy_laws(f, dropped=dropped, corpus=corpus)
                for x in words:
                    self.assertIn(x, str(e.exception))
            self.assertFalse((paths.run_dir("N") / "laws").exists())


def git(root, *args) -> str:
    return subprocess.run(["git", "-C", str(root), "-c", "user.name=t", "-c", "user.email=t@t", *args], capture_output=True, text=True,
                          check=True).stdout.strip()


class RevisedSourceCorpus(unittest.TestCase):

    def committed(self, f: Fixture) -> str:
        git(f.root, "init", "-q")
        git(f.root, "add", "corpus")
        git(f.root, "commit", "-q", "-m", "corpus")
        return git(f.root, "rev-parse", "HEAD")

    def revise_in_place(self, f: Fixture) -> None:
        """The source's own corpus file revised since: L-23 removed, L-21's words edited."""
        new = revised(f, D, words={B: "shall wait longer."})
        shutil.copyfile(new, f.root / "corpus" / "laws.jsonl")

    def test_the_sources_rows_are_read_at_its_stage_commit(self):
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            commit = self.committed(f)
            source(f, source_commit=commit)
            old = (f.root / "corpus" / "laws.jsonl").read_text().splitlines()
            self.revise_in_place(f)
            with self.assertRaises(SystemExit) as e:            # the edited law must be listed, the removed one dropped
                copy_laws(f, B)
            self.assertIn(D, str(e.exception))
            laws = copy_laws(f, B, dropped=[D])
            now = (f.root / "corpus" / "laws.jsonl").read_text().splitlines()
            self.assertEqual(laws.read_text().splitlines(), [old[0], now[1], old[2]])   # L-21's current row, the others the source's
            w.calls.clear()
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual(sorted({k for (kind, k, _it) in w.calls if kind == "plan"}), [B])
            record = json.loads((paths.run_dir("N") / "copy.json").read_text())
            self.assertEqual(record["source"]["sha256"]["corpus/laws.jsonl"],
                             hashlib.sha256(("\n".join(old) + "\n").encode()).hexdigest())
            self.assertEqual(record["dropped"], [D])

    def test_a_commit_the_repository_lacks_or_none_stops(self):
        for commit, word in (("f" * 40, "fetch"), (None, "records no code baseline commit")):
            w = world()
            with self.subTest(commit=commit), Fixture(w, staged=True, **OPT) as f:
                self.committed(f)
                source(f, source_commit=commit)
                self.revise_in_place(f)
                with self.assertRaises(SystemExit) as e:
                    copy_laws(f, B, dropped=[D])
                self.assertIn(word, str(e.exception))

    def test_a_stage_without_a_commit_takes_its_handoff_manifests(self):
        from harness.store import copy_entry, stages
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            stage = stages.active_stage(paths.run_dir("S"))
            self.assertIsNone(stage["code_baseline"]["source_commit"])
            hd = paths.run_dir("S") / "handoff"
            hd.mkdir(exist_ok=True)
            for sid, digest, want in (("G0", stage["code_baseline"]["code"]["digest"], "abc"), ("G0", "other code", None),
                                      ("G1", stage["code_baseline"]["code"]["digest"], None)):
                (hd / "manifest.json").write_text(json.dumps({"stage_id": sid, "baseline": {"source_commit": "abc", "code": {"digest": digest}}}))
                self.assertEqual(copy_entry.stage_commit("S", stage), want)


class FailingCopiedRecordJoins(unittest.TestCase):

    def joins(self, replan: dict) -> None:
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            laws = copy_laws(f, D)

            class Once(dict):                                  # today's gates reject the copied L_22 once; its new code passes
                def get(self, k, default=None):
                    return self.pop(k, default)
            w.admission = Once({"L_22": "WITNESS_FAIL"})
            w.plans[(C, 1)] = [replan]
            w.calls.clear()
            with mock.patch.object(integrate, "gate_digest", lambda: "the gate changed since the source"):   # nothing is reused
                statuses = launch_copy(f, laws)
            self.assertIn("L_22", w.admitted)                   # the copied record was held to today's gates
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            planned = sorted({law for (kind, k, it) in w.calls if kind == "plan" for law in k.split(",")})
            self.assertEqual(planned, [C, D])                   # L-22 joins the listed law in this launch
            first_plan = min(it for (kind, k, it) in w.calls if kind == "plan" and C in k.split(","))
            self.assertEqual(first_plan, 1)
            self.assertIn(("code", "L_22", 1), w.calls)         # coded again under its id, and its gate passes
            e = {x["law"]: x for x in copy_state()["ledger"]}[C]
            self.assertEqual(e["attempts"], 0)                  # uncharged
            self.assertFalse(e.get("inherited"))
            moved = [h for h in e.get("inherited_history") or [] if (h.get("from"), h.get("source_state")) == ("S", "planned")]
            self.assertEqual(len(moved), 1, e)                  # the `inherited` field moved to history
            self.assertIn("fails today's gates: joins the subset", json.dumps(moved[0]) + json.dumps(e["reasons"]))
            for law in (A, B):                                  # the other copied laws stay copied
                self.assertEqual({x["law"]: x for x in copy_state()["ledger"]}[law]["inherited"]["from"], "S")
            self.assertFalse(any(str(g).startswith("decision:") for g in e["gaps"]), e)   # never held for the operator
            self.assertEqual(e["state"], "planned")

    def test_a_copied_node_failing_todays_gates_joins_re_planning_uncharged(self):
        self.joins({**node("L_22", "shall keep right.", C, derived=["drv.motion.slow"]), "applicability": "a, re-planned"})

    def test_a_joined_law_whose_new_plan_repeats_the_record_is_not_held(self):
        """The planner may plan the same record again (only its Lean had to change): its new code passed
        the gate, so the fence on the copied version's code does not hold the law for the operator."""
        self.joins(node("L_22", "shall keep right.", C, derived=["drv.motion.slow"]))

    def test_laws_whose_nodes_are_fenced_through_a_failing_copied_concept_join(self):
        """A copied concept that fails today's gates fences the copied nodes calling it: their laws join
        the subset, uncharged, and plan the concept's successor; none is held for the operator."""
        w = world()
        with Fixture(w, staged=True, **OPT) as f:
            source(f)
            laws = copy_laws(f, D)

            class Once(dict):
                def get(self, k, default=None):
                    return self.pop(k, default)
            w.admission = Once({"drv.motion.slow": "CHECK_FAIL"})
            w.calls.clear()
            with mock.patch.object(integrate, "gate_digest", lambda: "the gate changed since the source"):
                statuses = launch_copy(f, laws)
            self.assertEqual(statuses[-1], "awaiting_review", statuses)
            planned = sorted({law for (kind, k, it) in w.calls if kind == "plan" for law in k.split(",")})
            self.assertIn(A, planned)
            self.assertIn(C, planned)
            ledger = {x["law"]: x for x in copy_state()["ledger"]}
            for law in (A, C):
                with self.subTest(law=law):
                    e = ledger[law]
                    self.assertFalse(any(str(g).startswith("decision:") for g in e["gaps"]), e)   # never held
                    self.assertEqual(e["attempts"], 0)
                    self.assertFalse(e.get("inherited"))
            self.assertNotIn("copied_from", copy_state()["accepted_concepts"].get("drv.motion.slow", {}))


#: The review configuration a review stage would hold: the scripted reviewer fixed, under `bounded`.
def review_config() -> dict:
    return br.fix_reviewer(br.config_of({"review_coverage": "bounded"}), fake_reviewer.NAME, model=None)


@contextmanager
def reviewing():
    """The run's review as its review stage holds it (`review: required`, the scripted reviewer fixed)."""
    cfg = review_config()
    with mock.patch.object(br, "config", lambda run: cfg), mock.patch.object(br, "required", lambda run: True):
        yield


def loaded(run_id: str):
    """The run as a launch loads it, with its law ledger and a persist that commits its snapshot."""
    run = Run.load(run_id)
    ledger = Ledger(run.ledger_file, [], 2)
    run.law_entries = ledger.entries
    return run, ledger, lambda: commit_state(run, ledger, ConceptLedger(run.concept_ledger_file, 3), NodeLedger(run.node_ledger_file, 2))


def reviewed_source(f: Fixture, fake, scripted: dict) -> None:
    """Run `S` to its checkpoint and review each law of `scripted` with the scripted reviewer, as its
    review stage would (its stage `G0` standing in), then freeze `S` again so it stays at a checkpoint."""
    source(f)
    run, ledger, persist = loaded("S")
    with reviewing():
        for law, answers in scripted.items():
            fake.answers[law] = list(answers)
            br.review_law(run, ledger, law, fake, persist, [])
    label_check.freeze(paths.run_dir("S"))


class CopiedReviewEvidence(unittest.TestCase):
    """A copied law brings its review evidence; the run's review carries it where the law's review
    input is unchanged, and reviews the law afresh where it changed."""

    def test_copied_evidence_is_carried_on_an_unchanged_input_and_reviewed_afresh_on_a_changed_one(self):
        fake = fake_reviewer.install()
        with Fixture(world(), staged=True, **OPT) as f:
            reviewed_source(f, fake, {A: [CLEAR], C: [answer(finding())], D: [CLEAR]})
            src_rows = br.read_rows(paths.run_dir("S") / br.EVIDENCE_FILE)
            self.assertEqual(sorted(r["law"] for r in src_rows.values()), [A, C, D])
            laws = copy_laws(f, D)
            before = tree(paths.run_dir("S"))
            self.assertEqual(launch_copy(f, laws), ["awaiting_review"])
            self.assertEqual(tree(paths.run_dir("S")), before)                       # the source is only read
            rd = paths.run_dir("N")
            st = copy_state()
            # the copied laws' rows, operations, files and pointers, each marked; the listed law brings none (c)
            self.assertEqual(sorted(st["review_states"]), [A, C])
            self.assertTrue(all(br.copied_only(s) for s in st["review_states"].values()))
            self.assertIn("certificate", st["review_states"][A])
            self.assertNotIn("certificate", st["review_states"][C])                  # a finding certifies nothing
            rows = br.read_rows(rd / br.EVIDENCE_FILE)
            self.assertEqual(sorted(r["law"] for r in rows.values()), [A, C])
            self.assertTrue(all(r.get("copied_from") == "S" for r in rows.values()))
            ops = br.read_ops(rd)
            self.assertEqual(sorted(o["law"] for o in ops.values()), [A, C])
            for op, o in ops.items():
                with self.subTest(op=op):
                    self.assertTrue(op.startswith("copied:S:stage:G0:"), op)
                    self.assertEqual(o.get("copied_from"), "S")
                    self.assertTrue(o["call_dir"].startswith(br.COPIED_DIR + "/"))
                    old = op[len("copied:S:"):]
                    src_dir = paths.run_dir("S") / br.read_ops(paths.run_dir("S"))[old]["call_dir"]
                    self.assertEqual(tree(rd / o["call_dir"]), tree(src_dir))      # the call's files, byte for byte
            for law in (A, C):
                row = rows[st["review_states"][law]["last"]["row"]]
                self.assertIn(row["operation"], ops)
                self.assertTrue((rd / row["rendered_rules"]).is_file() and (rd / row["spec_context"]).is_file())
            self.assertEqual(br.integrity_defects(Run.load("N")), [])
            rec = json.loads((rd / "copy.json").read_text())
            self.assertEqual(sorted(rec["review"]), [A, C])
            self.assertEqual(rec["counts"]["review_rows"], 2)
            # the copied evidence is not the run's own review: its first review entry may still fix the reviewer
            from harness.tools import stage as stage_tool
            self.assertEqual(stage_tool.review_held(rd, stages.active_stage(rd)), [])
            run, ledger, persist = loaded("N")
            fake.sends.clear()
            with reviewing():
                # (d) a copied row is no credential before the run's review carried it
                for law in (A, C):
                    with self.subTest(law=law):
                        self.assertEqual(br.own_status(run, ledger, law)["class"], "not_run")
                        self.assertFalse(br.status(run, ledger, law)["ok"])
                        self.assertFalse(br.ready(run, ledger, law))
                self.assertEqual(br.prior(run, ledger)[A]["class"], "not_run")          # a candidate's review check holds no result for it
                # (a) an unchanged input: carried in the review stage with no reviewer call
                self.assertEqual(br.review_law(run, ledger, A, fake, persist, []), "spec_clear")
                self.assertEqual(br.review_law(run, ledger, C, fake, persist, []), "spec_finding")
                self.assertEqual(fake.sends, [])
                rows = br.read_rows(rd / br.EVIDENCE_FILE)
                for law in (A, C):
                    with self.subTest(law=law):
                        row = rows[run.review_states[law]["last"]["row"]]
                        self.assertEqual(row["kind"], "carried")
                        self.assertNotIn("copied_from", row)
                        self.assertEqual(rows[row["carries"]].get("copied_from"), "S")
                self.assertTrue(br.status(run, ledger, A)["ok"])
                self.assertEqual(br.own_status(run, ledger, C)["class"], "spec_finding")
                self.assertTrue(stage_tool.review_held(rd, stages.active_stage(rd)))   # the run's own review exists now
                # (b) a changed input (a copied law's rule changed): reviewed afresh, one call
                rule = paths.LIBRARY / nodeid.rule_path("L_20_o1")
                rule.write_text("-- changed\n" + rule.read_text())
                run.review_states[A] = json.loads(json.dumps(copy_state()["review_states"][A]))
                fake.answers[A] = [CLEAR]
                self.assertEqual(br.review_law(run, ledger, A, fake, persist, []), "spec_clear")
                self.assertEqual([s[0] for s in fake.sends], [A])
                row = br.read_rows(rd / br.EVIDENCE_FILE)[run.review_states[A]["last"]["row"]]
                self.assertEqual(row["kind"], "review")
                self.assertTrue(row["operation"].startswith("stage:G0:"))
                self.assertEqual(br.read_ops(rd)[row["operation"]]["state"], "answered")   # its own slot, no copied id taken
                # (c) the listed law, re-planned here, has no evidence: reviewed afresh
                fake.answers[D] = [CLEAR]
                self.assertEqual(br.review_law(run, ledger, D, fake, persist, []), "spec_clear")
                self.assertEqual([s[0] for s in fake.sends], [A, D])

    def test_a_copied_row_judged_under_another_credential_is_reviewed_afresh(self):
        fake = fake_reviewer.install()
        with Fixture(world(), staged=True, **OPT) as f:
            reviewed_source(f, fake, {A: [CLEAR]})
            launch_copy(f, copy_laws(f, D))
            run, ledger, persist = loaded("N")
            fake.sends.clear()
            fake.answers[A] = [CLEAR]
            with reviewing(), mock.patch.object(br, "credential", lambda cfg: "production"):
                br.review_law(run, ledger, A, fake, persist, [])
            self.assertEqual([s[0] for s in fake.sends], [A])

    def test_a_copied_call_is_read_as_kept_never_recovered_through_the_runs_budget(self):
        fake = fake_reviewer.install()
        with Fixture(world(), staged=True, **OPT) as f:
            reviewed_source(f, fake, {A: [CLEAR]})
            launch_copy(f, copy_laws(f, D))
            run = Run.load("N")
            o = next(iter(br.read_ops(run).values()))
            read = []
            reviewer = mock.Mock(spec=["recover", "kept"])
            reviewer.recover.side_effect = AssertionError("a copied call is never recovered through the run's budget")
            reviewer.kept.side_effect = lambda d: read.append(Path(d)) or "answer"
            self.assertEqual(br.stored_answer(run, reviewer, o), "answer")
            self.assertEqual(read, [run.dir / o["call_dir"]])
            self.assertIsNone(br.stored_answer(run, mock.Mock(spec=["recover"]), o))   # a reviewer that cannot read it as kept

    def test_spec_reads_a_kept_answer_whole_or_not_at_all(self):
        from harness.agents import session
        from harness.phases import review_spec
        d = Path(tempfile.mkdtemp(prefix="kept-"))
        try:
            text = json.dumps({"obligations": []})
            raw = json.dumps({"text": text, "text_sha256": hashlib.sha256(text.encode()).hexdigest(), "served_model": "m"}).encode()
            (d / session.RESPONSE_FILE).write_bytes(raw)
            got = review_spec.Spec().kept(d)
            self.assertEqual((got.state, got.text, got.response_sha), ("answered", text, hashlib.sha256(raw).hexdigest()))
            (d / session.RESPONSE_FILE).write_text(json.dumps({"text": text, "text_sha256": "0" * 64}))
            self.assertIsNone(review_spec.Spec().kept(d))
        finally:
            shutil.rmtree(d)


if __name__ == "__main__":
    unittest.main()
