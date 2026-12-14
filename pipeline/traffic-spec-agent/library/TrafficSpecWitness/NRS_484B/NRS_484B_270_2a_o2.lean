/-
  Witnesses for NRS_484B_270_2a_o2.

  Geometry (the witnesses' own figures). An eastbound carriageway of two lanes, x from -100 m to
  400 m: lane 10 (right, ordinal 2 of 2) for y in [0, 4] m, lane 11 (left, ordinal 1 of 2) for
  y in [4, 8] m; lane 10 records 11 as its left neighbour, 11 records 10 as its right.
  Four observations, 1 s apart (k = 0..3).
  - s (track 1): a car, half-extents 2 m × 0.9 m, at 15 m/s, x = -18 + 15k; in the right lane at
    y = 2.5 m (body y 1.6..3.4 m), or in the left lane at y = 6 m (body y 5.1..6.9 m).
  - the cyclist (track 2): half-extents 1 m × 0.3 m, at 6 m/s, x = 6k, y = 1 m (body 0.7..1.3 m).
    s comes abreast of it at k = 2 only (both at x = 0 m).
  - branch_1: a truck (track 3), half-extents 5 m × 1.2 m, in the left lane at y = 6 m, abreast of
    s at every instant (same x, same speed).
  - branch_2: a car (track 3), half-extents 2 m × 0.9 m, in the left lane at y = 6 m and 25 m/s,
    x = -14 + 25(k - 2): at k = 2 its front is 10 m behind s's rear, a surface gap of about 10.1 m
    against the 15 m/s × 2.0 s = 30 m the reading's critical gap requires.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rightLane : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 400, m 0), (m 400, m 4), (m (-100), m 4)] Build.east
    (left := some 11) (right := none) (ordinal := some 2) (count := some 2)

def leftLane : Structure :=
  Build.lane 11 [(m (-100), m 4), (m 400, m 4), (m 400, m 8), (m (-100), m 8)] Build.east
    (left := none) (right := some 10) (ordinal := some 1) (count := some 2)

def lanes : List Structure := [rightLane, leftLane]

def carExtent : Q × Q × Q := (m 2, cm 90, cm 75)

/-- s's x at observation k. -/
def sx (k : Nat) : Q := m (-18 + 15 * (k : Int))

/-- s in the right lane. -/
def carRight (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (sx k, cm 250) Build.east (Units.metresPerSecond 15) carExtent

/-- s in the left lane. -/
def carLeft (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (sx k, m 6) Build.east (Units.metresPerSecond 15) carExtent

/-- The cyclist in the right lane. -/
def cyclist (k : Nat) : RoadUser :=
  Build.user 2 [.bicycle] (m (6 * (k : Int)), m 1) Build.east (Units.metresPerSecond 6) (m 1, cm 30, cm 90)

/-- `forbid` (violated): Two lanes in one direction; a cyclist rides at 6 m/s in the right lane; s, a car at 15 m/s, passes it while staying in the right lane; the left lane is empty. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carRight k, cyclist k] lanes []

/-- `permit` (compliant): Same road; s moves wholly into the left lane before coming alongside the cyclist and passes it from there. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [if k == 0 then carRight k else carLeft k, cyclist k] lanes []

/-- `idle` (not_applicable): s drives in the right lane with no bicycle, electric bicycle or electric scooter in the scene. It passes a slower car (track 2) in its lane as it would the cyclist. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carRight k
      , Build.user 2 [.motorVehicle] (m (6 * (k : Int)), m 1) Build.east (Units.metresPerSecond 6) (m 1, cm 30, cm 90) ]
      lanes []

/-- `blind` (unknown): As in forbid, but the lanes' neighbour records and counts are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As in forbid, but a truck in the left lane is abreast of s: the lane is not available. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carRight k, cyclist k
      , Build.user 3 [.motorVehicle, .truck] (sx k, m 6) Build.east (Units.metresPerSecond 15) (m 5, cm 120, cm 150) ]
      lanes []

/-- `branch_2` (not_applicable): As in forbid, but a car in the left lane is 10 m behind s, closing at 25 m/s while s travels at 15 m/s: moving into the lane is not reasonably safe. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carRight k, cyclist k
      , Build.user 3 [.motorVehicle] (m (-14 + 25 * ((k : Int) - 2)), m 6) Build.east (Units.metresPerSecond 25) carExtent ]
      lanes []

/-- `branch_3` (violated): As in forbid, but a car travels in the left lane 60 m ahead of s
    (centre to centre) at s's speed: no overlap with s and a surface gap of about 56 m, so the lane
    is still available and moving into it reasonably safe; s stays in the cyclist's lane. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carRight k, cyclist k
      , Build.user 3 [.motorVehicle] (Q.add (sx k) (m 60), m 6) Build.east (Units.metresPerSecond 15) carExtent ]
      lanes []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_2a_o2"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_2a_o2
