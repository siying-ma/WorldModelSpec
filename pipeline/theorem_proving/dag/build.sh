#!/usr/bin/env bash
# build.sh <git ref of a run> <out dir> — the run's library as AST JSON (one CONCEPT/RULE line each).
# Takes the run's own pipeline/traffic-spec-agent (with its own Core) from git, builds it apart from
# every checkout, and prints Concept.toJson / Rule.toJson for the generated registry (Index.lean).
set -euo pipefail
REF=$1; OUT=$2; HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(git -C "$HERE" rev-parse --show-toplevel)
mkdir -p "$OUT/src"
git -C "$REPO" archive "$REF" pipeline/traffic-spec-agent/library | tar -x -C "$OUT/src"
L="$OUT/src/pipeline/traffic-spec-agent/library"
cp "$HERE/GraphDump.lean" "$L/"
grep -q graphdump "$L/lakefile.lean" || printf '\nlean_exe «graphdump» where\n  root := `GraphDump\n' >> "$L/lakefile.lean"
git -C "$REPO" rev-parse "$REF" > "$OUT/ref.txt"; echo "$REF" >> "$OUT/ref.txt"
(cd "$L" && nice lake build graphdump > "$OUT/build.log" 2>&1)
(cd "$L" && ./.lake/build/bin/graphdump) > "$OUT/dump.tsv"
echo "dump: $(grep -c ^CONCEPT "$OUT/dump.tsv") concepts, $(grep -c ^RULE "$OUT/dump.tsv") rules"
