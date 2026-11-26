"""One gate failure repeated across laws and sessions: a signal that the run should stop and the operator look.

A node's gate that ends `CHECK_FAIL` names each failed check on a detail line. A line is compared
across nodes with the node's own id replaced by `<node>`, so a check that fails the same way in two
nodes gives the same signature. Every line counts, one that names another rule or no rule at all
included, except the notes a gate adds whatever the candidate (`GENERIC_NOTES`), which say how the
gate ran, not what failed.

Each occurrence is kept with the session that wrote the failing node's record: the plan session (a
batch of the iteration's plan, or its one session), the node repair session that revised it, or, for a
node held from an earlier iteration, the session that wrote it there. The nodes one session wrote share
its readings, so their common failure is one mistake, which node repair answers; only distinct sessions
are independent evidence of a shared input (the run's reading, Core, the harness) that no node can
change. A signature is due when its occurrences reach `SHARED_FAILURE_LAWS` different laws (several
nodes of one law count as one law) written by at least `SHARED_FAILURE_SESSIONS` different sessions;
with `SHARED_FAILURE_ACROSS_ITERATIONS` its occurrences are counted over the run's iterations (a
signature that has not paused the run is carried into the next iteration's progress), else over one
iteration. A due signature stops the node stage from submitting further sessions, and the run stops
as `paused_defect` once the running sessions end.

The signal proves nothing about the cause: independent sessions may have made the same mistake. The
gates are charged as any gate is; the pause only stops spending until the operator has looked. Every
pause is recorded in `shared_failure_pauses.jsonl` of the run with its signatures, each one's sessions
with the laws they wrote, its laws, nodes and sessions with each node's raw lines and task directory,
and the run's spend by vendor at that point. A signature that has paused the run once never pauses it
again: the resume that follows is the operator's answer to it, and the launch that resumes records that
answer in the same file (a row `answered` with the number of pauses it answers). A pause no later row
answers is active: it is listed with the run's other stops until then, and only a resume answers it;
no acknowledgement of another stop does.
"""
from __future__ import annotations

import re
import time
from pathlib import Path

from . import jsonl, paths
from .budget import fold

SHARED_FAILURE_LAWS = 3
SHARED_FAILURE_SESSIONS = 2
SHARED_FAILURE_ACROSS_ITERATIONS = True
PAUSES = "shared_failure_pauses.jsonl"
#: The key of an iteration's progress that holds the occurrences (`SharedFailures.seen`).
PROGRESS = "shared_failure_sessions"
#: The beginnings of the notes a gate verdict carries whatever the candidate: a witness phase stopped
#: at its deadline (`gate.Cut.note`) and a session's gate run not counted against its budget
#: (`code._uncounted`). They are never compared.
GENERIC_NOTES = ("the evaluation was stopped at its deadline;", "this run was not counted against the budget:")


class DefectPaused(RuntimeError):
    """One gate failure was repeated across laws and sessions: the run pauses for the operator."""


def signature(node_id: str, line: str) -> str:
    """The line with the node's id replaced by `<node>`; another node's id, a sibling's included, is kept."""
    return re.sub(rf"(?<![\w-]){re.escape(node_id)}(?![\w-])", "<node>", " ".join(str(line).split()))


def name(run_dir: Path, path) -> str:
    """A session's or a task's directory as the run's state keeps it: relative to the run's directory."""
    p = paths.local(path)
    try:
        return p.resolve().relative_to(Path(run_dir).resolve()).as_posix()
    except ValueError:
        return str(path)


def sessions_of(occurrences: dict) -> dict[str, list[str]]:
    """session ↦ the laws whose failing nodes it wrote."""
    out: dict[str, set] = {}
    for law, nodes in occurrences.items():
        for by_session in nodes.values():
            for s in by_session:
                out.setdefault(s, set()).add(law)
    return {s: sorted(laws) for s, laws in sorted(out.items())}


def carried(run_dir: Path, seen: dict) -> dict:
    """What the next iteration's progress starts with: the occurrences of the signatures that have not
    paused the run, when they are counted across iterations, else none."""
    if not SHARED_FAILURE_ACROSS_ITERATIONS:
        return {}
    paused = {s for row in jsonl.read_strict(Path(run_dir) / PAUSES) for s in row.get("signatures", [])}
    return {s: occ for s, occ in seen.items() if s not in paused}


