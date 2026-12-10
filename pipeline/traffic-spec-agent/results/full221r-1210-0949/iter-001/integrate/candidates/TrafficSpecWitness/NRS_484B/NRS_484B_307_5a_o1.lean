/-
  Witnesses for NRS_484B_307_5a_o1.

  Geometry (the witness's own figures, none of them in the rule): intersection X (region 10) is the
  square (0,0)–(20,20). Approach lane L1 (region 1) is the strip x 10..14, y −40..0, northbound,
  entering X. In `branch_2`/`branch_3` a roadway R (region 3), x 6..14, y −40..0, recorded as a
  directed northbound approach segment entering X, lies beneath (or replaces) L1. Head g (device 100)
  governs the approach carrier; in `branch_3` a second head h (device 101) governs L1.

  Subject s (track 1, a motor vehicle, half-extent 2 × 1 × 1 m) is observed every 50 ms (the run's
  step is 50 ms). It runs north in L1, enters X at the fourth observation (t = 150 ms: footprint
  y −3..1 overlaps L1 and X), then either turns right (yaw −400 deg/s over four 50 ms steps: −80 deg
  since entry) and leaves X eastward, or goes straight with a single +60 deg/s step (+3 deg) and
  leaves X northward. Every heading change between consecutive observations matches a non-zero
  yaw rate, and a zero yaw rate keeps the heading.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 50

def xId : RegionId := 10
def l1Id : RegionId := 1
def rId : RegionId := 3

def interX : Structure := Build.rect xId .intersection (m 0) (m 0) (m 20) (m 20)
def laneL1 : Structure :=
  Build.lane l1Id [(m 10, m (-40)), (m 14, m (-40)), (m 14, m 0), (m 10, m 0)] Build.north
    (enters := some xId)
def roadR : Structure :=
  { Build.rect rId .roadway (m 6) (m (-40)) (m 14) (m 0) with
    lane := some { direction := some Build.north, entersIntersection := some xId } }

/-- One observation of s: position, heading, yaw rate (deg/s). -/
structure Obs where
  pos : Vec
  heading : Vec
  yaw : Q

def ob (x y : Int) (h : Vec) (yaw : Int) : Obs :=
  { pos := (m x, m y), heading := h, yaw := Units.degrees yaw }

def approach : List Obs :=
  [ ob 12 (-12) Build.north 0
  , ob 12 (-8) Build.north 0
  , ob 12 (-4) Build.north 0
  , ob 12 (-1) Build.north 0 ]   -- entry into X

/-- Right turn: −80 deg since entry, leaves X eastward at the tenth observation. -/
def rightTurn : List Obs :=
  approach ++
  [ ob 12 4 (m 1, m 3) (-400)
  , ob 13 8 (m 1, m 1) (-400)
  , ob 14 10 (m 3, m 1) (-400)
  , ob 15 11 Build.east (-400)
  , ob 19 11 Build.east 0
  , ob 25 11 Build.east 0     -- leaves X
  , ob 30 11 Build.east 0 ]

/-- Straight through: +3 deg since entry, leaves X northward. -/
def straight : List Obs :=
  approach ++
  [ ob 12 4 (m (-1), m 20) 60
  , ob 12 9 (m (-1), m 20) 0
  , ob 12 14 (m (-1), m 20) 0
  , ob 12 19 (m (-1), m 20) 0
  , ob 12 25 (m (-1), m 20) 0   -- leaves X
  , ob 12 30 (m (-1), m 20) 0 ]

/-- Right turn of −40 deg inside X and a further −20 deg at the observation it leaves X. -/
def lateTurn : List Obs :=
  approach ++
  [ ob 12 4 (m 1, m 3) (-400)
  , ob 13 8 (m 1, m 1) (-400)
  , ob 16 10 (m 1, m 1) 0
  , ob 19 12 (m 1, m 1) 0
  , ob 25 14 (m 3, m 1) (-400)   -- leaves X
  , ob 30 15 (m 3, m 1) 0 ]

def subjectAt (o : Obs) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] o.pos o.heading (Units.metresPerSecond 10) (m 2, m 1, m 1))
    (fun k => { k with yawRate := some o.yaw })

def mkTrace (path : List Obs) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace path.length 0 dt fun k t =>
    Build.scene t (some 1)
      [ subjectAt (path.getD k (ob 12 (-12) Build.north 0)) ]
      structures
      devices

def gStraight : Device := Build.signal 100 [l1Id] [.greenArrow .straight]

/-- `forbid` (violated): head g governing s's approach lane displays green_arrow(straight) alone at s's entry into x; s turns right and its heading change since entry reaches -80 deg -/
def forbidTrace : Trace := mkTrace rightTurn [laneL1, interX] [gStraight]

/-- `permit` (compliant): as forbid, but s goes straight through and leaves x with a heading change of 3 deg -/
def permitTrace : Trace := mkTrace straight [laneL1, interX] [gStraight]

/-- `idle` (not_applicable): g displays circular_green alone at s's entry into x; s turns right -/
def idleTrace : Trace :=
  mkTrace rightTurn [laneL1, interX] [Build.signal 100 [l1Id] [.circularGreen]]

/-- `blind` (unknown): as forbid, but s's kin.yaw_rate is not observed after its entry -/
def blindTrace : Trace := mkTrace rightTurn [laneL1, interX] [gStraight]

/-- `branch_1` (not_applicable): g shows green_arrow(straight) together with circular_red — not
    the straight arrow alone; s turns right. -/
def branch1Trace : Trace :=
  mkTrace rightTurn [laneL1, interX] [Build.signal 100 [l1Id] [.greenArrow .straight, .circularRed]]

/-- `branch_2` (violated): no lane; s approaches on roadway segment R entering X, governed by g
    showing the straight arrow alone; s turns right. -/
def branch2Trace : Trace :=
  mkTrace rightTurn [roadR, interX] [Build.signal 100 [rId] [.greenArrow .straight]]

/-- `branch_3` (not_applicable): s occupies lane L1 entering X (governed by h, circular green) and
    the roadway R beneath it (governed by g, straight arrow alone): R is no approach carrier where a
    lane entering X is occupied; s turns right. -/
def branch3Trace : Trace :=
  mkTrace rightTurn [laneL1, roadR, interX]
    [Build.signal 100 [rId] [.greenArrow .straight], Build.signal 101 [l1Id] [.circularGreen]]

/-- `branch_4` (violated): the straight arrow alone; s turns −40 deg within X and reaches −60 deg
    at the observation it leaves X: violated at the leaving observation only. -/
def branch4Trace : Trace := mkTrace lateTurn [laneL1, interX] [gStraight]

/-- Lane L1 recorded as entering no intersection (for `branch_5`). -/
def laneL1None : Structure :=
  Build.lane l1Id [(m 10, m (-40)), (m 14, m (-40)), (m 14, m 0), (m 10, m 0)] Build.north
    (entersNone := true)
/-- Southbound lane L2 (region 2) on the far side, entering X; s never overlaps it. -/
def laneL2 : Structure :=
  Build.lane 2 [(m 6, m 20), (m 10, m 20), (m 10, m 60), (m 6, m 60)] Build.south
    (enters := some xId)

/-- `branch_5` (violated): s's lane L1 enters no intersection, so the roadway R beneath it,
    entering X and governed by g (straight arrow alone), is its approach carrier; another lane L2
    enters X but s never overlaps it; s turns right. -/
def branch5Trace : Trace :=
  mkTrace rightTurn [laneL1None, laneL2, roadR, interX] [Build.signal 100 [rId] [.greenArrow .straight]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_5a_o1
