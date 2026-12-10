/-
  Witnesses for drv.motion.standing.

  Geometry (the witness's own figures): a roadway `10`, a rectangle from (-50, -4) to (50, 4) m.
  Car 1 (half-extent 2.5 × 1 × 0.75 m) heads east. Three observations at t = 0, 1, 2 s.
  - `holds`: car 1 stands at (0, -2) m, sampled speed 0 m/s, every door closed (the source records
    an empty list of open doors).
  - `fails`: car 1 drives east along the roadway at 36 km/h (10 m/s), centre at x = -20 + 10·k m,
    every door closed.
  - `blind`: car 1 stands as in `holds`; `sig.door_open` is masked by the manifest.
  The instance's tolerance `speed_tolerance` is 0.1 m/s (100000 µm/s), a speed resolution.
-/
import TrafficSpec.Concepts.motion.standing
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.standing

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: s ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: the tolerance is 0.1 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.standing@w"
    concept := "drv.motion.standing"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-4)) (m 50) (m 4)

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- Driving speed: 36 km/h (10 m/s). -/
def drivingSpeed : Q := Units.kmh 36

/-- A car at rest at (0, -2) m with every door closed. -/
def standingCar : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (m 0, m (-2)) Build.east Q.zero carExtent)
    fun g => { g with doorsOpen := some [] }

/-- `holds` (compliant): A car is at rest with every door closed. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ standingCar ]
      [ roadway ]
      [ ]

/-- `fails` (violated): A car is moving along the roadway. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.motorVehicle]
            (Q.add (m (-20)) (Q.mul (Q.ofInt k) drivingSpeed), m (-2)) Build.east drivingSpeed carExtent)
          fun g => { g with doorsOpen := some [] } ]
      [ roadway ]
      [ ]

/-- `blind` (unknown): A car is at rest but the source records no door state. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ standingCar ]
      [ roadway ]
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"] ]

end TrafficSpecWitness.Concepts.motion.standing
