/-
  Witnesses for NRS_484B_450_1d.

  Geometry (the witness's own figures; none appears in the rule):
  - Lane 10: x 0..100 m, y 0..6 m, direction east; its north edge (y = 6) is the curb.
  - Subject s (track 1): a motor vehicle, half-extent 2.25 × 0.9 × 0.75 m, heading east, centre at
    (50, 4.5) when parked, so its body spans x 47.75..52.25, y 3.6..5.4; doors observed closed.
  - Near hydrant (region 20): 0.5 m square at x 55..55.5, y 6.5..7: about 2.96 m from s's body,
    well inside 15 ft (4.572 m).
  - Mid hydrant: x 57.5..58, y 5..5.5: 5.25 m from s's body, beyond 15 ft (4.572 m) and inside
    20 ft (6.096 m).
  - Far hydrant: x 70..70.5: 17.75 m from s's body, beyond 20 ft.
  - Parking space 30: x 47..53, y 3..6, containing s's body.
  - Intersection layouts (branch_11, branch_12): lane 10 enters intersection 50 (x 100..120);
    stop line 51 at x 98..98.5 marks lane 10's entrance; s at (95.25, 4.5), its front 0.5 m short of
    the line; hydrant at x 93..93.5, y 6.5..7, 1.1 m from s's body.
  - Instants: three observations 1 s apart (branch_9: 0.2 s apart).
  The rule-set operator `requiredBy` ranges, in every witness, over one small member rule: a road
  user in a travel region governed by a flagger's stop direction must halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy` ranges over: halt where a flagger directs stop. -/
def flaggerStopRule : Rule :=
  { id := "member_flagger_stop"
    laws := []
    binders := [ { name := "v", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [.var "v", .var "r"] [])
          (.existsDevice (.lit "human_direction") "h"
            (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
              (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
                (.atom "dev_governs" [.var "h", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "v"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_flagger"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "v"] [.param "p.halt_speed_tolerance"] } ] }

/-- The subject at `(x, 4.5)`, heading east at `speed`, doors closed. -/
def subj (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, cm 450) Build.east speed (cm 225, cm 90, cm 75))
    fun g => { g with doorsOpen := some [] }

def lane10 : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 6), (m 0, m 6)] Build.east

def laneToJunction : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 6), (m 0, m 6)] Build.east (enters := some 50)

def intersection50 : Structure := Build.rect 50 .intersection (m 100) (m (-10)) (m 120) (m 20)

def stopLine51 : Structure :=
  { Build.rect 51 .stopLine (m 98) (m 0) (cm 9850) (m 6) with
    entranceOf := [10], entranceObserved := true }

def hydrantNear : Structure := Build.rect 20 .fireHydrant (m 55) (cm 650) (cm 550) (m 7)
def hydrantMid : Structure := Build.rect 20 .fireHydrant (cm 5750) (m 5) (m 58) (cm 550)
def hydrantFar : Structure := Build.rect 20 .fireHydrant (m 70) (cm 650) (cm 7050) (m 7)
def hydrantJunction : Structure := Build.rect 20 .fireHydrant (m 93) (cm 650) (cm 9350) (m 7)

def space30 (marked : Bool) : Structure :=
  { Build.rect 30 .parkingSpace (m 47) (m 3) (m 53) (m 6) with angleMarking := some marked }

def asmId : AsmId := "asm.local_ordinance_greater_hydrant_distance"

/-- A scene of three instants with `s` parked at x = 50. -/
def parkedTrace (structures : List Structure) (devices : List Device) (others : List RoadUser := [])
    (assumptions : List (AsmId × Bool) := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (subj (m 50) Q.zero :: others) structures devices
      (assumptions := assumptions)

/-- `forbid` (violated): A vehicle s at rest at the curb, its body nearer a fire hydrant than the literal of span p1, on a lane no prohibiting sign governs, overlapping no curb zone and no parking space; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace := parkedTrace [lane10, hydrantNear] []

/-- `permit` (compliant): The same place, s moving past the hydrant faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (m (46 + 5 * (k : Int))) (Units.metresPerSecond 5)]
      [lane10, hydrantNear] []

/-- `idle` (not_applicable): s at rest at the curb, farther from every fire hydrant than the literal of span p3. -/
def idleTrace : Trace := parkedTrace [lane10, hydrantFar] []

/-- `blind` (unknown): s at rest at the curb beside a fire hydrant whose boundary is not recorded, so the distance from s's body to it is unknown. -/
def blindTrace : Trace :=
  parkedTrace [lane10, hydrantNear] []  -- the manifest masks st.region_geometry

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest at the curb nearer a hydrant than the literal of span p1 in a parallel-parking place, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving past the hydrant faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest nearer a hydrant than the literal of span p1 in a parallel-parking place, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  parkedTrace [lane10, hydrantNear] []
    [Build.user 2 [.motorVehicle] (cm 5650, cm 450) Build.east Q.zero (cm 225, cm 90, cm 75)]

/-- `branch_2` (compliant): s at rest nearer a hydrant than the literal of span p1 in a parallel-parking place, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  parkedTrace [lane10, hydrantNear]
    [{ Build.device 100 .humanDirection [10] with
       humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_3` (violated): s at rest in a parking space whose angle_marking is true, its body farther from a hydrant than the literal of span p1 and nearer than the literal of span p3, the assumption asm.local_ordinance_greater_hydrant_distance declared true; no other road user or device. -/
def branch_3Trace : Trace :=
  parkedTrace [lane10, hydrantMid, space30 true] [] (assumptions := [(asmId, true)])

/-- `branch_4` (not_applicable): The branch_3 scene with the assumption asm.local_ordinance_greater_hydrant_distance declared false. -/
def branch_4Trace : Trace :=
  parkedTrace [lane10, hydrantMid, space30 true] [] (assumptions := [(asmId, false)])

/-- `branch_5` (not_applicable): the forbid scene with an unconditional no_parking sign governing the lane s occupies: parallel parking is not permitted there. -/
def branch_5Trace : Trace :=
  parkedTrace [lane10, hydrantNear]
    [{ Build.sign 101 .regulatorySign [10] with code := some .noParking, conditions := some {} }]

/-- `branch_6` (not_applicable): the forbid scene with s's body overlapping a fire-lane curb zone. -/
def branch_6Trace : Trace :=
  parkedTrace
    [lane10, hydrantNear,
     { Build.rect 40 .curbZone (m 45) (m 5) (m 60) (m 6) with curbKind := some .fireLane }] []

/-- `branch_7` (violated): the branch_3 scene with the space's angle marking false and an unconditional angle_parking sign governing the space; the assumption declared true. -/
def branch_7Trace : Trace :=
  parkedTrace [lane10, hydrantMid, space30 false]
    [{ Build.sign 102 .regulatorySign [] with
       code := some .angleParking, conditions := some {}, governsParkingSpace := some [30] }]
    (assumptions := [(asmId, true)])

/-- `branch_8` (not_applicable): s at rest within 15 ft of a hydrant in an angle-marked space, the assumption declared false: neither parallel parking (p2) nor the ordinance branch (p5) holds. -/
def branch_8Trace : Trace :=
  parkedTrace [lane10, hydrantNear, space30 true] [] (assumptions := [(asmId, false)])

/-- `branch_9` (compliant): the forbid scene with a vehicle closing on s from behind in its lane, its centre reaching s's within p.conflict_horizon. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [ subj (m 50) Q.zero
      , Build.user 2 [.motorVehicle] (m (38 + (k : Int)), cm 450) Build.east
          (Units.metresPerSecond 5) (cm 225, cm 90, cm 75) ]
      [lane10, hydrantNear] []

/-- `branch_10` (compliant): the forbid scene with a flagger directing stop on s's lane: a member rule requires the halt (requiredBy). -/
def branch_10Trace : Trace :=
  parkedTrace [lane10, hydrantNear]
    [{ Build.device 103 .humanDirection [10] with
       humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_11` (compliant): s halted at the stop line of its lane under a stop sign, within 15 ft of a hydrant. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (cm 9525) Q.zero]
      [laneToJunction, intersection50, stopLine51, hydrantJunction]
      [Build.sign 104 .stopSign [10]]

/-- `branch_12` (compliant): the branch_11 scene with a signal head showing circular red in place of the stop sign. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (cm 9525) Q.zero]
      [laneToJunction, intersection50, stopLine51, hydrantJunction]
      [Build.signal 105 [10] [.circularRed]]

/-- `branch_13` (compliant): the forbid scene with a railway signal, lights flashing and gate up, governing s's lane. -/
def branch_13Trace : Trace :=
  parkedTrace [lane10, hydrantNear]
    [{ Build.device 106 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_14` (compliant): the forbid scene with a railway gate down, lights dark, governing s's lane. -/
def branch_14Trace : Trace :=
  parkedTrace [lane10, hydrantNear]
    [{ Build.device 106 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerStopRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1d
