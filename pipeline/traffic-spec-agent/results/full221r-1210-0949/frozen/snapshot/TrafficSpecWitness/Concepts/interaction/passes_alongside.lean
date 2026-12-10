/-
  Witnesses for drv.interaction.passes_alongside.

  Geometry (every figure the witness's own). Three observations, 1 s apart (t = 0, 1000, 2000 ms).
  Car b (track 2): centre on y = 0, heading east, half-length 2 m, half-width 1 m, half-height 1 m.
  Motorcycle a (track 1): centre on y = 3 m (a lane to b's left), heading east, half-length 1 m,
  half-width 40 cm, half-height 70 cm. No region: the concept reads none.
  The instance: heading_tolerance = 9/10 (cosine), speed_tolerance = 10 cm/s (100000 µm/s).

  - holds: b stands at x = 0 (speed 0, in queue); a moves at 1 m/s with its centre at x = -1, 0, 1:
    its projection on the east axis is [-2, 0], [-1, 1], [0, 2] against b's [-2, 2], an overlap of
    2 m each time; headings both east (cosine 1); 1 > 0 + 0.1.
  - fails: both move east at 3 m/s side by side, centres at x = 3k: overlap 2 m, aligned, but
    3 > 3 + 0.1 is false.
  - blind: as `holds`, but kin.heading, rel.same_direction and rel.longitudinal_overlap are masked:
    a faster than b by 1 m/s (speeds observed), alignment and overlap unknown.
  The relations are Core's, computed from the kinematics; none is supplied.
-/
import TrafficSpec.Concepts.interaction.passes_alongside
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.passes_alongside

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.passes_alongside@w"
    concept := "drv.interaction.passes_alongside"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio),
               ("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def motoExtent : Q × Q × Q := (m 1, cm 40, cm 70)
def carExtent : Q × Q × Q := (m 2, m 1, m 1)

/-- The motorcycle passing the queued car at 1 m/s. -/
def passingScene (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorcycle] (Q.add (m (-1)) (m (Int.ofNat k)), m 3) Build.east
        (Units.metresPerSecond 1) motoExtent
    , Build.user 2 [.motorVehicle] (m 0, m 0) Build.east (Units.metresPerSecond 0) carExtent ]
    []
    []

/-- `holds` (compliant): Motorcycle a, abreast of car b (positive longitudinal overlap), both headings aligned, moves faster than b, which stands in queue. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) passingScene

/-- `fails` (violated): Motorcycle a, abreast of car b with aligned headings, moves at the same speed as b. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (3 * Int.ofNat k), m 3) Build.east
          (Units.metresPerSecond 3) motoExtent
      , Build.user 2 [.motorVehicle] (m (3 * Int.ofNat k), m 0) Build.east
          (Units.metresPerSecond 3) carExtent ]
      []
      []

/-- `blind` (unknown): Motorcycle a moves faster than car b near it; neither heading is observed, so neither the alignment nor the overlap along a's heading can be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) passingScene

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("a", 1), ("b", 2)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.same_direction", "rel.longitudinal_overlap"] ]

end TrafficSpecWitness.Concepts.interaction.passes_alongside
