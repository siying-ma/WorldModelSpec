"""What a run's sessions cost, and the run-wide limits on that spend.

Every session of either vendor appends rows to `results/<run>/usage.jsonl`: its label, vendor,
model, effort, input, cached-input, output and reasoning tokens, and its cost in USD — a Claude
session's as its CLI reports it, an OpenAI call's from the operator's price table
(`config/model_prices.json`: USD per million input, cached-input and output tokens of the standard
service tier; reasoning tokens are billed as output). The table is keyed by the model name the run
requests (the run's options), and that name alone prices a call, at its reservation and at its
settlement; the dated model id the API reports is never looked up. A requested name without a price
launches no call. A row may also declare its name the same model as another name (`same_model_as`,
read by `session.model_identity`), which changes no price. A model may have a long-context tier
(`long_context`: `threshold_input_tokens` and its three prices): an answer whose reported
`input_tokens`, cached tokens included, exceed the threshold is priced whole in that tier (input,
cached input and output); one at the threshold or below is priced whole in the short tier, the
entry's own prices.

Every request is reserved before it is sent, under one lock shared by every worker of the run, and
written to `usage.jsonl` as a `pending` row naming its vendor and its reservation:
- an OpenAI call sent once (`session.call_once`) reserves its body bound (`body_bound`): its request
  body's bytes plus `FRAMING_TOKENS`, as tokens at the input price of the model's dearest tier (the
  long one when it has one), with no cache discount, plus the call's output-token limit at that tier's
  output price;
- any other OpenAI call reserves its bound (`bound`): its request's UTF-8 bytes plus
  `FRAMING_TOKENS`, as tokens at the higher of the input and cached-input prices, plus the call's
  output-token limit at the output price. The tokenizer is byte-level, so a text never has more
  tokens than bytes; `FRAMING_TOKENS` bounds what the API adds around the text (roles, the answer
  format, the tools);
- a Claude session reserves its own cap, which its role sets (`session_budget_usd` for a plan or
  coding session, `repair_budget_usd` for a repair, `judge_budget_usd` for a tool-less answer) and
  which the CLI checks after each turn, so a session may pass its reservation by up to one turn.
What became of the request is written as one more row naming it, before the spend is counted:
- `settled`, with its actual cost: an answer with its cost, or a request known not to have been
  executed (refused before execution: zero). A settled row may say where its cost comes from
  (`cost_source`: `provider_usage`, the answer's usage at the table's prices; `channel`, a charge the
  operator read from the provider; `reservation`, the reservation itself, settled conservatively
  because the charge is not known, `actual_charge: "unknown"`). A conservative settlement keeps its
  reservation counted as spent, exactly as an unknown request does, and the spend summary
  (`spend_summary`) reports it apart from the spend whose cost is known;
- `unknown`: the request may have run and its cost was lost (a timeout after sending, a dropped
  connection, an ambiguous server error, an answer without its cost or with counts that cannot be
  priced, an answer from another model than the run allows, the process stopping during the call). It
  stays counted at its reservation; a missing cost is never counted as zero. The operator's
  reconciliation settles it later (`settle` with `reconciled`), only while it is still unresolved.
A request's rows fold into one state, the same way live and on reload: `pending` and `unknown` count
the reservation once, and a `settled` row replaces any earlier state with its cost. The first
settlement of a request is final; a later one changes nothing. A pending request with no later row
(the process ended during the call) counts at its reservation, never as zero.

The limits: one per vendor (`openai_budget_usd`, `claude_budget_usd`), one over both
(`total_budget_usd`), and one per role whose requests a label names (`aggregate_verifier_budget_usd`
over the aggregate verifier's, labels containing `ROLE_AGGREGATE`; `behaviour_review_budget_usd` over
the behaviour reviewer's, labels containing `ROLE_BEHAVIOUR_REVIEW`; this run's spend only), each over this run's spend plus that of the runs named in `budget_peers`, whose
usage files are read again at every reservation (their pending rows count as spent: this process
cannot wait on them). Runs that share a limit name the same group (`budget_peers`, the run itself
counted or not), and every reservation of the group takes one file lock
(`results/.budget-<group>.lock`) across the check and the pending row it writes, so two runs, in one
process or several, never both reserve the same remainder. A request that does not fit waits while requests of this process are in flight
whose settlement may free room, up to `max_wait` seconds; it raises `BudgetPaused` when none is in
flight or the wait ends, as does an API answer of exhausted quota: the run pauses, resumable once the
operator raises the limit. It is never a law's failure, a deferral or a spent attempt.

The run-wide send gate. A `stop` row (`STOP_REASONS`: an answer from another model or channel than
the run fixed, a settled cost beyond its reservation, a kept answer lost or changed, a review request
the API rejected as such, an answer whose cost the price table cannot give: `unpriced`) stops every real
send of the run, of every role: every reservation reads the run's usage file under the run's lock
(`results/<run>/.usage.lock`, which every writer of the file takes, in any process) and is refused
(`RunStopped`, a pause) while a stop has no `acknowledged` row. A settlement and the stop it causes
are written in one hold of that lock, so no reservation in between sees the one without the other. A
reserved request reads the gate again when its transport is about to start (`start`): a stop written in
between refuses it, and it is settled at zero as never started; once started it is settled by what is
known of it, whatever stop follows, never as not executed. An acknowledgement confirms one stop, bound
to the operator's record by its digest; it changes no other row: no spend, no reservation, no other
stop, no limit. Stop and acknowledgement rows carry no spend.
"""
from __future__ import annotations

