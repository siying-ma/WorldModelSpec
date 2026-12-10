"""One agent session with the run's options: effort, budget, and a relaunch when the session never ran.

A session that the account or the API refused (a usage limit, an API error, a crash, a transport
failure, a timeout with no answer) is not the agent's failure and is never counted as an attempt
against a law. Each task (its directory and label, which belong to one attempt) may launch at most
`session_retries + 1` times per loop launch: the first launch and `session_retries` relaunches.
Every launch is recorded in the task's directory before it starts, with the loop launch's generation
(the owner's nonce), and the count of failed launches of the current generation is tested before
launching, so a resume of the same loop launch continues the count, a process ended during a call
still counts its launch, and a new loop launch (the operator's relaunch) grants a new allowance. The
same task attempted again in a new directory (the coder of a node in a later iteration or another
candidate) continues the count with the launches that did not run in its other directories since it
last ran, so an outage never gets a fresh allowance from a new directory. A
relaunch comes after `retry_wait` seconds and after the caller's `relaunch` (a coding task restores
its files to its baseline, a plan removes what the launch wrote). When the allowance is spent the
phase reports `SessionUnavailable`: the task is held and reported, never charged. A deterministic
bad request (400, 404, 422) is the harness's input to fix: it is reported at once (`BadRequest`) and
the digest of the effective request is recorded, so the same request is never sent again, in any
generation; a changed request (another prompt, model, effort, output cap or tool schema) may be. A session cut off by
its turn cap, budget cap or timeout ran: with `relaunch_cut_off` (a coding task) it is relaunched
at once, after `relaunch_cut_off` has prepared the relaunch and returned what the relaunch's prompt
adds (a coding task keeps the candidate the launch left and says so), and once those relaunches are
spent its record is returned with `cut_off` set, so the caller's own gate judges what it left;
without, its record's `cut_off` tells the caller. No launch or relaunch starts once the owner's stop event is set. The
OpenAI client does not retry: the session's relaunch is the one retry.

`run` launches a Claude session, or one tool-less call of the second vendor (a reader, a judge).
`run_tools` drives a reviewer's session with the second vendor, whose only tools are the harness's
checks and its submission: one budget reservation per request, one deadline per session.
`call_once` sends one tool-less call of the second vendor exactly once, with no relaunch, its request
body kept on disk before anything is sent and reserved at that body's byte bound, its answer kept on
disk before its cost is counted;
`recover_call` settles such a call that a stopped process left.
"""
from __future__ import annotations
import glob
import gzip
import hashlib
import json
import time
import zlib
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Optional
from . import runner
from ..store import budget, jsonl, owner, paths
from ..store.state import Options


class SessionUnavailable(RuntimeError):
    pass


class BadRequest(SessionUnavailable):
    """The API rejected the request itself (400, 404, 422): a harness defect in the input, reported, never retried."""


#: Trees under the pipeline root no agent session may write: the frozen artifacts, the harness,
#: the corpus, the readings, the gap ledger, the registries and the build files.
PROTECTED = ["harness", "prompts", "ontology", "laws", "scripts", "config", "library/TrafficSpec/Readings", "library/TrafficSpec/Gaps",
             "library/TrafficSpec/Core", "library/splits", "library/TrafficSpec/Tests",
             "library/TrafficSpec/Index.lean", "library/TrafficSpecWitness.lean", "library/TrafficSpec.lean",
             "library/lakefile.lean", "library/lakefile.toml", "library/lake-manifest.json", "library/lean-toolchain",
             "library/.run.lock", *(f"library/{n}" for n in owner.HARNESS_FILES), *(f"library/.{n}.tmp-*" for n in owner.HARNESS_FILES),
             "README.md", "setup.sh", "pyproject.toml"]
#: The run's records under `results/<run>/`, by name: a session's own outputs live in that tree
#: too (a plan directory's `blueprint.jsonl`, a task directory's `task_result.md`), so a suffix
#: pattern over the whole tree would deny the session what it exists to write.
RUN_RECORDS = ["results/*/ledger.jsonl", "results/*/concept_ledger.jsonl", "results/*/accepted_nodes.jsonl",
               "results/*/accepted_concepts.jsonl", "results/*/state.json", "results/*/mapping.json",
               "results/*/options.json", "results/*/reading.json", "results/*/summary.json", "results/*/AUTO_NOTES.md", "results/*/TO_USER.md", "results/*/AGGREGATE_DOWNGRADES.md", "results/*/OBSERVABLE_READINGS.md",
               "results/*/coder_doubts.jsonl",
               "results/*/iter-*/validate/**", "results/*/iter-*/integrate/**",
               "results/*/library_snapshot/**"]
#: What a kind of session may not touch of the other phases' output.
OTHER_PHASES = {"plan": ["results/*/iter-*/code/**"], "code": ["results/*/iter-*/plan/**", "results/*/iter-*/repair/**"]}
#: Trees under the repository root (above the pipeline) no agent session may write.
PROTECTED_REPO = ["CLAUDE.md", ".claude", "pipeline/DesignFile", "pipeline/ontology_provenance",
                  "pipeline/carla_scene_graphs", "pipeline/datasets"]
#: What no agent session may read, under the pipeline root: the held-out laws and every file that
#: carries them or their withheld vocabulary (the full corpus, the roster, the split's rows, the full
#: ontology and the full Core variant).
UNREADABLE = ["laws/example/test", "laws/full_list", "laws/example/law-split.json", "laws/audit_and_scripts/split_atoms.json",
              "ontology/ATOMS.md", "library/splits/full"]
#: What no agent session may read, under the repository root: the driving data a run is evaluated on.
UNREADABLE_REPO = ["pipeline/datasets"]
WRITE_TOOLS = ("Edit", "Write", "MultiEdit", "NotebookEdit")
#: The whole tool set of each kind of session (`--tools`): no search, no web, no subagent, whatever the
#: CLI adds. A reader or a judge answers from its prompt with no tool at all.
PLAN_TOOLS = ["Read", "Write", "Edit", "MultiEdit", "Bash"]       # the plan session runs its validator
REPAIR_TOOLS = ["Read", "Write", "Edit", "MultiEdit"]
CODE_TOOLS = ["Read", "Write", "Edit", "MultiEdit", "Bash"]       # the coding session runs its gate


def _abs(p: Path) -> str:
    """An absolute path in the form a permission rule takes (`//` then the path without its root)."""
    return "//" + str(Path(p).resolve()).lstrip("/")


def plan_allow(plan_dir: Path, validate_cmd: str) -> list[str]:
    """What a plan session may do: read and write its own directory, and run the validator once
    per call, exactly as the prompt gives the command."""
    return [f"{t}({_abs(plan_dir)}/**)" for t in ("Read",) + WRITE_TOOLS] + [f"Bash({validate_cmd})"]


def code_allow(own_files: list[Path], task_dir: Path, gate_cmd: str) -> list[str]:
    """What a coding session may do: read Core, read and edit its own two files, read and write
    its task directory (its result note), and run the gate, exactly as the prompt gives the
    command. Everything else — the harness, the corpus, the readings, other nodes, the run's
    records — is out of reach."""
    rules = [f"Read({_abs(paths.CORE)}/**)"]
    for f in own_files:
        rules += [f"{t}({_abs(f)})" for t in ("Read",) + WRITE_TOOLS]
    rules += [f"{t}({_abs(task_dir)}/**)" for t in ("Read",) + WRITE_TOOLS]
    rules.append(f"Bash({gate_cmd})")
    return rules


