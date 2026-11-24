"""The OpenAI Responses API, for the second vendor's sessions. `run_openai` is one call for a
session that uses no tool (a reader or a judge); `request` is one call of a reviewer's tool
session, which `session.run_tools` drives request by request.

`run_openai`: one call per session, for the sessions that use no tool: the readers and the
judges. The prompt goes in as the input, the answer comes back as text, and the
record written beside the Claude session records has the same shape (`type: "result"`, `result`,
`num_turns`, `duration_ms`, `usage`) so the phases read both alike. The key is `OPENAI_API_KEY`
in the harness's own environment; every Claude session is launched without it.

Every call carries an output-token limit (reasoning tokens count against it); an answer cut off by
it comes back as it is, and the caller reads it as a malformed answer. An answer of exhausted quota
raises `BudgetPaused`: the run pauses rather than retrying. The return code says what is known of the
request:
- `BAD_REQUEST`: the API rejected the request itself (400, 404, 422); the caller never sends the same
  request again;
- 1: refused before it was executed (401, 403, 429, a refused connection, an unresolvable host, no
  key): it cost nothing;
- `LOST`: it may have been executed and its answer was lost (a timeout after sending, a dropped
  connection, 408, a 5xx, an unreadable response): the caller keeps its reservation as spent.
The client never retries: the session's relaunch is the one retry. The cost is computed by the
caller from the operator's price table. The model a response reports is passed on as it came, None
when it reports none: it is never filled in with the name requested. `call_digest` and
`request_digest` identify the effective request sent, so a rejected one is recognized if it is about
to be sent again.

A call sent once (`session.call_once`) goes through a transport of its own, over plain HTTP, so that
what is known of it survives an answer cut off in transit:
- `call_body` is the one canonical request body, with `service_tier: "default"` (the one tier the price
  table prices); `body_bytes` its exact bytes, and the bytes sent;
- `count_body` is that body less the fields the token-counting endpoint does not take (the output cap,
  storage, the service tier, the extra outputs); `count_input_tokens` posts it to
  `POST /v1/responses/input_tokens` and returns the count, or raises `CountFailed`;
- `send_call` posts the body's bytes to `POST /v1/responses`. On the success and on the error branch
  alike it writes to the call's stream the HTTP status and the `x-request-id` header as soon as they
  are received, before the body is read, then the body as far as it was read: a read cut off
  (`IncompleteRead`, a reset, a timeout) keeps its partial bytes. A body cut off after a success
  status is a request executed whose answer was lost (`LOST`).
"""
from __future__ import annotations

import hashlib
import http.client
import json
import os
import socket
import time
import urllib.error
import urllib.request
from pathlib import Path
from typing import Optional

#: The return code of a request the API rejected as such: the input is wrong, a retry would fail alike.
BAD_REQUEST = 2
#: The return code of a request that may have been executed and whose answer was lost.
LOST = 3
DETERMINISTIC = (400, 404, 422)

#: Our effort words (`claude --effort`) to the Responses API's reasoning effort.
EFFORT = {"low": "low", "medium": "medium", "high": "high", "xhigh": "high", "max": "high"}


def available() -> bool:
    return bool(os.environ.get("OPENAI_API_KEY"))


def _refused(e: BaseException) -> bool:
    """Whether a connection error happened before anything was sent: the connection was refused or
    the host did not resolve."""
    seen = set()
    while e is not None and id(e) not in seen:
        seen.add(id(e))
        if isinstance(e, ConnectionRefusedError) or type(e).__name__ == "gaierror":
            return True
        text = str(e)
        if "Connection refused" in text or "Name or service not known" in text or "nodename nor servname" in text:
            return True
        e = e.__cause__ or e.__context__
    return False


def _code(e: BaseException) -> int:
    """What an API exception says of the request: `BAD_REQUEST`, 1 (not executed) or `LOST`."""
    kinds = {c.__name__ for c in type(e).__mro__}
    status = getattr(e, "status_code", None)
    if status in DETERMINISTIC:
        return BAD_REQUEST
    if "APITimeoutError" in kinds:
        return LOST
    if "APIConnectionError" in kinds:
        return 1 if _refused(e) else LOST
    if status is None or status == 408 or status >= 500:
        return LOST
    return 1


def _digest(payload: dict) -> str:
    import hashlib
    return hashlib.sha256(json.dumps(payload, sort_keys=True, ensure_ascii=False, default=str).encode()).hexdigest()


