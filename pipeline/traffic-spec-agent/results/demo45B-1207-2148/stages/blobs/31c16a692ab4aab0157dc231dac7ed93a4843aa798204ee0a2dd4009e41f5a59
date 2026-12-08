/-
  Witnesses for drv.motion.stopping_distance.

  One road user, track 1 (a motor vehicle, half-extent 2 m × 1 m × 1 m), heading east on open
  ground with no structure or device; three observations 1 s apart (t = 0, 1000, 2000 ms). Its
  position advances with its speed at each instant; its measured speed is constant within a trace.
  The instance gives reaction_time 1 s and deceleration 5 m/s², and asserts the stopping distance
  in [59 m, 61 m].
  - holds: speed 20 m/s → 20·1 + 400/10 = 60 m, inside the bounds at every instant.
  - fails: speed 30 m/s → 30·1 + 900/10 = 120 m, outside the bounds.
  - blind: the holds scene, with kin.speed masked by the manifest: the distance is unknown.
-/
import TrafficSpec.Concepts.motion.stopping_distance
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.stopping_distance

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: reaction_time 1 s, deceleration 5 m/s², the
    stopping distance expected in [59 m, 61 m]. -/
def inst : Concept.Instance :=
  { name := "drv.motion.stopping_distance@w"
    concept := "drv.motion.stopping_distance"
    literals := []
    nats := []
    params := [("reaction_time", .lit (Units.seconds 1) .second),
               ("deceleration", .lit (Units.metresPerSecondSq 5) .metrePerSecondSq)]
    bounds := some (.lit (m 59) .metre, .lit (m 61) .metre)
  }

def instances : List Concept.Instance := [inst]

/-- Track 1 heading east at `v` m/s, at the position it reaches after `k` seconds. -/
def mover (v : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (v * k), m 0) Build.east (Units.metresPerSecond v)
    (m 2, m 1, m 1)

/-- `holds` (compliant): speed 20 m/s, reaction_time 1 s, deceleration 5 m/s^2: 20 + 40 = 60 m, within the asserted bounds [59, 61]. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover 20 k ]
      [ ]
      [ ]

/-- `fails` (violated): speed 30 m/s, same parameters: 30 + 90 = 120 m, outside the asserted bounds [59, 61]. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover 30 k ]
      [ ]
      [ ]

/-- `blind` (unknown): x's speed is not observed (masked by the manifest). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover 20 k ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.Concepts.motion.stopping_distance
