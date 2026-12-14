/-
  Witnesses for NRS_484B_500.

  Geometry (the witness's own figures, nowhere in the rule):
  - Open road: lane 10 (x ∈ [-50, 50], y ∈ [0, 4], eastbound), lane 11 beside it (y ∈ [4, 8]).
  - Approach: lane 10 (x ∈ [-50, 0], y ∈ [0, 4], eastbound) enters intersection 20
    (x ∈ [0, 20], y ∈ [-10, 10]); stop line 30 / crosswalk 31 as each branch places them.
  - s is track 1, a motor vehicle, half-extent 2.5 × 1 × 0.75 m, at y = 2; at rest its speed is 0,
    moving 10 m/s (both far from the 0.1 m/s tolerance).
  - Zone sign 100: hazardous_place, not an end, conditions empty (unconditional), governing lane 10.
  - Instants: three scenes 1 s apart (two for the approaching car of branch_2).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_500
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_500

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The open-road lane and its neighbour. -/
def roadLane : Structure := Build.rect 10 .lane (m (-50)) (m 0) (m 50) (m 4)
def sideLane : Structure := Build.rect 11 .lane (m (-50)) (m 4) (m 50) (m 8)

/-- The approach lane entering intersection 20, and the intersection. -/
def approachLane : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 0, m 0), (m 0, m 4), (m (-50), m 4)] Build.east (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- A stop line across lane 10 between x0 and x1, recorded as marking lane 10's entrance. -/
def stopLine (x0 x1 : Int) : Structure :=
  { Build.rect 30 .stopLine (m x0) (m 0) (m x1) (m 4) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

/-- A crosswalk across lane 10 between x0 and x1, recorded as marking lane 10's entrance. -/
def crosswalk (x0 x1 : Int) : Structure :=
  { Build.rect 31 .crosswalk (m x0) (m (-10)) (m x1) (m 10) with
      entranceOf := [10], entranceObserved := true, marked := some true }

def hazardSign : Device := Build.zoneSign 100 [10] .hazardousPlace false (some {})

def stopSign : Device := Build.sign 300 .stopSign [10]

/-- s at rest at x on y = 2. -/
def sAtRest (x : Int) : RoadUser := Build.user 1 [.motorVehicle] (m x, m 2) Build.east Q.zero body

/-- s moving east at 10 m/s from x = -20. -/
def sMoving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-20 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) body

/-- `forbid` (violated): s is at rest on a lane governed by a zone sign of kind hazardous_place with empty conditions; no other road user is in the scene and no officer or other device governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane] [hazardSign]

/-- `permit` (compliant): s drives through the lane governed by the hazardous_place zone sign at a speed above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMoving k] [roadLane, sideLane] [hazardSign]

/-- `idle` (not_applicable): s is at rest on a lane that no hazardous_place zone sign governs: a
    school zone sign governs its lane, and the hazardous_place sign governs the lane beside it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane]
      [ Build.zoneSign 101 [10] .school false (some {})
      , Build.zoneSign 102 [11] .hazardousPlace false (some {}) ]

/-- `blind` (unknown): s is on the governed lane, alone in the scene, and its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane] [hazardSign]

/-- `branch_1` (compliant): s is at rest on the governed lane directly behind a halted car in its path ahead, the surface gap within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAtRest 0, Build.user 2 [.motorVehicle] (m 7, m 2) Build.east Q.zero body ]
      [roadLane, sideLane] [hazardSign]

/-- `branch_2` (compliant): s at rest; a car behind it in the lane closes on it at 10 m/s, its
    centre reaching s's within the conflict horizon (closest approach 0 m). -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAtRest 0
      , Build.user 2 [.motorVehicle] (m (-25 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) body ]
      [roadLane, sideLane] [hazardSign]

/-- `branch_3` (compliant): s at rest; a police officer directing stop governs its lane. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane]
      [ hazardSign
      , { Build.device 200 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_4` (compliant): s at rest on the approach lane 1.5 m before the stop line marking its
    entrance, a stop sign governing the lane. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-6)] [approachLane, junction, stopLine (-2) (-1)]
      [hazardSign, stopSign]

/-- `branch_5` (compliant): s at rest 1.5 m before the crosswalk marking its lane's entrance, a
    signal showing circular_red governing the lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-8)] [approachLane, junction, crosswalk (-4) (-1)]
      [hazardSign, Build.signal 301 [10] [.circularRed]]

/-- `branch_6` (compliant): s at rest 3.5 m before the intersection, a stop sign governing its
    lane, no stop line or crosswalk in the scene. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-6)] [approachLane, junction] [hazardSign, stopSign]

/-- `branch_7` (violated): s at rest 0.5 m before the intersection but 8.5 m past the stop line
    that marks its lane's entrance, a stop sign governing the lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-3)] [approachLane, junction, stopLine (-15) (-14)]
      [hazardSign, stopSign]

/-- `branch_8` (violated): s at rest 0.5 m before the intersection but 8.5 m past the crosswalk
    that marks its lane's entrance, a stop sign governing the lane. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-3)] [approachLane, junction, crosswalk (-18) (-14)]
      [hazardSign, stopSign]

/-- `branch_9` (not_applicable): s at rest on a lane a hazardous_place sign governs, its legend
    restricted to Mondays 00:00–01:00, observed on a Thursday at 10:00. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane]
      [ Build.zoneSign 103 [10] .hazardousPlace false
          (some { windows := [{ weekdays := [0], startMinute := 0, endMinute := 60 }] }) ]
      (env := { civilTime := some { year := 2026, month := 12, day := 10, weekday := 3, minuteOfDay := 600 } })

/-- `branch_10` (not_applicable): s at rest on a lane governed by a hazardous_place sign that marks
    the zone's end. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane]
      [Build.zoneSign 104 [10] .hazardousPlace true (some {})]

/-- A roadway recorded as a directed approach segment entering intersection 20. -/
def approachRoadway : Structure :=
  { Build.rect 12 .roadway (m (-50)) (m 0) (m 0) (m 8) with
      lane := some { direction := some Build.east, entersIntersection := some 20 } }

/-- `branch_11` (compliant): s at rest 3.5 m before the intersection on a roadway approach segment
    (no lane recorded), a stop sign and the hazardous_place sign governing the roadway. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-6)] [approachRoadway, junction]
      [Build.zoneSign 100 [12] .hazardousPlace false (some {}), Build.sign 300 .stopSign [12]]

/-- `branch_12` (violated): s at rest 3.5 m before the intersection on approach lane 10, which no
    halting device governs; a stop sign governs the roadway segment beneath it, which the lane
    first reading never takes as s's approach. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest (-6)] [approachLane, approachRoadway, junction]
      [hazardSign, Build.sign 300 .stopSign [12]]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtRest 0] [roadLane, sideLane] [hazardSign]

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sMoving k] [roadLane, sideLane] [hazardSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_500"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_500
