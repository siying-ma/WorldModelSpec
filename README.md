# WorldModelSpec: line B (demo45B), review and review-only repair of the 22 demo laws

This branch, `remote/demo45-B`, launches one job on the server: a training run over the 22 demo laws that takes
every rule and concept of the earlier run `demo43d-1206-1005` as its generation stage left it (committed here under
`pipeline/traffic-spec-agent/results/demo43d-1206-1005/`), checks them again on today's gates, reviews each law
with the rule reviewer S (OpenAI), and repairs each law on its review findings with Claude. No law is planned
again, and no law has training recordings (`pipeline/datasets/demo-none-train` labels none of them), so a law is
accepted on its review alone (`accepted_without_training_data`). The run moves from stage to stage by itself.

## Start the job

```bash
git clone --branch remote/demo45-B git@github.com:siying-ma/WorldModelSpec.git
cd WorldModelSpec/pipeline/traffic-spec-agent
bash setup.sh                                                   # Lean and Python packages, once per machine
git config user.name "<name>" && git config user.email "<email>"   # the run commits and pushes checkpoints
export PATH=$HOME/.elan/bin:$PATH
export TMPDIR=$HOME/tmp && mkdir -p "$TMPDIR"                   # outside the clone; keep it set for every later command
bash launch/demo45B/launch.sh
```

Before you start: the server needs git, curl and Python 3.11 or newer as `python3` (`setup.sh` checks it). Log in
to the Claude account to bill (`claude`, then `/login`; set `CLAUDE_CONFIG_DIR` first if that account uses another
config directory, and keep it set for every later command).

OpenAI is called **directly, with an OpenAI API key, not through the gateway**. Put exactly one line in
`~/.config/traffic-spec/openai.env`, mode 600 (`chmod 600 ~/.config/traffic-spec/openai.env`):

```
OPENAI_API_KEY=<a direct OpenAI API key>
```

- Do **not** put `OPENAI_BASE_URL` in that file, and do not set it in the shell (`unset OPENAI_BASE_URL`): requests
  must go to OpenAI itself. The preflight refuses to start while it is set.