def harness_env(shell_timeout: float | None = None) -> dict[str, str]:
    """`python -m harness` resolves from any working directory. With `shell_timeout` (seconds), a
    shell command may run that long in the foreground: a gate waits for the library lock behind
    other sessions' gates and then runs, and only the session's own limit bounds both."""
    env = {"PYTHONPATH": str(paths.REPO.resolve())}
    if paths.LIBRARY.resolve() != (paths.REPO / "library").resolve():   # a session coding in a candidate: its gate runs there
        from ..phases.candidate import CANDIDATE_ENV
        env[CANDIDATE_ENV] = str(paths.LIBRARY.parent.parent.resolve())
    if shell_timeout:
        ms = str(int(shell_timeout * 1000))
        env.update({"BASH_DEFAULT_TIMEOUT_MS": ms, "BASH_MAX_TIMEOUT_MS": ms})
    return env


def config_dirs() -> list[Path]:
    """Claude Code's own configuration and memory directories: what a session could otherwise read
    or write regardless of the allow-list, since the tool treats its memory as its own. Both the
    directory the environment names (`CLAUDE_CONFIG_DIR`, the account the run uses) and the
    default one (`~/.claude`) are denied to every session, for reading and for writing, so that
    neither account's memory reaches a session; a directory the pipeline itself lives under is
    not denied."""
    import os
    repo = paths.REPO.resolve()
    named = [Path(os.environ["CLAUDE_CONFIG_DIR"])] if os.environ.get("CLAUDE_CONFIG_DIR") else []
    out: set[Path] = set()
    for d in named + [Path.home() / ".claude"]:
        if repo.is_relative_to(d.resolve()):
            continue
        # both spellings: the path as named and the path with its links resolved, since a rule
        # matches the spelling the tool uses
        out |= {d, d.resolve()}
    return sorted(out, key=str)


def deny_rules(kind: str, run_id: str | None = None) -> list[str]:
    """Permission rules that hold whatever the allow-list says, for a session of `kind` (`plan`,
    `code`): every protected tree is denied to every write tool; the held-out laws, the files that
    carry them or their withheld vocabulary, the driving data, and (with `run_id`) every other run's
    results are denied to reading; Claude Code's configuration and memory directories are denied to
    reading and writing alike, and `git` is denied to the shell. A plan session may also not touch
    the library. The allow-list is the first wall; these rules are the second; the gate's repository
    digest is the third."""
    repo = paths.REPO.resolve()
    top = repo.parents[1]
    trees = list(PROTECTED) + (["library"] if kind == "plan" else [])
    paths_ = [f"//{str(repo).lstrip('/')}/{t}" for t in trees] + [f"//{str(top).lstrip('/')}/{t}" for t in PROTECTED_REPO]
    rules = []
    for p in paths_:
        pat = p if ("*" in p or p.endswith((".md", ".lean", ".toml", ".json", ".sh", ".lock", "toolchain"))) else p + "/**"
        rules += [f"{tool}({pat})" for tool in WRITE_TOOLS]
    for p in RUN_RECORDS + OTHER_PHASES.get(kind, []):
        rules += [f"{tool}(//{str(repo).lstrip('/')}/{p})" for tool in WRITE_TOOLS]
    unreadable = [f"//{str(repo).lstrip('/')}/{t}" for t in UNREADABLE] + [f"//{str(top).lstrip('/')}/{t}" for t in UNREADABLE_REPO]
    if run_id is not None and paths.RESULTS.is_dir():
        unreadable += [f"//{str(d.resolve()).lstrip('/')}" for d in sorted(paths.RESULTS.iterdir()) if d.is_dir() and d.name != run_id]
    rules += [f"Read({p if p.endswith('.json') or p.endswith('.md') else p + '/**'})" for p in unreadable]
    for d in config_dirs():
        rules += [f"{tool}(//{str(d).lstrip('/')}/**)" for tool in ("Read",) + WRITE_TOOLS]
    rules += ["Bash(git *)", "Bash(sudo *)", "Bash(chmod *)"]
    return rules


def claude_billing(env: dict | None) -> str:
    """How a Claude session launched with `env` over this process's environment is paid: `api_key`
    (cash, ANTHROPIC_API_KEY set) or `account` (an account login, whose reported cost is the API
    equivalent, not money spent)."""
    import os
    key = (env or {}).get("ANTHROPIC_API_KEY", os.environ.get("ANTHROPIC_API_KEY"))
    return "api_key" if key else "account"


def vendor_of(model: Optional[str]) -> str:
    """`openai` for a GPT or o-series model name (or an `openai:` prefix), else `anthropic`."""
    m = (model or "").lower()
    return "openai" if m.startswith(("openai:", "gpt-", "o1", "o3", "o4")) else "anthropic"


#: The field of a row of the operator's price table that declares the row's name the same model as
#: another name (`model_aliases`, `same_models`).
SAME_MODEL_AS = "same_model_as"
#: The options a run names a model in, one per role: the planner, the reviewer and the aggregate
#: verifier (`model_names`).
MODEL_ROLES = ("model", "reviewer_model", "aggregate_verifier_model")


def _opt(opts, k: str):
    return opts.get(k) if isinstance(opts, dict) else getattr(opts, k, None)


def _bare(name: str) -> str:
    return name.split(":", 1)[1] if name.startswith("openai:") else name


def model_names(opts) -> dict[str, Optional[str]]:
    """The model a run's options (`Options`, or its saved options read raw) name for each role
    (`MODEL_ROLES`), as given; the aggregate verifier's is the reviewer's when none is named
    (`aggregate.verifier_of`)."""
    return {"model": _opt(opts, "model"), "reviewer_model": _opt(opts, "reviewer_model"),
            "aggregate_verifier_model": _opt(opts, "aggregate_verifier_model") or _opt(opts, "reviewer_model")}


def declared_same(a: str, b: str, table: dict) -> bool:
    """Whether the operator's price table `table` declares the model names `a` and `b` the same model
    (`SAME_MODEL_AS` on the row of either, the names compared without an `openai:` prefix)."""
    ra, rb = _bare(a), _bare(b)
    return any(isinstance(table.get(x), dict) and table[x].get(SAME_MODEL_AS) == y for x, y in ((ra, rb), (rb, ra)))


def source_identities(source: str, *, strict: bool = True) -> dict[str, Optional[str]]:
    """The model each role (`MODEL_ROLES`) of the run `source` names in its own records: its saved
    options' names under its own aliases (`model_identities`; a source of it whose names cannot be read
    leaves its names as given). A source whose options cannot be read raises ValueError when `strict`,
    else names nothing."""
    sopts = jsonl.read_json(paths.run_dir(source) / "options.json", None)
    if not isinstance(sopts, dict):
        if strict:
            raise ValueError(f"the copy run's source `{source}` has no readable options.json under {paths.RESULTS}, and the run's "
                             "copy.json records none of its model names: the run's model identities cannot be derived")
        return {}
    paths.register_roots(sopts.get("repo_roots"))
    return model_identities(sopts, strict=False)


