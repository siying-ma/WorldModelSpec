/-
  Witnesses for LVMC_11_12_070_A_o1.

  Geometry (metres, +x east, +y north). Two ways cross at intersection x (region 20, the square
  (-5,-5)–(5,5)), which lies on both:
    - the major way h (highway 10, the strip y ∈ [-5, 5]) with two approach lanes into x, both on
      h and controlled by nothing: eastbound lane 31 (x ≤ -5, y ∈ [-5, 0]) and westbound lane 32
      (x ≥ 5, y ∈ [0, 5]);
    - the minor way (highway 11, the strip x ∈ [-5, 5]) with its northbound approach lane c
      (lane 30, x ∈ [0, 5], y ≤ -5) entering x, governed by stop sign 100 and marked by a pavement
      stop line (region 40, y ∈ [-6.00, -5.70]).
  So h has priority at x and the minor way has none.
  s (track 1) is a motor vehicle 4 m long and 2 m wide, observed once a second.
    forbid: northbound on c at x = 2.5 at 6 m/s throughout, from y = -40.1 to y = -4.1, where its
      body straddles c and x (the entry); never at rest.
    permit: northbound on c, slows from 8 m/s, at rest twice with its front 10 cm short of the stop
      line (y = -8.1), then enters x (y = -6.1, body across c and x).
    idle: eastbound on lane 31 of h at y = -2.5, 6 m/s, entering x: s is on the through highway.
    blind: forbid, with st.lane_enters unobserved.
    branch_1: forbid, but every approach (31, 32 and c) is stop-controlled: no way has priority at
      x, so x is no entrance to a through highway (the rule does not apply although s runs the
      stop sign).
    branch_2: the minor way's northbound approach is a one-way roadway segment 34 (x ∈ [0, 5],
      recorded as entering x, stop sign and stop line on it) with no lane; s drives at x = 0.5
      across it and the southbound outbound lane 33 (x ∈ [-5, 0], recorded as entering no
      intersection) and runs the stop: the roadway is s's approach carrier, violated.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def hMajor : Structure := Build.rect 10 .highway (m (-100)) (m (-5)) (m 100) (m 5)
def hMinor : Structure := Build.rect 11 .highway (m (-5)) (m (-100)) (m 5) (m 100)
def xInt : Structure :=
  { Build.rect 20 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [10, 11] }
def laneC : Structure :=
  { Build.lane 30 (pts (m 0) (m (-100)) (m 5) (m (-5))) Build.north (enters := some 20) with
    ways := some [11] }
def laneE : Structure :=
  { Build.lane 31 (pts (m (-100)) (m (-5)) (m (-5)) (m 0)) Build.east (enters := some 20) with
    ways := some [10] }
def laneW : Structure :=
  { Build.lane 32 (pts (m 5) (m 0) (m 100) (m 5)) Build.west (enters := some 20) with
    ways := some [10] }
def stopLineFor (carrier : RegionId) : Structure :=
  { Build.rect 40 .stopLine (m 0) (cm (-600)) (m 5) (cm (-570)) with
    markedBy := some .pavement, entranceOf := [carrier], entranceObserved := true,
    ways := some [11] }
/-- The outbound southbound lane of the minor way, recorded as entering no intersection. -/
def laneOut : Structure :=
  { Build.lane 33 (pts (m (-5)) (m (-100)) (m 0) (m (-5))) Build.south (entersNone := true) with
    ways := some [11] }
/-- The minor way's northbound approach as a one-way roadway segment entering x, without lanes. -/
def roadwayR : Structure :=
  { Build.lane 34 (pts (m 0) (m (-100)) (m 5) (m (-5))) Build.north (enters := some 20) with
    kind := .oneWayRoadway, ways := some [11] }

def baseStructures : List Structure := [hMajor, hMinor, xInt, laneC, laneE, laneW, stopLineFor 30]

def vehicle (pos : Vec) (heading : Vec) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading v (m 2, m 1, cm 75)

/-- A trace at one observation a second, s at the listed (position, speed) samples. -/
def run (structures : List Structure) (devices : List Device) (heading : Vec)
    (samples : List (Vec × Q)) : Trace :=
  Build.trace samples.length 0 (Units.seconds 1) fun k t =>
    let (p, v) := samples.getD k ((m 0, m 0), m 0)
    Build.scene t (some 1) [vehicle p heading v] structures devices

/-- Northbound at x, 6 m/s, from y = -40.1 to y = -4.1 (the last body across the approach and x). -/
def runThrough (x : Q) : List (Vec × Q) :=
  [-4010, -3410, -2810, -2210, -1610, -1010, -410].map fun y => ((x, cm y), m 6)

/-- `forbid` (violated): A minor-road lane c entering intersection x is governed by a stop sign with a pavement stop line marking c; the cross road h has no stop or yield control, so h has priority at x. s drives on c and enters x without being at rest at any observation on the approach: LVMC_11_20_040 is violated, so this node is violated. -/
def forbidTrace : Trace :=
  run baseStructures [Build.sign 100 .stopSign [30]] Build.north (runThrough (cm 250))

/-- `permit` (compliant): Same scene; s comes to rest within the stop-point tolerance short of the stop line, then enters x: LVMC_11_20_040 is complied with. -/
def permitTrace : Trace :=
  run baseStructures [Build.sign 100 .stopSign [30]] Build.north
    [ ((cm 250, cm (-4010)), m 8), ((cm 250, cm (-3210)), m 8), ((cm 250, cm (-2410)), m 8)
    , ((cm 250, cm (-1610)), m 8), ((cm 250, cm (-1010)), m 4), ((cm 250, cm (-810)), m 0)
    , ((cm 250, cm (-810)), m 0), ((cm 250, cm (-610)), m 4) ]

/-- `idle` (not_applicable): s travels on a lane of h itself (the through highway), which enters x and is governed by no stop or yield device: s is not at an entrance to the through highway. -/
def idleTrace : Trace :=
  run baseStructures [Build.sign 100 .stopSign [30]] Build.east
    ([-4010, -3410, -2810, -2210, -1610, -1010, -410].map fun x => ((cm x, cm (-250)), m 6))

/-- `blind` (unknown): Same as forbid, but the source does not record which intersection s's lane enters: whether s is at the entrance cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): an all-way stop — every approach into x is stop-controlled, so no
    way has priority there; s runs the stop sign on c, but x is no entrance to a through highway. -/
def branch1Trace : Trace :=
  run baseStructures
    [Build.sign 100 .stopSign [30], Build.sign 101 .stopSign [31], Build.sign 102 .stopSign [32]]
    Build.north (runThrough (cm 250))

/-- `branch_2` (violated): the minor approach is a one-way roadway segment entering x, with no lane;
    s, across it and an outbound lane that enters no intersection, runs its stop sign. -/
def branch2Trace : Trace :=
  run [hMajor, hMinor, xInt, laneE, laneW, laneOut, roadwayR, stopLineFor 34]
    [Build.sign 100 .stopSign [34]] Build.north (runThrough (cm 50))

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 6000
  , witness "permit" permitTrace .compliant 7000
  , witness "idle" idleTrace .notApplicable 6000
  , witness "blind" blindTrace (.unknown []) 6000 ["st.lane_enters"]
  , witness "branch_1" branch1Trace .notApplicable 6000
  , witness "branch_2" branch2Trace .violated 6000 ]

end TrafficSpecWitness.LVMC_11_12_070_A_o1