class SharedFailures:
    """The `CHECK_FAIL` signatures of the node gates, each with the laws, nodes and sessions it occurred
    in, kept in `seen` (a dict the iteration's progress persists, so a resume of the iteration keeps the
    count): signature ↦ law ↦ node ↦ session ↦ {"lines": raw lines, "task": the coding task directory}."""

    def __init__(self, run_dir: Path, seen: dict):
        self.dir, self.file, self.seen = Path(run_dir), Path(run_dir) / PAUSES, seen
        self.paused_before = {s for row in jsonl.read_strict(self.file) for s in row.get("signatures", [])}

    def record(self, law: str, node_id: str, verdict: str, details: list[str], session, task) -> None:
        """Adds a node's gate outcome; `session` is the directory of the session that wrote the node's
        record, `task` that of its coding task."""
        if verdict != "CHECK_FAIL":
            return
        for line in details:
            if " ".join(str(line).split()).startswith(GENERIC_NOTES):
                continue
            sig = signature(node_id, line)
            at = self.seen.setdefault(sig, {}).setdefault(law, {}).setdefault(node_id, {}).setdefault(
                name(self.dir, session), {"lines": [], "task": name(self.dir, task)})
            if line not in at["lines"]:
                at["lines"].append(line)

    def due(self) -> list[str]:
        """The signatures that reached both bounds and have never paused the run: read from `seen`, so a
        resume of the iteration finds a bound reached before the stop."""
        return sorted(s for s, occ in self.seen.items() if s not in self.paused_before
                      and len(occ) >= SHARED_FAILURE_LAWS and len(sessions_of(occ)) >= SHARED_FAILURE_SESSIONS)

    def pause(self, signatures: list[str], iteration: int) -> str:
        """Records the pause and returns its stop reason."""
        spent, _unresolved, _settled, _vendors = fold(jsonl.read_strict(self.file.parent / "usage.jsonl"))
        row = {"iteration": iteration, "signatures": signatures,
               "sessions": {s: sessions_of(self.seen[s]) for s in signatures},
               "occurrences": {s: self.seen[s] for s in signatures},
               "spent_usd": {v: round(c, 4) for v, c in spent.items()}}
        jsonl.append_atomic(self.file, row)
        self.paused_before |= set(signatures)
        each = "; ".join(f"`{s}` in {len(self.seen[s])} laws ({', '.join(sorted(self.seen[s]))}) written by "
                         f"{len(row['sessions'][s])} sessions ({', '.join(row['sessions'][s])})" for s in signatures)
        where = f"over the run up to iteration {iteration}" if SHARED_FAILURE_ACROSS_ITERATIONS else f"in iteration {iteration}"
        return (f"one gate failure was repeated across laws and sessions {where}: {each}. No further session was "
                f"submitted; the gates were charged as usual. Raw lines, nodes, sessions and spend are in {self.file.name}. "
                "If the cause is a shared input the nodes cannot change (the reading, Core), fix it and check the resume contract before "
                "resuming: a changed semantic input needs a new run; `python -m harness reopen` restores the laws' budgets. "
                "If the nodes are wrong, resume with the same command; these signatures do not pause the run again")


def unanswered(run_dir: Path) -> list[tuple[int, dict]]:
    """The run's pauses no later launch answered: (ordinal among its pauses, from 1; the pause row)."""
    rows = jsonl.read_strict(Path(run_dir) / PAUSES)
    pauses = [r for r in rows if "signatures" in r]
    answered = max([int(r["answered"]) for r in rows if "answered" in r] or [0])
    return [(i, r) for i, r in enumerate(pauses, 1) if i > answered]


def answer(run_dir: Path) -> None:
    """A launch that resumes the run answers every pause recorded before it (one row, when any is open)."""
    f = Path(run_dir) / PAUSES
    if unanswered(run_dir):
        n = sum(1 for r in jsonl.read_strict(f) if "signatures" in r)
        jsonl.append_atomic(f, {"answered": n, "at": time.strftime("%Y-%m-%dT%H:%M:%S")})
