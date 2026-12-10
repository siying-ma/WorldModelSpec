/-
  Witnesses for NRS_484B_307_5a_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - intersection X (region 20): the square x ∈ [-10, 10], y ∈ [0, 20];
  - lane L (region 10): x ∈ [0, 4], y ∈ [-60, 0], northbound, entering X; in `branch_6` the same strip
    is a roadway approach segment R (region 11) instead, with no lane;
  - crosswalk W (region 30, `branch_3` only): x ∈ [-6, 6], y ∈ [-4, 0], marking L's entrance;
  - signal head g (device 100) governing the approach carrier; it shows circular_red at the first
    instant and green_arrow(straight) alone from the second (the rise), unless stated otherwise;
  - s (track 1): a motor vehicle on x = 2 heading north, half-extents 2 m × 1 m; o (track 2): a
    motor vehicle (half-extents 2 m × 1 m) or a pedestrian (0.3 m × 0.3 m).
  Instants 1 s apart from t = 0. In `forbid` o stands in X heading south at 3 m/s
  (y = 11, 8, 5) while s comes north at 8 m/s (y = -22, -14, -6): at t = 1 s the centres meet
  within 2 s (closest distance 0 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : Q × Q × Q := (m 2, m 1, m 1)
def walker : Q × Q × Q := (cm 30, cm 30, cm 90)

def nth (xs : List Int) (k : Nat) : Int := xs.getD k 0

def laneL : Structure :=
  Build.lane 10 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)
def roadR : Structure :=
  { Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)
    with kind := .roadway }
def isectX : Structure := Build.rect 20 .intersection (m (-10)) (m 0) (m 10) (m 20)
def crossW : Structure :=
  { Build.rect 30 .crosswalk (m (-6)) (m (-4)) (m 6) (m 0) with
    entranceOf := [10], entranceObserved := true, marked := some true }

def red : List SignalIndication := [.circularRed]
def arrow : List SignalIndication := [.greenArrow .straight]
/-- Red until the first instant, then the arrow alone. -/
def redThenArrow (k : Nat) : List SignalIndication := if k = 0 then red else arrow

/-- s on x = 2 heading north at `y`, speed `v`, longitudinal acceleration `a` (none: unobserved). -/
def sAt (y : Int) (v : Int) (a : Option Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 2, m y) Build.north (Units.metresPerSecond v) car)
    (fun kin => { kin with accelLongitudinal := a.map Units.metresPerSecondSq })

/-- o, a motor vehicle in X heading south at 3 m/s. -/
def oSouth (y : Int) : RoadUser := Build.user 2 [.motorVehicle] (m 2, m y) Build.south (Units.metresPerSecond 3) car

def forbidOY : List Int := [11, 8, 5]
def forbidSY : List Int := [-22, -14, -6]

/-- `forbid` (violated): head g governing s's approach lane changes to green_arrow(straight) alone while vehicle o is within x; o remains within x; s at 8 m/s with kin.accel_longitudinal 0 approaches o within p.conflict_horizon to below p.conflict_clearance -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 (some 0), oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `permit` (compliant): as forbid, but s halts on its approach lane until o clears x -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (-3) 0 (some 0), oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `idle` (not_applicable): g governing s's approach lane displays circular_red and s waits before x -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (-3) 0 (some 0), oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] red ]

/-- `blind` (unknown): as forbid, but s's kin.accel_longitudinal is not observed -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 none, oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `branch_1` (compliant): g shows green_arrow(straight) alone and s proceeds through x with no other road user in the scene -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth [-14, -6, 1, 9] k) 8 (some 0) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] arrow ]

/-- `branch_2` (compliant): as forbid, but o entered x only after g's arrow rose -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth [-22, -14, -6, 2] k) 8 (some 0),
        Build.user 2 [.motorVehicle] (m (nth [-17, -13, -9, -5] k), m 12) Build.east (Units.metresPerSecond 4) car ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `branch_3` (violated): a pedestrian walks in the crosswalk marking L's entrance since before the
    arrow rose; s comes on at 8 m/s, its centre passing within the pedestrian clearance. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 (some 0),
        Build.user 2 [.pedestrian] (Units.centimetres (nth [-50, 50, 150] k), m (-2)) Build.east
          (Units.metresPerSecond 1) walker ]
      [ laneL, isectX, crossW ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `branch_4` (compliant): as forbid, but s brakes at 3 m/s². -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) (nth [8, 6, 4] k) (some (-3)), oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `branch_5` (violated): s waits, enters X under the arrow alone without conflict, and once wholly
    within X (off its lane) bears down on o, standing in X since the arrow rose. -/
def branch_5Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth [-6, -6, -1, 6] k) (nth [0, 0, 5, 8] k) (some 0),
        Build.user 2 [.motorVehicle] (m 2, m 16) Build.north (Units.metresPerSecond 0) car ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (redThenArrow k) ]

/-- `branch_6` (violated): as forbid, but s's approach is a roadway approach segment, no lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 (some 0), oSouth (nth forbidOY k) ]
      [ roadR, isectX ]
      [ Build.signal 100 [11] (redThenArrow k) ]

/-- `branch_7` (not_applicable): as forbid, but the arrow is shown beside circular_red, not alone. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 (some 0), oSouth (nth forbidOY k) ]
      [ laneL, isectX ]
      [ Build.signal 100 [10] (if k = 0 then red else [.circularRed, .greenArrow .straight]) ]

/-- `branch_8` (not_applicable): as forbid, but g governs only the roadway approach segment R that
    lies beneath s's lane L; L enters X, so R is no approach carrier of s (lanes first) and g, not
    governing L, does not face s. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth forbidSY k) 8 (some 0), oSouth (nth forbidOY k) ]
      [ laneL, roadR, isectX ]
      [ Build.signal 100 [11] (redThenArrow k) ]

/-- `branch_9` (compliant): as branch_2 (o enters X after the arrow of g, governing L, rose), with a
    second head g' governing only the roadway segment R beneath L, whose arrow alone rises while o
    is within X; R is no approach carrier of s (L enters X), so g' does not face s and o is owed no
    yield through it. -/
def branch_9Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (nth [-22, -14, -6, 2] k) 8 (some 0),
        Build.user 2 [.motorVehicle] (m (nth [-17, -13, -9, -5] k), m 12) Build.east (Units.metresPerSecond 4) car ]
      [ laneL, roadR, isectX ]
      [ Build.signal 100 [10] (redThenArrow k),
        Build.signal 101 [11] (if k < 2 then red else arrow) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant (last := 3000)
  , witness "branch_2" branch_2Trace .compliant (last := 3000)
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated (last := 3000)
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant (last := 3000) ]

end TrafficSpecWitness.NRS_484B_307_5a_o2
