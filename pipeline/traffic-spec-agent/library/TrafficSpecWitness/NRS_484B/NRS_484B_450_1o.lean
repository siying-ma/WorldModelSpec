/-
  Witnesses for NRS_484B_450_1o.

  Geometry (the witness's own figures, none of them in the rule): an eastbound lane 10, x ∈ [-60, 0],
  y ∈ [-2, 2]. Car s (track 1) is a motor vehicle of half-extents 2.25 × 0.9 × 0.75 m, heading east,
  normally at rest at (-20, 0) (speed 0, well under p.halt_speed_tolerance = 0.1 m/s). A regulatory
  sign (device 100) governs lane 10 with the code the scene names and an unconditional legend
  (`conditions := some {}`) unless stated. Device scenes add an intersection 20, x ∈ [0, 20],
  y ∈ [-10, 10], which lane 10 enters, and a pavement stop line 30, x ∈ [-0.5, 0], across the lane,
  marking lane 10's entrance; s then halts at (-4, 0), its front 1.25 m short of the line (within
  p.stop_point_tolerance = 5 m). Curb zones lie along the lane's right edge, y ∈ [-2.5, -1.5], with s
  at y = -1 overlapping them. A second car (track 2) appears only in the conflict scenes: closing
  from behind at 10 m/s (closest approach within 2.5 s, centre distance 0 < 2.5 m), or standing
  2.5 m ahead of s's body (≤ p.queue_standstill_gap = 4 m). The dwell scene samples every 60 s over
  1260 s, past p.commercial_loading_dwell_time = 1200 s; other scenes last 2 to 30 s.

  The rule reads `requiredBy .halt`: every witness ranges it over one small rule, `flaggerMember`
  (a flagger's stop direction on a travel region s overlaps requires s to halt), decided false
  wherever no flagger is present.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1o
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1o

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The rule-set member: a flagger directing stop on a travel region s overlaps requires a halt. -/
def flaggerMember : Rule :=
  { id := "WIT_flagger_stop"
    laws := ["WIT-flagger-stop"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def half : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- Car s at (x, y) heading east at `speed`, with the doors listed open. -/
def carS (x : Q) (y : Q) (speed : Q) (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, y) Build.east speed half)
    (fun g => { g with doorsOpen := some doors })

/-- The other car, track 2. -/
def carO (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 2 [.motorVehicle] (x, m 0) Build.east speed half)
    (fun g => { g with doorsOpen := some [] })

def laneL (enters : Option RegionId := none) : Structure :=
  Build.lane 10 [(m (-60), m (-2)), (m 0, m (-2)), (m 0, m 2), (m (-60), m 2)] Build.east
    (enters := enters)

def intersectionX : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 10)

def stopLine : Structure :=
  { Build.rect 30 .stopLine (cm (-50)) (m (-2)) (m 0) (m 2) with
    entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def curbZone (k : CurbZoneKind) : Structure :=
  { Build.rect 40 .curbZone (m (-30)) (cm (-250)) (m (-10)) (cm (-150)) with curbKind := some k }

/-- A regulatory sign governing lane 10. -/
def regSign (c : SignCode) (cond : Conditions := {}) : Device :=
  { Build.sign 100 .regulatorySign [10] with code := some c, conditions := some cond }

def humanDir (role : HumanRole) : Device :=
  { Build.device 300 .humanDirection [10] with humanRole := some role, humanIndication := some .stop }

def rail (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 500 .railwaySignalOrGate [10] with
    railLights := some lights, gate := some gate, bell := some true }

def zero : Q := Q.zero

/-- A scene sequence of `n` instants `dt` apart with s and the others fixed. -/
def still (n : Nat) (dt : Q) (users : List RoadUser) (structures : List Structure)
    (devices : List Device) (env : Env := {}) : Trace :=
  Build.trace n 0 dt fun _k t => Build.scene t (some 1) users structures devices (env := env)

/-- `forbid` (violated): Car s stands at rest with its doors closed in a lane governed by a no_stopping sign with empty conditions; no other road user, officer or other device; no rule requires it to halt. -/
def forbidTrace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL] [regSign .noStopping]

/-- `permit` (compliant): Car s stands at rest for 30 s with its curb door open in a lane governed by a no_parking sign with empty conditions (passengers alighting). -/
def permitTrace : Trace :=
  still 31 (Units.seconds 1) [carS (m (-20)) (m 0) zero [.curb]] [laneL] [regSign .noParking]

/-- `idle` (not_applicable): Car s stands at rest where no regulatory sign of those codes governs its region and it overlaps no no_stopping or no_parking curb zone. -/
def idleTrace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL] []

/-- `blind` (unknown): Car s stands at rest near a no_stopping sign whose governed regions are not recorded; s overlaps no curb zone. -/
def blindTrace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [{ regSign .noStopping with governs := [], governsObserved := false }]

