/-
  Witnesses for LVMC_11_40_140_o2.

  Geometry (the witness's own figures; none appears in the rule): +x east, +y north. A roadway lies
  south of y = 0 (not built). Sidewalk region 10: x ∈ [-20, 20], y ∈ [0, 4]. Driveway (or alley)
  entrance region 11: x ∈ [-2, 2], y ∈ [0, 8], crossing the sidewalk. The bicycle (track 1) has
  half-extents 0.9 × 0.3 × 0.6 m; the pedestrian (track 2) 0.25 × 0.25 × 0.9 m. Three instants,
  one second apart.

  - forbid: bicycle heads south at 1.5 m/s from (0, 5.5) out of the driveway across the sidewalk;
    the pedestrian walks east at 1.5 m/s along y = 3 from x = -3. Closest centre approach ≈ 0.35 m
    within ≈ 1.8 s and 0.8 s (horizon 3 s, clearance 1.5 m): conflict, bicycle moving → violated.
  - permit: bicycle at rest at (0, 5.0) (footprint 0.1 m short of the sidewalk, inside the stop-point
    tolerance); pedestrian walks east along y = 3.7: closest centre distance 1.3 m < 1.5 m within
    2, 1, 0 s → conflict, bicycle at rest → compliant.
  - idle: bicycle rides east along the sidewalk at y = 2 from x = 10, away from the entrance → its
    footprint overlaps no entrance → not applicable.
  - blind: forbid's scene with kin.speed masked: the conflict (read from position and velocity) holds,
    the bicycle's rest is unknown → unknown.
  - branch_1: forbid's bicycle out of an alley entrance (kind alley), no pedestrian → compliant.
  - branch_2: forbid's trace with st.region_geometry unobserved: the sidewalk condition is met by
    rel.occupies alone (the bicycle overlaps the sidewalk at t = 1 s) → violated.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_140_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_140_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) := [("asm.in_business_or_residence_district", true)]

def bikeExt : Q × Q × Q := (cm 90, cm 30, cm 60)
def pedExt : Q × Q × Q := (cm 25, cm 25, cm 90)

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-20)) (m 0) (m 20) (m 4)
def driveway : Structure :=
  { Build.rect 11 .drivewayOrAlleyEntrance (m (-2)) (m 0) (m 2) (m 8) with entranceKind := some .driveway }
def alleyEntrance : Structure :=
  { Build.rect 11 .drivewayOrAlleyEntrance (m (-2)) (m 0) (m 2) (m 8) with entranceKind := some .alley }

/-- The bicycle emerging southward at 1.5 m/s from y = 5.5. -/
def emergingBike (k : Nat) : RoadUser :=
  Build.user 1 [.bicycle] (m 0, cm (550 - 150 * (k : Int))) Build.south (cm 150) bikeExt

/-- A pedestrian walking east at 1.5 m/s from x = -3 along `y`. -/
def walkingPed (k : Nat) (y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (cm (-300 + 150 * (k : Int)), y) Build.east (cm 150) pedExt

/-- `forbid` (violated): A bicycle emerging from a driveway rolls across the sidewalk while a pedestrian walks along it into the bicycle's path within the conflict horizon. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ emergingBike k, walkingPed k (m 3) ]
      [ sidewalk, driveway ]
      [ ]
      (assumptions := asms)

/-- `permit` (compliant): The bicycle waits at rest at the sidewalk edge while the pedestrian passes in front of it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.bicycle] (m 0, m 5) Build.south Q.zero bikeExt
      , walkingPed k (cm 370) ]
      [ sidewalk, driveway ]
      [ ]
      (assumptions := asms)

/-- `idle` (not_applicable): A bicycle rides along a sidewalk mid-block, away from any driveway or alley entrance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.bicycle] (cm (1000 + 150 * (k : Int)), m 2) Build.east (cm 150) bikeExt ]
      [ sidewalk, driveway ]
      [ ]
      (assumptions := asms)

/-- `blind` (unknown): A pedestrian approaches the bicycle at the driveway within the conflict horizon, but the bicycle's speed is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A bicycle emerges from an alley across the sidewalk with no pedestrian in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ emergingBike k ]
      [ sidewalk, alleyEntrance ]
      [ ]
      (assumptions := asms)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_140_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  -- branch_2 (violated): forbid's scene where the source observes occupancy but no region geometry:
  -- the sidewalk condition is met by the bicycle's footprint overlapping the sidewalk (rel.occupies).
  , witness "branch_2" forbidTrace .violated ["st.region_geometry"] ]

end TrafficSpecWitness.LVMC_11_40_140_o2
