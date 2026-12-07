#!/usr/bin/env bash
# Resume the demo45B run from the checkout that started it (on its run branch runs/<run id>), only when its last
# exit allows it (see the repository's README).
# Run from pipeline/traffic-spec-agent:  RUN_ID=<run id> LAUNCHES=<n> bash launch/demo45B/resume.sh
# LAUNCHES (default 40) bounds this invocation's launches of the loop. Every other setting is the run's saved one:
# a budget, a model, the stage or the laws given here is refused, since the run's limits are hard. The stage is
# the run's active stage (generation, review or labels, from its stage record); the reviewer and the label dataset
# the launcher's handover needs are this line's own (s, and the branch's demo-none-train), set here as launch.sh
# sets them. WORKERS may be lowered, only on the requester's word. The account and the exit status: see
# launch/demo45B/detach.sh.
set -euo pipefail
RUN_ID=${RUN_ID:?set RUN_ID to the run id}
if [ -n "${WORKERS+x}" ]; then
  PYTHON=${PYTHON:-python3}
  "$PYTHON" - "$RUN_ID" "$WORKERS" <<'PY' || { echo "refusing: WORKERS may only be lowered from the saved value" >&2; exit 2; }
import json, sys
from pathlib import Path
try:
    saved = int(json.loads((Path('results') / sys.argv[1] / 'options.json').read_text())['workers'])
    requested = int(sys.argv[2])
except (OSError, ValueError, KeyError, TypeError):
    raise SystemExit(1)
if requested < 1 or requested > saved:
    raise SystemExit(1)
PY
fi
for v in CLAUDE_BUDGET OPENAI_BUDGET TOTAL_BUDGET SESSION_CAP REPAIR_CAP JUDGE_CAP VERIFIER_CAP LAWS ONTOLOGY READING \
         MODEL REVIEWER_MODEL VERIFIER_MODEL PLAN_EFFORT CODE_EFFORT REVIEW_EFFORT JUDGE_EFFORT VERIFIER_EFFORT \
         ACQUISITION_PROFILE LABEL_DATASET LABEL_REPAIR_ATTEMPTS LABEL_REPAIR_BUDGET NEW_BASE KIND FROM TRANSITION \
         BEHAVIOUR_REVIEWER REVIEW_COVERAGE REVIEW_BUDGET REVIEW_REPAIR_ATTEMPTS REVIEW_PROPERTY_ATTEMPTS REVIEW_INFRA_ATTEMPTS \
         SCOPE PROMPTS_APPROVED COPY_FROM STAGE BASELINE_BRANCH; do
  [ -z "${!v+x}" ] || { echo "refusing: $v is set in this shell; a resume of this run keeps its saved settings (unset $v)" >&2; exit 2; }
done
# Nothing of the run may still run, or the resume would start a second flow beside it: its launcher (this
# checkout's scripts/run-generation.sh), its loop, or a session or any process a session started (working
# directory under the run's directory). Each is listed, and the resume waits for the operator's next try.
HERE=$(pwd -P); ME=$(id -u); ALIVE=
for d in /proc/[0-9]*; do
  [ "$(stat -c %u "$d" 2>/dev/null)" = "$ME" ] || continue
  cwd=$(readlink "$d/cwd" 2>/dev/null) || continue
  args=$(tr '\0' ' ' < "$d/cmdline" 2>/dev/null) || continue
  case "$cwd/" in "$HERE/results/$RUN_ID/"*) ALIVE+="  ${d#/proc/} $args"$'\n'; continue;; esac
  case "$args" in
    *"-m harness loop --run_id $RUN_ID "*) ALIVE+="  ${d#/proc/} $args"$'\n';;
    *"scripts/run-generation.sh "*) [ "$cwd" != "$HERE" ] || ALIVE+="  ${d#/proc/} $args"$'\n';;
  esac
done
if [ -n "$ALIVE" ]; then
  printf 'refusing: processes of %s still run (pid, command):\n%s' "$RUN_ID" "$ALIVE" >&2
  echo "wait until they have ended (a loop left alone finishes its iteration), then run this again" >&2
  exit 2
fi
STAGE=$(PYTHONDONTWRITEBYTECODE=1 "${PYTHON:-python3}" -c 'import sys; from pathlib import Path; from harness.store import stages
s = stages.active_stage(Path("results") / sys.argv[1]); print((s or {}).get("launch_kinds", [""])[0])' "$RUN_ID" 2>/dev/null) \
  || { echo "refusing: the stage record of results/$RUN_ID cannot be read" >&2; exit 2; }
case "$STAGE" in generation|review|labels) ;; *) echo "refusing: results/$RUN_ID has no active stage to resume (got '$STAGE')" >&2; exit 2;; esac
source launch/demo45B/detach.sh
export RUN_ID STAGE LAUNCHES=${LAUNCHES:-40} BASELINE_BRANCH=remote/demo45-B BEHAVIOUR_REVIEWER=s
export LABEL_DATASET="$(cd .. && pwd)/datasets/demo-none-train"
echo "resuming $RUN_ID in its active stage: STAGE=$STAGE"
start_detached resume "resume-$RUN_ID-$(date +%m%d-%H%M)"
