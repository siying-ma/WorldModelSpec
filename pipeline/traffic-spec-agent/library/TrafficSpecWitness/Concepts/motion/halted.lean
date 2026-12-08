/-
  Witnesses for drv.motion.halted.

  One road user, track 1, a motor vehicle of half-extent 2.5 m × 1 m × 0.75 m, at (0, 0) heading
  east, observed at three instants 0 ms, 1000 ms, 2000 ms. No structures, no devices.
  The instance gives speed_tolerance = 0.1 m/s (100000 µm/s).
  - holds: the speed reads 0 m/s at every instant (at most the tolerance).
  - fails: the speed reads 10 m/s at every instant (well above the tolerance).
  - blind: the scene records a speed of 0 m/s but the manifest masks kin.speed, so the speed is not
    observed and the comparison is unknown.
-/
import TrafficSpec.Concepts.motion.halted
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.halted

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: speed_tolerance = 0.1 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.halted@w"
    concept := "drv.motion.halted"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Track 1 at the origin heading east at the given speed. -/
def x (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, m 0) Build.east speed (cm 250, m 1, cm 75)

/-- `holds` (compliant): x's kin.speed reads zero at the observation. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ x (Units.metresPerSecond 0) ]
      [ ]
      [ ]

/-- `fails` (violated): x's kin.speed is well above the speed tolerance at the observation. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ x (Units.metresPerSecond 10) ]
      [ ]
      [ ]

/-- `blind` (unknown): x's kin.speed is not observed at the observation (masked by the manifest). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ x (Units.metresPerSecond 0) ]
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

end TrafficSpecWitness.Concepts.motion.halted
