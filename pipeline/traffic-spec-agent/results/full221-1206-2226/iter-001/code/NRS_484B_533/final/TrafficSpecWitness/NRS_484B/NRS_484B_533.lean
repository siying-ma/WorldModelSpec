/-
  Witnesses for NRS_484B_533.

  Geometry (the witness's own figures, none of them in the rule): a highway region 10 (x ∈ [−10, 10],
  y ∈ [−50, 50]); a curb strip 11 (road edge, x ∈ [1.2, 1.4]) on the right of the car and a road edge
  12 (x ∈ [−8.2, −8.0]) on its left, both lying on highway 10. The car, track 1, stands at the origin
  heading north (half-length 2.25 m, half-width 0.9 m), so the curb is 1.2 m right of its reference
  point (0.3 m from its body) and the opposite edge 8 m left. The grade is 5 % (0 in `idle`),
  the occupant count 0, no door open; three observations 1 s apart. Steering is left positive:
  −20° is turned right toward the curb, +20° left, 0 straight.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_533
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_533

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.rect 10 .highway (m (-10)) (m (-50)) (m 10) (m 50)
  , { Build.rect 11 .roadEdge (cm 120) (m (-50)) (cm 140) (m 50) with ways := some [10] }
  , { Build.rect 12 .roadEdge (cm (-820)) (m (-50)) (cm (-800)) (m 50) with ways := some [10] } ]

/-- The car: its speed, engine, parking brake, steering angle and the grade under it. -/
def car (speed : Q) (engine brake : Bool) (steer : Q) (grade : Q) (y : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (Q.zero, y) Build.north speed (cm 225, cm 90, cm 75) with
      occupants := some 0
      roadGrade := some grade
      kin := { (Build.user 1 [.motorVehicle] (Q.zero, y) Build.north speed (cm 225, cm 90, cm 75)).kin with
               steerAngle := some steer
               engineRunning := some engine
               parkingBrake := some brake }
      sig := { doorsOpen := some [] } }

def standingTrace (engine brake : Bool) (steer grade : Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car Q.zero engine brake steer grade Q.zero] structures []

/-- `forbid` (violated): An unoccupied car stands on a 5 % grade with its engine running, parking brake set and wheels straight. -/
def forbidTrace : Trace := standingTrace true true Q.zero (Units.percent 5)

/-- `permit` (compliant): An unoccupied car stands on a 5 % grade, engine off, parking brake set, front wheels turned 20 degrees to the right toward the curb 0.3 m to its right; the opposite edge is 8 m to its left. -/
def permitTrace : Trace := standingTrace false true (Units.degrees (-20)) (Units.percent 5)

/-- `idle` (not_applicable): An unoccupied car stands on a level road (grade 0). -/
def idleTrace : Trace := standingTrace true true Q.zero Q.zero

/-- `blind` (unknown): As forbid, but the occupant count is not observed. -/
def blindTrace : Trace := standingTrace true true Q.zero (Units.percent 5)

/-- `branch_1` (violated): As permit, but the wheels are turned to the left, away from the nearer edge. -/
def branch_1Trace : Trace := standingTrace false true (Units.degrees 20) (Units.percent 5)

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car stands unattended on the grade unsecured. -/
def purpose_standing_or_parking_haltTrace : Trace := standingTrace true true Q.zero (Units.percent 5)

/-- `purpose_standing_or_parking_move` (not_applicable): Same scene, but the car moves at 3 m/s with no occupant reported. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (Units.metresPerSecond 3) true true Q.zero (Units.percent 5) (Units.metres (3 * Int.ofNat k))]
      structures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_533"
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
  , witness "blind" blindTrace (.unknown []) ["ru.occupant_count"]
  , witness "branch_1" branch_1Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_533
