/-
  Witnesses for drv.interaction.overtaking.

  Geometry (every figure the witness's own). A straight eastbound roadway of two lanes, 200 m long:
  lane 11 (right, y's lane) covers 0 ≤ north ≤ 4 m, lane 12 (left) 4 ≤ north ≤ 8 m, both directed
  east, 12 the left neighbour of 11. Both road users are motor vehicles 4 m long and 2 m wide
  (half-extents 2 m, 1 m, 1 m), heading east. Positions advance with each user's speed.

  - holds (three observations 1 s apart): y (track 2) at 20 m/s centred 2 m north (in lane 11 only),
    at 20, 40, 60 m east; x (track 1) at 25 m/s centred 6 m north (in lane 12 only), at 12, 37, 62 m
    east. Along x's heading: at 0 s x spans 10–14 m and y 18–22 m (projections 4 m apart, y ahead,
    bearing longitudinal +8 m); at 1 s x 35–39 m, y 38–42 m (1 m shared, y ahead, +3 m); at 2 s
    x 60–64 m, y 58–62 m (2 m shared, y's centre 2 m behind x's). So the disjunction "overlap at least
    zero, or y ahead" is decided by the bearing alone at 0 s and by the overlap alone at 2 s; every
    condition holds at every observation.
  - fails (three observations 100 ms apart): x follows y in lane 11 at the same speed, 20 m/s: x
    centred 10 m east, y 20 m east, both 2 m north. x occupies no lane y does not, and its speed does
    not exceed y's.
  - blind: the holds geometry, with kin.speed unobserved: the speed excess is undecided, every other
    condition true.

  Instance: direction_tolerance 9/10 (headings within about 25.8°), speed_tolerance 1 m/s.
-/
import TrafficSpec.Concepts.interaction.overtaking
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.overtaking

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1, y ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.overtaking@w"
    concept := "drv.interaction.overtaking"
    literals := []
    nats := []
    params := [("direction_tolerance", .lit (Units.ratio 9 10) .ratio),
               ("speed_tolerance", .lit (Units.metresPerSecond 1) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Half-extents of both vehicles: 4 m long, 2 m wide, 2 m high. -/
def body : Q × Q × Q := (m 2, m 1, m 1)

/-- The right lane (y's), 0–4 m north, directed east, its left neighbour lane 12. -/
def rightLane : Structure :=
  Build.lane 11 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east
    (left := some 12) (right := none) (ordinal := some 2) (count := some 2)

/-- The left lane, 4–8 m north, directed east, its right neighbour lane 11. -/
def leftLane : Structure :=
  Build.lane 12 [(m 0, m 4), (m 200, m 4), (m 200, m 8), (m 0, m 8)] Build.east
    (left := none) (right := some 11) (ordinal := some 1) (count := some 2)

def lanes : List Structure := [rightLane, leftLane]

/-- x in the left lane at 25 m/s, abreast of y's rear; y in the right lane at 20 m/s. -/
def passingScene (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] (m (12 + 25 * k), m 6) Build.east (Units.metresPerSecond 25) body
    , Build.user 2 [.motorVehicle] (m (20 + 20 * k), m 2) Build.east (Units.metresPerSecond 20) body ]
    lanes
    []

/-- `holds` (compliant): x, faster than y, has moved into the lane left of y's lane and is abreast of y's rear, both heading east. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => passingScene k t

/-- `fails` (violated): x follows y in y's own lane at the same speed. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm (1000 + 200 * k), m 2) Build.east (Units.metresPerSecond 20) body
      , Build.user 2 [.motorVehicle] (cm (2000 + 200 * k), m 2) Build.east (Units.metresPerSecond 20) body ]
      lanes
      []

/-- `blind` (unknown): x's kin.speed is not observed while x is in the left lane abreast of y. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => passingScene k t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1), ("y", 2)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.Concepts.interaction.overtaking
