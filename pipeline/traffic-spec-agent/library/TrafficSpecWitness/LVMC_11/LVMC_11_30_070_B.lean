/-
  Witnesses for LVMC_11_30_070_B.

  Geometry (the witness's own figures, nowhere in the rule): a two-lane roadway `10`
  x ∈ [0, 10] m, y ∈ [-50, 44] m; lane `11` (x ∈ [0, 5], northbound) and lane `12`
  (x ∈ [5, 10], southbound) over the same span; sidewalks `20` (x ∈ [-3, 0]) and `21`
  (x ∈ [10, 13]); an intersection `30` (x ∈ [-3, 13], y ∈ [44, 60]) and, on its approach, an
  unmarked crosswalk `40` (x ∈ [0, 10], y ∈ [40, 44]), the prolongation of the sidewalks.
  Pedestrian s (track 1, 0.5 m × 0.5 m body) walks at 1 m/s, far above the standstill tolerance.
  Crossing: heading east inside lane 11 (motion at right angles to the lane's axis: alignment 0,
  far below the along-way cosine). Walking along: heading north inside lane 11 (alignment 1).
  Three instants, one second apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_070_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_070_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def structures : List Structure :=
  [ Build.rect 10 .roadway (m 0) (m (-50)) (m 10) (m 44)
  , Build.lane 11 (box 0 (-50) 5 44) Build.north
  , Build.lane 12 (box 5 (-50) 10 44) Build.south
  , Build.rect 20 .sidewalk (m (-3)) (m (-50)) (m 0) (m 44)
  , Build.rect 21 .sidewalk (m 10) (m (-50)) (m 13) (m 44)
  , Build.rect 30 .intersection (m (-3)) (m 44) (m 13) (m 60)
  , { Build.rect 40 .crosswalk (m 0) (m 40) (m 10) (m 44) with marked := some false } ]

def body : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- A road user of the classes at (x, y) heading `h` at 1 m/s. -/
def walker (cls : List RoadUserClass) (x y : Int) (h : Vec) : RoadUser :=
  Build.user 1 cls (m x, m y) h (Units.metresPerSecond 1) body

def bd (v : Bool) : List (AsmId × Bool) := [("asm.in_business_district", v)]

/-- Crossing lane 11 eastward, mid-block at y = 0. -/
def crossingTrace (cls : List RoadUserClass) (y : Int) (district : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walker cls (2 + (k : Int)) y Build.east ]
      structures
      []
      (assumptions := bd district)

/-- `forbid` (violated): The trace declares the business district. Pedestrian s walks across a lane of roadway r at right angles, mid-block, occupying no crosswalk. -/
def forbidTrace : Trace := crossingTrace [.pedestrian] 0 true

/-- `permit` (compliant): As forbid, but s crosses within an unmarked crosswalk at an intersection, which it occupies. -/
def permitTrace : Trace := crossingTrace [.pedestrian] 42 true

/-- `idle` (not_applicable): The trace declares the business district; pedestrian s walks on a sidewalk and occupies no roadway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (cm (-150), m (k : Int)) Build.north
          (Units.metresPerSecond 1) body ]
      structures
      []
      (assumptions := bd true)

/-- `blind` (unknown): As forbid, but the occupancy of s is not observed: whether s is on the roadway or on a crosswalk cannot be decided. -/
def blindTrace : Trace := crossingTrace [.pedestrian] 0 true

/-- `branch_1` (not_applicable): As forbid, but the trace declares the scene outside any business district. -/
def branch_1Trace : Trace := crossingTrace [.pedestrian] 0 false

/-- `branch_2` (not_applicable): As forbid, but s walks north along lane 11 (along the roadway,
    not crossing it): no crossing, so the rule does not apply. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walker [.pedestrian] 2 (k : Int) Build.north ]
      structures
      []
      (assumptions := bd true)

/-- `branch_3` (not_applicable): As forbid, but s is a bicycle, no pedestrian. -/
def branch_3Trace : Trace := crossingTrace [.bicycle] 0 true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_070_B"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_070_B
