#!/usr/bin/env bash
# Start the re-plan copy run of full221c-1208-2120: a new generation-stage run over the 260 training laws that copies
# every law of that run as its stage G0 left it, except the 89 laws listed below, which it plans again: the laws whose
# rules read the approach carrier or its direction without the lanes-first guard the ontology now requires (84), the
# laws whose gaps the operator decided (LVMC-11-40-080, LVMC-11-52-305-A, LVMC-11-52-130-A13, NRS-484B-270-1) and the
# law that failed (NRS-484B-300-1); the concept drv.position.halted_short_of_entrance_mark is planned again with them.
# At its first launch the run holds every copied record to today's gates (a record that fails joins the laws planned
# again). It ends at `awaiting_review`: no review or labels stage is entered here.
# It first brings in the source run's directory (untracked, from the branch runs/full221c-1208-2120 at the commit
# below), runs launch/full221/preflight.sh (nothing is spent unless every check passes), writes the run's subset files
# (scripts.subset_laws), then starts the launcher in the background and returns. The run's settings are written below
# and kept by every resume (launch/full221/resume.sh); none is taken from the shell except REVIEWER_MODEL and
# VERIFIER_MODEL, which an environment value overrides at this launch only. OpenAI is reached through the inference
# hub: a model named through it carries the `openai:` prefix (the default below, the source run's own models).
# Run from pipeline/traffic-spec-agent:  bash launch/full221r/launch.sh      (RUN_ID may be set; default full221r-<MMDD-HHMM>)
set -euo pipefail
export RUN_ID=${RUN_ID:-full221r-$(date +%m%d-%H%M)}
SOURCE_RUN=full221c-1208-2120
SOURCE_COMMIT=44161c57401ab6fb54d701f9feb42d3df93d5a1c  # runs/full221c-1208-2120: generation checkpoint, iteration 7 (awaiting_review)
CORPUS=laws/example/train/laws.jsonl                     # the 260 training laws
REPLAN="LVMC-11-12-070-A LVMC-11-12-070-B LVMC-11-16-040 LVMC-11-18-020 LVMC-11-20-040 LVMC-11-30-100 LVMC-11-40-080 \
LVMC-11-46-030 LVMC-11-52-040-A LVMC-11-52-060 LVMC-11-52-130-A1 LVMC-11-52-130-A10 LVMC-11-52-130-A11 \
LVMC-11-52-130-A12 LVMC-11-52-130-A13 LVMC-11-52-130-A14 LVMC-11-52-130-A15 LVMC-11-52-130-A16 LVMC-11-52-130-A2 \
LVMC-11-52-130-A4 LVMC-11-52-130-A5 LVMC-11-52-130-A6 LVMC-11-52-130-A7 LVMC-11-52-130-A8 LVMC-11-52-130-A9 \
LVMC-11-52-305-A LVMC-11-60-030-A2 LVMC-11-60-090 NRS-484A-450-2 NRS-484A-450-3 NRS-484B-227-1 NRS-484B-250-1 \
NRS-484B-250-2 NRS-484B-250-4 NRS-484B-253 NRS-484B-257-1 NRS-484B-257-2 NRS-484B-267-1b NRS-484B-267-1c \
NRS-484B-267-2f NRS-484B-270-1 NRS-484B-297-1 NRS-484B-297-2 NRS-484B-300-1 NRS-484B-307-2a NRS-484B-307-3a \
NRS-484B-307-4a NRS-484B-307-5a NRS-484B-307-6a NRS-484B-307-7a NRS-484B-307-8a NRS-484B-307-8c NRS-484B-307-8d \
NRS-484B-307-8e NRS-484B-307-9a NRS-484B-307-9b NRS-484B-310-1 NRS-484B-440-1 NRS-484B-450-1a NRS-484B-450-1b \
NRS-484B-450-1c NRS-484B-450-1d NRS-484B-450-1e NRS-484B-450-1f NRS-484B-450-1g NRS-484B-450-1h NRS-484B-450-1i \
NRS-484B-450-1j NRS-484B-450-1k NRS-484B-450-1l NRS-484B-450-1m NRS-484B-450-1n NRS-484B-450-1o NRS-484B-457-1 \
NRS-484B-460 NRS-484B-477-1a NRS-484B-477-1b NRS-484B-477-2 NRS-484B-500 NRS-484B-503 NRS-484B-507-1 \
NRS-484B-510 NRS-484B-513 NRS-484B-517 NRS-484B-557 NRS-484B-560-3 NRS-484B-560-7a NRS-484B-603-1 NRS-484B-627-2"   # lanes first (84); gaps decided (4); failed (1)
CONCEPTS=drv.position.halted_short_of_entrance_mark   # planned again: its callers range the carrier unguarded

