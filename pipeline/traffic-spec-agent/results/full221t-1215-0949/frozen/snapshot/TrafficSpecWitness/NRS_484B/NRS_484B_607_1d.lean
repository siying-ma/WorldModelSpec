/-
  Witnesses for NRS_484B_607_1d.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north. Every way runs
  from x = -50 m to x = 400 m and is one highway region (id 100); every lane, shoulder, median and
  centre turn lane lies on it (`ways`).

  - Three lanes eastbound (forbid, permit, idle, blind, branches 1, 3, 7–11): lane 1 y ∈ [8, 12]
    (ordinal 1, leftmost), lane 2 y ∈ [4, 8], lane 3 y ∈ [0, 4] (ordinal 3 of 3); a shoulder
    y ∈ [-3, 0] (id 10).
  - Two lanes eastbound (branch 2): lane 1 y ∈ [4, 8], lane 2 y ∈ [0, 4]; shoulder as above.
  - Two-way (branches 4–6): eastbound E1 y ∈ [-4, 0] (ordinal 1 of 2, next to the centre), E2
    y ∈ [-8, -4]; westbound W1 (ordinal 1 of 1) y ∈ [0, 4], or y ∈ [1, 5] beyond a median
    y ∈ [0, 1] (branch 5), or y ∈ [4, 8] beyond a centre turn lane y ∈ [0, 4] (branch 6).
  - Two-way, one lane each (branch 12): E1 y ∈ [-4, 0], W1 y ∈ [0, 4].

  Bodies: half-length 2.5 m, half-width 1 m. s (track 1) drives east at 20 m/s from x = 0, six
  observations two seconds apart (t = 0 … 10 s); the incident e (track 2) stands at x = 215 m, so it
  is ahead of s within 20 m/s × 11 s = 220 m throughout (215 m at t = 0, 15 m at t = 10 s) and the
  approach has lasted p.pull_over_time (8 s) at t = 8 and 10 s, the instants each witness speaks
  about (`window`). Dry road and 1000 m visibility unless stated; the stopping sight distance at
  20 m/s is 74 m dry, 89 m wet, 163 m on ice.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwId : RegionId := 100
def xStart : Q := m (-50)
def xEnd : Q := m 400

def onHw (st : Structure) : Structure := { st with ways := some [hwId] }

def laneAt (id : RegionId) (y0 y1 : Int) (dir : Vec) (left right : Option RegionId)
    (ord cnt : Option Nat) : Structure :=
  onHw (Build.lane id [(xStart, m y0), (xEnd, m y0), (xEnd, m y1), (xStart, m y1)] dir left right ord cnt)

def highway (y0 y1 : Int) : Structure := Build.rect hwId .highway xStart (m y0) xEnd (m y1)
def shoulder : Structure := onHw (Build.rect 10 .shoulder xStart (m (-3)) xEnd (m 0))

def threeLanes : List Structure :=
  [ highway (-3) 12
  , laneAt 1 8 12 Build.east none (some 2) (some 1) (some 3)
  , laneAt 2 4 8 Build.east (some 1) (some 3) (some 2) (some 3)
  , laneAt 3 0 4 Build.east (some 2) none (some 3) (some 3)
  , shoulder ]

/-- The three lanes with no neighbour and no ordinal recorded. -/
def threeLanesBlind : List Structure :=
  [ highway (-3) 12
  , laneAt 1 8 12 Build.east none none none none
  , laneAt 2 4 8 Build.east none none none none
  , laneAt 3 0 4 Build.east none none none none
  , shoulder ]

def twoLanes : List Structure :=
  [ highway (-3) 8
  , laneAt 1 4 8 Build.east none (some 2) (some 1) (some 2)
  , laneAt 2 0 4 Build.east (some 1) none (some 2) (some 2)
  , shoulder ]

def eastLanes : List Structure :=
  [ laneAt 31 (-4) 0 Build.east none (some 32) (some 1) (some 2)
  , laneAt 32 (-8) (-4) Build.east (some 31) none (some 2) (some 2) ]

def twoWayUndivided : List Structure :=
  highway (-8) 4 :: laneAt 33 0 4 Build.west none none (some 1) (some 1) :: eastLanes

