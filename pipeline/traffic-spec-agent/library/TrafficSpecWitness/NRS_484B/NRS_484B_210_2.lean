/-
  Witnesses for NRS_484B_210_2.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a straight
  eastbound carriageway, +x east, +y north (north is the left of an eastbound road user). Three
  observations 100 ms apart. Cars are 4.5 m × 1.8 m (half-extent 2.25 m × 0.90 m × 0.75 m).

  - forbid: one wide eastbound lane (y from -3 m to 4 m). The subject (track 1, 12 m/s) at y = 0
    starts with its centre 3 m behind the other car (track 2, 10 m/s) at y = 2 m: the bodies
    overlap 1.5 m to 1.9 m along the heading, track 2 is on the subject's left, and under constant
    velocities the centres come to 2 m apart (below the 2.5 m clearance) after 1.3 s to 1.5 s
    (within the 3 s horizon).
  - permit: two eastbound lanes 3.5 m wide (right lane y from -1.75 m to 1.75 m, left lane to
    5.25 m) and two westbound lanes beyond; the subject in the right lane at y = 0, the other car
    in the left lane at y = 3.5 m, same motion as forbid: closest approach 3.5 m, above 2.5 m.
  - idle: the subject alone in the right lane.
  - blind: forbid with rel.longitudinal_overlap and kin.extent unobserved.
  - branch_1..branch_6: the forbid scene with one fact changed, each named below.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_210_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_210_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- One wide eastbound lane. -/
def wideLane : List Structure :=
  [ Build.lane 10 [(m (-80), m (-3)), (m 80, m (-3)), (m 80, m 4), (m (-80), m 4)] Build.east ]

/-- Two marked lanes in each direction, 3.5 m wide. -/
def fourLanes : List Structure :=
  [ Build.lane 20 [(m (-80), cm (-175)), (m 80, cm (-175)), (m 80, cm 175), (m (-80), cm 175)]
      Build.east (some 21) none (some 2) (some 2)
  , Build.lane 21 [(m (-80), cm 175), (m 80, cm 175), (m 80, cm 525), (m (-80), cm 525)]
      Build.east none (some 20) (some 1) (some 2)
  , Build.lane 22 [(m (-80), cm 525), (m 80, cm 525), (m 80, cm 875), (m (-80), cm 875)]
      Build.west none (some 23) (some 1) (some 2)
  , Build.lane 23 [(m (-80), cm 875), (m 80, cm 875), (m 80, cm 1225), (m (-80), cm 1225)]
      Build.west (some 22) none (some 2) (some 2) ]

/-- Two eastbound road users over three observations 100 ms apart: the subject (track 1) at
    lateral position `sy` cm starting at `sx0` cm with speed `sv` m/s, the other (track 2) at `vy`
    cm starting at `vx0` cm with speed `vv` m/s. -/
def pairTrace (sCls vCls : List RoadUserClass) (sx0 sy : Int) (sv : Int)
    (vx0 vy : Int) (vv : Int) (structs : List Structure) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sCls (cm (sx0 + 10 * sv * (k : Int)), cm sy) Build.east
          (Units.metresPerSecond sv) carExtent
      , Build.user 2 vCls (cm (vx0 + 10 * vv * (k : Int)), cm vy) Build.east
          (Units.metresPerSecond vv) carExtent ]
      structs
      [ ]

/-- `forbid` (violated): Within one wide lane the subject comes up on the right of a slower travelling vehicle, so close beside it that their centres, under constant velocities, will come within the conflict clearance within the horizon. -/
def forbidTrace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] (-300) 0 12 0 200 10 wideLane

/-- `permit` (compliant): On a highway with two marked lanes in each direction, the subject in the right lane passes a slower vehicle in the left lane a full lane width away; no other road user is in the scene. -/
def permitTrace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] (-300) 0 12 0 350 10 fourLanes

/-- `idle` (not_applicable): The subject travels alone; no other road user is in the scene, so it passes no vehicle. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm (-300 + 120 * (k : Int)), cm 0) Build.east
          (Units.metresPerSecond 12) carExtent ]
      fourLanes
      [ ]

/-- `blind` (unknown): As forbid, but neither the projections of the two bodies on the subject's heading nor the bodies' extents are observed, so whether the subject is passing the vehicle is unknown while the near approach is shown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): as forbid, but the other vehicle stands (speed 0): passing a vehicle at rest is no overtaking of a travelling one. -/
def branch1Trace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] (-300) 0 12 0 200 0 wideLane

/-- `branch_2` (not_applicable): as forbid, but the other vehicle is on the subject's right (y = -2 m): a pass on the left. -/
def branch2Trace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] (-300) 200 12 0 0 10 wideLane

/-- `branch_3` (not_applicable): as forbid, but the road user passed is a bicycle, no vehicle of the aggregate. -/
def branch3Trace : Trace :=
  pairTrace [.motorVehicle] [.bicycle] (-300) 0 12 0 200 6 wideLane

/-- `branch_4` (not_applicable): as forbid, but the subject is a bicycle, no vehicle of the aggregate. -/
def branch4Trace : Trace :=
  pairTrace [.bicycle] [.motorVehicle] (-300) 0 12 0 200 10 wideLane

/-- `branch_5` (not_applicable): as forbid, but the subject is slower (8 m/s) than the vehicle beside it: it is not passing it. -/
def branch5Trace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] (-300) 0 8 0 200 10 wideLane

/-- `branch_6` (compliant): the subject, already 0.5 m ahead and abreast of the slower vehicle 2 m to its left, draws away: the centres do not approach within the horizon. -/
def branch6Trace : Trace :=
  pairTrace [.motorVehicle] [.motorVehicle] 50 0 12 0 200 10 wideLane

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_210_2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_210_2
