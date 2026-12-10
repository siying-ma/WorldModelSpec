/-
  Witnesses for NRS_484B_450_1o.

  Geometry (the witness's own figures, nowhere in the rule): a one-way eastbound lane 10, x 0…60 m,
  y 0…4 m, entering intersection 20 (x 60…80 m); lane 11 beside it (y 4…8 m) where a scene needs a
  region `s` does not occupy. A stop line 30 (x 50…51 m) and a crosswalk 31 (x 54…58 m) are
  recorded as marking lane 10's entrance. A curb zone 40 runs along the lane's south edge
  (y −1…1.2 m), overlapping the body of `s`. `s` (track 1) is a motor vehicle 5 m long and 2 m
  wide, centred on y = 2 m, heading east; at rest at x = 30 m unless stated. Signs: 100 a
  regulatory sign, 200 a human direction, 300 a stop sign, 400 a signal head. Scenes are three
  observations 1 s apart unless stated. Every witness names, as its rule-set members, one small
  rule requiring a halt at a flagger's direction to stop (so `requiredBy` is decided).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1o
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1o

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- Lane 10, entering intersection 20 (or recorded as entering none). -/
def lane1 (enters : Bool := true) : Structure :=
  if enters then Build.lane 10 (box (m 0) (m 0) (m 60) (m 4)) Build.east (enters := some 20)
  else Build.lane 10 (box (m 0) (m 0) (m 60) (m 4)) Build.east (entersNone := true)
def lane2 : Structure := Build.lane 11 (box (m 0) (m 4) (m 60) (m 8)) Build.east
def inter : Structure := Build.rect 20 .intersection (m 60) (m (-10)) (m 80) (m 14)
def stopLine (marks : List RegionId := [10]) : Structure :=
  { Build.rect 30 .stopLine (m 50) (m 0) (m 51) (m 4) with
    entranceOf := marks, entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 31 .crosswalk (m 54) (m 0) (m 58) (m 4) with
    entranceOf := [10], entranceObserved := true, marked := some true }
def curb (k : CurbZoneKind) (x0 x1 : Q := m 0) : Structure :=
  { Build.rect 40 .curbZone x0 (m (-1)) (if x1 == m 0 then m 60 else x1) (cm 120) with curbKind := some k }

def road : List Structure := [lane1, inter]

/-- `s`: a motor vehicle centred at x, y = 2 m, heading east. -/
def car (x : Q) (speed : Q := Q.zero) (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 2) Build.east speed (cm 250, m 1, cm 75))
    fun g => { g with doorsOpen := some doors }

/-- Another road user, heading east. -/
def other (cls : List RoadUserClass) (x y : Q) (speed : Q := Q.zero) : RoadUser :=
  Build.user 2 cls (x, y) Build.east speed (cm 250, m 1, cm 75)

def regSign (code : SignCode) (governs : List RegionId := [10]) (conds : Conditions := {}) : Device :=
  { Build.sign 100 .regulatorySign governs with code := some code, conditions := some conds }
def human (role : HumanRole) (ind : HumanIndication) (governs : List RegionId := [10]) : Device :=
  { Build.sign 200 .humanDirection governs with humanRole := some role, humanIndication := some ind }
def stopSign : Device := Build.sign 300 .stopSign [10]
def signal (shows : List SignalIndication) : Device := Build.signal 400 [10] shows

/-- Three observations 1 s apart of one still scene. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (env : Env := {}) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs (env := env)

/-- `s` driving east at 10 m/s from x = 10 m. -/
def moving (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (10 + 10 * (k : Int))) (Units.metresPerSecond 10)] structs devs

