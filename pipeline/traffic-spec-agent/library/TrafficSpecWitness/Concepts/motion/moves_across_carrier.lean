/-
  Witnesses for drv.motion.moves_across_carrier.

  Geometry: lane 100, the rectangle x ∈ [0, 30] m, y ∈ [0, 4] m, designated direction east.
  A pedestrian (track 1, half-extent 0.3 × 0.3 × 0.9 m) walks at 1 m/s from (10 m, 0.5 m); three
  observations one second apart.
  - holds: heading north, velocity (0, 1) m/s: the component along the axis is 0 ≤ 0.1 × 1.
  - fails: heading (3/5, 4/5), velocity (0.6, 0.8) m/s: the component along the axis is
    0.6 > 0.1 × 1 (about 37° off the axis, well off the perpendicular).
  - blind: the holds trace with kin.velocity masked by the manifest.
  Instance: speed_tolerance 0.1 m/s, perpendicular_tolerance 1/10 (cos ≈ 84°).
-/
import TrafficSpec.Concepts.motion.moves_across_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.moves_across_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: c ↦ 100

def inst : Concept.Instance :=
  { name := "drv.motion.moves_across_carrier@w"
    concept := "drv.motion.moves_across_carrier"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond),
               ("perpendicular_tolerance", .lit (Units.ratio 1 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def laneC : Structure :=
  Build.lane 100 [(m 0, m 0), (m 30, m 0), (m 30, m 4), (m 0, m 4)] Build.east

def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def diag : Vec := (Units.ratio 3 5, Units.ratio 4 5)

/-- `holds` (compliant): A pedestrian walks across the lane at right angles to its designated direction. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (m 10, cm (50 + 100 * k)) Build.north
          (Units.metresPerSecond 1) pedExtent ]
      [ laneC ]
      [ ]

/-- `fails` (violated): The pedestrian walks diagonally across the lane, its motion well off the perpendicular. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (cm (1000 + 60 * k), cm (50 + 80 * k)) diag
          (Units.metresPerSecond 1) pedExtent ]
      [ laneC ]
      [ ]

/-- `blind` (unknown): The pedestrian walks, but its velocity is not observed. -/
def blindTrace : Trace := holdsTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("c", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.Concepts.motion.moves_across_carrier
