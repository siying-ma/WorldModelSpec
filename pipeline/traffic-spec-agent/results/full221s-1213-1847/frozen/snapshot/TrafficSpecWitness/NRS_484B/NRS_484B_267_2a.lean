/-
  Witnesses for NRS_484B_267_2a.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  a straight highway running east, region 102 (x −50…400, y −6…6), with a lane 100
  (y −1.75…1.75) and a shoulder 101 (y 1.75…4.75). The subject s (track 1, a motor vehicle,
  half-extents 2.4 × 0.9 × 0.8 m) drives east in the lane at y = 0, starting at x = 0 at 30 m/s;
  the emergency or official vehicle e (track 2) is on the shoulder at y = 3.2, starting at
  x = 100. Three instants 1 s apart. Under constant velocities the centres close in 4 s or less
  (horizon 8 s) to a closest centre distance of 3.2 m (clearance 5 m). Fog: visibility 60 m, dry,
  daylight, so a 30 m/s speed cannot stop within the visibility (NRS_484B_600_1a violated).
  e is visible from s throughout (measured relation).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 100
def shoulderId : RegionId := 101
def highwayId : RegionId := 102

def structures : List Structure :=
  [ Build.rect highwayId .highway (m (-50)) (m (-6)) (m 400) (m 6)
  , Build.rect laneId .lane (m (-50)) (cm (-175)) (m 400) (cm 175)
  , Build.rect shoulderId .shoulder (m (-50)) (cm 175) (m 400) (cm 475) ]

def fog : Env :=
  { visibility := some (m 60), darkness := some false, precipitation := some false,
    wetRoad := some false, iceOrSnow := some false }

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 80)

/-- The subject at instant k: constant 30 m/s without decelerating. -/
def subjectSteady (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (Units.metres (30 * Int.ofNat k), m 0) Build.east
      (Units.metresPerSecond 30) carExtent)
    (fun kin => { kin with accelLongitudinal := some (Units.metresPerSecondSq 0) })

/-- The subject at instant k decelerating at 2 m/s² from 30 m/s. -/
def subjectBraking (k : Nat) : RoadUser :=
  let ki : Int := Int.ofNat k
  Build.withKin
    (Build.user 1 [.motorVehicle] (Units.metres (30 * ki - ki * ki), m 0) Build.east
      (Units.metresPerSecond (30 - 2 * ki)) carExtent)
    (fun kin => { kin with accelLongitudinal := some (Units.metresPerSecondSq (-2)) })

/-- A police car on the shoulder: moving at 5 m/s, or at rest. -/
def policeCar (k : Nat) (moving : Bool) : RoadUser :=
  let ki : Int := Int.ofNat k
  let u := if moving then
      Build.user 2 [.emergencyVehicle, .motorVehicle] (Units.metres (100 + 5 * ki), cm 320) Build.east
        (Units.metresPerSecond 5) carExtent
    else
      Build.user 2 [.emergencyVehicle, .motorVehicle] (m 100, cm 320) Build.east
        (Units.metresPerSecond 0) carExtent
  { u with emergencyKind := some .police }

def redFrontFlashing : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- Signals of e: the lamp, a hand signal and a turn indicator. -/
def signalsOf (u : RoadUser) (hand : HandSignal) (turn : TurnIndicatorState) : RoadUser :=
  Build.withSignals u (fun sg =>
    { sg with warningLamps := some redFrontFlashing, handSignal := some hand, turnIndicator := some turn })

def visibleRel : List MeasuredRelation :=
  [Build.relation 1 2 (fun r => { r with visible := some true })]

def sceneOf (t : Timestamp) (s e : RoadUser) (devices : List Device := []) : Scene :=
  Build.withRelations (Build.scene t (some 1) [s, e] structures devices (env := fog)) visibleRel

/-- `forbid` (violated): A police car of the authorized emergency vehicle class, red flashing front lamp lit, moves at 5 m/s leaving a crash scene on the shoulder ahead of s; s approaches on the highway at 30 m/s in fog with visibility 60 m, without decelerating, so its speed is not reasonable and proper under NRS_484B_600_1a. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k true) .noSignal .off)

/-- `permit` (compliant): Same, but s decelerates at 2 m/s² as it approaches. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectBraking k) (signalsOf (policeCar k true) .noSignal .off)

/-- `idle` (not_applicable): The police car stands at rest with its lamp lit, showing no hand signal and no turn indicator: it is neither moving nor preparing to move. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k false) .noSignal .off)

/-- `blind` (unknown): As forbid, but the police car's warning lamps are not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k true) .noSignal .off)

/-- `branch_1` (violated): The police car stands at rest, visible from s, with its left turn indicator lit and its red flashing front lamp lit; s approaches on the highway at 30 m/s in fog of visibility 60 m without decelerating. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k false) .noSignal .left)

/-- A police officer governing s's lane, indicating proceed. -/
def officerProceed : Device :=
  { Build.device 10 .humanDirection [laneId] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- `branch_2` (not_applicable): As forbid, but a person in the role police_officer governing s's lane indicates proceed. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k true) .noSignal .off) [officerProceed]

/-- A regulatory agency's official vehicle (no emergency class) on the shoulder, moving at 5 m/s. -/
def regulatoryCar (k : Nat) : RoadUser :=
  let u := Build.user 2 [.officialVehicle, .motorVehicle]
    (Units.metres (100 + 5 * Int.ofNat k), cm 320) Build.east (Units.metresPerSecond 5) carExtent
  { u with officialKind := some .regulatoryAgency }

/-- `branch_3` (violated): As forbid, but e is an official vehicle of a regulatory agency, not an emergency vehicle. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (regulatoryCar k) .noSignal .off)

/-- `branch_4` (violated): The police car stands at rest, visible from s, its driver giving a left hand signal, turn indicator off, red flashing front lamp lit; s approaches at 30 m/s in the fog without decelerating. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (subjectSteady k) (signalsOf (policeCar k false) .left .off)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2a"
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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_2a
