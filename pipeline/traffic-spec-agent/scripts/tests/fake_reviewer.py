"""A scripted rule reviewer for tests, shaped as S: no model, no Lean. Its request is the law's id and
the mark (`-- <mark>`) the test library writes in each rule file of the law's plan closure, in
whichever library is in force (the run's or a candidate's), so a rule change is a changed request.
Its answers are scripted per law, one per call, in order: a judgment (`answer(...)`), an outcome
state with no answer (`"not_executed"`, `"unknown"`, `"wrong_model"`), an outcome the call marks
(`{"_outcome": "invalid"}` answered and invalid, `"rejected"` rejected by the API and not executed,
`"rejected_unknown"` a rejection whose execution is not known), an exception to raise, or a callable of
the request's marks giving one of these. It records every request it renders and every
call it receives.

`prop`, `pset` and `cell` are the earlier property reviewer's data shapes, kept for the tests of its
adoption gate."""
import hashlib
import json
from pathlib import Path
from types import SimpleNamespace

from harness.model import nodeid
from harness.phases import behaviour_review as br
from harness.store import paths

NAME = "fake"


def prop(pid: str, category: str = "must_detect", clause: str = "C1") -> dict:
    return {"id": pid, "category": category, "clause": clause, "span_quote": "shall proceed slowly",
            "antecedent": {"atoms": ["kin.speed"]}, "expected": "violated" if category == "must_detect" else "not_violated"}


def pset(*records, clauses=("C1",), state: str = "ok", tag: str = "a", uncovered=(), assessments=()) -> dict:
    return {"state": state, "records": list(records), "clauses": [c if isinstance(c, dict) else {"id": c, "quote": "shall proceed slowly"}
                                                                  for c in clauses],
            "uncovered": list(uncovered), "screen_assessments": list(assessments),
            "reasons": [] if state == "ok" else ["schema invalid"],
            "calls": [{"label": "/review/bp_A", "request_sha": f"req-{tag}", "response_sha": f"resp-{tag}", "cost_usd": 0.0}]}


def cell(pid: str, verdicts=None, replay: str = "confirmed", status: str = "searched", antecedent: str = "nonempty",
         unknown: bool = False) -> dict:
    return {"property": pid, "status": status, "antecedent": antecedent, "unknown_possible": unknown,
            "witnesses": [] if verdicts is None else [{"scene": "s1", "verdicts": dict(verdicts), "replay": replay}]}


def finding(key: str = "f1", kind: str = "deviation") -> dict:
    return {"key": key, "kind": kind, "law_quote": "shall proceed slowly", "location": "case[0]", "distinction_changed": "action",
            "reason": "the rule decides another action"}


def hole(key: str = "h1") -> dict:
    return {"key": key, "kind": "cannot_rate", "condition": "C1", "reason": "the words leave it open"}


def answer(*findings, holes=(), problems=()) -> dict:
    """A scripted judgment: problems make it invalid; else findings; else holes; else clear."""
    return {"findings": list(findings), "holes": list(holes), "problems": list(problems)}


CLEAR = answer()


def mark_of(rule: str) -> str | None:
    f = paths.LIBRARY / nodeid.rule_path(rule)
    if not f.is_file():
        return None
    for line in f.read_text(encoding="utf-8").splitlines():
        if line.startswith("-- "):
            return line[3:].strip()
    return None