def call_digest(prompt: str, *, model: str, effort: Optional[str], max_output_tokens: Optional[int]) -> str:
    """The identity of a tool-less call as `run_openai` sends it (no secret enters it)."""
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    return _digest({"kind": "call", "model": name, "input": prompt, "format": "json_object",
                    "effort": EFFORT.get(effort, "high") if effort else None, "max_output_tokens": max_output_tokens})


def request_digest(items: list, *, model: str, tools: list[dict], tool_choice, effort: Optional[str],
                   max_output_tokens: Optional[int]) -> str:
    """The identity of one tool-session request as `request` sends it: the conversation, the model,
    the tools and their schema, the tool choice, the effort and the output cap."""
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    return _digest({"kind": "request", "model": name, "input": items, "tools": tools, "tool_choice": tool_choice,
                    "effort": EFFORT.get(effort, "high") if effort else None, "max_output_tokens": max_output_tokens})


def last_error(stream_path: Path) -> Optional[str]:
    """The error a tool-less call recorded in its stream, if any."""
    try:
        for line in reversed(stream_path.read_text(encoding="utf-8").splitlines()):
            d = json.loads(line)
            if d.get("type") == "error":
                return str(d.get("error"))[:300]
    except (OSError, json.JSONDecodeError):
        pass
    return None


def run_openai(prompt: str, *, model: str, stream_path: Path, effort: Optional[str],
               timeout_seconds: Optional[float], max_output_tokens: Optional[int] = None) -> tuple[int, Optional[dict], bool]:
    """Run one tool-less session. Returns `(returncode, result_line, timed_out)` as `run_claude`
    does: code 0 with a result on an answer; no result when the API refused or failed, or the call
    timed out (a session that never ran), with the code saying what is known of the request
    (`BAD_REQUEST`, 1 or `LOST`)."""
    stream_path.parent.mkdir(parents=True, exist_ok=True)
    if not available():
        stream_path.write_text(json.dumps({"type": "error", "error": "OPENAI_API_KEY is not set"}) + "\n", encoding="utf-8")
        print("[info] OpenAI session not launched: OPENAI_API_KEY is not set")
        return 1, None, False
    from openai import OpenAI, APIError, APITimeoutError, RateLimitError
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    print(f"[info] Launching OpenAI {name}: out={stream_path.parent}")
    t0 = time.time()
    try:
        client = OpenAI(timeout=timeout_seconds or 900.0, max_retries=0)
        # every tool-less session answers one JSON object: JSON mode makes the answer parse
        kwargs = {"model": name, "input": prompt, "store": False, "text": {"format": {"type": "json_object"}}}
        if effort:
            kwargs["reasoning"] = {"effort": EFFORT.get(effort, "high")}
        if max_output_tokens:
            kwargs["max_output_tokens"] = int(max_output_tokens)
        resp = client.responses.create(**kwargs)
    except APITimeoutError as e:
        stream_path.write_text(json.dumps({"type": "error", "error": f"timeout: {sanitized(e)}"}) + "\n", encoding="utf-8")
        print(f"[warn] OpenAI {name} timed out")
        return LOST, None, True
    except (RateLimitError, APIError) as e:
        if "insufficient_quota" in str(e):
            from ..store.budget import BudgetPaused
            stream_path.write_text(json.dumps({"type": "error", "error": sanitized(e)}) + "\n", encoding="utf-8")
            raise BudgetPaused(f"the OpenAI account's quota is exhausted: {str(e)[:200]}")
        stream_path.write_text(json.dumps({"type": "error", "error": sanitized(e)}) + "\n", encoding="utf-8")
        print(f"[info] OpenAI {name} refused: {sanitized(e)}")
        return _code(e), None, False
    text = getattr(resp, "output_text", "") or ""
    usage = resp.usage.model_dump() if getattr(resp, "usage", None) is not None else {}
    result = {"type": "result", "subtype": "success", "is_error": False, "result": text, "num_turns": 1,
              "duration_ms": int((time.time() - t0) * 1000), "total_cost_usd": None, "usage": usage,
              "vendor": "openai", "model": getattr(resp, "model", None), "response_id": getattr(resp, "id", None),
              "status": getattr(resp, "status", None), "incomplete_details": _plain(getattr(resp, "incomplete_details", None))}
    with open(stream_path, "w", encoding="utf-8") as out:
        out.write(json.dumps({"type": "request", "model": name, "effort": effort, "prompt_chars": len(prompt)}) + "\n")
        try:
            out.write(json.dumps({"type": "response", "response": resp.model_dump()}, default=str) + "\n")
        except Exception:                        # the record is informational; the result line below is what the harness reads
            pass
        out.write(json.dumps(result) + "\n")
    print(f"[info] OpenAI {name} answered in {result['duration_ms'] / 1000:.0f}s, {usage.get('total_tokens', '?')} tokens")
    return 0, result, False


