/-
  Witnesses for drv.interaction.passes_oncoming.

  Geometry (the witness's own figures): a straight road along x, lanes 4 m wide. Lane `10` spans
  y ∈ [-4, 0] m and runs east; lane `11` spans y ∈ [0, 4] m and runs west in `holds`/`blind` (a
  two-way road), east in `fails` (two lanes of one direction). Both cars have half-extent
  2.5 × 1 × 0.75 m, speed 5 m/s. Three observations at t = 0, 100, 200 ms.
  - `holds`: car 1 eastbound in lane 10 at (k·0.5, -2) m, car 2 westbound in lane 11 at
    (3 - k·0.5, 2) m: centres 3, 2, 1 m apart along x, so the projections share 2, 3, 4 m, the headings
    are exactly opposed and the cars are closing.
  - `fails`: car 1 at (k·0.5, -2) m and car 2 at (1 + k·0.5, 2) m, both eastbound at 5 m/s: the
    projections share 4 m, the headings are aligned (cosine 1).
  - `blind`: as `holds`, with `rel.longitudinal_overlap` and `kin.extent` masked by the manifest.
  Nothing relational is supplied: Core computes both atoms from the kinematics.
  The instance's `heading_tolerance` is 9/10: headings count as opposed where the cosine of the
  angle between them is below -0.9 (about 26° off exactly opposed).
-/
import TrafficSpec.Concepts.interaction.passes_oncoming
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.passes_oncoming

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: the heading tolerance is the cosine 9/10. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.passes_oncoming@w"
    concept := "drv.interaction.passes_oncoming"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def carSpeed : Q := Units.metresPerSecond 5

/-- Half a metre: the distance a car covers at 5 m/s in 100 ms. -/
def step : Q := cm 50

def advance (k : Nat) : Q := Q.mul (Q.ofInt k) step

def southLane : Structure :=
  Build.lane 10 [(m (-50), m (-4)), (m 50, m (-4)), (m 50, m 0), (m (-50), m 0)] Build.east

def northLane (dir : Vec) : Structure :=
  Build.lane 11 [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)] dir

/-- Car 1 eastbound in lane 10, car 2 westbound in lane 11, closing and abreast. -/
def meetingScene (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] (advance k, m (-2)) Build.east carSpeed carExtent
    , Build.user 2 [.motorVehicle] (Q.sub (m 3) (advance k), m 2) Build.west carSpeed carExtent ]
    [ southLane, northLane Build.west ]
    [ ]

/-- `holds` (compliant): Two cars meet on a two-way road: at the observation their bodies are side by side along the first car's heading and their headings point opposite ways. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t => meetingScene k t

/-- `fails` (violated): Two cars travel the same way side by side in adjacent lanes: their bodies are abreast but their headings are aligned, not opposed. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (advance k, m (-2)) Build.east carSpeed carExtent
      , Build.user 2 [.motorVehicle] (Q.add (m 1) (advance k), m 2) Build.east carSpeed carExtent ]
      [ southLane, northLane Build.east ]
      [ ]

/-- `blind` (unknown): Two cars meet with opposed headings, but neither the longitudinal overlap of their bodies nor their extents are observed, so whether they are abreast cannot be computed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t => meetingScene k t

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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent"] ]

end TrafficSpecWitness.Concepts.interaction.passes_oncoming