def model_aliases(opts, *, strict: bool = True) -> dict[str, str]:
    """The aliases of a run's model names (`opts`: its `Options`, or its saved options read raw): none
    for a run that copied nothing; for a copy run (`copy_from`), each role's name (`model_names`) mapped
    to the name its source's records give the same role (`copy.json`'s `source.models` when entry
    recorded them, else `source_identities`), where the two are spelled differently and the run's
    price table declares them the same model (`declared_same`). So a run named on a gateway's route
    keeps the records it copied from a source named on the direct name, and every other run's
    identities are its names as given."""
    source = _opt(opts, "copy_from")
    if not source:
        return {}
    from ..store import copy_entry
    run_id = _opt(opts, "run_id")
    record = copy_entry.read_record(paths.run_dir(run_id)) if run_id else None
    theirs = ((record or {}).get("source") or {}).get("models") if isinstance(record, dict) else None
    if not isinstance(theirs, dict):
        theirs = source_identities(source, strict=strict)
    prices = _opt(opts, "model_prices")
    table = budget.price_table(paths.local(prices) if prices else None)
    out: dict[str, str] = {}
    for role, name in model_names(opts).items():
        target = theirs.get(role)
        if name and isinstance(target, str) and target and name != target and declared_same(name, target, table):
            out.setdefault(name, target)
    return out


def model_identities(opts, *, strict: bool = True) -> dict[str, Optional[str]]:
    """The model each role (`MODEL_ROLES`) of a run is named by in its records: its name under the
    run's aliases (`model_aliases`)."""
    aliases = model_aliases(opts, strict=strict)
    return {role: aliases.get(n, n) if n else n for role, n in model_names(opts).items()}


def model_identity(name: Optional[str], run_or_aliases=None) -> Optional[str]:
    """The name a model name `name` is recorded as wherever it serves as an identity (a digest, a key,
    a recorded setting compared later), as against the route a request names, which keeps the name as
    given: `name` under the run's aliases (`run_or_aliases`: a run, its `Options`, or the aliases
    themselves as a dict; `model_aliases`), else `name` as given, prefix and all. None and the empty
    name are returned as given."""
    if not name or not run_or_aliases:
        return name
    aliases = run_or_aliases if isinstance(run_or_aliases, dict) else model_aliases(getattr(run_or_aliases, "opts", run_or_aliases))
    return aliases.get(name, name)


def same_models(identity: Optional[str], prices=None) -> list[str]:
    """The names the operator's price table (`prices`: a table's path, None: the default table,
    `budget.price_table`) declares the same model as `identity` (`SAME_MODEL_AS`), sorted; none for None."""
    return sorted(k for k, r in budget.price_table(prices).items()
                  if identity and isinstance(r, dict) and r.get(SAME_MODEL_AS) == identity)


def _place(out_dir: Path, opts: Options, label: str) -> str:
    """Where a session ran, as its usage row names it: its directory under the run (the iteration,
    the phase and the subject: `iter-003/code/NRS_484B_600_1a`) and its label."""
    try:
        where = out_dir.resolve().relative_to(paths.run_dir(opts.run_id).resolve()).as_posix()
    except ValueError:
        where = out_dir.name
    return f"{where}/{label}"


def _task(out_dir: Path, opts: Optional[Options]) -> Optional[str]:
    """The task a session directory serves, as it stays from one attempt to the next: the directory
    under the run without its iteration (`iter-NNN/`) and, inside a candidate, without the candidate's
    area (`candidate/<id>/`) and the candidate's own iteration (`iter-candidate/`), so the coder of a
    node is `code/<node>` whichever iteration or candidate it runs in. None for a directory outside
    an iteration of the run."""
    if opts is None:
        return None
    try:
        parts = out_dir.resolve().relative_to(paths.run_dir(opts.run_id).resolve()).parts
    except ValueError:
        return None
    if len(parts) < 2 or not parts[0].startswith("iter-") or not parts[0][5:].isdigit():
        return None
    rest = parts[1:]
    if rest[0] == "candidate" and len(rest) > 2:
        rest = rest[2:]
        if rest[0] == "iter-candidate" and len(rest) > 1:
            rest = rest[1:]
    return "/".join(rest)


def _elsewhere(out_dir: Path, label: str, opts: Optional[Options], gen: str) -> int:
    """The launches of the current generation that did not run (`failure`) in the task's other
    directories (`_task`: the same task in another iteration or candidate), after the task's last
    launch of this generation that ran (cut off or not): an outage that went on from one attempt of
    the task to the next. A launch still recorded as started (under way, or ended with its process)
    is not counted there."""
    task = _task(out_dir, opts)
    if task is None:
        return 0
    root, here = paths.run_dir(opts.run_id), out_dir.resolve()
    tail = f"{glob.escape(task)}/{glob.escape(label)}_result*.json"
    rows = []
    for pattern in (f"iter-*/{tail}", f"iter-*/candidate/*/{tail}", f"iter-*/candidate/*/iter-candidate/{tail}"):
        for f in root.glob(pattern):
            try:
                r = json.loads(f.read_text(encoding="utf-8"))
                rows.append((f.stat().st_mtime, f.parent.resolve() == here, r))
            except (OSError, json.JSONDecodeError):
                continue
    rows = [x for x in rows if x[2].get("generation") == gen and not x[2].get("started") and not x[2].get("stopped")]
    ran = max((t for t, _, r in rows if not r.get("failure")), default=float("-inf"))
    return sum(1 for t, own, r in rows if not own and r.get("failure") and t > ran)


def _launches(out_dir: Path, label: str, opts: Optional[Options] = None) -> tuple[int, int, set[str]]:
    """(launch records of this task's directory, the launches of the current generation that count
    against its allowance, the digests of the requests the API rejected in any generation). The
    allowance counts every launch of this directory that did not run or was cut off, and the launches
    that did not run in the task's other directories since it last ran (`_elsewhere`), so an attempt
    of the same task in a new iteration or candidate continues the count of its loop launch."""
    recs = []
    for f in out_dir.glob(f"{label}_result*.json"):
        try:
            recs.append(json.loads(f.read_text(encoding="utf-8")))
        except (OSError, json.JSONDecodeError):
            recs.append({})
    gen = owner.generation()
    spent = sum(1 for r in recs if r.get("generation") == gen and (r.get("failure") or r.get("cut_off")))
    spent += _elsewhere(out_dir, label, opts, gen)
    return len(recs), spent, {r["rejected_request"] for r in recs if r.get("rejected_request")}


def _started(out_dir: Path, label: str, suffix: str, launched: int) -> None:
    """A launch's record before its call: a process that ends during the call leaves it, and the
    launch counts as one that did not run."""
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / f"{label}_result{suffix}.json").write_text(json.dumps(
        {"attempt": launched, "generation": owner.generation(), "started": True, "result": None,
         "failure": "the launch did not finish: the process ended during it", "cut_off": None, "stopped": False},
        ensure_ascii=False, indent=1), encoding="utf-8")


def _spent(label: str, spent: int, opts: Options, why: str = "") -> None:
    """Before a launch: raise when the task's allowance for this loop launch is spent."""
    if spent > opts.session_retries:
        raise SessionUnavailable(why or f"{label}: its {opts.session_retries + 1} launch(es) of this loop launch are spent")


def _stopping(label: str) -> None:
    if owner.STOP.is_set():
        raise SessionUnavailable(f"{label}: the run is stopping")


