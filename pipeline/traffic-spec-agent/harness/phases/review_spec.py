"""The rule reviewer S: one call of a second vendor's model decomposes a law from its words, its
definitions and the conventions, rates the law's rendered rules against each condition and each
obligation's combination, and lists what the rules add. The harness validates the answer and turns
its ratings into findings and holes by fixed rules (`s_checks`); the model authorizes nothing.

The model is the run's reviewer model (`--reviewer_model`, the one the concept reviewer calls; a
gateway's model is written `openai:<name>`, and `<name>` is what the request names). What this module
fixes, and what its implementation digest (`digest`, of the run's reviewer model) covers, so that a
run keeps one reviewer, and one model, for its life: the model as the run records it (`identity`: the
requested name, or for a copy run the name its source recorded for the same model, `session.model_aliases`)
and its effort, the output bound, the answer's byte bound, the input's
byte bound, the samples of a review (`SAMPLES`), the served model names the operator approved
(`SERVED_MODELS`), the prompt (`prompts/review_spec.md`), the
output schema (`review_schemas/review_spec.schema.json`), and the sources of the renderer (`s_render`:
the export program's template and the approved titles by ontology are in it) and of the checks
(`s_checks`).

The three steps the review stage calls (`behaviour_review.review_law` and the candidate's review
check), each on the library in force:
- `prepare(view, reading, ledger, law, base, earlier=None)`: the rendered request (`s_render.render`), or
  `s_render.RenderRefused` with its code; with `earlier` (the items of the law's earlier answer, which
  `anchoring()` says may be asked: `s_render.anchoring_available`) a re-review anchored on them;
- `send(run, rendered, call_dir, label)`: one call (`session.call_once`) to the run's reviewer model:
  its exact request body kept compressed in `call_dir` (`session.REQUEST_FILE`) before anything is
  sent, reserved at the byte bound of that body (`budget.Budget.reserve_body`), sent once, never
  retried, its answer written to `call_dir` before it is settled; the outcome's state is `answered`,
  `not_executed`, `unknown` or `wrong_model`;
- `judge(text, rendered, policy)`: the answer judged by `s_checks`: its problems, findings, holes and
  disposition, with the differences that rest on an open reading (`reading_dependent`), the notes,
  approved minors, parameter disputes, corpus questions, warnings and presentation clusters
  `s_checks.derive` gives beside them, its count of substantive assessments (`assessed`), and the
  candidate findings of an answer that failed its checks (`s_checks.candidates`).
Beside them, `kept(call_dir)` reads the answer a settled call of another run kept, settling nothing and
reading no budget: a subset run's copied review evidence (`behaviour_review.stored_answer`).

A review in the review stage takes `SAMPLES` answers (two): a plain review, then a re-review anchored on
the first answer's items on the same rules, never shown its ratings; the review's findings and holes are
those both answers hold at the same place (`s_checks.combine_samples`, called by
`behaviour_review.review_law`). The re-check of a candidate after a repair is one answer anchored on the
items of the law's review, and a second answer to the same request when the first reports a regression,
which stands only when both answers hold it at the same place (`behaviour_review.confirm_regressions`).
The anchored re-review must be available (`s_render.anchoring_available`) for the two samples: otherwise
the reviewer refuses to be used.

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
#: The model names the operator approved for an answer to report, compared exactly (no date suffix
#: inferred); a call's allow-list is this list, the name the call requests, the name the run records its
#: model as and every name declared the same model as that (`served_models`), and any other reported name, or none, stops the run's sends
#: (`wrong_model`). A run refuses to enter its review stage while this list is empty.
SERVED_MODELS: tuple[str, ...] = ("gpt-6.1-sol",)
#: The part of every usage label that names this reviewer's requests: the budget's reviewer role.
LABEL_ROLE = budget.ROLE_BEHAVIOUR_REVIEW
#: The files the implementation digest reads, relative to the agent directory: the prompt, the schema, the
#: renderer, the checks, and the operator readings module, whose code decides which entries of the
#: operator's record reach the request and against which source text they are checked.
SOURCES = ("prompts/review_spec.md", "harness/phases/review_schemas/review_spec.schema.json", "harness/phases/s_render.py",
           "harness/phases/s_checks.py", "harness/model/operator_readings.py")
#: The name the digest records a file of `SOURCES` under where it is not the file's path: the path the file had
#: when the digest was fixed, so that renaming a file changes no digest (and no review's key).
DIGEST_NAMES = {"prompts/review_spec.md": "prompts/s_review.md",
                "harness/phases/review_schemas/review_spec.schema.json": "harness/phases/review_schemas/s_review.schema.json"}


def _file_sha(rel: str) -> str | None:
    f = paths.REPO / rel
    return hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else None


def requested_name(model: str | None) -> str | None:
    """The model name a request of the run's reviewer model `model` names: `model` less an `openai:`
    prefix (`openai_runner.call_body`), None when the run names none."""
    return model.split(":", 1)[1] if model and model.startswith("openai:") else model or None


def identity(model: str | None, aliases: dict | None = None) -> str | None:
    """The name the run records its reviewer model `model` as: the name its request names
    (`requested_name`) of `model` under the run's aliases (`session.model_aliases`), None when the run
    names none."""
    from ..agents import session
    return requested_name(session.model_identity(model, aliases))


def _approved(ident: str | None) -> set[str]:
    return set(SERVED_MODELS) | ({ident} if ident else set())


def served_models(model: str | None, aliases: dict | None = None) -> tuple[str, ...]:
    """The exact allow-list of the model names an answer to a request of `model` may report: the
    operator's list (`SERVED_MODELS`), the name the request names (`requested_name`), the name the run
    records the model as (`identity`) and every name the operator's default price table declares the
    same model as that (`session.same_models`)."""
    from ..agents import session
    ident, name = identity(model, aliases), requested_name(model)
    return tuple(sorted(_approved(ident) | ({name} if name else set()) | set(session.same_models(ident))))


def digest(model: str | None, aliases: dict | None = None) -> str:
    """The implementation digest of S on the run's reviewer model `model` under the run's aliases: the
    name the run records the model as (`identity`) and the served names the operator approved for it
    (`SERVED_MODELS` and that name; the other names of the allow-list are not hashed), the other
    constants and the bytes of every file in `SOURCES`, each under its `DIGEST_NAMES` name (a missing file named as missing). A run fixes it
    at its first review entry, so a later model is another implementation."""
    ident = identity(model, aliases)
    return hashlib.sha256(json.dumps({"name": NAME, "model": ident, "effort": EFFORT, "max_output_tokens": MAX_OUTPUT_TOKENS,
                                      "answer_bytes": ANSWER_BYTES, "samples": SAMPLES, "input_bytes": INPUT_BYTES,
                                      "served_models": sorted(_approved(ident)), "label_role": LABEL_ROLE,
                                      "files": {DIGEST_NAMES.get(rel, rel): _file_sha(rel) for rel in SOURCES}}, sort_keys=True).encode()).hexdigest()[:32]


def shown_reading(reading) -> dict:
    """The reading as S is shown it (a `Reading` or its data): its aggregates and declarations as the reading
    lists them, and its parameters in the order a copy run's reading lists them: the reviewed ones in the
    reading's order, then the proposed ones sorted by name. A repair appends the parameter it proposes, and
    the next copy run sorts it in among the proposals; shown in that order already, it changes no law's
    request from one run to the next."""
    data = getattr(reading, "data", reading) or {}
    out = {k: data[k] for k in ("aggregates", "declarations") if k in data}
    if "params" in data:
        params = data["params"] or []
        out["params"] = [p for p in params if not p.get("proposed")] + sorted((p for p in params if p.get("proposed")),
                                                                              key=lambda p: p["name"])
    return out


def refusal(model: str | None, ontology=None) -> str | None:
    """Why this reviewer may not be used on the run's reviewer model `model`, or None: the run names no
    model of the second vendor's API (`session.vendor_of`), a file of `SOURCES` is missing, the served
    model names are not fixed, the input's bound is not fixed, or (with the run's `ontology`) the
    renderer has no approved list of titles for that ontology (`s_render.ontology_refusal`)."""
    from ..agents import session
    if not model or session.vendor_of(model) != "openai":
        return f"the reviewer S calls the run's reviewer model on the second vendor's API, and the run names {model!r}"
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
    """The production reviewer on the run's reviewer model `requested` (`--reviewer_model`, None when
    the run names none) under the run's aliases (`session.model_aliases`); `model` is the name its
    requests name (`requested_name`), `identity` the name the run records it as (`identity`)."""

    test_only = False
    effort, max_output_tokens, samples, label_role = EFFORT, MAX_OUTPUT_TOKENS, SAMPLES, LABEL_ROLE

    def __init__(self, model: str | None = None, aliases: dict | None = None):
        self.requested, self.model, self.aliases = model, requested_name(model), dict(aliases or {})
        self.identity = identity(model, self.aliases)

    @property
    def input_bytes(self) -> int | None:
        return INPUT_BYTES

    def digest(self) -> str:
        return digest(self.requested, self.aliases)

    def refusal(self, ontology=None) -> str | None:
        return refusal(self.requested, ontology)

    def anchoring(self) -> bool:
        """Whether a re-review anchored on an earlier answer can be asked (`s_render.anchoring_available`)."""
        from . import s_render
        return s_render.anchoring_available()

    def prepare(self, view, reading, ledger, law: str, base: dict, earlier: dict | None = None):
        from . import s_render
        return s_render.render(view, shown_reading(reading), ledger, law, base, max_bytes=INPUT_BYTES, earlier=earlier)

    def send(self, run, rendered, call_dir: Path, label: str, stop_fields: dict | None = None):
        from ..agents import session
        return session.call_once(rendered.prompt, Path(call_dir), run.opts, model=self.requested, effort=EFFORT,
                                 max_output_tokens=MAX_OUTPUT_TOKENS, label=label, served_models=served_models(self.requested, self.aliases),
                                 stop_fields=stop_fields)

    def recover(self, call_dir: Path, opts=None):
        from ..agents import session
        return session.recover_call(Path(call_dir), opts)

    def kept(self, call_dir: Path):
        """The answer a settled call kept in `call_dir` (its response record, whole: its text's digest the
        recorded one), read without settling anything or reading a budget, or None: the answer of a call
        another run made and settled, which a subset run's entry copied."""
        from ..agents import session
        f = Path(call_dir) / session.RESPONSE_FILE
        if not f.is_file():
            return None
        raw = f.read_bytes()
        try:
            record = json.loads(raw)
        except (UnicodeDecodeError, ValueError):
            return None
        if not isinstance(record, dict) or not isinstance(record.get("text"), str) \
                or record.get("text_sha256") != hashlib.sha256(record["text"].encode("utf-8")).hexdigest():
            return None
        return SimpleNamespace(state="answered", text=record["text"], served_model=record.get("served_model"), usage=record.get("usage"),
                               cost_usd=None, response_path=str(f), response_sha=hashlib.sha256(raw).hexdigest(), usage_request=None,
                               status=record.get("status"))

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
    anchored re-review, so it takes one sample). Its digest is S's on the run's reviewer model, so a
    run that names it keeps that model too."""

    test_only = True
    samples = 1
    ANSWER = json.dumps({"stand_in": NAME + "-test", "obligations": []})

    def digest(self) -> str:
        return hashlib.sha256(json.dumps({"stand_in": "s-test/1", "s": digest(self.requested, self.aliases)}).encode()).hexdigest()[:32]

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

    def kept(self, call_dir: Path):
        return self.recover(call_dir)

    def judge(self, text: str, rendered, policy: str, status: str | None = None) -> dict:
        ok = text == self.ANSWER
        return {"problems": [] if ok else ["not the stand-in's answer"], "findings": [], "holes": [],
                "disposition": "s_clear" if ok else "s_failed", "reading_dependent": [], "notes": [], "approved_minor": [],
                "parameter_disputes": [], "corpus_questions": [], "warnings": [], "clusters": [], "assessed": 0,
                "candidate_findings": []}


def register() -> None:
    """Register S and its stand-in by name, each built on the run's reviewer model."""
    from . import behaviour_review
    behaviour_review.register(NAME, S)
    behaviour_review.register(NAME + "-test", STest)
