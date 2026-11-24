"""S's input renderer (`harness/phases/s_render.py`) on a fixture of the smoke34 run, with no Lean and no
model: parity with the pilot's reviewed renders (the prompt byte for byte and the context), the
permission exemption, roots first under their role lines, narrowings merged by the gate's key and checked
against each node's own law, readable fact, rule_case and primitive leaves, the approved entries per
ontology digest, the context, rule-set members rendered in full, the refusals (defects, overflow, an
ontology without a list, an export that did not run), the one-pass template, and the export program
(the gate's expression and Core's rule-set members, its output parsed).

The fixture (`fixtures/s/smoke34`): eight node records of five laws of run smoke34-1120-1915 with their
exported rule values as the run's gate logs printed them, the reading entries they name, the run's
corpus, resolution rows and precedence for those laws, smoke34's ontology and the Core files the atoms
block reads (compressed), S's template (the approved single-call prompt) and output schema, the pilot's
renders of four laws (compressed) with their digests, and the export program's real output for a rule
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
import tempfile
import unittest
from contextlib import ExitStack
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

from harness.checks import gate
from harness.lean import index_sync, lean
from harness.phases import integrate, s_render
from harness.store import paths

FIX = Path(__file__).resolve().parent / "fixtures" / "s" / "smoke34"
RUN_ID = "smoke34-1120-1915"
EXEMPT = "LAW-24-12a"
PARITY = ("LAW-20-1", "LAW-22-1a", "LAW-23", "LAW-27-2a")
SET_LAW, SET_NODE = "LAW-26-1", "LAW_26_1"
APPROVED_S34 = [s_render.entry_id(8, k) for k in (1, 2, 3)] + [s_render.entry_id(9, k) for k in range(1, 13)] + \
    ["equipment_specification_of_observed_use"]
SHOWN_ONLY_S34 = tuple(s_render.entry_id(*e) for e in ((8, 0), (9, 13), (9, 14), (9, 15)))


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
        self.tmp = Path(tempfile.mkdtemp(prefix="s_render_fixture_"))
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

    def with_rule_set(self):
        """The law reading `#requiredBy:halt` (its node, which smoke34 did not accept, given a record that
        declares nothing) and the export's real output for it and its members."""
        rs = json.loads((FIX / "rule_sets.json").read_text(encoding="utf-8"))
        self.rules.update({i: json.loads(t) for i, t in rs["rules"].items()})
        parsed = s_render.parse_export("\n".join(rs["ruleset_lines"]) + "\nDONE\n")
        self.sets = parsed["sets"]
        self.view.nodes[SET_NODE] = {"node_id": SET_NODE, "law_refs": [], "segmentation": [], "narrowings": [], "compositions": []}
        self.ledger.entries[SET_LAW] = SimpleNamespace(nodes=[SET_NODE])

    def exporter(self, view, nodes):
        """The export's value for the targets: the fixture's rule values, the members of `sets`."""
        self.exported.append(list(nodes))
        reach = list(nodes) + sorted({m for r in nodes for ms in self.sets.get(r, {}).values() for m in ms} - set(nodes))
        return {"rules": {i: copy.deepcopy(self.rules[i]) for i in reach if i in self.rules},
                "sets": {r: copy.deepcopy(s) for r, s in self.sets.items() if r in reach},
                "missing": [i for i in reach if i not in self.rules]}

    def patched(self):
        st = ExitStack()
        st.enter_context(mock.patch.object(s_render, "CORE", self.tmp / "core"))
        st.enter_context(mock.patch.object(s_render, "TEMPLATE", FIX / "s_review.md"))
        st.enter_context(mock.patch.object(s_render, "SCHEMA", FIX / "s_review.schema.json"))
        return st

    def render(self, law, **kw):
        with self.patched():
            return s_render.render(self.view, self.reading, self.ledger, law, {}, exporter=self.exporter, **kw)

    def onto(self):
        return s_render.ontology(self.view.opts.ontology)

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
    return set(re.findall(r"`([^`\n]+)`", prompt)) | set(re.findall(r"^#### \[([^\]\n]+)\] ", prompt, re.M))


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
        with self.assertRaises(s_render.RenderRefused) as cm:
            self.world.render(law)
        self.assertEqual(cm.exception.code, code, str(cm.exception))
        return cm.exception


