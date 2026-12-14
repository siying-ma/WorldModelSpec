/-
  Witnesses for NRS_484B_307_9c.

  Geometry (the witness's own figures, none in the rule): a roadway (30) runs north–south over
  x ∈ [0, 8] m; sidewalks lie west (20, x ∈ [-4, 0]) and east (21, x ∈ [8, 12]); crosswalk w (10)
  crosses the roadway over x ∈ [0, 8], y ∈ [0, 3]. A second crosswalk v (11), x ∈ [0, 8],
  y ∈ [3, 6], is built only in the two-crosswalk branches. The pedestrian (track 1, half-extents
  0.3 × 0.3 m) walks east along y = 1.5 m; its x figures (cm) per observation, one second apart,
  are listed in each trace. At x = -200 it is on the west sidewalk only; at x ≥ 70 its body overlaps
  w and the roadway; at x ≥ 830 it has left the roadway for the east sidewalk.
  Devices: the traffic signal head 100 (governs the roadway; the crosswalks it directs are
  recorded in `governsCrossing`), a second traffic signal head 101 in the two-crosswalk branches,
  and the pedestrian signal head 200 directing w (or v).
  Occupancy is derived from the polygons (`Build.scene` without `occupies`).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.rect 20 .sidewalk (m (-4)) (m (-30)) (m 0) (m 30)
  , Build.rect 21 .sidewalk (m 8) (m (-30)) (m 12) (m 30)
  , Build.rect 30 .roadway (m 0) (m (-30)) (m 8) (m 30)
  , Build.rect 10 .crosswalk (m 0) (m 0) (m 8) (m 3) ]

/-- The two-crosswalk layout: w and, beside it to the north, v. -/
def structures2 : List Structure :=
  structures ++ [ Build.rect 11 .crosswalk (m 0) (m 3) (m 8) (m 6) ]

/-- The pedestrian at `x` cm east, walking east at `v`. -/
def ped (x : Int) (v : Q) : RoadUser :=
  Build.user 1 [.pedestrian] (cm x, cm 150) Build.east v (cm 30, cm 30, cm 90)

/-- Speed at observation `k` from the listed positions (cm per second). -/
def speedAt (xs : List Int) (k : Nat) : Q :=
  let a := xs.getD (if k = 0 then 0 else k - 1) 0
  let b := xs.getD (if k = 0 then 1 else k) 0
  cm ((b - a).natAbs : Int)

/-- The traffic signal head 100, showing `shows`, directing the crosswalks `crossing`. -/
def head (shows : List SignalIndication) (crossing : Option (List RegionId)) : Device :=
  { Build.signal 100 [30] shows with governsCrossing := crossing }

/-- The pedestrian signal head 200 directing `crossing`, in state `st`, countdown `cd`. -/
def pedHead (st : PedSignalState) (cd : Bool) (crossing : List RegionId := [10]) : Device :=
  { Build.device 200 .pedestrianSignal [] with
      governsCrossing := some crossing, pedState := some st, countdown := some cd }

def redLeft : List SignalIndication := [.circularRed, .greenArrow .left]
def redRight : List SignalIndication := [.circularRed, .greenArrow .right]

/-- A trace of the pedestrian walking east through the listed positions, with the devices of
    observation `k` and other road users. -/
def walkTrace (xs : List Int) (devs : Nat → List Device)
    (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) ([ped (xs.getD k 0) (speedAt xs k)] ++ others k) structures (devs k)

/-- A pedestrian on the west sidewalk steps into w at the second observation. -/
def stepIn : List Int := [-200, 100, 250]

/-- `forbid` (violated): A traffic signal head directing crosswalk w displays circular_red with green_arrow(left); no pedestrian signal head directs w. A pedestrian on the sidewalk steps into w. -/
def forbidTrace : Trace :=
  walkTrace stepIn fun _ => [head redLeft (some [10])]

/-- `permit` (compliant): The head directing w displays circular_red with green_arrow(left); a pedestrian who entered w earlier is still within w and does not enter it at the observation. -/
def permitTrace : Trace :=
  walkTrace [200, 350, 500] fun _ => [head redLeft (some [10])]

/-- `idle` (not_applicable): The head directing w displays circular_green alone; a pedestrian steps into w. -/
def idleTrace : Trace :=
  walkTrace stepIn fun _ => [head [.circularGreen] (some [10])]

/-- `blind` (unknown): A head displaying circular_red with green_arrow(right) stands at the crossing and a pedestrian steps into w, but which crosswalks the head directs is not observed. -/
def blindTrace : Trace :=
  walkTrace stepIn fun _ => [head redRight none]

/-- `branch_1` (not_applicable): The traffic signal head directing w displays circular_red with green_arrow(left), and a pedestrian signal head directing w displays dont_walk_flashing with its countdown; a pedestrian steps into w. -/
def branch_1Trace : Trace :=
  walkTrace stepIn fun _ => [head redLeft (some [10]), pedHead .dontWalkFlashing true]

