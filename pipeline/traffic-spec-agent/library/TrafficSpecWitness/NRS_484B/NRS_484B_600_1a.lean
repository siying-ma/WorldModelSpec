/-
  Witnesses for NRS_484B_600_1a.

  Geometry (the witness's own figures; none appears in the rule): a highway region 10, the
  rectangle x ∈ [0, 400] m, y ∈ [−10, 10] m, carrying its sight distance; on it a lane region 20,
  x ∈ [0, 400] m, y ∈ [0, w] m, heading east, of width w (3.6 m unless stated). The subject s
  (track 1, a motor vehicle, half-extents 2 m × 0.9 m × 0.75 m, so 1.8 m wide) drives east along
  y = 1.8 m, at x = 100 + v·k m at instant k (three instants, 1 s apart). The weather and the
  surface are decided in every scene; the curvature at s is decided (zero on a straight road).

  Against the reading (t_pr 1.5 s; d dry 4.5, wet 3.4, ice 1.5 m/s²; lateral 2.0 m/s²; lane
  deviation 0.02 s; headlamps 75 m), stopping distances: 12 m/s dry 34 m; 20 m/s dry 74.4 m,
  ice 163.3 m; 25 m/s dry 106.9 m, wet 129.4 m; 30 m/s dry 145 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The highway region, with its sight distance. -/
def highway (sight : Q) : Structure :=
  { Build.rect 10 .highway (m 0) (m (-10)) (m 400) (m 10) with sightDistance := some sight }

/-- The lane region of width `w` on the highway, heading east. -/
def laneOf (w : Q) : Structure :=
  let l := Build.lane 20 [(m 0, m 0), (m 400, m 0), (m 400, w), (m 0, w)] Build.east
  { l with lane := some { (l.lane.getD {}) with width := some w } }

/-- The subject at instant `k`, at speed `v`, with the road's curvature `curv` at its position. -/
def subjectAt (k : Nat) (v : Q) (curv : Q) (y : Q := cm 180) : RoadUser :=
  { Build.user 1 [.motorVehicle] (Q.add (m 100) (Q.mul v (Q.ofInt k)), y) Build.east v
      (m 2, cm 90, cm 75) with roadCurvature := some curv }

/-- The weather and the surface. -/
def envOf (dark precip wet ice : Bool) (vis : Q) : Env :=
  { darkness := some dark, precipitation := some precip, wetRoad := some wet
    iceOrSnow := some ice, visibility := some vis }

/-- A drive of s on the highway lane. -/
def drive (v : Q) (sight vis : Q) (envf : Q → Env) (curv : Q := Q.zero) (w : Q := cm 360)
    (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (subjectAt k v curv :: others k)
      [ highway sight, laneOf w ]
      []
      (env := envf vis)

/-- `forbid` (violated): s drives at 30 m/s on a highway lane in fog with env.visibility 60 m, dry surface, straight road: its stopping distance at the dry deceleration exceeds 60 m. -/
def forbidTrace : Trace :=
  drive (Units.metresPerSecond 30) (m 250) (m 60) (envOf false false false false)

/-- `permit` (compliant): s drives at 12 m/s on a straight dry highway lane 3.6 m wide in daylight, sight distance 250 m, visibility 1000 m, no road user ahead. -/
def permitTrace : Trace :=
  drive (Units.metresPerSecond 12) (m 250) (m 1000) (envOf false false false false)

/-- `idle` (not_applicable): s moves in a region that is no highway (its footprint overlaps no highway region). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (Units.metresPerSecond 12) Q.zero ]
      [ { Build.rect 10 .highway (m 0) (m 100) (m 400) (m 120) with sightDistance := some (m 250) } ]
      []
      (env := envOf false false false false (m 1000))

/-- `blind` (unknown): As forbid, but the speed of s is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s drives at 20 m/s on an icy, straight highway with good sight: the icy-surface deceleration makes its stopping distance exceed the sight distance of 150 m. -/
def branch_1Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 150) (m 1000) (envOf false false false true)

