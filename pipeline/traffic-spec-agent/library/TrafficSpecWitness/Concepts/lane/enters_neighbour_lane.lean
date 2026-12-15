/-
  Witnesses for drv.lane.enters_neighbour_lane.

  Geometry (the witness's own figures): a two-lane one-direction roadway running east.
  - lane 2, region 100 (origin): the rectangle x 0…100 m, y 0…3.5 m, direction east, its left
    neighbour region 101, ordinal 2 of 2;
  - lane 1, region 101 (target): x 0…100 m, y 3.5…7 m, direction east, its right neighbour
    region 100, ordinal 1 of 2;
  - an intersection, region 102: x 100…120 m, y 0…7 m, ahead of the car, never reached.
  A car, track 1 (half-extent 225 × 90 × 75 cm), heading east at 6 m/s, x = 20, 26, 32 m at
  t = 0, 1, 2 s; occupancy is derived from the footprint.
  - holds: its centre at y = 1.75, 2.30, 2.90 m: its body (y ± 0.9 m) lies within lane 2 at
    t = 0 and 1 s and first overlaps lane 1 at t = 2 s (it spans 2.0…3.8 m), still on lane 2. The
    window is the instant t = 2 s, the entry.
  - fails: its centre stays at y = 1.75 m: it never overlaps lane 1; false at every observation.
  - blind: the holds motion; neither lane records a neighbour, an ordinal or a count, and the
    manifest masks `st.lane_adjacency`; window t = 2 s.
  Instance: side left, alignment_tolerance 0.9 (about 25.8°); the heading is along the lane, the
  dot product 1.
-/
import TrafficSpec.Concepts.lane.enters_neighbour_lane
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.lane.enters_neighbour_lane

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: origin ↦ 100 (lane 2), target ↦ 101 (lane 1), in every trace

def inst : Concept.Instance :=
  { name := "drv.lane.enters_neighbour_lane@w"
    concept := "drv.lane.enters_neighbour_lane"
    literals := [("side", "left")]
    nats := []
    params := [("alignment_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 2 (origin), with its neighbour relation recorded or not. -/
def lane2 (recorded : Bool) : Structure :=
  { Build.rect 100 .lane (m 0) (m 0) (m 100) (cm 350) with
    lane := some (if recorded then
      { direction := some Build.east, leftNeighbour := some 101,
        ordinalFromLeft := some 2, countInDirection := some 2 }
      else { direction := some Build.east }) }

/-- Lane 1 (target), with its neighbour relation recorded or not. -/
def lane1 (recorded : Bool) : Structure :=
  { Build.rect 101 .lane (m 0) (cm 350) (m 100) (m 7) with
    lane := some (if recorded then
      { direction := some Build.east, rightNeighbour := some 100,
        ordinalFromLeft := some 1, countInDirection := some 2 }
      else { direction := some Build.east }) }

/-- The intersection ahead, never reached. -/
def junction : Structure := Build.rect 102 .intersection (m 100) (m 0) (m 120) (m 7)

def ext : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The car at x (cm), y (cm), heading east. -/
def car (xcm ycm : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, cm ycm) Build.east (Units.metresPerSecond 6) ext

/-- The lateral position of the car's centre (cm) at observation k, moving into lane 1. -/
def driftY (k : Nat) : Int :=
  match k with
  | 0 => 175
  | 1 => 230
  | _ => 290

def xAt (k : Nat) : Int := 2000 + 600 * (k : Int)

/-- `holds` (compliant): A car travels along lane 2 of a two-lane one-direction roadway, heading along the lane's direction; lane 1 is recorded as lane 2's left neighbour. At observation k its body first overlaps lane 1 while still overlapping lane 2, outside any intersection: the concept holds at k with origin lane 2, target lane 1, side left. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (xAt k) (driftY k) ]
      [ lane2 true, lane1 true, junction ]
      [ ]

/-- `fails` (violated): The same car keeps its body within lane 2 throughout: it never overlaps lane 1, so the concept is false at every observation. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (xAt k) 175 ]
      [ lane2 true, lane1 true, junction ]
      [ ]

/-- `blind` (unknown): The car's body first overlaps lane 1 at observation k as in holds, but the source records no neighbour relation between lane 1 and lane 2 and neither lane's ordinal or count: whether lane 1 is the left neighbour is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (xAt k) (driftY k) ]
      [ lane2 false, lane1 false, junction ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("origin", 100), ("target", 101)]
    expected := expected
    window := window }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant [] (some (2000, 2000))
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"] (some (2000, 2000)) ]

end TrafficSpecWitness.Concepts.lane.enters_neighbour_lane
