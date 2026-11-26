"""The shell guard: a PreToolUse hook every Claude session with a shell runs under.

The CLI matches a `Bash(<command>)` rule against each part of a compound command and admits on its
own a part it classes as read-only, so an exact rule alone still admits `<command> | head -0; true`,
`<command> 2>&1 && false` or `ls; grep …`. The guard closes that: a shell call runs only when its
whole argument list, split as the shell splits words, equals the argument list of a command the
session's allow-list names. Any operator, redirection, background mark, substitution, comment,
assignment or extra word makes the lists differ and the call is refused. An admitted call runs in the
foreground under the shell timeout the harness sets: the call's own `timeout` and `run_in_background`
are dropped, so the command is never moved to the background while the session goes on. A call the
guard cannot read is refused (exit 2), never let through.

Invoked by the CLI as `python -I shell_guard.py '<JSON list of the allowed commands>'`, the hook
event on stdin; it prints the decision as the hook's JSON answer."""
from __future__ import annotations

import json
import shlex
import sys

#: The input keys an admitted call keeps; every other key (`timeout`, `run_in_background`, …) is dropped.
KEPT = ("command", "description")


def words(command: str) -> list[str] | None:
    """The command's argument list as the shell splits its words, with quoting removed and nothing
    taken as a comment; None when it does not split (an open quote or a trailing escape)."""
    try:
        return shlex.split(command, comments=False, posix=True)
    except ValueError:
        return None


def _answer(decision: str, reason: str, updated: dict | None = None) -> dict:
    out = {"hookEventName": "PreToolUse", "permissionDecision": decision, "permissionDecisionReason": reason}
    if updated is not None:
        out["updatedInput"] = updated
    return {"hookSpecificOutput": out}


def decide(event: dict, allowed: list[str]) -> dict | None:
    """The hook's answer to one tool call: None (no opinion) for a tool other than the shell; a
    refusal for a shell call whose argument list is not exactly one of `allowed`'s; for an admitted
    call, its input without the keys that would run it in the background, or None when it has none."""
    if event.get("tool_name") != "Bash":
        return None
    given = event.get("tool_input") or {}
    command = given.get("command")
    said = words(command) if isinstance(command, str) else None
    if said is None or not said or said not in [words(a) for a in allowed]:
        named = " or ".join(f"`{a}`" for a in allowed) if allowed else "no command (this session has no shell command)"
        return _answer("deny", "Refused: the shell runs only " + named + ", exactly as written, with nothing before or after "
                       "it (no pipe, `;`, `&&`, `||`, redirection, background `&`, substitution or extra argument).")
    if any(k not in KEPT for k in given):
        return _answer("allow", "the allowed command, run in the foreground", {k: v for k, v in given.items() if k in KEPT})
    return None


def hook_command(allowed: list[str]) -> str:
    """The shell line the CLI runs as the hook: this file under the harness's interpreter, isolated
    from the environment and the working directory, with the allowed commands as its one argument."""
    from pathlib import Path
    return shlex.join([sys.executable, "-I", str(Path(__file__).resolve()), json.dumps(list(allowed))])


def main(argv: list[str]) -> int:
    try:
        allowed = json.loads(argv[1])
        if not isinstance(allowed, list) or not all(isinstance(a, str) for a in allowed):
            raise ValueError("the allowed commands are not a list of strings")
        answer = decide(json.loads(sys.stdin.read()), allowed)
    except Exception as e:                       # a call the guard cannot read is refused, never let through
        print(f"Refused: the shell guard could not read this call ({type(e).__name__}: {e})", file=sys.stderr)
        return 2
    if answer is not None:
        print(json.dumps(answer))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
