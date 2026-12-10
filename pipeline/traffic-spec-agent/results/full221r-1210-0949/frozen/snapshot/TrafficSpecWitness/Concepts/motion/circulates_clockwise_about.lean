/-
  Witnesses for drv.motion.circulates_clockwise_about.

  Geometry (the witness's own figures): region 100 is a roundabout, a 40 m square from (−20, −20)
  to (20, 20) with its reference point at the origin (0, 0). Road user 1, a motor vehicle with half-extents
  2.25 m × 0.9 m × 0.75 m, has its reference point at (10 m, 0 m): r's reference point lies due
  west of it, offset d = (10, 0). Three instants at 0 s, 1 s, 2 s, the scene the same at each.
  - holds: u heads and moves due south at 5 m/s, v = (0, −5): cross = 10·(−5) − 0·0 = −50 < 0 and
    2500 > 1²·100, so clockwise.
  - fails: u heads and moves due north at 5 m/s, v = (0, 5): cross = +50, counter-clockwise.
  - blind: as holds, with kin.velocity masked on the source.
  The instance gives speed_tolerance = 1 m/s.
-/
import TrafficSpec.Concepts.motion.circulates_clockwise_about
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.circulates_clockwise_about

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: r ↦ 100 (a structure of every trace)

/-- The instance every scenario speaks about: speed_tolerance = 1 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.circulates_clockwise_about@w"
    concept := "drv.motion.circulates_clockwise_about"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.metresPerSecond 1) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- r: a 40 m × 40 m square roundabout centred on the origin, its reference point at the origin. -/
def centre : Structure :=
  { Build.rect 100 .roundabout (m (-20)) (m (-20)) (m 20) (m 20) with position := some (m 0, m 0) }

/-- u at (10 m, 0 m), due east of r's reference point, moving along `h` at 5 m/s. -/
def mover (h : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m 0) h (Units.metresPerSecond 5) (cm 225, cm 90, cm 75)

/-- `holds` (compliant): r's reference point lies due west of u; u moves due south at a speed well above speed_tolerance: the offset-velocity cross product is negative and its square exceeds the bound, so u travels clockwise about r's reference point. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [mover Build.south] [centre] []

/-- `fails` (violated): Same positions; u moves due north at a speed well above speed_tolerance: the cross product is positive, the travel is counter-clockwise, and the concept is false. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [mover Build.north] [centre] []

/-- `blind` (unknown): Same positions; u's velocity is not observed on the source: the sense of travel cannot be computed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [mover Build.south] [centre] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.Concepts.motion.circulates_clockwise_about
