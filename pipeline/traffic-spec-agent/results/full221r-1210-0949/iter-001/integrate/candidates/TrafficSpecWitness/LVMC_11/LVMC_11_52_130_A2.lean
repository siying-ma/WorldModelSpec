/-
  Witnesses for LVMC_11_52_130_A2.

  Geometry (the witness's own figures; none of them is in the rule). An eastbound lane (region 10)
  runs along y ∈ [-4, 0], the curb at y = 0; a fire_lane curb zone (region 11) is the strip
  y ∈ [-1, 0] for x ∈ [-20, 20] (shorter where an intersection follows). The subject s (track 1) is
  a motor vehicle 4 m long and 2 m wide, its reference point at (x, -1.5) heading east, so its body
  spans y ∈ [-2.5, -0.5] and overlaps the zone wherever x ∈ (-22, 22). At rest its speed is 0
  (tolerance 0.1 m/s); moving, 3 or 5 m/s. Three observations, 1 s apart (0.5 s in branch_3).

  Exception scenes: a police officer (device 20) directing stop on the lane; a vehicle (track 2)
  queued 3 m ahead of s (gap ≤ 4 m) or closing head-on from 12 m at 5 m/s (closest approach 0 m at
  2.4 s, within 3 s, below 2.5 m); a stop sign / red signal governing the lane with a stop line or
  crosswalk marking its entrance 3 m ahead of s's front (≤ 5 m); a lane entering an intersection
  3 m ahead with every mark observed not to mark it; a railway gate on the lane with a crossing
  18 m ahead (≤ 30 m). Every rule-set operator ranges over a stub member requiring a halt that holds
  nowhere (or, in branch_4, everywhere).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- The eastbound lane along the curb. -/
def mainLane : Structure := Build.lane 10 (box (m (-60)) (m (-4)) (m 60) (m 0)) Build.east

/-- A fire_lane curb zone along the curb from x0 to x1. -/
def fireZone (x0 x1 : Int) : Structure :=
  { Build.rect 11 .curbZone (m x0) (m (-1)) (m x1) (m 0) with curbKind := some .fireLane }

/-- The subject at x, heading east, at a speed. -/
def ego (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, cm (-150)) Build.east speed (m 2, m 1, m 1)

def halted : RoadUser := ego (m 0) (m 0)

/-- `forbid` (violated): s is at rest with its footprint on a curb zone of kind fire_lane; no other road user, device or police officer is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted] [mainLane, fireZone (-20) 20] []

/-- `permit` (compliant): s is at rest on the fire_lane curb zone while a police officer whose direction governs the travel region s overlaps shows the indication stop. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted] [mainLane, fireZone (-20) 20]
      [ { Build.device 20 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `idle` (not_applicable): s is at rest at a curb whose footprint overlaps no fire_lane curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ego (m 40) (m 0)] [mainLane, fireZone (-20) 20] []

/-- `blind` (unknown): s is at rest beside a fire_lane curb zone; whether its footprint overlaps the zone is not observed; no other road user, device or officer. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted] [mainLane, fireZone (-20) 20] []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted] [mainLane, fireZone (-20) 20] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ego (m (-10 + 5 * (k : Int))) (Units.metresPerSecond 5)]
      [mainLane, fireZone (-20) 20] []

/-- `branch_1` (compliant): s drives along the fire_lane curb zone without halting. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ego (m (-6 + 3 * (k : Int))) (Units.metresPerSecond 3)]
      [mainLane, fireZone (-20) 20] []

/-- `branch_2` (compliant): s halted on the fire lane behind a stopped vehicle 3 m ahead in its path (held in a queue: gap ≤ p.queue_standstill_gap). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [halted, Build.user 2 [.motorVehicle] (m 7, cm (-150)) Build.east (m 0) (m 2, m 1, m 1)]
      [mainLane, fireZone (-20) 20] []

/-- `branch_3` (compliant): s halted on the fire lane while a vehicle in its path closes on it head-on (gap above the standstill gap at first; closest approach within the horizon below the clearance). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [halted, Build.user 2 [.motorVehicle] (cm (1200 - 250 * (k : Int)), cm (-150)) Build.west
                 (Units.metresPerSecond 5) (m 2, m 1, m 1)]
      [mainLane, fireZone (-20) 20] []

/-- `branch_4` (compliant): s halted on the fire lane where another rule of the set requires it to halt (in compliance with law). -/
def branch_4Trace : Trace := forbidTrace

/-- `branch_5` (compliant): s halted on the fire lane at a stop line, 3 m ahead, marking the entrance of its lane, which a stop sign governs. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ mainLane, fireZone (-20) 20
      , { Build.rect 12 .stopLine (m 5) (m (-4)) (cm 530) (m 0) with
            entranceOf := [10], entranceObserved := true } ]
      [ Build.sign 21 .stopSign [10] ]

/-- `branch_6` (compliant): s halted on the fire lane at a crosswalk, 3 m ahead, marking its lane's entrance, under a signal head showing circular red for the lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ mainLane, fireZone (-20) 20
      , { Build.rect 13 .crosswalk (m 5) (m (-4)) (m 8) (m 0) with
            entranceOf := [10], entranceObserved := true } ]
      [ Build.signal 22 [10] [.circularRed] ]

