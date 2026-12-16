"""S's input renderer (`harness/phases/spec_render.py`) on a fixture of the smoke34 run, with no Lean and no
model: parity with the pilot's reviewed renders (the prompt byte for byte and the context), the
permission exemption, roots first under their role lines, narrowings merged by the gate's key and checked
against each node's own law, readable fact, rule_case and primitive leaves, the approved entries per
ontology digest, the context, rule-set members rendered in full, the refusals (defects, overflow, an
ontology without a list, an export that did not run), the one-pass template, the export program
(the gate's expression and Core's rule-set members, its output parsed), the other parts of a law's provision
shown as law sources, the shown declarations as declaration sources, the narrowings shown without their
`why`, and the operator's entries (the record's module stubbed by its interface: absent, present, stale,
conflicting).

The fixture (`fixtures/s/smoke34`): eight node records of five laws of run smoke34-1120-1915 with their
exported rule values as the run's gate logs printed them, the reading entries they name, the run's
corpus, resolution rows and precedence for those laws, smoke34's ontology and the Core files the atoms
block reads (compressed), S's template (the approved single-call prompt) and output schema, the pilot's
renders of four laws (compressed) with their digests, each carried to that template and schema (its blocks
kept, reassembled under the template with the schema's block) and to the approved part-marks note at the head
of the law block (inserted after its heading), and the export program's real output for a rule
reading `#requiredBy:halt` and its three members (run on smoke34's built library). Every law id and node
id in it is synthetic (`LAW-<n>…`, node `LAW_<n>…`): each real id was replaced once, by an order-keeping
map, in every fixture file and in the pilot's renders, whose digests were then recomputed; a law's text,
its definitions and their ids are as posted. The parity tests thus check the render of the same content
under the synthetic ids, byte for byte; the renamed context equals the render's only because the map
keeps every sorted order."""
from __future__ import annotations

import copy
import gzip
import hashlib
import json
import re
import shutil
import sys
import tempfile
import unittest
from contextlib import ExitStack
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

import harness.model
from harness.checks import gate
from harness.model import operator_readings
from harness.lean import index_sync, lean
from harness.phases import integrate, spec_render, review_spec
from harness.store import paths

FIX = Path(__file__).resolve().parent / "fixtures" / "s" / "smoke34"
RUN_ID = "smoke34-1120-1915"
EXEMPT = "LAW-24-12a"
PARITY = ("LAW-20-1", "LAW-22-1a", "LAW-23", "LAW-27-2a")
SET_LAW, SET_NODE = "LAW-26-1", "LAW_26_1"
#: The fixture's laws cut from paragraphs (b) and (a) of one provision (NRS 484B.350(1)), and the node of (b).
PARA_LAW, PARA_SIBLING, PARA_NODE = "LAW-25-1b", "LAW-25-1a", "LAW_25_1b"
APPROVED_S34 = [spec_render.entry_id(8, k) for k in (1, 2, 3)] + [spec_render.entry_id(9, k) for k in range(1, 13)] + \
    ["equipment_specification_of_observed_use"]
SHOWN_ONLY_S34 = tuple(spec_render.entry_id(*e) for e in ((8, 0), (9, 13), (9, 14), (9, 15)))


#: The export program's real output (Lean, on Core) for a rule `T_1` calling two concepts, `drv.x.a` (an `and` whose
#: first operand calls `drv.y.b`) and `drv.y.b`: the rule expanded and as written, and both concept bodies.
CONCEPT_EXPORT = ('RULEXJSON\tT_1\t{"abstractions":[],"applicability":{"and":[{"and":[{"args":[{"var":"s"}],"atom":"kin_stopped","params":[]},{"body":{"args":[{"var":"s"},{"var":"u#0"}],"atom":"rel_occupies","params":[]},"exists_user":"u#0"}]},{"args":[{"var":"s"}],"atom":"kin_moving","params":[]}]},"assumptions":[],"binders":[{"cls":{"args":[{"var":"s"}],"atom":"ru_vehicle","params":[]},"name":"s"}],"cases":[],"facts":[],"id":"T_1","intentions":[],"laws":["T-1"],"narrowings":[],"obligation":{"always":{"args":[{"var":"s"}],"atom":"kin_stopped","params":[]}},"permission":false,"purposes":[],"residues":[],"sampled_duration":false,"surrogate":false}\n'
                  'RULEJSON\tT_1\t{"abstractions":[],"applicability":{"and":[{"args":[{"var":"s"}],"derived":"drv_x_a","params":[]},{"args":[{"var":"s"}],"atom":"kin_moving","params":[]}]},"assumptions":[],"binders":[{"cls":{"args":[{"var":"s"}],"atom":"ru_vehicle","params":[]},"name":"s"}],"cases":[],"facts":[],"id":"T_1","intentions":[],"laws":["T-1"],"narrowings":[],"obligation":{"always":{"args":[{"var":"s"}],"derived":"drv_y_b","params":[]}},"permission":false,"purposes":[],"residues":[],"sampled_duration":false,"surrogate":false}\n'
                  'CONCEPTBODY\tdrv.y.b\t{"args":[{"var":"x"}],"atom":"kin_stopped","params":[]}\n'
                  'CONCEPTBODY\tdrv.x.a\t{"and":[{"args":[{"var":"x"}],"derived":"drv_y_b","params":[]},{"body":{"args":[{"var":"x"},{"var":"u"}],"atom":"rel_occupies","params":[]},"exists_user":"u"}]}\n'
                  'DONE\n')


def _gunzip(src: Path, dst: Path) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(gzip.decompress(src.read_bytes()))


class View(SimpleNamespace):
    def all_nodes(self):
        return self.nodes

    def all_concepts(self):
        return {c: {"concept_id": c} for c in self.concepts}


class World:
    """The fixture run unpacked into a temporary directory; `view`, `ledger`, `reading`, `rules` and
    `sets` are fresh copies (`reset`) a test may change; `render(law)` renders with the fixture's export."""

    def __init__(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="spec_render_fixture_"))
        shutil.copytree(FIX / "run", self.tmp / RUN_ID)
        _gunzip(FIX / "ATOMS_train.md.gz", self.tmp / "ontology" / "ATOMS_train.md")
        for gz in (FIX / "core").rglob("*.gz"):
            _gunzip(gz, self.tmp / "core" / gz.relative_to(FIX / "core").with_suffix(""))
        run = self.tmp / RUN_ID
        led = json.loads((run / "ledger.json").read_text(encoding="utf-8"))
        self._ledger, self._concepts = led["ledger"], led["concepts"]
        self._nodes = {json.loads(l)["node_id"]: json.loads(l)
                       for l in (run / "accepted_nodes.jsonl").read_text(encoding="utf-8").splitlines() if l}
        self._reading = json.loads((run / "reading.json").read_text(encoding="utf-8"))
        self._rules = {i: json.loads(t) for i, t in json.loads((FIX / "rules.json").read_text(encoding="utf-8")).items()}
        self.reset()

    def reset(self):
        run = self.tmp / RUN_ID
        self.view = View(opts=SimpleNamespace(laws=run / "laws" / "laws.jsonl", ontology=self.tmp / "ontology" / "ATOMS_train.md",
                                              definition_precedence=run / "definition_precedence.json", run_id=RUN_ID),
                         dir=run, nodes=copy.deepcopy(self._nodes), concepts=list(self._concepts))
        self.ledger = SimpleNamespace(entries={l: SimpleNamespace(nodes=list(n)) for l, n in self._ledger.items()})
        self.reading = copy.deepcopy(self._reading)
        self.rules = copy.deepcopy(self._rules)
        self.sets: dict = {}
        self.exported: list = []
        self.plain: dict = {}
        self.bodies: dict = {}
        self.operator_readings = self.tmp / "config" / "operator_readings.json"

    def with_rule_set(self):
        """The law reading `#requiredBy:halt` (its node, which smoke34 did not accept, given a record that
        declares nothing) and the export's real output for it and its members."""
        rs = json.loads((FIX / "rule_sets.json").read_text(encoding="utf-8"))
        self.rules.update({i: json.loads(t) for i, t in rs["rules"].items()})
        parsed = spec_render.parse_export("\n".join(rs["ruleset_lines"]) + "\nDONE\n")
        self.sets = parsed["sets"]
        self.view.nodes[SET_NODE] = {"node_id": SET_NODE, "law_refs": [], "segmentation": [], "narrowings": [], "compositions": []}
        self.ledger.entries[SET_LAW] = SimpleNamespace(nodes=[SET_NODE])

    def with_paragraph(self):
        """The law cut from paragraph (b) of a provision whose paragraph (a) is another law of the corpus
        (`PARA_LAW`), planned as its own node, whose rule value the rule-set fixture holds."""
        self.with_rule_set()
        self.ledger.entries[PARA_LAW] = SimpleNamespace(nodes=[PARA_NODE])

    def exporter(self, view, nodes):
        """The export's value for the targets: the fixture's rule values, the members of `sets`, the rules
        before expansion a test sets in `plain` and the concept bodies in `bodies`."""
        self.exported.append(list(nodes))
        reach = list(nodes) + sorted({m for r in nodes for ms in self.sets.get(r, {}).values() for m in ms} - set(nodes))
        return {"rules": {i: copy.deepcopy(self.rules[i]) for i in reach if i in self.rules},
                "sets": {r: copy.deepcopy(s) for r, s in self.sets.items() if r in reach},
                "missing": [i for i in reach if i not in self.rules],
                "plain": {i: copy.deepcopy(self.plain[i]) for i in reach if i in self.plain},
                "concepts": copy.deepcopy(self.bodies)}

    def patched(self):
        st = ExitStack()
        st.enter_context(mock.patch.object(spec_render, "CORE", self.tmp / "core"))
        st.enter_context(mock.patch.object(spec_render, "TEMPLATE", FIX / "review_spec.md"))
        st.enter_context(mock.patch.object(spec_render, "SCHEMA", FIX / "review_spec.schema.json"))
        st.enter_context(mock.patch.object(operator_readings, "PATH", self.operator_readings))
        return st

    def render(self, law, **kw):
        with self.patched():
            return spec_render.render(self.view, self.reading, self.ledger, law, {}, exporter=self.exporter, **kw)

    def onto(self):
        return spec_render.ontology(self.view.opts.ontology)

    def close(self):
        shutil.rmtree(self.tmp, ignore_errors=True)


def expected(law) -> str:
    return gzip.decompress((FIX / "expected" / f"S_{law}.md.gz").read_bytes()).decode()


def pilot() -> dict:
    return json.loads((FIX / "expected" / "pilot.json").read_text(encoding="utf-8"))


def rule_section(prompt, rid):
    """The text of one rule's section of the rules block (its heading up to the next heading)."""
    a = prompt.index(f"#### Rule {rid}\n")
    return prompt[a:prompt.index("\n#### ", a + 1)]


def shown_ids(prompt):
    """The ids the prompt names: in backticks, in a convention entry's heading, or opening a declaration's line
    of the readings block."""
    decl = prompt[prompt.index("Declarations the rules read"):prompt.index("Aggregates the rules name")]
    return set(re.findall(r"`([^`\n]+)`", prompt)) | set(re.findall(r"^#### \[([^\]\n]+)\] ", prompt, re.M)) | \
        set(re.findall(r"^- ((?:asm|int|fact)\.[^:\s]+): ", decl, re.M))


