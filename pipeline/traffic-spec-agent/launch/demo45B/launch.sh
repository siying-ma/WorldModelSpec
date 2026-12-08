#!/usr/bin/env bash
# Start line B (demo45B): a new training run over the 22 demo laws, from a fresh clone of remote/demo45-B at its tip.
# The run copies every law of the source run demo43d-1206-1005 as its generation stage G0 left it (no law is planned
# again: the subset lists no law), holds the copied records to today's gates in its own generation stage, enters its
# review stage with the rule reviewer S, then its labels stage on a dataset in which no law has training data, so
# that every law is repaired on its review findings only. The launcher hands the run from stage to stage by itself
# (scripts/run-generation.sh, `stage handover`); it ends on a budget pause or any other stop, and never raises a limit.
# It first runs launch/demo45B/preflight.sh (nothing is spent unless every check passes), then writes the run's
# subset files (scripts.subset_laws, no law listed, one unused concept dropped) and starts the launcher in the background and
# returns. The run's settings are written below and kept by every resume; none is taken from the shell except REVIEWER_MODEL
# and VERIFIER_MODEL, which an environment value overrides at this launch only. OpenAI is reached through the inference hub:
# a model named through it carries the `openai:` prefix (the default below), which routes it to the OpenAI runner at
# OPENAI_BASE_URL. Its price row in config/model_prices.json declares it the same model as gpt-6.1-sol, so the copied
# run's aggregate admissions and review evidence, made under gpt-6.1-sol, hold under it. The rule reviewer S calls the same model
# (the run's reviewer model).
# Run from pipeline/traffic-spec-agent:  bash launch/demo45B/launch.sh      (RUN_ID may be set; default demo45B-<MMDD-HHMM>)
set -euo pipefail
export RUN_ID=${RUN_ID:-demo45B-$(date +%m%d-%H%M)}
export BASELINE_BRANCH=remote/demo45-B                 # the code baseline a new run starts from (its tip)
SOURCE_RUN=demo43d-1206-1005                           # committed on this branch under results/, as its stage G0 left it
CORPUS=laws/example/demo/laws.jsonl                    # the 22 demo laws: the source's corpus, row for row
DROP_CONCEPTS=drv.motion.heading_left_or_reversed_from_carrier   # an accepted concept of the source no rule calls (it fails
                                                       # today's reuse gate); listed, it is not copied

# ---------------------------------------------------------------- the run's settings
export COPY_FROM=$SOURCE_RUN                           # every law copied, none planned again
export LAWS=results/$RUN_ID/laws/laws.jsonl            # the subset files scripts.subset_laws writes below
export ONTOLOGY=ontology/ATOMS_train.md READING=library/TrafficSpec/Readings/lasvegas.json
export ACQUISITION_PROFILE=carla_scene_graph STAGE=generation
export REVIEW_COVERAGE=bounded                         # the only coverage policy a new run takes (G0 records review: required)
export BEHAVIOUR_REVIEWER=s                            # fixed at the run's first review entry, made by the launcher's handover
export LABEL_DATASET="$(cd .. && pwd)/datasets/demo-none-train"   # no law has training data: review-only repair for every law
export WORKERS=16 PLAN_BATCH=8 GATE_BUDGET=6           # 16 Claude sessions at once
export MODEL='claude-opus-5-5[1m]' PLAN_EFFORT=high CODE_EFFORT=high JUDGE_EFFORT=medium         # planning, coding, judging
export REVIEWER_MODEL="${REVIEWER_MODEL:-openai:openai/openai/gpt-6.1-sol}"                       # concept reviewer and rule reviewer S
export REVIEW_EFFORT=high
export VERIFIER_MODEL="${VERIFIER_MODEL:-openai:openai/openai/gpt-6.1-sol}"                       # aggregate verifier
export VERIFIER_EFFORT=high
export CLAUDE_BUDGET=200 OPENAI_BUDGET=45 TOTAL_BUDGET=245 VERIFIER_CAP=20 REVIEW_BUDGET=40      # run-wide limits, USD
export SESSION_CAP=8 REPAIR_CAP=8 JUDGE_CAP=2          # per-session Claude limits, USD
export LABEL_REPAIR_ATTEMPTS=2 LABEL_REPAIR_BUDGET=44  # repairs per law, and over the run (22 laws x 2)
export LAUNCHES=40                                     # iterations, one launch each, over all three stages (a safety bound only)

set +e                                                 # a failed preflight is a refusal (exit 2), not an error
SOURCE_RUN=$SOURCE_RUN CORPUS=$CORPUS bash launch/demo45B/preflight.sh 2>&1 | tee "preflight-$RUN_ID.txt"; PRE=${PIPESTATUS[0]}
set -e
[ "$PRE" -eq 0 ] || { echo "preflight failed: nothing was started (send preflight-$RUN_ID.txt)" >&2; exit 2; }
export PYTHONPATH="$(cd .. && pwd)/ontology_provenance${PYTHONPATH:+:$PYTHONPATH}"
PYTHONDONTWRITEBYTECODE=1 "${PYTHON:-python3}" -m scripts.subset_laws "$RUN_ID" "$SOURCE_RUN" "$CORPUS" --concepts $DROP_CONCEPTS \
  || { echo "the subset files of $RUN_ID could not be written from $SOURCE_RUN: nothing was started" >&2; exit 2; }
source launch/demo45B/detach.sh
echo "run $RUN_ID at $(git rev-parse --short HEAD), copied from $SOURCE_RUN: Claude \$$CLAUDE_BUDGET, OpenAI \$$OPENAI_BUDGET" \
     "(S \$$REVIEW_BUDGET, verifier \$$VERIFIER_CAP), total \$$TOTAL_BUDGET, $WORKERS workers; reviewer $BEHAVIOUR_REVIEWER on $REVIEWER_MODEL"
start_detached new "launch-$RUN_ID"
