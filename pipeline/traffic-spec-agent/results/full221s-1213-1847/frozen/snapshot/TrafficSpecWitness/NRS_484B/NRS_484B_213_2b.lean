/-
  Witnesses for NRS_484B_213_2b.

  Geometry (x east, y north, metres): a two-lane road along x. Lane 10 (y ∈ [-4, 0]) is designated
  eastbound, lane 11 (y ∈ [0, 4]) westbound; the lanes run across the intersection or crossing of
  each scene. The subject (track 1, a motor vehicle, half-extents 2 × 1 × 1 m) drives east, so lane
  11 is the left side (against its direction) and lane 10 its own lane. Three instants, 1 s apart.

  - forbid: intersection 20 at x ∈ [40, 60] (reference point (50, 0)); the subject in lane 11 at
    x = 20, 22, 24, 2 m/s east: its body 18 – 14 m from the intersection (well within 30.48 m),
    moving towards its reference point, against lane 11's direction.
  - permit: as forbid, the subject in lane 10 (y = -2).
  - idle: intersection at x ∈ [200, 220]; the subject in lane 11 at x = 0, 2, 4 (≈ 194 m away).
  - blind: forbid's trace with kin.velocity unobserved.
  - branch_1: as forbid, but the road is a one-way roadway 30 (both lanes westbound).
  - branch_2: no intersection; railroad crossing 40 at x ∈ [10, 20] (reference point (15, 0)); the
    subject in lane 11 at x = 16, 17, 18, 1 m/s east, occupying it and past its reference point, so
    only the traversal raises the duty.
  - branch_3: the subject in lane 11 inside intersection 20 at x = 52, 53, 54, 1 m/s east, past its
    reference point: only the traversal raises the duty (violated).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_213_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_213_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- The eastbound lane (y ∈ [-4, 0]) from x0 to x1, with its designated direction. -/
def laneSouth (x0 x1 : Int) (dir : Vec) : Structure :=
  Build.lane 10 [(m x0, m (-4)), (m x1, m (-4)), (m x1, m 0), (m x0, m 0)] dir

/-- The westbound lane (y ∈ [0, 4]) from x0 to x1, with its designated direction. -/
def laneNorth (x0 x1 : Int) (dir : Vec) : Structure :=
  Build.lane 11 [(m x0, m 0), (m x1, m 0), (m x1, m 4), (m x0, m 4)] dir

/-- An intersection spanning x0..x1 with its reference point at its centre. -/
def intersection (x0 x1 : Int) : Structure :=
  { Build.rect 20 .intersection (m x0) (m (-20)) (m x1) (m 20) with
    position := some (m ((x0 + x1) / 2), m 0) }

def subject (x y : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) Build.east speed body

/-- `forbid` (violated): On a two-way road the subject, in the opposing lane and moving against its direction, heads toward an intersection a short way ahead, well within one hundred feet. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (20 + 2 * (k : Int)) 2 (Units.metresPerSecond 2) ]
      [ laneSouth (-100) 100 Build.east, laneNorth (-100) 100 Build.west, intersection 40 60 ]
      [ ]

/-- `permit` (compliant): As forbid, but the subject keeps to a lane of its own direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (20 + 2 * (k : Int)) (-2) (Units.metresPerSecond 2) ]
      [ laneSouth (-100) 100 Build.east, laneNorth (-100) 100 Build.west, intersection 40 60 ]
      [ ]

/-- `idle` (not_applicable): The subject drives in the opposing lane far from any intersection or railroad crossing. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (2 * (k : Int)) 2 (Units.metresPerSecond 2) ]
      [ laneSouth (-100) 200 Build.east, laneNorth (-100) 200 Build.west, intersection 200 220 ]
      [ ]

/-- `blind` (unknown): As forbid, but the subject's velocity is not observed, so whether it approaches the intersection and moves against the lane is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but the subject is on a one-way roadway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (20 + 2 * (k : Int)) 2 (Units.metresPerSecond 2) ]
      [ laneSouth (-100) 100 Build.west, laneNorth (-100) 100 Build.west, intersection 40 60
      , Build.rect 30 .oneWayRoadway (m (-100)) (m (-4)) (m 100) (m 4) ]
      [ ]

/-- `branch_2` (violated): The subject drives in the opposing lane across a railroad level crossing it occupies. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (16 + (k : Int)) 2 (Units.metresPerSecond 1) ]
      [ laneSouth (-100) 100 Build.east, laneNorth (-100) 100 Build.west
      , { Build.rect 40 .railwayCrossing (m 10) (m (-6)) (m 20) (m 6) with
          position := some (m 15, m 0), crossingKind := some .railroad } ]
      [ ]

/-- `branch_3` (violated): The subject drives in the opposing lane inside an intersection it
    traverses, past its reference point. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (52 + (k : Int)) 2 (Units.metresPerSecond 1) ]
      [ laneSouth (-100) 100 Build.east, laneNorth (-100) 100 Build.west, intersection 40 60 ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_213_2b"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_213_2b
