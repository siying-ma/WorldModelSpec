/-
  Witnesses for drv.interaction.in_path_ahead.

  Geometry (the witness's own figures): two eastbound lanes along the x axis, lane 10 for
  y ∈ [-2, 2] and lane 11 (its left neighbour) for y ∈ [2, 6], x from -50 m to 150 m. Both road
  users are motor vehicles of half-length 2 m, half-width 1 m, half-height 75 cm (full widths 2 m,
  so the half sum of the widths is 2 m), heading east. Three instants, 1 s apart.

  - holds: a (track 1) drives at 5 m/s on the axis of lane 10 from x = 0; b (track 2) stands on the
    same axis at x = 30. The bearing of b from a is (30 − 5k, 0): longitudinal positive, lateral
    zero ≤ 2.
  - fails: a and b both drive at 10 m/s; a on lane 10's axis (y = 0), b in lane 11 (y = 4) one metre
    ahead. The bearing is (1, 4): longitudinal near zero (still positive), lateral 4 > 2.
  - blind: as `holds`, but the manifest masks `rel.bearing` and `kin.position`: the bearing cannot
    be read or computed.

  No relation is supplied: Core computes the bearing from the positions and headings.
-/
import TrafficSpec.Concepts.interaction.in_path_ahead
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.in_path_ahead

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: no literal formal, no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.in_path_ahead@w"
    concept := "drv.interaction.in_path_ahead"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def halfExt : Q × Q × Q := (m 2, m 1, cm 75)

/-- Two eastbound lanes: 10 (right, y ∈ [-2, 2]) and 11 (left, y ∈ [2, 6]). -/
def lanes : List Structure :=
  [ Build.lane 10 [(m (-50), m (-2)), (m 150, m (-2)), (m 150, m 2), (m (-50), m 2)] Build.east
      (left := some 11)
  , Build.lane 11 [(m (-50), m 2), (m 150, m 2), (m 150, m 6), (m (-50), m 6)] Build.east
      (right := some 10) ]

/-- a drives at 5 m/s along lane 10's axis; b stands 30 m ahead on the same axis. -/
def aheadScene (k : Nat) (t : Timestamp) : Scene :=
  let x : Int := 5 * (Int.ofNat k)
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond 5) halfExt
    , Build.user 2 [.motorVehicle] (m 30, m 0) Build.east (Units.metresPerSecond 0) halfExt ]
    lanes
    []

/-- `holds` (compliant): b stands directly ahead of a in the same lane, its reference point on a's axis; the bearing of b from a has a positive longitudinal component and a lateral component of zero; both widths observed: holds -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => aheadScene k t

/-- `fails` (violated): b travels in the adjacent lane abreast of a: the lateral component of the bearing exceeds half the sum of the widths and the longitudinal component is near zero: fails -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let x : Int := 10 * (Int.ofNat k)
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond 10) halfExt
      , Build.user 2 [.motorVehicle] (m (x + 1), m 4) Build.east (Units.metresPerSecond 10) halfExt ]
      lanes
      []

/-- `blind` (unknown): b ahead of a, but the source supplies neither a bearing between them nor a's position: unknown -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => aheadScene k t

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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.position"] ]

end TrafficSpecWitness.Concepts.interaction.in_path_ahead