- The model is `gpt-6.1-sol` for the concept reviewer, the aggregate verifier and the rule reviewer S. It is fixed in
  `launch/demo45B/launch.sh`; do not override `REVIEWER_MODEL` or `VERIFIER_MODEL`. Why: the run takes over the
  aggregate admissions of `demo43d-1206-1005`, which were made under the name `gpt-6.1-sol`, and an admission's
  inputs include the model names. Under any other name (the gateway's `openai:openai/openai/gpt-6.1-sol` included)
  the admissions are not taken over and 20 of the 22 laws would be planned again, which this run must not do.
- The key's account must be allowed to call `gpt-6.1-sol` with the Responses API. A quick check before launching,
  which spends a fraction of a cent:
  `source ~/.config/traffic-spec/openai.env && curl -s https://api.openai.com/v1/responses -H "Authorization: Bearer $OPENAI_API_KEY" -H "Content-Type: application/json" -d '{"model":"gpt-6.1-sol","input":"Reply ok."}' | head -c 300`
  (an answer containing `"status": "completed"` is fine; an error naming the model or the key is not).

`launch.sh` first runs `launch/demo45B/preflight.sh` (clone at the branch tip and clean, accounts and keys, tools,
disk, the 22 laws, the source run and the dataset present, TMPDIR outside the clone, the Lean build, the doctor). If
any check fails, nothing starts: send `preflight-<run id>.txt`. It then writes the run's law files
(`python -m scripts.subset_laws <run id> demo43d-1206-1005 laws/example/demo/laws.jsonl --concepts drv.motion.heading_left_or_reversed_from_carrier`:
no law listed, and that one concept, which no rule calls, is not copied; every
law is copied) and starts the launcher in the background. Keep the clone's normal all-branch fetch configuration:
do not clone with `--single-branch`.

## What the run does

1. **Generation (stage G0).** At its first launch the run copies the 22 laws of `demo43d-1206-1005`, their rules,
   concepts and the library files from that run's frozen snapshot, and holds every copied record to today's gates.
   No planning session runs. It ends `awaiting_review`.
2. **Review.** The launcher enters the review stage itself (reviewer `s`, fixed for the run's life) and S reviews
   each law in two calls. It ends `awaiting_labels`.
3. **Labels.** The launcher enters the labels stage on `pipeline/datasets/demo-none-train`. No law has training
   data, so each law with review findings gets review-only repair sessions (Claude) and their re-checks (S); a
   clean law is accepted without training data.

## The configuration (written in `launch/demo45B/launch.sh`)

| Setting | Value |
|---|---|
| Laws | the 22 demo laws, all copied from `demo43d-1206-1005` (none planned again) |
| Stages | generation, then review (reviewer `s`), then labels on `demo-none-train`, each entered by the launcher |
| Review coverage | `bounded`, fixed when the run starts |
| Workers | 16 Claude sessions at once |
| Claude model | `claude-opus-5-5[1m]` (planning and coding effort high, judging medium) |
| OpenAI model | `gpt-6.1-sol`, called directly with an OpenAI key (no gateway), for S, the concept reviewer and the aggregate verifier |
| Budget limits, whole run | Claude $200, OpenAI $45 (of which S $40, aggregate verifier $20), total $245 |
| Per-session limits | $8 per plan or coding session, $8 per repair, $2 per judge answer |
| Repairs | 2 per law, 44 over the run |

The limits stop the run before a session that would not fit; they are never raised by the operator.

## Progress and resuming

The job runs by itself until it ends; no step needs you in between. The launcher runs in the background (closing
the terminal does not stop it). Each finished iteration and each stage entry is committed and pushed to the branch
`runs/<run id>`; a report line is appended every 10 minutes to `.runtime/<run id>/watch.log`; when the launcher
ends, its exit status is written to `launch-<run id>.exit` (after a resume, to that resume's
`resume-<run id>-<time>.exit`).

| Exit | `status` in `results/<run id>/summary.json`, or the last line of `.runtime/<run id>/launcher.log` | What to do |
|---|---|---|
| 0 | `complete`, or the run waits at a checkpoint for a stage it could not enter (`the run waits at its checkpoint`) | Done: send back (below) |
| 0 | `incomplete` (the 40-launch safety bound was used up) | Send back; do not resume without our word |
| 4 | `paused_budget`, `paused_defect`, `awaiting_operator`, or a handover that needs the operator | The expected end when a limit is reached. Stop and send back; do not resume |
| 5 | `infrastructure_failure`: something the iteration needs did not run; `stop_reason` in `summary.json` (also the last line of `.runtime/<run id>/launcher.log`) says what | Resume yourself only when `stop_reason` reads `<…> session could not be launched: …` followed by `rate limit`, `session refused` (a usage, weekly, daily or session limit, overloaded, credit balance) or `API error`: wait until that has cleared, then `RUN_ID=<run id> bash launch/demo45B/resume.sh`. Any other reason, or 5 again at once after a resume: stop and send back |
| 1 | an error, or a stage entry that stopped (`run the same stage-enter again` in `launcher.log`) | Stop and send back; do not resume |
| 143 | the launcher was ended (as below, when we asked) | Resume only when we ask |
| 2 | refused before spending | Fix what the message says, run the same command again |
| 3 | a checkpoint was not pushed | Fix the network or credentials, then `RUN_ID=<run id> bash launch/demo45B/resume.sh` |
| none | no `.exit` file: the server restarted, or a process was killed | `RUN_ID=<run id> bash launch/demo45B/resume.sh` from the same clone. It first checks that nothing of the run still runs; otherwise it refuses with exit 2 and lists the processes. Wait until they have ended and run it again |

`resume.sh` resumes the run in its active stage (generation, review or labels, read from the run's stage record) and
keeps every saved setting; it refuses a budget, a model, a stage or the laws set in the shell. A stop inside an
iteration leaves that iteration's files changed in the clone: leave them as they are, the resume continues from them.
This clone serves this run only.

## Send back

The run id, `git log --oneline origin/runs/<run id> -5`, the last `.exit` file, `results/<run id>/summary.json`,
`results/<run id>/TO_USER.md`, `.runtime/<run id>/watch.log` and `.runtime/<run id>/launcher.log`, and the output
of `bash launch/demo45B/watch.sh --once <run id>` (the spend). The run's files themselves are on `runs/<run id>`,
pushed by the launcher.

## Rules

- Start only this job, from a fresh clone; never edit files under `pipeline/traffic-spec-agent` while it runs.
- Never raise a budget, never force-push, never resume after exit 1 or 4 without our word.
- Never run `harness stage`, `gap decide`, `reopen`, `review_decide` or `stage-enter` yourself; amend the code only
  with the command we send, when we send it.
- To stop the run when asked: `kill <pid>` with the pid in the newest `launch-<run id>.pid` or
  `resume-<run id>-<time>.pid` (the launcher itself; its `.exit` then reads 143), never the `harness loop` process.
