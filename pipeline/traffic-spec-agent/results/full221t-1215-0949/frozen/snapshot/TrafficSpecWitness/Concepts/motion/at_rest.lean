/-
  Witnesses for drv.motion.at_rest.

  Geometry (the witness's own figures): a single eastbound lane `10` from (-50, -2) to (50, 2) m and a
  stop line `20`, a strip from (0, -2) to (1, 2) m across it. Car 1 (half-extent 2.5 × 1 × 0.75 m)
  heads east. Three observations at t = 0, 1, 2 s.
  - `holds`: car 1 stands with its front at the stop line (centre at x = -3 m), sampled speed 0 m/s.
  - `fails`: car 1 rolls through the stop line at walking pace, 5 km/h (25/18 m/s), centre at
    x = -3, -1.6…, advancing 25/18 m per second (written as -3 + k·(25/18) m).
  - `blind`: car 1 near the stop line as in `holds`; `kin.speed` is masked by the manifest.
  The instance's tolerance `speed_tolerance` is 0.1 m/s (100000 µm/s), a speed resolution.
-/
import TrafficSpec.Concepts.motion.at_rest
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.at_rest

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: s ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: the tolerance is 0.1 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.at_rest@w"
    concept := "drv.motion.at_rest"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def laneRegion : Structure :=
  Build.lane 10 [(m (-50), m (-2)), (m 50, m (-2)), (m 50, m 2), (m (-50), m 2)] Build.east

def stopLine : Structure := Build.rect 20 .stopLine (m 0) (m (-2)) (m 1) (m 2)

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- Walking pace: 5 km/h. -/
def walkingPace : Q := Units.kmh 5

/-- `holds` (compliant): A car stands at a stop line; its sampled speed reads zero, within the tolerance. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-3), m 0) Build.east Q.zero carExtent ]
      [ laneRegion, stopLine ]
      [ ]

/-- `fails` (violated): A car rolls through the stop line at walking pace, its speed well above the tolerance. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle]
          (Q.add (m (-3)) (Q.mul (Q.ofInt k) walkingPace), m 0) Build.east walkingPace carExtent ]
      [ laneRegion, stopLine ]
      [ ]

/-- `blind` (unknown): A car near a stop line whose speed the source does not report at the observation. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-3), m 0) Build.east Q.zero carExtent ]
      [ laneRegion, stopLine ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.Concepts.motion.at_rest
