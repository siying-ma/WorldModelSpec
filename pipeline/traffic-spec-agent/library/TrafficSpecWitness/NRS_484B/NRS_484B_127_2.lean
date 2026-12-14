/-
  Witnesses for NRS_484B_127_2.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - A straight east-west highway. Two-lane two-way: lane 10 eastbound (y 0..4 m, direction east,
    ordinal 1 of 1) and lane 11 westbound (y 4..8 m, direction west, ordinal 1 of 1). Divided
    (idle): lanes 20 (y 4..8, ordinal 1 of 2) and 21 (y 0..4, ordinal 2 of 2), both eastbound.
  - Track 1, the subject: a wide combination (classes vehicle_combination, truck), half-extents
    8 m × 1.3 m × 2 m (full width 2.6 m, about 102 in), at y = 2 m heading east.
  - Track 2, the vehicle ahead: a wide truck, half-extents 6 m × 1.3 m × 2 m, at y = 2 m heading east.
    In branch_3 it is a passenger car (motor_vehicle) 1.8 m wide (about 71 in).
  - Observations every second from t = 0. The opening time (10 s) is passed at t = 10 s, and the
    judged instants are t = 10 s onward (`window`).
  - forbid/idle/blind: both at 25 m/s, centre distance 60 m, surface gap 46 m (about 151 ft).
    permit: centre distance 200 m, surface gap 186 m (about 610 ft).
  - branch_2: both at 20 m/s until t = 10 s with a 36 m gap; then the subject moves to lane 11 at
    30 m/s and is abreast of the truck at t = 14..16 s (inside the 15 s window ahead of t = 10 s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def subjectExtent : Q × Q × Q := (m 8, cm 130, m 2)
def truckExtent : Q × Q × Q := (m 6, cm 130, m 2)
def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def subjectClasses : List RoadUserClass := [.vehicleCombination, .truck]

/-- Two-lane two-way highway: one lane each way. -/
def twoWayLanes : List Structure :=
  [ Build.lane 10 [(m (-100), m 0), (m 2000, m 0), (m 2000, m 4), (m (-100), m 4)] Build.east
      none none (some 1) (some 1)
  , Build.lane 11 [(m (-100), m 4), (m 2000, m 4), (m 2000, m 8), (m (-100), m 8)] Build.west
      none none (some 1) (some 1) ]

/-- Divided highway: two lanes eastbound (lane 20 the leftmost, lane 21 to its right). -/
def dividedLanes : List Structure :=
  [ Build.lane 20 [(m (-100), m 4), (m 2000, m 4), (m 2000, m 8), (m (-100), m 8)] Build.east
      none (some 21) (some 1) (some 2)
  , Build.lane 21 [(m (-100), m 0), (m 2000, m 0), (m 2000, m 4), (m (-100), m 4)] Build.east
      (some 20) none (some 2) (some 2) ]

/-- Two trucks in the eastbound lane at 25 m/s, the leader `gap` metres (centre to centre) ahead. -/
def pairScene (gap : Int) (lanes : List Structure) (k : Nat) (t : Timestamp) : Scene :=
  let x : Int := 25 * (Int.ofNat k)
  Build.scene t (some 1)
    [ Build.user 1 subjectClasses (m x, m 2) Build.east (m 25) subjectExtent
    , Build.user 2 [.truck] (m (x + gap), m 2) Build.east (m 25) truckExtent ]
    lanes
    [ ]

/-- `forbid` (violated): A tractor-semitrailer combination wider than 80 inches has followed another truck wider than 80 inches in the same lane of a two-lane two-way highway (one lane each way) throughout the opening time, both moving at highway speed, with a gap well under 500 feet; it draws alongside no vehicle in the window ahead. -/
def forbidTrace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t => pairScene 60 twoWayLanes k t

/-- `permit` (compliant): The same trucks on the same highway, the follower keeping a gap of more than 500 feet. -/
def permitTrace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t => pairScene 200 twoWayLanes k t

/-- `idle` (not_applicable): The same trucks with a gap under 500 feet on a divided highway with two lanes in their direction. -/
def idleTrace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t => pairScene 60 dividedLanes k t

/-- `blind` (unknown): The trucks of the forbid scenario, but the gap between their bodies, their longitudinal overlap and their extents are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): A wide truck travels alone on a two-lane two-way highway; no vehicle is ahead of it. -/
def branch_1Trace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 subjectClasses (m (25 * (Int.ofNat k)), m 2) Build.east (m 25) subjectExtent ]
      twoWayLanes
      [ ]

/-- `branch_2` (not_applicable): A wide truck closes on a wide truck ahead with a gap under 500 feet and, within the window ahead, pulls out and draws alongside it to pass. -/
def branch_2Trace : Trace :=
  Build.trace 17 0 (Units.seconds 1) fun k t =>
    let kk : Int := Int.ofNat k
    let subject : RoadUser :=
      if k ≤ 10 then Build.user 1 subjectClasses (m (20 * kk), m 2) Build.east (m 20) subjectExtent
      else Build.user 1 subjectClasses (m (200 + 30 * (kk - 10)), m 6) Build.east (m 30) subjectExtent
    Build.scene t (some 1)
      [ subject
      , Build.user 2 [.truck] (m (50 + 20 * kk), m 2) Build.east (m 20) truckExtent ]
      twoWayLanes
      [ ]

/-- `branch_3` (not_applicable): A wide truck follows a passenger car (no truck, no combination) closely on a two-lane two-way highway. -/
def branch_3Trace : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t =>
    let x : Int := 25 * (Int.ofNat k)
    Build.scene t (some 1)
      [ Build.user 1 subjectClasses (m x, m 2) Build.east (m 25) subjectExtent
      , Build.user 2 [.motorVehicle] (m (x + 30), m 2) Build.east (m 25) carExtent ]
      twoWayLanes
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (10000, 13000)) : Scenario :=
  { name := name
    rule := "NRS_484B_127_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable (window := some (10000, 16000))
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_127_2