#: The wait before the first relaunch after the API failed a request (a 5xx, a timeout, a lost
#: answer): such a failure usually clears within a minute; a later one waits `retry_wait`.
SERVER_FAILURE_WAIT = 60.0


def _retry(label: str, why: str, spent: int, opts: Options, relaunch: Optional[Callable[[], None]],
           cut_off: bool = False, server_failure: bool = False) -> None:
    """After a launch that did not do its work: raise when the task's allowance is spent, else wait and
    prepare the relaunch. A session the account or the API refused waits `retry_wait` for the limit or
    the outage to clear, except the first relaunch after the API failed a request, which waits
    `SERVER_FAILURE_WAIT` (never longer than `retry_wait`); one that ran and was cut off has nothing to
    wait for and is relaunched at once."""
    _spent(label, spent, opts, why)
    wait = 0.0 if cut_off else min(SERVER_FAILURE_WAIT, opts.retry_wait) if server_failure and spent == 1 else opts.retry_wait
    print(f"[session] relaunching {label} in {wait:.0f}s ({spent}/{opts.session_retries})")
    time.sleep(wait)
    _stopping(label)
    if relaunch is not None:
        relaunch()


#: The kinds of Claude session by what they cost: `work` (a plan session, the aggregate selection, a
#: coding session), `repair` (a concept or node repair session) and `judge` (a tool-less answer: an
#: adjudication, a recheck). Each kind has its own cap, an option.
ROLES = ("work", "repair", "judge")


def session_cap(opts: Options, role: str) -> Optional[float]:
    """The cap a Claude session of `role` runs under (the CLI's `--max-budget-usd`) and is reserved
    at: `session_budget_usd`, `repair_budget_usd` or `judge_budget_usd`; None is uncapped."""
    if role not in ROLES:
        raise ValueError(f"unknown session role `{role}`; one of {ROLES}")
    return {"work": opts.session_budget_usd, "repair": opts.repair_budget_usd, "judge": opts.judge_budget_usd}[role]


def run(prompt: str, cwd: Path, out_dir: Path, opts: Options, *, max_turns: int, effort: Optional[str],
        role: str = "work", label: str = "session", timeout: Optional[float] = None, allow: Optional[list[str]] = None,
        deny: Optional[list[str]] = None, tools: Optional[list[str]] = None,
        env: Optional[dict[str, str]] = None, model: Optional[str] = None, usage_label: Optional[str] = None,
        relaunch: Optional[Callable[[], None]] = None, relaunch_cut_off: Optional[Callable[[], str]] = None) -> dict:
    """Launch, record `<label>.jsonl` and `<label>_result.json` (`.retryN` for later launches), relaunch
    a session that did not run, calling `relaunch` before each such relaunch, and, with
    `relaunch_cut_off`, one cut off, calling it before the relaunch and adding what it returns to the
    relaunch's prompt. Returns the record of the launch that ran, its `cut_off` set when it was cut off. `usage_label` (default: the
    session's directory under the run and its label) names its row in `usage.jsonl`, with the launch. `cwd` is the session's jail: it may read anything under it, so it
    holds only the session's own files; `allow` names everything else it may do. `role` (`ROLES`) sets
    a Claude session's cap and its reservation."""
    chosen = model or opts.model
    if vendor_of(chosen) == "openai" and tools:
        raise RuntimeError(f"{label}: an OpenAI model ({chosen}) runs here only tool-less sessions (readers, judges); a reviewer's "
                           "tool session goes through `run_tools`")
    launched, spent, rejected = _launches(out_dir, label, opts)
    text = prompt
    while True:
        _stopping(label)
        _spent(label, spent, opts)
        suffix = "" if launched == 0 else f".retry{launched}"
        launched += 1
        ledger = budget.for_run(opts, paths.run_dir(opts.run_id))
        stream = out_dir / f"{label}{suffix}.jsonl"
        row_label = f"{usage_label or _place(out_dir, opts, label)}:L{launched}"   # phase, subject, iteration and launch; the model is its own field
        failure = None
        if vendor_of(chosen) == "openai":
            from . import openai_runner
            name = chosen.split(":", 1)[1] if chosen.startswith("openai:") else chosen
            cap = opts.reviewer_max_output_tokens
            digest = openai_runner.call_digest(text, model=chosen, effort=effort, max_output_tokens=cap)
            if digest in rejected:
                raise BadRequest(f"{label}: the API rejected this very request before; it is not sent again until it changes")
            token = ledger.reserve(name, len(text.encode("utf-8")), cap or 0, row_label)   # the bound; BudgetPaused when it does not fit
            ledger.start(token, budget.usage_row(row_label, "openai", name, effort, {}, 0.0))   # RunStopped: a stop since the reservation
            _started(out_dir, label, suffix, launched)
            try:
                code, result, timed_out = openai_runner.run_openai(
                    text, model=chosen, stream_path=stream, effort=effort,
                    timeout_seconds=timeout if timeout is not None else opts.session_timeout, max_output_tokens=cap)
            except budget.BudgetPaused:                    # the quota answered: nothing was executed
                ledger.settle(token, budget.usage_row(row_label, "openai", name, effort, {}, 0.0)); raise
            except BaseException:                          # the call may have run: its cost is not known
                ledger.unknown(token, budget.usage_row(row_label, "openai", name, effort, {}, None)); raise
            _account(ledger, token, row_label, name, effort, code, timed_out, result, openai_runner)
            if result is None:
                failure = openai_runner.last_error(stream) or ("timed out with no answer" if timed_out else "no answer")
                if code == openai_runner.BAD_REQUEST:
                    record = {"code": code, "timed_out": timed_out, "attempt": launched, "generation": owner.generation(),
                              "result": None, "failure": failure, "rejected_request": digest}
                    (out_dir / f"{label}_result{suffix}.json").write_text(json.dumps(record, ensure_ascii=False, indent=1), encoding="utf-8")
                    raise BadRequest(f"{label}: the API rejected the request — a harness input to fix: {failure}")
            cut = None
        else:
            cap_usd = session_cap(opts, role)
            token = ledger.reserve_session(chosen or "", cap_usd, row_label)   # raises BudgetPaused when it does not fit
            ledger.start(token, {**budget.usage_row(row_label, "anthropic", chosen or "", effort, {}, 0.0), "billing": claude_billing(env)})
            _started(out_dir, label, suffix, launched)
            try:
                code, result, timed_out = runner.run_claude(
                    text, cwd=cwd, stream_path=stream, max_turns=max_turns,
                    model=chosen, effort=effort, max_budget_usd=cap_usd,
                    timeout_seconds=timeout if timeout is not None else opts.session_timeout,
                    env_overrides=env, allow=allow, deny=deny, tools=tools)
            except BaseException:                          # the session may have run: its cost is not known
                ledger.unknown(token, {**budget.usage_row(row_label, "anthropic", chosen or "", effort, {}, None),
                                       "billing": claude_billing(env)}); raise
            row = budget.usage_row(row_label, "anthropic", chosen or "", effort, (result or {}).get("usage") or {},
                                   (result or {}).get("total_cost_usd"))
            row["billing"] = claude_billing(env)
            if row["cost_usd"] is None:                    # an answer without its cost stays at the reservation
                ledger.unknown(token, row)
            else:
                ledger.settle(token, row)
            failure = runner.session_failure(code, result, timed_out, stream)
            cut = None if failure else runner.cut_off(result, timed_out)
        stopped = owner.STOP.is_set()
        record = {"code": code, "timed_out": timed_out, "attempt": launched, "generation": owner.generation(), "result": result,
                  "failure": None if stopped else failure, "cut_off": None if stopped else cut, "stopped": stopped}
        (out_dir / f"{label}_result{suffix}.json").write_text(json.dumps(record, ensure_ascii=False, indent=1), encoding="utf-8")
        _stopping(label)
        if failure is None and (cut is None or relaunch_cut_off is None):
            return record
        why = failure or cut
        spent += 1
        if failure is None and spent > opts.session_retries:
            # a session that ran and was cut off is no outage: once its relaunches are spent, the
            # caller's own gate judges what the last launch left
            print(f"[session] {label} was cut off: {why}; its {opts.session_retries + 1} launch(es) are spent, "
                  "the task is judged on what the last one left")
            return record
        hint = runner.reset_hint(why)
        print(f"[session] {label} {'did not run' if failure else 'was cut off'}: {why}" + (f" (resets {hint})" if hint else ""))
        if failure is None:
            added: list[str] = []
            _retry(label, why, spent, opts, lambda: added.append(relaunch_cut_off()), cut_off=True)
            text = prompt + added[0]
        else:
            _retry(label, why, spent, opts, relaunch)


