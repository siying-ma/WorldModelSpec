/-
  Witnesses for LVMC_11_52_130_A5.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - highway region 10: x −60…60 m, y −4…8 m; sidewalk 11: y −4…0 m (south side).
  - curb lane 12: y 0…3.5 m, eastbound; lane 13: y 3.5…7 m, eastbound. Both run x −60…60 m,
    or, in the intersection scenes, end at x = 4 m where lane 12 enters intersection 32.
  - the chute 20: obstruction of kind sidewalk_elevator_or_chute, x −1…1 m, y −1.5…−0.5 m.
  - subject 1: a motor vehicle, half-extents 2.25 × 0.9 × 0.75 m, heading east, doors closed.
    Abreast of the chute at (0, 1.5): gap along 0, ground distance 1.1 m (reach 3.5 m).
    At (4.05, 1.5): gap along 0.8 m (< 5 ft = 1.524 m), distance ≈ 1.36 m.
    At (5.75, 1.5): gap along 2.5 m (> 5 ft), distance ≈ 2.73 m.
    At (0, 5.25) in lane 13: gap along 0, distance 4.85 m (> reach).
  - moving witnesses: 8 m/s, x = −8, 0, 8 m at t = 0, 1, 2 s (abreast at t = 1 s).
  - set member: a small rule requiring a halt where another road user within 30 m shows a
    flashing red warning lamp (a school bus); it holds only in branch_5.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A5
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A5

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library the rule-set operator reads in these witnesses: a halt is required where another
    road user within 30 m shows a flashing red warning lamp (a school bus loading). -/
def memberSchoolBus : Rule :=
  { id := "WITNESS_MEMBER_HALT_FOR_SCHOOL_BUS"
    laws := ["witness member: halt for a school bus showing flashing red lamps"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsUser "b"
        (.and (.not (.same (.var "b") (.var "s")))
          (.and (.cmp (.measure "rel_centre_distance" [.var "s", .var "b"]) .le
                  (.lit (Units.metres 30) .metre))
            (.atom "sig_warning_lamp" [.var "b", .lit "red", .lit "flashing"] [])))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_school_bus"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject, doors closed. -/
def subj (x y : Q) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, y) Build.east speed halfCar)
    fun g => { g with doorsOpen := some [] }

def atRest (x y : Q) : RoadUser := subj x y Q.zero

/-- Moving at 8 m/s, abreast of the chute at k = 1. -/
def moving (k : Nat) : RoadUser := subj (m (8 * (Int.ofNat k) - 8)) (cm 150) (Units.metresPerSecond 8)

def highway : Structure := Build.rect 10 .highway (m (-60)) (m (-4)) (m 60) (m 8)
def sidewalk : Structure := Build.rect 11 .sidewalk (m (-60)) (m (-4)) (m 60) (m 0)

def lane1 (xEnd : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 12 [(m (-60), m 0), (xEnd, m 0), (xEnd, cm 350), (m (-60), cm 350)] Build.east
    (enters := enters)
def lane2 (xEnd : Q) : Structure :=
  Build.lane 13 [(m (-60), cm 350), (xEnd, cm 350), (xEnd, m 7), (m (-60), m 7)] Build.east

def chute : Structure :=
  { Build.rect 20 .obstruction (m (-1)) (cm (-150)) (m 1) (cm (-50)) with
    obstructionKind := some .sidewalkElevatorOrChute }

/-- The straight street with the chute. -/
def street : List Structure := [highway, sidewalk, lane1 (m 60), lane2 (m 60), chute]

/-- The street ending at an intersection at x = 4 m (lane 12 enters it). -/
def junctionBase : List Structure :=
  [highway, sidewalk, lane1 (m 4) (some 32), lane2 (m 4), chute]

def scene1 (t : Timestamp) (users : List RoadUser) (structs : List Structure)
    (devs : List Device := []) : Scene :=
  Build.scene t (some 1) users structs devs

/-- `forbid` (violated): The subject, a vehicle, is at rest at the curb abreast of a sidewalk_elevator_or_chute obstruction in the sidewalk, its body within the frontage reach of it; no other road user, device or officer is in the scene: violated on the subject alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] street

/-- `permit` (compliant): The subject drives along the curb lane past the chute at a speed well above the halt tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scene1 t [moving k] street

