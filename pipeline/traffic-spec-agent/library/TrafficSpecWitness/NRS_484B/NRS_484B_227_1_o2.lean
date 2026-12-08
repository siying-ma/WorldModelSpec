/-
  Witnesses for NRS_484B_227_1_o2.

  Geometry (metres, +x east, +y north), three instants 1 s apart, x a motor vehicle (track 1)
  with half-length 2, half-width 1. Occupancy is derived from the polygons.
  - Divided highway H (100): y ∈ [-20, 20]; roadway r1 (10) y ∈ [-10, -1], median m (20)
    y ∈ [-1, 1] without opening, roadway r2 (11) y ∈ [1, 10]; every part lies on H.
  - forbid: x heads north at x = 0 from y = -5 to y = 5: at the middle instant its footprint
    (y ∈ [-2, 2]) overlaps m.
  - permit: x heads east along r1 at y = -5 (footprint y ∈ [-6, -4]), never on m.
  - idle: x heads east on an undivided highway H2 (101, y ∈ [40, 60]) with one roadway r3 (12);
    the divided highway H lies apart, x never on it.
  - blind: forbid with `rel.occupies` unobserved.
  - branch_1: the median is split: m1 (22) x ≤ -10 and m2 (23) x ≥ 10 without opening, o (21)
    x ∈ [-10, 10] with the opening attribute; x crosses north at x = 0 through o, overlapping o at
    every instant.
  - branch_2: an intersection I (30) x, y ∈ [-10, 10] on H, the median m1/m2 outside it; x heads
    north at x = -10 (footprint x ∈ [-11, -9]), on I at every instant and over the nose of m1 at
    the middle one: not applicable.
  - branch_3: a wide median m (20) y ∈ [-5, 5] between r1 (y ∈ [-15, -5]) and r2 (y ∈ [5, 15]);
    x heads east inside it at y = 0 (footprint y ∈ [-1, 1]), on no roadway: violated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def hwy : RegionId := 100
def hwy2 : RegionId := 101

def onWay (s : Structure) (h : RegionId) : Structure := { s with ways := some [h] }

def median (id : RegionId) (x0 y0 x1 y1 : Q) (opening : Bool) : Structure :=
  { Build.rect id .medianOrDivider x0 y0 x1 y1 with ways := some [hwy], opening := some opening }

def car (pos : Vec) (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 5) (m 2, m 1, m 1)

/-- The divided highway H: r1, an unbroken median m without opening, r2. -/
def dividedHighway : List Structure :=
  [ Build.rect hwy .highway (m (-100)) (m (-20)) (m 100) (m 20)
  , onWay (Build.rect 10 .roadway (m (-100)) (m (-10)) (m 100) (m (-1))) hwy
  , median 20 (m (-100)) (m (-1)) (m 100) (m 1) false
  , onWay (Build.rect 11 .roadway (m (-100)) (m 1) (m 100) (m 10)) hwy ]

/-- `forbid` (violated): Highway with a median m without an opening between roadways r1 and r2; x drives from r1 across m toward r2: its footprint overlaps m. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 0, m (-5 + 5 * (k : Int))) Build.north ]
      dividedHighway
      [ ]

/-- `permit` (compliant): x drives along r1, its footprint never overlapping m. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-20 + 5 * (k : Int)), m (-5)) Build.east ]
      dividedHighway
      [ ]

/-- `idle` (not_applicable): x drives on an undivided highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-20 + 5 * (k : Int)), m 45) Build.east ]
      (dividedHighway ++
        [ Build.rect hwy2 .highway (m (-100)) (m 40) (m 100) (m 60)
        , onWay (Build.rect 12 .roadway (m (-100)) (m 41) (m 100) (m 59)) hwy2 ])
      [ ]

/-- `blind` (unknown): As forbid, but x's occupancy of m is not observed. -/
def blindTrace : Trace := forbidTrace

/-- The divided highway with the median split around a middle section `mid` (x ∈ [-10, 10]). -/
def splitHighway (mid : List Structure) : List Structure :=
  [ Build.rect hwy .highway (m (-100)) (m (-20)) (m 100) (m 20)
  , onWay (Build.rect 10 .roadway (m (-100)) (m (-10)) (m 100) (m (-1))) hwy
  , median 22 (m (-100)) (m (-1)) (m (-10)) (m 1) false
  , median 23 (m 10) (m (-1)) (m 100) (m 1) false
  , onWay (Build.rect 11 .roadway (m (-100)) (m 1) (m 100) (m 10)) hwy ] ++ mid

/-- `branch_1` (not_applicable): x crosses the median through a median region carrying the opening attribute. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 0, m (-1 + (k : Int))) Build.north ]
      (splitHighway [ median 21 (m (-10)) (m (-1)) (m 10) (m 1) true ])
      [ ]

/-- `branch_2` (not_applicable): x crosses at an intersection, over the nose of the median beside it. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-10), m (-5 + 5 * (k : Int))) Build.north ]
      (splitHighway [ onWay (Build.rect 30 .intersection (m (-10)) (m (-10)) (m 10) (m 10)) hwy ])
      [ ]

/-- `branch_3` (violated): x drives within a wide median, on no roadway. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-20 + 5 * (k : Int)), m 0) Build.east ]
      [ Build.rect hwy .highway (m (-100)) (m (-20)) (m 100) (m 20)
      , onWay (Build.rect 10 .roadway (m (-100)) (m (-15)) (m 100) (m (-5))) hwy
      , median 20 (m (-100)) (m (-5)) (m 100) (m 5) false
      , onWay (Build.rect 11 .roadway (m (-100)) (m 5) (m 100) (m 15)) hwy ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_227_1_o2
