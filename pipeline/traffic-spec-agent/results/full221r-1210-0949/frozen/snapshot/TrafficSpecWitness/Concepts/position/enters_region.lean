/-
  Witnesses for drv.position.enters_region.

  Geometry: intersection 100 is the rectangle x ∈ [0, 20], y ∈ [-10, 10]. Car 1 (motor vehicle,
  half-length 2 m, half-width 1 m, half-height 1 m) drives east along y = 0; its occupancy is
  derived from its footprint by `Build.scene`. Three observations at t = 0, 1000, 2000 ms.

  - holds: x = -10 (footprint [-12, -8], outside), x = 3 ([1, 5], inside), x = 15 (inside). Judged
    at t = 1000: inside here, outside before — it enters.
  - fails: x = 5, 10, 15, inside throughout. Judged at t = 2000: inside here and before — no entry.
  - blind: the holds trace with `rel.occupies` masked; judged at t = 1000, the occupancy at the
    observation before (and here) is unreported.

  The instance has no literal formals and no parameters.
-/
import TrafficSpec.Concepts.position.enters_region
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.position.enters_region

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: s ↦ 1
-- Formals ↦ regions: r ↦ 100  (the intersection, a structure of every trace)

def inst : Concept.Instance :=
  { name := "drv.position.enters_region@w"
    concept := "drv.position.enters_region"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The intersection the car enters. -/
def intersection : Structure := Build.rect 100 .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- Car 1 at `x` along y = 0, heading east at 13 m/s. -/
def car (x : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond 13) (m 2, m 1, m 1)

def holdsX : Nat → Int
  | 0 => -10
  | 1 => 3
  | _ => 15

def failsX : Nat → Int
  | 0 => 5
  | 1 => 10
  | _ => 15

/-- `holds` (compliant): A car's footprint is outside the intersection at one observation and overlaps it at the next: at that next observation it enters. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (holdsX k)] [intersection] []

/-- `fails` (violated): A car has been inside the intersection for several observations: at the judged observation it does not enter. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (failsX k)] [intersection] []

/-- `blind` (unknown): The source does not report whether the car overlaps the intersection at the observation before the judged one. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (holdsX k)] [intersection] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    regions := [("r", 100)]
    expected := expected
    window := window }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant [] (some (1000, 1000))
  , witness "fails" failsTrace .violated [] (some (2000, 2000))
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (some (1000, 1000)) ]

end TrafficSpecWitness.Concepts.position.enters_region
