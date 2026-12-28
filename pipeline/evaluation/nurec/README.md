# NuRec: real-world recordings for sim-to-real training

NuRec samples are recorded drives (and edits of them) reconstructed into traces. Each sample is labelled
good or bad for one target law over a window of 6.4 s after its action start; the trace begins earlier,
as history the rules read.

## Files

- `make_delivery.py`: the NuRec reader. It writes one NuRec delivery's **training split only** (the
  delivery's `split.csv`) in the dataset builder's delivery layout. Each sample's trace and manifest pass
  through the verifier's `nurec` intake (the same code the verifier runs): every atom the source declares
  absent stays absent, and the assumption, intention and fact aliases are added. An atom the pipeline's
  ontology no longer has is dropped when declared absent. The metadata states the window contract
  (`window-v1`) and each sample's `label_window_ms`. Labels map as follows: bad becomes `violation`, and
  good becomes `not violated` (compliant or not applicable alike). Each trace is then focused on the
  subject, as the verifier focuses it by default: only the intersections and carriers that concern the
  subject are kept. Without this, rules that range over every intersection pass the label check's
  900 s deadline on long NuRec traces, and training would judge a different trace from the one the
  verifier judges at test. `--no-focus` keeps traces whole. Test samples are never opened.
- `exclude_<delivery>.json`: the samples of a delivery's training split left out of its dataset, each
  with its reason. These are traces or labels the data producer must correct, decided by the operator.
- `labels_<delivery>.json`: the operator's label corrections of a delivery's training split, each with
  its reason, applied by the reader (`--labels`); each recording's metadata keeps the ground truth's label.

## Building a dataset

```
python3 -I pipeline/evaluation/nurec/make_delivery.py <nurec delivery> <delivery out> \
    --labels pipeline/evaluation/nurec/labels_<delivery name>.json
cd pipeline/traffic-spec-agent
python -m recorded.dataset build <delivery out> ../datasets/<delivery name>-train \
    --exclude ../evaluation/nurec/exclude_<delivery name>.json
```

The label check reads such a dataset under the window contract. A rule's verdict on a recording is joined
from its subject groundings' segments that overlap the label window. A violation outside the window is
not compared. `not_violated` agrees with compliant and with not applicable.

## Training on it

A NuRec run is a copy run of the CARLA-trained library (`--copy_from`) whose labels stage reads only the
NuRec training dataset. Its reading holds the NuRec value of the step parameter
`p.heading_since_step_carla_scene_graph` (110 ms: NuRec scenes come every 100 ms, some 101 ms), entered by
the operator. The NuRec test split is never built into a dataset for a run.
