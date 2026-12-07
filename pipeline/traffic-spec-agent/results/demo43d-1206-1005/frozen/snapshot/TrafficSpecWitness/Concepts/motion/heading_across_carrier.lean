/-
  Witnesses for drv.motion.heading_across_carrier.

  Geometry: lane 100 is the rectangle (0,0)–(50,4) with direction (1, 0) (east). Road user 1, a
  motor vehicle, stands at (10, 2), half-extents 2.5 × 1 × 0.75 m, speed 5 m/s, at three instants
  1 s apart. Its heading is (0.98481, 0.17365) ≈ (cos 10°, sin 10°) in `holds` and `blind`, and
  (0.98481, −0.17365) ≈ (cos 10°, −sin 10°) in `fails`. The cross product direction × heading is
  about 0.17365 in `holds` (inside [0.16, 0.18]) and about −0.17365 in `fails` (outside). `blind`
  is `holds` with st.lane_direction masked. The bounds [0.16, 0.18] are the witness's own.
-/
import TrafficSpec.Concepts.motion.heading_across_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.heading_across_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: r ↦ 100  (lane 100, a structure of every trace)

/-- The instance every scenario speaks about: no literal formals, no parameters; the expected
    interval [0.16, 0.18]. -/
def inst : Concept.Instance :=
  { name := "drv.motion.heading_across_carrier@w"
    concept := "drv.motion.heading_across_carrier"
    literals := []
    nats := []
    params := []
    bounds := some (.lit (Units.ratio 16 100) .ratio, .lit (Units.ratio 18 100) .ratio)
  }

def instances : List Concept.Instance := [inst]

/-- Lane 100: the rectangle (0,0)–(50,4), direction east. -/
def lane100 : Structure :=
  Build.lane 100 [(m 0, m 0), (m 50, m 0), (m 50, m 4), (m 0, m 4)] Build.east

/-- Heading 10° left of east: (cos 10°, sin 10°) to five places. -/
def headingLeft : Vec := (Units.ratio 98481 100000, Units.ratio 17365 100000)

/-- Heading 10° right of east: (cos 10°, −sin 10°) to five places. -/
def headingRight : Vec := (Units.ratio 98481 100000, Units.ratio (-17365) 100000)

def vehicle (h : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m 2) h (Units.metresPerSecond 5) (cm 250, m 1, cm 75)

def sceneWith (h : Vec) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ vehicle h ]
      [ lane100 ]
      [ ]

/-- `holds` (compliant): r's direction (1, 0), x's heading (cos 10 deg, sin 10 deg): the value is about 0.17, within the asserted bounds [0.16, 0.18]. -/
def holdsTrace : Trace := sceneWith headingLeft

/-- `fails` (violated): r's direction (1, 0), x's heading (cos 10 deg, -sin 10 deg): the value is about -0.17, outside the asserted bounds [0.16, 0.18]. -/
def failsTrace : Trace := sceneWith headingRight

/-- `blind` (unknown): r's direction is not observed (the `holds` scene, st.lane_direction masked). -/
def blindTrace : Trace := sceneWith headingLeft

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"] ]

end TrafficSpecWitness.Concepts.motion.heading_across_carrier
