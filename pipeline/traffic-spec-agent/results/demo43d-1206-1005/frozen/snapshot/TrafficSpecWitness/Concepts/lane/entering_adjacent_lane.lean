/-
  Witnesses for drv.lane.entering_adjacent_lane.

  Two lanes of one direction, both pointing east (1, 0), 100 m long (x from −50 m to 50 m):
  lane 100 (l) y ∈ [0, 4] m and lane 101 (m) y ∈ [4, 8] m. Looking east, north is the left, so
  lane 101 is lane 100's left neighbour (and lane 100 is lane 101's right neighbour). One
  intersection, region 200, x ∈ [50, 70] m, y ∈ [0, 8] m, beyond the lanes' east end, which x
  never overlaps (so x overlaps no intersection, as every narrative has it, and the quantifier
  over the scene's intersections has a member to read). No device. One road user, track 1 (a motor vehicle, half-extent 2 m × 1 m × 1 m,
  heading east, 10 m/s), observed twice, at t = 0 and t = 50 ms; every scenario is judged at
  t = 50 ms (window [50, 50]). Occupancy is derived from the geometry (closed sets).
  The instance gives along_cosine 0.9.
  - holds: x at (0, 2) m at t = 0 (footprint y ∈ [1, 3]: lane 100 only) and at (0.5, 3.5) m at
    t = 50 ms (footprint y ∈ [2.5, 4.5]: lanes 100 and 101). Its overlap with 101 begins at
    50 ms, it overlaps 100 there, no intersection, heading along 100's direction (cosine 1 > 0.9):
    true at 50 ms.
  - fails: x at (0, 3.5) m and (0.5, 3.5) m: it straddles 100 and 101 at both observations, so the
    overlap with 101 did not begin at 50 ms: false there.
  - blind: the holds motion, the lanes recorded with their directions only — no neighbour, no
    ordinal or count, no successor list — and st.lane_adjacency masked: whether 101 is 100's
    neighbour is unknown, every other conjunct is true, so the body is unknown at 50 ms.
-/
import TrafficSpec.Concepts.lane.entering_adjacent_lane
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.lane.entering_adjacent_lane

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: l ↦ 100, m ↦ 101

/-- The instance every scenario speaks about: along_cosine 0.9. -/
def inst : Concept.Instance :=
  { name := "drv.lane.entering_adjacent_lane@w"
    concept := "drv.lane.entering_adjacent_lane"
    literals := []
    nats := []
    params := [("along_cosine", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 100 (l): y ∈ [0, 4] m, pointing east. -/
def lane100Box : List Vec := [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)]
/-- Lane 101 (m): y ∈ [4, 8] m, pointing east. -/
def lane101Box : List Vec := [(m (-50), m 4), (m 50, m 4), (m 50, m 8), (m (-50), m 8)]

/-- An intersection beyond the lanes' east end, x ∈ [50, 70] m, y ∈ [0, 8] m: present in the
    scene, never overlapped by x (its footprint stays within x ∈ [−2, 2.5] m). -/
def junction : Structure := Build.rect 200 .intersection (m 50) (m 0) (m 70) (m 8)

/-- The lanes with their adjacency recorded: 101 is 100's left neighbour. -/
def lanesKnown : List Structure :=
  [ Build.lane 100 lane100Box Build.east (left := some 101)
  , Build.lane 101 lane101Box Build.east (right := some 100)
  , junction ]

/-- The lanes with their directions only: no neighbour, ordinal, count or successor list. -/
def lanesBlind : List Structure :=
  [ Build.lane 100 lane100Box Build.east
  , Build.lane 101 lane101Box Build.east
  , junction ]

/-- Track 1 at `p`, heading east at 10 m/s. -/
def car (p : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] p Build.east (Units.metresPerSecond 10) (m 2, m 1, m 1)

/-- In lane 100 only at t = 0, straddling 100 and 101 at t = 50 ms. -/
def entering (k : Nat) : RoadUser :=
  if k == 0 then car (m 0, m 2) else car (cm 50, cm 350)

/-- Straddling 100 and 101 at both observations. -/
def straddling (k : Nat) : RoadUser :=
  if k == 0 then car (m 0, cm 350) else car (cm 50, cm 350)

/-- `holds` (compliant): Lanes 1 and 2 of one direction, 2 the left neighbour of 1, no intersection. x heading along lane 1's direction overlaps lane 1 only at t=0 and lane 1 and lane 2 at t=50 ms: the concept holds at t=50 ms with l=1, m=2. -/
def holdsTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1)
      [ entering k ]
      lanesKnown
      [ ]

/-- `fails` (violated): Same lanes; x already straddles lanes 1 and 2 at t=0 and at t=50 ms: the overlap with lane 2 did not begin at t=50 ms, so the concept fails there. -/
def failsTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1)
      [ straddling k ]
      lanesKnown
      [ ]

/-- `blind` (unknown): Same motion as holds, but the source records no adjacency between lanes 1 and 2 and no successor lists: whether lane 2 is lane 1's neighbour is unknown, so the concept is unknown at t=50 ms. -/
def blindTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1)
      [ entering k ]
      lanesBlind
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    regions := [("l", 100), ("m", 101)]
    expected := expected
    window := some (50, 50) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"] ]

end TrafficSpecWitness.Concepts.lane.entering_adjacent_lane