def _account(ledger, token: str, row_label: str, name: str, effort, code: int, timed_out: bool, response: Optional[dict],
             openai_runner) -> None:
    """Settle one request of the second vendor by what is known of it: a response whose usage can be
    priced at its cost; a request refused before execution (`BAD_REQUEST`, 1, not timed out, no
    usage) at zero; a lost answer (`LOST`, a timeout), a response without usage, or one whose counts
    cannot be priced (`Budget.cost` None) as unknown, kept at its reservation."""
    usage = (response or {}).get("usage") or {}
    cost = ledger.cost(name, usage) if usage else None
    row = budget.usage_row(row_label, "openai", name, effort, usage, cost)
    if cost is not None:
        ledger.settle(token, row)
    elif not usage and code in (openai_runner.BAD_REQUEST, 1) and not timed_out:
        ledger.settle(token, {**row, "cost_usd": 0.0})
    else:
        ledger.unknown(token, row)


#: What became of a call sent once (`call_once`, `recover_call`).
CALL_STATES = ("answered", "not_executed", "unknown", "wrong_model")
#: A once-sent call's files in its directory: its intent, written before the transport starts, and
#: its answer, written before its cost is counted.
CALL_FILE, RESPONSE_FILE = "call.json", "response.json"
#: A once-sent call's request body as it is sent (the body's bytes, no header), gzip-compressed, written in
#: its directory before anything of the request leaves the process.
REQUEST_FILE = "request.json.gz"


class CallRefused(RuntimeError):
    """A call that `call_once` does not send: nothing was reserved or sent."""


@dataclass(frozen=True)
class CallOutcome:
    """What became of one call sent once.

    `state`: `answered` (an answer from an allowed model; `invalid` says why it may not be used when
    its status is not `completed` or it was cut off; it is billed either way), `not_executed` (refused
    before it was executed; `rejected` when the API rejected the request as such, never to be sent
    again unchanged), `unknown` (it may have run and no answer is kept: its cost stays at the
    reservation until the operator reconciles it) or `wrong_model` (answered by a model the caller's
    allow-list does not name, or by none it reports: the answer is kept, never used, its cost stays at
    the reservation, and a `wrong_model` stop of the run is written). `cost_usd` is None while the cost
    is not known. `response_path` and `response_sha` (the digest of the kept file's bytes) name the
    kept answer; `usage_request` is the request's id in the run's usage file; `status` is the status
    the kept response reports (None without one); `cost_source` says where a settled cost comes from (`provider_usage`, or
    `reservation` when the answer's charge could not be priced and the call was settled at its
    reservation, `cost_usd` then None); `tier` is the price tier of a cost priced from usage."""
    state: str
    text: Optional[str]
    served_model: Optional[str]
    usage: Optional[dict]
    cost_usd: Optional[float]
    response_path: Optional[Path]
    response_sha: Optional[str]
    usage_request: Optional[str]
    invalid: Optional[str] = None
    rejected: bool = False
    detail: str = ""
    status: Optional[str] = None
    cost_source: Optional[str] = None
    tier: Optional[str] = None


def _sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def _kept_request(call_dir: Path, sha: str) -> bytes:
    """The request body kept in `call_dir` (`REQUEST_FILE`), decompressed, when its SHA-256 is `sha`;
    a file missing, unreadable or holding other bytes raises `DataIntegrityError` and is left as it is."""
    f = Path(call_dir) / REQUEST_FILE
    try:
        data = gzip.decompress(f.read_bytes())
    except (OSError, EOFError, zlib.error) as e:
        raise jsonl.DataIntegrityError(f, None, f"the kept request body cannot be read: {e}")
    if _sha(data) != sha:
        raise jsonl.DataIntegrityError(f, None, f"the kept request body's digest {_sha(data)[:16]} is not the request's {sha[:16]}")
    return data


def _keep_request(call_dir: Path, data: bytes, sha: str) -> None:
    """Keep the request body `data` (digest `sha`) compressed in `call_dir` before anything is sent. A
    file already there is never written again: it is reused when it holds these very bytes, and is
    otherwise an integrity stop (`_kept_request` raises `DataIntegrityError`)."""
    if (Path(call_dir) / REQUEST_FILE).exists():
        _kept_request(call_dir, sha)
        return
    jsonl.write_atomic(Path(call_dir) / REQUEST_FILE, gzip.compress(data, mtime=0))


def _rel(p: Path, opts: Options) -> str:
    """A path as a stop row names it: under the run's directory when it lies there."""
    try:
        return Path(p).resolve().relative_to(paths.run_dir(opts.run_id).resolve()).as_posix()
    except ValueError:
        return str(Path(p).resolve())


def _invalid(status, incomplete) -> Optional[str]:
    """Why an answer may not be used though it was billed: a status other than `completed`, or an
    answer cut off."""
    if status != "completed":
        return f"the response status is {status!r}, not 'completed'"
    if incomplete:
        return f"the answer was cut off: {incomplete}"
    return None


def _over(cost: float, reserved: float, token: str) -> Optional[dict]:
    """The `bound_violated` stop of a cost above its reservation, or None."""
    if cost <= reserved + 1e-12:
        return None
    return budget.stop_row("bound_violated", f"request {token}: cost ${cost:.6f} is above its reservation ${reserved:.6f}",
                           request=token)


