"""Split the pipeline corpus into a training set (build the autoformalization repository) and a
test set.

With laws/example/law-split.json present, the roster it records is authoritative. The generator
writes laws/example/{train,test}/laws.jsonl from it and the corpus (records unchanged, corpus
order), writes beside each the posted definitions that apply to its laws, refuses a roster under
which a training law cites a held-out law (a bracketed id or a recorded reference), and
regenerates the training vocabulary. The description below applies to the historical unversioned
split generator.

    python -m nrs_tools.split          # from pipeline/ontology_provenance

Reads  laws/full_list/{laws.jsonl, definitions.jsonl} (posted law) and the analysis sidecars
       laws/audit_and_scripts/{laws_meta.jsonl, definitions_meta.jsonl} (tier, refs, terms, used_by).
Writes laws/example/train/{laws.jsonl, definitions.jsonl}, laws/example/test/{laws.jsonl,
       definitions.jsonl} — a split is a directory, so `--laws laws/example/train/laws.jsonl` makes
       the plan phase read the definitions beside it and nothing else — plus
       laws/audit_and_scripts/{split_atoms.json, SPLIT.md}.

The test set is chosen by hand (TEST below, with the reason per line) and then held to the
constraints the split must satisfy, which this script checks and refuses to write otherwise:

  1. Self-containment. No training line references a test line (`refs`), so the repository built
     from the training set never depends on a law it has not seen. Test lines may reference
     training lines: new legislation builds on the existing code.
  2. New atoms. The test set introduces concrete atoms and enumeration values that no training
     line mentions, so the evaluation measures the ability to extend the ontology, not only to
     reuse it. Support is computed two ways and unioned: the provenance document's hand-written
     statute references per atom, and a keyword lexicon over the verbatim text (atom_lexicon.py).
  3. Definitions. A definition record follows the lines that use it: one used only by test lines,
     or whose term occurs in no training text, goes to the test side.
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from atom_lexicon import ATOMS, VALUES, scan  # noqa: E402

HERE = Path(__file__).resolve().parent
PIPE = HERE.parents[1]
LAWS_ROOT = PIPE / "traffic-spec-agent" / "laws"
CORPUS_DIR = LAWS_ROOT / "full_list"          # the unsplit corpus this script reads
SPLIT_DIR = LAWS_ROOT / "example"             # train/ and test/ are written here
AUDIT_DIR = LAWS_ROOT / "audit_and_scripts"   # split_atoms.json and SPLIT.md
PROVENANCE = HERE.parent / "nrs_atoms_provenance.md"
ATOMS_MD = PIPE / "traffic-spec-agent" / "ontology" / "ATOMS.md"

# --------------------------------------------------------------------------------------------
# The test set (2026-10-13): 28 of 249 lines (11.2%). Novelty families each bring atoms no training
# line needs; controls share words or setting with a family but need only training atoms, so a
# pipeline that files a gap whenever a law looks unfamiliar fails them. The claim is limited to
# atoms: no test line needs a formula operator the training Core lacks.
# --------------------------------------------------------------------------------------------
TEST: dict[str, str] = {
    # a road structure with its own traffic pattern
    "NRS-484B-220-2": "rotary island: new structure `st.roundabout` (statute wording)",
    "LVMC-11-43-010-A": "roundabout: circulation direction",
    "LVMC-11-43-010-B": "roundabout: yield on entry",
    "LVMC-11-43-010-C1": "roundabout: exit lane discipline (left)",
    "LVMC-11-43-010-C2": "roundabout: exit lane discipline (right)",
    # lamp states at night: an everyday family
    "NRS-484D-100-1": "lamps lit from half an hour after sunset: new signals `sig.headlamp`, `sig.position_lamp`",
    "NRS-484D-165-3": "lamps on a vehicle parked on the highway at night: same signals",
    "NRS-484D-165-4": "headlamps dimmed on a parked vehicle: same signals",
    "NRS-484D-215-1": "high beam dimmed for an oncoming vehicle: same signals",
    "NRS-484D-215-2": "high beam dimmed when following: same signals",
    "NRS-484B-473-2": "lights on a vehicle parked at night dimmed: same signals",
    "LVMC-11-38-120-B": "a motorcycle carries a lighted headlamp: same signals",
    # a lamp state
    "NRS-484D-205-4": "backup lamps in forward motion: new signal `sig.reverse_lamp`",
    # the vehicle's own controls as the obligation itself
    "NRS-484B-533": "unattended on a grade: new kinematic atoms `kin.steer_angle`, `kin.parking_brake`",
    # a sign kind
    "NRS-484B-633-2": "bridge speed: new sign kind `dev.speed_limit_sign` = structure_maximum",
    # school bus stop
    "NRS-484B-353-1": "stopped school bus with flashing red: new class `ru.school_bus`, device `dev.school_bus_signal`",
    "NRS-484B-360-1": "school bus speed cap: same class",
    # doors
    "NRS-484B-153-2": "opening a door toward traffic: new signal `sig.door_open` (tier Q)",
    "NRS-484B-153-3": "door left open: same signal (tier Q)",
    # controls: no new atom; each shares words or setting with a family
    "NRS-484B-363-4": "control (school bus): no overtaking in a school zone",
    "LVMC-11-20-070": "control (roundabout): do not enter an intersection without room on the far side",
    "NRS-484B-410": "control (doors, reverse lamp, grade): do not start a stopped vehicle until it is safe",
    "NRS-484B-450-1m": "control (bridge speed): no stopping on a bridge or in a tunnel",
    "NRS-484B-623-1": "control: do not drive so slowly as to impede traffic",
    "NRS-484B-768-1": "control: a cyclist turns only with reasonable safety",
    "LVMC-11-12-100-C": "control: two-way left-turn lane discipline",
    "LVMC-11-42-030": "control: reversible lanes by sign and period",
    "NRS-484B-587-1": "control: enter or leave a controlled-access highway only at the signed points",
}


# The approved versioned roster supersedes the historical novelty-only roster.
active_policy = LAWS_ROOT / "example" / "law-split.json"
if active_policy.exists():
    active_data = json.loads(active_policy.read_text(encoding="utf-8"))
    TEST = {law: "Approved demo-overlap interaction hold-out (" + active_data["version"] + ")"
            for law in active_data["heldout_law_ids"]}

# Atoms with no support on either side are ontology design, not test knowledge: they stay in the
# training ontology. Listed so the report can say so.
ZERO_SUPPORT_STAY = ("sig.brake_lamp", "sig.hazard")


def load(name: str, root: Path = None) -> list[dict]:
    return [json.loads(l) for l in ((root or CORPUS_DIR) / name).read_text(encoding="utf-8").splitlines() if l.strip()]


def with_meta(rows: list[dict], meta_name: str) -> list[dict]:
    """Posted records joined with their analysis sidecar (the split reads tier, refs, terms, used_by)."""
    meta = {m["id"]: m for m in load(meta_name, AUDIT_DIR)}
    return [{**meta.get(r["id"], {}), **r} for r in rows]


def posted(rows: list[dict]) -> list[dict]:
    return [{k: r[k] for k in ("id", "title", "text", "source") if k in r} for r in rows]


def dump(name: str, rows: list[dict]) -> None:
    path = SPLIT_DIR / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")


# --------------------------------------------------------------------------------------------
# Provenance: statute references per atom → corpus line ids
# --------------------------------------------------------------------------------------------
SEC = re.compile(r"(484[ABD]|486)\.(\d{3})(?!\d)(\(\d+\))?|(?<![\d.])\.(\d{3})(?!\d)(\(\d+\))?|LVMC (11)\.(\d{2})\.(\d{3})(?!\d)(\([A-Z]\))?|(?<=[,;] )(\d{2})\.(\d{3})(?!\d)(\([A-Z]\))?")


def _sub(g: str | None) -> str:
    """`(2)` → `-2`, `(A)` → `-A`: the subsection part of a corpus line id."""
    return "-" + g.strip("()") if g else ""


def provenance_support(law_ids: list[str]) -> dict[str, set[str]]:
    text = PROVENANCE.read_text(encoding="utf-8")
    out: dict[str, set[str]] = defaultdict(set)
    for m in re.finditer(r"^\| ((?:`[a-z]+\.[a-z_]+`[^|]*?)+) \| ([^|]*) \|", text, re.M):
        atoms = re.findall(r"`([a-z]+\.[a-z_]+)`", m.group(1))
        prov = m.group(2)
        chapter = None
        prefixes = []
        for s in SEC.finditer(prov):
            if s.group(1):
                chapter = s.group(1); prefixes.append(f"NRS-{chapter}-{s.group(2)}{_sub(s.group(3))}")
            elif s.group(4) and chapter and chapter != "LVMC":
                prefixes.append(f"NRS-{chapter}-{s.group(4)}{_sub(s.group(5))}")
            elif s.group(6):
                chapter = "LVMC"; prefixes.append(f"LVMC-11-{s.group(7)}-{s.group(8)}{_sub(s.group(9))}")
            elif s.group(10) and chapter == "LVMC":
                prefixes.append(f"LVMC-11-{s.group(10)}-{s.group(11)}{_sub(s.group(12))}")
        for a in atoms:
            for p in prefixes:
                for lid in law_ids:
                    if lid == p or lid.startswith(p + "-"):
                        out[a].add(lid)
    return out


def held_out_rows(atoms: list[str]) -> dict[str, dict[str, str]]:
    """Each held-out atom's ATOMS.md row, verbatim, with its SHA-256: the version the operator adds
    back when the test run proposes it. The doctor fails when a held-out row of ATOMS.md no longer
    matches, so a row changes only by regenerating the split."""
    rows = {}
    for line in ATOMS_MD.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\| `([a-z]+\.[a-z_]+)` \|", line)
        if m and m.group(1) in atoms and m.group(1) not in rows:     # its contract row, not its unit row (§11)
            rows[m.group(1)] = {"row": line, "sha256": hashlib.sha256(line.encode("utf-8")).hexdigest()}
    missing = [a for a in atoms if a not in rows]
    if missing:
        raise SystemExit(f"held-out atoms with no ATOMS.md row: {missing}")
    return rows



def training_vocabulary(laws, definitions, held, atom_ids, released=()):
    """Withhold only atoms or values whose recorded support is exclusively held out, except those
    the roster releases (`released`: atom ids and `atom=value` items the operator moved to the
    training vocabulary after a gap decision)."""
    lex_atoms, lex_values = defaultdict(set), defaultdict(set)
    for row in laws + definitions:
        atoms, values = scan(row["text"] + " " + row["title"])
        for atom in atoms:
            lex_atoms[atom].add(row["id"])
        for value in values:
            lex_values[value].add(row["id"])
    prov = provenance_support([law["id"] for law in laws])
    support = {atom: lex_atoms[atom] | prov.get(atom, set()) for atom in atom_ids}
    atoms = sorted(atom for atom, ids in support.items() if ids and ids <= held and atom not in released)
    values = sorted(value for value, ids in lex_values.items()
                    if ids and ids <= held and value.split("=")[0] not in atoms and value not in released)
    return atoms, values, sorted(atom for atom, ids in support.items() if not ids)




def partition(laws: list[dict], policy: dict) -> tuple[list[dict], list[dict]]:
    """The training and held-out lines of the corpus, in corpus order, as the roster names them."""
    training, held = policy["training_law_ids"], policy["heldout_law_ids"]
    ids = [x["id"] for x in laws]
    if (len(set(training)) != len(training) or len(set(held)) != len(held) or set(training) & set(held)
            or set(training) | set(held) != set(ids)):
        raise SystemExit("the roster must name every corpus line exactly once, as training or held out")
    return [x for x in laws if x["id"] not in set(held)], [x for x in laws if x["id"] in set(held)]


def _corpus():
    """The pipeline's own reader of posted text: a split's self-containment is checked on the
    references the pipeline itself reads."""
    sys.path.insert(0, str(LAWS_ROOT.parent))
    from harness.model import corpus
    return corpus


def cited_laws(row: dict, meta: dict[str, dict]) -> set[str]:
    """The law ids a corpus line cites: its bracketed ids and the references its sidecar records."""
    bracketed = set(_corpus().cited_law_ids(row["text"]))
    return (bracketed | set(meta.get(row["id"], {}).get("refs", []))) - {row["id"]}


def training_citations_of_heldout(train: list[dict], held: set[str], meta: dict[str, dict]) -> list[tuple[str, str]]:
    """Every (training line, held-out line it cites): a training split must cite no held-out line."""
    return sorted((row["id"], ref) for row in train for ref in cited_laws(row, meta) if ref in held)


def split_definitions(rows: list[dict], definitions: list[dict], ontology: Path | None = None) -> list[dict]:
    """The posted definitions the pipeline's definition resolver reaches from `rows`, and those the
    road-user class contracts of `ontology` (by default the training ontology) cite."""
    from subset import ONTOLOGY, definitions_for
    return definitions_for(rows, definitions, ontology or ONTOLOGY)


def update_versioned_views():
    """Write the training and held-out files from the roster and regenerate the training vocabulary."""
    policy = json.loads(active_policy.read_text(encoding="utf-8"))
    laws = load("laws.jsonl")
    train, test = partition(laws, policy)
    held = {x["id"] for x in test}
    crossing = training_citations_of_heldout(train, held, {x["id"]: x for x in load("laws_meta.jsonl", AUDIT_DIR)})
    if crossing:
        raise SystemExit("training lines cite held-out lines; change the roster: "
                         + ", ".join(f"{a} -> {b}" for a, b in crossing))
    full = {x["id"]: x for x in laws}
    demo = load("laws.jsonl", SPLIT_DIR / "demo")
    if any(row != full[row["id"]] or row["id"] in held for row in demo):
        raise SystemExit("demo lines must be corpus lines of the training split, unchanged")
    corpus_definitions = load("definitions.jsonl")
    definitions = split_definitions(train, corpus_definitions)
    dump("train/laws.jsonl", posted(train))
    dump("train/definitions.jsonl", posted(definitions))
    dump("test/laws.jsonl", posted(test))
    dump("test/definitions.jsonl", posted(split_definitions(test, corpus_definitions, ATOMS_MD)))
    # Use the ontology's current declarations, including atoms added upstream,
    # rather than treating the lexical scanner as the vocabulary catalogue.
    atom_ids = set(re.findall(r"^\| `((?:ru|kin|st|dev|sig|env|rel)\.[a-z_]+)` \|", ATOMS_MD.read_text(), re.M))
    released = sorted(policy.get("released_vocabulary", []))
    unknown = [r for r in released if r.split("=")[0] not in atom_ids]
    if unknown:
        raise SystemExit(f"the roster releases items of no ontology atom: {unknown}")
    atoms, values, zero = training_vocabulary(laws, definitions, held, atom_ids, set(released))
    path = AUDIT_DIR / "split_atoms.json"
    data = json.loads(path.read_text())
    data.update(test_ids=sorted(held), test_only_atoms=atoms, test_only_values=values,
                held_out_rows=held_out_rows(atoms), train_atoms=sorted(atom_ids - set(atoms)),
                zero_support_atoms_kept_in_train=zero, released_vocabulary=released, split_version=policy["version"])
    # The runtime split implementation owns all dependent Core projections.
    agent = LAWS_ROOT.parent
    sys.path.insert(0, str(agent))
    sys.path.insert(0, str(HERE.parent))
    from harness.tools import split as runtime_split
    from nrs_tools import atoms_train
    runtime_split.archive_full()
    path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    if atoms_train.main():
        raise RuntimeError("Training ontology generation failed")
    if runtime_split.active() == "train":
        runtime_split.activate("train")
    else:
        runtime_split.generate_train(runtime_split.SPLITS / "full" / "TrafficSpec" / "Core",
                                     runtime_split.SPLITS / "train" / "TrafficSpec" / "Core")
    return {"version": policy["version"], "training": len(train), "held_out": len(held),
            "training_definitions": len(definitions), "test_only_atoms": atoms, "test_only_values": values,
            "law_records_unchanged": True, "generator": "nrs_tools.split and harness.tools.split"}


def main() -> int:
    # With a roster file the roster owns membership: the files are written from it, and the
    # historical roster below is never reapplied.
    active = LAWS_ROOT / "example" / "law-split.json"
    if active.exists():
        report = update_versioned_views()
        print(json.dumps(report, indent=2))
        return 0

    laws = with_meta(load("laws.jsonl"), "laws_meta.jsonl")
    defs = with_meta(load("definitions.jsonl"), "definitions_meta.jsonl")
    if not all("tier" in x for x in laws):
        print("laws_meta.jsonl lacks a tier for some line; run nrs_tools.publish first"); return 1
    ids = [x["id"] for x in laws]
    by_id = {x["id"]: x for x in laws}
    missing = [t for t in TEST if t not in by_id]
    if missing:
        print("test ids not in the corpus:", missing); return 1
    test_ids = set(TEST)
    train = [x for x in laws if x["id"] not in test_ids]
    test = [x for x in laws if x["id"] in test_ids]

    # 1. self-containment
    leaks = [(x["id"], r) for x in train for r in x.get("refs", []) if r in test_ids]
    if leaks:
        print("training lines reference test lines:", leaks); return 1
    back_refs = [(x["id"], r) for x in test for r in x.get("refs", []) if r in by_id and r not in test_ids]

    # 2. atom support, both ways
    lex_atoms: dict[str, set[str]] = defaultdict(set)
    lex_values: dict[str, set[str]] = defaultdict(set)
    for x in laws:
        a, v = scan(x["text"] + " " + x["title"])
        for k in a: lex_atoms[k].add(x["id"])
        for k in v: lex_values[k].add(x["id"])
    prov = provenance_support(ids)
    support = {a: lex_atoms.get(a, set()) | prov.get(a, set()) for a in ATOMS}
    drv_support = {a: s for a, s in prov.items() if a.startswith("drv.")}

    def side(s: set[str]) -> str:
        if not s: return "none"
        if s <= test_ids: return "test-only"
        if not (s & test_ids): return "train-only"
        return "both"

    test_only_atoms = sorted(a for a, s in support.items() if side(s) == "test-only")
    zero = sorted(a for a, s in support.items() if not s)
    test_only_values = sorted(v for v, s in lex_values.items() if side(s) == "test-only"
                              and v.split("=")[0] not in test_only_atoms)
    test_only_drv = sorted(a for a, s in drv_support.items() if side(s) == "test-only")
    both_atoms = sorted(a for a, s in support.items() if side(s) == "both")

    # 3. definitions
    train_text = " ".join((x["text"] + " " + x["title"]).lower() for x in train)
    defs_train, defs_test, def_reasons = [], [], []
    for d in defs:
        used = set(d.get("used_by") or [])
        terms = [t.lower() for t in (d.get("terms") or [])]
        if used and used <= test_ids:
            defs_test.append(d); def_reasons.append((d["id"], f"used only by {sorted(used)}")); continue
        if terms and not any(re.search(r"\b" + re.escape(t) + r"s?\b", train_text) for t in terms) \
                and any(re.search(r"\b" + re.escape(t) + r"s?\b", (x["text"] + " " + x["title"]).lower())
                        for t in terms for x in test):
            defs_test.append(d); def_reasons.append((d["id"], f"terms {terms} occur only in test text")); continue
        defs_train.append(d)

    # outputs
    dump("train/laws.jsonl", posted(train))
    dump("test/laws.jsonl", posted(test))
    dump("train/definitions.jsonl", posted(defs_train))
    dump("test/definitions.jsonl", posted(defs_test))
    (AUDIT_DIR / "split_atoms.json").write_text(json.dumps({
        "test_ids": sorted(test_ids),
        "test_only_atoms": test_only_atoms,
        "test_only_values": test_only_values,
        "test_only_primitives": [],   # concepts are pipeline nodes since 2026-09-28; no primitive is test-only
        "zero_support_atoms_kept_in_train": zero,
        "held_out_rows": held_out_rows(test_only_atoms),
        "train_atoms": sorted(a for a in ATOMS if a not in test_only_atoms),
    }, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")

    # report
    tiers = lambda rows: {t: sum(1 for r in rows if r["tier"] == t) for t in ("C", "Q", "S")}
    themes = defaultdict(int)
    for x in test: themes[x["theme"]] += 1
    L = []
    L.append("# Corpus split — training and test (2026-10-13)\n")
    L.append("Generated by `ontology_provenance/nrs_tools/split.py`; do not edit by hand.\n")
    L.append(f"| set | lines | C | Q | S | file |\n|---|---|---|---|---|---|")
    L.append(f"| training | {len(train)} | {tiers(train)['C']} | {tiers(train)['Q']} | {tiers(train)['S']} | `example/train/laws.jsonl` |")
    L.append(f"| test | {len(test)} ({100*len(test)/len(laws):.1f}%) | {tiers(test)['C']} | {tiers(test)['Q']} | {tiers(test)['S']} | `example/test/laws.jsonl` |")
    L.append(f"| definitions | {len(defs_train)} training / {len(defs_test)} test | | | | `example/train/definitions.jsonl`, `example/test/definitions.jsonl` |\n")
    L.append("Run the pipeline on a split with `--laws laws/example/train/laws.jsonl`: the plan phase reads the "
             "`definitions.jsonl` beside the corpus it is given, so the test definitions never reach a training run. "
             "The split files are posted law (`id`, `title`, `text`, `source`); the tiers, themes and references "
             "this report uses come from `audit_and_scripts/laws_meta.jsonl`.\n")
    L.append("## Purpose\n")
    L.append("The training set builds the autoformalization repository: its ontology, derived concepts, plans and rules. "
             "The test set stands for legislation the repository has never seen — a road structure with its own traffic "
             "pattern, a road-user class and its device, new vehicle states — and asks whether the pipeline notices that "
             "the ontology lacks an atom the new text needs (a person then decides to add it), and formalizes the text "
             "once the atom is added. Controls, which need only training atoms, test that it does not ask for an atom "
             "a law does not need.\n")
    L.append("## Limits of the claim\n")
    L.append("- **Atoms only.** No test line needs a formula operator the training Core lacks; whether the pipeline "
             "notices a missing operator is not measured.")
    L.append("- **Seven families.** Results are reported per family, not per line. The families a simulator shows "
             "now (roundabout, lighting, reverse lamp, the grade) are judged end to end; the others on formalization "
             "until their assets exist.")
    L.append("- **Visible novelty.** The missing atom is named in the text (a structure, a class, a lamp). Atoms whose "
             "need is hidden in ordinary words and can be computed from training atoms were not held out: for them the "
             "right answer is a derived concept, not a gap.")
    L.append("- **Scope.** The corpus covers ordinary urban Las Vegas driving with a vehicle driver as the party judged. "
             "Laws triggered by a rare actor or event (funeral processions, ice-cream trucks, horses, delivery robots, "
             "mobile carrying devices, low-speed vehicles, a train at a crossing) or needing a road the valley does not "
             "have (canyons, rural turnouts), and laws binding only a skateboard or moped rider, are outside it; they "
             "are listed with their reasons in `audit_and_scripts/excluded.jsonl`.\n")
    L.append("## Constraints checked\n")
    L.append("1. **Self-contained training set.** No training line references a test line. "
             f"Test lines referencing training lines (allowed, new law builds on old): {back_refs or 'none'}.")
    L.append("2. **The test set introduces atoms.** An atom or enumeration value is *test-only* when every corpus line "
             "that mentions it — by the provenance document's statute references or by the keyword lexicon over the "
             "verbatim text — is a test line. The lists below are what the training ontology must not contain.")
    L.append("3. **Definitions follow their lines.** A definition used only by test lines, or whose term occurs in no "
             "training text, is in `example/test/definitions.jsonl`.\n")
    L.append("## Training-only ontology artifacts\n")
    L.append("`ontology_provenance/nrs_tools/atoms_train.py` derives, from the lists below: `ontology/ATOMS_train.md`, "
             "`library/splits/train/TrafficSpec/Core/Vocab/Atoms.lean` and `library/splits/train/TrafficSpec/Core/Vocab/Ontology/*.lean` "
             "(generated from `ATOMS_train.md` by `gen_ontology.py --atoms … --out …`). A training run swaps these over the "
             "full files; the tree under `splits/train` mirrors the library. The other Core files are audited, not split: "
             "see `SPLIT_AUDIT.md`.\n")
    L.append("## Test lines and why\n")
    L.append("| line | tier | theme | brings |\n|---|---|---|---|")
    for x in test:
        L.append(f"| `{x['id']}` | {x['tier']} | {x['theme']} | {TEST[x['id']]} |")
    L.append(f"\nThemes in the test set: {dict(sorted(themes.items()))}.\n")
    L.append("## Atoms brought only by the test set\n")
    L.append("These atoms have no support in any training line. The training-only `ATOMS_train.md`, "
             "`Ontology/*` and `Atoms.lean` omit them; a training run that needs them has to discover them.\n")
    L.append("| atom | test lines that mention it |\n|---|---|")
    for a in test_only_atoms:
        L.append(f"| `{a}` | {', '.join(sorted(support[a]))} |")
    L.append("\n## Enumeration values brought only by the test set\n")
    L.append("Values of atoms that stay in the training ontology, but whose value no training line mentions "
             "(keyword lexicon; reviewed by hand in `split.py`).\n")
    L.append("| value | test lines |\n|---|---|")
    for v in test_only_values:
        L.append(f"| `{v}` | {', '.join(sorted(lex_values[v]))} |")
    L.append("\n## Derived concepts whose only provenance is a test line\n")
    L.append("Not atoms (ATOMS.md §9); reported for the audit of `Derived.lean`, which is not split.\n")
    for a in test_only_drv:
        L.append(f"- `{a}`: {', '.join(sorted(drv_support[a]))}")
    L.append("\n## Atoms with no textual support on either side\n")
    L.append(f"{', '.join(f'`{a}`' for a in zero)} — ontology design (equipment every source can observe), kept in the training ontology.\n")
    L.append("## Definitions moved to the test side\n")
    for did, why in def_reasons:
        L.append(f"- `{did}`: {why}")
    L.append("\n## Atoms shared by both sides (the test set also reuses the known vocabulary)\n")
    L.append(f"{len(both_atoms)} atoms: {', '.join(f'`{a}`' for a in both_atoms)}\n")
    L.append("## What was rejected, and why\n")
    L.append("- School zones (NRS 484B.363(1)–(4)), which would have brought `dev.speed_limit_beacon`: training lines "
             "NRS 484B.650(1) and 484B.403(1) reference them as exceptions, so moving them breaks self-containment.")
    L.append("- Lane-control signals (NRS 484B.307(12)): referenced by NRS 484B.300(1) (obedience to devices).")
    L.append("- The white-cane stop (LVMC 11.30.140(B)) and the school-crossing signal (LVMC 11.46.030): referenced by "
             "the pedestrian-signal lines NRS 484B.283(1).")
    L.append("- Centre turn lanes (NRS 484B.223(2),(3)) and the bridge sight-line rule (484B.213(2)(c)): referenced by "
             "484B.650(1), 484B.200(1) and 484B.270(2)(b).")
    L.append("- Safety zones (NRS 484B.110, .450(1)(h)): the pedestrian-signal lines 484B.283(1)(d) also name them, so the "
             "atom would not be test-only.")
    L.append("- Tour buses and the curb colour code (LVMC 11.52.030(A)): the colour code is the key to most municipal "
             "parking lines; moving it would gut the training parking corpus.")
    (AUDIT_DIR / "SPLIT.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    for a in ("st.roundabout", "ru.school_bus", "dev.school_bus_signal", "sig.headlamp", "sig.position_lamp", "sig.reverse_lamp", "sig.door_open", "kin.steer_angle", "kin.parking_brake"):
        print(f"  {a}: lex={sorted(lex_atoms.get(a, []))} prov={sorted(prov.get(a, []))}")
    for v in ("dev.speed_limit_sign=structure_maximum",):
        print(f"  {v}: lex={sorted(lex_values.get(v, []))}")
    print(f"train {len(train)} test {len(test)} defs {len(defs_train)}/{len(defs_test)}")
    print("test-only atoms:", test_only_atoms)
    print("test-only values:", test_only_values)
    print("test-only drv:", test_only_drv)
    print("zero:", zero)
    print("back refs:", back_refs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
