/-
  Witnesses for drv.motion.heading_against_carrier.

  Geometry (the witness's own): lane 100 is the rectangle (0, -2)–(50, 2) m with direction east
  (1, 0). Road user 1, a motor vehicle of half-extent 2.5 × 1 × 0.75 m, stands at (10, 0) m at
  speed 0 over three observations at 1 s spacing.
  - holds: user 1 heads west (-1, 0): cosine -1, below -0.866.
  - fails: user 1 heads north (0, 1): cosine 0, not below -0.866.
  - blind: the holds scene, with kin.heading masked by the manifest.
  The instance gives reverse_cosine = 866/1000 (ratio).
-/
import TrafficSpec.Concepts.motion.heading_against_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.heading_against_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: r ↦ 100 (lane 100, present in every trace)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.motion.heading_against_carrier@w"
    concept := "drv.motion.heading_against_carrier"
    literals := []
    nats := []
    params := [("reverse_cosine", .lit (Units.ratio 866 1000) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane 100, directed east. -/
def lane100 : Structure :=
  Build.lane 100 [(m 0, m (-2)), (m 50, m (-2)), (m 50, m 2), (m 0, m 2)] Build.east

/-- Road user 1 at (10, 0) with the given heading, at rest. -/
def user1 (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m 0) heading (Units.metresPerSecond 0) (cm 250, m 1, cm 75)

def sceneWith (heading : Vec) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [user1 heading] [lane100] []

/-- `holds` (compliant): r's direction (1, 0), x's heading (-1, 0), reverse_cosine 0.866: cosine -1 is below -0.866. -/
def holdsTrace : Trace := sceneWith Build.west

/-- `fails` (violated): r's direction (1, 0), x's heading (0, 1): cosine 0 is not below -0.866. -/
def failsTrace : Trace := sceneWith Build.north

/-- `blind` (unknown): x's heading is not observed (masked by the manifest). -/
def blindTrace : Trace := sceneWith Build.west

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
  , witness "blind" blindTrace (.unknown []) ["kin.heading"] ]

end TrafficSpecWitness.Concepts.motion.heading_against_carrier