/-- `branch_1` (violated): Car s stands at rest with a door open in a lane governed by a no_parking sign and has been at rest throughout the last p.commercial_loading_dwell_time. -/
def branch_1Trace : Trace :=
  still 22 (Units.seconds 60) [carS (m (-20)) (m 0) zero [.curb]] [laneL] [regSign .noParking]

/-- `branch_2` (compliant): Car s stands at rest with a door open in a lane governed by a no_standing sign (receiving passengers). -/
def branch_2Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero [.curb]] [laneL] [regSign .noStanding]

/-- `branch_3` (not_applicable): Car s stands at rest in a lane governed by a no_parking sign whose time-window conditions do not hold at the observation's civil time. -/
def branch_3Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [regSign .noParking { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 540 }] }]
    (env := { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 720 } })

/-- `purpose_standing_or_parking_halt` (violated): Car s comes to rest with its doors closed in a lane governed by a no_stopping sign with empty conditions; no other road user, officer or other device. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-30)) (m 0) zero] [laneL] [regSign .noStopping]

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps along the lane at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [carS (m (-30 + (k : Int))) (m 0) (Units.metresPerSecond 1)] [laneL] [regSign .noStopping]

/-- `branch_4` (violated): s at rest, doors closed, under a no_standing sign: standing. -/
def branch_4Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL] [regSign .noStanding]

/-- `branch_5` (violated): s at rest overlapping a no_stopping curb zone; no sign. -/
def branch_5Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m (-1)) zero] [laneL, curbZone .noStopping] []

/-- `branch_6` (violated): s at rest, doors closed, overlapping a no_parking curb zone; no sign. -/
def branch_6Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m (-1)) zero] [laneL, curbZone .noParking] []

/-- `branch_7` (compliant): under a no_stopping sign, a police officer directs stop on s's lane. -/
def branch_7Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [regSign .noStopping, humanDir .policeOfficer]

/-- `branch_8` (compliant): under a no_stopping sign, a flagger directs stop on s's lane: a rule of the set requires s to halt. -/
def branch_8Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [regSign .noStopping, humanDir .flagger]

/-- `branch_9` (compliant): under a no_stopping sign, s halts at the stop line of its approach, which a stop sign governs. -/
def branch_9Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-4)) (m 0) zero] [laneL (some 20), intersectionX, stopLine]
    [regSign .noStopping, Build.sign 600 .stopSign [10]]

/-- `branch_10` (compliant): as branch_9, the approach governed by a signal showing circular red. -/
def branch_10Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-4)) (m 0) zero] [laneL (some 20), intersectionX, stopLine]
    [regSign .noStopping, Build.signal 400 [10] [.circularRed]]

/-- `branch_11` (compliant): under a no_stopping sign, a railway signal governing s's lane flashes, gate up. -/
def branch_11Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [regSign .noStopping, rail .flashing .up]

/-- `branch_12` (compliant): under a no_stopping sign, a railway gate governing s's lane is down, lights dark. -/
def branch_12Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero] [laneL]
    [regSign .noStopping, rail .dark .down]

/-- `branch_13` (compliant): under a no_stopping sign, s halts as a car closes on it from behind at 10 m/s. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [carS (m (-20)) (m 0) zero, carO (m (-45 + 5 * (k : Int))) (Units.metresPerSecond 10)]
      [laneL] [regSign .noStopping]

/-- `branch_14` (compliant): under a no_stopping sign, s is held in place by a car standing 2.5 m ahead of it. -/
def branch_14Trace : Trace :=
  still 3 (Units.seconds 1) [carS (m (-20)) (m 0) zero, carO (m (-13)) zero] [laneL]
    [regSign .noStopping]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1o"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary
    setMembers := [flaggerMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 30000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["dev.governs"]
  , witness "branch_1" branch_1Trace .violated 1260000
  , witness "branch_2" branch_2Trace .compliant 2000
  , witness "branch_3" branch_3Trace .notApplicable 2000
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated 2000
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant 2000
  , witness "branch_4" branch_4Trace .violated 2000
  , witness "branch_5" branch_5Trace .violated 2000
  , witness "branch_6" branch_6Trace .violated 2000
  , witness "branch_7" branch_7Trace .compliant 2000
  , witness "branch_8" branch_8Trace .compliant 2000
  , witness "branch_9" branch_9Trace .compliant 2000
  , witness "branch_10" branch_10Trace .compliant 2000
  , witness "branch_11" branch_11Trace .compliant 2000
  , witness "branch_12" branch_12Trace .compliant 2000
  , witness "branch_13" branch_13Trace .compliant 1000
  , witness "branch_14" branch_14Trace .compliant 2000 ]

end TrafficSpecWitness.NRS_484B_450_1o
