/-
  Witnesses for drv.interaction.follows.

  Geometry (metres, +x east, +y north), observed at three instants 1 s apart (0, 1000, 2000 ms);
  occupancy is derived from the footprints. Every car is a motor vehicle at rest, half-extent
  2 m × 1 m × 0.75 m. The instance sets heading_tolerance to 9/10 (a cosine).
  - lane 10: the rectangle x ∈ [−50, 50], y ∈ [0, 4], direction east.
  - lane 20 (holds only): the parallelogram (0, 2.5), (4, 2.5), (12, 9), (8, 9), direction
    (8, 6.5), crossing lane 10 to the north-east.
  - lane 30 (holds only): the parallelogram (8, 9), (12, 9), (20, 2.5), (16, 2.5), direction
    (8, −6.5), crossing lane 10 to the south-east.
  - car a = 1 at (0, 2), heading east, footprint x ∈ [−2, 2], y ∈ [1, 3].
  - car b = 2 at (20, 2), heading east, footprint x ∈ [18, 22], y ∈ [1, 3].
  - holds: car 3 at (10, 8), heading east, footprint x ∈ [8, 12], y ∈ [7, 9]. a's footprint
    overlaps lanes 10 and 20, b's lanes 10 and 30, car 3's lanes 20 and 30: car 3 is ahead of a
    through lane 20 and behind b through lane 30, but on no lane a and b share (only lane 10), so
    it is not between them; b is ahead of a in lane 10, headings aligned: a follows b.
  - fails: lane 10 only, car 3 at (10, 2), heading east, in lane 10 between a and b.
  - blind: lane 10 only, a and b as above; `rel.ahead_behind_in_lane` and `rel.occupies` masked.
-/
import TrafficSpec.Concepts.interaction.follows
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.follows

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: heading_tolerance 9/10. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.follows@w"
    concept := "drv.interaction.follows"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 10, eastbound, the lane a and b share. -/
def lane10 : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)] Build.east

/-- Lane 20, crossing lane 10 north-eastwards from a's footprint to car 3's. -/
def lane20 : Structure :=
  Build.lane 20 [(m 0, cm 250), (m 4, cm 250), (m 12, m 9), (m 8, m 9)] (m 8, cm 650)

/-- Lane 30, crossing lane 10 south-eastwards from car 3's footprint to b's. -/
def lane30 : Structure :=
  Build.lane 30 [(m 8, m 9), (m 12, m 9), (m 20, cm 250), (m 16, cm 250)] (m 8, cm (-650))

/-- A car at rest, heading east, at (`x`, `y`). -/
def car (track : TrackId) (x y : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east (Units.metresPerSecond 0) (m 2, m 1, cm 75)

/-- `holds` (compliant): Two cars travel the same way in one lane, one directly behind the other with nothing between them in that lane; a third car in a different lane that crosses theirs lies, in its own lane, ahead of the rear car and behind the front one, but its footprint is on no lane the two cars share. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car 1 (m 0) (m 2), car 2 (m 20) (m 2), car 3 (m 10) (m 8)]
      [lane10, lane20, lane30]
      []

/-- `fails` (violated): Two cars in one lane with a third car between them in that same lane: the rear car does not follow the front one. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car 1 (m 0) (m 2), car 2 (m 20) (m 2), car 3 (m 10) (m 2)]
      [lane10]
      []

/-- `blind` (unknown): Two cars in what may be one lane, the source reporting neither their order in the lane nor the lanes their footprints occupy. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car 1 (m 0) (m 2), car 2 (m 20) (m 2)]
      [lane10]
      []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("a", 1), ("b", 2)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["rel.ahead_behind_in_lane", "rel.occupies"] ]

end TrafficSpecWitness.Concepts.interaction.follows
