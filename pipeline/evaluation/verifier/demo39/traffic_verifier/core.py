"""Run the packaged monitor on one trace and join its rule verdicts into law verdicts.

A trace is a scenes-only JSON document (`{"scenes": [...]}`) in the Core trace format; a manifest
says, per atom id, whether the source observes it (`exact`, `estimate:<class>`, `subject`) or not
(`absent`). Each registered rule is monitored in its own process, under a deadline. A rule's verdict
joins its groundings' episode verdicts; a law's verdict joins its rules' verdicts. In both joins the
order is: violated, undecided (the deadline passed or the monitor failed), unknown, compliant,
not applicable — the first present wins. A rule the manifest leaves unsupported is unknown.

By default only the trace's subject (the ego) is judged: the monitor evaluates, for each rule, the
groundings that bind its subject binder to the subject, and the other road users enter only where a
rule ranges over them. `all_road_users=True` judges every road user the rule can bind.

By default the trace is focused on the subject first (`focus.py`): of its intersections and
carriers, only those that concern the subject are kept, where its occupancy is known; `focus=False`
keeps the trace whole. The report's `focus` says what was kept, or why the trace was left whole.

An intake (`intake.py`, off by default) takes the data in by its parser's profile first: the
classes and kinds the source declares it cannot produce are read as not present, so the rules that
ask about them can decide; the report's `intake` names what was converted.

`skip_edge_truncated=True` (the default) leaves out of each grounding's join the observations at
which its verdict is unknown for no reason but a window that reaches past the trace's start or end
(`window_truncated:*`): the trace does not let the rule read them. A stretch unknown for a truncation
and another reason is kept; a grounding none of whose observations the rule can read keeps its
unknown. Each grounding reports the stretches left out (`edge_truncated_ms`, the first and last
observation of each) beside its own first and last observation (`span_ms`). An act inside a stretch
left out is not judged at all, and the grounding's verdict no longer shows it.

A rule whose verdicts rest on an approved abstraction (the monitor names it on the rule's line) is
partial coverage: its verdict checks the conduct the rule states, not full compliance with the law.
Each rule and each law carries `abstractions` and `partial_coverage`; a law is partial coverage when
any of its rules is, and its verdict is never full statutory compliance.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import focus as focusing, normalize

PKG = Path(__file__).resolve().parents[1]
DATA = PKG / "data"
MONITOR = PKG / "lean" / ".lake" / "build" / "bin" / "monitor"
EXPLAIN = PKG / "lean" / ".lake" / "build" / "bin" / "explain"
MAX_EXPLAINED = 2          # violated groundings explained per rule
ORDER = ("violated", "undecided", "unknown", "compliant", "not_applicable")


class VerifierError(Exception):
    pass


def _join(verdicts) -> str:
    vs = set(verdicts)
    return next((v for v in ORDER if v in vs), "not_applicable")


def laws() -> dict:
    """The packaged rules: rule id -> {law, title, text}."""
    return json.loads((DATA / "rules.json").read_text(encoding="utf-8"))["rules"]


def _edge_only(seg: dict) -> bool:
    """An unknown stretch whose every reason is a window reaching past the trace's start or end."""
    return seg["verdict"] == "unknown" and bool(seg["reasons"]) and all(r.startswith("window_truncated:") for r in seg["reasons"])


def _skip_edge(g: dict, segments: list[dict]) -> None:
    """Join the grounding's verdict and unknown reasons over its stretches without the edge-only ones;
    where none remains, its verdict and reasons are kept."""
    left, kept = [s for s in segments if _edge_only(s)], [s for s in segments if not _edge_only(s)]
    stretches: list[list[int]] = []
    for i, s in enumerate(segments):          # consecutive edge-only runs are one stretch
        if _edge_only(s):
            if i and _edge_only(segments[i - 1]):
                stretches[-1][1] = s["to"]
            else:
                stretches.append([s["from"], s["to"]])
    g["edge_truncated_ms"] = stretches
    g["span_ms"] = [segments[0]["from"], segments[-1]["to"]] if segments else []
    if left and kept:
        g["verdict"] = _join(s["verdict"] for s in kept)
        g["unknown_reasons"] = sorted({r for s in kept if s["verdict"] == "unknown" for r in s["reasons"]})


