/-
  Witnesses for NRS_484B_307_4b.

  Geometry (the witness's own figures, nowhere in the rule): a roadway (100) runs east–west,
  x ∈ [-60, 60] m, y ∈ [0, 8] m; a crosswalk w (101) crosses it north–south at x ∈ [-2, 2] m; the
  near sidewalk (102) is y ∈ [-4, 0] m, the far sidewalk (103) y ∈ [8, 12] m. The pedestrian
  (track 1, half-extents 0.3 × 0.3 × 0.9 m) walks north along x = 0 at 2 m/s, sampled every
  second: at y = -1 m it is on the near sidewalk only, at y = 1 … 7 m within w (and the roadway),
  at y = 9 m on the far sidewalk only. The traffic signal head is device 10, whose record states
  it directs w (`governsCrossing = [101]`); the pedestrian signal head, where present, is
  device 20 directing w. In the no_effect_1 pair a car (track 2) approaches from the east on the
  roadway at y = 2 m, 32–40 m from the crosswalk.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadwayId : RegionId := 100
def crosswalkId : RegionId := 101

def structures : List Structure :=
  [ Build.rect 100 .roadway (m (-60)) (m 0) (m 60) (m 8)
  , { Build.rect 101 .crosswalk (m (-2)) (m 0) (m 2) (m 8) with marked := some true }
  , Build.rect 102 .sidewalk (m (-60)) (m (-4)) (m 60) (m 0)
  , Build.rect 103 .sidewalk (m (-60)) (m 8) (m 60) (m 12) ]

/-- The pedestrian at `y` cm north of the near kerb, walking north at `v` cm/s. -/
def ped (yCm vCm : Int) : RoadUser :=
  Build.user 1 [.pedestrian] (m 0, cm yCm) Build.north (cm vCm) (cm 30, cm 30, cm 90)

/-- A car approaching the crosswalk from the east, `x` m east of it, at 4 m/s. -/
def car (x : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (m x, m 2) Build.west (m 4) (cm 225, cm 90, cm 75)

/-- The traffic signal head directing w, showing `ind`. -/
def tsig (ind : List SignalIndication) : Device :=
  { Build.signal 10 [] ind with governsCrossing := some [crosswalkId] }

/-- The pedestrian signal head directing w. -/
def phead (st : PedSignalState) (cd : Bool) : Device :=
  { Build.device 20 .pedestrianSignal [] with
      pedState := some st, countdown := some cd, governsCrossing := some [crosswalkId] }

/-- A trace at 1 s spacing: the pedestrian at the listed positions (cm) and speeds (cm/s), the
    devices of each instant. -/
def walk (ys : List (Int × Int)) (devs : Nat → List Device) (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace ys.length 0 (Units.seconds 1) fun k t =>
    let (y, v) := ys.getD k (0, 0)
    Build.scene t (some 1) (ped y v :: others k) structures (devs k)

/-- Steps from the near sidewalk into w. -/
def stepIn : List (Int × Int) := [(-100, 200), (100, 200), (300, 200)]
/-- Already within w, walking on. -/
def within : List (Int × Int) := [(100, 200), (300, 200), (500, 200)]

def gal : SignalIndication := .greenArrow .left
def gar : SignalIndication := .greenArrow .right

/-- `forbid` (violated): A traffic signal head directing crosswalk w displays green_arrow(left) and nothing else; no pedestrian signal head directs w. A pedestrian standing on the sidewalk at w steps into w: its footprint overlaps w and did not at the previous observation. -/
def forbidTrace : Trace := walk stepIn fun _ => [tsig [gal]]

/-- `permit` (compliant): The same head displays green_arrow(left) alone; a pedestrian who entered w earlier is still walking within w and does not enter it at the observation. -/
def permitTrace : Trace := walk within fun _ => [tsig [gal]]

/-- `idle` (not_applicable): The head directing w displays circular_green; a pedestrian steps into w. -/
def idleTrace : Trace := walk stepIn fun _ => [tsig [.circularGreen]]

/-- `blind` (unknown): A head displaying green_arrow(right) alone stands at the crossing and a pedestrian steps into w, but which crosswalks the head directs is not observed. -/
def blindTrace : Trace :=
  walk stepIn fun _ => [{ Build.signal 10 [] [gar] with governsCrossing := none }]

/-- `branch_1` (not_applicable): The traffic signal head directing w displays green_arrow(left) alone and a pedestrian signal head directing w displays walk; a pedestrian steps into w: another device permits it to proceed. -/
def branch_1Trace : Trace := walk stepIn fun _ => [tsig [gal], phead .walk false]

/-- `branch_2` (not_applicable): The traffic signal head directing w displays green_arrow(right) alone and a pedestrian signal head directing w displays dont_walk_flashing with its countdown; a pedestrian steps into w. -/
def branch_2Trace : Trace := walk stepIn fun _ => [tsig [gar], phead .dontWalkFlashing true]

/-- `branch_3` (not_applicable): the head directing w shows green_arrow(left) together with
    circular_red — not a turn arrow alone; a pedestrian steps into w. -/
def branch_3Trace : Trace := walk stepIn fun _ => [tsig [gal, .circularRed]]

/-- `branch_4` (not_applicable): the head directing w shows green_arrow(straight) alone — no turn
    arrow; a pedestrian steps into w. -/
def branch_4Trace : Trace := walk stepIn fun _ => [tsig [.greenArrow .straight]]

/-- `branch_5` (violated): the head directing w shows green_arrow(u_turn) alone; a pedestrian
    steps into w. -/
def branch_5Trace : Trace := walk stepIn fun _ => [tsig [.greenArrow .uTurn]]

/-- Two crosswalks: w (101) as above and a second one, v (104), x ∈ [2, 10] m, y ∈ [0, 4] m,
    abutting w's east side. The traffic signal head directs both; the pedestrian signal head
    directs w only. The pedestrian walks west within v at 1 m/s (x = 4, 3, 2 m, y = 2 m) and at
    x = 2 m its body overlaps w as well: it enters w while staying in v. -/
def twoCrossings (pedHead : Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let x : Int := 400 - 100 * (Int.ofNat k)
    Build.scene t (some 1)
      [Build.user 1 [.pedestrian] (cm x, m 2) Build.west (cm 100) (cm 30, cm 30, cm 90)]
      (structures ++ [{ Build.rect 104 .crosswalk (m 2) (m 0) (m 10) (m 4) with marked := some true }])
      [{ Build.signal 10 [] [gal] with governsCrossing := some [crosswalkId, 104] }, pedHead]

/-- `branch_6` (compliant): the pedestrian, within crosswalk v (arrow alone, no pedestrian head),
    steps onto crosswalk w, whose pedestrian head shows walk: that entry is permitted, and v is
    not newly entered. -/
def branch_6Trace : Trace := twoCrossings (phead .walk false)

/-- `branch_7` (compliant): as branch_6, w's pedestrian head shows dont_walk_flashing with its
    countdown: the entry onto w is permitted. -/
def branch_7Trace : Trace := twoCrossings (phead .dontWalkFlashing true)

/-- `branch_8` (violated): as branch_6, w's pedestrian head shows dont_walk_flashing without
    countdown: the entry onto w is not permitted. -/
def branch_8Trace : Trace := twoCrossings (phead .dontWalkFlashing false)

/-- `purpose_device_instruction_on` (violated): A traffic signal head whose record states it directs crosswalk w displays green_arrow(right) alone; no pedestrian signal head directs w; a pedestrian steps from the sidewalk into w. -/
def purpose_device_instruction_onTrace : Trace := walk stepIn fun _ => [tsig [gar]]

/-- `purpose_device_instruction_off` (not_applicable): The same crossing and the same step into w, but no traffic signal head directs w: the head at the corner governs only the approach lanes, and its record states no crosswalk it directs. (The purpose control requires the paired witness to hold no device at all: no head directs w.) -/
def purpose_device_instruction_offTrace : Trace := walk stepIn fun _ => []

/-- `no_effect_1_target` (not_applicable): A traffic signal head directing crosswalk w displays green_arrow(left) alone and a pedestrian signal head directing w displays walk; a pedestrian steps into w while a car turning left approaches w: the walk rule applies, this rule's duty is lifted. -/
def no_effect_1_targetTrace : Trace :=
  walk stepIn (fun _ => [tsig [gal], phead .walk false]) (fun k => [car (40 - 4 * k)])

/-- `no_effect_1_node` (violated): A traffic signal head directing w displays green_arrow(left) alone and the pedestrian signal head directing w displays dont_walk_steady; a pedestrian steps into w: this rule applies, the walk rule does not. -/
def no_effect_1_nodeTrace : Trace :=
  walk stepIn (fun _ => [tsig [gal], phead .dontWalkSteady false]) (fun k => [car (40 - 4 * k)])

/-- Phases walk, walk, flashing with countdown ×3, steady. -/
def phases2 (k : Nat) : List Device :=
  [tsig [gar], if k < 2 then phead .walk false else if k < 5 then phead .dontWalkFlashing true
               else phead .dontWalkSteady false]

/-- `no_effect_2_complied` (not_applicable): A traffic signal head directing w displays green_arrow(right) alone; the pedestrian head directing w shows walk, then dont_walk_flashing with its countdown, then dont_walk_steady when the countdown reaches zero; a pedestrian enters w under walk and leaves the roadway before the countdown reaches zero. -/
def no_effect_2_compliedTrace : Trace :=
  walk [(-100, 200), (100, 200), (300, 200), (500, 200), (700, 200), (900, 200)] phases2

/-- `no_effect_2_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the countdown reaches zero, and keeps walking without newly entering w. -/
def no_effect_2_brokenTrace : Trace :=
  walk [(-100, 100), (0, 100), (100, 100), (200, 100), (300, 100), (400, 100)] phases2

/-- `no_effect_3_complied` (compliant): A traffic signal head directing w displays green_arrow(left) alone and the pedestrian head displays dont_walk_flashing without countdown; a pedestrian who entered w earlier under walk keeps walking across and does not newly enter it. -/
def no_effect_3_compliedTrace : Trace := walk within fun _ => [tsig [gal], phead .dontWalkFlashing false]

/-- `no_effect_3_broken` (violated): The same heads; a pedestrian on the sidewalk starts to cross, stepping into w. -/
def no_effect_3_brokenTrace : Trace := walk stepIn fun _ => [tsig [gal], phead .dontWalkFlashing false]

/-- Phases walk, walk, flashing without countdown ×3, steady. -/
def phases4 (k : Nat) : List Device :=
  [tsig [gal], if k < 2 then phead .walk false else if k < 5 then phead .dontWalkFlashing false
               else phead .dontWalkSteady false]

/-- `no_effect_4_complied` (compliant): A traffic signal head directing w displays green_arrow(left) alone; the pedestrian head shows walk, then dont_walk_flashing without countdown, then dont_walk_steady; a pedestrian enters w under walk, keeps walking during the flashing indication and reaches the far curb before it turns steady. -/
def no_effect_4_compliedTrace : Trace :=
  walk [(-100, 200), (100, 200), (300, 200), (500, 200), (700, 200), (900, 200)] phases4

/-- `no_effect_4_broken` (compliant): The same heads and phases; the pedestrian is still on the roadway within w when the indication turns steady, and does not newly enter w. -/
def no_effect_4_brokenTrace : Trace :=
  walk [(-100, 100), (0, 100), (100, 100), (200, 100), (300, 100), (400, 100)] phases4

/-- `no_effect_5_complied` (compliant): A traffic signal head directing w displays green_arrow(left) alone and the pedestrian head displays dont_walk_steady; a pedestrian who entered w earlier under walk keeps walking and does not newly enter it. -/
def no_effect_5_compliedTrace : Trace := walk within fun _ => [tsig [gal], phead .dontWalkSteady false]

/-- `no_effect_5_broken` (violated): The same heads; a pedestrian on the sidewalk steps into w to cross. -/
def no_effect_5_brokenTrace : Trace := walk stepIn fun _ => [tsig [gal], phead .dontWalkSteady false]

/-- Phases walk, walk, then steady. -/
def phases6 (k : Nat) : List Device :=
  [tsig [gar], if k < 2 then phead .walk false else phead .dontWalkSteady false]

/-- `no_effect_6_complied` (compliant): A traffic signal head directing w displays green_arrow(right) alone; the pedestrian head shows walk, then dont_walk_steady; a pedestrian who entered w under walk keeps walking toward the far curb. -/
def no_effect_6_compliedTrace : Trace :=
  walk [(-100, 200), (100, 200), (300, 200), (500, 200)] phases6

/-- `no_effect_6_broken` (compliant): The same heads and phases; after the indication turns steady the pedestrian stands still on the roadway within w for longer than the pause time, and does not newly enter w. (It stands at y = 3 m from the third second for 90 s.) -/
def no_effect_6_brokenTrace : Trace :=
  walk ([(-100, 200), (100, 200), (300, 200)] ++ (List.range 90).map fun _ => (300, 0)) phases6

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_4b"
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
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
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

end TrafficSpecWitness.NRS_484B_307_4b
