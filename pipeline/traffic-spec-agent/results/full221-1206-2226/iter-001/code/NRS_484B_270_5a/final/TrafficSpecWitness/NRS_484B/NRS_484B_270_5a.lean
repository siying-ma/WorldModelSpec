/-
  Witnesses for NRS_484B_270_5a.

  Open ground, no structures: the rule reads no region. The car (track 1, motor_vehicle,
  half-extent 2.30 × 0.90 × 0.75 m) heads east from x = 0, y = 0. The rider (track 2, a bicycle
  unless stated, half-extent 0.90 × 0.30 × 0.60 m) is ahead at x = 20 m, y = 1 m, heading east at
  5 m/s. Three instants 0.5 s apart.

  forbid: car at 15 m/s, longitudinal acceleration 0. Relative velocity −10 m/s along x, lateral
    offset 1 m: closest approach in 2 s (then 1.5 s, 1 s) at 1 m, inside the 3 s horizon and below
    the 2.5 m clearance; no braking, no halt → violated. No contact (gap ≥ 10 m).
  permit: the same start, the car braking at 3 m/s² (x = 15t − 1.5t², speed 15 − 3t): closest
    approach at 1 m in 2 s, 1.81 s, 1.64 s; −3 ≤ −1.5 → compliant; no contact.
  idle: the car and a pedestrian (no admitted rider aggregate) → not applicable.
  blind: forbid with kin.accel_longitudinal masked; the car moves at 15 m/s (not at rest) → unknown.
  branch_1: contact only — both at rest, the bicycle's body overlapping the car's (centres 3 m
    apart, half-lengths 2.3 + 0.9 m) → violated.
  branch_2: the car at rest, a bicycle closing from behind at 8 m/s (x = −20, y = 1): closest
    approach 1 m in 2.5 s; at rest → compliant.
  branch_3: the bicycle pulling away (car at 3 m/s, bicycle at 5 m/s ahead): no approach within the
    horizon → compliant without braking.
  branch_4: approach within the horizon to a 5 m closest distance (bicycle at y = 5) → compliant
    without braking.
  branch_5 / branch_6: forbid with an electric scooter / an electric bicycle → violated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_5a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_5a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 60)

/-- The car at `x` (millimetres), heading east at `v` (millimetres per second), longitudinal
    acceleration `a` (m/s²). -/
def car (x v : Int) (a : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (mm x, Q.zero) Build.east (mm v) carExtent)
    fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) }

/-- The rider of class `c` at (`x`, `y`) millimetres, heading east at `v` millimetres per second. -/
def rider (c : RoadUserClass) (x y v : Int) : RoadUser :=
  Build.withKin (Build.user 2 [c] (mm x, mm y) Build.east (mm v) bikeExtent)
    fun k => { k with accelLongitudinal := some Q.zero }

def scenes (f : Nat → List RoadUser) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t => Build.scene t (some 1) (f k) [] []

-- Binders ↦ tracks: s ↦ 1

/-- The car unbraked at 15 m/s and a rider of class `c` 20 m ahead at 5 m/s, 1 m to the left. -/
def unbraked (c : RoadUserClass) : Trace :=
  scenes fun k => [ car (7500 * k) 15000 0, rider c (20000 + 2500 * k) 1000 5000 ]

/-- `forbid` (violated): A car closes on a cyclist ahead at 10 m/s relative speed, centres predicted to come within 1 m in 2 s, and the car neither brakes nor halts. -/
def forbidTrace : Trace := unbraked .bicycle

/-- `permit` (compliant): Same scene, the car brakes at 3 m/s^2 and no contact occurs. -/
def permitTrace : Trace :=
  scenes fun k =>
    -- x = 15 t − 1.5 t², v = 15 − 3 t at t = 0, 0.5, 1 s
    let xs : List Int := [0, 7125, 13500]
    let vs : List Int := [15000, 13500, 12000]
    [ car (xs.getD k 0) (vs.getD k 0) (-3), rider .bicycle (20000 + 2500 * k) 1000 5000 ]

/-- `idle` (not_applicable): No bicycle, electric bicycle or electric scooter is in the scene. -/
def idleTrace : Trace :=
  scenes fun k =>
    [ car (7500 * k) 15000 0
    , Build.withKin (Build.user 2 [.pedestrian] (m 20, m 1) Build.east (m 1) (cm 25, cm 25, cm 90))
        fun kk => { kk with accelLongitudinal := some Q.zero } ]

/-- `blind` (unknown): The car and the cyclist are in conflict, the car is moving, and its longitudinal acceleration is not observed. -/
def blindTrace : Trace := unbraked .bicycle

/-- `branch_1` (violated): both at rest, the bicycle's body overlapping the car's: contact alone. -/
def branch1Trace : Trace :=
  scenes fun _ => [ car 0 0 0, rider .bicycle 3000 0 0 ]

/-- `branch_2` (compliant): the car at rest, a bicycle closing on it from behind: the halt answers. -/
def branch2Trace : Trace :=
  scenes fun k => [ car 0 0 0, rider .bicycle (-20000 + 4000 * k) 1000 8000 ]

/-- `branch_3` (compliant): the bicycle pulls away ahead: no approach, no braking needed. -/
def branch3Trace : Trace :=
  scenes fun k => [ car (1500 * k) 3000 0, rider .bicycle (20000 + 2500 * k) 1000 5000 ]

/-- `branch_4` (compliant): an approach within the horizon, but to a 5 m closest distance. -/
def branch4Trace : Trace :=
  scenes fun k => [ car (7500 * k) 15000 0, rider .bicycle (20000 + 2500 * k) 5000 5000 ]

/-- `branch_5` (violated): forbid with an electric scooter. -/
def branch5Trace : Trace := unbraked .electricScooter

/-- `branch_6` (violated): forbid with an electric bicycle. -/
def branch6Trace : Trace := unbraked .electricBicycle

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
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_5a
