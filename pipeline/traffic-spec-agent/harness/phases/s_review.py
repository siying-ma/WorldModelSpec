"""The rule reviewer S: one call of a second vendor's model decomposes a law from its words, its
definitions and the conventions, rates the law's rendered rules against each condition and each
obligation's combination, and lists what the rules add. The harness validates the answer and turns
its ratings into findings and holes by fixed rules (`s_checks`); the model authorizes nothing.

What this module fixes, and what its implementation digest (`digest`) covers, so that a run keeps one
reviewer for its life: the model and its effort, the output bound, the answer's byte bound, the
input's byte bound, the samples of a review (`SAMPLES`), the served model names an answer may report, the prompt
(`prompts/s_review.md`), the output schema (`review_schemas/s_review.schema.json`), and the sources of
the renderer (`s_render`: the export program's template and the approved titles by ontology are in
it) and of the checks (`s_checks`).

The three steps the review stage calls (`behaviour_review.review_law` and the candidate's review
check), each on the library in force:
- `prepare(view, reading, ledger, law, base, earlier=None)`: the rendered request (`s_render.render`), or
  `s_render.RenderRefused` with its code; with `earlier` (the items of the law's earlier answer, which
  `anchoring()` says may be asked: `s_render.anchoring_available`) a re-review anchored on them;
- `send(run, rendered, call_dir, label)`: one call (`session.call_once`): its exact request body kept
  compressed in `call_dir` (`session.REQUEST_FILE`) before anything is sent, its input tokens counted
  first (a count that fails sends nothing: `session.CallRefused`), reserved at the counted bound
  (`budget.Budget.reserve_counted`), sent once, never retried, its answer written to `call_dir` before
  it is settled; the outcome's state is `answered`, `not_executed`, `unknown` or `wrong_model`;
- `judge(text, rendered, policy)`: the answer judged by `s_checks`: its problems, findings, holes and
  disposition, with the differences that rest on an open reading (`reading_dependent`), the notes,
  approved minors, parameter disputes, corpus questions, warnings and presentation clusters
  `s_checks.derive` gives beside them, its count of substantive assessments (`assessed`), and the
  candidate findings of an answer that failed its checks (`s_checks.candidates`).

A review in the review stage takes `SAMPLES` answers (two): a plain review, then a re-review anchored on
the first answer's items on the same rules, never shown its ratings; the review's findings and holes are
those both answers hold at the same place (`s_checks.combine_samples`, called by
`behaviour_review.review_law`). The re-check of a candidate after a repair is one answer anchored on the
items of the law's review. The anchored re-review must be available (`s_render.anchoring_available`)
for the two samples: otherwise the reviewer refuses to be used.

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
#: The output bound of one call, reasoning tokens included; an answer cut off by it is invalid as a whole.
MAX_OUTPUT_TOKENS = 64000
#: The answer's bound in UTF-8 bytes, a resource bound of its own (not derived from the token bound): a
#: longer answer is invalid as a whole. `s_checks` reads this one constant.
ANSWER_BYTES = 262144
#: The answers a review in the review stage takes: a plain review and one re-review anchored on it.
SAMPLES = 2
#: The rendered prompt's bound in UTF-8 bytes, the one bound `s_render` applies: a larger prompt is not
#: sent (`s_incomplete`, `input_too_large`). The operator's rule fixes it well above every prompt measured,
#: as the largest prompt the model is sure to accept without counting tokens: counting one token per byte
#: of the request (the prompt plus its JSON body, allowed 5.5% above the prompt) and the framing tokens
#: of the budget, the request stays under the model's 922,000 input tokens.
INPUT_BYTES: int | None = 850_000
#: The model names an answer may report, compared exactly (no date suffix inferred): any other name,
#: or none, stops the run's sends (`wrong_model`). The operator's approved list; a run refuses to enter
#: its review stage while it is empty.
SERVED_MODELS: tuple[str, ...] = ("gpt-6.1-sol",)
#: The part of every usage label that names this reviewer's requests: the budget's reviewer role.
LABEL_ROLE = budget.ROLE_BEHAVIOUR_REVIEW
#: The files the implementation digest reads, relative to the agent directory: the prompt, the schema, the
#: renderer, the checks, and the operator readings module, whose code decides which entries of the
#: operator's record reach the request and against which source text they are checked.
SOURCES = ("prompts/s_review.md", "harness/phases/review_schemas/s_review.schema.json", "harness/phases/s_render.py",
           "harness/phases/s_checks.py", "harness/model/operator_readings.py")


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
    from . import s_render
    if SAMPLES > 1 and not s_render.anchoring_available():
        return (f"the reviewer S takes {SAMPLES} samples, the second anchored on the first, and the installed prompt or schema "
                "offers no anchored re-review")
    if ontology is not None:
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

    def anchoring(self) -> bool:
        """Whether a re-review anchored on an earlier answer can be asked (`s_render.anchoring_available`)."""
        from . import s_render
        return s_render.anchoring_available()

    def prepare(self, view, reading, ledger, law: str, base: dict, earlier: dict | None = None):
        from . import s_render
        return s_render.render(view, reading, ledger, law, base, max_bytes=INPUT_BYTES, earlier=earlier)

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
        without problems). An invalid answer has its `problems`, disposition `s_failed`, nothing
        derived, and as `candidate_findings` the findings it would give (`s_checks.candidates`), which
        are evidence only. A valid one has what `s_checks.derive` gives (its conditional rows in
        `reading_dependent`) and its disposition under the run's coverage
        policy, which reads only the findings and the holes; `candidate_findings` is then empty. `assessed`
        is the count of substantive assessments (0 for an invalid answer)."""
        from . import s_checks
        context = rendered.context
        answer, problems = s_checks.check_answer(text, status, context)
        problems = list(problems or [])
        derived = s_checks.derive(answer, context) if not problems else s_checks.empty()
        return {"problems": problems, "findings": derived["findings"], "holes": derived["holes"],
                "disposition": s_checks.disposition(problems, None if problems else derived, policy),
                "reading_dependent": derived["reading_dependent"], "notes": derived["notes"],
                "approved_minor": derived["approved_minor"], "parameter_disputes": derived["parameter_disputes"],
                "corpus_questions": derived["corpus_questions"],
                "warnings": derived["warnings"], "clusters": derived["clusters"], "assessed": int(derived.get("assessed") or 0),
                "candidate_findings": s_checks.candidates(text, context) if problems else []}


class STest(S):
    """The stand-in `s-test`: no Lean, no call; it answers that it found nothing, once (it offers no
    anchored re-review, so it takes one sample)."""

    test_only = True
    samples = 1
    ANSWER = json.dumps({"stand_in": NAME + "-test", "obligations": []})

    def digest(self) -> str:
        return hashlib.sha256(json.dumps({"stand_in": "s-test/1", "s": digest()}).encode()).hexdigest()[:32]

    def refusal(self, ontology=None) -> str | None:
        return None

    @property
    def input_bytes(self) -> int | None:
        return INPUT_BYTES or 1 << 30

    def anchoring(self) -> bool:
        return False

    def prepare(self, view, reading, ledger, law: str, base: dict, earlier: dict | None = None):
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
                "disposition": "s_clear" if ok else "s_failed", "reading_dependent": [], "notes": [], "approved_minor": [],
                "parameter_disputes": [], "corpus_questions": [], "warnings": [], "clusters": [], "assessed": 0,
                "candidate_findings": []}


def register() -> None:
    from . import behaviour_review
    behaviour_review.register(NAME, S)
    behaviour_review.register(NAME + "-test", STest)
