/-
  Witnesses for NRS_484B_270_5a.

  Geometry (the witness's own figures, none in the rule): an open plane, +x east. Track 1 is a car
  (motor vehicle), half-length 2 m, half-width 1 m; track 2 a bicycle (or, in `idle`, a pedestrian),
  half-length 1 m, half-width 30 cm. Three scenes 0.5 s apart (t = 0, 500, 1000 ms). The reading's
  values: horizon 3 s, clearance 2.5 m, response deceleration 1.5 m/s², halt tolerance 0.1 m/s.

  - forbid: car at x = 0, 6, 12 heading east at 12 m/s, accel 0; bicycle 20 m ahead and 1 m to the
    left, heading east at 2 m/s: closing at 10 m/s, closest approach in 2.0/1.5/1.0 s at a centre
    distance of 1 m (< 2.5 m); bodies 17/12/7 m apart along x: no contact; no response → violated.
  - permit: same, the car braking at 3 m/s² (speeds 12, 10.5, 9 m/s; x = 0, 5.625, 10.5): no
    contact, response shown → compliant.
  - idle: the car and a pedestrian (no rider of any of the three aggregates) → not applicable.
  - blind: forbid's geometry with the car's longitudinal acceleration unobserved → unknown.
  - branch_1: car and bicycle at rest, bicycle centre 2.5 m ahead: bodies overlap → violated.
  - branch_2: car east at 5 m/s, bicycle 10 m ahead east at 8 m/s: receding, no approach → n/a.
  - branch_3: car east at 10 m/s, bicycle 20 m ahead and 5 m to the left heading west at 2 m/s:
    approach within 1.7/1.2/0.7 s to a closest centre distance of 5 m (> 2.5 m); car accel 0 →
    compliant.
  - branch_4: car at rest at the origin, bicycle 12 m ahead on its axis heading west at 5 m/s:
    conflict (closest distance 0 in 2.4/1.9/1.4 s), no contact yet, the car at rest → compliant
    (exercises the at-rest limb of the response).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_5a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_5a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def ups (n : Int) : Q := Units.micrometresPerSecond n

def carExt : Q × Q × Q := (m 2, m 1, m 1)
def bikeExt : Q × Q × Q := (m 1, cm 30, m 1)

def car (x : Q) (v : Q) (a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, m 0) Build.east v carExt)
    fun k => { k with accelLongitudinal := some a }

def carBlind (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 0) Build.east v carExt

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): A car closes on a cyclist ahead at 10 m/s relative speed, centres predicted to come within 1 m in 2 s, and the car neither brakes nor halts. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (6 * k)) (mps 12) (Units.metresPerSecondSq 0)
      , Build.user 2 [.bicycle] (m (20 + k), m 1) Build.east (mps 2) bikeExt ]
      [ ]
      [ ]

def permitX : Nat → Q
  | 0 => m 0
  | 1 => mm 5625
  | _ => mm 10500

def permitV : Nat → Q
  | 0 => mps 12
  | 1 => ups 10500000
  | _ => mps 9

/-- `permit` (compliant): Same scene, the car brakes at 3 m/s^2 and no contact occurs. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (permitX k) (permitV k) (Units.metresPerSecondSq (-3))
      , Build.user 2 [.bicycle] (m (20 + k), m 1) Build.east (mps 2) bikeExt ]
      [ ]
      [ ]

/-- `idle` (not_applicable): No bicycle, electric bicycle or electric scooter is in the scene; only the car and a pedestrian. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (6 * k)) (mps 12) (Units.metresPerSecondSq 0)
      , Build.user 2 [.pedestrian] (m (20 + k), m 1) Build.east (mps 2) (cm 30, cm 30, m 1) ]
      [ ]
      [ ]

/-- `blind` (unknown): The car and the cyclist are in conflict, the car is moving, and its longitudinal acceleration is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ carBlind (m (6 * k)) (mps 12)
      , Build.user 2 [.bicycle] (m (20 + k), m 1) Build.east (mps 2) bikeExt ]
      [ ]
      [ ]

/-- `branch_1` (violated): The car and a bicycle are both at rest with the bicycle's body overlapping the car's: contact. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0) (mps 0) (Units.metresPerSecondSq 0)
      , Build.user 2 [.bicycle] (cm 250, m 0) Build.east (mps 0) bikeExt ]
      [ ]
      [ ]

/-- `branch_2` (not_applicable): A bicycle ahead of the car pulls away faster than the car moves: no contact and no approach within the horizon, so no collision with it is possible. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (cm (250 * k)) (mps 5) (Units.metresPerSecondSq 0)
      , Build.user 2 [.bicycle] (m (10 + 4 * k), m 0) Build.east (mps 8) bikeExt ]
      [ ]
      [ ]

/-- `branch_3` (compliant): A bicycle approaches the car within the horizon but to a closest centre distance of 5 m, above the clearance; the car does not brake and no contact occurs. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * k)) (mps 10) (Units.metresPerSecondSq 0)
      , Build.user 2 [.bicycle] (m (20 - k), m 5) Build.west (mps 2) bikeExt ]
      [ ]
      [ ]

/-- `branch_4` (compliant): the car at rest, a bicycle closing head-on on its axis within the
    horizon to below the clearance, no contact yet: the at-rest response complies. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m 0) (mps 0) (Units.metresPerSecondSq 0)
      , Build.user 2 [.bicycle] (cm (1200 - 250 * k), m 0) Build.west (mps 5) bikeExt ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_5a"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_270_5a