/-- `branch_2` (not_applicable): The traffic signal head directing w displays circular_red with green_arrow(right), and a pedestrian signal head directing w displays walk; a pedestrian steps into w. -/
def branch_2Trace : Trace :=
  walkTrace stepIn fun _ => [head redRight (some [10]), pedHead .walk false]

/-- `branch_3` (not_applicable): the head directing w displays circular_red with green_arrow(straight),
    which is no turn arrow; a pedestrian steps into w. -/
def branch_3Trace : Trace :=
  walkTrace stepIn fun _ => [head [.circularRed, .greenArrow .straight] (some [10])]

/-- `branch_4` (not_applicable): the head directing w displays circular_green with green_arrow(left),
    no steady red; a pedestrian steps into w. -/
def branch_4Trace : Trace :=
  walkTrace stepIn fun _ => [head [.circularGreen, .greenArrow .left] (some [10])]

/-- `purpose_device_instruction_on` (violated): A traffic signal head whose record states it directs crosswalk w displays circular_red with green_arrow(left); no pedestrian signal head directs w; a pedestrian steps from the sidewalk into w. -/
def purpose_device_instruction_onTrace : Trace :=
  walkTrace stepIn fun _ => [head redLeft (some [10])]

/-- `purpose_device_instruction_off` (not_applicable): The same crossing and the same step into w, but no traffic signal head directs w: the head governs only the approach lanes, and its record states no crosswalk it directs. -/
def purpose_device_instruction_offTrace : Trace :=
  -- The purpose control holds the scenes of `_on` without any device: no head directs w.
  walkTrace stepIn fun _ => []

/-- A car approaching w from the south along the roadway. -/
def car (k : Nat) : List RoadUser :=
  [Build.user 2 [.motorVehicle] (m 6, m (-25 + 5 * (k : Int))) Build.north (m 5) (cm 230, cm 90, cm 75)]

/-- `no_effect_1_target` (not_applicable): A traffic signal head directing crosswalk w displays circular_red with green_arrow(left) and a pedestrian signal head directing w displays walk; a pedestrian steps into w while a car approaches w: the walk rule applies, this rule's duty is lifted. -/
def no_effect_1_targetTrace : Trace :=
  walkTrace stepIn (fun _ => [head redLeft (some [10]), pedHead .walk false]) car

/-- `no_effect_1_node` (violated): A traffic signal head directing w displays circular_red with green_arrow(left) and the pedestrian signal head directing w displays dont_walk_steady; a pedestrian steps into w: this rule applies, the walk rule does not. -/
def no_effect_1_nodeTrace : Trace :=
  walkTrace stepIn (fun _ => [head redLeft (some [10]), pedHead .dontWalkSteady false]) car

/-- Pedestrian head phases: walk (0–1), dont_walk_flashing with countdown (2–4), steady (5). -/
def phasesCountdown (k : Nat) : Device :=
  if k < 2 then pedHead .walk false
  else if k < 5 then pedHead .dontWalkFlashing true
  else pedHead .dontWalkSteady false

/-- `no_effect_2_complied` (not_applicable): A traffic signal head directing w displays circular_red with green_arrow(right); the pedestrian head directing w shows walk, then dont_walk_flashing with its countdown, then dont_walk_steady when the countdown reaches zero; a pedestrian enters w under walk and leaves the roadway before the countdown reaches zero. -/
def no_effect_2_compliedTrace : Trace :=
  walkTrace [-200, 100, 350, 600, 900, 1050] fun k => [head redRight (some [10]), phasesCountdown k]

/-- `no_effect_2_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the countdown reaches zero, and keeps walking without newly entering w. -/
def no_effect_2_brokenTrace : Trace :=
  walkTrace [-200, 100, 200, 300, 400, 500] fun k => [head redRight (some [10]), phasesCountdown k]

/-- `no_effect_3_complied` (compliant): A traffic signal head directing w displays circular_red with green_arrow(left) and the pedestrian head displays dont_walk_flashing without countdown; a pedestrian who entered w earlier under walk keeps walking across and does not newly enter it. -/
def no_effect_3_compliedTrace : Trace :=
  walkTrace [200, 350, 500] fun _ => [head redLeft (some [10]), pedHead .dontWalkFlashing false]

/-- `no_effect_3_broken` (violated): The same heads; a pedestrian on the sidewalk starts to cross, stepping into w. -/
def no_effect_3_brokenTrace : Trace :=
  walkTrace stepIn fun _ => [head redLeft (some [10]), pedHead .dontWalkFlashing false]

/-- Pedestrian head phases: walk (0–1), dont_walk_flashing without countdown (2–4), steady (5). -/
def phasesNoCountdown (k : Nat) : Device :=
  if k < 2 then pedHead .walk false
  else if k < 5 then pedHead .dontWalkFlashing false
  else pedHead .dontWalkSteady false

/-- `no_effect_4_complied` (compliant): A traffic signal head directing w displays circular_red with green_arrow(left); the pedestrian head shows walk, then dont_walk_flashing without countdown, then dont_walk_steady; a pedestrian enters w under walk, keeps walking during the flashing indication and reaches the far curb before it turns steady. -/
def no_effect_4_compliedTrace : Trace :=
  walkTrace [-200, 100, 350, 600, 950, 1050] fun k => [head redLeft (some [10]), phasesNoCountdown k]

/-- `no_effect_4_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the indication turns steady, and does not newly enter w. -/
def no_effect_4_brokenTrace : Trace :=
  walkTrace [-200, 100, 200, 300, 400, 500] fun k => [head redLeft (some [10]), phasesNoCountdown k]

