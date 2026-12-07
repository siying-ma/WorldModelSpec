/-
  Witnesses for NRS_484B_203_1_o2.

  Geometry (the witness's own figures; none appears in the rule). A straight road along x
  (x ∈ [-100, 100] m). Two-lane two-way road: lane 10 (eastbound, y ∈ [-4, 0], direction east)
  and lane 11 (westbound, y ∈ [0, 4], direction west), each the only lane of its direction
  (count 1); the centre of the roadway is y = 0. The four-lane road of `idle` adds lane 12
  (eastbound, y ∈ [-8, -4]) and lane 13 (westbound, y ∈ [4, 8]), every lane of count 2.
  A shoulder 20 lies at y ∈ [-7, -4] on the two-lane road of `branch_7`.

  Bodies: cars of half-length 2.25 m, half-width 0.9 m, half-height 0.75 m. The subject (track 1)
  heads east at 10 m/s at x = k m; the oncoming car (track 2) heads west at 10 m/s at
  x = 2 - k m, so at the three instants (0, 100, 200 ms) the bodies share 2.5, 4.5 and 2.5 m
  along the subject's heading (abreast).

  Lateral reach into lane 11 (half-width 0.9 m less the offset of y = 0 from the subject's
  reference point): subject at y = -0.1 m reaches 0.8 m (bound 0.3 m broken by 0.5 m); subject
  at y = -2 m reaches -1.1 m (kept by 1.4 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_203_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_203_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def walkerExtent : Q × Q × Q := (cm 25, cm 30, cm 90)
def cruise : Q := Units.metresPerSecond 10
def dt : Q := Units.milliseconds 100

def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- Two-lane two-way road: one lane each way. -/
def eastLane : Structure :=
  Build.lane 10 (rectPoly (m (-100)) (m (-4)) (m 100) (m 0)) Build.east
    (ordinal := some 1) (count := some 1)
def westLane : Structure :=
  Build.lane 11 (rectPoly (m (-100)) (m 0) (m 100) (m 4)) Build.west
    (ordinal := some 1) (count := some 1)
def twoLaneRoad : List Structure := [eastLane, westLane]

/-- Four-lane road: two lanes each way. -/
def fourLaneRoad : List Structure :=
  [ Build.lane 10 (rectPoly (m (-100)) (m (-4)) (m 100) (m 0)) Build.east
      (right := some 12) (ordinal := some 1) (count := some 2)
  , Build.lane 12 (rectPoly (m (-100)) (m (-8)) (m 100) (m (-4))) Build.east
      (left := some 10) (ordinal := some 2) (count := some 2)
  , Build.lane 11 (rectPoly (m (-100)) (m 0) (m 100) (m 4)) Build.west
      (right := some 13) (ordinal := some 1) (count := some 2)
  , Build.lane 13 (rectPoly (m (-100)) (m 4) (m 100) (m 8)) Build.west
      (left := some 11) (ordinal := some 2) (count := some 2) ]

/-- The subject eastbound at lateral position `y`, `k` metres along. -/
def subjectAt (k : Nat) (y : Q) (speed : Q := cruise) (x0 : Int := 0) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (x0 + Int.ofNat k), y) Build.east speed carExtent

/-- The oncoming car westbound at lateral position `y`. -/
def oncomingAt (k : Nat) (y : Q) (speed : Q := cruise) (x0 : Int := 2) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 - Int.ofNat k), y) Build.west speed carExtent

/-- `forbid` (violated): On a two-lane two-way road (one lane each way) a car meets an oncoming car and passes it abreast with its own left side well across the centre into the oncoming car's lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10)), oncomingAt k (cm 250) ]
      twoLaneRoad
      [ ]

/-- `permit` (compliant): The same meeting, the car keeping its body within its own lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (m (-2)), oncomingAt k (cm 250) ]
      twoLaneRoad
      [ ]

/-- `idle` (not_applicable): The same encroaching meeting on a road with two lanes in each direction. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10)), oncomingAt k (cm 250) ]
      fourLaneRoad
      [ ]

/-- `blind` (unknown): The forbid meeting, but neither the subject's width nor the longitudinal overlap of the two bodies is observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): A car straddles the centre of a two-lane two-way road with no other road user present. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10)) ]
      twoLaneRoad
      [ ]

/-- `branch_2` (not_applicable): the subject stands at rest across the centre while the oncoming car passes it. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt 0 (cm (-10)) Q.zero, oncomingAt k (cm 250) ]
      twoLaneRoad
      [ ]

/-- `branch_3` (not_applicable): the subject crosses the centre beside a car parked facing it in the other lane. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10)), oncomingAt 0 (cm 250) Q.zero ]
      twoLaneRoad
      [ ]

/-- `branch_4` (not_applicable): the subject crosses the centre beside a pedestrian walking the other way in the other lane. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10))
      , Build.user 2 [.pedestrian] (m 1, cm 150) Build.west (Units.metresPerSecond 1) walkerExtent ]
      twoLaneRoad
      [ ]

/-- `branch_5` (not_applicable): the subject crosses the centre while the oncoming car is still far ahead, not abreast. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm (-10)), oncomingAt k (cm 250) (x0 := 40) ]
      twoLaneRoad
      [ ]

/-- `branch_6` (compliant): the subject keeps within its own lane while the oncoming car straddles the centre into it. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (m (-2)), oncomingAt k (cm 20) ]
      twoLaneRoad
      [ ]

/-- `branch_7` (not_applicable): the subject drives on the paved shoulder, on no lane, as the oncoming car passes. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (m (-6)), oncomingAt k (cm 250) ]
      (twoLaneRoad ++
        [ { Build.region 20 .shoulder (rectPoly (m (-100)) (m (-7)) (m 100) (m (-4)))
            with paved := some true } ])
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_203_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_203_1_o2
