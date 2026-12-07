/-
  Witnesses for NRS_484B_287_1c.

  Geometry (metres, +x east, +y north). A highway H (region 10) spans x ∈ [-80, 80], y ∈ [-10, 10].
  Its mid-block roadway R (11) spans x ∈ [-40, 40], y ∈ [-3.5, 3.5], split into an eastbound lane
  LE (12, y ∈ [-3.5, 0], entering intersection X1) and a westbound lane LW (13, y ∈ [0, 3.5],
  entering intersection X2). X1 (14) spans x ∈ [40, 60], X2 (15) x ∈ [-60, -40], both y ∈ [-10, 10].
  Every part lies on H. Optional parts: a marked mid-block crosswalk CW (16, x ∈ [-2, 2]), a third
  intersection X3 (17, x ∈ [-25, -15]), and an unmarked crosswalk UCW (18, x ∈ [36, 40]) at X1's
  edge.

  The pedestrian (track 1, half-extent 0.3 × 0.3 × 0.9) walks at 1 m/s; instants are 0, 0.5 and
  1 s. Crossing: from (x, -2.5) north, staying within LE (its footprint's northern edge at most
  -1.2). Along: from (-1, -1.75) east along LE.

  Devices: operating signal heads (uncovered, not inoperative, directing no crosswalk) on LE and
  LW (circular red / green), or stop signs on LE and LW, or flashing-yellow heads on X1 and X2 or
  on LE and LW.

  The vehicle (track 2, a motor vehicle, half-extent 2.25 × 0.9 × 0.75) of the blind-pedestrian
  scenes drives east in LE at y = -1, 8 m/s, from x = -12: on constant velocities its centre meets
  the pedestrian's at 1.5 s, 1.5 s ahead of the first instant and 0.5 s ahead of the last, the
  bodies' gap closing from 9.45 m to 1.45 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_287_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_287_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

-- Regions
def hwyId : Nat := 10
def hwy : Structure := Build.rect 10 .highway (m (-80)) (m (-10)) (m 80) (m 10)
def road : Structure :=
  { Build.rect 11 .roadway (m (-40)) (cm (-350)) (m 40) (cm 350) with ways := some [hwyId] }
def laneE : Structure :=
  { Build.lane 12 [(m (-40), cm (-350)), (m 40, cm (-350)), (m 40, m 0), (m (-40), m 0)] Build.east
      (enters := some 14) with ways := some [hwyId] }
def laneW : Structure :=
  { Build.lane 13 [(m (-40), m 0), (m 40, m 0), (m 40, cm 350), (m (-40), cm 350)] Build.west
      (enters := some 15) with ways := some [hwyId] }
def x1 : Structure :=
  { Build.rect 14 .intersection (m 40) (m (-10)) (m 60) (m 10) with ways := some [hwyId] }
def x2 : Structure :=
  { Build.rect 15 .intersection (m (-60)) (m (-10)) (m (-40)) (m 10) with ways := some [hwyId] }
def markedCw : Structure :=
  { Build.rect 16 .crosswalk (m (-2)) (cm (-350)) (m 2) (cm 350) with
      ways := some [hwyId], marked := some true, entranceObserved := true }
def x3 : Structure :=
  { Build.rect 17 .intersection (m (-25)) (m (-10)) (m (-15)) (m 10) with ways := some [hwyId] }
def unmarkedCw : Structure :=
  { Build.rect 18 .crosswalk (m 36) (cm (-350)) (m 40) (cm 350) with
      ways := some [hwyId], marked := some false, entranceObserved := true }

def baseStructures : List Structure := [hwy, road, laneE, laneW, x1, x2]

-- Devices
def head (id : Nat) (governs : List Nat) (shows : List SignalIndication) : Device :=
  { Build.signal id governs shows with
      uncovered := some true, inoperative := some false, governsCrossing := some [] }
def operatingSignals : List Device :=
  [ head 20 [12] [.circularRed], head 21 [13] [.circularGreen] ]
def stopSigns : List Device :=
  [ Build.sign 22 .stopSign [12], Build.sign 23 .stopSign [13] ]
def flashingYellowOnJunctions : List Device :=
  [ head 24 [14] [.flashingYellow], head 25 [15] [.flashingYellow] ]
def flashingYellowOnLanes : List Device :=
  [ head 26 [12] [.flashingYellow], head 27 [13] [.flashingYellow] ]

-- Road users
def ext : Q × Q × Q := (cm 30, cm 30, cm 90)
def sighted : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- A pedestrian crossing north at x (cm), at instant k. -/
def crosser (cls : List RoadUserClass) (xcm : Int) (k : Nat) : RoadUser :=
  Build.user 1 cls (cm xcm, cm (-250 + 50 * (Int.ofNat k))) Build.north (Units.metresPerSecond 1) ext

