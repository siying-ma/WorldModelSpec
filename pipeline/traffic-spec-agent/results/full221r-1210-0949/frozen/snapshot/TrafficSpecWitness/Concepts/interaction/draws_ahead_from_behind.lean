/-
  Witnesses for drv.interaction.draws_ahead_from_behind.

  Geometry (metres, +x east, +y north). Two eastbound lanes: lane 10, y ∈ [−2, 2] (b's), and lane
  11, y ∈ [2, 6] (a's, the next lane to the left), both x ∈ [−50, 200]. Two cars, half-extent
  2 m × 1 m × 0.75 m, heading east: a = track 1 at y = 4, b = track 2 at y = 0. Observed at three
  instants 1 s apart (0, 1000, 2000 ms); every scenario is judged at t = 2000 ms only (`window`),
  the observation of the event. The bearing and the longitudinal overlap are computed by Core from
  the kinematics (no relation is supplied): along the east heading the two bodies' projections
  share 4 − |xa − xb| m, a gap where negative.
  - holds: b at x = 10, 20, 30 (10 m/s), a at x = 0, 20, 40 (20 m/s): a wholly behind b at t = 0
    (10 m apart), abreast at t = 1 s, b wholly behind a at t = 2 s (10 m apart).
  - fails: b at x = 10, 20, 30, a at x = 0, 10, 20 (both 10 m/s): a wholly behind b throughout; at
    t = 2 s b is ahead of a, not behind it.
  - blind: the trace of holds with `rel.longitudinal_overlap` and `kin.extent` unobserved, so
    whether either body lies wholly behind the other is unknown at every observation, t = 2 s
    included.
  The concept has no parameter: the instance fills nothing.
-/
import TrafficSpec.Concepts.interaction.draws_ahead_from_behind
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.draws_ahead_from_behind

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: no literal formal, no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.draws_ahead_from_behind@w"
    concept := "drv.interaction.draws_ahead_from_behind"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- b's lane (10) and the next lane to its left (11), both eastbound. -/
def lanes : List Structure :=
  [ Build.lane 10 [(m (-50), m (-2)), (m 200, m (-2)), (m 200, m 2), (m (-50), m 2)] Build.east
      (left := some 11)
  , Build.lane 11 [(m (-50), m 2), (m 200, m 2), (m 200, m 6), (m (-50), m 6)] Build.east
      (right := some 10) ]

/-- A car heading east at (x, y) with speed v. -/
def car (track : TrackId) (x y : Int) (v : Int) : RoadUser :=
  Build.user track [.motorVehicle] (m x, m y) Build.east (Units.metresPerSecond v) (m 2, m 1, cm 75)

/-- Two cars: a starting at x = 0 with speed `va`, b starting at x = 10 with speed `vb`. -/
def pairTrace (va vb : Int) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (va * k) 4 va
      , car 2 (10 + vb * k) 0 vb ]
      lanes
      []

/-- `holds` (compliant): a follows b in the next lane, wholly behind it at t=0 s, abreast at t=1 s, and at t=2 s b lies wholly behind a: the concept holds at t=2 s. -/
def holdsTrace : Trace := pairTrace 20 10

/-- `fails` (violated): a stays wholly behind b throughout; at t=2 s b does not lie wholly behind a: the concept does not hold. -/
def failsTrace : Trace := pairTrace 10 10

/-- `blind` (unknown): as in holds, but the longitudinal overlap of the two bodies is not observed at t=2 s. -/
def blindTrace : Trace := pairTrace 20 10

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("a", 1), ("b", 2)]
    expected := expected
    window := some (2000, 2000) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent"] ]

end TrafficSpecWitness.Concepts.interaction.draws_ahead_from_behind