class Base(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.world = World()
        cls.renders = {law: cls.world.render(law) for law in PARITY}

    @classmethod
    def tearDownClass(cls):
        cls.world.close()

    def setUp(self):
        self.world.reset()

    def refused(self, law, code):
        with self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render(law)
        self.assertEqual(cm.exception.code, code, str(cm.exception))
        return cm.exception


#: The paths at the start of a rendered rule's lines (the index, read off the prompt).
PATH_LINE = re.compile(r"^\s*((?:app|obl|bind\[\d+\]|case\[\d+\])(?:\S| (?! ))*)  ", re.M)


def unrated(prompt) -> list[str]:
    return [rid for rid in re.findall(r"^#### Rule (\S+)$", prompt, re.M) if spec_render.NOT_RATED in rule_section(prompt, rid)]


def served_laws(world, r) -> list[dict]:
    laws = spec_render._laws(world.view)
    return [laws[i] for i, k in r.context["kinds"].items() if k == "law" and i != r.context["law_id"]]


def without_revision(world, law, r) -> str:
    """The prompt with what the precision revision adds taken out: the other laws served, the time note, the
    readings note, the judgement standards, every narrowing's approval and every concept mark, a status
    word back to `approved`."""
    p = r.prompt
    the_law = spec_render._laws(world.view)[law]
    p = p.replace(spec_render.law_block(the_law, served_laws(world, r)), spec_render.law_block(the_law), 1)
    p = p.replace(spec_render.RULES_HEAD + "\n\n" + spec_render.TIME_NOTE + "\n", spec_render.RULES_HEAD + "\n", 1)
    p = p.replace("\n\n" + spec_render.READINGS_NOTE + "\n", "\n", 1)
    p = re.sub(r"\n\n" + re.escape(spec_render.STANDARDS_HEAD) + r"(\n- on the words[^\n]*)+", "", p)
    p = re.sub(r"; (?:" + re.escape(spec_render.DECLARED) + r"|invokes the entry `[^`\n]+` \(status: [^)\n]*\))$", "", p, flags=re.M)
    p = re.sub(r"  \[body of concept [^\]\n]*\]$", "", p, flags=re.M)
    return p.replace("(status: approved by the operator)", "(status: approved)")


def pilot_forward(prompt, old) -> str:
    """The pilot's prompt with each node the revision does not rate shown as the revision shows it."""
    for rid in unrated(prompt):
        old = old.replace(rule_section(old, rid), rule_section(prompt, rid), 1)
    return old


class Parity(Base):
    """The production render of the fixture laws keeps the pilot's reviewed renders (round 19 of the smoke34
    pilot, carried to the fixture's template and schema and to the law block's part-marks note) and adds only what the precision revision adds: with those additions taken out, and each node not
    rated replaced by its heading and role line in the pilot's prompt, the two prompts are byte-identical;
    the context is the pilot's (its six keys) once the laws served, the aliases and the parameters are taken
    out and the index is read off the pilot's prompt; only `closure` is new."""

    def test_pilot_digests(self):
        p = pilot()
        for law in PARITY:
            self.assertEqual(hashlib.sha256(expected(law).encode()).hexdigest(), p[law]["prompt_sha256"], law)

    def test_prompts_identical_but_for_the_revision(self):
        for law in PARITY:
            r = self.renders[law]
            self.assertEqual(without_revision(self.world, law, r), pilot_forward(r.prompt, expected(law)), law)
            self.assertEqual((r.request_sha, r.bytes), (spec_render.sha(r.prompt), len(r.prompt.encode())), law)
            self.assertEqual(r.defects, [])
        self.assertEqual(unrated(self.renders["LAW-23"].prompt), ["LAW_23_o1"])
        self.assertEqual([unrated(self.renders[law].prompt) for law in PARITY if law != "LAW-23"], [[]] * 3)

    def test_context_identical_but_for_the_revision(self):
        p = pilot()
        for law in PARITY:
            ctx = dict(self.renders[law].context)
            closure = ctx.pop("closure")
            served = {l["id"] for l in served_laws(self.world, self.renders[law])}
            ctx.pop("aliases"), ctx.pop("params"), ctx.pop("concepts")          # fields added after the pilot
            self.assertEqual(ctx.pop("operator_entries"), {}, law)
            added = served | {i for i, k in ctx["kinds"].items() if k == "declaration"}
            ctx["sources"] = {i: t for i, t in ctx["sources"].items() if i not in added}
            ctx["kinds"] = {i: k for i, k in ctx["kinds"].items() if i not in added}
            old = expected(law)
            ctx["index"] = [{"rule": rid, "path": x} for rid in re.findall(r"^#### Rule (\S+)$", old, re.M)
                            for x in PATH_LINE.findall(rule_section(old, rid))]
            self.assertEqual(hashlib.sha256(json.dumps(ctx, sort_keys=True, ensure_ascii=False).encode()).hexdigest(),
                             p[law]["spec_context_sha256"], law)
            self.assertEqual(closure, {**p[law]["closure"], "sets": {}}, law)
            self.assertEqual(ctx["version"], f"{law}@{RUN_ID}")


#: The sha256 of each fixed text as the operator approved it, as a file ending in one newline.
READINGS_NOTE_SHA = "b41349e249c1ada4063f4797250a2dddca15f8724691cb8fbdd1ae3d8624308e"
TIME_NOTE_SHA = "a44c7d7572d1f9867b7fcae1c6ca3ffb64eba0b3679a17bfd57bd19991fc82f6"
LAW_NOTE_SHA = "b8140ee539e60ca622a4901dd69c8294c057ea0b4149e67282d831e604f2682b"


class FixedTexts(Base):
    """The readings note opens the readings block, the time note follows the rules block's head and the part-marks
    note follows the law block's heading, each byte for byte the approved text."""

    def test_digests(self):
        self.assertEqual(hashlib.sha256((spec_render.READINGS_NOTE + "\n").encode()).hexdigest(), READINGS_NOTE_SHA)
        self.assertEqual(hashlib.sha256((spec_render.TIME_NOTE + "\n").encode()).hexdigest(), TIME_NOTE_SHA)
        self.assertEqual(hashlib.sha256((spec_render.LAW_NOTE + "\n").encode()).hexdigest(), LAW_NOTE_SHA)

    def test_law_note_opens_the_law_block(self):
        """The part-marks note follows the law block's heading, once, before the law's source line."""
        for law, r in self.renders.items():
            self.assertEqual(r.prompt.count(spec_render.LAW_NOTE), 1, law)
            self.assertIn(f"### The law (status: posted)\n\n{spec_render.LAW_NOTE}\n\nSource id `{law}`: ", r.prompt, law)

    def test_placed_byte_for_byte(self):
        for law, r in self.renders.items():
            p = r.prompt
            self.assertEqual(p.count(spec_render.TIME_NOTE), 1, law)
            self.assertIn(spec_render.RULES_HEAD + "\n\n" + spec_render.TIME_NOTE + "\n\n#### Rule ", p, law)
            self.assertIn("### The rules' parameters, declarations, aggregates and approved abstractions\n\n" + spec_render.READINGS_NOTE +
                          "\n\nParameters the rules name:\n", p, law)
            self.assertTrue(r.rules.startswith(spec_render.RULES_HEAD + "\n\n" + spec_render.TIME_NOTE + "\n"), law)


class Standards(Base):
    """Each judgement standard a rated node's record operationalizes is shown by the words of its span, the ids
    that carry it and the parameters it reads, as declared by the rule; never its convention or its standard
    text. Words of no law of the node refuse the render."""

    def test_claim_parts_only(self):
        rec = self.world.view.nodes["LAW_20_1"]
        op = rec["operationalizations"][0]
        words = next(x["text"] for x in rec["segmentation"] if x["id"] == op["span"])
        sec = rule_section(self.renders["LAW-20-1"].prompt, "LAW_20_1")
        self.assertIn("\n\n" + spec_render.STANDARDS_HEAD + "\n", sec)
        self.assertIn(f'- on the words: "{spec_render.flat(words)}"; carried by ' + ", ".join(f"`{c}`" for c in op["concepts"]) +
                      "; reads the parameters " + ", ".join(op["params"]) + "\n", sec)
        for law, r in self.renders.items():
            for rec in self.world.view.nodes.values():
                for o in rec.get("operationalizations") or []:
                    self.assertNotIn(spec_render.flat(o["convention"]), spec_render.flat(r.prompt), law)
        self.assertNotIn(spec_render.STANDARDS_HEAD, rule_section(self.renders["LAW-22-1a"].prompt, "LAW_22_1a"))

    def test_words_of_no_law_refused(self):
        rec = self.world.view.nodes["LAW_20_1"]
        rec["segmentation"].append({"id": "Z9", "text": "words of no law at all", "role": "standard"})
        rec["operationalizations"].append({"span": "Z9", "concepts": ["kin.speed"], "params": [], "standard": "x", "convention": "y"})
        e = self.refused("LAW-20-1", "render_defect")
        self.assertEqual(e.defects, [{"kind": "standard_not_shown", "rule": "LAW_20_1", "standard": 1, "span": "Z9",
                                      "why": "the span's text is not in the text of the node's own laws"}])


class Approvals(Base):
    """Every narrowing shows its approval: the entry it invokes with the operator's status, or declared by the
    rule; every status of the readings is proposed or approved by the operator."""

    def test_narrowings(self):
        for law, r in self.renders.items():
            for line in re.findall(r"^- \S+.* on the words.*$", r.prompt, re.M):
                if line.startswith("- on the words"):
                    continue
                self.assertTrue(line.endswith("; " + spec_render.DECLARED), (law, line))
        onto = self.world.onto()
        row = sorted(spec_render.catalogue_rows(onto))[0]
        rec = self.world.view.nodes["LAW_20_1"]
        rec["narrowings"].append({"span": "a2", "kind": "abstraction", "abstraction": row, "why": "w"})
        self.world.rules["LAW_20_1"]["abstractions"] = [row]
        sec = rule_section(self.world.render("LAW-20-1").prompt, "LAW_20_1")
        self.assertIn(f"- abstraction (abstraction `{row}`) on the words: ", sec)
        self.assertIn(f"; invokes the entry `{row}` (status: approved by the operator)\n", sec)
        self.assertEqual(spec_render.approval("x", {}), "invokes the entry `x` (status: no approved entry)")

    def test_reading_statuses(self):
        r = self.renders["LAW-20-1"]
        blk = r.prompt[r.prompt.index("### The rules' parameters"):]
        self.assertIn("(status: proposed)", blk)
        p = next(x for x in self.world.reading["params"] if x["name"] in r.prompt and x.get("proposed"))
        del p["proposed"]
        blk = (lambda q: q[q.index("### The rules' parameters"):])(self.world.render("LAW-20-1").prompt)
        self.assertIn(f"- {p['name']} = {spec_render.shown_value(p)} (status: approved by the operator)\n", blk)


class Params(Base):
    """`params` is [{name, shown}] of every parameter line with a value, `shown` exactly as the line shows the
    value and the unit; a parameter without a value has no entry."""

    def lines(self, prompt):
        blk = prompt[prompt.index("Parameters the rules name:\n"):prompt.index("\n\nDeclarations the rules read")]
        return [{"name": n, "shown": v} for n, v in re.findall(r"^- (\S+) = (.*) \(status: [^()]*\)$", blk, re.M)]

    def test_entries_are_the_lines(self):
        for law, r in self.renders.items():
            self.assertEqual(r.context["params"], self.lines(r.prompt), law)
            self.assertTrue(r.context["params"], law)
        shown = {p["name"]: p["shown"] for p in self.renders["LAW-20-1"].context["params"]}
        self.assertEqual(shown["p.at_rest_speed_tolerance"], "0.1 m/s")

    def test_without_value_or_unit(self):
        r = self.renders["LAW-20-1"]
        name = r.context["params"][0]["name"]
        self.world.reading["params"] = [p for p in self.world.reading["params"] if p["name"] != name]
        r2 = self.world.render("LAW-20-1")
        self.assertIn(f"- {name} (no value in the reading)\n", r2.prompt)
        self.assertNotIn(name, [p["name"] for p in r2.context["params"]])
        self.assertEqual(r2.context["params"], self.lines(r2.prompt))
        self.assertEqual(spec_render.shown_value({"value": 2, "unit": ""}), "2")

    def test_proposals_shown_in_a_copy_runs_order(self):
        reading = {"params": [{"name": "p.z"}, {"name": "p.d", "proposed": "x"}, {"name": "p.a"}, {"name": "p.b", "proposed": "y"}],
                   "declarations": [{"id": "int.b"}, {"id": "asm.a"}], "aggregates": []}
        shown = review_spec.shown_reading(reading)
        self.assertEqual([p["name"] for p in shown["params"]], ["p.z", "p.a", "p.b", "p.d"])
        self.assertEqual(shown["declarations"], reading["declarations"])
        self.assertEqual(review_spec.shown_reading(shown), shown)

    def test_an_appended_proposal_changes_no_request(self):
        names = [p["name"] for p in self.renders["LAW-20-1"].context["params"]]
        self.assertGreater(len(names), 1)
        proposed = [p for p in self.world.reading["params"] if p.get("proposed") and p["name"] in names]
        self.assertTrue(proposed)
        given = copy.deepcopy(self.world.reading)
        self.world.reading = review_spec.shown_reading(given)
        before = {law: self.world.render(law).prompt for law in self.renders}
        moved = [p for p in given["params"] if p["name"] != proposed[0]["name"]] + [proposed[0]]
        self.world.reading = review_spec.shown_reading({**given, "params": moved})
        for law in self.renders:
            self.assertEqual(self.world.render(law).prompt, before[law], law)

    def test_reviewer_shows_the_ordered_reading(self):
        reading = {"params": [{"name": "p.b", "proposed": "x"}, {"name": "p.a", "proposed": "y"}], "aggregates": [], "declarations": None}
        with mock.patch.object(spec_render, "render") as render:
            review_spec.Spec().prepare("view", reading, "ledger", "LAW-20-1", {})
        self.assertEqual(render.call_args.args[1], review_spec.shown_reading(reading))
        self.assertEqual([p["name"] for p in render.call_args.args[1]["params"]], ["p.a", "p.b"])


class ServedLaws(Base):
    """The text of every other law a rated rule of the closure is written for is a source of kind law, shown
    after the law under its source id, once."""

    def test_composed_rule_law_shown_and_a_source(self):
        r = self.renders["LAW-22-1a"]
        law23 = spec_render._laws(self.world.view)["LAW-23"]
        self.assertEqual((r.context["kinds"]["LAW-23"], r.context["sources"]["LAW-23"]), ("law", law23["text"]))
        self.assertEqual(r.prompt.count(law23["text"]), 1)
        law_part = r.prompt[:r.prompt.index("### Definitions")]
        self.assertIn(f"Source id `LAW-23`:\n\n**LAW-23** — {law23['title']} ({law23['source']})\n\n{law23['text']}", law_part)
        self.assertLess(law_part.index("**LAW-22-1a**"), law_part.index("**LAW-23**"))
        for law in ("LAW-20-1", "LAW-23", "LAW-27-2a"):
            self.assertEqual([i for i, k in self.renders[law].context["kinds"].items() if k == "law"], [law])

    def test_unrated_and_member_rules_serve_nothing(self):
        """LAW-23's plan permission is not rated, so a second law it names is not shown; a rule-set member's
        laws are not shown either."""
        self.world.view.nodes["LAW_23_o1"]["law_refs"] = ["LAW-23", "LAW-20-1"]
        r = self.world.render("LAW-23")
        self.assertEqual([i for i, k in r.context["kinds"].items() if k == "law"], ["LAW-23"])
        self.world.reset()
        self.world.with_rule_set()
        r = self.world.render(SET_LAW)
        self.assertEqual([i for i, k in r.context["kinds"].items() if k == "law"], [SET_LAW])


class NotRated(Base):
    """A permission of the plan that no rule the law's verdict reads composes is shown by its heading and the
    line `not composed: not rated` only; none of its paths is indexed or aliased. Composed, it is rated."""

    def test_uncomposed_permission(self):
        r = self.renders["LAW-23"]
        self.assertEqual(rule_section(r.prompt, "LAW_23_o1"), "#### Rule LAW_23_o1\n\n" + spec_render.NOT_RATED + "; a permission)\n")
        self.assertFalse([x for x in r.context["index"] if x["rule"] == "LAW_23_o1"])
        self.assertFalse([x for x in r.context["aliases"] if x["rule"] == "LAW_23_o1"])
        self.assertIn("LAW_23_o1", r.context["closure"]["nodes"])
        r = self.renders["LAW-22-1a"]
        self.assertTrue([x for x in r.context["index"] if x["rule"] == "LAW_23_o1"])
        self.assertNotIn(spec_render.NOT_RATED, r.prompt)

    def test_rated_nodes(self):
        entry = {"roots": ["R"], "shown": ["R", "P", "Q", "M", "X"], "permissions": ["P", "Q"]}
        deps = {"R": ["Q"], "P": ["X"], "Q": [], "X": []}
        self.assertEqual(spec_render.rated_nodes(entry, deps, {"M": [("#s", "Q")], "X": []}), ["R", "Q", "M"])
        self.assertEqual(spec_render.rated_nodes(entry, deps, {"M": [("#s", "P")]}), ["R", "Q"])


class Aliases(Base):
    """One alias for each quantifier and time-wrapper node, `<its path>.<construct>`, naming that node's path;
    none equals a canonical path, none is shared, and `not`, `always`, `eventually`, `rises` get none."""

    def test_fixture_aliases(self):
        r = self.renders["LAW-23"]
        self.assertIn({"rule": "LAW_23_o2", "alias": "app.and[0].exists_region(highway h)", "path": "app.and[0]"}, r.context["aliases"])
        for law, r in self.renders.items():
            canon = {(x["rule"], x["path"]) for x in r.context["index"]}
            for a in r.context["aliases"]:
                self.assertIn((a["rule"], a["path"]), canon, (law, a))
                self.assertNotIn((a["rule"], a["alias"]), canon, (law, a))
            got = [(a["rule"], a["alias"]) for a in r.context["aliases"]]
            self.assertEqual(len(got), len(set(got)), law)

    def test_one_per_node(self):
        atom = {"atom": "kin_stopped", "args": [{"var": "s"}], "params": []}
        length = {"lit": {"num": 2, "den": 1}, "unit": "second"}
        f = {"and": [{"not": {"exists_region": {"lit": "lane"}, "var": "l", "body": atom}},
                     {"always": {"eventually": {"rises": atom}}},
                     {"forall_user": "u", "body": {"until": [atom, atom]}},
                     {"since": [atom, atom]},
                     {"holds_for": "time", "length": length, "subject": "s", "body": atom},
                     {"within": "time", "length": length, "subject": "s", "body": atom},
                     {"at_last": "time", "length": length, "subject": "s", "when": atom, "body": atom},
                     {"until_within": "time", "length": length, "subject": "s", "hold": atom, "reach": atom},
                     {"duration_within": atom, "length": length, "step": length, "op": "ge", "bound": length},
                     {"defined_when": atom, "body": atom}]}
        _t, idx = spec_render.render_formula(f, "obl")
        got = {a["alias"]: a["path"] for a in spec_render.aliases("R", idx)}
        self.assertEqual(got, {"obl.and[0].not.exists_region(lane l)": "obl.and[0].not", "obl.and[2].forall_user(u)": "obl.and[2]",
                               "obl.and[2].forall_user(u).body.until": "obl.and[2].forall_user(u).body",
                               "obl.and[3].since": "obl.and[3]", "obl.and[4].holds_for": "obl.and[4]",
                               "obl.and[5].within": "obl.and[5]", "obl.and[6].at_last": "obl.and[6]",
                               "obl.and[7].until_within": "obl.and[7]", "obl.and[8].duration_within": "obl.and[8]"})
        self.assertFalse(set(got) & set(idx))

    def test_ambiguous_or_canonical_dropped(self):
        with mock.patch.object(spec_render, "alias_step", lambda f: f.get("s")):
            self.assertEqual(spec_render.aliases("R", {"a.x": {"s": "y"}, "a": {"s": "x.y"}, "b": {"s": "z"}}),
                             [{"rule": "R", "alias": "b.z", "path": "b"}])
            self.assertEqual(spec_render.aliases("R", {"a": {"s": "b"}, "a.b": {}}), [])


class ConceptMarks(Base):
    """Each line whose node is a concept's expanded body ends with the concept's id, outermost first; an
    operand flattened out of a concept's `and` carries it too; the paths and the index do not change."""

    def test_real_export(self):
        got = spec_render.parse_export("".join(CONCEPT_EXPORT))
        rule = {k: v for k, v in got["rules"]["T_1"].items() if k in spec_render.SPEC_FIELDS}
        names = {c.replace(".", "_"): c for c in got["concepts"]}
        text, idx, _ = spec_render.render_node(rule, None, got["plain"]["T_1"], got["concepts"], names)
        plain_text, plain_idx, _ = spec_render.render_node(rule)
        self.assertIn("\n  app.and[0]  kin_stopped(s)  [body of concept drv.x.a; body of concept drv.y.b]\n", text)
        self.assertIn("\n  app.and[1]  EXISTS road user u#0:  [body of concept drv.x.a]\n", text)
        self.assertIn("\n    app.and[1].exists_user(u#0).body  rel_occupies(s, u#0)\n", text)
        self.assertIn("\n  app.and[2]  kin_moving(s)\n", text)
        self.assertIn("\n  obl.always  kin_stopped(s)  [body of concept drv.y.b]\n", text)
        self.assertEqual(list(idx), list(plain_idx))
        self.assertEqual(re.sub(r"  \[body of concept [^\]]*\]$", "", text, flags=re.M), plain_text)

    def test_in_a_rendered_law(self):
        """A fixture rule written with a concept call in place of one conjunct of its applicability."""
        rule = self.world.rules["LAW_20_1"]
        k = next(i for i, c in enumerate(rule["applicability"]["and"]) if set(c) != {"and"})
        part = rule["applicability"]["and"][k]
        plain = copy.deepcopy(rule)
        plain["applicability"]["and"][k] = {"derived": "drv_test_part", "args": [{"var": "s"}], "params": []}
        self.world.plain, self.world.bodies = {"LAW_20_1": plain}, {"drv.test.part": copy.deepcopy(part)}
        r = self.world.render("LAW-20-1")
        self.assertRegex(rule_section(r.prompt, "LAW_20_1"), rf"\n  app\.and\[{k}\]  [^\n]*  \[body of concept drv\.test\.part\]\n")
        self.assertEqual(r.prompt.count("[body of concept "), 1)
        self.assertEqual(r.context["index"], self.renders["LAW-20-1"].context["index"])

    def test_unexpanded_call_or_other_shape_marks_nothing(self):
        call = {"derived": "drv_c", "args": [{"var": "s"}], "params": []}
        self.assertEqual(spec_render.concept_marks(call, dict(call), {}, {"drv_c": "drv.c"}), {})
        self.assertEqual(spec_render.concept_marks({"not": call}, {"always": "tt"}, {}, {"drv_c": "drv.c"}), {})
        self.assertEqual(spec_render.concept_marks({"and": [call, call]}, {"and": ["tt", "tt"]}, {}, {"drv_c": "drv.c"}), {})
        prim = {"derived": "prim_x", "args": [], "params": []}
        self.assertEqual(spec_render.concept_marks(prim, "tt", {}, {"prim_x": "prim.x"}), {})


class Exemption(Base):
    def test_permission_only_law_refused_before_export(self):
        self.refused(EXEMPT, "permission_exempt")
        self.assertEqual(self.world.exported, [])

    def test_a_permission_plan_is_never_rendered(self):
        """A permission plan with a segment that is not the law's words is still not rendered: whether it
        holds the exemption is the review's alone (`behaviour_review.exempt_row`), which records it
        `spec_incomplete` with no call."""
        rec = self.world.view.nodes["LAW_24_12a"]
        rec["segmentation"] = list(rec.get("segmentation") or []) + [{"id": "X9", "text": "words of no law at all"}]
        self.refused(EXEMPT, "permission_exempt")
        self.assertEqual(self.world.exported, [])

    def test_the_renderer_holds_no_exemption_rule_of_its_own(self):
        self.assertFalse(hasattr(spec_render, "permission_exempt"))

    def test_empty_plan_is_a_defect(self):
        self.world.ledger.entries[EXEMPT].nodes = []
        e = self.refused(EXEMPT, "render_defect")
        self.assertEqual(e.defects, [{"kind": "plan_empty", "law": EXEMPT}])
        self.assertEqual(self.world.exported, [])


class Rendering(Base):
    def test_roots_first_with_role_lines(self):
        for law, r in self.renders.items():
            c = r.context["closure"]
            heads = re.findall(r"^#### Rule (\S+)$", r.prompt, re.M)
            self.assertEqual(heads, c["roots"] + [i for i in c["nodes"] if i not in c["roots"]], law)
            for rid in heads:
                line = rule_section(r.prompt, rid).split("\n")[2]
                if rid in c["roots"]:
                    self.assertEqual(line, "(root: the law's verdict joins this rule's verdict)", (law, rid))
                elif (law, rid) == ("LAW-23", "LAW_23_o1"):
                    self.assertEqual(line, spec_render.NOT_RATED + "; a permission)")
                else:
                    self.assertTrue(line.startswith(("(composed: not a root; read by rule ", "(not a root: ")), (law, rid))
                    self.assertTrue(line.endswith("; a permission)"), (law, rid))
        self.assertIn("#### Rule LAW_23_o1\n\n(composed: not a root; read by rule LAW_22_1a through a composition; "
                      "its own verdict does not join the law's; a permission)\n", self.renders["LAW-22-1a"].prompt)

    def test_narrowing_dedup(self):
        """213_1: five record narrowings and one rule-value narrowing equal to one of them by the gate's key."""
        sec = rule_section(self.renders["LAW-20-1"].prompt, "LAW_20_1")
        self.assertEqual(len(re.findall(r"^- \S+.* on the words", sec, re.M)), 5)
        rec = {"narrowings": [{"span": "A1", "kind": "reading", "why": "w  one", "category": None},
                              {"span": "A2", "kind": "observable_reading", "category": "status", "why": "w2"}]}
        rule = {"id": "N", "laws": ["L"], "residues": ["r"],
                "narrowings": [{"span": "A1", "kind": "reading", "why": "w one"},
                               {"span": "A1", "kind": "reading", "why": "other words"},
                               {"span": "A2", "kind": "observable_reading", "why": "w2"}]}
        out, counts = spec_render.disclosed_rule(rule, rec)
        self.assertEqual(out["narrowings"], [{"span": "A1", "kind": "reading"},
                                             {"span": "A2", "kind": "observable_reading", "category": "status"},
                                             {"span": "A1", "kind": "reading"}])
        self.assertEqual(counts, {"record": 2, "rule_value": 3, "rule_value_added": 1, "shown": 3})
        self.assertNotIn("residues", out)
        self.assertEqual(spec_render.narrowing_key(rule["narrowings"][0]), gate.narrowing_key(rec["narrowings"][0]))

    def test_narrowings_checked_against_own_law(self):
        """A composed node's narrowing is shown on its own law's words, named by that law; words of no law
        of the node refuse the render. In LAW-23 the same node is not rated: its narrowings are neither
        shown nor checked."""
        rec = self.world.view.nodes["LAW_23_o1"]
        u2 = next(s for s in rec["segmentation"] if s["id"] == "U2")
        rec["narrowings"] = [{"span": "U2", "kind": "reading", "why": "x"}]
        r = self.world.render("LAW-22-1a")
        self.assertIn(f'- reading on the words of LAW-23: "{spec_render.flat(u2["text"])}"; {spec_render.DECLARED}\n',
                      rule_section(r.prompt, "LAW_23_o1"))
        rec["narrowings"].append({"span": "U9", "kind": "reading", "why": "y"})
        rec["segmentation"].append({"id": "U9", "text": "words of no law at all", "role": "condition"})
        e = self.refused("LAW-22-1a", "render_defect")
        self.assertEqual(e.defects, [{"kind": "narrowing_not_shown", "rule": "LAW_23_o1", "narrowing": 1, "span": "U9",
                                      "why": "the span's text is not in the text of the node's own laws"}])
        r = self.world.render("LAW-23")
        self.assertNotIn("on the words", rule_section(r.prompt, "LAW_23_o1"))

    def test_fact_rule_case_and_primitives(self):
        p = self.renders["LAW-27-2a"].prompt
        self.assertRegex(p, r"\n\s+app\.and\[0\]\.not  declared fact fact\.conduct_required_by_emergency\(s\)\n")
        self.assertIn("| `prim.conditions_hold` |", p)
        p = self.renders["LAW-22-1a"].prompt
        self.assertIn("  case case[0] of rule LAW_23_o1 holds (its binder s is s)\n", p)
        self.assertIn("case[0]  PERMITS", rule_section(p, "LAW_23_o1"))
        self.assertIn("  primitive prim_closest_approach_within(s, v; params param<p.conflict_horizon>)\n", p)
        grounding = p[p.index("#### Grounding retrieved for the rules"):p.index("### The rules' parameters")]
        self.assertIn("| `prim.closest_approach_within` |", grounding)
        for law, r in self.renders.items():
            block = r.prompt[r.prompt.index("### The formalized rules"):r.prompt.index("#### Grounding retrieved for the rules")]
            self.assertNotIn('{"', block, law)
            for name in set(re.findall(r"primitive (prim_[a-z_]+)\(", r.prompt)):
                self.assertIn(f"| `{name.replace('_', '.', 1)}` |", r.prompt[r.prompt.index("#### Grounding retrieved"):], (law, name))

    def test_other_leaves(self):
        leaf = spec_render.leaf
        self.assertEqual(leaf({"fact": "fact.x", "args": [{"var": "s"}, {"var": "r"}]}), "declared fact fact.x(s, r)")
        self.assertEqual(leaf({"rule_case": "R", "case": "case[1]", "map": {"s": "v", "b": "w"}}),
                         "case case[1] of rule R holds (its binder s is v, b is w)")
        self.assertEqual(leaf({"derived": "drv_c", "args": [{"var": "s"}], "params": []}), "concept drv_c(s)")
        self.assertEqual(leaf({"rule": "R", "map": {"s": "v"}}),
                         "rule R is complied with (its binder s is v); a rule not engaged counts as complied with")
        self.assertEqual(leaf({"rule_applies": "R", "map": {"s": "v"}}),
                         "rule R is engaged (its binders' classes and its applicability hold) (its binder s is v)")
        self.assertEqual(leaf({"required_by": "halt", "who": "s"}),
                         "rule set #requiredBy:halt: a case requiring halt of some member holds, with s its subject")
        for scope, sid in (("every", "#lawful:every"), ({"subject_class": "A::x"}, "#lawful:class:A::x"),
                           ({"as_class": "A::x"}, "#lawful:as:A::x"), ({"purpose": "standing_or_parking"}, "#lawful:purpose:standing_or_parking"),
                           ({"as_class": "A::x", "purpose": "device_instruction"}, "#lawful:aspurpose:device_instruction:A::x")):
            self.assertEqual(leaf({"lawful": scope, "who": "b"}), f"rule set {sid}: b complies with every member engaged for it")
        f = {"duration_within": {"atom": "kin_stopped", "args": [{"var": "s"}], "params": []}, "length": {"param": "p.w"},
             "step": {"lit": {"num": 1, "den": 2}, "unit": "second"}, "op": "ge", "bound": {"param": "p.b"}}
        text, idx = spec_render.render_formula(f, "obl")
        self.assertEqual(text.split("\n"), [
            "obl  DURATION_WITHIN length param<p.w> step 1/2 second: the time the body held in the window behind, as the samples "
            "show it, >= param<p.b>", "  obl.duration_within.body  kin_stopped(s)"])
        self.assertEqual(sorted(idx), ["obl", "obl.duration_within.body"])


#: `definedWhen pre body` as Core's export writes it, with the guard the run's rules use on a signal's state.
SIGNAL_KNOWN = {"not": {"atom": "dev_traffic_signal_shows", "args": [{"var": "d"}, {"lit": "unknown"}], "params": []}}


def defined_when(pre, body):
    return {"defined_when": pre, "body": body}


class DefinedWhen(Base):
    """`definedWhen pre body`: the condition and the body are both children, each shown on its own line with
    its own path, so every location of either is in the index; the label states Core's reading (the body
    where the condition holds, unknown where it fails or is unknown)."""

    def test_condition_and_body_shown(self):
        f = defined_when(SIGNAL_KNOWN, {"atom": "kin_stopped", "args": [{"var": "s"}], "params": []})
        text, idx = spec_render.render_formula(f, "obl")
        self.assertEqual(text.split("\n"), [f"obl  {spec_render.DEFINED_WHEN}",
                                            "  obl.defined_when.when  NOT",
                                            '    obl.defined_when.when.not  dev_traffic_signal_shows(d, "unknown")',
                                            "  obl.defined_when.body  kin_stopped(s)"])
        self.assertEqual(sorted(idx), ["obl", "obl.defined_when.body", "obl.defined_when.when", "obl.defined_when.when.not"])
        self.assertNotIn('{"', text)
        self.assertEqual(spec_render.inline(f), f'{spec_render.DEFINED_WHEN} (NOT (dev_traffic_signal_shows(d, "unknown")); kin_stopped(s))')

    def test_body_of_a_constant_is_still_shown(self):
        """The real rules' shape: a guard on a known signal state over TRUE or FALSE; the constant is a line of its own."""
        for const, word in (("tt", "TRUE"), ("ff", "FALSE")):
            text, idx = spec_render.render_formula({"and": [defined_when(SIGNAL_KNOWN, const), {"atom": "st_intersection",
                                                                                              "args": [{"var": "i"}], "params": []}]}, "app")
            self.assertIn(f"    app.and[0].defined_when.body  {word}", text.split("\n"))
            self.assertIn("app.and[0].defined_when.when.not", idx)

    def test_nested(self):
        """A definedWhen in the condition and in the body of another: every part of each is shown and indexed."""
        inner = defined_when({"atom": "st_intersection", "args": [{"var": "i"}], "params": []},
                             {"atom": "kin_stopped", "args": [{"var": "s"}], "params": []})
        f = defined_when(defined_when(SIGNAL_KNOWN, "tt"), {"or": [inner, "ff"]})
        text, idx = spec_render.render_formula(f, "obl")
        want = ["obl", "obl.defined_when.when", "obl.defined_when.when.defined_when.when", "obl.defined_when.when.defined_when.when.not",
                "obl.defined_when.when.defined_when.body", "obl.defined_when.body", "obl.defined_when.body.or[0]",
                "obl.defined_when.body.or[0].defined_when.when", "obl.defined_when.body.or[0].defined_when.body",
                "obl.defined_when.body.or[1]"]
        self.assertEqual(list(idx), want)
        self.assertEqual([l.strip().split("  ")[0] for l in text.split("\n")], want)
        self.assertEqual(text.count(spec_render.DEFINED_WHEN), 3)
        self.assertNotIn('{"', text)
        term = {"cond": f, "then": {"param": "p.a"}, "else": {"param": "p.b"}}          # inside a term: written inline, both parts
        self.assertEqual(spec_render.term(term).count(spec_render.DEFINED_WHEN), 3)
        self.assertIn('dev_traffic_signal_shows(d, "unknown")', spec_render.term(term))

    def test_in_a_rendered_law(self):
        """A fixture rule whose obligation is guarded: the rule's section shows the label, the condition and the body,
        and the context's index is every rendered location, the condition's among them."""
        rule = self.world.rules["LAW_20_1"]
        rule["obligation"] = defined_when(SIGNAL_KNOWN, rule["obligation"])
        r = self.world.render("LAW-20-1")
        sec = rule_section(r.prompt, "LAW_20_1")
        self.assertIn(f"\nobl  {spec_render.DEFINED_WHEN}\n  obl.defined_when.when  NOT\n"
                      '    obl.defined_when.when.not  dev_traffic_signal_shows(d, "unknown")\n  obl.defined_when.body  ', sec)
        paths = [x["path"] for x in r.context["index"] if x["rule"] == "LAW_20_1"]
        self.assertTrue({"obl", "obl.defined_when.when", "obl.defined_when.when.not", "obl.defined_when.body"} <= set(paths))
        body = [p for p in paths if p.startswith("obl.defined_when.body.")]
        old = [p for p in self.renders["LAW-20-1"].context["index"] if p["rule"] == "LAW_20_1" and p["path"].startswith("obl.")]
        self.assertEqual(body, ["obl.defined_when.body" + p["path"][3:] for p in old])         # the body's every location
        want = re.findall(r"^\s*((?:app|obl|bind\[\d+\]|case\[\d+\])(?:\S| (?! ))*)  ", sec, re.M)
        self.assertEqual(paths, want)
        grounding = r.prompt[r.prompt.index("#### Grounding retrieved for the rules"):]
        self.assertIn("| `dev.traffic_signal` |", grounding)                            # the condition's atom is grounded

    def test_unknown_construct_in_either_part_refused(self):
        for f in (defined_when({"no_such_construct": 1}, "tt"), defined_when(SIGNAL_KNOWN, {"no_such_construct": 1})):
            self.world.reset()
            self.world.rules["LAW_20_1"]["obligation"] = f
            e = self.refused("LAW-20-1", "render_defect")
            self.assertEqual([d["kind"] for d in e.defects], ["construct_rendered_as_json"])


class Approved(Base):
    def test_smoke34_set(self):
        onto = self.world.onto()
        approved = spec_render.approved_entries(onto)
        titles = {i: t for _n, i, t, _x in spec_render.convention_entries(onto)}
        self.assertEqual(sorted(approved, key=APPROVED_S34.index), APPROVED_S34)
        self.assertEqual([titles[i] for i in SHOWN_ONLY_S34],
                         ["opening of section 8", "Concepts", "Dataset fields", "Approved abstractions with partial coverage"])
        for law, r in self.renders.items():
            self.assertEqual(r.context["approved"], approved, law)
            for i in SHOWN_ONLY_S34:
                self.assertNotIn(i, r.context["approved"])
                self.assertIn(f"#### [{i}] {titles[i]}", r.prompt)

    def test_current_ontology_list(self):
        """The tree's training ontology: the smoke34 titles, the distance read along a carrier, the marks of a blind
        pedestrian, adjacent intersections along a way, why a device shows what it shows, the sign a speed limit
        beacon belongs to, animals on a way, a distance to a fire station and a distance to a control device, each
        heading exactly one entry; the opening, concepts, dataset fields and the catalogue's
        opening not approved."""
        f = paths.REPO / "ontology" / "ATOMS_train.md"
        onto = spec_render.ontology(f)
        self.assertEqual(onto["sha256"], "4921e378ae642603b299d78de509987f9364a9bb41370f765511abdf40885ae1")
        self.assertIsNone(spec_render.ontology_refusal(f))
        titles = spec_render.approved_titles(onto)
        added = ("A distance read along a carrier", "Marks of a blind pedestrian", "Adjacent intersections along a way",
                 "Why a device shows what it shows", "The sign a speed limit beacon belongs to", "Animals on a way",
                 "A distance to a fire station", "A distance to a control device")
        self.assertEqual(titles, spec_render.APPROVED_TITLES_BY_ONTOLOGY["8238931521385d6104c91cdc503eb4a777a1bbb7cbc03074c3598fc0db47436d"]
                         + added)
        by_title = {t: i for _n, i, t, _x in spec_render.convention_entries(onto)}
        approved = spec_render.approved_entries(onto)
        for t in added:
            self.assertIn(by_title[t], approved, t)
        for t in ("opening of section 8", "Concepts", "Dataset fields", "Approved abstractions with partial coverage"):
            self.assertNotIn(by_title[t], approved, t)

    def test_section9_titles_bound_to_one_ontology(self):
        """The blind pedestrian's marks and adjacent intersections are approved for the digests of the training ontologies
        that hold both entries only: smoke34's list and the earlier ontology's list keep their titles, smoke34's ontology approves
        neither, and the same text under another digest has no list. S reads each entry's own text."""
        two = ("Marks of a blind pedestrian", "Adjacent intersections along a way")
        lists = spec_render.APPROVED_TITLES_BY_ONTOLOGY
        self.assertEqual([k for k, v in lists.items() if set(two) <= set(v)],
                         ["aa2c83b7251b1adbd288cc99473ea30cb8de72c0e348717960d6412bdd8e1d72",
                          "c29d29bb6d8ce6e2bcb443eb13126966247bbc15ad910e2071d7a1fece925dc2",
                          "f971d6d30d05205af77199886a4c5af359584b9ebe7b72dd599ab598c7d3b440",
                          "08069e17be8388e42bb0b09cb6b900fa8f5ff5ab04959c5bc8beb7a2d414c961",
                          "492f00a4eb0af45e9e0099825b0ea51bb1639cd8db652a14aa43b7d7a7b5e23e",
                          "948efc9e9595258ee1b1be10f2717e477acb79358157f617d6a3cd4e67f4c745",
                          "0c605c97c3d595350c4115337f45cf5ff9e26c98e6fbea5a01ca0f987ea0956e",
                          "1d9cb18f78e6c9b1d160d130b5bd91f2d1d9fb82dbeb871d70358ef184091935",
                          "1aecd9c45f6304f8f0c77a7361880aeefd310b7da3d1ed8ec731689e6af9c0e4",
                          "85af3f5427ca85654de9a841b71830eed5a411932e843b10d4bea1871f2a5bcf",
                          "993f5c62d7a83d6c2607879c5eaf8f2e5e6613e5c7304ced17373c1ddd387eec",
                          "8de9fefa48dd05d38479c35cbf3a41016763f61688462b0ec1fa4cbbe8ce9165",
                          "41223f6f8d853eb4f88cbfee68cef48afa31095371c29b28ecf26bfe80612380",
                          "a1be8ed4d606642ffb6f2c1dada728b77025e0ddca354f75fb3e1558092f9ad7",
                          "ed1e6d490df174328f22618046971b60d239c2d6468c2196202f0a62a6b83157",
                          "9d342e8631312e67c2772a21de73ac323a13f9de0a6add20ee9afb38fa019630",
                          "048103d68de4b91d3d381a05e3b66f2300e7619f78493cf600323fb15a3bf5ea",
                          "47b944d624c4feef4503575ccc61ec52f970c198f4446ff794ca4fb804973e51",
                          "4921e378ae642603b299d78de509987f9364a9bb41370f765511abdf40885ae1"])
        self.assertEqual(lists["8238931521385d6104c91cdc503eb4a777a1bbb7cbc03074c3598fc0db47436d"], spec_render._APPROVED_SMOKE34)
        self.assertEqual(lists["e6fd31d684700a6cd9c54fce7d800056408e8bd0de8b00e9b0e7fcd8f4ff5bdc"],
                         spec_render._APPROVED_SMOKE34 + ("A distance read along a carrier",))
        s34 = self.world.onto()
        self.assertEqual(s34["sha256"], "8238931521385d6104c91cdc503eb4a777a1bbb7cbc03074c3598fc0db47436d")
        s34_titles = {t for _n, _i, t, _x in spec_render.convention_entries(s34)}
        approved_s34 = spec_render.approved_entries(s34)
        for t in two:
            self.assertNotIn(t, spec_render.approved_titles(s34))
            self.assertNotIn(t, s34_titles)
        for law, r in self.renders.items():
            self.assertEqual(r.context["approved"], approved_s34, law)
        merged = spec_render.ontology(paths.REPO / "ontology" / "ATOMS_train.md")
        entries = {t: (n, i, x) for n, i, t, x in spec_render.convention_entries(merged)}
        approved = spec_render.approved_entries(merged)
        for t in two:
            section, i, text = entries[t]
            self.assertEqual(section, 9, t)
            self.assertEqual(approved[i], text, t)
        moved = self.world.tmp / "ontology" / "merged_other.md"
        moved.write_text((paths.REPO / "ontology" / "ATOMS_train.md").read_text(encoding="utf-8") + "\n", encoding="utf-8")
        self.assertIn("no approved-entry list", spec_render.ontology_refusal(moved))

    def test_input_bound_fits_the_model(self):
        """The input bound counted one token per byte of the request (its JSON body at most 5.5% above the
        prompt) with the budget's framing tokens stays under the model's 922,000 input tokens."""
        from harness.phases import review_spec
        from harness.store import budget
        self.assertEqual(review_spec.INPUT_BYTES, 850_000)
        self.assertLessEqual(review_spec.INPUT_BYTES * 1055 // 1000 + budget.FRAMING_TOKENS, 922_000)

    def test_demo38_ontology_list(self):
        """The training ontology demo38 was generated on (the merged ontology without its adjacent-intersections entry)
        approves the merged ontology's titles that it holds: all but adjacent intersections along a way."""
        lists = spec_render.APPROVED_TITLES_BY_ONTOLOGY
        merged = lists["aa2c83b7251b1adbd288cc99473ea30cb8de72c0e348717960d6412bdd8e1d72"]
        self.assertEqual(lists["6358b2bdef7d4cbdc26c7717e2eb44ce9a77ee0bcf530fe3f3d17d0c9c505bca"],
                         tuple(t for t in merged if t != "Adjacent intersections along a way"))

    def test_unknown_ontology_refused(self):
        onto = copy.deepcopy(self.world.onto())
        onto["sha256"] = "0" * 64
        with self.assertRaises(spec_render.RenderRefused) as cm:
            spec_render.approved_entries(onto)
        self.assertEqual(cm.exception.code, "no_approved_list")
        f = self.world.tmp / "ontology" / "other.md"
        f.write_text(self.world.view.opts.ontology.read_text(encoding="utf-8") + "\n", encoding="utf-8")
        self.assertIn("no approved-entry list", spec_render.ontology_refusal(f))
        self.world.view.opts.ontology = f
        self.refused("LAW-20-1", "no_approved_list")


class Context(Base):
    def test_kinds_and_sources(self):
        onto = self.world.onto()
        conventions = {i for _n, i, _t, _x in spec_render.convention_entries(onto)} | set(spec_render.catalogue_rows(onto))
        for law, r in self.renders.items():
            ctx = r.context
            self.assertEqual(sorted(ctx), ["aliases", "approved", "closure", "concepts", "index", "kinds", "law_id", "operator_entries",
                                           "params", "sources", "version"])
            defs = [i for i, k in ctx["kinds"].items() if k == "definition"]
            served = {"LAW-22-1a": ["LAW-23"]}.get(law, [])
            decl = {"LAW-27-2a": ["fact.conduct_required_by_emergency", "fact.emergency_vehicle_permit"]}.get(law, [])
            want = {law: "law", **{l: "law" for l in served}, **{d: "definition" for d in defs}, **{i: "atom" for i in onto["rows"]},
                    **{i: "convention" for i in conventions}, **{i: "declaration" for i in decl}}
            self.assertEqual(ctx["kinds"], want, law)
            self.assertEqual(set(ctx["sources"]), set(ctx["kinds"]), law)
            ids = shown_ids(r.prompt)
            for i, text in ctx["sources"].items():
                self.assertIn(i, ids, (law, i))
                self.assertIn(text, r.prompt, (law, i))
            for i, text in ctx["approved"].items():
                self.assertEqual(ctx["sources"][i], text)

    def test_index_is_every_rendered_location(self):
        for law, r in self.renders.items():
            want = []
            for rid in re.findall(r"^#### Rule (\S+)$", r.prompt, re.M):
                want += [{"rule": rid, "path": x} for x in
                         re.findall(r"^\s*((?:app|obl|bind\[\d+\]|case\[\d+\])(?:\S| (?! ))*)  ", rule_section(r.prompt, rid), re.M)]
            self.assertEqual(r.context["index"], want, law)


class ChecksReadTheContext(Base):
    """The checks read the render's context as rendered: every alias resolves to its node's path, and a
    behaviour difference that names a shown parameter at its shown value, on an indexed location, is valid;
    another value is not."""

    def test_aliases_resolve(self):
        from harness.phases import spec_checks
        for law, r in self.renders.items():
            table = spec_checks.aliases(r.context)
            self.assertEqual(table, {(a["rule"], a["alias"]): a["path"] for a in r.context["aliases"]}, law)
            a = r.context["aliases"][0]
            got = spec_checks.canonical_answer({"obligations": [], "rule_extra_conditions": [
                {"location": {"rule": a["rule"], "path": a["alias"]},
                 "behaviour_difference": {"rule_basis": [{"rule": a["rule"], "path": a["alias"]}]}}]}, r.context)
            x = got["rule_extra_conditions"][0]
            self.assertEqual((x["location"]["path"], x["behaviour_difference"]["rule_basis"][0]["path"]), (a["path"], a["path"]), law)

    def test_shown_parameters_are_valid(self):
        from harness.phases import spec_checks
        for law, r in self.renders.items():
            at = r.context["index"][0]
            for p in r.context["params"]:
                bd = {"situation": "s", "words_verdict": "complies", "rule_verdict": "breaks", "rule_basis": [at],
                      "parameters": [{"name": p["name"], "value": p["shown"]}], "readings": [], "concerns": "parameter_value"}
                self.assertIsNone(spec_checks.scenario_problem(bd, "action", r.context), (law, p))
                bd["parameters"] = [{"name": p["name"], "value": "999 zz"}]
                self.assertEqual(spec_checks.scenario_problem(bd, "action", r.context), "parameter_value_mismatch", (law, p))


class RuleSets(Base):
    """A rule reading `#requiredBy:halt` (the export's real output on smoke34's library): the members Core
    selects are shown in full after the closure, each under a member line, and the reader lists the set
    with Core's selection rule; a set leaf the export reported no members for refuses the render."""

    def test_members_rendered_in_full(self):
        self.world.with_rule_set()
        r = self.world.render(SET_LAW)
        members = ["LAW_10_B_o1", "LAW_25_1a", "LAW_25_1b"]
        self.assertEqual(re.findall(r"^#### Rule (\S+)$", r.prompt, re.M), [SET_NODE] + members)
        self.assertEqual(r.context["closure"], {"roots": [SET_NODE], "nodes": sorted([SET_NODE] + members), "permissions": [],
                                                "sets": {SET_NODE: {"#requiredBy:halt": members}}, "exempt": False})
        sec = rule_section(r.prompt, SET_NODE)
        self.assertIn("rule set #requiredBy:halt: a case requiring halt of some member holds, with ", sec)
        self.assertIn("- `#requiredBy:halt`: the rules of the run's library that declare a case requiring halt and are no surrogate, "
                      "no permission, and use no rule-set operator", sec)
        self.assertIn("Members: LAW_10_B_o1, LAW_25_1a, LAW_25_1b\n", sec)
        for m in members:
            line = rule_section(r.prompt, m).split("\n")[2]
            self.assertEqual(line, f"(member: not a root; a member of rule set `#requiredBy:halt` read by rule {SET_NODE}; its own "
                                   "verdict does not join the law's)")
            self.assertIn("REQUIRES halt", rule_section(r.prompt, m))
            self.assertTrue(any(x["rule"] == m for x in r.context["index"]))
        self.assertEqual(self.world.exported, [[SET_NODE]])

    def test_unreported_set_refused(self):
        self.world.with_rule_set()
        self.world.sets = {}
        e = self.refused(SET_LAW, "render_defect")
        self.assertEqual(e.defects, [{"kind": "rule_set_unreported", "rule": SET_NODE, "set": "#requiredBy:halt"}])

    def test_unexplained_dependency_refused(self):
        """An exported rule outside the closure that no shown rule composes and no set selects."""
        self.world.with_rule_set()
        self.world.sets = {SET_NODE: {"#requiredBy:halt": ["LAW_10_B_o1", "LAW_25_1a"]}}
        self.world.rules[SET_NODE]["obligation"] = {"and": [self.world.rules[SET_NODE]["obligation"], {"rule_case": "LAW_25_1b",
                                                                                                         "case": "x", "map": {}}]}
        exporter = self.world.exporter

        def more(view, nodes):
            got = exporter(view, nodes)
            return {**got, "rules": {**got["rules"], "LAW_25_1b": self.world.rules["LAW_25_1b"]}}
        with mock.patch.object(self.world, "exporter", more):
            e = self.refused(SET_LAW, "render_defect")
        self.assertEqual(e.defects, [{"kind": "dependency_unexplained", "node": "LAW_25_1b"}])

    def test_member_without_record_refused(self):
        self.world.with_rule_set()
        del self.world.view.nodes["LAW_25_1a"]
        e = self.refused(SET_LAW, "render_defect")
        self.assertEqual(e.defects, [{"kind": "record_missing", "node": "LAW_25_1a"}])


class Refusals(Base):
    def test_overflow(self):
        n = self.renders["LAW-20-1"].bytes
        self.assertEqual(self.world.render("LAW-20-1", max_bytes=n).bytes, n)
        with self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render("LAW-20-1", max_bytes=n - 1)
        self.assertEqual((cm.exception.code, cm.exception.bytes), ("input_too_large", n))
        self.assertLessEqual(max(r.bytes for r in self.renders.values()), review_spec.INPUT_BYTES)

    def test_defects_refuse(self):
        self.world.rules["LAW_20_1"]["abstractions"] = ["no_such_abstraction"]
        e = self.refused("LAW-20-1", "render_defect")
        self.assertEqual(e.defects, [{"kind": "abstraction_not_in_catalogue", "abstraction": "no_such_abstraction"}])
        self.world.reset()
        self.world.rules["LAW_20_1"]["obligation"] = {"no_such_construct": 1}
        e = self.refused("LAW-20-1", "render_defect")
        self.assertEqual(e.defects[0]["kind"], "construct_rendered_as_json")
        self.world.reset()
        del self.world.rules["LAW_23_o1"]
        e = self.refused("LAW-22-1a", "render_defect")
        self.assertIn({"kind": "export_missing", "node": "LAW_23_o1"}, e.defects)
        self.world.reset()
        del self.world.view.nodes["LAW_23_o1"]
        e = self.refused("LAW-22-1a", "render_defect")
        self.assertEqual(e.defects, [{"kind": "record_missing", "node": "LAW_23_o1"}])
        self.world.reset()
        self.world.rules["LAW_22_1a"]["applicability"] = {"rule_case": "LAW_99", "case": "x", "map": {}}
        e = self.refused("LAW-22-1a", "render_defect")
        self.assertEqual(e.defects, [{"kind": "case_reference_unresolved", "rule": "LAW_22_1a", "target": "LAW_99",
                                      "case": "x"}])

    def test_codes(self):
        with self.assertRaises(ValueError):
            spec_render.RenderRefused("something_else")
        self.assertEqual(set(spec_render.CODES), {"permission_exempt", "render_defect", "input_too_large", "no_approved_list",
                                               "export_failed", "operator_readings_refused"})


#: A synthetic section written as the corpus writes one: every part prefixed by the lead-ins ending in a colon above
#: it, its appended parts after it, a part with inline parts, a part cut into deeper laws, and a neighbouring section.
LEAD0, LEAD1, LEAD2 = "Except as provided in subsection 4:", "A driver shall:", "A rider must:"
APPENDED = "As used in this section, “line” [DEF-X-1] means a mark."
SYNTHETIC = [
    ("S-1a", "NRS 100X.200(1)(a); with 100X.200(4)", f"{LEAD0} {LEAD1} Stop at the line; and {APPENDED}"),
    ("S-1b", "NRS 100X.200(1)(b); with 100X.200(4)", f"{LEAD0} {LEAD1} Not proceed until it is clear. {APPENDED}"),
    ("S-2a", "NRS 100X.200(2)(a)", f"{LEAD0} {LEAD2} Signal; or"),
    ("S-2b1", "NRS 100X.200(2)(b)(1)", f"{LEAD0} {LEAD2} Before turning: Look behind."),
    ("S-2b2", "NRS 100X.200(2)(b)(2)", f"{LEAD0} {LEAD2} Before turning: Yield to riders."),
    ("S-3", "NRS 100X.200(3)", f"{LEAD0} A pedestrian may cross only: (a) At a crosswalk; or (b) At a signal."),
    ("S-5", "NRS 100X.200(5); with 100X.200(6)", f"{LEAD0} Keep right. As used here, “right” means the kerb side."),
    ("O-1", "NRS 100X.2000(1)", f"{LEAD0} Another section's words."),
    ("O-2", "NRS 100X.300(1)", f"{LEAD0} {LEAD1} A third section's words."),
]


def synthetic():
    return {i: {"id": i, "title": "t", "text": t, "source": src} for i, src, t in SYNTHETIC}


#: A synthetic section written as the regenerated corpus writes one: every paragraph with its posted label and
#: connective, a line that joins paragraphs marking each part (`[item: …]` before the item with its lead-ins,
#: `[supplementary: …]` before each other paragraph), a line of one paragraph unmarked.
M_SUPP4 = "[supplementary: NRS 100X.500(4)] 4. As used in this section, “line” [DEF-X-1] means a mark."
MARKED_SECTION = [
    ("M-1a", "NRS 100X.500(1)(a); with 100X.500(4)",
     f"[item: NRS 100X.500(1)(a)] 1. A driver shall: (a) Stop at the line; and {M_SUPP4}"),
    ("M-1b", "NRS 100X.500(1)(b); with 100X.500(4)",
     f"[item: NRS 100X.500(1)(b)] 1. A driver shall: (b) Not proceed until it is clear. {M_SUPP4}"),
    ("M-2", "NRS 100X.500(2); with 100X.500(5)",
     "[item: NRS 100X.500(2)] 2. A pedestrian may cross only: (a) At a crosswalk; or (b) At a signal. "
     "[supplementary: NRS 100X.500(5)] 5. Keep right."),
    ("M-3", "NRS 100X.500(3)", "3. Yield to riders."),
]


def marked_section():
    return {i: {"id": i, "title": "t", "text": t, "source": src} for i, src, t in MARKED_SECTION}


class ParagraphContext(Base):
    """The law's place in its provision, from the citations and texts of the run's corpus: along the chain of the
    law's ancestors, each level's lead-in once with its citation, each neighbouring part by its own words only
    (its own parts listed by citation, never expanded), the law marked; the connectives the corpus writes kept.
    Each part shown by its words is a source of kind `law` under its id, its text those words."""

    def test_citation(self):
        self.assertEqual(spec_render.citation("NRS 100X.200(1)(b); with 100X.200(4)"), ("NRS", "100X.200", ("1", "b")))
        self.assertEqual(spec_render.citation("LVMC 1.2.300(A)(10)"), ("LVMC", "1.2.300", ("A", "10")))
        self.assertEqual(spec_render.citation("NRS 100X.200"), ("NRS", "100X.200", ()))
        self.assertIsNone(spec_render.citation(""))
        self.assertEqual(spec_render.cite("NRS", "100X.200", ("1", "b")), "NRS 100X.200(1)(b)")

    def test_fixture_paragraphs_with_citations(self):
        self.world.with_paragraph()
        r = self.world.render(PARA_LAW)
        laws = spec_render._laws(self.world.view)
        words = "Shall stop in obedience to the direction or traffic-control signal of a school crossing guard."
        want = ["- NRS 484B.350(1): contains the law under review; every part of it begins with \"The driver of a vehicle:\"",
                f"  - NRS 484B.350(1)(a), source id `{PARA_SIBLING}`: \"{words}\"",
                f"  - NRS 484B.350(1)(b): the law under review (source id `{PARA_LAW}`; its words are shown above)"]
        self.assertEqual(spec_render.provision_lines(laws[PARA_LAW], laws), (want, [(PARA_SIBLING, words)]))
        self.assertIn(spec_render.law_block(laws[PARA_LAW], [], want) + "\n", r.prompt)
        self.assertEqual((r.context["kinds"][PARA_SIBLING], r.context["sources"][PARA_SIBLING]), ("law", words))
        self.assertEqual([i for i, k in r.context["kinds"].items() if k == "law"], [PARA_LAW, PARA_SIBLING])
        self.assertEqual(r.prompt.count("As used in this section, “school crossing guard” means"), 1)

    def test_two_level_chain(self):
        laws = synthetic()
        lines, parts = spec_render.provision_lines(laws["S-1b"], laws)
        self.assertEqual(lines, [
            f"- NRS 100X.200: contains the law under review; every part of it begins with \"{LEAD0}\"",
            f"  - NRS 100X.200(1): contains the law under review; every part of it begins with \"{LEAD1}\"",
            "    - NRS 100X.200(1)(a), source id `S-1a`: \"Stop at the line; and\"",
            "    - NRS 100X.200(1)(b): the law under review (source id `S-1b`; its words are shown above)",
            f"  - NRS 100X.200(2): every part of it begins with \"{LEAD2}\"; its parts NRS 100X.200(2)(a), NRS 100X.200(2)(b) "
            "are not shown",
            "  - NRS 100X.200(3), source id `S-3`: \"A pedestrian may cross only:\"; its parts NRS 100X.200(3)(a), "
            "NRS 100X.200(3)(b) are not shown",
            "  - NRS 100X.200(5), source id `S-5`: \"Keep right. As used here, “right” means the kerb side.\" (its text as the "
            "corpus holds it, with the parts appended to it, with 100X.200(6), which the corpus does not mark apart)"])
        self.assertEqual(parts, [("S-1a", "Stop at the line; and"), ("S-3", "A pedestrian may cross only:"),
                                 ("S-5", "Keep right. As used here, “right” means the kerb side.")])
        text = "\n".join(lines)
        self.assertEqual(text.count(LEAD0) + text.count(LEAD1), 2)
        self.assertNotIn("O-", text)
        self.assertNotIn(APPENDED, text)

    def test_three_levels_and_later_siblings_after_the_law(self):
        laws = synthetic()
        lines, _parts = spec_render.provision_lines(laws["S-2b1"], laws)
        self.assertEqual(lines[:5], [
            f"- NRS 100X.200: contains the law under review; every part of it begins with \"{LEAD0}\"",
            "  - NRS 100X.200(1): every part of it begins with \"A driver shall:\"; its parts NRS 100X.200(1)(a), NRS 100X.200(1)(b) "
            "are not shown",
            f"  - NRS 100X.200(2): contains the law under review; every part of it begins with \"{LEAD2}\"",
            "    - NRS 100X.200(2)(a), source id `S-2a`: \"Signal; or\"",
            "    - NRS 100X.200(2)(b): contains the law under review; every part of it begins with \"Before turning:\""])
        self.assertEqual(lines[5:7], ["      - NRS 100X.200(2)(b)(1): the law under review (source id `S-2b1`; its words are shown above)",
                                      "      - NRS 100X.200(2)(b)(2), source id `S-2b2`: \"Yield to riders.\""])
        self.assertEqual([l.split(",")[0].split(":")[0].strip() for l in lines[7:]], ["- NRS 100X.200(3)", "- NRS 100X.200(5)"])

    def test_parts_of_a_neighbour_are_never_expanded(self):
        laws = synthetic()
        text = "\n".join(spec_render.provision_lines(laws["S-1a"], laws)[0])
        for words in ("Look behind", "Yield to riders", "Signal; or", "At a crosswalk", "At a signal"):
            self.assertNotIn(words, text)
        self.assertNotIn("(2)(b)(1)", text)
        self.assertIn("its parts NRS 100X.200(2)(a), NRS 100X.200(2)(b) are not shown", text)

    def test_connectives_kept(self):
        laws = synthetic()
        self.assertIn("\"Stop at the line; and\"", "\n".join(spec_render.provision_lines(laws["S-1b"], laws)[0]))
        self.assertIn("\"Signal; or\"", "\n".join(spec_render.provision_lines(laws["S-2b2"], laws)[0]))

    def test_none_for_a_whole_section_or_a_lone_part(self):
        laws = synthetic()
        laws["W"] = {"id": "W", "title": "t", "text": "Whole.", "source": "NRS 100X.400"}
        self.assertEqual(spec_render.provision_lines(laws["W"], laws), ([], []))
        self.assertEqual(spec_render.provision_lines(laws["O-2"], laws), ([], []))
        for law, r in self.renders.items():
            self.assertNotIn(spec_render.PROVISION_HEAD, r.prompt, law)

    def test_a_served_neighbour_is_named_not_repeated(self):
        laws = synthetic()
        lines, parts = spec_render.provision_lines(laws["S-1b"], laws, {"S-1a"})
        self.assertIn("    - NRS 100X.200(1)(a): source id `S-1a`, shown in full above", lines)
        self.assertNotIn("S-1a", [i for i, _w in parts])

    def test_marked_section(self):
        """A neighbour is shown by the words of its item only, its posted label and connective kept: no
        supplementary part and no display mark reaches a line, whether or not another law names the same parts;
        the law's own text is shown whole, its marks kept."""
        laws = marked_section()
        lines, parts = spec_render.provision_lines(laws["M-1b"], laws)
        self.assertEqual(lines, [
            "- NRS 100X.500: contains the law under review; its parts share no lead-in",
            "  - NRS 100X.500(1): contains the law under review; every part of it begins with \"1. A driver shall:\"",
            "    - NRS 100X.500(1)(a), source id `M-1a`: \"(a) Stop at the line; and\"",
            "    - NRS 100X.500(1)(b): the law under review (source id `M-1b`; its words are shown above)",
            "  - NRS 100X.500(2), source id `M-2`: \"2. A pedestrian may cross only:\"; its parts NRS 100X.500(2)(a), "
            "NRS 100X.500(2)(b) are not shown",
            "  - NRS 100X.500(3), source id `M-3`: \"3. Yield to riders.\""])
        self.assertEqual(parts, [("M-1a", "(a) Stop at the line; and"), ("M-2", "2. A pedestrian may cross only:"),
                                 ("M-3", "3. Yield to riders.")])
        text = "\n".join(lines)
        for words in ("[item:", "[supplementary:", "As used", "Keep right", "At a crosswalk"):
            self.assertNotIn(words, text)
        self.assertIn(laws["M-1b"]["text"], spec_render.law_block(laws["M-1b"], [], lines))
        self.assertEqual(spec_render.item_words(laws["M-2"]["text"]),
                         "2. A pedestrian may cross only: (a) At a crosswalk; or (b) At a signal.")
        self.assertEqual(spec_render.item_words(laws["M-3"]["text"]), "3. Yield to riders.")

    def test_span_words_lie_in_one_part(self):
        """A narrowing's or a standard's span is shown only where it lies wholly in one part of its law's text."""
        laws = marked_section()
        own = {"law_texts": {"M-1b": laws["M-1b"]["text"]},
               "segmentation": [{"id": "s1", "text": "Not proceed until it is clear."},
                                {"id": "s2", "text": "until it is clear. [supplementary: NRS 100X.500(4)] 4. As used"},
                                {"id": "s3", "text": "[item: NRS 100X.500(1)(b)]"}]}
        self.assertEqual(spec_render.span_words(own, "s1"), ("Not proceed until it is clear.", "M-1b"))
        for sid in ("s2", "s3"):
            self.assertEqual(spec_render.span_words(own, sid)[1], None, sid)

    def test_training_corpus(self):
        """On the training corpus: each part shown by its words is a piece of its law's text, each part listed by
        citation is one level below the branch it is listed under, and the block's size per law."""
        from harness.model import corpus
        laws = {l.id: {"id": l.id, "title": l.title, "text": l.text, "source": l.source}
                for l in corpus.load_laws(paths.REPO / "laws" / "example" / "train" / "laws.jsonl")}
        grow = []
        for l in laws.values():
            lines, parts = spec_render.provision_lines(l, laws)
            for i, w in parts:
                self.assertIn(w, spec_render.item_words(laws[i]["text"]), (l["id"], i))
                self.assertIsNone(corpus.PART_MARK.search(w), (l["id"], i))
            self.assertIsNone(corpus.PART_MARK.search("\n".join(lines)), l["id"])
            for line in lines:
                m = re.match(r"\s*- (\S+ \S+?)((?:\([^()\s]+\))+)\S*.* its parts (.*) are not shown$", line)
                if m:
                    for c in m.group(3).split(", "):
                        self.assertTrue(c.startswith(m.group(1) + m.group(2) + "("), (l["id"], line))
                        self.assertEqual(c.count("("), m.group(2).count("(") + 1, (l["id"], line))
            grow.append(len(spec_render.law_block(l, [], lines).encode()) - len(spec_render.law_block(l).encode()))
        self.assertGreater(sum(1 for g in grow if g), 150)
        self.assertLess(max(grow), 5000)
        self.assertLess(sum(grow) / len(grow), 2000)


class Declarations(Base):
    """Every declaration the readings block shows is a source of kind `declaration`, its text the meaning the
    block shows; a declaration of the reading no rated rule reads is no source."""

    def test_shown_declarations_are_sources(self):
        r = self.renders["LAW-27-2a"]
        shown = spec_render.declarations_read([self.world.rules["LAW_27_2a"]], self.world.reading)
        self.assertEqual(len(shown), 2)
        for d in shown:
            self.assertEqual((r.context["kinds"][d["id"]], r.context["sources"][d["id"]]), ("declaration", d["meaning"]))
            self.assertIn(f"- {d['id']}: {d['meaning']} (status: ", r.prompt)
        other = [d["id"] for d in self.world.reading["declarations"] if d not in shown]
        self.assertTrue(other)
        for law, r in self.renders.items():
            self.assertFalse(set(other) & set(r.context["sources"]), law)
            if law != "LAW-27-2a":
                self.assertNotIn("declaration", r.context["kinds"].values(), law)

    def test_a_declaration_grounds_a_term(self):
        """The checks find a grounding quoted from a shown declaration's meaning in the context's sources."""
        from harness.phases import spec_checks
        r = self.renders["LAW-27-2a"]
        d = spec_render.declarations_read([self.world.rules["LAW_27_2a"]], self.world.reading)[0]
        self.assertEqual(spec_checks.count(r.context["sources"][d["id"]], d["meaning"][:40]), 1)


class StructuredReadings(Base):
    """Each reading a rule declares (its narrowings) is shown by its kind, its category or abstraction, the words
    of its span and its approval; never by its `why`, the one free text a narrowing holds (no record or rule
    value field states the chosen meaning apart from the reason for it)."""

    def test_kind_and_words_never_why(self):
        self.world.with_paragraph()
        r = self.world.render(PARA_LAW)
        rec = self.world.view.nodes[PARA_NODE]
        words = {x["id"]: x["text"] for x in rec["segmentation"]}
        want = [f"- {n['kind']}" + (f" (category {n['category']})" if n.get("category") else "") +
                f" on the words: \"{spec_render.flat(words[n['span']])}\"; {spec_render.DECLARED}" for n in rec["narrowings"]]
        sec = rule_section(r.prompt + "\n#### ", PARA_NODE)
        got = sec[sec.index("Narrowings shown on the law's words"):].strip().split("\n")[1:]
        self.assertEqual(got, want)
        flat_prompt = spec_render.flat(r.prompt)
        for n in rec["narrowings"]:
            self.assertNotIn(spec_render.flat(n["why"]), flat_prompt)
            self.assertNotIn(spec_render.flat(n["why"])[:60], flat_prompt)


class StubRefused(ValueError):
    pass


class StubRecord:
    """The operator-readings module as its interface states it, with the J1 behaviour the render relies on:
    `load` reads the file (refusing one marked `conflict`), `entries_for` returns the entries whose law is
    shown and refuses one whose source text changed or whose quote is not found there. Each call is kept."""

    def __init__(self, as_objects=False, path=None):
        self.Refused, self.calls, self.loads, self.as_objects, self.PATH = StubRefused, [], [], as_objects, path

    def load(self, path):
        self.loads.append(Path(path))
        d = json.loads(Path(path).read_text(encoding="utf-8"))
        if d.get("conflict"):
            raise StubRefused("two effective approved entries on one quote give different texts")
        return d

    def entries_for(self, record, laws, sources):
        self.calls.append((dict(laws), dict(sources)))
        out = []
        for e in record["entries"]:
            sc = e["scope"]
            if sc["law"] not in laws:
                continue
            text = sources.get(sc["source"])
            if text is None or hashlib.sha256(text.encode()).hexdigest() != sc["source_sha256"]:
                raise StubRefused(f"{e['id']}: the source text changed since the entry was decided")
            if sc["quote"] not in text:
                raise StubRefused(f"{e['id']}: the quote is not found")
            out.append(SimpleNamespace(**{**e, "scope": SimpleNamespace(**sc)}) if self.as_objects else e)
        return out

    def digest(self, record):
        return "stub"


class OperatorEntries(Base):
    """The operator's record: absent, nothing changes; present, every entry the module finds for the law (or a law
    a rated rule serves) on the shown sources is shown in the readings block under its id and status, with its
    quote and its text, and is in the context's `operator_entries`; a refusal of the module refuses the render."""

    def setUp(self):
        super().setUp()
        self.world.with_paragraph()
        self.law_text = spec_render._laws(self.world.view)[PARA_LAW]["text"]
        self.sha = hashlib.sha256(self.law_text.encode()).hexdigest()

    def stubbed(self, stub):
        stub.PATH = self.world.operator_readings
        st = ExitStack()
        st.enter_context(mock.patch.dict(sys.modules, {"harness.model.operator_readings": stub}))
        st.enter_context(mock.patch.object(harness.model, "operator_readings", stub, create=True))
        return st

    def entry(self, i, status, quote, text, **kw):
        e = {"id": i, "status": status, "scope": {"law": PARA_LAW, "source": PARA_LAW, "quote": quote, "source_sha256": self.sha,
                                                  "node": "CANARY-node-hint"}, "text": text}
        e.update({"basis": "CANARY-basis", "decided_on": "2026-11-25"} if status == "approved" else {"opened_on": "2026-11-25"})
        e["scope"].update(kw)
        return e

    def write(self, entries, **extra):
        f = self.world.operator_readings
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(json.dumps({"version": 1, "entries": entries, **extra}), encoding="utf-8")
        self.addCleanup(lambda: f.unlink(missing_ok=True))

    def render(self, stub):
        with self.stubbed(stub):
            return self.world.render(PARA_LAW)

    def test_absent_file_changes_nothing(self):
        stub = StubRecord()
        r = self.render(stub)
        self.assertEqual((stub.loads, stub.calls), ([], []))
        self.assertEqual(r.context["operator_entries"], {})
        self.assertNotIn(spec_render.OPERATOR_HEAD, r.prompt)

    def test_entries_rendered_and_in_context(self):
        base = self.render(StubRecord())
        approved = self.entry("OR-0002", "approved", "until the highway is clear of all persons",
                              "The duty to wait holds within one guard-controlled crossing event.")
        pending = self.entry("OR-0001", "pending", "the highway", "Which part of the highway must be clear: the "
                             "roadway the subject is on, or the sidewalks too?", occurrence=1)
        other = {**self.entry("OR-0003", "approved", "x", "y"), "scope": {**self.entry("OR-0003", "approved", "x", "y")["scope"],
                                                                         "law": "LAW-20-1"}}
        self.write([approved, pending, other])
        for as_objects in (False, True):
            stub = StubRecord(as_objects)
            r = self.render(stub)
            (laws, sources), = stub.calls
            self.assertEqual(laws, {PARA_LAW: self.law_text})
            posted = spec_render._laws(self.world.view)
            defs = {d["id"]: d["text"] for d in spec_render._definitions(self.world.view, PARA_LAW)["applicable"]}
            self.assertEqual(sources, {**defs, PARA_LAW: self.law_text, PARA_SIBLING: posted[PARA_SIBLING]["text"]})
            self.assertEqual({i for i, k in r.context["kinds"].items() if k in ("law", "definition")}, set(sources))
            self.assertNotEqual(r.context["sources"][PARA_SIBLING], posted[PARA_SIBLING]["text"])   # shown in part, checked whole
            self.assertEqual(r.context["operator_entries"], {
                "OR-0001": {"status": "pending", "text": pending["text"], "law": PARA_LAW, "quote": "the highway"},
                "OR-0002": {"status": "approved", "text": approved["text"], "law": PARA_LAW,
                            "quote": "until the highway is clear of all persons"}})
            want = "\n\n" + "\n".join([spec_render.OPERATOR_HEAD,
                              "- `OR-0001` (status: pending: a question the operator has not decided)",
                              f"  on the words of `{PARA_LAW}` in source `{PARA_LAW}`: \"the highway\" (occurrence 1)",
                              f"  question: {pending['text']}",
                              "- `OR-0002` (status: approved by the operator)",
                              f"  on the words of `{PARA_LAW}` in source `{PARA_LAW}`: \"until the highway is clear of all persons\"",
                              f"  ruling: {approved['text']}"])
            end = "\n\n\n## Deciding"
            self.assertEqual(base.prompt.count(end), 1)
            self.assertEqual(r.prompt, base.prompt.replace(end, want + end, 1))
            self.assertNotIn("CANARY", r.prompt)
            self.assertNotIn("OR-0003", r.prompt)

    def test_no_entry_for_the_law_changes_nothing(self):
        base = self.render(StubRecord())
        e = self.entry("OR-0003", "approved", "x", "y")
        e["scope"]["law"] = "LAW-20-1"
        self.write([e])
        stub = StubRecord()
        r = self.render(stub)
        self.assertEqual(len(stub.calls), 1)
        self.assertEqual((r.prompt, r.context), (base.prompt, base.context))

    def test_stale_entry_refuses(self):
        e = self.entry("OR-0001", "approved", "until the highway is clear", "z")
        e["scope"]["source_sha256"] = "0" * 64
        self.write([e])
        with self.stubbed(StubRecord()), self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render(PARA_LAW)
        self.assertEqual(cm.exception.code, "operator_readings_refused")
        self.assertIn("OR-0001", str(cm.exception))

    def test_quote_not_found_refuses(self):
        self.write([self.entry("OR-0001", "pending", "words the law does not have", "q?")])
        with self.stubbed(StubRecord()), self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render(PARA_LAW)
        self.assertEqual(cm.exception.code, "operator_readings_refused")

    def test_conflicting_record_refuses(self):
        self.write([], conflict=True)
        with self.stubbed(StubRecord()), self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render(PARA_LAW)
        self.assertEqual(cm.exception.code, "operator_readings_refused")
        self.assertIn("different texts", str(cm.exception))


class RealRecord(Base):
    """The operator's record read by its own module (no stub): an entry whose `source_sha256` is
    `operator_readings.source_digest` of the posted text of its source resolves in a real render, for the
    law, a law a rated rule serves, a posted definition and a neighbouring part of the provision shown by
    some of its words only; the digest of the shown text of a law or a definition is the same. A digest of
    the part's shown words alone is stale. The laws whose entries a render may show are within those the
    review's key reads (the law and the `law_refs` of its plan closure)."""

    def write(self, *entries):
        f = self.world.operator_readings
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(json.dumps({"version": 1, "entries": list(entries)}), encoding="utf-8")
        self.addCleanup(lambda: f.unlink(missing_ok=True))

    @staticmethod
    def entry(i, law, source, text, quote, status="pending"):
        n = len(operator_readings.occurrences(text, quote))
        e = {"id": i, "status": status, "text": f"Which reading of {quote!r}?",
             "scope": {"law": law, "source": source, "quote": quote, "source_sha256": operator_readings.source_digest(text),
                       **({"occurrence": 1} if n > 1 else {})}}
        assert n >= 1, quote
        return {**e, **({"basis": "the operator's ruling", "decided_on": "2026-11-25"} if status == "approved" else
                        {"opened_on": "2026-11-25"})}

    def test_law_served_law_and_definition_sources(self):
        laws = spec_render._laws(self.world.view)
        d = spec_render._definitions(self.world.view, "LAW-22-1a")["applicable"][0]
        e1 = self.entry("OR-0001", "LAW-22-1a", "LAW-22-1a", laws["LAW-22-1a"]["text"], "shall yield the right-of-way",
                        "approved")
        e2 = self.entry("OR-0002", "LAW-23", "LAW-23", laws["LAW-23"]["text"], "has the right-of-way")
        e3 = self.entry("OR-0003", "LAW-22-1a", d["id"], d["text"], "a person afoot")
        self.write(e1, e2, e3)
        r = self.world.render("LAW-22-1a")
        self.assertEqual(sorted(r.context["operator_entries"]), ["OR-0001", "OR-0002", "OR-0003"])
        for e in (e1, e2, e3):
            sc = e["scope"]
            self.assertEqual(operator_readings.source_digest(r.context["sources"][sc["source"]]), sc["source_sha256"], e["id"])
            self.assertIn(f"- `{e['id']}` (status: ", r.prompt)

    def test_a_part_shown_in_part_is_checked_against_its_posted_text(self):
        self.world.with_paragraph()
        laws = spec_render._laws(self.world.view)
        posted = laws[PARA_SIBLING]["text"]
        e = self.entry("OR-0004", PARA_LAW, PARA_SIBLING, posted, "traffic-control signal")
        self.write(e)
        r = self.world.render(PARA_LAW)
        self.assertNotEqual(r.context["sources"][PARA_SIBLING], posted)
        self.assertEqual(list(r.context["operator_entries"]), ["OR-0004"])
        e["scope"]["source_sha256"] = operator_readings.source_digest(r.context["sources"][PARA_SIBLING])
        self.write(e)
        with self.assertRaises(spec_render.RenderRefused) as cm:
            self.world.render(PARA_LAW)
        self.assertEqual(cm.exception.code, "operator_readings_refused")
        self.assertIn("stale", str(cm.exception))

    def test_a_declaration_is_never_an_entry_source(self):
        """A shown declaration is a source S may cite, never the source of an operator entry: the render does not
        show such an entry, and the record's corpus check refuses it before a run starts."""
        r0 = self.renders["LAW-27-2a"]
        decl = next(i for i, k in r0.context["kinds"].items() if k == "declaration")
        meaning = r0.context["sources"][decl]
        e = self.entry("OR-0005", "LAW-27-2a", decl, meaning, meaning.split()[0])
        self.write(e)
        r = self.world.render("LAW-27-2a")
        self.assertEqual(r.context["operator_entries"], {})
        laws = {i: l["text"] for i, l in spec_render._laws(self.world.view).items()}
        refused = operator_readings.corpus_refusals(operator_readings.load(self.world.operator_readings), laws, {})
        self.assertEqual(len(refused), 1)
        self.assertIn("no posted law or definition", refused[0])

    def test_rendered_entry_laws_within_the_review_key_laws(self):
        """For every rendered law of the fixture (the export's real rule values): the laws `operator_entries` is
        asked about are within the law and the `law_refs` of its plan closure (`behaviour_review.readings_digest`),
        each exported rule's `laws` being its record's `law_refs`, as the gate requires of an accepted node."""
        from harness.loop import plan_closure
        self.world.with_paragraph()
        for i, rule in self.world.rules.items():
            rec = self.world.view.nodes.get(i)
            if rec is not None and i != SET_NODE:
                self.assertEqual(sorted(rule["laws"]), sorted(rec["law_refs"]), i)
        asked = []
        real = spec_render.operator_entries
        with mock.patch.object(spec_render, "operator_entries", lambda laws, sources, path=None: asked.append(set(laws)) or
                               real(laws, sources, path)):
            for law in PARITY + (PARA_LAW, SET_LAW):
                del asked[:]
                self.world.render(law)
                plan = list(self.world.ledger.entries[law].nodes)
                key_laws = {law} | {l for i in plan_closure(self.world.view, plan)
                                    for l in (self.world.view.nodes.get(i) or {}).get("law_refs") or []}
                self.assertEqual(len(asked), 1, law)
                self.assertLessEqual(asked[0], key_laws, law)


class Assemble(unittest.TestCase):
    def test_one_pass(self):
        blocks = {n: f"<{n}>" for n in spec_render.PLACEHOLDERS}
        blocks["law"] = "the words {definitions} and {law}"
        out = spec_render.assemble("A {law}\nB {definitions}\n", blocks)
        self.assertEqual(out, "A the words {definitions} and {law}\n\nB <definitions>\n\n")

    def test_unknown_or_unfilled(self):
        blocks = {n: "x" for n in spec_render.PLACEHOLDERS}
        for t in ("{law} {candidates}", "{law}"):
            b = blocks if "candidates" in t else {}
            with self.assertRaises(spec_render.RenderRefused) as cm:
                spec_render.assemble(t, b)
            self.assertEqual(cm.exception.code, "render_defect")

    def test_template_fixture_is_the_approved_prompt(self):
        """The fixture template and schema are the approved prompt and schema; the template's placeholders are
        exactly S's, each once."""
        t = (FIX / "review_spec.md").read_text(encoding="utf-8")
        self.assertEqual(re.findall(r"\{([a-z_]+)\}", t), ["law", "definitions", "conventions", "atoms", "rules", "readings",
                                                           "output_schema"])
        self.assertEqual(hashlib.sha256((FIX / "review_spec.md").read_bytes()).hexdigest(),
                         "53759bb73f0aa934fd1c2a221e90c4e0d3fccc867d76c6dc1beac4a7cb5a0332")
        self.assertEqual(hashlib.sha256((FIX / "review_spec.schema.json").read_bytes()).hexdigest(),
                         "5f8228a9600585fdf7f5e7733d7dc7ef1d873b9a8fb590c00a07aea5581b9b6d")


class Export(unittest.TestCase):
    def test_program_prints_the_gate_expression(self):
        expr = "Rule.toJson (Concept.expandRule allConcepts r)"
        self.assertIn(f"RULEXJSON\\\\t{{{{({expr}).compress}}}}", Path(gate.__file__).read_text(encoding="utf-8"))
        prog = spec_render.program_text(("import TrafficSpec.Core\nimport TrafficSpec.Rules.X.A\n", "namespace TrafficSpec\nend TrafficSpec\n"),
                                     ["A", "B"])
        self.assertIn(f"RULEXJSON\\t{{r.id}}\\t{{({expr}).compress}}", prog)
        self.assertIn('def exportTargets : List String := ["A", "B"]', prog)
        self.assertIn("RuleSet.dependencies lib r", prog)
        self.assertIn("RuleSet.membersOf lib φ", prog)
        self.assertIn("RULEJSON\\t{r.id}\\t{(Rule.toJson r).compress}", prog)
        self.assertIn("CONCEPTBODY\\t{c.id}\\t{(Formula.toJson φ).compress}", prog)
        self.assertIn("let lib := allRules.map (Concept.expandRule allConcepts)", prog)
        self.assertTrue(prog.startswith("import TrafficSpec.Core\nimport TrafficSpec.Rules.X.A\nimport TrafficSpec.Core.Language.Export\n"
                                        "namespace TrafficSpec\nend TrafficSpec\nopen TrafficSpec Lean\n"))

    def test_parse(self):
        rs = json.loads((FIX / "rule_sets.json").read_text(encoding="utf-8"))
        text = "".join(f"RULEXJSON\t{i}\t{t}\n" for i, t in sorted(rs["rules"].items())) + "\n".join(rs["ruleset_lines"]) + \
            "\nMISSING\tZ\nDONE\n"
        got = spec_render.parse_export(text)
        self.assertEqual(sorted(got["rules"]), sorted(rs["rules"]))
        self.assertEqual(got["sets"], {SET_NODE: {"#requiredBy:halt": ["LAW_10_B_o1", "LAW_25_1a", "LAW_25_1b"]}})
        self.assertEqual(got["missing"], ["Z"])
        for bad in ("RULEXJSON\tA\t{}\n", "WARNING something\nDONE\n"):
            with self.assertRaises(spec_render.RenderRefused) as cm:
                spec_render.parse_export(bad)
            self.assertEqual(cm.exception.code, "export_failed")

    def test_export_runs_on_the_view_library(self):
        view = View(nodes={"B": {}, "A": {}}, concepts=["c.y", "c.x"])
        seen = {}

        def reg(nodes, concepts):
            seen["reg"] = (nodes, concepts)
            return ("import TrafficSpec.Core\n", "")

        def run(lib, prog, timeout=900.0):
            seen["run"] = (lib, prog.read_text(encoding="utf-8"))
            return 0, "RULEXJSON\tA\t{\"id\":\"A\"}\nDONE\n"
        with mock.patch.object(index_sync, "registry_source", reg), mock.patch.object(lean, "lean_run", run), \
                mock.patch.object(lean, "evaluation_lock", lambda lib: ExitStack()):
            got = spec_render.export(view, ["A"])
            self.assertEqual(got, {"rules": {"A": {"id": "A"}}, "sets": {}, "missing": [], "plain": {}, "concepts": {}})
            self.assertEqual(seen["reg"], (["A", "B"], ["c.x", "c.y"]))
            self.assertEqual(seen["run"][0], paths.LIBRARY)
            self.assertIn('def exportTargets : List String := ["A"]', seen["run"][1])
            for outcome in ((1, "error"), (0, "no done")):
                with mock.patch.object(lean, "lean_run", lambda *a, **k: outcome):
                    with self.assertRaises(spec_render.RenderRefused) as cm:
                        spec_render.export(view, ["A"])
                    self.assertEqual(cm.exception.code, "export_failed")

            def unavailable(*a, **k):
                raise lean.LeanUnavailable("no lake")
            with mock.patch.object(lean, "lean_run", unavailable):
                with self.assertRaises(spec_render.RenderRefused) as cm:
                    spec_render.export(view, ["A"])
                self.assertEqual(cm.exception.code, "export_failed")

    def test_outside_the_gate_digest(self):
        rel = "harness/phases/spec_render.py"
        self.assertFalse(any(rel == g or rel.startswith(g.rstrip("/") + "/") for g in integrate.GATE_SOURCES))


if __name__ == "__main__":
    unittest.main()