class Fake:
    test_only = True                       # its rows carry the test credential: no production run accepts it
    model, effort, max_output_tokens, input_bytes = "fake-model", "high", 100, 10_000
    label_role = "/review/s_"

    def __init__(self, impl: str = "fake-v1"):
        self.impl = impl
        self.answers: dict[str, list] = {}
        self.refuse: dict[str, str] = {}       # law → a render refusal code
        self.defects: dict[str, list] = {}     # law → render defects
        self.sizes: dict[str, int] = {}        # law → the request's size
        self.renders: list[tuple] = []
        self.sends: list[tuple] = []
        self.refusal_text: str | None = None

    def digest(self) -> str:
        return hashlib.sha256((self.impl + ":s").encode()).hexdigest()[:16]

    def refusal(self, ontology=None) -> str | None:
        return self.refusal_text

    def marks(self, view, ledger, law: str) -> tuple:
        from harness.loop import plan_closure
        return tuple((i, mark_of(i)) for i in plan_closure(view, list(ledger.entries[law].nodes)))

    def prepare(self, view, reading, ledger, law: str, base: dict):
        marks = self.marks(view, ledger, law)
        self.renders.append((law, marks))
        if law in self.refuse:
            raise br.RenderRefused(self.refuse[law])
        prompt = json.dumps({"law": law, "marks": marks})
        return SimpleNamespace(prompt=prompt, context={"law": law, "marks": marks}, request_sha=hashlib.sha256(prompt.encode()).hexdigest(),
                               bytes=self.sizes.get(law, len(prompt.encode())), defects=list(self.defects.get(law, [])),
                               rules=f"### The rules of {law}\n")

    def send(self, run, rendered, call_dir, label, stop_fields=None):
        law = rendered.context["law"]
        self.sends.append((law, rendered.context["marks"], label))
        todo = self.answers.get(law) or []
        if not todo:
            raise AssertionError(f"no scripted answer left for {law}")
        a = todo.pop(0)
        if callable(a):
            a = a(dict(rendered.context["marks"]))
        if isinstance(a, BaseException):
            raise a
        d = Path(call_dir)
        d.mkdir(parents=True, exist_ok=True)
        if isinstance(a, dict) and a.get("_outcome") in ("rejected", "rejected_unknown"):
            # a request the API rejected as such, not executed (settled at zero); or one whose execution is not known
            return SimpleNamespace(state="not_executed" if a["_outcome"] == "rejected" else "unknown", text=None, served_model=None,
                                   usage={}, cost_usd=0.0 if a["_outcome"] == "rejected" else None, response_path=None,
                                   response_sha=None, usage_request=None, rejected=True, detail="400 Bad Request")
        if isinstance(a, dict) and a.get("_outcome"):     # an answered call the API marks invalid
            text = json.dumps(CLEAR, sort_keys=True)
            (d / "response.json").write_text(text)
            return SimpleNamespace(state="answered", text=text, served_model=self.model, usage={}, cost_usd=0.01,
                                   response_path=str(d / "response.json"), response_sha=hashlib.sha256(text.encode()).hexdigest(),
                                   usage_request=None, invalid=a["_outcome"] == "invalid", rejected=a["_outcome"] == "rejected",
                                   detail=a["_outcome"])
        if isinstance(a, str):                 # an outcome with no answer kept
            if a == "wrong_model":
                (d / "response.json").write_text(json.dumps({"model": "another-model"}))
            return SimpleNamespace(state=a, text=None, served_model="another-model" if a == "wrong_model" else None, usage={},
                                   cost_usd=None, response_path=None, response_sha=None, usage_request=None)
        text = json.dumps(a, sort_keys=True)
        (d / "response.json").write_text(text)
        return SimpleNamespace(state="answered", text=text, served_model=self.model, usage={}, cost_usd=0.01,
                               response_path=str(d / "response.json"), response_sha=hashlib.sha256(text.encode()).hexdigest(),
                               usage_request=None)

    def recover(self, call_dir, opts=None):
        f = Path(call_dir) / "response.json"
        if not f.is_file():
            return None
        text = f.read_text()
        try:
            if "model" in json.loads(text):
                return None
        except ValueError:
            return None
        return SimpleNamespace(state="answered", text=text, served_model=self.model, usage={}, cost_usd=0.01, response_path=str(f),
                               response_sha=hashlib.sha256(text.encode()).hexdigest(), usage_request=None)

    def judge(self, text: str, rendered, policy: str, status: str | None = None) -> dict:
        a = json.loads(text)
        problems, findings, holes = a.get("problems") or [], a.get("findings") or [], a.get("holes") or []
        disp = ("s_failed" if problems else "s_finding" if findings else
                ("s_conditional" if policy == "bounded" else "s_incomplete") if holes else "s_clear")
        return {"problems": problems, "findings": findings if not problems else [], "holes": holes if not problems else [],
                "disposition": disp}


FAKE = Fake()


def install(impl: str = "fake-v1") -> Fake:
    """A fresh scripted reviewer registered under `fake`."""
    global FAKE
    FAKE = Fake(impl)
    br.register(NAME, lambda: FAKE)
    return FAKE
