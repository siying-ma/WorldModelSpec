/-
  Witnesses for NRS_484B_270_2a_o1.

  Geometry (the witness's own figures, none of them in the rule): a straight road along +x (east).
  Two lanes eastbound: lane 10 (left, ordinal 1, y 3.5..7 m) and lane 11 (right, ordinal 2,
  y 0..3.5 m), each recording a count of 2 in its direction; a shoulder 12 (y -2..0 m) in the
  shoulder witnesses. On the one-lane road lane 11 alone, count 1.

  Bodies: s (track 1), a motor vehicle 4.5 m x 1.8 m at 15 m/s; the rider (track 2), a bicycle
  1.8 m x 0.6 m at 6 m/s, both heading east. Five observations 100 ms apart: s from x = 0 m,
  advancing 1.5 m per step; the rider from x = 2 m, advancing 0.6 m per step; their bodies are
  abreast (longitudinal overlap > 0) at every observation.

  Reading's bounds: the rider's longitudinal acceleration is -2.5 m/s^2 where it brakes (below
  -1.5 by 1 m/s^2) and 0 where it keeps its speed; speeds differ by 9 m/s (speed tolerance 0.1);
  headings are identical (cosine 1 > 0.9).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The road's lanes: two eastbound lanes (count 2), or the right one alone (count 1). -/
def leftLane : Structure :=
  Build.lane 10 [(m (-50), cm 350), (m 100, cm 350), (m 100, cm 700), (m (-50), cm 700)] Build.east
    none (some 11) (some 1) (some 2)
def rightLane : Structure :=
  Build.lane 11 [(m (-50), cm 0), (m 100, cm 0), (m 100, cm 350), (m (-50), cm 350)] Build.east
    (some 10) none (some 2) (some 2)
def onlyLane : Structure :=
  Build.lane 11 [(m (-50), cm 0), (m 100, cm 0), (m 100, cm 350), (m (-50), cm 350)] Build.east
    none none (some 1) (some 1)
def shoulder : Structure := Build.rect 12 .shoulder (m (-50)) (m (-2)) (m 100) (m 0)

def twoLanes : List Structure := [leftLane, rightLane]

/-- s at step k, at lateral position y (cm). -/
def car (k : Nat) (y : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (cm (150 * (k : Int)), cm y) Build.east (m 15)
    (cm 225, cm 90, cm 75)) fun kn => { kn with accelLongitudinal := some (m 0) }

/-- A rider of the given classes at step k, lateral position y (cm), longitudinal acceleration a. -/
def rider (cls : List RoadUserClass) (k : Nat) (y : Int) (a : Q) : RoadUser :=
  Build.withKin (Build.user 2 cls (cm (200 + 60 * (k : Int)), cm y) Build.east (m 6)
    (cm 90, cm 30, cm 90)) fun kn => { kn with accelLongitudinal := some a }

def braking : Q := Units.micrometresPerSecondSq (-2500000)
def steady : Q := Units.metresPerSecondSq 0

def passTrace (sy ry : Int) (a : Q) (structs : List Structure) (cls : List RoadUserClass := [.bicycle]) : Trace :=
  Build.trace 5 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [car k sy, rider cls k ry a] structs []

/-- `forbid` (violated): Two lanes in one direction; s, a car at 15 m/s, passes a cyclist riding at 6 m/s in the right lane so closely that the cyclist brakes at 2.5 m/s^2 while abreast. -/
def forbidTrace : Trace := passTrace 250 100 braking twoLanes

/-- `permit` (compliant): Same road; s passes the cyclist from the left lane; no contact and the cyclist keeps its speed. -/
def permitTrace : Trace := passTrace 525 100 steady twoLanes

/-- `idle` (not_applicable): s drives on the two-lane road with no bicycle, electric bicycle or electric scooter in the scene (it passes another car). -/
def idleTrace : Trace := passTrace 525 100 steady twoLanes [.motorVehicle]

/-- `blind` (unknown): As in permit, but the cyclist's longitudinal acceleration is not observed. -/
def blindTrace : Trace := passTrace 525 100 steady twoLanes

/-- `branch_1` (not_applicable): As in forbid, but the road has only one lane in the cyclist's direction: item (a)'s condition fails. -/
def branch_1Trace : Trace := passTrace 250 100 braking [onlyLane]

/-- `branch_2` (violated): As in permit, but s's mirror touches the cyclist's handlebar while abreast (contact), though the cyclist does not brake.
    The cyclist rides at the right lane's left edge (y 2.8..3.4 m), s in the left lane (y 3.4..5.2 m):
    the bodies touch at y = 3.4 m. -/
def branch_2Trace : Trace := passTrace 430 310 steady twoLanes

/-- `branch_3` (violated): the cyclist rides on the shoulder (no lane); s passes in the right lane of
    two and the cyclist brakes: A7 read on the lane s occupies. -/
def branch_3Trace : Trace := passTrace 150 (-100) braking (twoLanes ++ [shoulder])

/-- `branch_4` (not_applicable): as branch_3, but the road has one lane: the lane s occupies counts one. -/
def branch_4Trace : Trace := passTrace 150 (-100) braking [onlyLane, shoulder]

/-- `branch_5` (violated): as forbid, but the rider is an electric scooter. -/
def branch_5Trace : Trace := passTrace 250 100 braking twoLanes [.electricScooter]

/-- `branch_6` (violated): as forbid, but the rider is an electric bicycle. -/
def branch_6Trace : Trace := passTrace 250 100 braking twoLanes [.electricBicycle]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_2a_o1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_2a_o1
