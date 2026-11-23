"""The shell guard: a session's shell call runs only when its whole argument list is a command the
allow-list names; every suffixed or other command is refused; an admitted call keeps no key that
would move it to the background; the guard is registered for every session with a shell and fails
closed on an input it cannot read."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

from harness.agents import runner, session, shell_guard

GATE = "python -m harness gate --run_id TST-run --node_id TST_1"


def call(command, **extra):
    return {"tool_name": "Bash", "tool_input": {"command": command, **extra}}


def decision(answer):
    return None if answer is None else answer["hookSpecificOutput"]["permissionDecision"]


class Decide(unittest.TestCase):
    def test_the_exact_command_passes_unchanged(self):
        self.assertIsNone(shell_guard.decide(call(GATE), [GATE]))
        self.assertIsNone(shell_guard.decide(call(GATE, description="run the gate"), [GATE]))
        self.assertIsNone(shell_guard.decide(call("  " + GATE.replace(" --", "  --") + "\n"), [GATE]))   # the same words

    def test_every_suffix_and_every_other_command_is_refused(self):
        for c in [GATE + " 2>&1 | head -0; true", GATE + " | head -5", GATE + " >/dev/null 2>&1 && false", GATE + " || true",
                  GATE + " 2>&1", GATE + ">/dev/null", GATE + " &", GATE + ";ls", GATE + " --help", GATE + " $(true)",
                  GATE + " `true`", GATE + " # note", "cd . && " + GATE, "X=1 " + GATE, "(" + GATE + ")", GATE + " '",
                  "ls", "grep -n x f", "echo skip", "true", "", GATE.replace("TST_1", "TST_2")]:
            with self.subTest(c=c):
                self.assertEqual(decision(shell_guard.decide(call(c), [GATE])), "deny")

    def test_no_allowed_command_refuses_every_shell_call(self):
        self.assertEqual(decision(shell_guard.decide(call(GATE), [])), "deny")

    def test_an_admitted_call_runs_in_the_foreground(self):
        a = shell_guard.decide(call(GATE, timeout=10, run_in_background=True, description="d"), [GATE])
        self.assertEqual(decision(a), "allow")
        self.assertEqual(a["hookSpecificOutput"]["updatedInput"], {"command": GATE, "description": "d"})

    def test_other_tools_get_no_opinion(self):
        self.assertIsNone(shell_guard.decide({"tool_name": "Read", "tool_input": {"file_path": "/x"}}, [GATE]))


class Hook(unittest.TestCase):
    def run_hook(self, stdin, allowed=(GATE,)):
        argv = __import__("shlex").split(shell_guard.hook_command(list(allowed)))
        return subprocess.run(argv, input=stdin, capture_output=True, text=True, timeout=60)

    def test_the_hook_line_answers_as_the_cli_reads_it(self):
        r = self.run_hook(json.dumps(call(GATE + " | head -0; true")))
        self.assertEqual((r.returncode, decision(json.loads(r.stdout))), (0, "deny"))
        r = self.run_hook(json.dumps(call(GATE)))
        self.assertEqual((r.returncode, r.stdout), (0, ""))

    def test_an_unreadable_call_is_refused(self):
        r = self.run_hook("not json")
        self.assertEqual(r.returncode, 2)
        self.assertIn("Refused", r.stderr)


class Registration(unittest.TestCase):
    def settings(self, tools, allow):
        return runner.session_settings(allow, ["Bash(git *)"], tools)

    def test_a_session_with_a_shell_runs_under_the_guard_with_its_exact_commands(self):
        allow = session.code_allow([Path("/x/TST_1.lean")], Path("/x/task"), GATE)
        s = self.settings(session.CODE_TOOLS, allow)
        self.assertEqual(s["permissions"], {"deny": ["Bash(git *)"]})
        hook = s["hooks"]["PreToolUse"][0]
        self.assertEqual((hook["matcher"], hook["hooks"][0]["command"]), ("Bash", shell_guard.hook_command([GATE])))

    def test_a_session_without_a_shell_has_no_hook(self):
        self.assertNotIn("hooks", self.settings(session.REPAIR_TOOLS, []))
        self.assertEqual(runner.session_settings(None, None, []), {})

    def test_run_claude_passes_the_settings(self):
        seen = {}

        class FakeProc:
            pid, returncode = 4242, 0
            stdin = SimpleNamespace(write=lambda t: None, close=lambda: None)

            def __init__(self, cmd, **kw):
                seen["cmd"] = cmd

            def wait(self, timeout=None):
                return 0
        saved = runner.subprocess.Popen
        runner.subprocess.Popen = FakeProc
        try:
            with tempfile.TemporaryDirectory() as t:
                runner.run_claude("p", Path(t), Path(t) / "s.jsonl", allow=[f"Bash({GATE})"], deny=["Bash(git *)"], tools=["Bash"])
        finally:
            runner.subprocess.Popen = saved
        cmd = seen["cmd"]
        given = json.loads(cmd[cmd.index("--settings") + 1])
        self.assertEqual(given, runner.session_settings([f"Bash({GATE})"], ["Bash(git *)"], ["Bash"]))
        self.assertIn(sys.executable, given["hooks"]["PreToolUse"][0]["hooks"][0]["command"])


if __name__ == "__main__":
    unittest.main()