import contextlib
import fcntl
import hashlib
import json
import threading
import time
import uuid
from pathlib import Path

from . import jsonl, paths

#: The tokens the API adds to a request beyond the bytes of its text (role and format markers, the
#: rendering of the tools). On the settled calls measured, the input tokens were at most a quarter of
#: the request's bytes, and a fit of tokens on bytes over first requests left a fixed part under 1,300
#: tokens; this bounds it with room to spare, at a fraction of a cent a call.
FRAMING_TOKENS = 2048
#: The label part that names the aggregate verifier's requests.
ROLE_AGGREGATE = "/aggregates/verify_"
#: The label part that names the behaviour reviewer's requests.
ROLE_BEHAVIOUR_REVIEW = "/review/s_"
VENDORS = ("openai", "anthropic")
#: The operator's price table a run reads when its options name none (`model_prices`).
DEFAULT_PRICES = paths.REPO / "config" / "model_prices.json"
#: Why a run's sends are stopped until the operator acknowledges it.
STOP_REASONS = ("wrong_model", "wrong_channel", "bound_violated", "response_missing", "api_rejected", "unpriced")
#: Where a settled cost comes from: the answer's usage at the table's prices, a charge read from the
#: provider's own records, or the reservation, settled conservatively because the charge is not known.
COST_SOURCES = ("reservation", "provider_usage", "channel")
#: What a reconciled cost rests on: the operator's conservative choice, or evidence of the charge.
BASES = ("operator_conservative", "evidence")
#: The usage rows that record the send gate, not a request: they carry no spend.
GATE_STATES = ("stop", "acknowledged")


class RunPaused(RuntimeError):
    """A request refused before anything was sent: the run pauses. Never a law's failure, a deferral
    or a spent attempt."""


class BudgetPaused(RunPaused):
    """A limit does not admit another request: the run pauses until the operator raises it."""


class RunStopped(RunPaused):
    """A stop row without its acknowledgement: no request of the run is sent, of any role, until the
    operator acknowledges that stop. Not a limit: raising a limit never lifts it."""


class AcknowledgeRefused(ValueError):
    """An acknowledgement that may not be written: nothing was written."""


class ReconcileRefused(ValueError):
    """A reconciled cost that may not be written: nothing was written."""


def lock_file(usage_file: Path) -> Path:
    return Path(usage_file).with_name(".usage.lock")


