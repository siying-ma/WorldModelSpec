/-
  Witnesses for drv.interaction.following.

  Geometry (every figure the witness's own): two eastbound lanes, 100 m long and 3.5 m wide —
  lane 10 for y ∈ [0, 3.5] m, lane 11 for y ∈ [3.5, 7] m (lane 11 is lane 10's left neighbour).
  Both road users are motor vehicles 4 m long and 2 m wide (half-extents 2, 1, 1 m), heading east at
  10 m/s; three observations 1 s apart, each moving 10 m east per second.
  - holds: x (track 1) in lane 10 at (5 + 10k, 1.75), y (track 2) in lane 10 at (20 + 10k, 1.75):
    y 15 m ahead of x in the lane both occupy, headings equal.
  - fails: y in lane 11 at (5 + 10k, 5.25), abreast of x: their footprints share no lane, so y is
    not ahead of x in a lane both occupy (the headings are still aligned).
  - blind: the holds geometry with `rel.ahead_behind_in_lane` and `st.lane_direction` unobserved,
    so the ahead relation is unknown while the headings are aligned.
  Occupancy is derived from the footprints (`Build.scene` without `occupies`); no relation is
  supplied. The instance gives `direction_tolerance` the cosine 0.9 (about 26°).
-/
import TrafficSpec.Concepts.interaction.following
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.following

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1, y ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: `direction_tolerance` the cosine 9/10. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.following@w"
    concept := "drv.interaction.following"
    literals := []
    nats := []
    params := [("direction_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 10 (right, y ∈ [0, 3.5] m) and lane 11 (left, y ∈ [3.5, 7] m), both eastbound. -/
def lanes : List Structure :=
  [ Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, cm 350), (m 0, cm 350)] Build.east
      (left := some 11) (right := none)
  , Build.lane 11 [(m 0, cm 350), (m 100, cm 350), (m 100, m 7), (m 0, m 7)] Build.east
      (left := none) (right := some 10) ]

def halfExt : Q × Q × Q := (m 2, m 1, m 1)

/-- A motor vehicle heading east at 10 m/s at `(x0 + 10k, yPos)`. -/
def car (track : TrackId) (x0 : Int) (yPos : Q) (k : Nat) : RoadUser :=
  Build.user track [.motorVehicle] (m (x0 + 10 * (k : Int)), yPos) Build.east
    (Units.metresPerSecond 10) halfExt (some (m (10 * (k : Int))))

/-- `holds` (compliant): y is ahead of x in the lane both occupy, both heading east. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 5 (cm 175) k, car 2 20 (cm 175) k ]
      lanes
      [ ]

/-- `fails` (violated): y is in the adjacent lane, abreast of x. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 5 (cm 175) k, car 2 5 (cm 525) k ]
      lanes
      [ ]

/-- `blind` (unknown): rel.ahead_behind_in_lane is not observed for the pair, nor the lanes' st.lane_direction, so Core cannot compute it. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 5 (cm 175) k, car 2 20 (cm 175) k ]
      lanes
      [ ]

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
  , witness "blind" blindTrace (.unknown []) ["rel.ahead_behind_in_lane", "st.lane_direction"] ]

end TrafficSpecWitness.Concepts.interaction.following
