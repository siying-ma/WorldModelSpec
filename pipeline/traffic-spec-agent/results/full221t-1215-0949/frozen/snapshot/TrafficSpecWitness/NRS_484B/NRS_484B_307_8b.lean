/-
  Witnesses for NRS_484B_307_8b.

  Geometry (the witness's own figures, none in the rule): a roadway (region 100) runs east–west,
  y ∈ [0, 6] m, x ∈ [−20, 20] m; sidewalks south (101, y ∈ [−6, 0]) and north (102, y ∈ [6, 12]);
  crosswalk w (103) across the roadway at x ∈ [0, 4], y ∈ [0, 6]; a second crosswalk (104) at
  x ∈ [12, 16], never occupied, directed by a pedestrian head only in branch_4. The pedestrian (track 1, half
  extents 0.25 m × 0.25 m) walks north along x = 2. Observations every 1 s from t = 0.
  Devices: traffic signal head 10, whose record states the crosswalks it directs (`governsCrossing`);
  pedestrian signal head 11 directing w where present. A car (track 2) drives west on the roadway
  in the no_effect_1 witnesses, well clear of w.
  Stepping in: y = −1.5, −0.5, 0.5 m (footprint first overlaps w at the third observation).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def wId : RegionId := 103

def structures : List Structure :=
  [ Build.rect 100 .roadway (m (-20)) (m 0) (m 20) (m 6)
  , Build.rect 101 .sidewalk (m (-20)) (m (-6)) (m 20) (m 0)
  , Build.rect 102 .sidewalk (m (-20)) (m 6) (m 20) (m 12)
  , Build.rect wId .crosswalk (m 0) (m 0) (m 4) (m 6)
  , Build.rect 104 .crosswalk (m 12) (m 0) (m 16) (m 6) ]

/-- The pedestrian at northing `y` (cm), walking north at `v` (cm/s). -/
def ped (y v : Int) : RoadUser :=
  Build.user 1 [.pedestrian] (m 2, cm y) Build.north (Units.centimetres v) (cm 25, cm 25, cm 90)

/-- A car driving west in the eastern part of the roadway, clear of w. -/
def car (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (18 - 2 * (k : Int)), m 3) Build.west (Units.metresPerSecond 2)
    (m 2, m 1, m 1)

/-- Traffic signal head 10 showing `shows`; its record of the crosswalks it directs. -/
def head (shows : List SignalIndication) (crossing : List RegionId := [wId]) : Device :=
  { Build.signal 10 [100] shows with governsCrossing := some crossing }

def red : Device := head [.circularRed]

/-- Pedestrian signal head 11 directing w. -/
def pedHead (st : PedSignalState) (cd : Bool) : Device :=
  { Build.device 11 .pedestrianSignal [] with
      pedState := some st, countdown := some cd, governsCrossing := some [wId] }

/-- A trace from the pedestrian's (northing cm, speed cm/s) per observation, the devices and the
    other road users at each observation. -/
def mkTrace (path : List (Int × Int)) (devs : Nat → List Device)
    (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    let (y, v) := path.getD k (0, 0)
    Build.scene t (some 1) (ped y v :: others k) structures (devs k)

/-- From the south sidewalk into w. -/
def stepIn : List (Int × Int) := [(-150, 100), (-50, 100), (50, 100)]
/-- Already within w throughout. -/
def insideW : List (Int × Int) := [(200, 100), (300, 100), (400, 100)]

/-- `forbid` (violated): A traffic signal head directing crosswalk w displays circular_red only; no pedestrian signal head directs w. A pedestrian on the sidewalk steps into w. -/
def forbidTrace : Trace := mkTrace stepIn fun _ => [red]

/-- `permit` (compliant): The head directing w displays circular_red alone; a pedestrian who entered w earlier is still within w and does not enter it at the observation. -/
def permitTrace : Trace := mkTrace insideW fun _ => [red]

/-- `idle` (not_applicable): The head directing w displays circular_green; a pedestrian steps into w. -/
def idleTrace : Trace := mkTrace stepIn fun _ => [head [.circularGreen]]

/-- `blind` (unknown): A head displaying circular_red alone stands at the crossing and a pedestrian steps into w, but which crosswalks the head directs is not observed. -/
def blindTrace : Trace := mkTrace stepIn fun _ => [red]

/-- `branch_1` (not_applicable): The traffic signal head directing w displays circular_red alone, and a pedestrian signal head directing w displays dont_walk_flashing with its countdown; a pedestrian steps into w. -/
def branch_1Trace : Trace := mkTrace stepIn fun _ => [red, pedHead .dontWalkFlashing true]

/-- `branch_2` (not_applicable): The traffic signal head directing w displays circular_red alone, and a pedestrian signal head directing w displays walk; a pedestrian steps into w. -/
def branch_2Trace : Trace := mkTrace stepIn fun _ => [red, pedHead .walk false]

/-- `branch_3` (not_applicable): the head directing w displays circular_red together with a green
    right arrow — not a steady red alone; a pedestrian steps into w. -/
def branch_3Trace : Trace := mkTrace stepIn fun _ => [head [.circularRed, .greenArrow .right]]

/-- `branch_4` (violated): the head directing w displays circular_red alone; a pedestrian signal
    head showing walk directs only the other crosswalk (104), not w; a pedestrian steps into w. -/
def branch_4Trace : Trace :=
  mkTrace stepIn fun _ => [red, { pedHead .walk false with governsCrossing := some [104] }]

/-- `purpose_device_instruction_on` (violated): A traffic signal head whose record states it directs crosswalk w displays circular_red alone; no pedestrian signal head directs w; a pedestrian steps from the sidewalk into w. -/
def purpose_device_instruction_onTrace : Trace := mkTrace stepIn fun _ => [red]

/-- `purpose_device_instruction_off` (not_applicable): The same crossing and the same step into w, but no traffic signal head directs w: the red head governs only the approach lanes, and its record states no crosswalk it directs. -/
def purpose_device_instruction_offTrace : Trace :=
  -- `Build.purposeControls` requires the paired scene with no device at all: no head directs w.
  mkTrace stepIn fun _ => []

/-- `no_effect_1_target` (not_applicable): A traffic signal head directing crosswalk w displays circular_red alone and a pedestrian signal head directing w displays walk; a pedestrian steps into w while a car approaches w: the walk rule applies, this rule's duty is lifted. -/
def no_effect_1_targetTrace : Trace :=
  mkTrace stepIn (fun _ => [red, pedHead .walk false]) (fun k => [car k])

/-- `no_effect_1_node` (violated): A traffic signal head directing w displays circular_red alone and the pedestrian signal head directing w displays dont_walk_steady; a pedestrian steps into w: this rule applies, the walk rule does not. -/
def no_effect_1_nodeTrace : Trace :=
  mkTrace stepIn (fun _ => [red, pedHead .dontWalkSteady false]) (fun k => [car k])

/-- Phases walk (0–1), dont_walk_flashing with countdown (2–4), dont_walk_steady (5 on). -/
def phasesCountdown (k : Nat) : List Device :=
  if k < 2 then [red, pedHead .walk false]
  else if k < 5 then [red, pedHead .dontWalkFlashing true]
  else [red, pedHead .dontWalkSteady false]

/-- Phases walk (0–1), dont_walk_flashing without countdown (2–4), dont_walk_steady (5 on). -/
def phasesNoCountdown (k : Nat) : List Device :=
  if k < 2 then [red, pedHead .walk false]
  else if k < 5 then [red, pedHead .dontWalkFlashing false]
  else [red, pedHead .dontWalkSteady false]

/-- Enters w under walk at 2 m/s and reaches the north sidewalk at observation 4. -/
def fastCross : List (Int × Int) :=
  [(-100, 200), (100, 200), (300, 200), (500, 200), (700, 200), (900, 200)]
/-- Enters w under walk at 1 m/s; still within w at observation 5. -/
def slowCross : List (Int × Int) :=
  [(-50, 100), (50, 100), (150, 100), (250, 100), (350, 100), (450, 100)]

/-- `no_effect_2_complied` (not_applicable): A traffic signal head directing w displays circular_red alone; the pedestrian head directing w shows walk, then dont_walk_flashing with its countdown, then dont_walk_steady when the countdown reaches zero; a pedestrian enters w under walk and leaves the roadway before the countdown reaches zero. -/
def no_effect_2_compliedTrace : Trace := mkTrace fastCross phasesCountdown

/-- `no_effect_2_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the countdown reaches zero, and keeps walking without newly entering w. -/
def no_effect_2_brokenTrace : Trace := mkTrace slowCross phasesCountdown

/-- `no_effect_3_complied` (compliant): A traffic signal head directing w displays circular_red alone and the pedestrian head displays dont_walk_flashing without countdown; a pedestrian who entered w earlier under walk keeps walking across and does not newly enter it. -/
def no_effect_3_compliedTrace : Trace :=
  mkTrace [(-50, 100), (50, 100), (150, 100), (250, 100)] fun k =>
    if k < 2 then [red, pedHead .walk false] else [red, pedHead .dontWalkFlashing false]

/-- `no_effect_3_broken` (violated): The same heads; a pedestrian on the sidewalk starts to cross, stepping into w. -/
def no_effect_3_brokenTrace : Trace :=
  mkTrace stepIn fun _ => [red, pedHead .dontWalkFlashing false]

/-- `no_effect_4_complied` (compliant): A traffic signal head directing w displays circular_red alone; the pedestrian head shows walk, then dont_walk_flashing without countdown, then dont_walk_steady; a pedestrian enters w under walk, keeps walking during the flashing indication and reaches the far curb before it turns steady. -/
def no_effect_4_compliedTrace : Trace := mkTrace fastCross phasesNoCountdown

/-- `no_effect_4_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the indication turns steady, and does not newly enter w. -/
def no_effect_4_brokenTrace : Trace := mkTrace slowCross phasesNoCountdown

/-- `no_effect_5_complied` (compliant): A traffic signal head directing w displays circular_red alone and the pedestrian head displays dont_walk_steady; a pedestrian who entered w earlier under walk keeps walking and does not newly enter it. -/
def no_effect_5_compliedTrace : Trace :=
  mkTrace [(-50, 100), (50, 100), (150, 100), (250, 100)] fun k =>
    if k < 2 then [red, pedHead .walk false] else [red, pedHead .dontWalkSteady false]

/-- `no_effect_5_broken` (violated): The same heads; a pedestrian on the sidewalk steps into w to cross. -/
def no_effect_5_brokenTrace : Trace :=
  mkTrace stepIn fun _ => [red, pedHead .dontWalkSteady false]

/-- Phases walk (0–1), dont_walk_steady (2 on). -/
def phasesSteady (k : Nat) : List Device :=
  if k < 2 then [red, pedHead .walk false] else [red, pedHead .dontWalkSteady false]

/-- `no_effect_6_complied` (compliant): A traffic signal head directing w displays circular_red alone; the pedestrian head shows walk, then dont_walk_steady; a pedestrian who entered w under walk keeps walking toward the far curb. -/
def no_effect_6_compliedTrace : Trace :=
  mkTrace [(-50, 100), (50, 100), (150, 100), (250, 100), (350, 100), (450, 100)] phasesSteady

/-- `no_effect_6_broken` (compliant): The same heads and phases; after the indication turns steady the pedestrian stands still on the roadway within w for longer than the pause time, and does not newly enter w. -/
def no_effect_6_brokenTrace : Trace :=
  mkTrace ([(-50, 100), (50, 100), (150, 100)] ++ (List.replicate 60 (250, 0))) phasesSteady

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .notApplicable
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_307_8b