/-- `branch_7` (compliant): s halted on the fire lane 3 m before the intersection its lane enters, under a red signal; the scene's stop line and crosswalk are observed not to mark the lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ Build.lane 10 (box (m (-60)) (m (-4)) (m 5) (m 0)) Build.east (enters := some 14)
      , fireZone (-20) 3
      , Build.rect 14 .intersection (m 5) (m (-8)) (m 20) (m 8)
      , { Build.rect 15 .stopLine (m (-40)) (m (-4)) (cm (-3970)) (m 0) with
            entranceOf := [], entranceObserved := true }
      , { Build.rect 16 .crosswalk (m (-45)) (m (-4)) (m (-42)) (m 0) with
            entranceOf := [], entranceObserved := true } ]
      [ Build.signal 22 [10] [.circularRed] ]

/-- `branch_8` (compliant): s halted on the fire lane 18 m before a railway crossing while the crossing's lights flash for its lane (gate up). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ mainLane, fireZone (-20) 20, Build.rect 17 .railwayCrossing (m 20) (m (-8)) (m 25) (m 8) ]
      [ { Build.device 23 .railwaySignalOrGate [10] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (compliant): as branch_8, the lights dark but the gate down. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ mainLane, fireZone (-20) 20, Build.rect 17 .railwayCrossing (m 20) (m (-8)) (m 25) (m 8) ]
      [ { Build.device 23 .railwaySignalOrGate [10] with
            railLights := some .dark, gate := some .down } ]

/-- A lane of another road, which s does not overlap. -/
def farLane : Structure := Build.lane 30 (box (m (-60)) (m 20) (m 60) (m 24)) Build.east

/-- `branch_10` (compliant): s halted on the fire lane of a roadway with no lane, at a stop line 3 m ahead marking the roadway's entrance, which a stop sign governs. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ Build.rect 18 .roadway (m (-60)) (m (-8)) (m 60) (m 0), farLane, fireZone (-20) 20
      , { Build.rect 12 .stopLine (m 5) (m (-8)) (cm 530) (m 0) with
            entranceOf := [18], entranceObserved := true } ]
      [ Build.sign 21 .stopSign [18] ]

/-- `branch_11` (violated): s halted on the fire lane inside an intersection, overlapping no lane; a flashing railway signal governs the intersection itself, which is no carrier of the device exception. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ Build.rect 19 .intersection (m (-10)) (m (-8)) (m 10) (m 8), farLane, fireZone (-20) 20
      , Build.rect 17 .railwayCrossing (m 20) (m (-8)) (m 25) (m 8) ]
      [ { Build.device 23 .railwaySignalOrGate [19] with
            railLights := some .flashing, gate := some .up } ]

/-- A roadway carrying no lane, along the curb. -/
def road : Structure := Build.rect 18 .roadway (m (-60)) (m (-8)) (m 60) (m 0)

/-- `branch_12` (compliant): s halted on the fire lane of a roadway with no lane, at a crosswalk 3 m ahead marking the roadway's entrance, under a signal head showing circular red for the roadway. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ road, farLane, fireZone (-20) 20
      , { Build.rect 13 .crosswalk (m 5) (m (-8)) (m 8) (m 0) with
            entranceOf := [18], entranceObserved := true } ]
      [ Build.signal 22 [18] [.circularRed] ]

/-- `branch_13` (compliant): s halted on the fire lane of a roadway approach segment (no lane) 3 m before the intersection it enters, under a red signal; the scene's stop line and crosswalk are observed not to mark it. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ { Build.rect 18 .roadway (m (-60)) (m (-8)) (m 5) (m 0) with
            lane := some { direction := some Build.east, entersIntersection := some 14 } }
      , farLane, fireZone (-20) 3
      , Build.rect 14 .intersection (m 5) (m (-8)) (m 20) (m 8)
      , { Build.rect 15 .stopLine (m (-40)) (m (-8)) (cm (-3970)) (m 0) with
            entranceOf := [], entranceObserved := true }
      , { Build.rect 16 .crosswalk (m (-45)) (m (-8)) (m (-42)) (m 0) with
            entranceOf := [], entranceObserved := true } ]
      [ Build.signal 22 [18] [.circularRed] ]

/-- `branch_14` (compliant): s halted on the fire lane of a roadway with no lane, 18 m before a railway crossing whose lights flash for the roadway (gate up). -/
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ road, farLane, fireZone (-20) 20
      , Build.rect 17 .railwayCrossing (m 20) (m (-8)) (m 25) (m 8) ]
      [ { Build.device 23 .railwaySignalOrGate [18] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_15` (compliant): as branch_14, the lights dark but the gate down. -/
def branch_15Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [halted]
      [ road, farLane, fireZone (-20) 20
      , Build.rect 17 .railwayCrossing (m 20) (m (-8)) (m 25) (m 8) ]
      [ { Build.device 23 .railwaySignalOrGate [18] with
            railLights := some .dark, gate := some .down } ]

/-- The stub rule the rule-set operator `requiredBy` ranges over: a case requiring s to halt,
    holding everywhere (`holds`) or nowhere. -/
def haltMember (holds : Bool) : Rule :=
  { id := "WITNESS_HALT_REQUIRED"
    laws := ["WITNESS"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := if holds then .tt else .ff
    obligation := .tt
    cases :=
      [ { name := "halt_here", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (members : List Rule := [haltMember false]) : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant (members := [haltMember true])
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A2