# ---------------------------------------------------------------- the run's settings
export COPY_FROM=$SOURCE_RUN
export LAWS=results/$RUN_ID/laws/laws.jsonl              # the subset files scripts.subset_laws writes below
export ONTOLOGY=ontology/ATOMS_train.md READING=library/TrafficSpec/Readings/lasvegas.json
export ACQUISITION_PROFILE=carla_scene_graph STAGE=generation
export REVIEW_COVERAGE=bounded                           # the only coverage policy a new run takes (G0 records review: required)
unset BEHAVIOUR_REVIEWER LABEL_DATASET                   # the review and label stages are entered elsewhere, never by this launch
export WORKERS=16 PLAN_BATCH=8 GATE_BUDGET=6             # 16 Claude sessions at once
export MODEL='claude-opus-5-5[1m]' PLAN_EFFORT=high CODE_EFFORT=high JUDGE_EFFORT=medium         # the source run's, as copied
export REVIEWER_MODEL="${REVIEWER_MODEL:-openai:openai/openai/gpt-6.1-sol}"                       # concept reviewer
export REVIEW_EFFORT=high
export VERIFIER_MODEL="${VERIFIER_MODEL:-openai:openai/openai/gpt-6.1-sol}"                       # aggregate verifier
export VERIFIER_EFFORT=high
export CLAUDE_BUDGET=600 OPENAI_BUDGET=30 TOTAL_BUDGET=630 VERIFIER_CAP=20                         # run-wide limits, USD
export SESSION_CAP=20 REPAIR_CAP=8 JUDGE_CAP=2           # per-session Claude limits, USD
export LAUNCHES=40                                       # iterations, one launch each, until the run ends by itself (a safety bound only)

# ---------------------------------------------------------------- the source run, untracked (results/ is ignored)
SRC=results/$SOURCE_RUN
if [ ! -e "$SRC" ]; then
  git fetch -q origin "refs/heads/runs/$SOURCE_RUN" || { echo "cannot fetch runs/$SOURCE_RUN from origin: nothing was started" >&2; exit 2; }
  git merge-base --is-ancestor "$SOURCE_COMMIT" FETCH_HEAD \
    || { echo "runs/$SOURCE_RUN on origin does not hold $SOURCE_COMMIT: nothing was started" >&2; exit 2; }
  git archive "$SOURCE_COMMIT" -- "$SRC" | tar -x
  echo "brought in $SRC from runs/$SOURCE_RUN at ${SOURCE_COMMIT:0:12}"
fi

set +e                                                   # a failed preflight is a refusal (exit 2), not an error
SOURCE_RUN=$SOURCE_RUN SOURCE_COMMIT=$SOURCE_COMMIT bash launch/full221/preflight.sh 2>&1 | tee "preflight-$RUN_ID.txt"; PRE=${PIPESTATUS[0]}
set -e
[ "$PRE" -eq 0 ] || { echo "preflight failed: nothing was started (send preflight-$RUN_ID.txt)" >&2; exit 2; }
export PYTHONPATH="$(cd .. && pwd)/ontology_provenance${PYTHONPATH:+:$PYTHONPATH}"
PYTHONDONTWRITEBYTECODE=1 "${PYTHON:-python3}" -m scripts.subset_laws "$RUN_ID" "$SOURCE_RUN" "$CORPUS" $REPLAN --concepts $CONCEPTS \
  || { echo "the subset files of $RUN_ID could not be written from $SOURCE_RUN: nothing was started" >&2; exit 2; }
source launch/full221/detach.sh
echo "run $RUN_ID at $(git rev-parse --short HEAD), copied from $SOURCE_RUN: Claude \$$CLAUDE_BUDGET, OpenAI \$$OPENAI_BUDGET" \
     "(verifier \$$VERIFIER_CAP), total \$$TOTAL_BUDGET, $WORKERS workers"
start_detached new "launch-$RUN_ID"
