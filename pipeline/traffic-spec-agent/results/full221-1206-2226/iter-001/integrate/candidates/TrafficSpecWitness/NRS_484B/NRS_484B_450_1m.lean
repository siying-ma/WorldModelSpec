/-
  Witnesses for NRS_484B_450_1m.

  Geometry (the witness's own figures, +x east, +y north, metres):
  - the structure region 10 (bridge, or tunnel in branch_1/branch_2/branch_10) is the rectangle
    x ∈ [-100, 100], y ∈ [-10, 10]; in `idle` it lies at x ∈ [200, 300] and s stands on an at-grade
    roadway 13 at x ∈ [-100, 100];
  - lane 11, eastbound, y ∈ [0, 4], x ∈ [-100, 100], recorded as entering no intersection;
  - in the device witnesses lane 12, eastbound, y ∈ [0, 4], x ∈ [-100, 50], enters intersection 20
    (x ∈ [50, 70], y ∈ [-10, 14]); its stop line 21 lies at x ∈ [48, 48.5];
  - car s (track 1) half-extents 2 × 1 × 0.75, at (0, 2) heading east, or at (44, 2) in the device
    witnesses (front at 46, 2 m short of the stop line);
  - instants 0, 1, 2 s (0, 0.5, 1 s in the approach witnesses).
  The law exception reads a one-rule set: a test rule that requires a halt of a road user whose
  footprint overlaps an intersection.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1m
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1m

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

/-- `a + b·k` metres. -/
def lin (a b : Int) (k : Nat) : Q := m (a + b * (k : Int))

def carExt : Q × Q × Q := (m 2, m 1, cm 75)
def truckExt : Q × Q × Q := (m 4, cm 125, m 2)

/-- The subject car at rest at `(x, 2)`. -/
def carAt (x : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, m 2) Build.east Q.zero carExt

def bridge : Structure := Build.rect 10 .elevatedStructure (m (-100)) (m (-10)) (m 100) (m 10)
def lane11 : Structure :=
  Build.lane 11 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east
    (entersNone := true)
def lane12 : Structure :=
  Build.lane 12 [(m (-100), m 0), (m 50, m 0), (m 50, m 4), (m (-100), m 4)] Build.east
    (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 50) (m (-10)) (m 70) (m 14)
def stopLine : Structure :=
  { Build.rect 21 .stopLine (cm 4800) (m 0) (cm 4850) (m 4) with
    entranceOf := [12], entranceObserved := true }

-- Binders ↦ tracks: s ↦ 1

/-- A scene of s at rest at (0, 2) on the bridge in lane 11, with these other users and devices. -/
def onBridge (t : Timestamp) (others : List RoadUser) (devs : List Device) : Scene :=
  Build.scene t (some 1) (carAt (m 0) :: others) [bridge, lane11] devs

/-- `forbid` (violated): Car s stands at rest in a lane on a bridge (its footprint overlaps the elevated structure region); no other road user is in the scene, no officer or device governs its lane, and no rule requires it to halt. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] []

/-- `permit` (compliant): Car s drives across the bridge at 12 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (lin (-30) 12 k, m 2) Build.east (Units.metresPerSecond 12) carExt ]
      [ bridge, lane11 ]
      [ ]

/-- `idle` (not_applicable): Car s stands at rest on an ordinary at-grade roadway, overlapping no bridge or tunnel. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ carAt (m 0) ]
      [ Build.rect 13 .roadway (m (-100)) (m (-10)) (m 100) (m 10)
      , Build.rect 10 .elevatedStructure (m 200) (m (-10)) (m 300) (m 10) ]
      [ ]

/-- `blind` (unknown): Car s stands at rest on the bridge but whether its footprint overlaps the structure region is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] []

/-- `branch_1` (compliant): Car s stands at rest within a tunnel 3 m behind a stopped truck in its path ahead (queue). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    onBridge t [Build.user 2 [.truck] (m 9, m 2) Build.east Q.zero truckExt] []

/-- `branch_2` (violated): Car s stands at rest within a highway tunnel with no queue, officer or device. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] []

/-- `purpose_standing_or_parking_halt` (violated): Car s comes to rest on the bridge; nothing ahead of it, no officer, device or other road user. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] []

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps across the bridge at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (lin 0 1 k, m 2) Build.east (Units.metresPerSecond 1) carExt ]
      [ bridge, lane11 ]
      [ ]

/-- `branch_3` (compliant): s at rest on the bridge; a car 20 m behind in its lane closes at 8 m/s
    (closest approach within 2.5 s, centre distance 0): a halt to avoid conflict. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    onBridge t [Build.user 2 [.motorVehicle] (lin (-20) 4 k, m 2) Build.east (Units.metresPerSecond 8) carExt] []

/-- `branch_4` (violated): as branch_3, but the other car passes in the next lane 3.5 m to the side
    (closest centre distance 3.5 m): no conflict. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    onBridge t [Build.user 2 [.motorVehicle] (lin (-20) 4 k, cm 550) Build.east (Units.metresPerSecond 8) carExt] []

/-- `branch_5` (violated): s at rest in the tunnel; a stopped truck in its path ahead 10 m away: no queue. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    onBridge t [Build.user 2 [.truck] (m 16, m 2) Build.east Q.zero truckExt] []

/-- `branch_6` (compliant): s at rest on the bridge inside a junction region (20) that the test
    rule requires a halt in: in compliance with law. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carAt (m 0)]
      [bridge, lane11, Build.rect 20 .intersection (m (-5)) (m (-10)) (m 5) (m 14)] []

/-- A police officer on the bridge giving `ind`, governing lane 11. -/
def officer (ind : HumanIndication) : Device :=
  { Build.device 30 .humanDirection [11] with
    humanRole := some .policeOfficer, humanIndication := some ind }

/-- `branch_7` (compliant): a police officer directs s's lane to stop. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] [officer .stop]

/-- `branch_8` (violated): the police officer directs s's lane to proceed. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] [officer .proceed]

/-- s at rest 2 m short of the stop line of lane 12 on the bridge, with these devices. -/
def atStopLine (t : Timestamp) (devs : List Device) : Scene :=
  Build.scene t (some 1) [carAt (m 44)] [bridge, lane12, junction, stopLine] devs

/-- `branch_9` (compliant): s halted at the stop line of its lane, governed by a stop sign. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atStopLine t [Build.sign 31 .stopSign [12]]

/-- `branch_10` (compliant): s halted at the stop line, the lane's signal head showing circular red. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atStopLine t [Build.signal 32 [12] [.circularRed]]

/-- `branch_11` (violated): s halted at the stop line, the lane's signal head showing circular green. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => atStopLine t [Build.signal 32 [12] [.circularGreen]]

/-- A railway signal or gate governing lane 11. -/
def rail (l : RailLights) (g : GateState) : Device :=
  { Build.device 33 .railwaySignalOrGate [11] with railLights := some l, gate := some g }

/-- `branch_12` (compliant): the railway signal governing s's lane flashes, gate up. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] [rail .flashing .up]

/-- `branch_13` (compliant): the railway gate governing s's lane is down, lights dark. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] [rail .dark .down]

/-- `branch_14` (violated): the railway signal is dark and its gate up. -/
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => onBridge t [] [rail .dark .up]

/-- The rule set `requiredBy` ranges over in these witnesses: a test rule requiring a halt of a road
    user whose footprint overlaps an intersection. -/
def junctionHalt : Rule :=
  { id := "W_NRS_484B_450_1m_junction_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "intersection") "x" (.atom "rel_occupies" [.var "s", .var "x"] [])
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_in_junction", kind := .requires .halt,
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1m"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [junctionHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1m
