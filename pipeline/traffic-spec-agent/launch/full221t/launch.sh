#!/usr/bin/env bash
# Start the re-plan copy run of full221s-1213-1847: a new generation-stage run over the 267 training laws that copies
# every law of that run as its stage G0 left it, except the 5 laws listed below, which it plans again: the four lines of
# NRS 484B.607(1), whose definition of a traffic incident no longer lists "(k) Debris on the roadway" (the gap the
# operator decided on 2026-12-15), and NRS-484B-267-2f, which composes them.
# At its first launch the run holds every copied record to today's gates (a record that fails joins the laws planned
# again). It ends at `awaiting_review`: no review or labels stage is entered here.
# It first brings in the source run's directory (untracked, from the branch runs/full221s-1213-1847 at the commit
# below), runs launch/full221/preflight.sh (nothing is spent unless every check passes), writes the run's subset files
# (scripts.subset_laws), then starts the launcher in the background and returns. The run's settings are written below
# and kept by every resume (launch/full221/resume.sh); none is taken from the shell except REVIEWER_MODEL and
# VERIFIER_MODEL, which an environment value overrides at this launch only. OpenAI is reached through the inference
# hub: a model named through it carries the `openai:` prefix (the default below, the source run's own models).
# Run from pipeline/traffic-spec-agent:  bash launch/full221t/launch.sh      (RUN_ID may be set; default full221t-<MMDD-HHMM>)
set -euo pipefail
export RUN_ID=${RUN_ID:-full221t-$(date +%m%d-%H%M)}
SOURCE_RUN=full221s-1213-1847
SOURCE_COMMIT=04b8c5fcb7b45f910fbf97378baf133d85f2a1ea  # runs/full221s-1213-1847: generation checkpoint, iteration 4 (awaiting_review)
CORPUS=laws/example/train/laws.jsonl                     # the 267 training laws
REPLAN="NRS-484B-267-2f NRS-484B-607-1a NRS-484B-607-1b NRS-484B-607-1c NRS-484B-607-1d"   # gap decided (4); composing them (1)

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
export CLAUDE_BUDGET=100 OPENAI_BUDGET=20 TOTAL_BUDGET=120 VERIFIER_CAP=10                         # run-wide limits, USD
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
PYTHONDONTWRITEBYTECODE=1 "${PYTHON:-python3}" -m scripts.subset_laws "$RUN_ID" "$SOURCE_RUN" "$CORPUS" $REPLAN \
  || { echo "the subset files of $RUN_ID could not be written from $SOURCE_RUN: nothing was started" >&2; exit 2; }
source launch/full221/detach.sh
echo "run $RUN_ID at $(git rev-parse --short HEAD), copied from $SOURCE_RUN: Claude \$$CLAUDE_BUDGET, OpenAI \$$OPENAI_BUDGET" \
     "(verifier \$$VERIFIER_CAP), total \$$TOTAL_BUDGET, $WORKERS workers"
start_detached new "launch-$RUN_ID"
