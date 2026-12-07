/-
  Witnesses for drv.motion.heading_left_or_reversed_from_carrier.

  Geometry (the witness's own figures): lane 100, the rectangle x ∈ [−2, 2] m, y ∈ [−50, 50] m,
  its designated direction north (0, 1). Road user 1, a motor vehicle (half-extents 2.25 m,
  0.90 m, 0.75 m) at (0, 0), moving at 5 m/s. Three instants at 0, 1, 2 s.

  The instance gives turn_cosine = 4/5 (a departure of about 36.9° counts as a turn).

  - `holds`: x points west (−1, 0) at every instant: cosine 0 < 4/5, cross product
    0·0 − 1·(−1) = 1 > 0 — a left turn across r. At the last instant x points south-south-east
    (1, −2) instead: cosine −2/√5 ≈ −0.894 < −4/5 with the cross product −1 < 0 — reversed from r
    though to the right of it, so the second disjunct decides there and every leaf does work.
  - `fails`: x points north-north-east (1, 2) at every instant: cosine 2/√5 ≈ 0.894 ≥ 4/5 —
    keeping its lane.
  - `blind`: the `holds` scene at its first instants (x moving west, r north) with x's heading not
    observed (and kin.heading absent from the manifest); x's occupancy is then unknown, as
    `Build.scene` derives it.
-/
import TrafficSpec.Concepts.motion.heading_left_or_reversed_from_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.heading_left_or_reversed_from_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: r ↦ 100 (lane 100, in every trace)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.motion.heading_left_or_reversed_from_carrier@w"
    concept := "drv.motion.heading_left_or_reversed_from_carrier"
    literals := []
    nats := []
    params := [("turn_cosine", .lit (Units.ratio 4 5) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 100, pointing north. -/
def lane100 : Structure :=
  Build.lane 100 [(m (-2), m (-50)), (m 2, m (-50)), (m 2, m 50), (m (-2), m 50)] Build.north

def car (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, m 0) heading (Units.metresPerSecond 5) (cm 225, cm 90, cm 75)

/-- West, a left turn across r. -/
def westward : Vec := Build.west
/-- South-south-east: reversed from r, to its right. -/
def reversedRight : Vec := (m 1, m (-2))
/-- North-north-east: within turn_cosine of r's direction. -/
def northNorthEast : Vec := (m 1, m 2)

/-- `holds` (compliant): r's direction points north; x points west, a left turn across r
    (at the last instant x points south-south-east, reversed from r). -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (if k < 2 then westward else reversedRight) ]
      [ lane100 ]
      [ ]

/-- `fails` (violated): r's direction points north; x points north-north-east, keeping its lane. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car northNorthEast ]
      [ lane100 ]
      [ ]

/-- `blind` (unknown): x's kin.heading is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.withKin (car westward) fun kn => { kn with heading := none } ]
      [ lane100 ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.heading"] ]

end TrafficSpecWitness.Concepts.motion.heading_left_or_reversed_from_carrier
