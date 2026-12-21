"""What each rule can decide under a recording's manifest, before any monitor run over the trace,
and the atoms the adapter would have to supply.

Reason: a law that must be unknown on a dataset should be known as such before hours of
monitoring.

The support is Core's own (`Manifest.support`): the monitor is run on a one-scene probe trace with
the recording's manifest, and each rule's report line gives its support (`supported`, `partial`,
`unsupported`) and the atoms it reads that the manifest declares absent. A probe scene holds no
road user, so nothing is evaluated; only the support depends on the manifest, and it is computed by
the same code the monitor uses on the real trace.
"""
from __future__ import annotations

import json
import subprocess
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable

PROBE_TRACE = {"scenes": [{"t": 0, "users": [], "structures": [], "devices": []}]}


@dataclass
class Support:
    rule: str
    support: str
    absent: list[str] = field(default_factory=list)


def rule_support(monitor: Path, manifest: Path, rules: Iterable[str] | None = None, timeout: float = 120) -> dict[str, Support]:
    """Each registered rule's support under `manifest` (all registered rules when `rules` is None)."""
    with tempfile.TemporaryDirectory() as t:
        probe = Path(t) / "probe.json"
        probe.write_text(json.dumps(PROBE_TRACE))
        cmd = [str(monitor), "--manifest", str(manifest), "--json"]
        if rules:
            cmd += ["--rules", ",".join(rules)]
        p = subprocess.run(cmd + [str(probe)], capture_output=True, text=True, timeout=timeout)
    if p.returncode != 0:
        raise RuntimeError(f"monitor failed on the probe trace: {p.stderr.strip()[-400:]}")
    out = {}
    for line in p.stdout.splitlines():
        if line.strip():
            d = json.loads(line)
            if d.get("kind") == "rule":
                out[d["rule"]] = Support(d["rule"], d["support"], list(d.get("absent", [])))
    return out

