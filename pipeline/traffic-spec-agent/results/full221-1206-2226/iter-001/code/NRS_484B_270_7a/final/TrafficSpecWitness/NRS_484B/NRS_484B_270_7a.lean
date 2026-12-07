/-
  Witnesses for NRS_484B_270_7a.

  Geometry (witness figures only; none appears in the rule). Open ground, no structures: the rule
  reads no region. Track 1 is the rider (subject), track 2 the car, heading east at 10 m/s from
  (0, 0). Every scene of a trace is the same snapshot, three instants 1 s apart: the rule reads
  only the instant (no window).

  - Conflict: the rider at (15, −7.5) heading north at 5 m/s. Relative to the rider the car is at
    (−15, 7.5) moving (10, −5): closest approach at 1.5 s (< 3 s horizon), centre distance 0 m
    (< 2.5 m clearance). The car's longitudinal acceleration is −4 m/s² (≤ −1.5).
  - Permit: the rider at (5, −4) heading east at 5 m/s at the lane edge; closest approach at 1 s,
    centre distance 4 m (≥ 2.5 m); the car does not brake (acceleration 0).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_7a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_7a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def riderExtent : Q × Q × Q := (cm 90, cm 30, cm 90)
def carExtent : Q × Q × Q := (m 2, cm 90, cm 75)

/-- The rider of class `cls` at `pos`, heading `h`, at `speed`. -/
def rider (cls : RoadUserClass) (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [cls] pos h speed riderExtent

/-- The car at (0, 0) heading east at 10 m/s, with longitudinal acceleration `acc`. -/
def car (acc : Option Q) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (m 0, m 0) Build.east (Units.metresPerSecond 10) carExtent)
    fun k => { k with accelLongitudinal := acc }

def braking : Option Q := some (Q.neg (Units.metresPerSecondSq 4))
def coasting : Option Q := some Q.zero

/-- A trace of three identical snapshots of these users. -/
def snapshot (users : List RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users [] []

/-- The rider in conflict: from (15, −7.5) heading north at 5 m/s. -/
def conflictRider (cls : RoadUserClass) : RoadUser :=
  rider cls (m 15, cm (-750)) Build.north (Units.metresPerSecond 5)

/-- `forbid` (violated): A cyclist riding at 5 m/s swerves into the lane ahead of a car; their centres are predicted to come within 1 m in 1.5 s and the car brakes at 4 m/s^2. -/
def forbidTrace : Trace := snapshot [conflictRider .bicycle, car braking]

/-- `permit` (compliant): A cyclist rides at the lane edge; the car passing it is in no conflict and does not brake. -/
def permitTrace : Trace :=
  snapshot [rider .bicycle (m 5, m (-4)) Build.east (Units.metresPerSecond 5), car coasting]

/-- `idle` (not_applicable): No motor vehicle is in the scene (the cyclist and a pedestrian only). -/
def idleTrace : Trace :=
  snapshot [conflictRider .bicycle,
            Build.user 3 [.pedestrian] (m 30, m 3) Build.west (cm 140) (cm 25, cm 25, cm 90)]

/-- `blind` (unknown): The moving cyclist and the car are in conflict, and the car's longitudinal acceleration is not observed. -/
def blindTrace : Trace := snapshot [conflictRider .bicycle, car none]

/-- `branch_1` (violated): the forbid conflict with an electric bicycle as the subject. -/
def branch1Trace : Trace := snapshot [conflictRider .electricBicycle, car braking]

/-- `branch_2` (violated): the forbid conflict with an electric scooter as the subject. -/
def branch2Trace : Trace := snapshot [conflictRider .electricScooter, car braking]

/-- `branch_3` (compliant): the cyclist stands at rest at (15, 0) in the car's path; the car
    approaches it (closest approach 1.5 s, 0 m) and brakes: the rider is not moving. -/
def branch3Trace : Trace :=
  snapshot [rider .bicycle (m 15, m 0) Build.north Q.zero, car braking]

/-- `branch_4` (compliant): the moving cyclist's closest approach to the braking car lies beyond
    the horizon (from (60, −30) north at 5 m/s: 6 s). -/
def branch4Trace : Trace :=
  snapshot [rider .bicycle (m 60, m (-30)) Build.north (Units.metresPerSecond 5), car braking]

/-- `branch_5` (compliant): the forbid conflict, but the car does not brake. -/
def branch5Trace : Trace := snapshot [conflictRider .bicycle, car coasting]

/-- `branch_6` (compliant): the permit geometry (closest approach 4 m, within the horizon), the car
    braking: the approach does not come below the clearance. -/
def branch6Trace : Trace :=
  snapshot [rider .bicycle (m 5, m (-4)) Build.east (Units.metresPerSecond 5), car braking]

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
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_270_7a