def call_once(prompt: str, call_dir: Path, opts: Options, *, model: str, effort: Optional[str], max_output_tokens: int,
              label: str, served_models, timeout: Optional[float] = None, stop_fields: Optional[dict] = None) -> CallOutcome:
    """Send one tool-less call of the second vendor exactly once and record what became of it, in
    order:
    - build its one request body (`openai_runner.call_body`, service tier `default`; the model named
      less an `openai:` prefix, sent to the base the environment names);
    - refuse, with nothing reserved or sent, when the model has no price (`BudgetPaused`) or a stop
      stands (`RunStopped`);
    - keep the request body's exact bytes, compressed, in `REQUEST_FILE` (`_keep_request`: a file
      already there is reused when it holds these bytes, never written again; other bytes raise
      `DataIntegrityError`, an integrity stop, with nothing reserved or sent);
    - reserve at the byte bound of those bytes (`Budget.reserve_body`: each byte of the body taken as
      an input token, at the model's dearest tier, plus the output cap at that tier's output price;
      `BudgetPaused` and `RunStopped` propagate, with nothing sent), the pending row carrying the body's
      digest; no input token is counted with the provider before the send;
    - write its intent (`call.json`: the usage request, the body's digest and size, the model, the
      reservation, the allow-list) in `call_dir`, and read the send gate again (`Budget.start`);
    - read the bytes about to be sent back from `REQUEST_FILE` (missing, unreadable or changed: the
      request is settled at zero as never started and `DataIntegrityError` is raised), and compare their
      digest with the intent's: on a mismatch nothing is sent, and the request is settled at zero as
      never started (`not_executed`);
    - send those bytes once (`openai_runner.send_call`, which keeps the HTTP status, the request id
      and the body as far as it was read in `stream.jsonl`), with no retry and no resend;
    - write the answer (`response.json`: the text and its digest, the usage, the model and the service
      tier the response reports, its status, the HTTP status and the request id) flushed to disk; then
      settle its cost (`_settle_answer`).
    `served_models` is the exact allow-list of the reported model names (no pattern, no date suffix
    inferred); a reported name missing or not in it gives `wrong_model`. A directory that already
    holds a call's intent is refused (`CallRefused`): it is recovered (`recover_call`), never sent
    again; a call not executed is sent again only from a new directory, the caller's choice.
    `stop_fields` are added to any stop row the call writes (the law, the operation)."""
    from . import openai_runner
    allowed = frozenset(served_models or ())
    if not allowed or not all(isinstance(m, str) and m for m in allowed):
        raise CallRefused(f"{label}: no exact allow-list of served model names was given")
    if vendor_of(model) != "openai":
        raise CallRefused(f"{label}: a call sent once runs on the second vendor's API, not {model}")
    if not isinstance(prompt, str) or not prompt:
        raise CallRefused(f"{label}: the prompt is empty")
    if not isinstance(max_output_tokens, int) or isinstance(max_output_tokens, bool) or max_output_tokens <= 0:
        raise CallRefused(f"{label}: the output-token limit must be a positive integer, not {max_output_tokens!r}")
    call_dir = Path(call_dir)
    if (call_dir / CALL_FILE).exists() or (call_dir / RESPONSE_FILE).exists():
        raise CallRefused(f"{label}: {call_dir} already holds a call: it is recovered, never sent again")
    _stopping(label)
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    digest = openai_runner.call_digest(prompt, model=model, effort=effort, max_output_tokens=max_output_tokens)
    body = openai_runner.call_body(prompt, model=model, effort=effort, max_output_tokens=max_output_tokens)
    create = openai_runner.body_bytes(body)
    bind = {"create_sha256": openai_runner.sha256(create)}
    ledger = budget.for_run(opts, paths.run_dir(opts.run_id))
    ledger.price(name)                                     # BudgetPaused: no price, nothing reserved
    stopped = ledger.stops()
    if stopped:                                            # the send gate, before anything is written
        raise budget.RunStopped(budget._stopped_why(stopped))
    wait = timeout if timeout is not None else opts.session_timeout
    call_dir.mkdir(parents=True, exist_ok=True)
    _keep_request(call_dir, create, bind["create_sha256"])
    token = ledger.reserve_body(name, len(create), max_output_tokens, label, bind)
    reserved = ledger.reserved[token][1]
    jsonl.write_atomic(call_dir / CALL_FILE, json.dumps(
        {"request": token, "label": label, "model": name, "effort": effort, "max_output_tokens": max_output_tokens,
         "request_bytes": len(create), "request_digest": digest, **bind, "service_tier": openai_runner.SERVICE_TIER,
         "reserved_usd": reserved, "served_models": sorted(allowed), "stop_fields": stop_fields or {},
         "at": time.strftime("%Y-%m-%dT%H:%M:%S")}, ensure_ascii=False, indent=1))
    row0 = budget.usage_row(label, "openai", name, effort, {}, 0.0)
    ledger.start(token, row0)                              # RunStopped: settled at zero, never started
    try:
        sending = _kept_request(call_dir, bind["create_sha256"])
    except jsonl.DataIntegrityError as e:
        ledger.settle(token, {**row0, "not_started": str(e)[:300]})
        raise
    intent = json.loads((call_dir / CALL_FILE).read_text(encoding="utf-8")).get("create_sha256")
    if openai_runner.sha256(sending) != intent:
        why = (f"the digest of the request about to be sent ({openai_runner.sha256(sending)[:16]}) is not its intent's "
               f"({str(intent)[:16]}): nothing was sent")
        ledger.settle(token, {**row0, "not_started": why})
        return CallOutcome("not_executed", None, None, None, 0.0, None, None, token, detail=why)
    try:
        code, result, timed_out = openai_runner.send_call(sending, stream_path=call_dir / "stream.jsonl", timeout_seconds=wait)
    except budget.BudgetPaused:                            # the quota answered: nothing was executed
        ledger.settle(token, row0); raise
    except BaseException:                                  # the call may have run: its cost is not known
        ledger.unknown(token, {**row0, "cost_usd": None}); raise
    if result is None:
        why = openai_runner.last_error(call_dir / "stream.jsonl") or ("timed out with no answer" if timed_out else "no answer")
        if code in (openai_runner.BAD_REQUEST, 1) and not timed_out:
            ledger.settle(token, row0)
            return CallOutcome("not_executed", None, None, None, 0.0, None, None, token,
                               rejected=code == openai_runner.BAD_REQUEST, detail=why)
        ledger.unknown(token, {**row0, "cost_usd": None})
        return CallOutcome("unknown", None, None, None, None, None, None, token, detail=why)
    text = result.get("result") if isinstance(result.get("result"), str) else ""
    record = {"request": token, "request_digest": digest, "create_sha256": bind["create_sha256"], "text": text,
              "text_sha256": _sha(text.encode("utf-8")), "usage": result.get("usage"), "served_model": result.get("model"),
              "service_tier": result.get("service_tier"), "status": result.get("status"),
              "incomplete_details": result.get("incomplete_details"), "response_id": result.get("response_id"),
              "http_status": result.get("http_status"), "x_request_id": result.get("x_request_id"),
              "at": time.strftime("%Y-%m-%dT%H:%M:%S")}
    jsonl.write_atomic(call_dir / RESPONSE_FILE, json.dumps(record, ensure_ascii=False, indent=1, default=str))
    return _settle_answer(ledger, call_dir, opts, json.loads((call_dir / CALL_FILE).read_text(encoding="utf-8")), record,
                          (call_dir / RESPONSE_FILE).read_bytes(), live=True)


def _unpriced(ledger, name: str, record: dict, usage) -> Optional[str]:
    """Why the charge of a kept answer cannot be read from the price table, or None. The table prices
    the `default` service tier only, so a response that reports another tier, or none, cannot be
    priced; nor can one without usage, with counts that are not whole, or of a model with no price."""
    tier = record.get("service_tier")
    if tier is None:
        return "the response reports no service tier"
    if tier != "default":
        return f"the response reports the service tier {tier!r}; the price table prices 'default' only"
    if not isinstance(usage, dict) or not usage:
        return "the response reports no usage"
    if name not in ledger.prices:
        return f"the price table has no price for `{name}`"
    if ledger.priced(name, usage) is None:
        return "the response's usage counts cannot be priced"
    return None


