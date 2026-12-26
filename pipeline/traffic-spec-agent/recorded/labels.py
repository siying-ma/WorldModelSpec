"""A recording's label, read under the label contract.

Reason: training compares a law's verdict with a label, so what a label means (its verdict, the
road user it is about and the stretch of the recording it covers) must be stated once and carried
with every comparison.

The contract v1: a label judges the subject's conduct (the trace's `subject`, one track for the whole
recording) over the whole recording; a violated label means the law's situation was violated at least
once, compliant that every occurrence complied, not applicable that it never arose for the subject.
The contract window-v1 (operator, 2026-12-26, for a source whose labels judge a stretch of the trace,
such as NuRec): a label judges the subject's conduct within its recording's window, `label_window_ms`
[start, end] in trace time; a violation outside the window is not compared, and the trace before the
window is history the rules may read. A dataset (`DATASET.json`) or a recording's delivery metadata
may state its `label_contract`; one that states none follows v1; anything stated other than v1 or
window-v1 is refused, never read as v1.

A recorded label is read by `verdict_of`: `violation`, `violated` and `non_compliant` mean violated,
`compliant` compliant, `not applicable` and `not_applicable` not applicable, `not violated` and
`not_violated` not violated (the law's situation was not violated: compliant or not applicable alike,
which a label that tells the two apart does not); an empty or null label,
`unknown`, `inconclusive` and any label beginning with `unresolved` name no verdict (the recording is
unlabelled); so do `judgment call` and `judgment_call`: such a recording awaits its label from the
independent human study. A label the human study gave is recorded as `human study: compliant` or
`human study: violated` and from then on is a plain label; it enters only through the dataset build's
human labels (`recorded.dataset`), so delivery metadata stating it is refused. A disputed label is the
operator's to decide: the operator's ruling on a recording is recorded as `operator ruling: compliant`,
`operator ruling: violated` or `operator ruling: not_applicable`, replaces whatever label the delivery
gave, and from then on is a plain label; it too enters only through the dataset build (its operator
labels), and delivery metadata stating it is refused. Any other label is an error, never dropped
silently.
"""
from __future__ import annotations

from dataclasses import dataclass

VERDICTS = {"violation": "violated", "violated": "violated", "non_compliant": "violated",
            "compliant": "compliant",
            "not applicable": "not_applicable", "not_applicable": "not_applicable",
            "not violated": "not_violated", "not_violated": "not_violated"}
#: Recorded labels that name no verdict (besides the empty label and any label beginning with `unresolved`).
NO_VERDICT = {"unknown", "inconclusive", "judgment call", "judgment_call"}

#: The prefix of a label the independent human study gave, and the verdicts it may give.
HUMAN = "human study: "
HUMAN_VERDICTS = ("compliant", "violated")

#: The prefix of a label the operator gave by ruling on a recording, and the verdicts it may give.
OPERATOR = "operator ruling: "
OPERATOR_VERDICTS = ("compliant", "violated", "not_applicable")

#: The label contract, confirmed by the operator.
CONTRACT = {"subject": "ego", "scope": "whole recording", "provisional": False}
#: The window contract (operator, 2026-12-26): a label judges the subject within its recording's window.
WINDOW_CONTRACT = {"subject": "ego", "scope": "label window", "provisional": False}
#: Each contract by its name.
CONTRACTS = {"v1": CONTRACT, "window-v1": WINDOW_CONTRACT}


def matches(verdict: str, label: str) -> bool:
    """Whether a decided law verdict agrees with a label's verdict: `not_violated` agrees with compliant
    and not applicable, every other label with itself."""
    return verdict in ("compliant", "not_applicable") if label == "not_violated" else verdict == label


class LabelError(ValueError):
    pass


@dataclass(frozen=True)
class Label:
    law_id: str
    verdict: str | None          # violated, compliant, not_applicable, not_violated; None: no explicit label
    recorded_label: str
    window_ms: tuple[float, float] | None = None     # under window-v1: the stretch of trace time the label judges


