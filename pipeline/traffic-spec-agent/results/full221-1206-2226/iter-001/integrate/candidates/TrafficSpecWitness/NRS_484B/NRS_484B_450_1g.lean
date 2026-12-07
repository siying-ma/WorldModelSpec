/-
  Witnesses for NRS_484B_450_1g.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - lane 10: x ∈ [-100, 0], y ∈ [0, 4], direction east, entering intersection 20;
  - intersection 20: x ∈ [0, 20], y ∈ [-10, 10];
  - stop line 30: x ∈ [-1.3, -1.0], y ∈ [0, 4], recorded as marking lane 10's entrance;
  - signal head 40 at (1, -1), roadside, governing lane 10 (branch_9: the intersection only);
  - s (track 1): a motor vehicle 5 m long, 2 m wide, centred at y = 2, heading east.
    At rest near the head: centre x = -9.8, front -7.3 — 8.3 m from the head along the lane
    (30 ft = 9.144 m) and 6.0 m from the stop line (p.stop_point_tolerance 5 m).
    At rest far: centre x = -22.5, front -20, 21 m from the head.
    At the stop line: centre x = -4.3, front -1.8, 0.5 m from the line.
  - three observations one second apart (branch_6: 0.2 s apart).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1g
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1g

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10
def xId : RegionId := 20
def lineId : RegionId := 30

def lane : Structure :=
  Build.lane laneId [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
    (enters := some xId)

def junction : Structure := Build.rect xId .intersection (m 0) (m (-10)) (m 20) (m 10)

def stopLine : Structure :=
  { Build.rect lineId .stopLine (cm (-130)) (m 0) (cm (-100)) (m 4) with
    entranceOf := [laneId], entranceObserved := true, markedBy := some .pavement }

def structures : List Structure := [lane, junction, stopLine]

/-- The roadside head. -/
def head (shows : List SignalIndication) (governs : List RegionId := [laneId])
    (pos : Vec := (m 1, m (-1))) (mounting : SignalMounting := .roadside) : Device :=
  { Build.signal 40 governs shows with position := some pos, mounting := some mounting }

def green : Device := head [.circularGreen]

def halfExt : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s at a centre x (cm), at the given speed heading east. -/
def subj (xcm : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 2) Build.east speed halfExt

def nearX : Int := -980
def farX : Int := -2250
def lineX : Int := -430

def scene1 (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices

/-- A static scene repeated three times, one second apart. -/
def still (users : List RoadUser) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scene1 t users devices

/-- The member the rule-set operator ranges over in these witnesses: a flagger's stop direction
    governing a travel region the road user occupies requires it to halt. -/
def memberFlagger : Rule :=
  { id := "member_flagger_halt"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
                    (.atom "dev_governs" [.var "d", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- `forbid` (violated): A vehicle s at rest at the curb of a lane that a roadside-mounted signal head showing circular_green governs, the head ahead of s along the lane's direction and s's front nearer it than the literal of span p1, s not at the lane's stopping place; no other road user or police direction. -/
def forbidTrace : Trace := still [subj nearX Q.zero] [green]

/-- `permit` (compliant): The same lane and head, s driving toward the head faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scene1 t [subj (nearX + 100 * (k : Int)) (Units.metresPerSecond 1)] [green]

/-- `idle` (not_applicable): s at rest in the same lane with its front farther from the head than the literal of span p1. -/
def idleTrace : Trace := still [subj farX Q.zero] [green]

/-- `blind` (unknown): s at rest in a lane a roadside head governs, the head's position not recorded. -/
def blindTrace : Trace := still [subj nearX Q.zero] [green]

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest on the approach near the head, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest on the approach near the head, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  still [subj nearX Q.zero,
         Build.user 2 [.motorVehicle] (cm (-280), m 2) Build.east Q.zero halfExt] [green]

/-- `branch_2` (compliant): s at rest on the approach, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  still [subj nearX Q.zero]
    [green, { Build.device 60 .humanDirection [laneId] with
              humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_3` (compliant): The head shows circular_red and s is at rest at the stop line recorded as marking its lane's entrance into the intersection, within p.stop_point_tolerance of it. -/
def branch_3Trace : Trace := still [subj lineX Q.zero] [head [.circularRed]]

/-- `branch_4` (not_applicable): The forbid scene with the head mounted overhead. -/
def branch_4Trace : Trace :=
  still [subj nearX Q.zero] [head [.circularGreen] (mounting := .overhead)]

/-- `branch_5` (compliant): the forbid scene with a flagger's stop direction governing s's lane:
    a rule of the set requires s to halt (in compliance with law). -/
def branch_5Trace : Trace :=
  still [subj nearX Q.zero]
    [green, { Build.device 61 .humanDirection [laneId] with
              humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_6` (compliant): the forbid scene with a vehicle closing on s from behind at 10 m/s,
    its centre reaching s's within p.conflict_horizon. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    scene1 t [subj nearX Q.zero,
              Build.user 2 [.motorVehicle] (cm (-2480 + 200 * (k : Int)), m 2) Build.east
                (Units.metresPerSecond 10) halfExt] [green]

/-- `branch_7` (compliant): the forbid scene with a railway signal's lights flashing, its gate up, governing s's lane. -/
def branch_7Trace : Trace :=
  still [subj nearX Q.zero]
    [green, { Build.device 70 .railwaySignalOrGate [laneId] with
              railLights := some .flashing, gate := some .up }]

/-- `branch_11` (compliant): the forbid scene with a railway gate down, its lights dark, governing s's lane. -/
def branch_11Trace : Trace :=
  still [subj nearX Q.zero]
    [green, { Build.device 70 .railwaySignalOrGate [laneId] with
              railLights := some .dark, gate := some .down }]

/-- `branch_8` (compliant): s at rest at the stop line, a stop sign governing its lane, the head green. -/
def branch_8Trace : Trace :=
  still [subj lineX Q.zero] [green, Build.sign 50 .stopSign [laneId]]

/-- `branch_9` (violated): the forbid scene with the head governing the intersection the lane enters, not the lane. -/
def branch_9Trace : Trace :=
  still [subj nearX Q.zero] [head [.circularGreen] (governs := [xId])]

/-- `branch_10` (not_applicable): s at rest past a roadside head governing its lane, the head behind it. -/
def branch_10Trace : Trace :=
  still [subj nearX Q.zero] [head [.circularGreen] (pos := (m (-15), m (-1)))]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1g"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberFlagger] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.position"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1g
