/-
  Witnesses for LVMC_11_30_100.

  Geometry (the witness's own figures, +x east, +y north):
    highway 1: x 0..100, y -40..40 (a second highway 8: y -80..-41, for the "other way" branches);
    roadway 2: y -4..4, on highway 1, written with lanes (no direction of its own);
    lane 3 (eastbound, direction east): y -4..0; lane 4 (westbound, direction west): y 0..4;
    shoulder 7 (direction east): y -6..-4 (branch_7 only);
    sidewalk 5 / impassable section 6: placed per scene.
  Pedestrian s (track 1), half-extent 0.3 m × 0.3 m, speed 1 m/s, three instants 1 s apart,
  walking east from x = 20. In lane 3 its body spans y -2.3..-1.7.
  Against the reading: sidewalk reach 12 m (idle's sidewalk at 3.7 m, branch_4's at 23.7 m);
  obstruction reach 3 m (branch_1/2's section at 2.2 m, branch_3's at 6.2 m).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_100
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_100

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway1 : Structure := Build.rect 1 .highway (m 0) (m (-40)) (m 100) (m 40)
def highway8 : Structure := Build.rect 8 .highway (m 0) (m (-80)) (m 100) (m (-41))
def roadway2 : Structure := { Build.rect 2 .roadway (m 0) (m (-4)) (m 100) (m 4) with ways := some [1] }
def lane3 : Structure :=
  { Build.lane 3 (box (m 0) (m (-4)) (m 100) (m 0)) Build.east (some 4) none with ways := some [1] }
def lane4 : Structure :=
  { Build.lane 4 (box (m 0) (m 0) (m 100) (m 4)) Build.west (some 3) none with ways := some [1] }

def street : List Structure := [highway1, roadway2, lane3, lane4]

def sidewalk (y0 y1 : Int) (way : RegionId) : Structure :=
  { Build.rect 5 .sidewalk (m 0) (m y0) (m 100) (m y1) with ways := some [way] }

/-- An impassable section x 10..40, northing `y0`..`y1` in centimetres, lying on `way`. -/
def impassable (y0 y1 : Int) (way : RegionId) : Structure :=
  { Build.rect 6 .impassableSection (m 10) (cm y0) (m 40) (cm y1) with ways := some [way] }

/-- The pedestrian at instant `k`, at northing `y` (in centimetres), walking with `heading`. -/
def ped (k : Nat) (y : Int) (heading : Vec) : RoadUser :=
  Build.user 1 [.pedestrian] (Q.add (m 20) (Q.ofInt (k : Int)), cm y) heading
    (Units.metresPerSecond 1) (cm 30, cm 30, cm 90)

def city : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def mk (y : Int) (heading : Vec) (structures : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped k y heading] structures [] (assumptions := city)

/-- `forbid` (violated): A two-way street with no sidewalk; pedestrian s walks along the right-hand lane in the lane's designated direction, nothing impassable on its left. -/
def forbidTrace : Trace := mk (-200) Build.east street

/-- `permit` (compliant): Same street; s walks along the lane on its left against that lane's designated direction. -/
def permitTrace : Trace := mk 200 Build.east street

/-- `idle` (not_applicable): A sidewalk lying on the same highway is within p.sidewalk_reach of s; s walks in the lane with traffic. -/
def idleTrace : Trace := mk (-200) Build.east (street ++ [sidewalk (-10) (-6) 1])

/-- `blind` (unknown): As forbid, but the lane's designated direction is not observed. -/
def blindTrace : Trace := mk (-200) Build.east street

/-- `branch_1` (not_applicable): As forbid, but an impassable section of the ground on s's left lies within p.obstruction_reach: walking on the left is not practicable. -/
def branch_1Trace : Trace := mk (-200) Build.east (street ++ [impassable 50 150 1])

/-- `branch_2` (violated): As forbid, but an impassable section on s's right within reach. -/
def branch_2Trace : Trace := mk (-200) Build.east (street ++ [impassable (-550) (-450) 1])

/-- `branch_3` (violated): As forbid, but the impassable section on s's left lies beyond reach. -/
def branch_3Trace : Trace := mk (-200) Build.east (street ++ [impassable 450 550 1])

/-- `branch_4` (violated): As forbid, but a sidewalk on the same highway lies beyond p.sidewalk_reach. -/
def branch_4Trace : Trace := mk (-200) Build.east (street ++ [sidewalk (-30) (-26) 1])

/-- `branch_5` (violated): As idle, but the sidewalk within reach lies on another highway. -/
def branch_5Trace : Trace := mk (-200) Build.east (street ++ [highway8, sidewalk (-10) (-6) 8])

/-- `branch_6` (violated): As branch_1, but the impassable section lies on another highway. -/
def branch_6Trace : Trace := mk (-200) Build.east (street ++ [highway8, impassable 50 150 8])

def shoulder7 : Structure :=
  { Build.rect 7 .shoulder (m 0) (m (-6)) (m 100) (m (-4)) with
      ways := some [1], lane := some { direction := some Build.east } }

/-- `branch_7` (violated): s walks on the shoulder (no lane occupied) in the shoulder's direction. -/
def branch_7Trace : Trace := mk (-520) Build.east (street ++ [shoulder7])

def roadwayNoLanes : Structure :=
  { Build.rect 2 .roadway (m 0) (m (-4)) (m 100) (m 4) with
      ways := some [1], lane := some { direction := some Build.west } }

/-- `branch_8` (compliant): a roadway written without lanes, directed west; s walks east on it. -/
def branch_8Trace : Trace := mk (-200) Build.east [highway1, roadwayNoLanes]

/-- `branch_9` (not_applicable): s crosses the street (moves north) in lane 3: not walking along it. -/
def branch_9Trace : Trace := mk (-200) Build.north street

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_100"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_100
