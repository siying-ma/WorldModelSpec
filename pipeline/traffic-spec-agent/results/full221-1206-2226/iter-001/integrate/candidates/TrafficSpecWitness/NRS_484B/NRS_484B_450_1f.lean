/-
  Witnesses for NRS_484B_450_1f.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - lane 10: x ∈ [-100, 30], y ∈ [0, 4], designated direction east, entering intersection 30;
  - stop line 12: x ∈ [22, 22.5] across the lane, recorded as marking the entrance of lane 10;
  - crosswalk 11 (marked): x ∈ [24, 28] across the lane, also recorded as marking lane 10;
  - intersection 30: x ∈ [30, 50], y ∈ [-10, 14].
  - s (track 1): a motor vehicle, half-length 2.5 m, half-width 1 m, heading east on y = 2.
    Halted at x = 19 its front is at 21.5: 0.5 m short of the stop line and 2.5 m from the crosswalk,
    well inside 20 ft (6.096 m). At x = -20 (idle) its front is 41.5 m from the crosswalk.
  - Every scene carries `member`, a small rule requiring a halt where a flagger directs stop over a
    lane the road user occupies, so `requiredBy` is decided (false except in branch_5).
  Instants: 0, 1, 2 s (two instants where a road user closes on s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1f
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1f

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `requiredBy` ranges over: a halt required where a flagger's stop direction
    governs a travel region the road user occupies. -/
def member : Rule :=
  { id := "W_member_flagger_stop"
    laws := ["W-member"]
    binders := [ { name := "u", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [.var "u", .var "r"] [])
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
                    (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "u"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_flagger"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "u"] [.param "p.halt_speed_tolerance"] } ] }

def laneL : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 30, m 0), (m 30, m 4), (m (-100), m 4)] Build.east
    (enters := some 30)
def stopLine : Structure :=
  { Build.rect 12 .stopLine (m 22) (m 0) (cm 2250) (m 4) with
      markedBy := some .pavement, entranceOf := [10], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 11 .crosswalk (m 24) (m 0) (m 28) (m 4) with
      marked := some true, entranceOf := [10], entranceObserved := true }
def intersection : Structure := Build.rect 30 .intersection (m 30) (m (-10)) (m 50) (m 14)

def world : List Structure := [laneL, stopLine, crosswalk, intersection]

def body : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s at x with speed v (m/s), heading east, doors closed. -/
def subjectAt (x : Q) (v : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 2) Build.east v body)
    (fun g => { g with doorsOpen := some [] })

def otherAt (x : Q) (v : Q) : RoadUser :=
  Build.withSignals (Build.user 2 [.motorVehicle] (x, m 2) Build.east v body)
    (fun g => { g with doorsOpen := some [] })

def halted : RoadUser := subjectAt (m 19) (m 0)

def sceneWith (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users world devices

/-- `forbid` (violated): A vehicle s at rest at the curb, its body nearer a marked crosswalk than the literal of span p1 and off it; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneWith t [halted] []

/-- `permit` (compliant): The same place, s moving toward the crosswalk faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (m (17 + (k : Int))) (m 1)] []

/-- `idle` (not_applicable): s at rest mid-block, farther from every crosswalk than the literal of span p1. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneWith t [subjectAt (m (-20)) (m 0)] []

/-- `blind` (unknown): s at rest near a crosswalk whose boundary is not recorded, so the distance from s's body to it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest near the crosswalk, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest near the crosswalk, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [subjectAt (m 17) (m 0), otherAt (m 23) (m 0)] []

/-- `branch_2` (compliant): s at rest near the crosswalk, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted]
      [ { Build.device 40 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (compliant): s at rest at the stop line recorded as marking the entrance of its lane into an intersection, a stop sign governing that lane, its body within p.stop_point_tolerance of the line, off the crosswalk beyond it and nearer that crosswalk than the literal of span p1. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [Build.sign 41 .stopSign [10]]

/-- `branch_4` (compliant): s at rest near the crosswalk while a vehicle behind it in the same lane
    closes on it at 6 m/s, its centre reaching s's within the conflict horizon. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneWith t [halted, otherAt (m (7 + 6 * (k : Int))) (m 6)] []

/-- `branch_5` (compliant): s at rest near the crosswalk where a flagger's stop direction governs its
    lane, so the member rule requires it to halt (in compliance with law). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted]
      [ { Build.device 43 .humanDirection [10] with
            humanRole := some .flagger, humanIndication := some .stop } ]

/-- `branch_6` (compliant): s at rest at the stop line while a signal head governing its lane shows
    circular red. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [Build.signal 44 [10] [.circularRed]]

/-- `branch_7` (compliant): s at rest near the crosswalk while a railway signal governing its lane
    flashes, its gate up. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted]
      [ { Build.device 45 .railwaySignalOrGate [10] with
            railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (compliant): s at rest near the crosswalk while a railway gate governing its lane is
    down, its lights dark. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted]
      [ { Build.device 46 .railwaySignalOrGate [10] with
            railLights := some .dark, gate := some .down } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1f"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [member] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1f