/-- A pedestrian walking east along LE, at instant k. -/
def walker (k : Nat) : RoadUser :=
  Build.user 1 sighted (cm (-100 + 50 * (Int.ofNat k)), cm (-175)) Build.east (Units.metresPerSecond 1) ext

/-- The vehicle approaching the crossing pedestrian, at instant k. -/
def vehicle (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (-12 + 4 * (Int.ofNat k)), m (-1)) Build.east (Units.metresPerSecond 8)
    (cm 225, cm 90, cm 75)

def run3 (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.milliseconds 500) f

def world (users : Nat → List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  run3 fun k t => Build.scene t (some 1) (users k) structs devs

/-- `forbid` (violated): Between two adjacent intersections each governed by an operating traffic signal, a sighted pedestrian walks across the roadway mid-block, outside any crosswalk. -/
def forbidTrace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures operatingSignals

/-- `permit` (compliant): The same pedestrian crosses within a marked mid-block crosswalk between the two signalized intersections. -/
def permitTrace : Trace :=
  world (fun k => [crosser sighted 0 k]) (baseStructures ++ [markedCw]) operatingSignals

/-- `idle` (not_applicable): A pedestrian crosses mid-block between two intersections at which no signal, stop sign or yield sign is installed. -/
def idleTrace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures []

/-- `blind` (unknown): As in forbid, but the states of the signal heads at the intersections are not observed, so whether devices are in operation there is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): Between the two signalized intersections, a pedestrian walks along the roadway's lane, moving along its axis: it does not cross. -/
def branch_1Trace : Trace :=
  world (fun k => [walker k]) baseStructures operatingSignals

/-- `branch_2` (not_applicable): A blind pedestrian crosses mid-block between the two signalized intersections while a vehicle approaches it: NRS_484B_290_o1 applies with this pedestrian as its protected person, so the exception lifts the duty. -/
def branch_2Trace : Trace :=
  world (fun k => [crosser blindPed 0 k, vehicle k]) baseStructures operatingSignals

/-- `no_effect_1_target` (not_applicable): A blind pedestrian between the intersections lies in a vehicle's path ahead within the encounter reach: NRS_484B_290_o2 applies, this node does not. -/
def no_effect_1_targetTrace : Trace :=
  world (fun k => [crosser blindPed 0 k, vehicle k]) baseStructures operatingSignals

/-- `no_effect_1_node` (violated): A sighted pedestrian crosses mid-block between the signalized intersections with no vehicle near it: this node applies, NRS_484B_290_o2 does not. -/
def no_effect_1_nodeTrace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures operatingSignals

/-- `no_effect_2_target` (not_applicable): A vehicle that halted for a blind pedestrian crossing mid-block moves on: NRS_484B_290_o3 applies, this node does not. -/
def no_effect_2_targetTrace : Trace :=
  world (fun k => [crosser blindPed 0 k, vehicle k]) baseStructures operatingSignals

/-- `no_effect_2_node` (compliant): A sighted pedestrian crosses in a marked mid-block crosswalk: this node applies, NRS_484B_290_o3 does not. -/
def no_effect_2_nodeTrace : Trace :=
  world (fun k => [crosser sighted 0 k]) (baseStructures ++ [markedCw]) operatingSignals

/-- `branch_3` (violated): stop signs govern the lanes entering both intersections; a sighted
    pedestrian crosses mid-block. -/
def branch_3Trace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures stopSigns

/-- `branch_4` (violated): flashing-yellow heads govern both intersections themselves; a sighted
    pedestrian crosses mid-block. -/
def branch_4Trace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures flashingYellowOnJunctions

/-- `branch_5` (violated): flashing-yellow heads govern the lanes entering both intersections; a
    sighted pedestrian crosses mid-block. -/
def branch_5Trace : Trace :=
  world (fun k => [crosser sighted 0 k]) baseStructures flashingYellowOnLanes

/-- `branch_6` (not_applicable): the pedestrian crosses in an unmarked crosswalk at X1's edge: it is
    at an intersection, not between two. -/
def branch_6Trace : Trace :=
  world (fun k => [crosser sighted 3800 k]) (baseStructures ++ [unmarkedCw]) operatingSignals

/-- `branch_7` (not_applicable): the pedestrian's body overlaps X1 (its reference point just short of
    it): it is in an intersection, not between two. -/
def branch_7Trace : Trace :=
  world (fun k => [crosser sighted 3980 k]) baseStructures operatingSignals

/-- `branch_8` (not_applicable): an intersection X3 with no device lies between the pedestrian and the
    signalized X2 behind: the adjacent intersection behind it has no device in operation. -/
def branch_8Trace : Trace :=
  world (fun k => [crosser sighted 0 k]) (baseStructures ++ [x3]) operatingSignals

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_287_1c"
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
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_287_1c