/-- The rule-set member: a halt required at a flagger's direction to stop governing a region `s` occupies. -/
def flaggerStop : Rule :=
  { id := "W_flagger_stop"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
          (.existsDevice (.lit "human_direction") "h"
            (.and (.atom "dev_governs" [.var "h", .var "r"] [])
              (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
                (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases := [{ name := "flagger_stop", kind := .requires .halt,
                shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") }] }

/-- `forbid` (violated): s, a vehicle, at rest with no door open, its footprint on a lane governed by a regulatory sign of code no_stopping with empty conditions; no other road user in the scene, no human direction, no stop sign or signal head. -/
def forbidTrace : Trace := still [car (m 30)] road [regSign .noStopping]

/-- `permit` (compliant): The same lane and sign; s moving above p.halt_speed_tolerance. -/
def permitTrace : Trace := moving road [regSign .noStopping]

/-- `idle` (not_applicable): s at rest on a lane governed by no regulatory sign of a prohibiting code and overlapping no no_stopping or no_parking curb zone. -/
def idleTrace : Trace := still [car (m 30)] road [regSign .parkingPermitted]

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s at rest overlapping a curb zone of kind no_parking, a curb-side door open, the halt begun a short while ago (well within p.commercial_loading_dwell_time). -/
def branch_1Trace : Trace := still [car (m 30) (doors := [.curb])] (road ++ [curb .noParking]) []

/-- `branch_2` (compliant): As forbid, but another vehicle at rest lies directly in s's path ahead with a body gap below p.queue_standstill_gap. -/
def branch_2Trace : Trace :=
  still [car (m 30), other [.motorVehicle] (m 37) (m 2)] road [regSign .noStopping]

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, at rest with every door closed on a lane governed by a regulatory sign of code no_stopping with empty conditions; no other road user, no human direction, no stop sign or signal head. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same lane and sign; s drives through above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (20 + 10 * (k : Int))) (Units.metresPerSecond 10)] road [regSign .noStopping]

/-- `purpose_device_instruction_on` (violated): s at rest with every door closed on a lane governed by a regulatory sign of code no_stopping with empty conditions; no other road user. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same lane and halt, but the lane is governed by no regulatory sign and overlaps no curb zone. -/
def purpose_device_instruction_offTrace : Trace := still [car (m 30)] road []

-- branch_3 (violated): a no_standing sign; s at rest, every door closed.
def branch_3Trace : Trace := still [car (m 30)] road [regSign .noStanding]
-- branch_4 (compliant): a no_standing sign; s at rest with a curb-side door open (receiving passengers).
def branch_4Trace : Trace := still [car (m 30) (doors := [.curb])] road [regSign .noStanding]
-- branch_5 (violated): a no_parking sign; s at rest with a door open, the halt lasting 2000 s (beyond the dwell).
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1000) fun _k t =>
    Build.scene t (some 1) [car (m 30) (doors := [.curb])] road [regSign .noParking]
-- branch_6 (violated): a no_parking sign; s at rest, every door closed, a short halt.
def branch_6Trace : Trace := still [car (m 30)] road [regSign .noParking]
-- branch_7 (not_applicable): a no_stopping sign for weekdays 07:00–09:00; it is Saturday 10:00.
def branch_7Trace : Trace :=
  still [car (m 30)] road
    [regSign .noStopping (conds := { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 540 }] })]
    (env := { civilTime := some { year := 2026, month := 12, day := 12, weekday := 5, minuteOfDay := 600 } })
-- branch_8 (not_applicable): the no_stopping sign governs lane 11, which s does not occupy.
def branch_8Trace : Trace := still [car (m 30)] (road ++ [lane2]) [regSign .noStopping [11]]
-- branch_9 (violated): s at rest with a door open on a no_stopping curb zone.
def branch_9Trace : Trace := still [car (m 30) (doors := [.curb])] (road ++ [curb .noStopping]) []
-- branch_10 (not_applicable): a no_stopping curb zone at x 0…20 m, which s's body (x 27.5…32.5 m) does not overlap.
def branch_10Trace : Trace := still [car (m 30)] (road ++ [curb .noStopping (m 0) (m 20)]) []
-- branch_11 (compliant): as forbid, a car closing on s from behind at 6 m/s (centres 12, 9, 6 m apart, 0.5 s apart), so the centres meet within the horizon.
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [car (m 30), other [.motorVehicle] (m (18 + 3 * (k : Int))) (m 2) (Units.metresPerSecond 6)]
      road [regSign .noStopping]
-- branch_12 (violated): as branch_11, but the car passes in the next lane, 4 m to the side (closest approach 4 m).
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [car (m 30), other [.motorVehicle] (m (18 + 3 * (k : Int))) (m 6) (Units.metresPerSecond 6)]
      (road ++ [lane2]) [regSign .noStopping]
-- branch_13 (violated): as forbid, a car at rest in s's path ahead with a 10 m body gap.
def branch_13Trace : Trace :=
  still [car (m 30), other [.motorVehicle] (m 45) (m 2)] road [regSign .noStopping]
-- branch_14 (violated): as branch_2, but the object ahead carries no road-user class of traffic.
def branch_14Trace : Trace :=
  still [car (m 30), other [] (m 37) (m 2)] road [regSign .noStopping]
-- branch_15 (compliant): a flagger directs stop on lane 10 (the halt the library's member requires).
def branch_15Trace : Trace := still [car (m 30)] road [regSign .noStopping, human .flagger .stop]
-- branch_16 (compliant): a police officer directs stop on lane 10.
def branch_16Trace : Trace := still [car (m 30)] road [regSign .noStopping, human .policeOfficer .stop]
-- branch_17 (violated): a police officer directs proceed on lane 10.
def branch_17Trace : Trace := still [car (m 30)] road [regSign .noStopping, human .policeOfficer .proceed]
-- branch_18 (violated): a school crossing guard (no police officer) directs stop on lane 10.
def branch_18Trace : Trace := still [car (m 30)] road [regSign .noStopping, human .schoolCrossingGuard .stop]
-- branch_19 (violated): a police officer directs stop on lane 11, which s does not occupy.
def branch_19Trace : Trace :=
  still [car (m 30)] (road ++ [lane2]) [regSign .noStopping, human .policeOfficer .stop [11]]
-- branch_20 (compliant): a stop sign governs lane 10; s halted 1 m short of the stop line marking its entrance, 11 m from the intersection.
def branch_20Trace : Trace := still [car (cm 4650)] (road ++ [stopLine]) [regSign .noStopping, stopSign]
-- branch_21 (violated): as branch_20, but the stop line is recorded as marking lane 11's entrance only.
def branch_21Trace : Trace :=
  still [car (cm 4650)] (road ++ [lane2, stopLine [11]]) [regSign .noStopping, stopSign]
-- branch_22 (violated): as branch_20, but s halted 27.5 m short of the stop line.
def branch_22Trace : Trace := still [car (m 21)] (road ++ [stopLine]) [regSign .noStopping, stopSign]
-- branch_23 (compliant): a signal head on lane 10 shows circular red; s halted 1 m short of the crosswalk marking its entrance, 7 m from the intersection.
def branch_23Trace : Trace :=
  still [car (cm 5050)] (road ++ [crosswalk]) [regSign .noStopping, signal [.circularRed]]
-- branch_24 (violated): as branch_23, the head showing circular green.
def branch_24Trace : Trace :=
  still [car (cm 5050)] (road ++ [crosswalk]) [regSign .noStopping, signal [.circularGreen]]
-- branch_25 (compliant): a stop sign on lane 10, no line or crosswalk; s halted 2 m short of the intersection.
def branch_25Trace : Trace := still [car (cm 5550)] road [regSign .noStopping, stopSign]
-- branch_26 (violated): a stop sign on lane 10; s halted with its front 2.5 m into the intersection.
def branch_26Trace : Trace := still [car (m 60)] road [regSign .noStopping, stopSign]
-- branch_27 (violated): as branch_25, but lane 10 is recorded as entering no intersection.
def branch_27Trace : Trace :=
  still [car (cm 5550)] [lane1 (enters := false), inter] [regSign .noStopping, stopSign]
-- branch_28 (violated): s at rest, every door closed, on a no_parking curb zone.
def branch_28Trace : Trace := still [car (m 30)] (road ++ [curb .noParking]) []
-- branch_29 (compliant): a no_parking sign; s drives through.
def branch_29Trace : Trace := moving road [regSign .noParking]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1o"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .compliant
  , witness "branch_16" branch_16Trace .compliant
  , witness "branch_17" branch_17Trace .violated
  , witness "branch_18" branch_18Trace .violated
  , witness "branch_19" branch_19Trace .violated
  , witness "branch_20" branch_20Trace .compliant
  , witness "branch_21" branch_21Trace .violated
  , witness "branch_22" branch_22Trace .violated
  , witness "branch_23" branch_23Trace .compliant
  , witness "branch_24" branch_24Trace .violated
  , witness "branch_25" branch_25Trace .compliant
  , witness "branch_26" branch_26Trace .violated
  , witness "branch_27" branch_27Trace .violated
  , witness "branch_28" branch_28Trace .violated
  , witness "branch_29" branch_29Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1o