class Parity(Base):
    """The production render of the fixture laws equals the pilot's reviewed renders (round 19 of the
    smoke34 pilot): the prompt byte for byte and the context's six keys; only `closure` is new."""

    def test_prompts_byte_identical(self):
        p = pilot()
        for law in PARITY:
            exp = expected(law)
            self.assertEqual(hashlib.sha256(exp.encode()).hexdigest(), p[law]["prompt_sha256"], law)
            r = self.renders[law]
            self.assertEqual(r.prompt, exp, law)
            self.assertEqual((r.request_sha, r.bytes), (p[law]["prompt_sha256"], p[law]["prompt_bytes"]), law)
            self.assertEqual(r.defects, [])

    def test_context_identical(self):
        p = pilot()
        for law in PARITY:
            ctx = dict(self.renders[law].context)
            closure = ctx.pop("closure")
            self.assertEqual(hashlib.sha256(json.dumps(ctx, sort_keys=True, ensure_ascii=False).encode()).hexdigest(),
                             p[law]["s_context_sha256"], law)
            self.assertEqual(closure, {**p[law]["closure"], "sets": {}}, law)
            self.assertEqual(ctx["version"], f"{law}@{RUN_ID}")


class Exemption(Base):
    def test_permission_only_law_refused_before_export(self):
        self.refused(EXEMPT, "permission_exempt")
        self.assertEqual(self.world.exported, [])

    def test_a_permission_plan_is_never_rendered(self):
        """A permission plan with a segment that is not the law's words is still not rendered: whether it
        holds the exemption is the review's alone (`behaviour_review.exempt_row`), which records it
        `s_incomplete` with no call."""
        rec = self.world.view.nodes["LAW_24_12a"]
        rec["segmentation"] = list(rec.get("segmentation") or []) + [{"id": "X9", "text": "words of no law at all"}]
        self.refused(EXEMPT, "permission_exempt")
        self.assertEqual(self.world.exported, [])

    def test_the_renderer_holds_no_exemption_rule_of_its_own(self):
        self.assertFalse(hasattr(s_render, "permission_exempt"))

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
        out, counts = s_render.disclosed_rule(rule, rec)
        self.assertEqual(out["narrowings"], [{"span": "A1", "kind": "reading"},
                                             {"span": "A2", "kind": "observable_reading", "category": "status"},
                                             {"span": "A1", "kind": "reading"}])
        self.assertEqual(counts, {"record": 2, "rule_value": 3, "rule_value_added": 1, "shown": 3})
        self.assertNotIn("residues", out)
        self.assertEqual(s_render.narrowing_key(rule["narrowings"][0]), gate.narrowing_key(rec["narrowings"][0]))

    def test_narrowings_checked_against_own_law(self):
        """A composed node's narrowing is shown on its own law's words, named by that law; words of no law
        of the node refuse the render."""
        rec = self.world.view.nodes["LAW_23_o1"]
        u2 = next(s for s in rec["segmentation"] if s["id"] == "U2")
        rec["narrowings"] = [{"span": "U2", "kind": "reading", "why": "x"}]
        r = self.world.render("LAW-22-1a")
        self.assertIn(f'- reading on the words of LAW-23: "{s_render.flat(u2["text"])}"', rule_section(r.prompt, "LAW_23_o1"))
        r = self.world.render("LAW-23")
        self.assertIn(f'- reading on the words: "{s_render.flat(u2["text"])}"', rule_section(r.prompt, "LAW_23_o1"))
        rec["narrowings"].append({"span": "U9", "kind": "reading", "why": "y"})
        rec["segmentation"].append({"id": "U9", "text": "words of no law at all", "role": "condition"})
        e = self.refused("LAW-22-1a", "render_defect")
        self.assertEqual(e.defects, [{"kind": "narrowing_not_shown", "rule": "LAW_23_o1", "narrowing": 1, "span": "U9",
                                      "why": "the span's text is not in the text of the node's own laws"}])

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
        leaf = s_render.leaf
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
        text, idx = s_render.render_formula(f, "obl")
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
        text, idx = s_render.render_formula(f, "obl")
        self.assertEqual(text.split("\n"), [f"obl  {s_render.DEFINED_WHEN}",
                                            "  obl.defined_when.when  NOT",
                                            '    obl.defined_when.when.not  dev_traffic_signal_shows(d, "unknown")',
                                            "  obl.defined_when.body  kin_stopped(s)"])
        self.assertEqual(sorted(idx), ["obl", "obl.defined_when.body", "obl.defined_when.when", "obl.defined_when.when.not"])
        self.assertNotIn('{"', text)
        self.assertEqual(s_render.inline(f), f'{s_render.DEFINED_WHEN} (NOT (dev_traffic_signal_shows(d, "unknown")); kin_stopped(s))')

    def test_body_of_a_constant_is_still_shown(self):
        """The real rules' shape: a guard on a known signal state over TRUE or FALSE; the constant is a line of its own."""
        for const, word in (("tt", "TRUE"), ("ff", "FALSE")):
            text, idx = s_render.render_formula({"and": [defined_when(SIGNAL_KNOWN, const), {"atom": "st_intersection",
                                                                                              "args": [{"var": "i"}], "params": []}]}, "app")
            self.assertIn(f"    app.and[0].defined_when.body  {word}", text.split("\n"))
            self.assertIn("app.and[0].defined_when.when.not", idx)

    def test_nested(self):
        """A definedWhen in the condition and in the body of another: every part of each is shown and indexed."""
        inner = defined_when({"atom": "st_intersection", "args": [{"var": "i"}], "params": []},
                             {"atom": "kin_stopped", "args": [{"var": "s"}], "params": []})
        f = defined_when(defined_when(SIGNAL_KNOWN, "tt"), {"or": [inner, "ff"]})
        text, idx = s_render.render_formula(f, "obl")
        want = ["obl", "obl.defined_when.when", "obl.defined_when.when.defined_when.when", "obl.defined_when.when.defined_when.when.not",
                "obl.defined_when.when.defined_when.body", "obl.defined_when.body", "obl.defined_when.body.or[0]",
                "obl.defined_when.body.or[0].defined_when.when", "obl.defined_when.body.or[0].defined_when.body",
                "obl.defined_when.body.or[1]"]
        self.assertEqual(list(idx), want)
        self.assertEqual([l.strip().split("  ")[0] for l in text.split("\n")], want)
        self.assertEqual(text.count(s_render.DEFINED_WHEN), 3)
        self.assertNotIn('{"', text)
        term = {"cond": f, "then": {"param": "p.a"}, "else": {"param": "p.b"}}          # inside a term: written inline, both parts
        self.assertEqual(s_render.term(term).count(s_render.DEFINED_WHEN), 3)
        self.assertIn('dev_traffic_signal_shows(d, "unknown")', s_render.term(term))

    def test_in_a_rendered_law(self):
        """A fixture rule whose obligation is guarded: the rule's section shows the label, the condition and the body,
        and the context's index is every rendered location, the condition's among them."""
        rule = self.world.rules["LAW_20_1"]
        rule["obligation"] = defined_when(SIGNAL_KNOWN, rule["obligation"])
        r = self.world.render("LAW-20-1")
        sec = rule_section(r.prompt, "LAW_20_1")
        self.assertIn(f"\nobl  {s_render.DEFINED_WHEN}\n  obl.defined_when.when  NOT\n"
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
        approved = s_render.approved_entries(onto)
        titles = {i: t for _n, i, t, _x in s_render.convention_entries(onto)}
        self.assertEqual(sorted(approved, key=APPROVED_S34.index), APPROVED_S34)
        self.assertEqual([titles[i] for i in SHOWN_ONLY_S34],
                         ["opening of section 8", "Concepts", "Dataset fields", "Approved abstractions with partial coverage"])
        for law, r in self.renders.items():
            self.assertEqual(r.context["approved"], approved, law)
            for i in SHOWN_ONLY_S34:
                self.assertNotIn(i, r.context["approved"])
                self.assertIn(f"#### [{i}] {titles[i]}", r.prompt)

    def test_current_ontology_list(self):
        """The tree's training ontology: the smoke34 titles and the distance read along a carrier, each heading
        exactly one entry; the opening, concepts, dataset fields and the catalogue's opening not approved."""
        f = paths.REPO / "ontology" / "ATOMS_train.md"
        onto = s_render.ontology(f)
        self.assertEqual(onto["sha256"], "e6fd31d684700a6cd9c54fce7d800056408e8bd0de8b00e9b0e7fcd8f4ff5bdc")
        self.assertIsNone(s_render.ontology_refusal(f))
        titles = s_render.approved_titles(onto)
        self.assertEqual(titles, s_render.APPROVED_TITLES_BY_ONTOLOGY["8238931521385d6104c91cdc503eb4a777a1bbb7cbc03074c3598fc0db47436d"]
                         + ("A distance read along a carrier",))
        by_title = {t: i for _n, i, t, _x in s_render.convention_entries(onto)}
        approved = s_render.approved_entries(onto)
        self.assertIn(by_title["A distance read along a carrier"], approved)
        for t in ("opening of section 8", "Concepts", "Dataset fields", "Approved abstractions with partial coverage"):
            self.assertNotIn(by_title[t], approved, t)

    def test_unknown_ontology_refused(self):
        onto = copy.deepcopy(self.world.onto())
        onto["sha256"] = "0" * 64
        with self.assertRaises(s_render.RenderRefused) as cm:
            s_render.approved_entries(onto)
        self.assertEqual(cm.exception.code, "no_approved_list")
        f = self.world.tmp / "ontology" / "other.md"
        f.write_text(self.world.view.opts.ontology.read_text(encoding="utf-8") + "\n", encoding="utf-8")
        self.assertIn("no approved-entry list", s_render.ontology_refusal(f))
        self.world.view.opts.ontology = f
        self.refused("LAW-20-1", "no_approved_list")


class Context(Base):
    def test_kinds_and_sources(self):
        onto = self.world.onto()
        conventions = {i for _n, i, _t, _x in s_render.convention_entries(onto)} | set(s_render.catalogue_rows(onto))
        for law, r in self.renders.items():
            ctx = r.context
            self.assertEqual(sorted(ctx), ["approved", "closure", "index", "kinds", "law_id", "sources", "version"])
            defs = [i for i, k in ctx["kinds"].items() if k == "definition"]
            want = {law: "law", **{d: "definition" for d in defs}, **{i: "atom" for i in onto["rows"]},
                    **{i: "convention" for i in conventions}}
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
        with self.assertRaises(s_render.RenderRefused) as cm:
            self.world.render("LAW-20-1", max_bytes=n - 1)
        self.assertEqual((cm.exception.code, cm.exception.bytes), ("input_too_large", n))
        self.assertLessEqual(max(r.bytes for r in self.renders.values()), s_render.INPUT_BYTES)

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
            s_render.RenderRefused("something_else")
        self.assertEqual(set(s_render.CODES), {"permission_exempt", "render_defect", "input_too_large", "no_approved_list",
                                               "export_failed"})


class Assemble(unittest.TestCase):
    def test_one_pass(self):
        blocks = {n: f"<{n}>" for n in s_render.PLACEHOLDERS}
        blocks["law"] = "the words {definitions} and {law}"
        out = s_render.assemble("A {law}\nB {definitions}\n", blocks)
        self.assertEqual(out, "A the words {definitions} and {law}\n\nB <definitions>\n\n")

    def test_unknown_or_unfilled(self):
        blocks = {n: "x" for n in s_render.PLACEHOLDERS}
        for t in ("{law} {candidates}", "{law}"):
            b = blocks if "candidates" in t else {}
            with self.assertRaises(s_render.RenderRefused) as cm:
                s_render.assemble(t, b)
            self.assertEqual(cm.exception.code, "render_defect")

    def test_template_fixture_is_the_approved_prompt(self):
        """The fixture template's placeholders are exactly S's, each once."""
        t = (FIX / "s_review.md").read_text(encoding="utf-8")
        self.assertEqual(re.findall(r"\{([a-z_]+)\}", t), ["law", "definitions", "conventions", "atoms", "rules", "readings",
                                                           "output_schema"])
        self.assertEqual(hashlib.sha256((FIX / "s_review.schema.json").read_bytes()).hexdigest(),
                         "3fc8c28cfeb77581b51d0360edd8f5f953e9e544abef9b7559f55ffd2611831c")


class Export(unittest.TestCase):
    def test_program_prints_the_gate_expression(self):
        expr = "Rule.toJson (Concept.expandRule allConcepts r)"
        self.assertIn(f"RULEXJSON\\\\t{{{{({expr}).compress}}}}", Path(gate.__file__).read_text(encoding="utf-8"))
        prog = s_render.program_text(("import TrafficSpec.Core\nimport TrafficSpec.Rules.X.A\n", "namespace TrafficSpec\nend TrafficSpec\n"),
                                     ["A", "B"])
        self.assertIn(f"RULEXJSON\\t{{r.id}}\\t{{({expr}).compress}}", prog)
        self.assertIn('def exportTargets : List String := ["A", "B"]', prog)
        self.assertIn("RuleSet.dependencies lib r", prog)
        self.assertIn("RuleSet.membersOf lib φ", prog)
        self.assertIn("let lib := allRules.map (Concept.expandRule allConcepts)", prog)
        self.assertTrue(prog.startswith("import TrafficSpec.Core\nimport TrafficSpec.Rules.X.A\nimport TrafficSpec.Core.Language.Export\n"
                                        "namespace TrafficSpec\nend TrafficSpec\nopen TrafficSpec Lean\n"))

    def test_parse(self):
        rs = json.loads((FIX / "rule_sets.json").read_text(encoding="utf-8"))
        text = "".join(f"RULEXJSON\t{i}\t{t}\n" for i, t in sorted(rs["rules"].items())) + "\n".join(rs["ruleset_lines"]) + \
            "\nMISSING\tZ\nDONE\n"
        got = s_render.parse_export(text)
        self.assertEqual(sorted(got["rules"]), sorted(rs["rules"]))
        self.assertEqual(got["sets"], {SET_NODE: {"#requiredBy:halt": ["LAW_10_B_o1", "LAW_25_1a", "LAW_25_1b"]}})
        self.assertEqual(got["missing"], ["Z"])
        for bad in ("RULEXJSON\tA\t{}\n", "WARNING something\nDONE\n"):
            with self.assertRaises(s_render.RenderRefused) as cm:
                s_render.parse_export(bad)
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
            got = s_render.export(view, ["A"])
            self.assertEqual(got, {"rules": {"A": {"id": "A"}}, "sets": {}, "missing": []})
            self.assertEqual(seen["reg"], (["A", "B"], ["c.x", "c.y"]))
            self.assertEqual(seen["run"][0], paths.LIBRARY)
            self.assertIn('def exportTargets : List String := ["A"]', seen["run"][1])
            for outcome in ((1, "error"), (0, "no done")):
                with mock.patch.object(lean, "lean_run", lambda *a, **k: outcome):
                    with self.assertRaises(s_render.RenderRefused) as cm:
                        s_render.export(view, ["A"])
                    self.assertEqual(cm.exception.code, "export_failed")

            def unavailable(*a, **k):
                raise lean.LeanUnavailable("no lake")
            with mock.patch.object(lean, "lean_run", unavailable):
                with self.assertRaises(s_render.RenderRefused) as cm:
                    s_render.export(view, ["A"])
                self.assertEqual(cm.exception.code, "export_failed")

    def test_outside_the_gate_digest(self):
        rel = "harness/phases/s_render.py"
        self.assertFalse(any(rel == g or rel.startswith(g.rstrip("/") + "/") for g in integrate.GATE_SOURCES))


if __name__ == "__main__":
    unittest.main()