def _rule_report(rule: str, lines: list[dict], skip_edge_truncated: bool = True) -> dict:
    head = next((d for d in lines if d.get("kind") == "rule" and d.get("rule") == rule), None)
    rows = [d for d in lines if d.get("kind") == "grounding" and d.get("rule") == rule]
    if head is None:
        return {"rule": rule, "verdict": "undecided", "error": "the monitor reported nothing for this rule"}
    segs = [d for d in lines if d.get("kind") == "segments" and d.get("rule") == rule]
    groundings = []
    for d in rows:
        g = {
            "binding": d["grounding"],
            "verdict": d["episode"]["verdict"],
            "violated_ms": [[t["from"], t["to"]] for t in d["timeline"] if t["verdict"] == "violated"],
            "unknown_reasons": sorted(d.get("unknowns") or {}),
        }
        if skip_edge_truncated:
            _skip_edge(g, next(s["segments"] for s in segs if s["grounding"] == d["grounding"]))
        groundings.append(g)
    if head["support"] == "unsupported":
        verdict = "unknown"
    elif not groundings:
        verdict = "not_applicable"
    else:
        verdict = _join(g["verdict"] for g in groundings)
    abstractions = list(head.get("abstractions", []))
    return {"rule": rule, "verdict": verdict, "support": head["support"], "absent_atoms": head["absent"],
            "abstractions": abstractions, "partial_coverage": bool(abstractions), "groundings": groundings}


def _run_rule(rule: str, trace: Path, manifest: Path, timeout: float, all_road_users: bool,
              skip_edge_truncated: bool = True) -> tuple[dict, dict | None]:
    cmd = [str(MONITOR), "--rules", rule, *([] if all_road_users else ["--subject-only"]), "--json",
           *(["--segments"] if skip_edge_truncated else []),
           "--manifest", str(manifest), "--reading", str(DATA / "reading.json"), str(trace)]
    t0 = time.monotonic()
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return {"rule": rule, "verdict": "undecided", "error": f"deadline of {timeout:g} s passed",
                "seconds": round(time.monotonic() - t0, 1)}, None
    secs = round(time.monotonic() - t0, 1)
    if p.returncode != 0:
        return {"rule": rule, "verdict": "undecided", "error": (p.stderr.strip() or f"exit {p.returncode}")[-800:],
                "seconds": secs}, None
    lines = [json.loads(x) for x in p.stdout.splitlines() if x.strip()]
    rep = _rule_report(rule, lines, skip_edge_truncated)
    rep["seconds"] = secs
    return rep, next((d for d in lines if d.get("kind") == "source"), None)


def _explain(rep: dict, trace: Path, manifest: Path, timeout: float) -> None:
    """Attach to each violated grounding (at most MAX_EXPLAINED) why the rule is violated at the
    first observation of its first violated interval, as the explain program reports it."""
    for g in [g for g in rep.get("groundings", []) if g["violated_ms"]][:MAX_EXPLAINED]:
        at = g["violated_ms"][0][0]
        cmd = [str(EXPLAIN), "--manifest", str(manifest), "--reading", str(DATA / "reading.json"),
               "--rule", rep["rule"], "--at", str(at)]
        for name, track in g["binding"].items():
            cmd += ["--bind", f"{name}={track}"]
        try:
            p = subprocess.run(cmd + [str(trace)], capture_output=True, text=True, timeout=timeout)
            g["explanation"] = p.stdout.splitlines() if p.returncode == 0 else [f"(explain failed: {p.stderr.strip()[-300:]})"]
        except subprocess.TimeoutExpired:
            g["explanation"] = [f"(explain did not finish within {timeout:g} s)"]
        g["explained_at_ms"] = at


def _scan(rep: dict, trace: Path, manifest: Path, timeout: float) -> None:
    """Attach to every grounding of the rule (`scan`) the observations the explain program chooses
    itself, each with why it was chosen, the verdict there, the walked binder classes,
    applicability and obligation as trees, and their text: the first observation of each violated
    interval; else the first unknown and the engaged observation closest to a comparison's
    boundary; else, never engaged, the observation closest to applying."""
    for g in rep.get("groundings", []):
        cmd = [str(EXPLAIN), "--manifest", str(manifest), "--reading", str(DATA / "reading.json"),
               "--rule", rep["rule"], "--scan", "--json"]
        for name, track in g["binding"].items():
            cmd += ["--bind", f"{name}={track}"]
        try:
            p = subprocess.run(cmd + [str(trace)], capture_output=True, text=True, timeout=timeout)
            if p.returncode == 0:
                out = json.loads(p.stdout)
                g["scan"] = out["groundings"][0]["explanations"] if out["groundings"] else []
                g["scan_notes"] = out["groundings"][0]["choice_notes"] if out["groundings"] else [f"support {out['support']}"]
            else:
                g["scan_error"] = p.stderr.strip()[-300:]
        except subprocess.TimeoutExpired:
            g["scan_error"] = f"explain did not finish within {timeout:g} s"
        except (ValueError, IndexError, KeyError) as e:
            g["scan_error"] = f"explain printed no readable JSON: {e}"


