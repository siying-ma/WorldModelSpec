"""The rule reviewer S: one call of a second vendor's model decomposes a law from its words, its
definitions and the conventions, rates the law's rendered rules against each condition and each
obligation's combination, and lists what the rules add. The harness validates the answer and turns
its ratings into findings and holes by fixed rules (`s_checks`); the model authorizes nothing.

What this module fixes, and what its implementation digest (`digest`) covers, so that a run keeps one
reviewer for its life: the model and its effort, the output bound, the answer's byte bound, the
input's byte bound, one sample per law, the served model names an answer may report, the prompt
(`prompts/s_review.md`), the output schema (`review_schemas/s_review.schema.json`), and the sources of
the renderer (`s_render`: the export program's template and the approved titles by ontology are in
it) and of the checks (`s_checks`).

The three steps the review stage calls (`behaviour_review.review_law` and the candidate's review
check), each on the library in force:
- `prepare(view, reading, ledger, law, base)`: the rendered request (`s_render.render`), or
  `s_render.RenderRefused` with its code;
- `send(run, rendered, call_dir, label)`: one call (`session.call_once`): reserved at its bound, sent
  once, never retried, its answer written to `call_dir` before it is settled; the outcome's state is
  `answered`, `not_executed`, `unknown` or `wrong_model`;
- `judge(text, rendered, policy)`: the answer's problems, findings, holes and disposition
  (`s_checks.answer_problems`, `derive`, `disposition`).

`s-test` is a stand-in for rehearsals and tests: it renders the law's words and its rules' files
without Lean, sends nothing and answers that it found nothing; its rows carry the test credential,
which no production run accepts."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
from types import SimpleNamespace

from ..store import budget, paths

NAME = "s"
MODEL = "gpt-6.1-sol"
EFFORT = "high"
MAX_OUTPUT_TOKENS = 12000
#: The answer's bound in UTF-8 bytes: a longer answer is invalid as a whole.
ANSWER_BYTES = 131072
SAMPLES = 1
#: The rendered request's bound in UTF-8 bytes: a larger request is not sent (`s_incomplete`,
#: `input_too_large`). TODO(operator): provisional; fixed once measured on the rendered requests of a
#: recorded run.
INPUT_BYTES: int | None = 179_126
#: The model names an answer may report, compared exactly: any other name, or none, stops the run's
#: sends (`wrong_model`). TODO(operator): the approved list (the stored answers of smoke34 report
#: `gpt-6.1-sol`, each of them; awaiting approval). A run refuses to enter its review stage while it is
#: empty.
SERVED_MODELS: frozenset[str] = frozenset()
#: The part of every usage label that names this reviewer's requests: the budget's reviewer role.
LABEL_ROLE = budget.ROLE_BEHAVIOUR_REVIEW
#: The files the implementation digest reads, relative to the agent directory.
SOURCES = ("prompts/s_review.md", "harness/phases/review_schemas/s_review.schema.json", "harness/phases/s_render.py",
           "harness/phases/s_checks.py")


def _file_sha(rel: str) -> str | None:
    f = paths.REPO / rel
    return hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else None


def digest() -> str:
    """The implementation digest: the constants and the bytes of every file in `SOURCES` (a missing
    file named as missing)."""
    return hashlib.sha256(json.dumps({"name": NAME, "model": MODEL, "effort": EFFORT, "max_output_tokens": MAX_OUTPUT_TOKENS,
                                      "answer_bytes": ANSWER_BYTES, "samples": SAMPLES, "input_bytes": INPUT_BYTES,
                                      "served_models": sorted(SERVED_MODELS), "label_role": LABEL_ROLE,
                                      "files": {rel: _file_sha(rel) for rel in SOURCES}}, sort_keys=True).encode()).hexdigest()[:32]


def refusal(ontology=None) -> str | None:
    """Why this reviewer may not be used, or None: a file of `SOURCES` is missing, the served model
    names are not fixed, the input's bound is not fixed, or (with the run's `ontology`) the renderer
    has no approved list of titles for that ontology (`s_render.ontology_refusal`)."""
    missing = [rel for rel in SOURCES if _file_sha(rel) is None]
    if missing:
        return f"the reviewer S is not installed whole: {', '.join(missing)} missing"
    if not SERVED_MODELS:
        return "the reviewer S has no approved list of served model names (SERVED_MODELS is empty)"
    if INPUT_BYTES is None:
        return "the reviewer S has no fixed input bound (INPUT_BYTES is not set)"
    if ontology is not None:
        from . import s_render
        return s_render.ontology_refusal(Path(ontology))
    return None


def size_of(rendered) -> int:
    b = getattr(rendered, "bytes", None)
    return b if isinstance(b, int) else len(b or b"") if isinstance(b, (bytes, bytearray)) else len(str(rendered.prompt).encode())


class S:
    """The production reviewer."""

    test_only = False
    model, effort, max_output_tokens, samples, label_role = MODEL, EFFORT, MAX_OUTPUT_TOKENS, SAMPLES, LABEL_ROLE

    @property
    def input_bytes(self) -> int | None:
        return INPUT_BYTES

    def digest(self) -> str:
        return digest()

    def refusal(self, ontology=None) -> str | None:
        return refusal(ontology)

    def prepare(self, view, reading, ledger, law: str, base: dict):
        from . import s_render
        return s_render.render(view, reading, ledger, law, base, max_bytes=INPUT_BYTES)

    def send(self, run, rendered, call_dir: Path, label: str, stop_fields: dict | None = None):
        from ..agents import session
        return session.call_once(rendered.prompt, Path(call_dir), run.opts, model=MODEL, effort=EFFORT, max_output_tokens=MAX_OUTPUT_TOKENS,
                                 label=label, served_models=SERVED_MODELS, stop_fields=stop_fields)

    def recover(self, call_dir: Path, opts=None):
        from ..agents import session
        return session.recover_call(Path(call_dir), opts)

    def judge(self, text: str, rendered, policy: str, status: str | None = None) -> dict:
        """The answer judged by the fixed rules (`s_checks.check_answer`: the response's status is
        `completed`, the answer within its byte bound, a JSON object, valid against the schema, and
        without problems): invalid as a whole (`problems`, disposition `s_failed`), or its findings
        (kept as `derive` gives them), holes and disposition under the run's coverage policy."""
        from . import s_checks
        got = s_checks.check_answer(text, status, rendered.context)
        answer, problems = got if isinstance(got, tuple) else (None, got)
        problems = list(problems or [])
        if not problems and answer is None:
            answer = json.loads(text)
        derived = s_checks.derive(answer, rendered.context) if not problems else {"findings": [], "holes": []}
        derived = derived if isinstance(derived, dict) else {"findings": getattr(derived, "findings", []), "holes": getattr(derived, "holes", [])}
        d = s_checks.disposition(problems, derived, policy)
        disp = d.get("disposition") if isinstance(d, dict) else d
        return {"problems": problems, "findings": list(derived.get("findings") or []), "holes": list(derived.get("holes") or []),
                "disposition": disp}


