"""A recording's label, read under the label contract.

Reason: training compares a law's verdict with a label, so what a label means (its verdict, the
road user it is about and the stretch of the recording it covers) must be stated once and carried
with every comparison.

The contract (v1, the only one): a label judges the subject's conduct (the trace's `subject`, one
track for the whole recording) over the whole recording; a violated label means the law's situation
was violated at least once, compliant that every occurrence complied, not applicable that it never
arose for the subject. A dataset (`DATASET.json`) or a recording's delivery metadata may state its
`label_contract`; anything stated other than v1 is refused, never read as v1.

A recorded label is read by `verdict_of`: `violation`, `violated` and `non_compliant` mean violated,
`compliant` compliant, `not applicable` and `not_applicable` not applicable; an empty or null label,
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

from dataclasses import asdict, dataclass

VERDICTS = {"violation": "violated", "violated": "violated", "non_compliant": "violated",
            "compliant": "compliant",
            "not applicable": "not_applicable", "not_applicable": "not_applicable"}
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


class LabelError(ValueError):
    pass


@dataclass(frozen=True)
class Label:
    law_id: str
    verdict: str | None          # violated, compliant, not_applicable; None: no explicit label
    recorded_label: str
    subject: str = CONTRACT["subject"]
    scope: str = CONTRACT["scope"]
    provisional: bool = CONTRACT["provisional"]

    def to_dict(self) -> dict:
        return asdict(self)


def require_v1(doc: dict, where: str) -> None:
    """Refuse (`ValueError`) a document whose `label_contract` is stated and is not v1 (the name
    `v1` or the contract itself); a document that states none follows v1."""
    if "label_contract" in doc and doc["label_contract"] not in ("v1", CONTRACT):
        raise LabelError(f"{where}: label contract {doc['label_contract']!r} is refused: only v1 (a label judges the "
                         "whole recording) is read")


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
    contract other than v1 or an unrecognized label is refused (`LabelError`)."""
    require_v1(meta, where)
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
    return Label(law_id=str(meta.get("law_id", "")), verdict=verdict, recorded_label=raw or "")