@contextlib.contextmanager
def run_lock(usage_file: Path):
    """The run's usage lock, across processes: held by every writer of the usage file and by every
    reservation across its stop check and its pending row."""
    f = lock_file(usage_file)
    f.parent.mkdir(parents=True, exist_ok=True)
    with open(f, "a") as fh:
        fcntl.flock(fh, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(fh, fcntl.LOCK_UN)


def gate_rows(rows: list[dict]) -> tuple[dict[str, dict], dict[str, dict]]:
    """(stop id → its stop row, stop id → its first acknowledgement row) of a run's usage rows."""
    stops, acks = {}, {}
    for r in rows:
        if r.get("state") == "stop" and r.get("stop"):
            stops.setdefault(r["stop"], r)
        elif r.get("state") == "acknowledged" and r.get("stop"):
            acks.setdefault(r["stop"], r)
    return stops, acks


def open_stops(rows: list[dict]) -> list[dict]:
    """The stop rows no acknowledgement confirms, in the order they were written."""
    stops, acks = gate_rows(rows)
    return [r for k, r in stops.items() if k not in acks]


def stop_row(reason: str, why: str, **fields) -> dict:
    if reason not in STOP_REASONS:
        raise ValueError(f"unknown stop reason {reason!r}")
    return {"state": "stop", "stop": "stop-" + uuid.uuid4().hex[:16], "reason": reason, "why": why, **fields,
            "at": time.strftime("%Y-%m-%dT%H:%M:%S")}


def write_stop(usage_file: Path, reason: str, why: str, **fields) -> dict:
    """Write one stop row under the run's lock; returns it."""
    row = stop_row(reason, why, **fields)
    with run_lock(usage_file):
        jsonl.append_atomic(Path(usage_file), row)
    return row


def acknowledge(usage_file: Path, stop_id: str, record_sha: str, record: dict, refusal=None) -> tuple[dict, bool]:
    """Confirm one stop: an `acknowledged` row naming it and the operator's record (its digest), under
    the run's lock. The same record again is a no-op (returns the row written before, True); another
    record for a stop already acknowledged, or a stop the file does not hold, is refused. `refusal`,
    called under the lock with the usage rows, may refuse it (`AcknowledgeRefused`) before anything is
    written. Nothing else is written or changed."""
    with run_lock(usage_file):
        rows = jsonl.read_strict(Path(usage_file))
        stops, acks = gate_rows(rows)
        if stop_id not in stops:
            raise AcknowledgeRefused(f"the run's usage file holds no stop `{stop_id}`")
        if stop_id in acks:
            if acks[stop_id].get("record_sha") == record_sha:
                return acks[stop_id], True
            raise AcknowledgeRefused(f"stop `{stop_id}` was acknowledged with another record ({acks[stop_id].get('record_sha')})")
        why = refusal(rows, stops[stop_id]) if refusal else None
        if why:
            raise AcknowledgeRefused(why)
        row = {"state": "acknowledged", "stop": stop_id, "reason": stops[stop_id].get("reason"), "record_sha": record_sha,
               "record": record, "at": time.strftime("%Y-%m-%dT%H:%M:%S")}
        jsonl.append_atomic(Path(usage_file), row)
        return row, False


def _stopped_why(stopped: list[dict]) -> str:
    """Why the run's sends are refused: every open stop, by id and reason."""
    return (f"the run's sends are stopped until the operator acknowledges each open stop: "
            + "; ".join(f"`{x['stop']}` ({x.get('reason')}: {str(x.get('why', ''))[:200]})" for x in stopped))


def fold(rows: list[dict]) -> tuple[dict[str, float], dict[str, float], set[str], dict[str, str]]:
    """The spend over `usage.jsonl` rows: (spent by vendor, the requests whose cost is unknown with
    their reservations, the requests settled, the vendor of each unresolved request). Each request's
    rows fold into one state: its first `settled` row counts its cost; otherwise (`pending`,
    `unknown`) its reservation counts once. A settled row naming no request (written before requests
    were named) counts its own cost, a missing cost as zero, since nothing reserved it."""
    reservation: dict[str, float] = {}
    vendor_of: dict[str, str] = {}
    settled: dict[str, tuple[str, float]] = {}
    spent = {v: 0.0 for v in VENDORS}
    for r in rows:
        req, state, vendor = r.get("request"), r.get("state"), r.get("vendor") or "openai"
        if state in GATE_STATES:
            continue
        if state in ("pending", "unknown") and req:
            reservation.setdefault(req, float(r.get("reserved_usd") or 0))
            vendor_of.setdefault(req, vendor)
        elif req:
            if req not in settled:
                settled[req] = (vendor, float(r.get("cost_usd") or 0))
        else:
            spent[vendor] = spent.get(vendor, 0.0) + float(r.get("cost_usd") or 0)
    for vendor, cost in settled.values():
        spent[vendor] = spent.get(vendor, 0.0) + cost
    unresolved = {q: v for q, v in reservation.items() if q not in settled}
    for q, v in unresolved.items():
        spent[vendor_of[q]] = spent.get(vendor_of[q], 0.0) + v
    return spent, unresolved, set(settled), {q: vendor_of[q] for q in unresolved}


class Budget:
    def __init__(self, usage_file: Path, limit_usd: float | None, prices: dict, *, claude_limit_usd: float | None = None,
                 total_limit_usd: float | None = None, peers: tuple[Path, ...] = (), max_wait: float = 0.0,
                 group_lock: Path | None = None, role_limits: dict[str, float] | None = None):
        self.file, self.prices, self.peers, self.max_wait = usage_file, prices, tuple(peers), float(max_wait)
        self.group_lock = group_lock
        self.limits = {"openai": limit_usd, "anthropic": claude_limit_usd}
        self.total_limit = total_limit_usd
        #: a label part → the limit over the requests whose label contains it
        self.role_limits = {k: v for k, v in (role_limits or {}).items() if v is not None}
        self.labels: dict[str, str] = {}     # requests in flight in this process → their label
        self.lock = threading.Condition()
        #: requests in flight in this process: (vendor, reservation), held, not yet spent
        self.reserved: dict[str, tuple[str, float]] = {}
        self.by_vendor, self.unresolved, self.settled, self.unresolved_vendor = fold(jsonl.read_strict(usage_file))

    @property
    def limit(self) -> float | None:
        """The second vendor's limit."""
        return self.limits["openai"]

    @property
    def spent(self) -> float:
        """This run's spend over both vendors, unknown requests at their reservation."""
        return sum(self.by_vendor.values())

    def price(self, model: str) -> dict:
        p = self.prices.get(model)
        if p is None:
            raise BudgetPaused(f"no price for `{model}` in the price table: no OpenAI call is launched without one")
        return p

    def cost(self, model: str, usage) -> float | None:
        """The cost of an answer's usage at `model`'s prices (`priced`), or None when its counts cannot
        be priced; `BudgetPaused` when the table has no price for `model`."""
        self.price(model)
        got = self.priced(model, usage)
        return None if got is None else got[0]

    def priced(self, model: str, usage) -> tuple[float, str] | None:
        """(the cost of an answer's usage, its tier), or None when it cannot be priced: no price for
        `model`, or counts that are not whole. `input_tokens` and `output_tokens` must be non-negative
        integers, and the cached tokens (`input_tokens_details.cached_tokens`; absent or null: none
        cached) a non-negative integer no larger than the input; a count missing or malformed is never
        read as zero. The tier is chosen by the reported `input_tokens`, which include the cached
        ones: above the long tier's `threshold_input_tokens` the whole request is priced at the long
        tier's three prices (`long`), at it or below at the entry's own (`short`); a model without a
        long tier has one (`flat`)."""
        p = self.prices.get(model)
        if p is None or not isinstance(usage, dict) or not _count(usage.get("input_tokens")) or not _count(usage.get("output_tokens")):
            return None
        details = usage.get("input_tokens_details")
        if details is not None and not isinstance(details, dict):
            return None
        cached = (details or {}).get("cached_tokens")
        cached = 0 if cached is None else cached
        if not _count(cached) or cached > usage["input_tokens"]:
            return None
        inp, out = usage["input_tokens"], usage["output_tokens"]
        long = p.get("long_context")
        tier = "flat" if long is None else "long" if inp > long["threshold_input_tokens"] else "short"
        t = long if tier == "long" else p
        return ((inp - cached) * t["input_usd_per_million"] + cached * t["cached_input_usd_per_million"]
                + out * t["output_usd_per_million"]) / 1e6, tier

    def body_bound(self, model: str, body_bytes: int, max_output_tokens: int) -> float:
        """The most an OpenAI call can cost whose request body is `body_bytes` bytes, with an output cap
        of `max_output_tokens`: the body's bytes plus `FRAMING_TOKENS` as input tokens (the tokenizer is
        byte-level, so the text in the body has no more tokens than the body has bytes) at the input
        price of `model`'s dearest tier (its long tier when it has one; the higher of its input and
        cached-input prices, so no cache discount) plus the cap at that tier's output price, per
        million."""
        if not _count(body_bytes) or not _count(max_output_tokens):
            raise ValueError(f"a body reservation takes whole byte and token counts, not {body_bytes!r} and {max_output_tokens!r}")
        p = self.price(model)
        t = p.get("long_context") or p
        inp = max(t["input_usd_per_million"], t["cached_input_usd_per_million"])
        return ((int(body_bytes) + FRAMING_TOKENS) * inp + int(max_output_tokens) * t["output_usd_per_million"]) / 1e6

    def bound(self, model: str, request_bytes: int, max_output_tokens: int) -> float:
        """The most an OpenAI call of `request_bytes` (the UTF-8 bytes of its text) and an output cap of
        `max_output_tokens` can cost: (bytes + `FRAMING_TOKENS`) × the higher of the input and
        cached-input prices + the cap × the output price, per million. The prices are the long tier's
        when the model has one and bytes + `FRAMING_TOKENS` pass its threshold (the input may then be
        long), else the entry's own."""
        p = self.price(model)
        long = p.get("long_context")
        t = long if long is not None and int(request_bytes) + FRAMING_TOKENS > long["threshold_input_tokens"] else p
        inp = max(t["input_usd_per_million"], t["cached_input_usd_per_million"])
        return ((int(request_bytes) + FRAMING_TOKENS) * inp + int(max_output_tokens) * t["output_usd_per_million"]) / 1e6

    def _peer_spend(self) -> dict[str, float]:
        out = {v: 0.0 for v in VENDORS}
        for f in self.peers:
            if f.exists():
                for v, x in fold(jsonl.read_strict(f))[0].items():
                    out[v] = out.get(v, 0.0) + x
        return out

    def _role_spend(self, role: str) -> float:
        """This run's spend on the requests whose label contains `role`, in flight included."""
        rows = [r for r in jsonl.read_strict(self.file) if role in (r.get("label") or "")]
        names = {r.get("request") for r in rows if r.get("request")}
        rows += [r for r in jsonl.read_strict(self.file) if r.get("request") in names and role not in (r.get("label") or "")]
        done = sum(fold(rows)[0].values())
        return done + sum(a for tok, (_w, a) in self.reserved.items() if role in self.labels.get(tok, "") and tok not in names)

    def _short(self, vendor: str, amount: float, label: str = "") -> str | None:
        """Why `amount` more of `vendor` does not fit, or None. Called under the lock."""
        for role, lim in self.role_limits.items():
            if role in label:
                held = self._role_spend(role)
                if held + amount > lim:
                    return (f"the budget of ${lim:.2f} on requests labelled `{role}` does not admit another request: "
                            f"held ${held:.2f}, this request's reservation ${amount:.2f}")
        peer = self._peer_spend()
        flight = {v: sum(a for (w, a) in self.reserved.values() if w == v) for v in VENDORS}
        held = {v: self.by_vendor.get(v, 0.0) + peer.get(v, 0.0) + flight.get(v, 0.0) for v in VENDORS}
        lim = self.limits.get(vendor)
        if lim is not None and held[vendor] + amount > lim:
            return (f"the {vendor} budget of ${lim:.2f} does not admit another request: spent ${self.by_vendor.get(vendor, 0.0) + peer[vendor]:.2f}, "
                    f"in flight ${flight[vendor]:.2f}, this request's reservation ${amount:.2f}")
        if self.total_limit is not None and sum(held.values()) + amount > self.total_limit:
            return (f"the budget of ${self.total_limit:.2f} over both vendors does not admit another request: spent "
                    f"${self.spent + sum(peer.values()):.2f}, in flight ${sum(flight.values()):.2f}, this request's reservation ${amount:.2f}")
        return None

    @contextlib.contextmanager
    def _group(self):
        """The group's file lock, held across a check and the pending row it writes."""
        if self.group_lock is None:
            yield
            return
        self.group_lock.parent.mkdir(parents=True, exist_ok=True)
        with open(self.group_lock, "a") as fh:
            fcntl.flock(fh, fcntl.LOCK_EX)
            try:
                yield
            finally:
                fcntl.flock(fh, fcntl.LOCK_UN)

    def stops(self) -> list[dict]:
        """The run's stops no acknowledgement confirms, read from its usage file now."""
        with run_lock(self.file):
            return open_stops(jsonl.read_strict(self.file))

    def _reserve(self, vendor: str, model: str, amount: float, label: str, fields: dict | None = None) -> str:
        deadline = time.monotonic() + self.max_wait
        with self.lock:
            while True:
                with self._group(), run_lock(self.file):
                    stopped = open_stops(jsonl.read_strict(self.file))
                    if stopped:                              # the send gate: no request of any role while a stop stands
                        raise RunStopped(_stopped_why(stopped))
                    why = self._short(vendor, amount, label)
                    if why is None:
                        token = uuid.uuid4().hex
                        jsonl.append_atomic(self.file, {**(fields or {}), "request": token, "state": "pending", "label": label,
                                                        "vendor": vendor, "model": model, "reserved_usd": amount})
                        self.reserved[token] = (vendor, amount)
                        self.labels[token] = label
                        return token
                left = deadline - time.monotonic()
                if not self.reserved or left <= 0:
                    raise BudgetPaused(why)
                self.lock.wait(timeout=min(left, 30.0))      # a settlement in flight may free room

    def reserve_bound(self, model: str, request_bytes: int, max_output_tokens: int, label: str = "") -> str:
        """Reserve an OpenAI call at its bound (`bound`) and record it as pending; raises `BudgetPaused`
        when it does not fit, `RunStopped` while a stop stands."""
        return self._reserve("openai", model, self.bound(model, request_bytes, max_output_tokens), label)

    #: the same reservation under its earlier name: the second argument is the request's bytes
    reserve = reserve_bound

    def reserve_body(self, model: str, body_bytes: int, max_output_tokens: int, label: str = "",
                     fields: dict | None = None) -> str:
        """Reserve an OpenAI call at its body bound (`body_bound`) and record it as pending, the pending
        row carrying `fields` (the request body's digest); raises `BudgetPaused` when it does not fit,
        `RunStopped` while a stop stands."""
        return self._reserve("openai", model, self.body_bound(model, body_bytes, max_output_tokens), label, fields)

    def reserve_session(self, model: str, cap_usd: float | None, label: str = "") -> str:
        """Reserve a Claude session at its own cap (zero when uncapped) and record it as pending; raises
        `BudgetPaused` when it does not fit. A limit on Claude's spend needs a capped session."""
        if cap_usd is None and (self.limits["anthropic"] is not None or self.total_limit is not None):
            raise BudgetPaused("a limit on Claude's spend needs a capped session: an uncapped session cannot be reserved")
        return self._reserve("anthropic", model, float(cap_usd or 0.0), label)

    def start(self, token: str, row: dict) -> None:
        """The reserved request's transport is about to start: the gate is read again, under the
        budget's lock and the run's lock. While a stop stands the request is refused: settled at zero
        (`row`, with `not_started` naming the stop: it never started) and `RunStopped` is raised.
        Otherwise it is started, and a stop written later leaves it to be settled by what is known of it."""
        with self.lock, run_lock(self.file):
            stopped = open_stops(jsonl.read_strict(self.file))
            if not stopped:
                return
            self._settle_locked(token, {**row, "cost_usd": 0.0, "not_started": f"stop `{stopped[0]['stop']}`"}, None)
        raise RunStopped(_stopped_why(stopped))

    def settle(self, token: str | None, row: dict, stop: dict | None = None, reconciled: dict | None = None) -> None:
        """Record the request's actual cost (zero for a request known not to have been executed), then
        release its reservation and count the cost, replacing an `unknown` state. A request already
        settled is not settled again. The check, the durable row and the count are one step under
        the budget's lock, so two settlements of one request count it once. `stop` (a `stop_row`) is
        the stop this settlement causes, written in the same hold of the run's lock.

        With `reconciled` (the operator's record of what became of the request, `executed` true or
        false), the cost is the operator's for a request whose outcome is not known: it must be
        unresolved in the usage file now (pending with no later row, or unknown) and not in flight in
        this process, its cost a non-negative number, zero when it was not executed, and a request
        whose answer a stop names (it ran) is never reconciled as not executed; otherwise
        `ReconcileRefused`, with nothing written. The record may say where the cost comes from
        (`cost_source`, one of `COST_SOURCES`), what it rests on (`basis`, one of `BASES`) and what the
        provider actually charged (`actual_charge`: a non-negative number or `"unknown"`). A cost from
        the `reservation` is the request's reservation, for an executed request only: the row's cost,
        when given, must be it, and when absent it is filled in; it stays counted as spent, as
        conservative spend (`spend_summary`). The row carries the record, and its three fields at its
        top. A reconciled cost above the request's reservation also writes a `bound_violated` stop
        (unless `stop` is given), in the same hold."""
        with self.lock, run_lock(self.file):
            if reconciled is not None:
                stop, row = self._reconcile_locked(token, row, stop, reconciled)
            self._settle_locked(token, row, stop)

    def settle_conservative(self, token: str, row: dict, why: str, stop: dict | None = None) -> float:
        """Settle a request whose answer came back but whose charge the price table cannot give (a
        service tier other than the one priced, or none reported, no usage, counts that cannot be
        priced, no price for the model) at its reservation: `cost_source: reservation`,
        `actual_charge: "unknown"`, `why` saying what was missing. Never at zero: the reservation stays
        counted as spent. `stop`, the stop it causes, is written in the same hold of the run's lock.
        Returns the amount settled. A request with no reservation known (neither in flight here nor
        unresolved in the usage file) is refused with `ValueError`, nothing written."""
        with self.lock, run_lock(self.file):
            if token in self.reserved:
                amount = self.reserved[token][1]
            elif token in self.unresolved:
                amount = self.unresolved[token]
            else:
                _spent, unresolved, settled, vendors = fold(jsonl.read_strict(self.file))
                if token in settled:
                    self._settle_locked(token, row, stop)       # settled already: only the stop is written
                    return 0.0
                if token not in unresolved:
                    raise ValueError(f"request {token} has no reservation in this budget or the run's usage file")
                amount = unresolved[token]
                self.unresolved[token], self.unresolved_vendor[token] = amount, vendors[token]
                self.by_vendor[vendors[token]] = self.by_vendor.get(vendors[token], 0.0) + amount
            self._settle_locked(token, {**row, "cost_usd": float(amount), "cost_source": "reservation", "actual_charge": "unknown",
                                        "unpriced": why}, stop)
            return float(amount)

    def _reconcile_locked(self, token: str | None, row: dict, stop: dict | None, reconciled: dict) -> tuple[dict | None, dict]:
        """`settle`'s checks of a reconciled cost, with the budget's lock and the run's lock held; the
        stop to write with it, and the row to write."""
        cost = row.get("cost_usd")
        if not isinstance(reconciled, dict) or not isinstance(reconciled.get("executed"), bool):
            raise ReconcileRefused("the reconciliation is a record saying whether the request was `executed` (true or false)")
        source, basis, charge = reconciled.get("cost_source"), reconciled.get("basis"), reconciled.get("actual_charge", "unknown")
        if "cost_source" in reconciled and source not in COST_SOURCES:
            raise ReconcileRefused(f"`cost_source` is one of {', '.join(COST_SOURCES)}, not {source!r}")
        if "basis" in reconciled and basis not in BASES:
            raise ReconcileRefused(f"`basis` is one of {', '.join(BASES)}, not {basis!r}")
        if charge != "unknown" and not _money(charge):
            raise ReconcileRefused(f"`actual_charge` is a non-negative number or \"unknown\", not {charge!r}")
        if source == "reservation" and not reconciled["executed"]:
            raise ReconcileRefused("a request not executed is settled at zero, never at its reservation")
        if not (source == "reservation" and cost is None) and not _money(cost):
            raise ReconcileRefused(f"a reconciled cost is a non-negative number, not {cost!r}")
        if not reconciled["executed"] and cost != 0:
            raise ReconcileRefused(f"a request not executed costs nothing, not ${cost}")
        if token is None or token in self.reserved:
            raise ReconcileRefused(f"request {token} is in flight in this process or unnamed: nothing to reconcile")
        rows = jsonl.read_strict(self.file)
        _spent, unresolved, settled, vendors = fold(rows)
        if token in settled or token not in unresolved:
            raise ReconcileRefused(f"request {token} is " + ("already settled" if token in settled else "not in the run's usage file")
                                   + ": only a request whose outcome is not known is reconciled")
        if not reconciled["executed"] and any(x.get("request") == token and x.get("response") for x in gate_rows(rows)[0].values()):
            raise ReconcileRefused(f"request {token}: a stop names its kept answer: it ran, and is reconciled as executed")
        if source == "reservation":
            if cost is not None and abs(float(cost) - unresolved[token]) > 1e-9:
                raise ReconcileRefused(f"request {token}: a cost from the reservation is its reservation ${unresolved[token]:.6f}, "
                                       f"not ${float(cost):.6f}")
            cost = unresolved[token]
        if token not in self.unresolved:                 # written by another process since this budget was read
            self.unresolved[token], self.unresolved_vendor[token] = unresolved[token], vendors[token]
            self.by_vendor[vendors[token]] = self.by_vendor.get(vendors[token], 0.0) + unresolved[token]
        if stop is None and float(cost) > unresolved[token] + 1e-12:
            stop = stop_row("bound_violated", f"request {token}: reconciled cost ${float(cost):.6f} is above its reservation "
                            f"${unresolved[token]:.6f}", request=token)
        return stop, reconciled_row({**row, "cost_usd": float(cost)}, reconciled)

    def _settle_locked(self, token: str | None, row: dict, stop: dict | None) -> None:
        """`settle`'s step, with the budget's lock and the run's lock held. A row settled at the
        reservation carries that amount, never a missing cost read as zero."""
        if row.get("cost_source") == "reservation" and not _money(row.get("cost_usd")):
            raise ValueError(f"request {token}: a settlement at the reservation names its amount, not {row.get('cost_usd')!r}")
        vendor = row.get("vendor") or "openai"
        if token is not None and token in self.settled:
            if stop is not None:
                jsonl.append_atomic(self.file, stop)
            return
        jsonl.append_atomic(self.file, {**row, "state": "settled", **({"request": token} if token else {})})
        if stop is not None:
            jsonl.append_atomic(self.file, stop)
        if token is not None:
            self.reserved.pop(token, None)
            self.labels.pop(token, None)
            if token in self.unresolved:
                v = self.unresolved_vendor.pop(token, vendor)
                self.by_vendor[v] = self.by_vendor.get(v, 0.0) - self.unresolved.pop(token)
            self.settled.add(token)
        self.by_vendor[vendor] = self.by_vendor.get(vendor, 0.0) + float(row.get("cost_usd") or 0)
        self.lock.notify_all()

    def unknown(self, token: str, row: dict, stop: dict | None = None) -> None:
        """Record that the request may have run and its cost was lost: it stays spent at its
        reservation until a settlement of the same request replaces it. Like `settle`, one step under
        the budget's lock; `stop` (a `stop_row`) is the stop it causes, written in the same hold of the
        run's lock, even when the request was already recorded."""
        with self.lock, run_lock(self.file):
            if token in self.settled or token in self.unresolved:
                if stop is not None:
                    jsonl.append_atomic(self.file, stop)
                return
            vendor, worst = self.reserved.get(token, (row.get("vendor") or "openai", float(row.get("reserved_usd") or 0.0)))
            jsonl.append_atomic(self.file, {**row, "state": "unknown", "request": token, "reserved_usd": worst, "cost_usd": None})
            if stop is not None:
                jsonl.append_atomic(self.file, stop)
            self.reserved.pop(token, None)
            self.labels.pop(token, None)
            self.unresolved[token], self.unresolved_vendor[token] = worst, vendor
            self.by_vendor[vendor] = self.by_vendor.get(vendor, 0.0) + worst
            self.lock.notify_all()


def _count(x) -> bool:
    """A token count that can be priced: a non-negative integer, never a bool."""
    return isinstance(x, int) and not isinstance(x, bool) and x >= 0


#: The fields of an operator's reconcile record that its settled row carries at its top.
RECONCILED_FIELDS = ("cost_source", "basis", "actual_charge")


def reconciled_row(row: dict, reconciled: dict) -> dict:
    """The settled row of a reconciled request: `row` carrying the operator's record (`reconciled`) and
    the record's cost fields (`RECONCILED_FIELDS`) at its top."""
    return {**row, "reconciled": reconciled, **{k: reconciled[k] for k in RECONCILED_FIELDS if k in reconciled}}


def _money(x) -> bool:
    """An amount in USD: a finite non-negative number, never a bool."""
    return isinstance(x, (int, float)) and not isinstance(x, bool) and 0 <= x < float("inf")


def spend_summary(rows: list[dict]) -> dict:
    """The spend of a run's usage rows by vendor, in three parts that add up to what `fold` counts:
    `verified` (settled at a known cost), `conservative` (settled at the reservation because the
    charge is not known, `cost_source: reservation`: still spent, and kept apart so that it is never
    read as a charge the provider confirmed) and `unresolved` (pending or unknown, at the
    reservation); with the number of conservative and unresolved requests. A request counts by its
    first settled row, as in `fold`."""
    spent, unresolved, _settled, vendors = fold(rows)
    conservative = {v: 0.0 for v in VENDORS}
    seen: set[str] = set()
    n = 0
    for r in rows:
        req = r.get("request")
        if r.get("state") != "settled" or not req or req in seen:
            continue
        seen.add(req)
        if r.get("cost_source") == "reservation":
            v = r.get("vendor") or "openai"
            conservative[v] = conservative.get(v, 0.0) + float(r.get("cost_usd") or 0)
            n += 1
    open_ = {v: 0.0 for v in VENDORS}
    for q, amount in unresolved.items():
        open_[vendors[q]] = open_.get(vendors[q], 0.0) + amount
    verified = {v: spent.get(v, 0.0) - conservative.get(v, 0.0) - open_.get(v, 0.0) for v in spent}
    return {"verified": verified, "conservative": conservative, "unresolved": open_, "conservative_requests": n,
            "unresolved_requests": len(unresolved)}


def price_table(path=None) -> dict:
    """The operator's price table at `path` (a run's `model_prices`; None: `DEFAULT_PRICES`): its rows by
    model name, the notes (keys beginning `_`) left out; empty when the file does not exist."""
    f = Path(path or DEFAULT_PRICES)
    return {k: v for k, v in json.loads(f.read_text(encoding="utf-8")).items() if not k.startswith("_")} if f.exists() else {}


_BUDGETS: dict[str, Budget] = {}
_REGISTRY_LOCK = threading.Lock()


def for_run(opts, run_dir: Path) -> Budget:
    """The one budget of a run, shared by every worker."""
    with _REGISTRY_LOCK:
        b = _BUDGETS.get(opts.run_id)
        if b is None:
            prices = price_table(opts.model_prices)
            peers = tuple(paths.run_dir(r) / "usage.jsonl" for r in (opts.budget_peers or []) if r != opts.run_id)
            group = sorted(set(opts.budget_peers or []) | {opts.run_id}) if opts.budget_peers else None
            lock = paths.RESULTS / f".budget-{hashlib.sha256(json.dumps(group).encode()).hexdigest()[:16]}.lock" if group else None
            b = Budget(run_dir / "usage.jsonl", opts.openai_budget_usd, prices, claude_limit_usd=opts.claude_budget_usd,
                       total_limit_usd=opts.total_budget_usd, peers=peers, max_wait=float(opts.session_timeout or 0),
                       group_lock=lock, role_limits={ROLE_AGGREGATE: getattr(opts, "aggregate_verifier_budget_usd", None),
                                                     ROLE_BEHAVIOUR_REVIEW: getattr(opts, "behaviour_review_budget_usd", None)})
            _BUDGETS[opts.run_id] = b
        return b


def in_flight(run_id: str) -> set[str]:
    """The requests of run `run_id` reserved in this process and not yet settled or recorded unknown."""
    with _REGISTRY_LOCK:
        b = _BUDGETS.get(run_id)
    return set(list(b.reserved)) if b is not None else set()


def spent_limits(usage_file: Path, opts) -> list[str]:
    """The run's limits (`opts`: the vendors', the total, the aggregate verifier's and the behaviour
    reviewer's) its recorded spend has reached, unknown requests at their reservation: each admits no
    further request until the operator raises it."""
    b = Budget(Path(usage_file), opts.openai_budget_usd, {}, claude_limit_usd=opts.claude_budget_usd, total_limit_usd=opts.total_budget_usd,
               role_limits={ROLE_AGGREGATE: getattr(opts, "aggregate_verifier_budget_usd", None),
                            ROLE_BEHAVIOUR_REVIEW: getattr(opts, "behaviour_review_budget_usd", None)})
    spent = {v: b.by_vendor.get(v, 0.0) for v in VENDORS}
    cons = spend_summary(jsonl.read_strict(Path(usage_file)))["conservative"]
    limits = [(f"the {v} limit", lim, spent[v], cons.get(v, 0.0)) for v, lim in b.limits.items()] \
        + [("the total limit", opts.total_budget_usd, sum(spent.values()), sum(cons.values()))] \
        + [(f"the limit on `{r}`", lim, b._role_spend(r), 0.0) for r, lim in b.role_limits.items()]
    return [f"{name} of ${lim:.2f} is spent (${x:.2f}" + (f", of which ${c:.2f} settled at reservations whose charge is unknown" if c > 0 else "")
            + ")" for name, lim, x, c in limits if lim is not None and x >= lim]


def usage_row(label: str, vendor: str, model: str, effort, usage: dict, cost_usd) -> dict:
    return {"label": label, "vendor": vendor, "model": model, "effort": effort,
            "input_tokens": usage.get("input_tokens"), "cached_input_tokens": (usage.get("input_tokens_details") or {}).get("cached_tokens")
            if vendor == "openai" else usage.get("cache_read_input_tokens"),
            "output_tokens": usage.get("output_tokens"),
            "reasoning_tokens": (usage.get("output_tokens_details") or {}).get("reasoning_tokens") if vendor == "openai" else None,
            "cost_usd": cost_usd}
