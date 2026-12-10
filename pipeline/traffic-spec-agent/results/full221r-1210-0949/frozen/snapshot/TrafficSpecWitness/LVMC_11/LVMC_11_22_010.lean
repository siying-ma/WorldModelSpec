/-
  Witnesses for LVMC_11_22_010.

  Geometry (the witness's own figures; none appears in the rule). A straight eastbound course along
  y = 0; no structure is needed by the rule. Bodies are passenger cars (motor_vehicle), half-extent
  2.25 m × 0.9 m × 0.75 m. Instants t = 0, 1, 2 s.
    subject (track 1) starts at x = 0 heading east;
    other car (track 2) stands at x = 25 m, speed 0.
  forbid / blind: subject keeps 10 m/s (accel 0): x = 0, 10, 20 m; gap 25, 15, 5 m; time to close
    2.5, 1.5, 0.5 s — inside the 3 s horizon, closest centre distance 0 m, below 2.5 m.
  permit: subject brakes at 3 m/s² (twice the 1.5 m/s² response): speed 10, 7, 4 m/s, x = 0, 8.5,
    14 m; still closing within the horizon, but answered by braking.
  idle: subject parked at rest (speed 0) beside the standing car's lane, 10 m behind it.
  branch_1: subject drives 10 m/s, accel 0, alone in the scene.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_010
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_010

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A car on the course y = 0, heading east, with its longitudinal acceleration set. -/
def car (track : TrackId) (x : Q) (speed : Q) (accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] (x, Q.zero) Build.east speed carExtent)
    (fun k => { k with accelLongitudinal := some accel })

/-- The car standing ahead at x = 25 m. -/
def stoppedAhead : RoadUser := car 2 (m 25) Q.zero Q.zero

/-- `forbid` (violated): The subject car travels toward a car stopped ahead in its lane, on a course to close within the clearance inside the horizon, and keeps its speed without braking. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (10 * (k : Int))) (Units.metresPerSecond 10) Q.zero
      , stoppedAhead ]
      [ ]
      [ ]

def permitX : Nat → Q
  | 0 => Q.zero
  | 1 => cm 850
  | _ => cm 1400

def permitV : Nat → Q
  | 0 => Units.metresPerSecond 10
  | 1 => Units.metresPerSecond 7
  | _ => Units.metresPerSecond 4

/-- `permit` (compliant): Same approach; the subject car brakes at more than the response deceleration. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (permitX k) (permitV k) (Units.metresPerSecondSq (-3))
      , stoppedAhead ]
      [ ]
      [ ]

/-- `idle` (not_applicable): The subject car stands parked at rest. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15) Q.zero Q.zero
      , stoppedAhead ]
      [ ]
      [ ]

/-- `blind` (unknown): The subject car closes on a stopped car within the horizon, but its longitudinal acceleration is unrecorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (10 * (k : Int))) (Units.metresPerSecond 10) Q.zero
      , stoppedAhead ]
      [ ]
      [ ]

/-- `branch_1` (compliant): The subject car drives with no other road user in the scene: decided for the subject alone. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (10 * (k : Int))) (Units.metresPerSecond 10) Q.zero ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_010"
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
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.LVMC_11_22_010