def sanitized(e: BaseException) -> str:
    """An API error as it may be recorded: its type and the first 300 characters of its message,
    with anything shaped like a key masked."""
    import re
    return re.sub(r"(sk-|key-|Bearer\s+)[A-Za-z0-9_\-]{6,}", r"\1…", f"{type(e).__name__}: {str(e)}")[:300]


def request(items: list, *, model: str, tools: list[dict], tool_choice, effort: Optional[str],
            timeout_seconds: float, max_output_tokens: Optional[int] = None) -> tuple[int, Optional[dict], bool]:
    """One request of a tool session: the conversation so far (`items`), the harness's function
    tools, one call at a time. Returns `(code, response, timed_out)`: code 0 with the response as
    a plain dict (`output`, `usage`, `status`, `id`) on an answer; code `BAD_REQUEST`, 1 or `LOST`
    with `{"error": reason}` (sanitized) when the API rejected, refused or failed the request or it
    timed out. With `store: False` the reasoning items come back encrypted, to be sent
    back with the next request. Only function tools are admitted: a reviewer reaches nothing but
    the harness's checks."""
    if any(t.get("type") != "function" for t in tools):
        raise ValueError("a tool session admits only the harness's function tools")
    if not available():
        return 1, None, False
    from openai import OpenAI, APIError, APITimeoutError, RateLimitError
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    kwargs = {"model": name, "input": items, "store": False, "tools": tools, "tool_choice": tool_choice,
              "parallel_tool_calls": False, "include": ["reasoning.encrypted_content"]}
    if effort:
        kwargs["reasoning"] = {"effort": EFFORT.get(effort, "high")}
    if max_output_tokens:
        kwargs["max_output_tokens"] = int(max_output_tokens)
    try:
        resp = OpenAI(timeout=max(1.0, timeout_seconds), max_retries=0).responses.create(**kwargs)
    except APITimeoutError as e:
        return LOST, {"error": sanitized(e)}, True
    except (RateLimitError, APIError) as e:
        if "insufficient_quota" in str(e):
            from ..store.budget import BudgetPaused
            raise BudgetPaused(f"the OpenAI account's quota is exhausted: {str(e)[:200]}")
        print(f"[info] OpenAI {name} refused: {sanitized(e)}")
        return _code(e), {"error": sanitized(e)}, False
    output = [o.model_dump(exclude_none=True) for o in (resp.output or [])]     # sent back as they came, no null fields
    usage = resp.usage.model_dump() if getattr(resp, "usage", None) is not None else {}
    return 0, {"id": getattr(resp, "id", None), "status": getattr(resp, "status", None), "output": output, "usage": usage,
               "model": getattr(resp, "model", None)}, False


#: The one service tier a call sent once requests: the price table prices this tier only.
SERVICE_TIER = "default"
#: The fields of a request body that shape no input and that the token-counting endpoint does not
#: take: the output cap, storage, the service tier, the extra outputs and streaming.
COUNT_DROPPED = ("max_output_tokens", "store", "service_tier", "include", "stream")
#: Where the Responses API is reached when the environment names no other base (`OPENAI_BASE_URL`).
API_BASE = "https://api.openai.com/v1"


class CountFailed(RuntimeError):
    """The input tokens of a request could not be counted (no key, a refusal, an error, a timeout, an
    answer that is not a count): nothing was sent for an answer."""


def call_body(prompt: str, *, model: str, effort: Optional[str], max_output_tokens: Optional[int]) -> dict:
    """The one canonical body of a tool-less call sent once: the model, the prompt as its input, no
    storage, one JSON object as the answer's format, the reasoning effort, the output cap and the
    service tier `SERVICE_TIER`."""
    name = model.split(":", 1)[1] if model.startswith("openai:") else model
    body = {"model": name, "input": prompt, "store": False, "text": {"format": {"type": "json_object"}}, "service_tier": SERVICE_TIER}
    if effort:
        body["reasoning"] = {"effort": EFFORT.get(effort, "high")}
    if max_output_tokens:
        body["max_output_tokens"] = int(max_output_tokens)
    return body