/-- Pedestrian head phases: walk (0–1), then dont_walk_steady. -/
def phasesSteady (k : Nat) : Device :=
  if k < 2 then pedHead .walk false else pedHead .dontWalkSteady false

/-- `no_effect_5_complied` (compliant): A traffic signal head directing w displays circular_red with green_arrow(left) and the pedestrian head displays dont_walk_steady; a pedestrian who entered w earlier under walk keeps walking and does not newly enter it. -/
def no_effect_5_compliedTrace : Trace :=
  walkTrace [200, 350, 500] fun _ => [head redLeft (some [10]), pedHead .dontWalkSteady false]

/-- `no_effect_5_broken` (violated): The same heads; a pedestrian on the sidewalk steps into w to cross. -/
def no_effect_5_brokenTrace : Trace :=
  walkTrace stepIn fun _ => [head redLeft (some [10]), pedHead .dontWalkSteady false]

/-- `no_effect_6_complied` (compliant): A traffic signal head directing w displays circular_red with green_arrow(right); the pedestrian head shows walk, then dont_walk_steady; a pedestrian who entered w under walk keeps walking toward the far curb. -/
def no_effect_6_compliedTrace : Trace :=
  walkTrace [-200, 100, 250, 400, 550, 700] fun k => [head redRight (some [10]), phasesSteady k]

/-- Enters w under walk at 1 m, walks to 2.5 m, then stands still there for 88 s. -/
def standXs : List Int := [-200, 100] ++ List.replicate 89 250

/-- `no_effect_6_broken` (compliant): The same heads and phases; after the indication turns steady the pedestrian stands still on the roadway within w for longer than the pause time, and does not newly enter w. -/
def no_effect_6_brokenTrace : Trace :=
  walkTrace standXs fun k => [head redRight (some [10]), phasesSteady k]

/-- The pedestrian at `y` cm north on x = 2 m, walking north at 1.7 m/s. -/
def pedNorth (y : Int) : RoadUser :=
  Build.user 1 [.pedestrian] (m 2, cm y) Build.north (cm 170) (cm 30, cm 30, cm 90)

/-- Two-crosswalk trace: the pedestrian, within w throughout, steps north into v at the second
    observation while still overlapping w. Head 100 directs w and shows red with a left arrow. -/
def cornerTrace (devs : List Device) : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [pedNorth (if k = 0 then 120 else 290)] structures2 devs

/-- `branch_5` (compliant): head 100 directs w and v with red and a left arrow; the pedestrian head
    directing v shows walk; the pedestrian, within w, steps into v: v is excluded, w not entered. -/
def branch_5Trace : Trace :=
  cornerTrace [head redLeft (some [10, 11]), pedHead .walk false [11]]

/-- `branch_6` (compliant): as branch_5, the pedestrian head directing v showing dont_walk_flashing
    with its countdown. -/
def branch_6Trace : Trace :=
  cornerTrace [head redLeft (some [10, 11]), pedHead .dontWalkFlashing true [11]]

/-- `branch_7` (compliant): head 100 directs w only (red, left arrow); head 101 directs v and shows
    circular_green with a left arrow; the pedestrian, within w, steps into v. -/
def branch_7Trace : Trace :=
  cornerTrace [head redLeft (some [10]),
    { Build.signal 101 [30] [.circularGreen, .greenArrow .left] with governsCrossing := some [11] }]

/-- `branch_8` (compliant): head 100 directs w only (red, left arrow); head 101 directs v and shows
    circular_red with a straight arrow; the pedestrian, within w, steps into v. -/
def branch_8Trace : Trace :=
  cornerTrace [head redLeft (some [10]),
    { Build.signal 101 [30] [.circularRed, .greenArrow .straight] with governsCrossing := some [11] }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9c"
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
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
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

end TrafficSpecWitness.NRS_484B_307_9c
