/-
  Witnesses for drv.interaction.ahead_within_travel_time.

  Geometry (metres, +x east, +y north). No region is needed: the concept reads no lane or region.
  Cars of half-extent 2 m × 1 m × 0.75 m. a = track 1 heads east along y = 0 at 10 m/s, at
  x = 10·k at the observations k = 0, 1, 2 (0, 1000, 2000 ms). b = track 2 lies at y = 3 (a lateral
  offset of 3 m, which the concept does not read). The instance gives horizon = 4 s, so the reach
  of a is 10 m/s · 4 s = 40 m. The bearing of b from a is computed by Core from the kinematics (no
  relation is supplied): in a's frame its longitudinal component is xb − xa.
  - holds: b stands at x = 30 (speed 0, heading east): longitudinal offsets 30, 20, 10 m, each
    positive and at most 40 m.
  - fails: b heads west at 40 m/s from x = 50: b at 50, 10, −30; offsets 50 m (ahead, farther than
    40 m), 0 m (abreast), −50 m (behind): false at every observation.
  - blind: the trace of holds with `kin.speed` unobserved: the bound a's speed · horizon is
    unknown, the offset positive, so the conjunction is unknown.
-/
import TrafficSpec.Concepts.interaction.ahead_within_travel_time
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.ahead_within_travel_time

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: horizon = 4 s. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.ahead_within_travel_time@w"
    concept := "drv.interaction.ahead_within_travel_time"
    literals := []
    nats := []
    params := [("horizon", .lit (Units.seconds 4) .second)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- A car at (x, y) with heading h and speed v (m/s). -/
def car (track : TrackId) (x y : Int) (h : Vec) (v : Int) : RoadUser :=
  Build.user track [.motorVehicle] (m x, m y) h (Units.metresPerSecond v) (m 2, m 1, cm 75)

/-- a heading east at 10 m/s from x = 0; b at x = `bx0 + bdx·k`, y = 3, with heading `bh` and speed `bv`. -/
def pairTrace (bx0 bdx : Int) (bh : Vec) (bv : Int) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (10 * k) 0 Build.east 10
      , car 2 (bx0 + bdx * k) 3 bh bv ]
      []
      []

/-- `holds` (compliant): a moves along its heading; b stands ahead of a, its bearing from a longitudinal and positive and shorter than a's speed times horizon. -/
def holdsTrace : Trace := pairTrace 30 0 Build.east 0

/-- `fails` (violated): a moves along its heading; b lies behind a (longitudinal component of its bearing negative), or ahead but farther than a's speed times horizon. -/
def failsTrace : Trace := pairTrace 50 (-40) Build.west 40

/-- `blind` (unknown): b ahead of a as in holds, but a's speed is unobserved. -/
def blindTrace : Trace := pairTrace 30 0 Build.east 0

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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.Concepts.interaction.ahead_within_travel_time
