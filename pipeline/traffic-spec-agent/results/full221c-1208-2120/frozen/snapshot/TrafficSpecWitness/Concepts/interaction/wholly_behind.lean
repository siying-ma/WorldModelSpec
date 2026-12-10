/-
  Witnesses for drv.interaction.wholly_behind.

  Geometry (every figure the witness's own): a sidewalk `sw` (id 100), the rectangle x ∈ [−5, 40],
  y ∈ [−2, 3]. Track 2 (b) is a pedestrian heading east at 1 m/s, half-extents 0.3 × 0.3 × 0.9 m,
  at (10 + k, 0) at instant k (k = 0, 1, 2; one second apart). Track 1 (a) is a bicycle heading
  east, half-extents 0.9 × 0.3 × 0.8 m.

  - `holds`: the bicycle rides at 1 m/s at (4 + k, 0), 6 m behind the pedestrian's centre: its
    projection on the pedestrian's heading is [3.1 + k, 4.9 + k], the pedestrian's [9.7 + k, 10.3 + k],
    a gap of 4.8 m (overlap −4.8 m); the bearing of the bicycle from the pedestrian is (−6, 0). True
    at every instant.
  - `fails`: the bicycle rides at 2 m/s at (7 + 2k, 1.5), drawing alongside: bearing longitudinal
    −3, −2, −1 (always to the rear); overlap −1.8, −0.8, +0.2 m. At k = 2 the projections share
    0.2 m: the body is false there, the overlap leaf deciding.
  - `blind`: the `holds` geometry with the bearing, the headings and the overlap unobserved.
-/
import TrafficSpec.Concepts.interaction.wholly_behind
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.wholly_behind

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: the concept has no literal formal and no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.wholly_behind@w"
    concept := "drv.interaction.wholly_behind"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The sidewalk both ride and walk along. -/
def sidewalk : Structure := Build.rect 100 .sidewalk (m (-5)) (m (-2)) (m 40) (m 3)

/-- The pedestrian (b) at instant k. -/
def pedestrian (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (10 + k), m 0) Build.east (Units.metresPerSecond 1) (cm 30, cm 30, cm 90)

/-- The bicycle (a) at a position, at a speed. -/
def bicycle (pos : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.bicycle] pos Build.east speed (cm 90, cm 30, cm 80)

/-- `holds` (compliant): A bicycle rides along a sidewalk a few body lengths behind a pedestrian walking the same way. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bicycle (m (4 + k), m 0) (Units.metresPerSecond 1), pedestrian k ]
      [ sidewalk ]
      [ ]

/-- `fails` (violated): The bicycle has drawn alongside the pedestrian: their projections on the pedestrian's heading share a length. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bicycle (m (7 + 2 * k), cm 150) (Units.metresPerSecond 2), pedestrian k ]
      [ sidewalk ]
      [ ]

/-- `blind` (unknown): The bicycle is behind the pedestrian but neither the bearing between them, nor their headings, nor the overlap of their bodies is observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bicycle (m (4 + k), m 0) (Units.metresPerSecond 1), pedestrian k ]
      [ sidewalk ]
      [ ]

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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.longitudinal_overlap"] ]

end TrafficSpecWitness.Concepts.interaction.wholly_behind
