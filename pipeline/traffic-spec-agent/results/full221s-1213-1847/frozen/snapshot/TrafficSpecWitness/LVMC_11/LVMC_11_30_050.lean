/-
  Witnesses for LVMC_11_30_050.

  Geometry (the witness's own figures, none of them in the rule): a roadway (region 10) from x = 0 to
  100 m, y = 0 to 7 m, holding lane 11 (y 0 … 3.5 m, direction east) and lane 12 (y 3.5 … 7 m,
  direction west); a sidewalk (region 13) south of it, y = -4 … 0 m. Branch_1 adds a marked crosswalk
  (region 14) across the roadway at x = 45 … 60 m.

  The pedestrian (track 1, half-extent 0.25 × 0.25 × 0.9 m) walks at 1 m/s for three observations,
  one second apart, its position advancing with its velocity. Its direction against the lane axis:
  - forbid / blind / branch_1: heading (0.8, 0.6), |cos| = 0.8, well off the axis (cos 0.87) and
    the perpendicular (cos 0.26);
  - permit: heading north, cos 0 against the axis;
  - branch_2: heading east, cos 1 against the axis;
  - idle: heading east on the sidewalk, 2 m clear of the roadway.
  Occupancy is derived from the footprints.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 100) (m 7)
def lane1 : Structure :=
  Build.lane 11 [(m 0, m 0), (m 100, m 0), (m 100, cm 350), (m 0, cm 350)] Build.east
    (left := some 12)
def lane2 : Structure :=
  Build.lane 12 [(m 0, cm 350), (m 100, cm 350), (m 100, m 7), (m 0, m 7)] Build.west
    (left := some 11)
def sidewalk : Structure := Build.rect 13 .sidewalk (m 0) (m (-4)) (m 100) (m 0)
def crosswalk : Structure :=
  { Build.rect 14 .crosswalk (m 45) (m 0) (m 60) (m 7) with marked := some true }

def street : List Structure := [roadway, lane1, lane2, sidewalk]

def diagonal : Vec := (Units.ratio 4 5, Units.ratio 3 5)
def walkSpeed : Q := Units.metresPerSecond 1
def body : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- The pedestrian at observation `k`, starting at `start` and walking at 1 m/s along `h`. -/
def ped (start : Vec) (h : Vec) (k : Nat) : RoadUser :=
  let d := Q.ofInt (Int.ofNat k)
  Build.user 1 [.pedestrian] (Q.add start.1 (Q.mul h.1 d), Q.add start.2 (Q.mul h.2 d)) h walkSpeed body

def walk (start : Vec) (h : Vec) (structures : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped start h k] structures []

/-- `forbid` (violated): Pedestrian s walks on a lane of roadway r, outside any crosswalk, at a diagonal: its motion is well off both the lane's axis and the perpendicular to it. -/
def forbidTrace : Trace := walk (m 20, m 1) diagonal street

/-- `permit` (compliant): As forbid, but s walks across the lane at right angles to its direction. -/
def permitTrace : Trace := walk (m 20, m 1) Build.north street

/-- `idle` (not_applicable): Pedestrian s walks on a sidewalk; it occupies no roadway. -/
def idleTrace : Trace := walk (m 20, m (-2)) Build.east street

/-- `blind` (unknown): As forbid, but s's velocity is not observed: whether it crosses and along which route cannot be decided. -/
def blindTrace : Trace := walk (m 20, m 1) diagonal street

/-- `branch_1` (not_applicable): As forbid, but the diagonal route lies inside a marked crosswalk that s occupies. -/
def branch_1Trace : Trace := walk (m 50, m 1) diagonal (street ++ [crosswalk])

/-- `branch_2` (not_applicable): Pedestrian s walks along the lane, its motion close to the lane's axis: it is walking along the roadway, not crossing it. -/
def branch_2Trace : Trace := walk (m 20, cm 175) Build.east street

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_050"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_050
