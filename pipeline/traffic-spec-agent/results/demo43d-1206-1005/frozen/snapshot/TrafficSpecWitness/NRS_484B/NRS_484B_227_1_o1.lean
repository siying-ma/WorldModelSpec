/-
  Witnesses for NRS_484B_227_1_o1.

  Geometry (every figure the witness's own): highway h (region 1) spans x −20…20 m, y −100…100 m.
  On it lie the northbound roadway r1 (region 2, x 2…10 m, direction north), the median m (region 3,
  x −2…2 m) and the southbound roadway r2 (region 4, x −10…−2 m, direction south); each lies on h.
  x (track 1) is a motor vehicle 4 m × 2 m (half-extents 2 m, 1 m), at 10 m/s in `forbid`, `permit`,
  `blind`, `idle` (signed speed along r2 −10 m/s, along r1 +10 m/s, far from the reading's
  resolution) and at 2 m/s on a bearing (−3/5, 4/5) in the branches (signed speed along r2 −1.6 m/s,
  which would break the bound but for the exception). Three observations, 1 s apart.

  - forbid: x at x = −6 m in r2, heading north: violated.
  - permit: x at x = 6 m in r1, heading north: compliant.
  - idle: one two-way roadway on h, no median anywhere: not applicable.
  - blind: forbid with st.lane_direction masked: unknown.
  - branch_1: median ends at y = 35 m; an intersection (region 5, y 40…60 m) of h with cross street
    h2 (region 6); x crosses r2 at an angle inside it: not applicable.
  - branch_2: the median carries the opening attribute; x crosses it at an angle, overlapping the
    median and r2: not applicable.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- The highway h. -/
def hwy : Structure := Build.rect 1 .highway (m (-20)) (m (-100)) (m 20) (m 100)

/-- Northbound roadway r1 on h. -/
def r1 : Structure :=
  { Build.rect 2 .roadway (m 2) (m (-100)) (m 10) (m 100) with
    lane := some { direction := some Build.north }, ways := some [1] }

/-- Southbound roadway r2 on h. -/
def r2 : Structure :=
  { Build.rect 4 .roadway (m (-10)) (m (-100)) (m (-2)) (m 100) with
    lane := some { direction := some Build.south }, ways := some [1] }

/-- The median on h, from `y0` to `y1`, with or without an opening. -/
def median (y0 y1 : Int) (opening : Bool) : Structure :=
  { Build.rect 3 .medianOrDivider (m (-2)) (m y0) (m 2) (m y1) with
    opening := some opening, ways := some [1] }

def dividedHighway : List Structure := [hwy, r1, median (-100) 100 false, r2]

def northbound (xPos : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m xPos, m (-20 + 10 * (k : Int))) Build.north
    (Units.metresPerSecond 10) body

/-- A bearing across the roadways: unit vector (−3/5, 4/5). -/
def slant : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)

/-- `forbid` (violated): Highway h with a median and two roadways, northbound r1 and southbound r2; x occupies r2 and moves north. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ northbound (-6) k ]
      dividedHighway
      [ ]

/-- `permit` (compliant): x occupies r1 and moves north. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ northbound 6 k ]
      dividedHighway
      [ ]

/-- `idle` (not_applicable): x moves north on an undivided two-way highway (no median_or_divider lies on it). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ northbound 3 k ]
      [ hwy
      , { Build.rect 2 .roadway (m (-10)) (m (-100)) (m 10) (m 100) with ways := some [1] } ]
      [ ]

/-- `blind` (unknown): As forbid, but r2's st.lane_direction is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ northbound (-6) k ]
      dividedHighway
      [ ]

/-- `branch_1` (not_applicable): x crosses r2 at an angle inside an intersection of h with a cross street. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm (-450 - 120 * (k : Int)), cm (4800 + 160 * (k : Int)))
          slant (Units.metresPerSecond 2) body ]
      [ hwy, r1, median (-100) 35 false, r2
      , { Build.rect 5 .intersection (m (-20)) (m 40) (m 20) (m 60) with ways := some [1, 6] }
      , Build.rect 6 .highway (m (-100)) (m 40) (m 100) (m 60) ]
      [ ]

/-- `branch_2` (not_applicable): x crosses the median through an opening, overlapping it and r2. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm (-120 * (k : Int)), cm (160 * (k : Int)))
          slant (Units.metresPerSecond 2) body ]
      [ hwy, r1, median (-100) 100 true, r2 ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_227_1_o1