def twoWayMedian : List Structure :=
  highway (-8) 5 :: onHw (Build.rect 20 .medianOrDivider xStart (m 0) xEnd (m 1))
    :: laneAt 33 1 5 Build.west none none (some 1) (some 1) :: eastLanes

def twoWayCentreTurn : List Structure :=
  highway (-8) 8 :: onHw (Build.rect 21 .centreTurnLane xStart (m 0) xEnd (m 4))
    :: laneAt 33 4 8 Build.west none none (some 1) (some 1) :: eastLanes

def twoWaySingle : List Structure :=
  [ highway (-4) 4
  , laneAt 31 (-4) 0 Build.east none none (some 1) (some 1)
  , laneAt 33 0 4 Build.west none none (some 1) (some 1) ]

def body : Q × Q × Q := (cm 250, m 1, cm 80)

def withLamps (u : RoadUser) (ls : List WarningLamp) : RoadUser :=
  Build.withSignals u fun g => { g with warningLamps := some ls }

/-- s, a motor vehicle, at x = 20 m/s × 2 s × k, its lateral position `y`. -/
def subjectAt (k : Nat) (y : Q) : RoadUser :=
  { withLamps (Build.user 1 [.motorVehicle] (m (40 * (k : Int)), y) Build.east (Units.metresPerSecond 20) body) []
    with disabled := some false }

/-- A road user standing at x = 215 m. -/
def standing (classes : List RoadUserClass) (y : Q) (heading : Vec) (ls : List WarningLamp)
    (disabled : Bool) : RoadUser :=
  { withLamps (Build.user 2 classes (m 215, y) heading Q.zero body) ls with disabled := some disabled }

/-- e: a stalled motor vehicle, no lamp lit. -/
def stalled (y : Q) : RoadUser := standing [.motorVehicle] y Build.east [] true

def amberFlashing : WarningLamp := { colour := .amber, mode := .flashing, facing := .rear }

def dryEnv : Env := { wetRoad := some false, iceOrSnow := some false, visibility := some (m 1000) }

def traceOf (users : Nat → List RoadUser) (structures : List Structure) (devices : List Device := [])
    (env : Env := dryEnv) : Trace :=
  Build.trace 6 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1) (users k) structures devices (env := env)

