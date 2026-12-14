/-
  Witnesses for drv.motion.reversing.

  One car, track 1, at (0, 0) m, heading east, half-extent 2.5 m × 1 m × 0.75 m, observed at three
  instants 1 s apart (0, 1000, 2000 ms); no structures, no devices. The instance sets
  speed_tolerance to 0.1 m/s.
  - holds: velocity 1.5 m/s west (component along the heading −1.5 m/s < −0.1 m/s).
  - fails: velocity 3 m/s east (component +3 m/s).
  - blind: heading east, velocity 1.5 m/s west in the scene but `kin.velocity` masked by the
    manifest, so the component is unknown.
-/
import TrafficSpec.Concepts.motion.reversing
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.reversing

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: speed_tolerance 0.1 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.reversing@w"
    concept := "drv.motion.reversing"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- 1.5 m/s. -/
def backSpeed : Q := Units.micrometresPerSecond 1500000

/-- A car at the origin heading east whose velocity is `speed` toward `dir`. -/
def car (dir : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 0, m 0) Build.east speed (cm 250, m 1, cm 75))
    fun k => { k with velocity := some (Build.scale dir speed), speed := some speed }

/-- `holds` (compliant): A car's heading points east and its velocity is 1.5 m/s west. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car Build.west backSpeed] [] []

/-- `fails` (violated): A car's heading points east and its velocity is 3 m/s east. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car Build.east (Units.metresPerSecond 3)] [] []

/-- `blind` (unknown): A car's heading is east and its velocity is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car Build.west backSpeed] [] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.Concepts.motion.reversing
