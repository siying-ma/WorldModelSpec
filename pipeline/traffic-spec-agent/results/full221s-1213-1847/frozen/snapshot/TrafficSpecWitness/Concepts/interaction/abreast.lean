/-
  Witnesses for drv.interaction.abreast.

  Geometry (every figure the witness's own): one eastbound lane, region 10, from x = -20 m to
  x = 60 m and y = -1 m to y = 3 m. Two bicycles, tracks 1 (formal a) and 2 (formal b), each
  1.8 m long and 0.6 m wide (half-extents 0.9 m, 0.3 m, 0.6 m), both heading east at 5 m/s,
  observed at t = 0, 1, 2 s.
  - holds: a at (5k, 0), b at (5k, 1): the projections on a's heading coincide (overlap 1.8 m),
    headings identical (cosine 1), lateral gap between the bodies 1 − 0.6 = 0.4 m.
  - fails: a at (5k, 0), b at (5k − 3, 0), wholly behind in the same line: the projections are
    [-0.9, 0.9] and [-3.9, -2.1] about a, so the overlap is −1.2 m (no shared length); headings
    still aligned and the lateral gap 0 m, so only the overlap decides.
  - blind: the holds geometry with neither extent observed and rel.longitudinal_overlap,
    kin.extent and rel.surface_gap masked by the manifest: the overlap and the gap are unknown,
    the headings still read aligned, so the conjunction is unknown.
  No relation is supplied: Core computes all three from the kinematics.
  Instance: heading_tolerance 9/10 (about 25.8°), lateral_gap 1 m.
-/
import TrafficSpec.Concepts.interaction.abreast
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.abreast

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: heading_tolerance 9/10, lateral_gap 1 m. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.abreast@w"
    concept := "drv.interaction.abreast"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio), ("lateral_gap", .lit (Units.metres 1) .metre)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- A bicycle's half-extents: half-length 0.9 m, half-width 0.3 m, half-height 0.6 m. -/
def bikeHalf : Q × Q × Q := (cm 90, cm 30, cm 60)

/-- The eastbound lane both bicycles ride in. -/
def theLane : Structure :=
  Build.lane 10 [(m (-20), m (-1)), (m 60, m (-1)), (m 60, m 3), (m (-20), m 3)] Build.east

/-- A bicycle heading east at 5 m/s. -/
def bike (track : TrackId) (x y : Q) : RoadUser :=
  Build.user track [.bicycle] (x, y) Build.east (Units.metresPerSecond 5) bikeHalf

/-- `holds` (compliant): Two bicycles ride side by side in one lane, headings aligned, their bodies overlapping along the heading with a small lateral gap. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bike 1 (m (5 * k)) (m 0)
      , bike 2 (m (5 * k)) (m 1) ]
      [ theLane ]
      [ ]

/-- `fails` (violated): One bicycle rides wholly behind the other in the same lane: their projections share no length. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bike 1 (m (5 * k)) (m 0)
      , bike 2 (m (5 * k - 3)) (m 0) ]
      [ theLane ]
      [ ]

/-- `blind` (unknown): Two bicycles ride side by side but neither the longitudinal overlap of their bodies, nor their extents, nor the surface gap between them is observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withKin (bike 1 (m (5 * k)) (m 0)) (fun kn => { kn with extent := none })
      , Build.withKin (bike 2 (m (5 * k)) (m 1)) (fun kn => { kn with extent := none }) ]
      [ theLane ]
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"] ]

end TrafficSpecWitness.Concepts.interaction.abreast