/-- `idle` (not_applicable): The subject is at rest at the curb with no sidewalk_elevator_or_chute obstruction in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] [highway, sidewalk, lane1 (m 60), lane2 (m 60)]

/-- `blind` (unknown): The subject is at rest at the curb near the chute, but the source does not observe its speed, so whether it is at rest is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] street

/-- `branch_1` (not_applicable): The subject is at rest abreast of the chute; another vehicle on the highway is at rest directly in its path ahead, the gap between the bodies below the standstill gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t
      [ atRest (m 0) (cm 150)
      , Build.withSignals (Build.user 2 [.motorVehicle] (cm 650, cm 150) Build.east Q.zero halfCar)
          fun g => { g with warningLamps := some [] } ]   -- gap 2 m
      street

/-- `branch_2` (violated): The subject is at rest at the curb, not abreast of the chute but within five feet of it along its lane, within the frontage reach. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (cm 405) (cm 150)] street

/-- `branch_3` (not_applicable): The subject is at rest at the curb farther than five feet along its lane from the chute. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (cm 575) (cm 150)] street

/-- `branch_4` (not_applicable): at rest abreast of the chute but in the far lane, beyond the frontage reach. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 525)] street

/-- `branch_5` (not_applicable): at rest abreast of the chute while a school bus in the next lane ahead shows flashing red lamps: a rule of the library requires the halt. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t
      [ atRest (m 0) (cm 150)
      , Build.withSignals
          (Build.user 2 [.bus, .schoolBus, .motorVehicle] (m 10, cm 525) Build.east Q.zero
            (cm 600, cm 125, cm 150))
          fun g => { g with warningLamps := some [{ colour := .red, mode := .flashing, facing := .rear }] } ]
      street

/-- `branch_6` (not_applicable): a police officer directing stop governs the curb lane the subject halts in. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] street
      [ { Build.device 50 .humanDirection [12] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_7` (not_applicable): a stop sign governs the curb lane; the subject halts 0.75 m short of the stop line marking that lane's entrance. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)]
      (junctionBase ++
        [ Build.rect 32 .intersection (m 4) (m 0) (m 20) (m 7)
        , { Build.rect 30 .stopLine (cm 300) (m 0) (cm 330) (cm 350) with
            entranceOf := [12], entranceObserved := true } ])
      [ Build.sign 51 .stopSign [12] ]

/-- `branch_8` (not_applicable): a signal showing circular red governs the curb lane; the subject halts 1.75 m short of the crosswalk marking that lane's entrance. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)]
      (junctionBase ++
        [ Build.rect 32 .intersection (m 7) (m 0) (m 20) (m 7)
        , { Build.rect 31 .crosswalk (m 4) (m 0) (m 7) (m 7) with
            entranceOf := [12], entranceObserved := true } ])
      [ Build.signal 52 [12] [.circularRed] ]

/-- `branch_9` (not_applicable): a signal showing a red arrow governs the curb lane, which no stop line or crosswalk marks; the subject halts 1.75 m short of the intersection the lane enters. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)]
      (junctionBase ++
        [ Build.rect 32 .intersection (m 4) (m 0) (m 20) (m 7)
        , { Build.rect 30 .stopLine (cm 300) (cm 350) (cm 330) (m 7) with
            entranceOf := [13], entranceObserved := true }
        , { Build.rect 31 .crosswalk (m 20) (m 0) (m 23) (m 7) with
            entranceOf := [], entranceObserved := true } ])
      [ Build.signal 52 [12] [.redArrow .straight] ]

def railCrossing : Structure := Build.rect 33 .railwayCrossing (m 8) (m (-4)) (m 12) (m 8)

/-- `branch_10` (not_applicable): railway lights flash for the curb lane; the subject halts short of the crossing. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] (street ++ [railCrossing])
      [ { Build.device 53 .railwaySignalOrGate [12] with
          railLights := some .flashing, gate := some .up } ]

/-- `branch_11` (not_applicable): the railway gate is down for the curb lane, its lights dark; the subject halts short of the crossing. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] (street ++ [railCrossing])
      [ { Build.device 53 .railwaySignalOrGate [12] with
          railLights := some .dark, gate := some .down } ]

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [atRest (m 0) (cm 150)] street

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scene1 t [moving k] street

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (members : List Rule := [memberSchoolBus]) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A5"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A5
