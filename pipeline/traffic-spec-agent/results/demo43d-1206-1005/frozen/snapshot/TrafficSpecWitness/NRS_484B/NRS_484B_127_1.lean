/-
  Witnesses for NRS_484B_127_1.

  Geometry: one eastbound lane (region 10), x ∈ [0, 1000] m, y ∈ [-2, 2] m, direction east.
  Three instants one second apart. Track 1 (x) is a motor vehicle at 30 m/s heading east, its
  centre at (100 + 30k, 0) at instant k; track 2 (y), where present, is a motor vehicle ahead of it
  in the same lane at the same speed and heading. Both bodies are 5 m long, 2 m wide (half-extents
  2.5, 1, 1), so the surface gap is the centre distance less 5 m.

  Against the run's reading (headways 2 s dry, 4 s wet, 6 s ice; 30 m/s): the bounds are 60 m dry,
  120 m wet, 180 m ice.
  - forbid: dry, centres 20 m apart → gap 15 m, far below 60 m.
  - permit: dry, centres 100 m apart → gap 95 m, well above 60 m.
  - idle: x alone in the lane.
  - blind: as forbid, with rel.surface_gap and kin.extent masked: the gap cannot be computed.
  - branch_1: ice, centres 100 m apart → gap 95 m: above the dry 60 m, below the ice 180 m.
  - branch_2: wet (not ice), centres 100 m apart → gap 95 m: above the dry 60 m, below the wet
    120 m (exercises the wet selection).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1 (the followed vehicle y is track 2)

/-- The eastbound lane. -/
def laneEast : Structure :=
  Build.lane 10 [(m 0, m (-2)), (m 1000, m (-2)), (m 1000, m 2), (m 0, m 2)] Build.east

/-- The common body: 5 m long, 2 m wide, 2 m high. -/
def body : Q × Q × Q := (cm 250, m 1, m 1)

def speed : Q := Units.metresPerSecond 30

/-- x's centre along the lane at instant k. -/
def xAt (k : Nat) : Int := 100 + 30 * (k : Int)

def follower (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (xAt k), m 0) Build.east speed body

/-- The vehicle ahead, its centre `d` metres ahead of x's. -/
def leader (k : Nat) (d : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (xAt k + d), m 0) Build.east speed body

def dry : Env := { wetRoad := some false, iceOrSnow := some false }
def wet : Env := { wetRoad := some true, iceOrSnow := some false }
def icy : Env := { wetRoad := some false, iceOrSnow := some true }

def pairTrace (d : Int) (env : Env) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [follower k, leader k d] [laneEast] [] (env := env)

/-- `forbid` (violated): Dry road (env.wet_road and env.ice_or_snow false); x, a car at highway speed, follows car y in the same lane with a surface gap far shorter than its speed times the dry headway. -/
def forbidTrace : Trace := pairTrace 20 dry

/-- `permit` (compliant): Same, but the gap exceeds x's speed times the dry headway. -/
def permitTrace : Trace := pairTrace 100 dry

/-- `idle` (not_applicable): x drives alone in its lane; no road user is ahead of it in a lane it occupies. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [follower k] [laneEast] [] (env := dry)

/-- `blind` (unknown): As forbid, but rel.surface_gap between x and y is not observed, nor x's kin.extent, so Core cannot compute the gap. -/
def blindTrace : Trace := pairTrace 20 dry

/-- `branch_1` (violated): env.ice_or_snow true; x follows y with a gap above the dry bound but below its speed times the ice headway. -/
def branch_1Trace : Trace := pairTrace 100 icy

/-- `branch_2` (violated): env.wet_road true, no ice; x follows y with a gap above the dry bound but below its speed times the wet headway. -/
def branch_2Trace : Trace := pairTrace 100 wet

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_127_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_127_1
