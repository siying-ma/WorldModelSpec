/-
  Witnesses for drv.position.leaves_region.

  Region 100 is an intersection, the rectangle x ∈ [0, 20] m, y ∈ [-5, 5] m. Car 1 (half-length 2 m,
  half-width 1 m, half-height 1 m) heads east at 30 m/s; observations at t = 0 ms and t = 1000 ms.
  Occupancy is derived by Core from the footprint geometry.
  - holds: at t = 0 the car is centred at (10, 0), inside the region; at t = 1000 at (40, 0), its
    footprint x ∈ [38, 42] wholly outside. Window [1000, 1000]: the observation of leaving.
  - fails: the car is at (8, 0) then (12, 0), overlapping the region at both observations; the
    concept is false at t = 1000.
  - blind: as holds, but at t = 0 only the car's position is recorded (no heading, no extent), so
    its footprint and occupancy are unobserved there; `rel.occupies` is also masked in the manifest.
  The concept has no parameters and no literal formals.
-/
import TrafficSpec.Concepts.position.leaves_region
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.position.leaves_region

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: s ↦ 1
-- Formals ↦ regions: r ↦ 100

/-- The instance every scenario speaks about: no literal formals, no parameters. -/
def inst : Concept.Instance :=
  { name := "drv.position.leaves_region@w"
    concept := "drv.position.leaves_region"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def region100 : Structure := Build.rect 100 .intersection (m 0) (m (-5)) (m 20) (m 5)

def car (x : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond 30) (m 2, m 1, m 1)

/-- `holds` (compliant): A car's footprint overlaps the region at one observation and lies wholly outside it at the next; the concept holds at the second. -/
def holdsTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then car 10 else car 40 ]
      [ region100 ]
      [ ]

/-- `fails` (violated): A car's footprint overlaps the region at two consecutive observations. -/
def failsTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then car 8 else car 12 ]
      [ region100 ]
      [ ]

/-- `blind` (unknown): The car's occupancy of the region is unrecorded at the observation before. -/
def blindTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then Build.sparseUser 1 [.motorVehicle] (m 10, m 0) else car 40 ]
      [ region100 ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    regions := [("r", 100)]
    expected := expected
    window := some (1000, 1000) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] ]

end TrafficSpecWitness.Concepts.position.leaves_region
