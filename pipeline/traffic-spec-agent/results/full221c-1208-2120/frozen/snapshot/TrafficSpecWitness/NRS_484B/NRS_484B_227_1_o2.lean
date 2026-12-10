/-
  Witnesses for NRS_484B_227_1_o2.

  Geometry (metres, +x east, +y north), the same map at every instant of a trace:
    highway 1: x −100…100, y −20…20.
    divided layout: eastbound roadway 2 (y −13…−3, direction east) with lanes 5 (y −8…−3) and
    6 (y −13…−8), both east; median 3 (y −3…3, opening per witness); westbound roadway 4
    (y 3…13, direction west) with lanes 7 (y 3…8) and 8 (y 8…13), both west. Every part lies on
    highway 1. Intersection 9 (x −10…10, y −13…13), where built, lies on highway 1.
    undivided layout (idle): one roadway 2 (y −10…10) with lanes 5 (y −10…0, east) and
    7 (y 0…10, west), no median.
  The subject (track 1, a motor vehicle) is 4 m × 2 m (half extents 2, 1); in a lane it sits at
  y = −5.5 (lane 5) or y = 5.5 (lane 7), clear of the median by 1 m or more; on the median it sits
  at y = 0 heading north, wholly inside it (y −2…2). Moving speeds are 5 or 10 m/s against the
  0.1 m/s standstill tolerance; headings are exact unit vectors: east/west (dot ±1),
  (3/5, ±4/5) (dot 0.6, below the 0.9 same-way bound), (24/25, 7/25) (dot 0.96, above it).
  Instants: three, 1 s apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A region spanning the highway's length between `y0` and `y1`, lying on highway 1. -/
def band (id : RegionId) (kind : StructureKind) (y0 y1 : Q) : Structure :=
  { Build.rect id kind (m (-100)) y0 (m 100) y1 with ways := some [1] }

/-- A carrier with a designated direction. -/
def carrier (id : RegionId) (kind : StructureKind) (y0 y1 : Q) (dir : Vec) : Structure :=
  { band id kind y0 y1 with lane := some { direction := some dir } }

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-20)) (m 100) (m 20)

def median (opening : Bool) : Structure :=
  { band 3 .medianOrDivider (m (-3)) (m 3) with opening := some opening }

def roadwaysDir : List Structure :=
  [ carrier 2 .roadway (m (-13)) (m (-3)) Build.east
  , carrier 4 .roadway (m 3) (m 13) Build.west ]

/-- Roadways whose designated direction the map does not record. -/
def roadwaysNoDir : List Structure :=
  [ band 2 .roadway (m (-13)) (m (-3))
  , band 4 .roadway (m 3) (m 13) ]

def lanes : List Structure :=
  [ carrier 5 .lane (m (-8)) (m (-3)) Build.east
  , carrier 6 .lane (m (-13)) (m (-8)) Build.east
  , carrier 7 .lane (m 3) (m 8) Build.west
  , carrier 8 .lane (m 8) (m 13) Build.west ]

/-- The divided highway with lanes and directed roadways. -/
def divided (opening : Bool) : List Structure :=
  [highway, median opening] ++ roadwaysDir ++ lanes

def intersection : Structure :=
  { Build.rect 9 .intersection (m (-10)) (m (-13)) (m 10) (m 13) with ways := some [1] }

def car (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) h v (m 2, m 1, m 1)

def unitV (a b : Int) : Vec := (Units.ratio a 25, Units.ratio b 25)

def v10 : Q := Units.metresPerSecond 10
def v5 : Q := Units.metresPerSecond 5

/-- One scene of the subject on the given map. -/
def at1 (t : Timestamp) (u : RoadUser) (ss : List Structure) : Scene :=
  Build.scene t (some 1) [u] ss []

/-- Eastbound in lane 5, onto the median heading north, then westbound in lane 7. -/
def crossing (opening : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let u :=
      if k == 0 then car (m (-20)) (cm (-550)) Build.east v10
      else if k == 1 then car (m 0) (m 0) Build.north v5
      else car (m (-5)) (cm 550) Build.west v10
    at1 t u (divided opening)

/-- `forbid` (violated): s drives across the median of a divided highway where the median region's opening attribute is false. -/
def forbidTrace : Trace := crossing false

/-- `permit` (compliant): s crosses the median through a median region whose opening attribute is true, then joins the other roadway moving with its direction. -/
def permitTrace : Trace := crossing true

/-- `idle` (not_applicable): s drives on an undivided two-way highway: no median or divider lies on it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    at1 t (car (m (-20 + 10 * (k : Int))) (m (-5)) Build.east v10)
      [ highway
      , carrier 2 .roadway (m (-10)) (m 10) Build.east
      , carrier 5 .lane (m (-10)) (m 0) Build.east
      , carrier 7 .lane (m 0) (m 10) Build.west ]

/-- `blind` (unknown): s is beside the median of a divided highway; whether its footprint overlaps the median (opening false) is not observed, and it moves with its lane's direction. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    at1 t (car (m (-20 + 10 * (k : Int))) (cm (-550)) Build.east v10) (divided false)

/-- `branch_1` (violated): Away from any intersection or opening, s turns around within the roadway of a divided highway: its heading becomes opposed to its lane's designated direction while it moves. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let h := if k == 2 then Build.west else Build.east
    at1 t (car (m 0) (cm (-550)) h v5) (divided false)

/-- `branch_2` (violated): on a divided highway whose lanes are not mapped, only its directed
    roadways, s moves opposed to the roadway's direction. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    at1 t (car (m (20 - 10 * (k : Int))) (cm (-550)) Build.west v5)
      ([highway, median false] ++ roadwaysDir)

/-- `branch_3` (violated): the lanes carry directions, the roadways' are not recorded; s, moving
    in lane 5, has its heading turned left of the lane's direction (dot 0.6, cross 0.8). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 0) (cm (-550)) (unitV 15 20) v5)
      ([highway, median false] ++ roadwaysNoDir ++ lanes)

/-- `branch_4` (compliant): s drifts slightly left within its lane (dot 0.96 ≥ 0.9): no turn. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 0) (cm (-550)) (unitV 24 7) v10) (divided false)

/-- `branch_5` (compliant): s turns right within its lane (dot 0.6, cross −0.8): no left turn. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 0) (cm (-550)) (unitV 15 (-20)) v5) (divided false)

/-- `branch_6` (compliant): s stands at rest in lane 5 facing against its direction. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 0) (cm (-550)) Build.west (Units.metresPerSecond 0)) (divided false)

/-- `branch_7` (compliant): at an intersection of the divided highway s turns left, heading north
    in lane 5 inside the intersection. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    at1 t (car (m 0) (cm (-550)) Build.north v5) (divided false ++ [intersection])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o2"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant ]

end TrafficSpecWitness.NRS_484B_227_1_o2
