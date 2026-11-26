"""Every validator of an iteration reads the same repaired concept records: the loop's validator
(`run_validate` with the iteration's `extra_concepts`), a plan session's `validate` command and a
node repair's validation. A record the planner copies, or leaves out, is judged against the
repaired record in the session as in the iteration, so a law is never returned for a context the
session did not see. `repaired_concepts` is that one reading; before the repairs are applied it
keeps what their application keeps."""
import contextlib
import copy
import io
import json
import unittest
from contextlib import ExitStack
from pathlib import Path
from unittest import mock

from harness import loop
from harness.__main__ import Cli
from harness.checks import validate_a
from harness.model import corpus, ontology
from harness.model.blueprint import ConceptRecord, Node
from harness.model.reading import Reading
from harness.phases import plan as plan_phase, validate as validate_phase
from harness.store import paths
from harness.store.gaps import GapLedger
from harness.store.ledger import ConceptLedger, Ledger, NodeLedger
from harness.store.state import Run, commit_state
from scripts.tests.test_candidate import Base, world

LAW, NID = "TEST-RC-1", "TEST_RC_1"
C, D, E = "drv.motion.test_rc_repaired", "drv.motion.test_rc_held", "drv.motion.test_rc_split"
LAW_TEXT = "A driver shall proceed slowly."


def concept(cid: str, contract: str = "the road user's measured speed is low") -> dict:
    return {"concept_id": cid, "contract": contract, "kind": "formula", "args": [{"name": "u", "sort": "track"}], "params": [],
            "elements": [{"span": "measured speed", "atoms": ["kin.speed"], "concepts": [], "justification": "speed is measured"}],
            "residues": [], "literals": [], "used_by": [],
            "scenarios": [{"name": "holds", "expected": "compliant", "narrative": "slow"},
                          {"name": "fails", "expected": "violated", "narrative": "fast"},
                          {"name": "blind", "expected": "unknown", "narrative": "unmeasured", "masked": ["kin.speed"]}]}


def node(derived=(C,)) -> dict:
    return {"node_id": NID, "law_refs": [LAW], "subject": {"binder": "v", "class_elements": ["ru.motor_vehicle"]},
            "binders": [{"name": "v", "class_elements": ["ru.motor_vehicle"]}],
            "segmentation": [{"id": "o1", "role": "obligation", "text": LAW_TEXT}],
            "elements": [{"span": "o1", "atoms": ["kin.speed"], "derived": list(derived), "justification": "j"}],
            "applicability": "a", "obligation": "o", "params": [],
            "scenarios": [{"name": "forbid", "expected": "violated", "narrative": "fast"},
                          {"name": "permit", "expected": "compliant", "narrative": "slow"},
                          {"name": "idle", "expected": "not_applicable", "narrative": "no driver"},
                          {"name": "blind", "expected": "unknown", "narrative": "unmeasured", "masked": ["kin.speed"]}]}