def verify(trace, manifest=None, *, rules=None, law_ids=None, timeout: float = 600, jobs: int = 2,
           normalize_input: bool = True, explain=True, intake: str | None = None, all_road_users: bool = False,
           focus: bool = True, skip_edge_truncated: bool = True, workdir=None) -> dict:
    """Verify one trace. Returns {"violated_laws": [...], "laws": {law: {...}}, "source": ..., "notes": [...]}.

    trace, manifest   paths; without a manifest every atom is taken as observed (`exact`)
    rules, law_ids    restrict to these rule ids or law ids (default: every packaged rule)
    timeout           seconds per rule; a rule past it is `undecided`
    jobs              rules monitored at once (each process holds the decoded trace in memory)
    normalize_input   align the manifest and trace with the packaged ontology first (default on)
    intake            a parser profile (`intake.PROFILES`, e.g. "carla") to take the data in by, or None
                      (default): the data as delivered, every absent atom blanked
    all_road_users    False (default): judge only the trace's subject (the ego); True: every road user
    focus             True (default): keep only the intersections and carriers that concern the subject,
                      where its occupancy is known; False: the whole trace
    skip_edge_truncated  True (default): leave out of each grounding's join the stretches unknown only because
                      a window reaches past the trace's start or end (reported in `edge_truncated_ms`);
                      False: every observation joins
    explain           True: for each violated grounding, say why the rule fails at its first violated
                      observation; "all": also, for every grounding whatever its verdict, explain the
                      observations the explain program chooses (`scan`); False: explain nothing
    """
    if not MONITOR.exists():
        raise VerifierError(f"the monitor is not built: run {PKG / 'install.sh'}")
    table = laws()
    chosen = [r for r in table if (rules is None or r in rules) and (law_ids is None or table[r]["law"] in law_ids)]
    if not chosen:
        raise VerifierError("no packaged rule matches the selection")
    if intake and not normalize_input:
        raise VerifierError("an intake rewrites the trace and manifest: it needs normalize_input")
    if intake and manifest is None:
        raise VerifierError("an intake reads the source's manifest: give one")
    tmp = Path(workdir) if workdir else Path(tempfile.mkdtemp(prefix="traffic_verifier_"))
    tmp.mkdir(parents=True, exist_ok=True)
    try:
        notes: list[str] = [] if all_road_users else ["only the trace's subject (the ego) is judged"]
        if skip_edge_truncated:
            notes.append("stretches unknown only because a window reaches past the trace's start or end are left out of each grounding's join")
        trace, manifest = Path(trace), (Path(manifest) if manifest else None)
        if manifest is None:
            manifest = tmp / "default_manifest.json"
            shutil.copy(DATA / "default_manifest.json", manifest)
            notes.append("no manifest given: every atom is taken as observed (exact)")
        taken = None
        if normalize_input:
            trace, manifest, more, taken = normalize.prepare(trace, manifest, tmp, DATA / "atom_ids.json", intake,
                                                             DATA / "kinds.json")
            notes += more
        focused = None
        if focus:
            trace, focused = focusing.apply(trace, tmp / "focused.json")
            notes.append(f"focus: kept {focused['intersections']['kept']} of {focused['intersections']['of']} intersection(s) and "
                         f"{focused['carriers']['kept']} of {focused['carriers']['of']} carrier(s)" if focused["applied"]
                         else f"focus not applied: {focused['reason']}")
        with ThreadPoolExecutor(max_workers=max(1, jobs)) as pool:
            done = list(pool.map(lambda r: _run_rule(r, trace, manifest, timeout, all_road_users, skip_edge_truncated), chosen))
            if explain and EXPLAIN.exists():
                list(pool.map(lambda d: _explain(d[0], trace, manifest, timeout), [d for d in done if d[0]["verdict"] == "violated"]))
            if explain == "all" and EXPLAIN.exists():
                list(pool.map(lambda d: _scan(d[0], trace, manifest, timeout), done))
        source = next((s for _, s in done if s), None)
        by_law: dict[str, dict] = {}
        for rep, _ in done:
            meta = table[rep["rule"]]
            law = by_law.setdefault(meta["law"], {"law": meta["law"], "title": meta.get("title", ""), "rules": []})
            law["rules"].append(rep)
        for law in by_law.values():
            law["verdict"] = _join(r["verdict"] for r in law["rules"])
            law["abstractions"] = sorted({a for r in law["rules"] for a in r.get("abstractions", [])})
            law["partial_coverage"] = bool(law["abstractions"])
        return {"trace": str(trace), "source": source, "notes": notes, "intake": taken, "focus": focused,
                "violated_laws": sorted(l for l, v in by_law.items() if v["verdict"] == "violated"),
                "undecided_laws": sorted(l for l, v in by_law.items() if v["verdict"] == "undecided"),
                "partial_coverage_laws": sorted(l for l, v in by_law.items() if v["partial_coverage"]),
                "laws": dict(sorted(by_law.items()))}
    finally:
        if not workdir:
            shutil.rmtree(tmp, ignore_errors=True)
