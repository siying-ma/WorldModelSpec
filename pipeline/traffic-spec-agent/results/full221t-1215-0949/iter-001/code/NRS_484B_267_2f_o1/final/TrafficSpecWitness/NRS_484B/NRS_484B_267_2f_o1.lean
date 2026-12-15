/-
  Witnesses for NRS_484B_267_2f_o1.

  Geometry (the witness's own figures, none of them in the rule): a straight eastbound lane 10,
  x ∈ [0, 300] m, y ∈ [0, 3.5] m, entering no intersection, with a paved shoulder 11 to its right
  (y ∈ [-3, 0]). s is track 1 (a motor vehicle, half-extents 2 m × 0.8 m), e is track 2 (half-extents
  3 m × 0.8 m). Three observations, 1 s apart.

  - forbid: s at x = 40 + 10k m, 10 m/s, y = 1.75; e (emergency vehicle, red flashing front lamp)
    behind it in the lane at x = 25k m, 25 m/s: the gap 40, 25, 10 m closes at 15 m/s, closest
    approach on the lane's axis (0 m) within 2.7 s or less; s keeps driving.
  - permit: s at rest at the right edge of the lane (x = 60, y = 0.9); e passes along the left of
    the lane (y = 2.6) at 15 m/s from x = 0: closest approach 1.7 m within 4 s; the approach holds
    from the first observation, so it never rises.
  - idle: s alone.
  - blind: forbid with e's warning lamps unobserved.
  - branch_1: e at rest on the shoulder at x = 90, facing west toward s, lamp lit; s drives at
    10 m/s in the lane.
  - branch_2: forbid with e an official vehicle of a regulatory agency (no emergency vehicle).
  - branch_3: forbid with a police officer directing traffic in lane 10, which s occupies.
  - branch_4: e ahead of s, both eastbound, e at 5 m/s, s at 15 m/s closing on it: s is not ahead
    of e, so e does not approach s's vehicle.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2f_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2f_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneL : Structure :=
  Build.lane 10 [(m 0, m 0), (m 300, m 0), (m 300, cm 350), (m 0, cm 350)] Build.east
    (entersNone := true)

def shoulderS : Structure :=
  { Build.rect 11 .shoulder (m 0) (m (-3)) (m 300) (m 0) with paved := some true }

def lampsLit : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

def police : Device :=
  { Build.device 20 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def sUser (x y : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east v (m 2, cm 80, cm 75)

def eUser (classes : List RoadUserClass) (official : Bool) (x y : Q) (heading : Vec) (v : Q)
    (lamps : Option (List WarningLamp)) : RoadUser :=
  let u := Build.withSignals (Build.user 2 classes (x, y) heading v (m 3, cm 80, cm 100))
    (fun g => { g with warningLamps := lamps, turnIndicator := some .off,
                       handSignal := some .noSignal })
  if official then { u with officialKind := some .regulatoryAgency } else u

def visibleSE : List MeasuredRelation :=
  [Build.relation 1 2 (fun r => { r with visible := some true })]

def sceneWith (t : Timestamp) (users : List RoadUser) (devices : List Device := []) : Scene :=
  Build.withRelations (Build.scene t (some 1) users [laneL, shoulderS] devices)
    (if users.length > 1 then visibleSE else [])

/-- The forbid geometry, with e's classes, official kind, lamps and devices varied. -/
def chaseTrace (classes : List RoadUserClass) (official : Bool) (lamps : Option (List WarningLamp))
    (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [ sUser (m (40 + 10 * (k : Int))) (cm 175) (Units.metresPerSecond 10)
      , eUser classes official (m (25 * (k : Int))) (cm 175) Build.east (Units.metresPerSecond 25) lamps ]
      devices

/-- `forbid` (violated): e, of the authorized emergency vehicle aggregate, moves with a lit red flashing front warning lamp behind s in s's lane, s ahead of e along e's heading; s and e approach each other within p.siren_warning_horizon to below p.siren_warning_clearance; s keeps driving in its lane at speed, neither yielding nor moving toward the right-hand edge, so NRS_484B_267_1a is violated; no police officer's direction governs. -/
def forbidTrace : Trace := chaseTrace [.emergencyVehicle] false (some lampsLit)

/-- `permit` (compliant): the forbid scene, but s has moved to a position at the right-hand edge clear of any intersection and is at rest there, complying with NRS_484B_267_1a, NRS_484B_267_1b_o1, NRS_484B_267_1b_o2 and NRS_484B_267_1c. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [ sUser (m 60) (cm 90) Q.zero
      , eUser [.emergencyVehicle] false (m (15 * (k : Int))) (cm 260) Build.east
          (Units.metresPerSecond 15) (some lampsLit) ]

/-- `idle` (not_applicable): s travels a lane alone; no other road user is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [ sUser (m (40 + 10 * (k : Int))) (cm 175) (Units.metresPerSecond 10) ]

/-- `blind` (unknown): the forbid scene with e's warning lamps unobserved. -/
def blindTrace : Trace := chaseTrace [.emergencyVehicle] false none

/-- `branch_1` (not_applicable): e, with its lamp lit, is at rest on the shoulder ahead of s: it approaches nobody, so clause (1) does not apply. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [ sUser (m (40 + 10 * (k : Int))) (cm 175) (Units.metresPerSecond 10)
      , eUser [.emergencyVehicle] false (m 90) (cm (-150)) Build.west Q.zero (some lampsLit) ]

/-- `branch_2` (violated): the forbid scene with e an official vehicle of a regulatory agency. -/
def branch_2Trace : Trace := chaseTrace [.officialVehicle] true (some lampsLit)

/-- `branch_3` (not_applicable): the forbid scene, a police officer directing traffic in s's lane. -/
def branch_3Trace : Trace := chaseTrace [.emergencyVehicle] false (some lampsLit) [police]

/-- `branch_4` (not_applicable): e moves ahead of s, s closing on it from behind: e does not approach s. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [ sUser (m (15 * (k : Int))) (cm 175) (Units.metresPerSecond 15)
      , eUser [.emergencyVehicle] false (m (40 + 5 * (k : Int))) (cm 175) Build.east
          (Units.metresPerSecond 5) (some lampsLit) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2f_o1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_267_2f_o1
