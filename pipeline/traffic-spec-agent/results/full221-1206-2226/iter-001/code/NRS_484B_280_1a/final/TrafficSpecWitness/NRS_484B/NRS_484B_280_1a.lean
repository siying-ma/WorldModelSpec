/-
  Witnesses for NRS_484B_280_1a.

  Geometry (every figure is the witness's own and appears nowhere in the rule): an open plane, no
  structures. The car (track 1, a motor vehicle) is a 4 m × 2 m body (half-extents 2 m, 1 m) whose
  centre starts at (0, 0) heading east. The pedestrian (track 2) is a 0.5 m × 0.5 m body standing at
  (15, 1), 15 m ahead and 1 m to the side of the car's centre line, so a car holding 10 m/s brings
  the centres to 1 m apart in 1.5 s (a clear margin below the 3 m clearance, inside the 3 s
  horizon). Instants every 0.5 s.

  - forbid: the car holds 10 m/s with zero longitudinal acceleration (x = 0, 5, 10 m).
  - permit: the car brakes at 4 m/s² from 10 m/s (x = 0, 4.5, 8, 10.5, 12, 12.5 m) and stands at
    12.5 m, its front at 14.5 m, short of the pedestrian's back at 14.75 m.
  - idle: the car alone, at 10 m/s.
  - blind: the forbid scene with the longitudinal acceleration masked.
  - branch_1: the car stands at (0, 0) (speed 0); a pedestrian walks north at 1 m/s on x = 2.5 m,
    from y = -2.5 m, so the centres close to 2.5 m in 2.5 s: in conflict, compliant only by the car
    being at rest (its acceleration is zero, not braking).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_280_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_280_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, cm 75)
def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- The car at `x` on y = 0, heading east at `v`, longitudinal acceleration `a`. -/
def car (x v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, Q.zero) Build.east v carExtent)
    (fun k => { k with accelLongitudinal := some a })

/-- The pedestrian standing at (15, 1). -/
def standingPed : RoadUser :=
  Build.withKin (Build.user 2 [.pedestrian] (m 15, m 1) Build.north (Units.metresPerSecond 0) pedExtent)
    (fun k => { k with accelLongitudinal := some Q.zero })

/-- `forbid` (violated): A pedestrian steps into the roadway 15 m ahead of a car travelling at 10 m/s; their centres are predicted to come within 1 m in 1.5 s and the car neither brakes nor halts. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * k)) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0), standingPed ]
      [ ]
      [ ]

/-- Car positions (cm) and speeds (m/s) braking at 4 m/s² from 10 m/s, every 0.5 s. -/
def brakeX : Nat → Int
  | 0 => 0 | 1 => 450 | 2 => 800 | 3 => 1050 | 4 => 1200 | _ => 1250
def brakeV : Nat → Int
  | 0 => 10 | 1 => 8 | 2 => 6 | 3 => 4 | 4 => 2 | _ => 0

/-- `permit` (compliant): Same scene, the car brakes at 4 m/s^2 and stops short of the pedestrian. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (cm (brakeX k)) (Units.metresPerSecond (brakeV k))
          (if k < 5 then Units.metresPerSecondSq (-4) else Units.metresPerSecondSq 0)
      , standingPed ]
      [ ]
      [ ]

/-- `idle` (not_applicable): No pedestrian is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * k)) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0) ]
      [ ]
      [ ]

/-- `blind` (unknown): The car and the pedestrian are in conflict, the car is moving, and its longitudinal acceleration is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): the car stands still while a pedestrian walks past 2.5 m ahead of its
    centre; in conflict, the car complies by being at rest (not by braking). -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car Q.zero (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
      , Build.withKin
          (Build.user 2 [.pedestrian] (cm 250, cm (-250 + 50 * k)) Build.north
            (Units.metresPerSecond 1) pedExtent)
          (fun kk => { kk with accelLongitudinal := some Q.zero }) ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_280_1a"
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
  , witness "branch_1" branch1Trace .compliant ]

end TrafficSpecWitness.NRS_484B_280_1a