/-- `forbid` (violated): a highway with three lanes of one direction, ordinals 1 to 3; e, a vehicle of the vehicle aggregate recorded ru.disabled, is at rest in lane 3 ahead of s within the distance s covers in p.incident_approach_time; s drives in lane 2 (lane 3's left neighbour) and has approached e longer than p.pull_over_time; lane 1 holds no road user; the road is dry and env.visibility long; no police officer's direction governs. -/
def forbidTrace : Trace := traceOf (fun k => [subjectAt k (m 6), stalled (m 2)]) threeLanes

/-- `permit` (compliant): the forbid scene, but s drives in lane 1. -/
def permitTrace : Trace := traceOf (fun k => [subjectAt k (m 10), stalled (m 2)]) threeLanes

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace := traceOf (fun k => [subjectAt k (m 6)]) threeLanes

/-- `blind` (unknown): the forbid scene with st.lane_adjacency unobserved for every pair of lanes and no lane ordinal recorded. -/
def blindTrace : Trace := traceOf (fun k => [subjectAt k (m 6), stalled (m 2)]) threeLanesBlind

/-- `branch_1` (compliant): the forbid scene, but a vehicle of the vehicle aggregate travels in lane 1 alongside s, its surface gap to s below s's speed times p.lane_change_critical_gap: the move is unsafe. -/
def branch_1Trace : Trace :=
  traceOf (fun k =>
    [ subjectAt k (m 6), stalled (m 2)
    , { withLamps (Build.user 3 [.motorVehicle] (m (40 * (k : Int)), m 10) Build.east (Units.metresPerSecond 20) body) []
        with disabled := some false } ]) threeLanes

/-- `branch_2` (compliant): a highway with two lanes of s's direction; e at rest in the right lane; s in the left lane, its neighbour: no lane of s's direction clear of e's lane exists, so the move is impossible. -/
def branch_2Trace : Trace := traceOf (fun k => [subjectAt k (m 6), stalled (m 2)]) twoLanes

/-- `branch_3` (compliant): the forbid scene, but e, a tow car at rest with a lit amber flashing lamp, stands wholly on the shoulder and overlaps no lane; s drives in lane 3. -/
def branch_3Trace : Trace :=
  traceOf (fun k =>
    [ subjectAt k (m 2), standing [.towCar, .motorVehicle] (cm (-150)) Build.east [amberFlashing] false ])
    threeLanes

/-- `branch_4` (violated): an undivided two-way way; e, an authorized emergency vehicle at rest with
    a red flashing lamp facing front, stands in the westbound lane; s drives in E1, the eastbound lane
    next to the centre, adjacent to it across the centre, while E2 is clear. -/
def aev : RoadUser :=
  standing [.emergencyVehicle, .motorVehicle] (m 2) Build.west
    [{ colour := .red, mode := .flashing, facing := .front }] false

def branch_4Trace : Trace := traceOf (fun k => [subjectAt k (m (-2)), aev]) twoWayUndivided

/-- `branch_5` (compliant): branch 4 with a median between the two directions: E1 is not adjacent. -/
def branch_5Trace : Trace :=
  traceOf (fun k => [subjectAt k (m (-2)), { aev with kin := { aev.kin with position := some (m 215, m 3) } }])
    twoWayMedian

/-- `branch_6` (compliant): branch 4 with a centre turn lane between the two directions. -/
def branch_6Trace : Trace :=
  traceOf (fun k => [subjectAt k (m (-2)), { aev with kin := { aev.kin with position := some (m 215, m 6) } }])
    twoWayCentreTurn

/-- `branch_7` (violated): the forbid scene, but e is a public utility vehicle (official vehicle,
    kind utility), not disabled, at rest with an amber flashing lamp. -/
def branch_7Trace : Trace :=
  traceOf (fun k =>
    [ subjectAt k (m 6)
    , { standing [.officialVehicle, .motorVehicle] (m 2) Build.east [amberFlashing] false
        with officialKind := some .utility } ]) threeLanes

/-- `branch_8` (violated): the forbid lanes; e, a truck with an amber flashing lamp, moves at 15 m/s
    in lane 3, more than p.traffic_flow_speed_shortfall below the 20 m/s of s, the traffic within
    p.traffic_flow_reach of it travelling its way; s in lane 2 closes on it. -/
def branch_8Trace : Trace :=
  traceOf (fun k =>
    [ subjectAt k (m 6)
    , { withLamps (Build.user 2 [.truck, .motorVehicle] (m (58 + 30 * (k : Int)), m 2) Build.east
          (Units.metresPerSecond 15) body) [amberFlashing]
        with disabled := some false } ]) threeLanes

/-- `branch_9` (not_applicable): the forbid scene, with a police officer's direction governing lane 2,
    the lane s occupies. -/
def branch_9Trace : Trace :=
  traceOf (fun k => [subjectAt k (m 6), stalled (m 2)]) threeLanes
    [{ Build.device 50 .humanDirection [2] with humanRole := some .policeOfficer }]

/-- `branch_10` (violated): the forbid scene, but s drives on the shoulder, in no lane, while lane 1
    is clear of e's lane. -/
def branch_10Trace : Trace := traceOf (fun k => [subjectAt k (cm (-150)), stalled (m 2)]) threeLanes

/-- `branch_11` (compliant): the forbid scene in fog: visibility 40 m, below s's stopping sight distance. -/
def branch_11Trace : Trace :=
  traceOf (fun k => [subjectAt k (m 6), stalled (m 2)]) threeLanes
    (env := { dryEnv with visibility := some (m 40) })

/-- `branch_12` (compliant): an undivided way with one lane each direction; e, a tow car at rest with
    a steady blue lamp, stands in the westbound lane; s's only lane is adjacent to it across the
    centre, so no clear lane exists. -/
def branch_12Trace : Trace :=
  traceOf (fun k =>
    [ subjectAt k (m (-2))
    , standing [.towCar, .motorVehicle] (m 2) Build.west [{ colour := .blue, mode := .steady, facing := .rear }] false ])
    twoWaySingle

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_607_1d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (8000, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.NRS_484B_607_1d