/-- `branch_2` (violated): s drives at 25 m/s into a bend of curvature 0.01 per metre on a dry road with good sight. -/
def branch_2Trace : Trace :=
  drive (Units.metresPerSecond 25) (m 250) (m 1000) (envOf false false false false)
    (curv := Units.ratio 1 100)

/-- `branch_3` (violated): s drives at 20 m/s on a dry, straight road 12 m behind a halted vehicle in its path ahead. -/
def branch_3Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 250) (m 1000) (envOf false false false false)
    (others := fun _ =>
      [ Build.user 2 [.motorVehicle] (m 156, cm 180) Build.east Q.zero (m 2, cm 90, cm 75) ])

/-- `branch_4` (violated): s at 25 m/s on a wet road, sight distance 120 m: within it at the dry
    deceleration (106.9 m), beyond it at the wet one (129.4 m). -/
def branch_4Trace : Trace :=
  drive (Units.metresPerSecond 25) (m 120) (m 1000) (envOf false false true false)

/-- `branch_5` (violated): as branch_4, the surface not wet but rain falling. -/
def branch_5Trace : Trace :=
  drive (Units.metresPerSecond 25) (m 120) (m 1000) (envOf false true false false)

/-- `branch_6` (violated): s at 25 m/s, dry, sight 250 m, visibility 1000 m, in darkness: its
    stopping distance (106.9 m) exceeds the headlamps' 75 m. -/
def branch_6Trace : Trace :=
  drive (Units.metresPerSecond 25) (m 250) (m 1000) (envOf true false false false)

/-- `branch_7` (violated): s at 20 m/s, dry, straight, good sight, in a lane 2.4 m wide: twice
    its deviation (0.8 m) exceeds the 0.6 m margin beside its 1.8 m body. -/
def branch_7Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 250) (m 1000) (envOf false false false false)
    (w := cm 240)

/-- A halted vehicle (track 2) ahead of s in its lane, its centre at `x`. -/
def halted (x : Q) : Nat → List RoadUser := fun _ =>
  [ Build.user 2 [.motorVehicle] (x, cm 180) Build.east Q.zero (m 2, cm 90, cm 75) ]

/-- `branch_8` (violated): ice, s at 10 m/s, sight 250 m, visibility 40 m: its icy stopping
    distance (48.3 m) exceeds the visibility. -/
def branch_8Trace : Trace :=
  drive (Units.metresPerSecond 10) (m 250) (m 40) (envOf false false false true)

/-- `branch_9` (violated): ice, s at 15 m/s, sight 250 m, visibility 1000 m, in darkness: its
    icy stopping distance (97.5 m) exceeds the headlamps' 75 m. -/
def branch_9Trace : Trace :=
  drive (Units.metresPerSecond 15) (m 250) (m 1000) (envOf true false false true)

/-- `branch_10` (violated): ice, s at 10 m/s, good sight, approaching a halted vehicle ahead
    (gaps 36, 26, 16 m) within its icy stopping distance (48.3 m). -/
def branch_10Trace : Trace :=
  drive (Units.metresPerSecond 10) (m 250) (m 1000) (envOf false false false true)
    (others := halted (m 140))

/-- `branch_11` (violated): wet road, s at 20 m/s, sight 250 m, visibility 60 m: its wet
    stopping distance (88.8 m) exceeds the visibility. -/
def branch_11Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 250) (m 60) (envOf false false true false)

/-- `branch_12` (violated): wet road, s at 20 m/s, sight 250 m, visibility 1000 m, in darkness:
    its wet stopping distance (88.8 m) exceeds the headlamps' 75 m. -/
def branch_12Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 250) (m 1000) (envOf true false true false)

/-- `branch_13` (violated): wet road, s at 20 m/s, good sight, approaching a halted vehicle
    ahead (gaps 52, 32, 12 m) within its wet stopping distance (88.8 m). -/
def branch_13Trace : Trace :=
  drive (Units.metresPerSecond 20) (m 250) (m 1000) (envOf false false true false)
    (others := halted (m 156))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1a"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated ]

end TrafficSpecWitness.NRS_484B_600_1a
