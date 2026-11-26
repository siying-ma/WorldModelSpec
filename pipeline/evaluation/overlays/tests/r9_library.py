"""The overlays' pinned target ontology (r9, 162298b4) as a test library, read from the repository's
history: the two splits' atom ids and the class contracts, the only files the overlays and the dataset
builder read from a library. The overlays stay pinned to r9 while main moves on; their tests run
against the ontology they are pinned to, and are skipped where the history does not hold it.
"""
import subprocess
import tempfile
import unittest
from pathlib import Path

REV = "162298b436127350c68fa203c1e4c46ab802bfc3"
FILES = ("pipeline/traffic-spec-agent/library/splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean",
         "pipeline/traffic-spec-agent/library/splits/train/TrafficSpec/Core/Vocab/Ontology/Ids.lean",
         "pipeline/traffic-spec-agent/ontology/ATOMS.md")
_ROOT = Path(__file__).resolve().parents[4]
_tmp: tempfile.TemporaryDirectory | None = None


def library() -> Path:
    """The r9 test library (`<tmp>/pipeline/traffic-spec-agent/library`), written once per process;
    `unittest.SkipTest` when the repository's history lacks r9."""
    global _tmp
    if _tmp is None:
        tmp = tempfile.TemporaryDirectory()
        for f in FILES:
            p = subprocess.run(["git", "-C", str(_ROOT), "show", f"{REV}:{f}"], capture_output=True)
            if p.returncode != 0:
                tmp.cleanup()
                raise unittest.SkipTest(f"the repository's history does not hold {REV[:8]}:{f}")
            (Path(tmp.name) / f).parent.mkdir(parents=True, exist_ok=True)
            (Path(tmp.name) / f).write_bytes(p.stdout)
        _tmp = tmp
    return Path(_tmp.name) / "pipeline/traffic-spec-agent/library"
