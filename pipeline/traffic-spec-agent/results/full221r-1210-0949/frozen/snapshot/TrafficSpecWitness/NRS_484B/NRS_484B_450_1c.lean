/-
  Witnesses for NRS_484B_450_1c.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - Intersection 10: a square box; the subject (track 1) heads east in the southern half
    (y = -1.75 m), a car of 4.6 m × 1.8 m or a long vehicle of 12 m × 2.5 m.
  - Device scenes: intersection 10 spans x ∈ [-20, 0]; lane 11 (eastbound, y ∈ [-3.5, 0]) runs
    from x = 0 to the next intersection 12 it enters; stop line 13 and crosswalk 14 mark lane 11's
    entrance into 12. The long vehicle at x = 2 covers x ∈ [-4, 8]: its tail in intersection 10, its
    nose in lane 11, waiting at the mark of the next junction.
  - Instants: three observations 0.5 s apart.
  - Other road users: an oncoming car (track 2) at 10 m/s, 2 m to the side (closest approach 2 m
    within 2 s), or a car queued 2.4 m ahead in the subject's path.
  - The law witness reads a small rule of its own: a flagger's stop direction requires a halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 500
def car : Q × Q × Q := (cm 230, cm 90, cm 75)
def longVehicle : Q × Q × Q := (m 6, cm 125, m 2)
def laneY : Q := cm (-175)

/-- Intersection 10, a 20 m box about the origin. -/
def box : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)

/-- The subject at rest at the centre of the box. -/
def restingCar : RoadUser := Build.user 1 [.motorVehicle] (m 0, laneY) Build.east Q.zero car

/-- The subject driving east through the box at 10 m/s. -/
def drivingCar (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-5 + 5 * (k : Int)), laneY) Build.east (Units.metresPerSecond 10) car

/-- Device-scene layout: intersection 10 behind, lane 11 entering intersection 12 ahead. -/
def boxBehind : Structure := Build.rect 10 .intersection (m (-20)) (m (-10)) (m 0) (m 10)
def approach (len : Int) : Structure :=
  Build.lane 11 [(m 0, cm (-350)), (m len, cm (-350)), (m len, m 0), (m 0, m 0)] Build.east
    (enters := some 12)
def boxAhead (x0 : Int) : Structure := Build.rect 12 .intersection (m x0) (m (-10)) (m (x0 + 20)) (m 10)
def stopLine (x0 : Int) : Structure :=
  { Build.rect 13 .stopLine (m x0) (cm (-350)) (Q.add (m x0) (cm 30)) (m 0) with
      entranceOf := [11], entranceObserved := true }
def crosswalk (x0 : Int) : Structure :=
  { Build.rect 14 .crosswalk (m x0) (m (-10)) (m (x0 + 3)) (m 10) with
      entranceOf := [11], entranceObserved := true }
def restingLong : RoadUser := Build.user 1 [.motorVehicle] (m 2, laneY) Build.east Q.zero longVehicle

def person (id : Nat) (role : HumanRole) (governs : List Nat) : Device :=
  { Build.device id .humanDirection governs with humanRole := some role, humanIndication := some .stop }

/-- `forbid` (violated): s is at rest within an intersection; no other road user, police officer or device is in the scene and no rule requires it to halt, so the duty binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingCar] [box] []

/-- `permit` (compliant): s drives through the intersection without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [drivingCar k] [box] []

/-- `idle` (not_applicable): s is at rest in a lane short of the intersection; its footprint overlaps no intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m (-20), laneY) Build.east Q.zero car]
      [box, Build.rect 11 .lane (m (-40)) (cm (-350)) (m (-10)) (m 0)]
      []

/-- `blind` (unknown): s is within the intersection, its speed unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s, waiting to turn left, is at rest within the intersection while an oncoming vehicle approaches it within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, cm (-75)) Build.east Q.zero car
      , Build.user 2 [.motorVehicle] (m (20 - 5 * (k : Int)), cm 125) Build.west
          (Units.metresPerSecond 10) car ]
      [box] []

/-- `branch_2` (compliant): s is at rest within the intersection while a police officer's stop direction governs the intersection. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingCar] [box] [person 30 .policeOfficer [10]]

/-- `branch_3` (compliant): a long vehicle's tail is in intersection 10, its nose 3 m short of the stop line of the lane it occupies, whose signal shows circular red. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingLong]
      [boxBehind, approach 20, boxAhead 20, stopLine 11]
      [Build.signal 20 [11] [.circularRed]]

/-- `branch_4` (compliant): as branch_3, a stop sign governing the lane and its nose 2 m short of the crosswalk marking the lane's entrance; no stop line. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingLong]
      [boxBehind, approach 20, boxAhead 20, crosswalk 10]
      [Build.sign 20 .stopSign [11]]

/-- `branch_5` (compliant): as branch_3, a flashing red signal governing a short lane and its nose 4 m short of the intersection the lane enters; no stop line or crosswalk. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingLong]
      [boxBehind, approach 12, boxAhead 12]
      [Build.signal 20 [11] [.flashingRed]]

/-- `branch_6` (compliant): s is at rest within the intersection queued 2.4 m behind a halted car in its path ahead. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1)
      [restingCar, Build.user 2 [.motorVehicle] (m 7, laneY) Build.east Q.zero car]
      [box] []

/-- `branch_7` (compliant): s is at rest within the intersection while a flagger's stop direction governs it; a rule of the set requires the halt. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingCar] [box] [person 30 .flagger [10]]

/-- `branch_8` (violated): the signal governing s's lane shows circular red, but s has halted past the stop line, inside the intersection the lane enters. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m 21, laneY) Build.east Q.zero car]
      [approach 20, boxAhead 20, stopLine 17]
      [Build.signal 20 [11] [.circularRed]]

/-- `branch_9` (violated): a stop sign governs s's lane; s's tail is in intersection 10 and its nose stands on the crosswalk marking the lane's entrance. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) [restingLong]
      [boxBehind, approach 20, boxAhead 20, stopLine 4, crosswalk 6]
      [Build.sign 20 .stopSign [11]]

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest within an intersection; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving through the intersection without halting. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- The set `requiredBy` ranges over here: a flagger's stop direction requires a halt. -/
def flaggerStop : Formula :=
  .existsDevice (.lit "human_direction") "f"
    (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
      (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] []))
def memberAtRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
def flaggerRule : Rule :=
  { id := "W_NRS_484B_450_1c_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := flaggerStop
    obligation := memberAtRest
    cases := [ { name := "halt_for_flagger", kind := .requires .halt, shown := memberAtRest } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1c
