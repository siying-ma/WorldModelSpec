/-
  Witnesses for NRS_484B_270_7a.

  One observation per witness (the rule reads the judged instant only). A straight road along +x;
  the car (track 2, motor_vehicle, half-extent 2.3 × 0.9 m) starts at the origin heading east at
  10 m/s. Conflict scenes put the rider (track 1) so that, under constant velocities, the centres
  meet exactly (closest centre distance 0 m, at 1.5 s: well inside the 3 s horizon and the 2.5 m
  clearance) and the car brakes at 4 m/s² (beyond the 1.5 m/s² response). The permit scene keeps
  the closest centre distance at 3.5 m with the car not braking; branch_3 has the bodies moving
  apart (no approach) while the car brakes; branch_4 has an approach within the horizon to 3.5 m
  while the car brakes. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_7a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_7a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 90)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The car at the origin heading east at 10 m/s with longitudinal acceleration `a`. -/
def car (a : Q) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (m 0, m 0) Build.east (Units.metresPerSecond 10) carExtent)
    fun k => { k with accelLongitudinal := some a }

def braking : Q := Q.neg (Units.metresPerSecondSq 4)
def coasting : Q := Q.zero

/-- A rider swerving south across the car's path: from (15, 7.5) at 5 m/s, at (15, 0) after 1.5 s,
    when the car reaches it. -/
def swervingBike : RoadUser :=
  Build.user 1 [.bicycle] (m 15, cm 750) Build.south (Units.metresPerSecond 5) bikeExtent

def oneScene (users : List RoadUser) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users [] []

/-- `forbid` (violated): A cyclist riding at 5 m/s swerves into the lane ahead of a car; their centres are predicted to come within 1 m in 1.5 s and the car brakes at 4 m/s^2. -/
def forbidTrace : Trace := oneScene [swervingBike, car braking]

/-- `permit` (compliant): A cyclist rides at the lane edge; the car passing it is in no conflict and does not brake.
    Cyclist at (0, 3.5) east at 5 m/s: closest centre distance 3.5 m at 2 s; the car coasts. -/
def permitTrace : Trace :=
  oneScene [Build.user 1 [.bicycle] (m 0, cm 350) Build.east (Units.metresPerSecond 5) bikeExtent,
            Build.withKin (Build.user 2 [.motorVehicle] (m (-10), m 0) Build.east (Units.metresPerSecond 10) carExtent)
              fun k => { k with accelLongitudinal := some coasting }]

/-- `idle` (not_applicable): The subject is a pedestrian walking beside a road on which a car brakes: the subject is no bicycle, electric bicycle or electric scooter. -/
def idleTrace : Trace :=
  oneScene [Build.user 1 [.pedestrian] (m 15, m 6) Build.east (Units.metresPerSecond 1) pedExtent,
            car braking]

/-- `blind` (unknown): The moving cyclist and the car are in conflict, and the car's longitudinal acceleration is not observed. -/
def blindTrace : Trace := oneScene [swervingBike, car braking]

/-- `branch_1` (compliant): A cyclist rides at 5 m/s on a road with no motor vehicle in the scene, only a pedestrian on the sidewalk. -/
def branch_1Trace : Trace :=
  oneScene [Build.user 1 [.bicycle] (m 0, m 0) Build.east (Units.metresPerSecond 5) bikeExtent,
            Build.user 3 [.pedestrian] (m 5, m 6) Build.west (Units.metresPerSecond 1) pedExtent]

/-- `branch_2` (compliant): A cyclist stands at rest in the lane ahead of a car; their centres are predicted to come within 1 m in 1.5 s and the car brakes at 4 m/s^2: the rider is not moving.
    Cyclist standing at (15, 0); the car reaches it in 1.5 s. -/
def branch_2Trace : Trace :=
  oneScene [Build.user 1 [.bicycle] (m 15, m 0) Build.east Q.zero bikeExtent, car braking]

/-- `branch_3` (compliant): a cyclist rides east at 5 m/s at (5, 3.5) while a braking car heads west away
    from it from the origin: the centres do not approach, so there is no conflict. -/
def branch_3Trace : Trace :=
  oneScene [Build.user 1 [.bicycle] (m 5, cm 350) Build.east (Units.metresPerSecond 5) bikeExtent,
            Build.withKin (Build.user 2 [.motorVehicle] (m 0, m 0) Build.west (Units.metresPerSecond 10) carExtent)
              fun k => { k with accelLongitudinal := some braking }]

/-- `branch_4` (compliant): a cyclist rides at (0, 3.5) east at 5 m/s while a car from (-10, 0) closes on it
    and brakes: the centres approach within the horizon but no closer than 3.5 m. -/
def branch_4Trace : Trace :=
  oneScene [Build.user 1 [.bicycle] (m 0, cm 350) Build.east (Units.metresPerSecond 5) bikeExtent,
            Build.withKin (Build.user 2 [.motorVehicle] (m (-10), m 0) Build.east (Units.metresPerSecond 10) carExtent)
              fun k => { k with accelLongitudinal := some braking }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_7a"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_270_7a