def _settle_answer(ledger, call_dir: Path, opts: Options, call: dict, record: dict, raw: bytes, live: bool) -> CallOutcome:
    """Settle a kept answer's request, unless it is settled already, and say what became of the call:
    - `wrong_model`: the stop written with the request's unknown state, unless one names it already;
    - `answered`, settled at its reservation (`Budget.settle_conservative`, never at zero) when its
      charge cannot be priced (`_unpriced`), an `unpriced` stop of every send of the run written in
      the same hold;
    - `answered` at its cost, priced whole in the tier its reported input tokens fall in
      (`Budget.priced`); a cost above the reservation writes a `bound_violated` stop with the
      settlement."""
    token, name, label = call["request"], call["model"], call["label"]
    served, usage = record.get("served_model"), record.get("usage")
    path, sha = call_dir / RESPONSE_FILE, _sha(raw)
    row = {**budget.usage_row(label, "openai", name, call.get("effort"), usage if isinstance(usage, dict) else {}, None),
           "served_model": served, "service_tier": record.get("service_tier"), "reserved_usd": call.get("reserved_usd"),
           **({} if live else {"recovered": True})}
    rows = jsonl.read_strict(ledger.file)
    _spent, unresolved, settled, _v = budget.fold(rows)
    done = next((r for r in rows if r.get("request") == token and r.get("state") == "settled"), None)
    cost_known = None if done is None or done.get("cost_source") == "reservation" else done.get("cost_usd")
    common = dict(text=record.get("text"), served_model=served, usage=usage, response_path=path, response_sha=sha, usage_request=token,
                  status=record.get("status"))
    stops = budget.gate_rows(rows)[0]
    if not isinstance(served, str) or served not in set(call.get("served_models") or ()):
        why = (f"request {token}: the response reports no model" if not isinstance(served, str) or not served else
               f"request {token}: answered by `{served}`, which the allow-list {sorted(call.get('served_models') or ())} does not name")
        if token not in settled:
            named = any(x.get("request") == token and x.get("reason") == "wrong_model" for x in stops.values())
            stop = None if named else budget.stop_row("wrong_model", why, request=token, call=_rel(call_dir, opts),
                                                      response=_rel(path, opts), response_sha=sha, served_model=served,
                                                      label=label, **(call.get("stop_fields") or {}))
            ledger.unknown(token, row, stop=stop)
        return CallOutcome("wrong_model", cost_usd=cost_known, detail=why, **common)
    invalid = _invalid(record.get("status"), record.get("incomplete_details"))
    if done is not None:
        return CallOutcome("answered", cost_usd=cost_known, invalid=invalid, cost_source=done.get("cost_source"), tier=done.get("tier"),
                           **common)
    why = _unpriced(ledger, name, record, usage)
    if why is not None:
        named = any(x.get("request") == token and x.get("reason") == "unpriced" for x in stops.values())
        stop = None if named else budget.stop_row("unpriced", f"request {token}: {why}: settled at its reservation, the charge unknown",
                                                  request=token, call=_rel(call_dir, opts), response=_rel(path, opts),
                                                  response_sha=sha, served_model=served, label=label, **(call.get("stop_fields") or {}))
        ledger.settle_conservative(token, row, why, stop=stop)
        return CallOutcome("answered", cost_usd=None, invalid=invalid, cost_source="reservation",
                           detail=f"{why}: settled at its reservation, the charge unknown; every send of the run is stopped", **common)
    cost, tier = ledger.priced(name, usage)
    reserved = float(call.get("reserved_usd") or unresolved.get(token) or 0.0)
    stop = _over(cost, reserved, token)
    ledger.settle(token, {**row, "cost_usd": cost, "cost_source": "provider_usage", "tier": tier}, stop=stop)
    return CallOutcome("answered", cost_usd=cost, invalid=invalid, cost_source="provider_usage", tier=tier,
                       detail=stop["why"] if stop else "", **common)


def recover_call(call_dir: Path, opts: Options) -> Optional[CallOutcome]:
    """What became of a call `call_once` made in `call_dir`, settling what a stopped process left:
    None when the directory holds no call's intent. A request pending or unknown whose answer was
    kept (`response.json`) is settled from the kept usage, as the live call would have been, and
    returned (`answered`, or `wrong_model`); one without a kept answer is held at its reservation for
    the operator's reconciliation (`unknown`). A request already settled is returned as it was
    settled: with its answer, or `not_executed` without one, or `unknown` with the reconciled cost
    when the operator reconciled it executed (`Budget.settle` with `reconciled`). A kept answer whose file is damaged, or whose digest is
    not its text's, is never adopted: `unknown`. Nothing is ever sent."""
    call_dir = Path(call_dir)
    if not (call_dir / CALL_FILE).exists():
        return None
    call = json.loads((call_dir / CALL_FILE).read_text(encoding="utf-8"))
    token = call["request"]
    ledger = budget.for_run(opts, paths.run_dir(opts.run_id))
    rows = jsonl.read_strict(ledger.file)
    _spent, unresolved, settled, _v = budget.fold(rows)
    if token not in settled and token not in unresolved:
        raise ValueError(f"{call_dir}: request {token} is not in the run's usage file")
    resp = call_dir / RESPONSE_FILE
    if resp.exists():
        raw = resp.read_bytes()
        try:
            record = json.loads(raw)
            good = isinstance(record, dict) and record.get("request") == token and isinstance(record.get("text"), str) \
                and record.get("text_sha256") == _sha(record["text"].encode("utf-8"))
        except (json.JSONDecodeError, UnicodeDecodeError):
            good = False
        if good:
            return _settle_answer(ledger, call_dir, opts, call, record, raw, live=False)
        return CallOutcome("unknown", None, None, None, None, resp, _sha(raw), token,
                           detail=f"the kept answer {resp} is damaged or not this request's: never adopted")
    if token in unresolved:
        return CallOutcome("unknown", None, None, None, None, None, None, token,
                           detail="no answer was kept: held at its reservation for the operator's reconciliation")
    row = next(r for r in rows if r.get("request") == token and r.get("state") == "settled")
    rec = row.get("reconciled")
    if isinstance(rec, dict) and rec.get("executed"):
        return CallOutcome("unknown", None, None, None, row.get("cost_usd"), None, None, token,
                           detail="reconciled as executed; no answer was kept", cost_source=row.get("cost_source"))
    return CallOutcome("not_executed", None, None, None, row.get("cost_usd"), None, None, token,
                       detail=str(row.get("not_started") or "refused before it was executed"))


def last_launch(out_dir: Path, label: str = "session") -> Optional[dict]:
    """The record of a task's last launch, or None."""
    recs = sorted(out_dir.glob(f"{label}_result*.json"), key=lambda f: (len(f.name), f.name))
    try:
        return json.loads(recs[-1].read_text(encoding="utf-8")) if recs else None
    except (OSError, json.JSONDecodeError):
        return None


def finished(out_dir: Path, label: str = "session") -> bool:
    """Whether a task's last launch ran to its end (a cut-off counts: its caller decides)."""
    r = last_launch(out_dir, label)
    return r is not None and not r.get("failure") and not r.get("stopped")