def contract_of(doc: dict, where: str) -> str:
    """The name of the contract a document states (`v1` or `window-v1`, by name or as the contract
    itself); `v1` for a document that states none; `LabelError` for any other."""
    if "label_contract" not in doc:
        return "v1"
    c = doc["label_contract"]
    for name, contract in CONTRACTS.items():
        if c in (name, contract):
            return name
    raise LabelError(f"{where}: label contract {c!r} is refused: only v1 (a label judges the whole recording) and "
                     "window-v1 (a label judges its recording's window) are read")


def window_of(doc: dict, where: str) -> tuple[float, float]:
    """A window-v1 document's `label_window_ms`: two numbers, start no later than end."""
    w = doc.get("label_window_ms")
    if not (isinstance(w, list) and len(w) == 2 and all(isinstance(x, (int, float)) and not isinstance(x, bool) for x in w)
            and w[0] <= w[1]):
        raise LabelError(f"{where}: label_window_ms {w!r} is not [start, end] in trace milliseconds, start no later than end")
    return float(w[0]), float(w[1])


def verdict_of(recorded_label: str | None) -> str | None:
    """The expected verdict of a recorded label; None for a label that names no verdict; `LabelError`
    for a label that is neither."""
    key = str(recorded_label or "").strip().lower()
    if key.startswith(HUMAN) and key[len(HUMAN):] in HUMAN_VERDICTS:
        return key[len(HUMAN):]
    if key.startswith(OPERATOR) and key[len(OPERATOR):] in OPERATOR_VERDICTS:
        return key[len(OPERATOR):]
    if key in VERDICTS:
        return VERDICTS[key]
    if not key or key in NO_VERDICT or key.startswith("unresolved"):
        return None
    raise LabelError(f"unrecognized label {recorded_label!r}: it is neither a verdict nor a label naming none")


def is_judgment_call(recorded_label: str | None) -> bool:
    """Whether a recorded label is a judgment call (awaiting the human study's label)."""
    return str(recorded_label or "").strip().lower() in ("judgment call", "judgment_call")


def human(verdict: str) -> str:
    """The recorded label of a verdict the human study gave; `LabelError` for any other verdict."""
    if verdict not in HUMAN_VERDICTS:
        raise LabelError(f"human-study verdict {verdict!r} is not one of {list(HUMAN_VERDICTS)}")
    return HUMAN + verdict


def operator(verdict: str) -> str:
    """The recorded label of a verdict the operator gave by ruling; `LabelError` for any other verdict."""
    if verdict not in OPERATOR_VERDICTS:
        raise LabelError(f"operator verdict {verdict!r} is not one of {list(OPERATOR_VERDICTS)}")
    return OPERATOR + verdict


def from_metadata(meta: dict, where: str = "metadata") -> Label:
    """A recording's label from its delivery metadata: `expected_label` (a string or null). A
    contract other than v1 or window-v1, a window-v1 metadata without its window, or an unrecognized
    label is refused (`LabelError`)."""
    window = window_of(meta, where) if contract_of(meta, where) == "window-v1" else None
    raw = meta.get("expected_label")
    if raw is not None and not isinstance(raw, str):
        raise LabelError(f"{where}: expected_label {raw!r} is not a string or null")
    key = str(raw or "").strip().lower()
    if key.startswith(HUMAN):
        raise LabelError(f"{where}: expected_label {raw!r}: a human-study label enters only through the dataset "
                         "build's human labels, never from delivery metadata")
    if key.startswith(OPERATOR):
        raise LabelError(f"{where}: expected_label {raw!r}: an operator ruling enters only through the dataset "
                         "build's operator labels, never from delivery metadata")
    try:
        verdict = verdict_of(raw)
    except LabelError as e:
        raise LabelError(f"{where}: {e}") from None
    return Label(law_id=str(meta.get("law_id", "")), verdict=verdict, recorded_label=raw or "", window_ms=window)