class STest(S):
    """The stand-in `s-test`: no Lean, no call; it answers that it found nothing."""

    test_only = True
    ANSWER = json.dumps({"stand_in": NAME + "-test", "obligations": []})

    def digest(self) -> str:
        return hashlib.sha256(json.dumps({"stand_in": "s-test/1", "s": digest()}).encode()).hexdigest()[:32]

    def refusal(self, ontology=None) -> str | None:
        return None

    @property
    def input_bytes(self) -> int | None:
        return INPUT_BYTES or 1 << 30

    def prepare(self, view, reading, ledger, law: str, base: dict):
        from ..loop import plan_closure
        from ..model import nodeid
        from . import behaviour_review
        text = behaviour_review.law_text(view, law)
        files = {}
        for i in plan_closure(view, list(ledger.entries[law].nodes)):
            f = paths.LIBRARY / nodeid.rule_path(i)
            files[i] = hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else None
        prompt = json.dumps({"law": law, "text": text, "rules": files}, sort_keys=True)
        return SimpleNamespace(prompt=prompt, context={}, request_sha=hashlib.sha256(prompt.encode()).hexdigest(),
                               bytes=len(prompt.encode()), defects=[])

    def send(self, run, rendered, call_dir: Path, label: str, stop_fields: dict | None = None):
        d = Path(call_dir)
        d.mkdir(parents=True, exist_ok=True)
        (d / "response.json").write_text(self.ANSWER, encoding="utf-8")
        return SimpleNamespace(state="answered", text=self.ANSWER, served_model=NAME + "-test", usage={}, cost_usd=0.0,
                               response_path=str(d / "response.json"), response_sha=hashlib.sha256(self.ANSWER.encode()).hexdigest(),
                               usage_request=None)

    def recover(self, call_dir: Path, opts=None):
        f = Path(call_dir) / "response.json"
        if not f.is_file():
            return None
        t = f.read_text(encoding="utf-8")
        return SimpleNamespace(state="answered", text=t, served_model=NAME + "-test", usage={}, cost_usd=0.0, response_path=str(f),
                               response_sha=hashlib.sha256(t.encode()).hexdigest(), usage_request=None)

    def judge(self, text: str, rendered, policy: str, status: str | None = None) -> dict:
        ok = text == self.ANSWER
        return {"problems": [] if ok else ["not the stand-in's answer"], "findings": [], "holes": [],
                "disposition": "s_clear" if ok else "s_failed"}


def register() -> None:
    from . import behaviour_review
    behaviour_review.register(NAME, S)
    behaviour_review.register(NAME + "-test", STest)