def cut_off_of(out_dir: Path, label: str = "session") -> Optional[str]:
    """Why the last launch of a task was cut off, from its record, or None."""
    return (last_launch(out_dir, label) or {}).get("cut_off")


#: The longest any one request of a tool session may run; the session's own deadline bounds it further.
REQUEST_TIMEOUT = 900.0


def run_tools(prompt: str, out_dir: Path, opts: Options, tools, *, label: str, effort: Optional[str],
              model: Optional[str] = None, subject: str = "") -> dict:
    """A reviewer's tool session with the second vendor, request by request. `tools` is the
    review's tool state: `specs` (its function tools), `reset()` (called at the start of every
    launch), `call(name, arguments) -> str` (a tool's result; it may raise, and the exception ends
    the session), `choice()` (the next request's `tool_choice`), `done` and `max_requests`.

    Each request is reserved on its own, at its whole input and the output-token limit, and
    settled to its usage as it returns, so a review of several requests holds no more than one
    reservation at a time and a failure leaves the usage of the requests before it recorded.
    `BudgetPaused` and `RunStopped` propagate. The whole session has one deadline, `session_timeout`; each
    request's timeout is what remains, at most `REQUEST_TIMEOUT`. A refused, failed or overdue
    request is a session that did not run: it is relaunched from the start after `retry_wait` (the
    first time after `SERVER_FAILURE_WAIT` when the API failed it), within the task's launches of this
    loop launch, and then `SessionUnavailable`; a rejected request raises
    `BadRequest` and its digest is recorded, so the same request is never sent again; the API's
    reason, sanitized, is written to the session's stream. Each request's usage row is
    `<label>:<subject>:L<launch>.r<n>`. Returns the record: `result` with the request count and
    whether a submission ended it."""
    from . import openai_runner
    chosen = model or opts.model
    if vendor_of(chosen) != "openai":
        raise RuntimeError(f"{label}: a tool session runs on the second vendor's API, not {chosen}")
    name = chosen.split(":", 1)[1] if chosen.startswith("openai:") else chosen
    cap = opts.reviewer_max_output_tokens
    launched, spent, rejected = _launches(out_dir, label, opts)
    while True:
        _stopping(label)
        _spent(label, spent, opts)
        suffix = "" if launched == 0 else f".retry{launched}"
        launched += 1
        attempts = launched
        _started(out_dir, label, suffix, launched)
        ledger = budget.for_run(opts, paths.run_dir(opts.run_id))
        stream = out_dir / f"{label}{suffix}.jsonl"
        stream.parent.mkdir(parents=True, exist_ok=True)
        stream.write_text(json.dumps({"type": "request", "model": name, "effort": effort, "prompt_chars": len(prompt)}) + "\n", encoding="utf-8")
        tools.reset()
        items: list = [{"role": "user", "content": prompt}]
        deadline = time.time() + float(opts.session_timeout or REQUEST_TIMEOUT)
        why, n, server_failure = None, 0, False
        while not tools.done and n < tools.max_requests:
            n += 1
            remaining = deadline - time.time()
            if remaining <= 0:
                why = f"the session passed its deadline of {opts.session_timeout:.0f}s"; break
            row_label = f"{label}:{subject}:L{attempts}.r{n}" if subject else f"{label}:L{attempts}.r{n}"
            choice = tools.choice()
            digest = openai_runner.request_digest(items, model=chosen, tools=tools.specs, tool_choice=choice, effort=effort,
                                                  max_output_tokens=cap)
            if digest in rejected:
                raise BadRequest(f"{label}: the API rejected this very request before; it is not sent again until it changes")
            sent = json.dumps({"input": items, "tools": tools.specs}, ensure_ascii=False).encode("utf-8")
            token = ledger.reserve(name, len(sent), cap or 0, row_label)   # the bound; raises BudgetPaused
            ledger.start(token, budget.usage_row(row_label, "openai", name, effort, {}, 0.0))
            try:
                code, resp, timed_out = openai_runner.request(items, model=chosen, tools=tools.specs, tool_choice=choice,
                                                              effort=effort, timeout_seconds=min(REQUEST_TIMEOUT, remaining),
                                                              max_output_tokens=cap)
            except budget.BudgetPaused:                    # the quota answered: nothing was executed
                ledger.settle(token, budget.usage_row(row_label, "openai", name, effort, {}, 0.0)); raise
            except BaseException:                          # the request may have run: its cost is not known
                ledger.unknown(token, budget.usage_row(row_label, "openai", name, effort, {}, None)); raise
            usage = (resp or {}).get("usage") or {}
            _account(ledger, token, row_label, name, effort, code, timed_out, resp, openai_runner)
            if code != 0:
                reason = (resp or {}).get("error") or ""
                with open(stream, "a", encoding="utf-8") as f:
                    f.write(json.dumps({"type": "error", "n": n, "timed_out": timed_out, "error": reason}, ensure_ascii=False) + "\n")
                why = ("the request timed out" if timed_out else "the API refused or failed the request") + (f": {reason}" if reason else "")
                server_failure = code == openai_runner.LOST
                if code == openai_runner.BAD_REQUEST:
                    record = {"code": code, "timed_out": False, "attempt": attempts, "generation": owner.generation(),
                              "result": {"requests": n, "submitted": False}, "failure": why, "rejected_request": digest}
                    (out_dir / f"{label}_result{suffix}.json").write_text(json.dumps(record, ensure_ascii=False, indent=1), encoding="utf-8")
                    raise BadRequest(f"{label}: the API rejected the request — a harness input to fix: {reason}")
                break
            output = resp.get("output") or []
            items += output
            with open(stream, "a", encoding="utf-8") as f:
                f.write(json.dumps({"type": "response", "n": n, "status": resp.get("status"), "usage": usage, "output": output},
                                   ensure_ascii=False, default=str) + "\n")
            calls = [o for o in output if o.get("type") == "function_call"]
            if not calls:
                items.append({"role": "user", "content": "Answer through the tools: a check, or `submit_review` with your answer."})
                continue
            for c in calls:
                try:
                    args = json.loads(c.get("arguments") or "{}")
                except json.JSONDecodeError as e:
                    out = json.dumps({"error": f"the arguments are not JSON: {e}"})
                else:
                    out = tools.call(c.get("name", ""), args if isinstance(args, dict) else {})
                items.append({"type": "function_call_output", "call_id": c.get("call_id"), "output": out})
                with open(stream, "a", encoding="utf-8") as f:
                    f.write(json.dumps({"type": "tool", "n": n, "name": c.get("name"), "output": out}, ensure_ascii=False) + "\n")
                if tools.done:
                    break
        stopped = owner.STOP.is_set()
        record = {"code": 0 if why is None else 1, "timed_out": why is not None and ("deadline" in why or why == "the request timed out"),
                  "attempt": attempts, "generation": owner.generation(), "result": {"requests": n, "submitted": tools.done},
                  "failure": None if stopped else why, "stopped": stopped}
        (out_dir / f"{label}_result{suffix}.json").write_text(json.dumps(record, ensure_ascii=False, indent=1), encoding="utf-8")
        _stopping(label)
        if why is None:
            return record
        spent += 1
        print(f"[session] {label} did not run: {why}")
        _retry(label, why, spent, opts, None, server_failure=server_failure)
