/-
  Witnesses for drv.interaction.follows.

  Geometry (every figure the witness's own): one lane, region 10, the rectangle x ∈ [0, 200] m,
  y ∈ [0, 4] m, its direction east. Cars are 4 m long and 2 m wide (half-extents 2 m, 1 m, 1 m),
  heading east at 10 m/s along y = 2 m; three observations one second apart, every car advancing
  10 m per second. Occupancy is derived from the footprints (each car lies in lane 10).
  - holds: car 1 (a) at x = 20 + 10k, car 2 (b) at x = 30 + 10k; nothing between them.
  - fails: the same two cars and car 3 at x = 25 + 10k between them (footprints 18–22, 23–27,
    28–32 at k = 0, not touching).
  - blind: the holds scene, with rel.ahead_behind_in_lane and rel.occupies masked: the order in the
    lane is unknown, so the concept is unknown (headings still aligned).
  The instance gives heading_tolerance the cosine 9/10 (about 26°); the headings are equal (cosine 1).
-/
import TrafficSpec.Concepts.interaction.follows
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.follows

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

def inst : Concept.Instance :=
  { name := "drv.interaction.follows@w"
    concept := "drv.interaction.follows"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The lane all cars drive in. -/
def laneRegion : Structure :=
  Build.lane 10 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east

/-- A car heading east along the lane centre at 10 m/s, at `x0 + 10·k` metres. -/
def car (track : TrackId) (x0 : Int) (k : Nat) : RoadUser :=
  Build.user track [.motorVehicle] (m (x0 + 10 * (k : Int)), m 2) Build.east
    (Units.metresPerSecond 10) (m 2, m 1, m 1)

/-- `holds` (compliant): Two cars travel the same way in one lane, one directly behind the other with nothing between them. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 20 k, car 2 30 k ]
      [ laneRegion ]
      [ ]

/-- `fails` (violated): Two cars in one lane with a third car between them: the rear car does not follow the front one. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 20 k, car 3 25 k, car 2 30 k ]
      [ laneRegion ]
      [ ]

/-- `blind` (unknown): Two cars in what may be one lane, the source reporting neither their order in the lane nor the lanes their footprints occupy. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 20 k, car 2 30 k ]
      [ laneRegion ]
      [ ]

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
