/-
  Witnesses for NRS_484B_270_2b_o2.

  Geometry (the witness's own figures, nowhere in the rule): a straight two-lane road along +x.
  Lane 1, eastbound, y ∈ [-4, 0], one lane in its direction; lane 2, westbound, y ∈ [0, 4], one lane
  in its direction; a shoulder 3 at y ∈ [-7, -4]. No highway, intersection, crest or elevated
  structure is built and s's road curvature is zero, so NRS 484B.213 and 484B.217 are not engaged.
  s (track 1) is a motor vehicle heading east, half-extents 2.5 × 1.0 m; the rider (track 2) heads
  east at 6 m/s, half-extents 0.9 × 0.3 m. Three observations 100 ms apart; s starts just behind the
  rider and draws level, so the bodies stay abreast (longitudinal offset at most 0.9 m, 1.9 m at
  25 m/s) at every observation. The surface gap is the lateral gap between the bodies' sides.
  Reading: 3 ft = 0.9144 m; 15 m/s × 0.05 s = 0.75 m (3 ft governs); 25 m/s × 0.05 s = 1.25 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2b_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2b_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The single eastbound lane, the single westbound lane, and the shoulder on the right. -/
def laneEast : Structure :=
  Build.lane 1 [(m (-100), m (-4)), (m 300, m (-4)), (m 300, m 0), (m (-100), m 0)] Build.east
    (ordinal := some 1) (count := some 1)
def laneWest : Structure :=
  Build.lane 2 [(m (-100), m 0), (m 300, m 0), (m 300, m 4), (m (-100), m 4)] Build.west
    (ordinal := some 1) (count := some 1)
def shoulder : Structure := Build.rect 3 .shoulder (m (-100)) (m (-7)) (m 300) (m (-4))

def road : List Structure := [laneEast, laneWest, shoulder]

/-- Two eastbound lanes (count 2) and one westbound lane beyond them. -/
def twoLaneEast : List Structure :=
  [ Build.lane 1 [(m (-100), m (-4)), (m 300, m (-4)), (m 300, m 0), (m (-100), m 0)] Build.east
      (left := some 4) (ordinal := some 2) (count := some 2)
  , Build.lane 4 [(m (-100), m 0), (m 300, m 0), (m 300, m 4), (m (-100), m 4)] Build.east
      (right := some 1) (ordinal := some 1) (count := some 2)
  , Build.lane 2 [(m (-100), m 4), (m 300, m 4), (m 300, m 8), (m (-100), m 8)] Build.west
      (ordinal := some 1) (count := some 1)
  , shoulder ]

/-- s at `speed` m/s and lateral position `y`, drawing level with the rider over the trace. -/
def car (k : Nat) (speed : Int) (y : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (Q.mk' (speed * k - (speed - 6)) 10, y) Build.east
      (Units.metresPerSecond speed) (cm 250, cm 100, cm 75)
    with roadCurvature := some Q.zero }

/-- The rider of the given classes at lateral position `y`, 6 m/s east. -/
def rider (k : Nat) (classes : List RoadUserClass) (y : Q) : RoadUser :=
  Build.user 2 classes (Q.mk' (6 * k) 10, y) Build.east (Units.metresPerSecond 6) (cm 90, cm 30, cm 90)

def passTrace (speed : Int) (carY : Q) (classes : List RoadUserClass) (riderY : Q)
    (structures : List Structure := road) (others : Nat → List RoadUser := fun _ => [])
    (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) ([car k speed carY, rider k classes riderY] ++ others k) structures devices

/-- `forbid` (violated): One lane in each direction; s, a car at 15 m/s, passes a cyclist riding at 6 m/s on the cyclist's left with a surface gap of 0.6 m, below the stated 3 feet. -/
-- rider y ∈ [-3.3, -2.7]; s y ∈ [-2.1, -0.1]: gap 0.6 m < 0.9144 m.
def forbidTrace : Trace := passTrace 15 (cm (-110)) [.bicycle] (cm (-300))

/-- `permit` (compliant): Same road; s passes the cyclist on its left with a surface gap of 1.5 m. -/
-- s y ∈ [-1.2, 0.8]: gap 1.5 m; s straddles the centre into the westbound lane (the case's act).
def permitTrace : Trace := passTrace 15 (cm (-20)) [.bicycle] (cm (-300))

/-- `idle` (not_applicable): s drives on the road with no bicycle, electric bicycle or electric scooter in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [car k 15 (cm (-200))] road []

/-- `blind` (unknown): As in forbid, but the gap between the bodies is not observed, nor are the bodies' extents or their longitudinal overlap, so the gap cannot be computed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s at 25 m/s passes the cyclist on its left with a surface gap of 1.0 m: above 3 feet but below s's speed times the clearance per unit speed. -/
-- s y ∈ [-1.7, 0.3]: gap 1.0 m ≥ 0.9144 m but < 1.25 m.
def branch_1Trace : Trace := passTrace 25 (cm (-70)) [.bicycle] (cm (-300))

/-- `branch_2` (violated): s passes the cyclist with a 2 m gap, but on the cyclist's right: the cyclist lies on s's left. -/
-- rider y ∈ [-1.1, -0.5]; s y ∈ [-5.1, -3.1] (lane 1 and shoulder): gap 2.0 m, rider on s's left.
def branch_2Trace : Trace := passTrace 15 (cm (-410)) [.bicycle] (cm (-80))

/-- `branch_3` (violated): as forbid, the rider on an electric bicycle. -/
def branch_3Trace : Trace := passTrace 15 (cm (-110)) [.electricBicycle] (cm (-300))

/-- `branch_4` (violated): as forbid, the rider on an electric scooter. -/
def branch_4Trace : Trace := passTrace 15 (cm (-110)) [.electricScooter] (cm (-300))

/-- `branch_5` (violated): the cyclist rides on the shoulder, in no lane; s, in the single eastbound
    lane, passes it with a 0.6 m gap. -/
-- rider y ∈ [-5.3, -4.7] (shoulder only); s y ∈ [-4.1, -2.1]: gap 0.6 m.
def branch_5Trace : Trace := passTrace 15 (cm (-310)) [.bicycle] (cm (-500))

/-- `branch_6` (not_applicable): two lanes in the cyclist's direction; s passes it 0.6 m off. -/
def branch_6Trace : Trace := passTrace 15 (cm (-110)) [.bicycle] (cm (-300)) twoLaneEast

/-- `branch_7` (compliant): a no-passing zone sign governs both lanes; s passes the cyclist on its
    left with a 1.0 m gap, staying in its own lane. -/
-- rider y ∈ [-3.8, -3.2]; s y ∈ [-2.2, -0.2]: gap 1.0 m ≥ 0.9144 m.
def branch_7Trace : Trace :=
  passTrace 15 (cm (-120)) [.bicycle] (cm (-350)) road (fun _ => [])
    [Build.zoneSign 10 [1, 2] .noPassing false (conditions := some {})]

/-- `branch_8` (compliant): as permit, with an oncoming car in the westbound lane that comes within
    1.7 m of s within 4 s: the pass is not safe, so the case does not hold; the duty is met. -/
def branch_8Trace : Trace :=
  passTrace 15 (cm (-20)) [.bicycle] (cm (-300)) road
    (fun k => [Build.user 3 [.motorVehicle] (Q.sub (m 100) (Q.mk' (15 * k) 10), cm 150) Build.west
                (Units.metresPerSecond 15) (cm 250, cm 100, cm 75)])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_2b_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_270_2b_o2