def repair_dir(run, cid: str, rows: list[dict], validation: str = "accept") -> Path:
    d = run.iter / "repair" / cid.replace(".", "_")
    d.mkdir(parents=True, exist_ok=True)
    (d / "record.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))
    (d / "validation.txt").write_text(validation)
    return d


@contextlib.contextmanager
def iteration_two():
    """Run `r` at iteration 2, its law in the corpus, with a concept repair recorded for `C`."""
    with world({}, {}) as (run, lib):
        Path(run.opts.laws).write_text(json.dumps({"id": LAW, "title": LAW, "text": LAW_TEXT, "source": "test"}) + "\n")
        run.iteration = 2
        run.iter.mkdir(parents=True, exist_ok=True)
        with mock.patch.object(validate_a, "check_region_places", lambda *a: []), \
                mock.patch.object(validate_a, "check_blind_mask", lambda *a: []):        # both read Core's built library
            yield run


def ledgers(run):
    return (Ledger(run.ledger_file, [LAW], 2), ConceptLedger(run.concept_ledger_file, run.opts.concept_attempts),
            NodeLedger(run.node_ledger_file, run.opts.node_attempts))


def commit(run, prog, concept_ledger=None):
    led, cl, nl = ledgers(run)
    commit_state(run, led, concept_ledger or cl, nl, prog)


def loop_reading(run, prog) -> list[ConceptRecord]:
    """The records the loop's validator receives, read as the loop reads them before this change:
    `repair_results`, then the held concepts neither accepted, repaired nor failed."""
    out = [ConceptRecord(d) for d in prog["repair_results"]["concepts"]]
    cl = ConceptLedger(run.concept_ledger_file, run.opts.concept_attempts)
    for d in prog["carried_concepts"]:
        if d.get("concept_id") not in run.all_concepts() and d.get("concept_id") not in {r.id for r in out} \
                and cl.entries.get(d.get("concept_id")) is not None and cl.entries[d["concept_id"]].state != "failed":
            out.append(ConceptRecord(d))
    return out


def outcome_rows(outcomes, c_outcomes) -> dict:
    return {**{f"concept {o.concept.id}": (o.kind, sorted(o.reasons)) for o in c_outcomes},
            **{o.node.id: (o.kind, sorted(o.reasons)) for o in outcomes}}


class PlanSession(Base):
    """The `validate` command a plan session runs gives the verdict the loop's validator gives."""

    def cli(self, run, bp: Path) -> tuple[int, str]:
        out = io.StringIO()
        with mock.patch.object(Run, "load", classmethod(lambda cls, _rid: run)), contextlib.redirect_stdout(out):
            code = Cli().validate(blueprint_file=str(bp), run_id="r")
        return code, out.getvalue()

    def iteration(self, run, plan_dir, prog) -> dict:
        laws = {l.id: l for l in corpus.load_laws(run.opts.laws)}
        verdicts, c_verdicts = validate_phase.run_validate(run, plan_dir, laws, Reading(run.reading_file), [], extra_concepts=loop_reading(run, prog))
        return {**{f"concept {o.concept.id}": o.kind for o in c_verdicts}, **{v.node.id: v.kind for v in verdicts}}, \
            {v.node.id: v.reasons for v in verdicts}

    def setup_plan(self, run, rows) -> tuple[Path, dict]:
        prog = {"stage": "planned", "repairs": {C: str(repair_dir(run, C, [concept(C)]))}, "node_repairs": {},
                "repairs_applied": True, "repair_results": {"nodes": [], "concepts": [concept(C)]}, "carried_concepts": []}
        plan_dir = run.iter / "plan"
        plan_dir.mkdir(parents=True, exist_ok=True)
        (plan_dir / "blueprint.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))
        (plan_dir / "aggregates.jsonl").write_text("")
        commit(run, prog)
        return plan_dir, prog

    def printed(self, text: str) -> dict:
        rows = {}
        for line in text.splitlines():
            if line and not line.startswith(" "):
                parts = line.split()
                rows[" ".join(parts[1:])] = parts[0]
        return rows

    def test_a_plan_that_reuses_the_repaired_concept_by_id(self):
        """The plan names the concept under repair without a record of its own: the iteration validates
        it against the repaired record, and so does the session."""
        with iteration_two() as run:
            plan_dir, prog = self.setup_plan(run, [node()])
            kinds, reasons = self.iteration(run, plan_dir, prog)
            code, out = self.cli(run, plan_dir / "blueprint.jsonl")
        self.assertNotIn("neither accepted nor proposed", out)
        self.assertEqual(self.printed(out), kinds)
        self.assertEqual(kinds[NID], validate_a.ACCEPT, reasons)
        self.assertEqual(code, 0)

    def test_a_plan_copy_of_the_repaired_concept_is_read_as_the_repaired_record(self):
        """The plan writes its own, defective, copy of the concept under repair: the iteration drops it
        for the repaired record, and so does the session."""
        bad = {**concept(C), "elements": [{"span": "not in the contract", "atoms": ["kin.speed"], "justification": "j"}]}
        with iteration_two() as run:
            plan_dir, prog = self.setup_plan(run, [bad, node()])
            kinds, reasons = self.iteration(run, plan_dir, prog)
            code, out = self.cli(run, plan_dir / "blueprint.jsonl")
        self.assertNotIn("not a verbatim part of the contract", out)
        self.assertEqual(self.printed(out), kinds)
        self.assertEqual(code, 0)

    def test_an_earlier_iterations_plan_and_a_candidate_see_no_repaired_record(self):
        with iteration_two() as run:
            self.setup_plan(run, [node()])
            old = paths.iter_dir("r", 1) / "plan"; old.mkdir(parents=True)
            area = run.iter / "candidate" / "x" / "iter-candidate" / "plan"; area.mkdir(parents=True)
            self.assertEqual([c.id for c in validate_phase.session_repaired_concepts(run, run.iter / "plan")], [C])
            self.assertEqual(validate_phase.session_repaired_concepts(run, old), [])
            self.assertEqual(validate_phase.session_repaired_concepts(run, area), [])


class NodeRepair(Base):
    """A node repair runs after the concept repairs and before their application: its validation
    reads the records that application will keep, as the iteration's validator will."""

    def repaired(self, run, rec: dict) -> Path:
        law = next(l for l in corpus.load_laws(run.opts.laws) if l.id == LAW)
        last = run.dir / "last"; last.mkdir(exist_ok=True)
        run.opts.dry_run = False

        def session_run(prompt, cwd=None, out_dir=None, label="session", **_k):
            (Path(cwd) / "record.jsonl").write_text(json.dumps({k: v for k, v in rec.items() if k not in plan_phase.FIXED_NODE_KEYS}))
            (Path(out_dir) / f"{label}_result.json").write_text(json.dumps({"attempt": 1, "result": {}, "failure": None, "stopped": False}))
            return {}
        with ExitStack() as st:
            st.enter_context(mock.patch.object(plan_phase.session, "run", session_run))
            st.enter_context(mock.patch.object(plan_phase.render, "render", lambda *a, **k: "prompt"))
            st.enter_context(mock.patch.object(plan_phase, "definitions_for", lambda *a: []))
            return plan_phase.run_node_repair(run, Node(rec), ["r"], last, law, [], [], Reading(run.reading_file), ontology.load(run.opts.ontology))

    def test_the_repair_validates_against_the_repaired_concept(self):
        with iteration_two() as run:
            prog = {"stage": "start", "repairs": {C: str(repair_dir(run, C, [concept(C)]))}, "node_repairs": {}, "carried_concepts": []}
            commit(run, prog)
            d = self.repaired(run, node())
            got = (d / "validation.txt").read_text()
            laws = {l.id: l for l in corpus.load_laws(run.opts.laws)}
            rec2 = plan_phase.read_repair(d, concept=False).records[0]
            _n, _c, outcomes, _co = validate_phase.validate_a_for_run(run, d, laws, Reading(run.reading_file), [], extra_concepts=[ConceptRecord(concept(C))],
                                                                      extra_validate_nodes=[rec2])
        self.assertEqual(got, "\n".join(r for o in outcomes if o.node.id == NID for r in o.reasons) or "accept")
        self.assertEqual(got, "accept")


class OneReading(Base):
    """`repaired_concepts` before the repairs are applied gives what `_apply_repairs` returns, plus the
    held concepts the loop codes again; after, it gives the loop's own reading."""

    def test_before_and_after_the_application(self):
        held_failed, held_ok, held_withdrawn = "drv.motion.test_rc_hf", D, E
        with iteration_two() as run:
            dirs = {C: repair_dir(run, C, [concept(C)]),                                            # revised, validated
                    "drv.motion.test_rc_kept": repair_dir(run, "drv.motion.test_rc_kept", [concept("drv.motion.test_rc_kept")], "x: a defect"),
                    E: repair_dir(run, E, [{"withdraw": {"missing": "two notions"}, "replaced_by": [E + "_a"]}, concept(E + "_a")])}
            prog = {"stage": "repaired", "repairs": {k: str(v) for k, v in dirs.items()}, "node_repairs": {},
                    "carried_concepts": [concept(held_ok), concept(held_failed), concept(held_withdrawn), concept(C)]}
            led, cl, nl = ledgers(run)
            for cid in (C, "drv.motion.test_rc_kept", E, held_ok, held_failed):
                cl.planned(cid, [], 1)
            cl.fail(held_failed, ["closed"])
            before = copy.deepcopy(cl.entries)
            pre = validate_phase.repaired_concepts(run, prog, cl)
            self.assertEqual({k: v.state for k, v in cl.entries.items()}, {k: v.state for k, v in before.items()})   # the ledger is left as it was
            gl = GapLedger.for_run(paths.GAPS_DIR, run)
            _nodes, applied = loop._apply_repairs(run, run.opts, prog, led, cl, nl, gl, [], [], [], [])
            loop.propagate_concept_failures(cl)
            prog.update(repair_results={"nodes": [], "concepts": [c.raw for c in applied]}, repairs_applied=True)
            post = validate_phase.repaired_concepts(run, prog, cl)
        self.assertEqual([c.id for c in pre[:len(applied)]], [c.id for c in applied])
        self.assertEqual([c.id for c in pre], [C, E + "_a", held_ok])
        self.assertEqual([c.raw for c in pre], [c.raw for c in post])


class Literals(unittest.TestCase):
    """Every defect of a literal is reported in one pass: a zero written as text is both malformed and zero."""

    def errs(self, lit):
        from scripts.tests.test_review_routing import ONTO
        rec = ConceptRecord({**concept(C), "literals": [lit]})
        with mock.patch.object(validate_a, "check_region_places", lambda *a: []):   # reads Core's built tables
            return validate_a.check_concept(rec, {}, ONTO, {}, {C}, {}, {C: {"kin.speed"}}, "train")

    def test_a_zero_written_as_text(self):
        got = self.errs({"value": "0", "unit": "m", "why": "a geometric constant"})
        self.assertTrue(any("a literal needs a numeric value" in e for e in got), got)
        self.assertTrue(any("a literal of zero is never declared" in e for e in got), got)

    def test_a_numeric_zero_and_a_malformed_non_zero(self):
        zero = self.errs({"value": 0, "unit": "m", "why": "w"})
        text = self.errs({"value": "2", "unit": "m", "why": "w"})
        self.assertTrue(any("a literal of zero" in e for e in zero) and not any("a literal needs" in e for e in zero), zero)
        self.assertTrue(any("a literal needs" in e for e in text) and not any("a literal of zero" in e for e in text), text)


if __name__ == "__main__":
    unittest.main()
