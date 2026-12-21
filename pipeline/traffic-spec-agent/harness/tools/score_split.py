"""Score a test run against the split's test-only atoms . The run never sees this file."""
from __future__ import annotations
import json
import sys
from pathlib import Path
from ..store import jsonl, paths
from ..store.gaps import GapLedger
from ..store.ledger import Ledger


def _scanner():
    """`nrs_tools.atom_lexicon.scan` (`paths.ontology_tool`): the lexicon that finds atom and value
    ids in a text. A tool not found or not importable stops the scoring: recall is never measured
    without it."""
    tool = paths.ontology_tool("atom_lexicon")
    if tool is None:
        raise SystemExit(f"nrs_tools.atom_lexicon is not found: neither {paths.ONTOLOGY_TOOLS / 'nrs_tools'} nor PYTHONPATH "
                         "has it; the split cannot be scored without it")
    sys.path.insert(0, str(tool.parent.parent))
    try:
        from nrs_tools import atom_lexicon   # type: ignore
    except Exception as e:
        raise SystemExit(f"nrs_tools.atom_lexicon ({tool}) cannot be imported ({type(e).__name__}: {e}); "
                         "the split cannot be scored without it") from e
    return atom_lexicon.scan


def score(run_id: str, split_atoms: Path) -> dict:
    from ..store.state import stored_run_refusal
    why = stored_run_refusal(run_id)                     # its raw version first: another version's run is not scored
    if why:
        raise SystemExit(f"run `{run_id}` cannot be scored by this harness: {why}")
    split = json.loads(split_atoms.read_text(encoding="utf-8"))
    test_only = set(split["test_only_atoms"]) | set(split["test_only_values"]) | set(split.get("test_only_primitives", []))
    run_dir = paths.run_dir(run_id)
    ledger = Ledger(run_dir / "ledger.jsonl", [], 1)
    # the gaps the run filed, as filed (`gaps_measured.jsonl`, append-only); then, for a gap filed
    # before that record existed, its row still live or archived with the run (`gaps.jsonl`), once
    # each by id: no decision or archive changes a finished run's score
    own = lambda g: str(g.get("proposed_in", "")).startswith(run_id + "/")
    proposed: list[dict] = []
    for g in (jsonl.read_strict(run_dir / "gaps_measured.jsonl")
              + [g for g in GapLedger(paths.GAPS_DIR).rows + jsonl.read_strict(run_dir / "gaps.jsonl") if own(g)]):
        if g.get("id") not in {p.get("id") for p in proposed}:
            proposed.append(g)
    scan = _scanner()
    found = [(a | v) & test_only for a, v in (scan(g.get("span", "") + " " + str(g.get("proposal", ""))) for g in proposed)]
    hits = set().union(*found)
    recall = len(hits) / len(test_only) if test_only else 1.0
    precision = sum(1 for f in found if f) / len(proposed) if proposed else 1.0
    approximations = []
    acc = run_dir / "accepted_nodes.jsonl"
    if acc.exists():
        for l in acc.read_text(encoding="utf-8").splitlines():
            if not l.strip():
                continue
            n = json.loads(l)
            for e in n.get("elements", []):
                text = next((s["text"] for s in n.get("segmentation", []) if s["id"] == e.get("span")), "")
                a, v = scan(text)
                if (a | v) & test_only:
                    approximations.append((n["node_id"], e.get("span"), sorted((a | v) & test_only)))
    return {"laws": ledger.counts(), "gaps_proposed": len(proposed), "test_only": len(test_only),
            "gap_recall": round(recall, 3), "gap_precision": round(precision, 3),
            "approximations": approximations}
