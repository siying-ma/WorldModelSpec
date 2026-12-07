/-
  Witnesses for LVMC_11_38_050.

  Geometry (the witness's own figures, nowhere in the rule): a straight two-lane carriageway, both
  lanes eastbound, x from -50 m to 50 m. Lane 10 (north, ordinal 1 of 2) spans y 4..8 m; lane 11
  (south, ordinal 2 of 2) spans y 0..4 m; lane 11's left neighbour is 10, lane 10's right is 11.
  The lane line lies at y = 4 m. Every body heads east.

  Bodies: the subject (track 1) is a two-wheeler, half-extents 1 m × 0.4 m × 0.6 m; straddling, its
  centre is on the line (y = 4 m, footprint y 3.6..4.4 m, over both lanes); within a lane, at
  y = 2 m (footprint 1.6..2.4 m, lane 11 only). Car b (track 2), half-extents 2.25 m × 0.9 m × 0.75 m,
  at y = 6 m (lane 10 only) or y = 2 m (lane 11 only).

  Instants 0, 1, 2 s. Passing a queued car: b at rest at x = 0 (body x -2.25..2.25), the subject at
  2 m/s at x = -2, 0, 2 (body overlapping b's along the heading at every instant): its speed exceeds
  b's by 2 m/s, far above p.halt_speed_tolerance (0.1 m/s); headings equal (cosine 1 > 0.9).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_38_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_38_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The north lane (ordinal 1 of 2), eastbound. -/
def laneNorth : Structure :=
  Build.lane 10 [(m (-50), m 4), (m 50, m 4), (m 50, m 8), (m (-50), m 8)] Build.east
    none (some 11) (some 1) (some 2)

/-- The south lane (ordinal 2 of 2), eastbound; its left neighbour is the north lane. -/
def laneSouth : Structure :=
  Build.lane 11 [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)] Build.east
    (some 10) none (some 2) (some 2)

def lanes : List Structure := [laneNorth, laneSouth]

def twoWheelExtent : Q × Q × Q := (m 1, cm 40, cm 60)
def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject of the given classes at lateral position `y`, moving east at 2 m/s past x = 0. -/
def subjectAt (classes : List RoadUserClass) (y : Q) (k : Nat) : RoadUser :=
  Build.user 1 classes (m (-2 + 2 * (k : Int)), y) Build.east (Units.metresPerSecond 2) twoWheelExtent

/-- Car b at rest at x = 0, lateral position `y`. -/
def queuedCar (y : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (m 0, y) Build.east (Units.metresPerSecond 0) carExtent

/-- The subject straddling the lane line and passing a queued car at lateral position `carY`. -/
def straddlePass (classes : List RoadUserClass) (carY : Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt classes (m 4) k, queuedCar carY] lanes []

/-- `forbid` (violated): Motorcycle s rides straddling the line between neighbouring same-direction lanes l1 and l2 (rel.occupies both) and moves abreast of car b, stopped in queue in l1, faster than b. -/
def forbidTrace : Trace := straddlePass [.motorcycle] (m 6)

/-- `permit` (compliant): Motorcycle s overtakes car b travelling in l1 while riding wholly within l2.
    b moves at 5 m/s in the north lane (x = 0, 5, 10); s at 10 m/s in the south lane (x = -4, 6, 16),
    abreast of b at 1 s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (-4 + 10 * (k : Int)), m 2) Build.east
          (Units.metresPerSecond 10) twoWheelExtent
      , Build.user 2 [.motorVehicle] (m (5 * (k : Int)), m 6) Build.east
          (Units.metresPerSecond 5) carExtent ]
      lanes []

/-- `idle` (not_applicable): the subject is of no class the rule names, straddling two lanes while
    passing a queued car. A bicycle stands in for the planned passenger car: under the run's reading
    `ru.motor_vehicle` is unresolved for DEF-NRS-484A-135::motorcycle, so a car's membership is
    unknown, never false; a bicycle is decidedly neither a motorcycle nor a moped. -/
def idleTrace : Trace := straddlePass [.bicycle] (m 6)

/-- `blind` (unknown): Motorcycle s overlaps two lanes while passing car b in one of them; whether the two lanes are neighbours of the same direction is unobserved. -/
def blindTrace : Trace := straddlePass [.motorcycle] (m 6)

/-- `branch_1` (not_applicable): Motorcycle s of DEF-NRS-484A-020::authorized_emergency_vehicle passes car b straddling two same-direction lanes. -/
def branch_1Trace : Trace := straddlePass [.motorcycle, .emergencyVehicle] (m 6)

/-- `branch_2` (compliant): Motorcycle s rides alone on a multilane road straddling a lane line; no other vehicle is in the scene: the duty binds s alone and is met. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt [.motorcycle] (m 4) k] lanes []

/-- `branch_3` (violated): the motorcycle straddles the line and passes a car queued in the other
    (south) lane of the pair. -/
def branch_3Trace : Trace := straddlePass [.motorcycle] (m 2)

/-- `branch_4` (violated): a moped (motor scooter) straddles the line and passes a car queued in the
    north lane. -/
def branch_4Trace : Trace := straddlePass [.moped] (m 6)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_38_050"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.LVMC_11_38_050
