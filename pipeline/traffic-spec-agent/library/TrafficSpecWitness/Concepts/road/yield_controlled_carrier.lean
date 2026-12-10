/-
  Witnesses for drv.road.yield_controlled_carrier.

  Geometry (every figure the witness's own): lane 100, the carrier c, a rectangle from (0, 0) to
  (50, 4) m directed east; lane 101 a second lane from (0, 4) to (50, 8) m directed west. One
  passenger car (track 1) at (10, 2) m heading east at 5 m/s, half-extents 2.3 × 0.9 × 0.75 m.
  Three observations at 0, 1 and 2 s; the scene is the same at each.

  - holds: a stop sign (device 1) governs lane 100.
  - fails: a stop sign (device 1) and a yield sign (device 2) govern lane 101 only, and a traffic
    signal head (device 3) governing lane 100 shows a steady circular red, and a head (device 4)
    showing flashing red governs lane 101 only; what each device governs is observed, so no device
    of these kinds in that state governs lane 100.
  - blind: a stop sign (device 1) stands at (48, -1) m beside the lane; `dev.governs` is masked, so
    which regions it governs is unobserved.

  The instance has no literal formal and no parameter.
-/
import TrafficSpec.Concepts.road.yield_controlled_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.road.yield_controlled_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: c ↦ 100

/-- The instance every scenario speaks about: no literal formal and no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.road.yield_controlled_carrier@w"
    concept := "drv.road.yield_controlled_carrier"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m 2) Build.east (Units.metresPerSecond 5) (cm 230, cm 90, cm 75)

def laneC : Structure :=
  Build.lane 100 [(m 0, m 0), (m 50, m 0), (m 50, m 4), (m 0, m 4)] Build.east

def laneOther : Structure :=
  Build.lane 101 [(m 0, m 4), (m 50, m 4), (m 50, m 8), (m 0, m 8)] Build.west

/-- `holds` (compliant): A side-street lane is governed by a stop sign. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      [ laneC, laneOther ]
      [ Build.sign 1 .stopSign [100] ]

/-- `fails` (violated): A main-street lane is governed by no stop sign, no yield sign and no signal head, and the source observes what each device of the scene governs. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      [ laneC, laneOther ]
      [ Build.sign 1 .stopSign [101]
      , Build.sign 2 .yieldSign [101]
      , Build.signal 3 [100] [.circularRed]
      , Build.signal 4 [101] [.flashingRed] ]

/-- `blind` (unknown): A stop sign stands near the lane, but the source does not report which regions it governs. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      [ laneC, laneOther ]
      [ { Build.device 1 .stopSign [] (some (m 48, m (-1))) with governsObserved := false } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := []
    regions := [("c", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] ]

end TrafficSpecWitness.Concepts.road.yield_controlled_carrier
