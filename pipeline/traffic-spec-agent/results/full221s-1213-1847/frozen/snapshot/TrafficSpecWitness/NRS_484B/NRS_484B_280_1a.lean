/-
  Witnesses for NRS_484B_280_1a.

  Geometry (every figure the witness's own): the car (track 1, motor vehicle) drives east along
  y = 0 from x = 0, half-extent 2 m long, 0.9 m wide; the pedestrian (track 2) is a 0.3 m half-extent
  body. No structure is needed: contact and closest approach are computed from the bodies' positions,
  headings, velocities and extents.

  - forbid: car at 10 m/s, no braking (acceleration 0); pedestrian standing at (15, 1). Closest
    approach 1 m after 1.5 s (horizon 3 s, clearance 3 m), observations every 0.5 s up to x = 10.
  - permit: same, the car brakes at 4 m/s² and stops at x = 12.5 (front at 14.5, pedestrian body
    from 14.7): no contact.
  - idle: the car alone.
  - blind: the forbid trace with kin.accel_longitudinal masked.
  - branch_1: car at rest; pedestrian walks north at 1.5 m/s along x = 2.5 (body from 2.2, car front
    at 2.0): conflict (closest approach 2.5 m within 2 s), the car complies by being at rest.
  - branch_2: pedestrian standing at (4, 0); car at 10 m/s braking at 4 m/s²: at 0.2 s the car is at
    x = 1.92, front at 3.92, the pedestrian's body from 3.7: contact.
  - branch_3: car at rest; the pedestrian's body (centre (2.2, 0.5)) overlaps the car's front while
    the pedestrian walks east away from it at 1.5 m/s: contact without conflict.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_280_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_280_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The car at `x` (cm) on y = 0, heading east, at `v` (m/s as a Q), with longitudinal
    acceleration `a`. -/
def car (x : Int) (v : Q) (a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (cm x, m 0) Build.east v carExtent)
    fun k => { k with accelLongitudinal := some a }

/-- A pedestrian at (`x`, `y`) cm, heading `h`, at speed `v`. -/
def ped (x y : Int) (h : Vec) (v : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (cm x, cm y) h v pedExtent

/-- `forbid` (violated): A pedestrian steps into the roadway 15 m ahead of a car travelling at 10 m/s; their centres are predicted to come within 1 m in 1.5 s and the car neither brakes nor halts. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (500 * k) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0)
      , ped 1500 100 Build.north (Units.metresPerSecond 0) ]
      [ ]
      [ ]

/-- Car states while braking at 4 m/s² from 10 m/s, every 0.5 s: position (cm), speed (cm/s). -/
def brakingX : List Int := [0, 450, 800, 1050, 1200, 1250]
def brakingV : List Int := [1000, 800, 600, 400, 200, 0]

/-- `permit` (compliant): Same scene, the car brakes at 4 m/s^2 and stops short of the pedestrian. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.milliseconds 500) fun k t =>
    let v := brakingV.getD k 0
    Build.scene t (some 1)
      [ car (brakingX.getD k 1250) (Units.micrometresPerSecond (v * 10000))
          (if v == 0 then Units.metresPerSecondSq 0 else Units.metresPerSecondSq (-4))
      , ped 1500 100 Build.north (Units.metresPerSecond 0) ]
      [ ]
      [ ]

/-- `idle` (not_applicable): No pedestrian is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (500 * k) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0) ]
      [ ]
      [ ]

/-- `blind` (unknown): The car and the pedestrian are in conflict, the car is moving, and its longitudinal acceleration is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): The car stands still while a pedestrian walks across 2.5 m ahead of its centre, their centres predicted to come within the clearance inside the horizon; the car complies by being at rest, not by braking. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 0 (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
      , ped 250 (-300 + 75 * k) Build.north (Units.micrometresPerSecond 1500000) ]
      [ ]
      [ ]

/-- `branch_2` (violated): A pedestrian steps out 4 m ahead of a car travelling at 10 m/s; the car brakes at 4 m/s^2 throughout but its body still touches the pedestrian's body before it stops: the collision is not avoided. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [ car (if k == 0 then 0 else 192)
          (if k == 0 then Units.metresPerSecond 10 else Units.micrometresPerSecond 9200000)
          (Units.metresPerSecondSq (-4))
      , ped 400 0 Build.north (Units.metresPerSecond 0) ]
      [ ]
      [ ]

/-- `branch_3` (violated): the car stands still with the pedestrian's body overlapping its front while
    the pedestrian walks away east: contact without a predicted conflict; the collision is not
    avoided. -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ car 0 (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
      , ped 220 50 Build.east (Units.micrometresPerSecond 1500000) ]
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_280_1a