def count_body(body: dict) -> dict:
    """The body the token-counting endpoint is given for `body`: the same body less `COUNT_DROPPED`."""
    return {k: v for k, v in body.items() if k not in COUNT_DROPPED}


def body_bytes(body: dict) -> bytes:
    """A body's exact bytes, as they are hashed and sent: canonical JSON (sorted keys, no spaces) in UTF-8."""
    return json.dumps(body, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode("utf-8")


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _urlopen(req, timeout):
    """The one place a request leaves this process: the tests replace it."""
    return urllib.request.urlopen(req, timeout=timeout)


def _request(path: str, data: bytes) -> urllib.request.Request:
    base = (os.environ.get("OPENAI_BASE_URL") or API_BASE).rstrip("/")
    headers = {"Authorization": f"Bearer {os.environ.get('OPENAI_API_KEY', '')}", "Content-Type": "application/json"}
    for env, header in (("OPENAI_ORG_ID", "OpenAI-Organization"), ("OPENAI_PROJECT_ID", "OpenAI-Project")):
        if os.environ.get(env):
            headers[header] = os.environ[env]
    return urllib.request.Request(base + path, data=data, method="POST", headers=headers)


def _append(stream_path: Path, row: dict) -> None:
    """One line of a call's stream, flushed to disk before the next step."""
    with open(stream_path, "a", encoding="utf-8") as f:
        f.write(json.dumps(row, ensure_ascii=False, default=str) + "\n")
        f.flush()
        os.fsync(f.fileno())


def _timed_out(e: BaseException) -> bool:
    """Whether a transport error is a timeout, itself or by its cause (`URLError.reason` included)."""
    seen = set()
    while e is not None and id(e) not in seen:
        seen.add(id(e))
        if isinstance(e, (TimeoutError, socket.timeout)):
            return True
        reason = getattr(e, "reason", None)
        e = reason if isinstance(reason, BaseException) else (e.__cause__ or e.__context__)
    return False


def _read(r) -> tuple[bytes, Optional[str], bool]:
    """A response's body as far as it was read, why the read stopped short (None when whole), and
    whether it stopped on a timeout."""
    try:
        return r.read(), None, False
    except http.client.IncompleteRead as e:
        return bytes(e.partial or b""), sanitized(e), False
    except (OSError, http.client.HTTPException) as e:
        return b"", sanitized(e), _timed_out(e)
    finally:
        try:
            r.close()
        except Exception:                              # noqa: BLE001 (closing a broken connection may fail; the body is read)
            pass


def _status_code(status: int) -> int:
    """What an HTTP error status says of the request: `BAD_REQUEST`, 1 (not executed) or `LOST`."""
    if status in DETERMINISTIC:
        return BAD_REQUEST
    if status == 408 or status >= 500:
        return LOST
    return 1


def count_input_tokens(data: bytes, *, timeout_seconds: Optional[float]) -> dict:
    """Count the input tokens of the count body `data` (`count_body`'s bytes) with `POST
    /v1/responses/input_tokens`: `{"input_tokens", "http_status", "x_request_id"}`. Anything other
    than an answer `{"object": "response.input_tokens", "input_tokens": <a positive integer>}` raises
    `CountFailed`, its message sanitized."""
    if not available():
        raise CountFailed("OPENAI_API_KEY is not set")
    try:
        r = _urlopen(_request("/responses/input_tokens", data), timeout=timeout_seconds or 120.0)
    except urllib.error.HTTPError as e:
        raw, _cut, _t = _read(e)
        raise CountFailed(f"HTTP {e.code} (x-request-id {(e.headers or {}).get('x-request-id')}): "
                          f"{sanitized(RuntimeError(raw.decode('utf-8', 'replace')))}")
    except (OSError, http.client.HTTPException, ValueError) as e:
        raise CountFailed(sanitized(e))
    status, rid = getattr(r, "status", None), (r.headers or {}).get("x-request-id")
    raw, cut, _t = _read(r)
    if cut:
        raise CountFailed(f"the count's answer was cut off: {cut}")
    try:
        d = json.loads(raw)
    except (json.JSONDecodeError, UnicodeDecodeError):
        raise CountFailed(f"the count's answer is not JSON ({len(raw)} bytes)")
    n = d.get("input_tokens") if isinstance(d, dict) else None
    if status != 200 or not isinstance(d, dict) or d.get("object") != "response.input_tokens" \
            or not isinstance(n, int) or isinstance(n, bool) or n <= 0:
        raise CountFailed(f"the count's answer is not a count: status {status}, {str(d)[:200]}")
    return {"input_tokens": n, "http_status": status, "x_request_id": rid}


def output_text(d: dict) -> str:
    """The text of a response body: its message items' `output_text` parts, in order."""
    return "".join(c.get("text") or "" for o in (d.get("output") or []) if isinstance(o, dict) and o.get("type") == "message"
                   for c in (o.get("content") or []) if isinstance(c, dict) and c.get("type") == "output_text")


def send_call(data: bytes, *, stream_path: Path, timeout_seconds: Optional[float]) -> tuple[int, Optional[dict], bool]:
    """Send the body `data` (`body_bytes` of `call_body`) once to `POST /v1/responses`. Returns
    `(code, result, timed_out)` as `run_openai` does, the result also carrying the reported
    `service_tier`, the `http_status` and the `x_request_id`. The stream (`stream_path`) gets, in order
    and each flushed to disk: the request's size and digest; on a received status, the status and the
    `x-request-id` (before the body is read); the body as far as it was read (the whole response
    when it was read whole), with why the read stopped short; an error, or the result. A refusal, an error status or a body cut off
    writes an `error` line (`last_error`). An answer of exhausted quota raises `BudgetPaused`."""
    stream_path.parent.mkdir(parents=True, exist_ok=True)
    stream_path.write_text("", encoding="utf-8")
    _append(stream_path, {"type": "request", "bytes": len(data), "sha256": sha256(data)})
    if not available():
        _append(stream_path, {"type": "error", "error": "OPENAI_API_KEY is not set"})
        return 1, None, False
    t0 = time.time()
    error_branch = False
    try:
        r = _urlopen(_request("/responses", data), timeout=timeout_seconds or 900.0)
    except urllib.error.HTTPError as e:
        r, error_branch = e, True
    except (OSError, http.client.HTTPException, ValueError) as e:
        timed = _timed_out(e)
        refused = not timed and _refused(e)
        _append(stream_path, {"type": "error", "error": ("timeout: " if timed else "") + sanitized(e)})
        return (1 if refused else LOST), None, timed
    status = getattr(r, "code", None) if error_branch else getattr(r, "status", None)
    rid = (r.headers or {}).get("x-request-id") if getattr(r, "headers", None) is not None else None
    _append(stream_path, {"type": "http", "branch": "error" if error_branch else "success", "status": status, "x_request_id": rid})
    raw, cut, read_timeout = _read(r)
    _append(stream_path, {"type": "body", "status": status, "x_request_id": rid, "complete": cut is None, "bytes": len(raw),
                          "sha256": sha256(raw), "body": raw.decode("utf-8", "replace"), **({"cut": cut} if cut else {})})
    text = raw.decode("utf-8", "replace")
    if error_branch:
        why = f"HTTP {status} (x-request-id {rid}): {text[:300]}" + (f" [the body was cut off: {cut}]" if cut else "")
        _append(stream_path, {"type": "error", "error": sanitized(RuntimeError(why))})
        if "insufficient_quota" in text:
            from ..store.budget import BudgetPaused
            raise BudgetPaused(f"the OpenAI account's quota is exhausted: {text[:200]}")
        return _status_code(int(status or 500)), None, False
    if cut is not None:
        _append(stream_path, {"type": "error", "error": f"HTTP {status} (x-request-id {rid}): the answer was cut off after "
                                                        f"{len(raw)} bytes: {cut}"})
        return LOST, None, read_timeout
    try:
        d = json.loads(raw)
        if not isinstance(d, dict):
            raise ValueError("not an object")
    except (json.JSONDecodeError, UnicodeDecodeError, ValueError):
        _append(stream_path, {"type": "error", "error": f"HTTP {status} (x-request-id {rid}): the answer is not a JSON object"})
        return LOST, None, False
    usage = d.get("usage") if isinstance(d.get("usage"), dict) else {}
    result = {"type": "result", "subtype": "success", "is_error": False, "result": output_text(d), "num_turns": 1,
              "duration_ms": int((time.time() - t0) * 1000), "total_cost_usd": None, "usage": usage, "vendor": "openai",
              "model": d.get("model"), "response_id": d.get("id"), "status": d.get("status"),
              "incomplete_details": d.get("incomplete_details"), "service_tier": d.get("service_tier"), "http_status": status,
              "x_request_id": rid}
    _append(stream_path, result)
    return 0, result, False


def _plain(x):
    """A response field as plain data (a model object dumped), for the result record."""
    return x.model_dump() if hasattr(x, "model_dump") else x
