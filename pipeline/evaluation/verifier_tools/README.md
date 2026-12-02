# verifier_tools

Building verifier packages and testing the explainer. Nothing here is delivered; the packages, their
template and the evaluation guide are in `../verifier/`.

| path | what it is |
|---|---|
| `make_package.py` | `python3 make_package.py <run> [--pipeline DIR] [--out DIR] [--no-build] [--tar]`: a self-contained verifier package from one pipeline run (its rules, concepts and reading, the full split's Core, the monitor and the explainer from the library, the ontology's atom ids and kinds, and `../verifier/template/`). `--pipeline` names the pipeline tree that holds the run (default: this tree). |
| `tests/run_tests.sh` | The explainer's and the verifier's checks on a delivered package (default `../verifier/demo38`), which is only read: it is copied to `$WORK` and built there. Lean checks on the packaged rules' witness scenarios, hand-built windows and the design review's counter-examples; Python checks on recorded cases (`$CASES`) and the intake checks. |
| `tests/test_intake.py` | The optional intake on a package's data: the rule on hand-built manifests and traces, that it agrees with the delivery intake's profiles (`../overlays/intake.py`, when present), and with `DELIVERY=<delivery>` that the verifier's intake of its recordings writes what `<delivery>-carla` holds. |
| `tests/test_edge.py` | The default join without the trace's edges (off with `--keep-edge-truncated`), on hand-built monitor lines: stretches cut by the start or the end left out, a violation never left out, a stretch unknown for another reason too kept, a grounding the rule can read nowhere kept unknown. |

The builder copies the monitor (`Main.lean`) and the explainer (`Explain.lean`) from the pipeline
library (`../../traffic-spec-agent/library/`), their one source; a package holds copies.
