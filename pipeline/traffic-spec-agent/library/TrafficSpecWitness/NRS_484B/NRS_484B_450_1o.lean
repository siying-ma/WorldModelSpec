/-
  Witnesses for NRS_484B_450_1o.

  Geometry (the witness's own figures, none of them in the rule):
  - lane 10: x 0..100 m, y -2..2 m, direction east; it enters no intersection, or, in the device
    scenes (branch_8..10), intersection 20 (x 100..120, y -10..10).
  - curb zone 11 (branch_3): x 40..60, y -2..-0.5, kind no_parking.
  - stop line 21 (x 98..98.5) and crosswalk 22 (x 96..99), each recorded as marking lane 10's entrance.
  - s (track 1): a motor vehicle, half extents 2.5 × 1 × 0.75 m, heading east at (50, 0) unless
    stated; at rest (0 m/s) with every door closed unless stated. Footprint overlaps lane 10 (and the
    curb zone where built).
  - other road user (track 2): a motor vehicle of the same size.
  - devices: regulatory signs 30 (no_parking), 31 (no_stopping), 32 (no_standing), yield sign 33,
    police officer 34 (stop), stop sign 35, signal head 36 (circular_red), all governing lane 10.
  Three observations 1 s apart (100 ms apart in branch_5).
  e2 (required_by halt) ranges over one small member rule written here: a yield sign governing a
  travel region its subject occupies requires a halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1o
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1o

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)

/-- s at `x` on the lane's axis, heading east at `speed`, with the doors `doors` open. -/
def subj (x speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, Q.zero) Build.east speed carExtent)
    fun g => { g with doorsOpen := some doors }

def laneBoundary : List Vec := [(m 0, m (-2)), (m 100, m (-2)), (m 100, m 2), (m 0, m 2)]

/-- Lane 10, entering no intersection. -/
def laneFree : Structure := Build.lane 10 laneBoundary Build.east (entersNone := true)
/-- Lane 10, an approach to intersection 20. -/
def laneApproach : Structure := Build.lane 10 laneBoundary Build.east (enters := some 20)

def curbNoParking : Structure :=
  { Build.rect 11 .curbZone (m 40) (m (-2)) (m 60) (cm (-50)) with curbKind := some .noParking }
def intersection : Structure := Build.rect 20 .intersection (m 100) (m (-10)) (m 120) (m 10)
def stopLine : Structure :=
  { Build.rect 21 .stopLine (m 98) (m (-2)) (cm 9850) (m 2) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 22 .crosswalk (m 96) (m (-2)) (m 99) (m 2) with
      entranceOf := [10], entranceObserved := true, marked := some true }

def regSign (id : DeviceId) (code : SignCode) (conds : Conditions := {}) : Device :=
  { Build.sign id .regulatorySign [10] with code := some code, conditions := some conds }

def noParkingSign : Device := regSign 30 .noParking
def noStoppingSign : Device := regSign 31 .noStopping
def noStandingSign : Device := regSign 32 .noStanding
def yieldSign : Device := Build.sign 33 .yieldSign [10]
def officer : Device :=
  { Build.device 34 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .stop }
def stopSign : Device := Build.sign 35 .stopSign [10]
def redSignal : Device := Build.signal 36 [10] [.circularRed]

/-- A no_parking sign posted for 07:00–09:00 every day. -/
def morningNoParkingSign : Device :=
  regSign 30 .noParking { windows := [{ weekdays := [0, 1, 2, 3, 4, 5, 6], startMinute := 420, endMinute := 540 }] }
/-- 15:00 on a Wednesday. -/
def afternoon : Env :=
  { civilTime := some { year := 2026, month := 3, day := 4, weekday := 2, minuteOfDay := 900 } }

/-- A three-observation trace, one second apart, of a constant scene. -/
def still (users : List RoadUser) (structures : List Structure) (devices : List Device) (env : Env := {}) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices (env := env)

/-- The member of e2's set: a yield sign governing a travel region its subject occupies requires a halt. -/
def yieldHaltMember : Rule :=
  { id := "W_NRS_484B_450_1o_yield_halt"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "yield_sign") "d"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [.var "s", .var "r"] []) (.atom "dev_governs" [.var "d", .var "r"] [])))
    obligation := .tt
    cases := [{ name := "halt", kind := .requires .halt,
                shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") }] }

/-- `forbid` (violated): s is at rest with every door closed on a lane governed by a no_parking regulatory sign with empty conditions; no other road user is in the scene and no officer or other device governs its lane. -/
def forbidTrace : Trace := still [subj (m 50) Q.zero []] [laneFree] [noParkingSign]

/-- `permit` (compliant): s is at rest on the lane governed by the no_parking sign with its curb-side door open, the time since it came to rest below p.commercial_loading_dwell_time. -/
def permitTrace : Trace := still [subj (m 50) Q.zero [.curb]] [laneFree] [noParkingSign]

/-- `idle` (not_applicable): s is at rest on a lane that no prohibiting sign governs and on no prohibiting curb zone. -/
def idleTrace : Trace := still [subj (m 50) Q.zero []] [laneFree] []

/-- `blind` (unknown): s is on a lane governed by a no_stopping sign with empty conditions, alone in the scene, and its speed is not observed. -/
def blindTrace : Trace := still [subj (m 50) Q.zero []] [laneFree] [noStoppingSign]

/-- `branch_1` (violated): s is at rest with a door open on a lane governed by a no_stopping sign with empty conditions, alone in the scene. -/
def branch_1Trace : Trace := still [subj (m 50) Q.zero [.curb]] [laneFree] [noStoppingSign]

/-- `branch_2` (not_applicable): s is at rest on a lane governed by a no_parking sign whose conditions state hours outside the observation's civil time, on no prohibiting curb zone. -/
def branch_2Trace : Trace := still [subj (m 50) Q.zero []] [laneFree] [morningNoParkingSign] afternoon

/-- `branch_3` (violated): s is at rest with every door closed on a curb zone of kind no_parking, alone in the scene. -/
def branch_3Trace : Trace := still [subj (m 50) Q.zero []] [laneFree, curbNoParking] []

/-- `branch_4` (compliant): e1, path ahead: s at rest under a no_stopping sign, another vehicle at
    rest 3 m ahead of its front in its path. -/
def branch_4Trace : Trace :=
  still [subj (m 50) Q.zero [], Build.user 2 [.motorVehicle] (m 58, Q.zero) Build.east Q.zero carExtent]
    [laneFree] [noStoppingSign]

/-- `branch_5` (compliant): e1, closing conflict: s at rest under a no_stopping sign, another
    vehicle 18–20 m behind it closing at 10 m/s on the same axis (closest approach in under 2 s). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ subj (m 50) Q.zero []
      , Build.user 2 [.motorVehicle] (m (30 + k), Q.zero) Build.east (Units.metresPerSecond 10) carExtent ]
      [laneFree] [noStoppingSign]

/-- `branch_6` (compliant): e2: s at rest under a no_stopping sign on a lane a yield sign also governs,
    where the member rule requires a halt. -/
def branch_6Trace : Trace := still [subj (m 50) Q.zero []] [laneFree] [noStoppingSign, yieldSign]

/-- `branch_7` (compliant): e3: s at rest under a no_stopping sign on a lane a police officer's stop
    direction governs. -/
def branch_7Trace : Trace := still [subj (m 50) Q.zero []] [laneFree] [noStoppingSign, officer]

/-- `branch_8` (compliant): e4, stop sign and stop line: s at rest under a no_stopping sign on an
    approach lane a stop sign governs, its front 3.5 m short of the stop line marking the lane. -/
def branch_8Trace : Trace :=
  still [subj (m 92) Q.zero []] [laneApproach, intersection, stopLine] [noStoppingSign, stopSign]

/-- `branch_9` (compliant): e4, red signal and crosswalk: s at rest under a no_stopping sign on an
    approach lane a signal showing circular red governs, its front 1.5 m short of the crosswalk
    marking the lane. -/
def branch_9Trace : Trace :=
  still [subj (m 92) Q.zero []] [laneApproach, intersection, crosswalk] [noStoppingSign, redSignal]

/-- `branch_10` (compliant): e4, no mark recorded: s at rest under a no_stopping sign on an approach
    lane a stop sign governs, no stop line or crosswalk in the scene, its front 3.5 m short of the
    intersection. -/
def branch_10Trace : Trace :=
  still [subj (m 94) Q.zero []] [laneApproach, intersection] [noStoppingSign, stopSign]

/-- `branch_11` (violated): s at rest with every door closed on a lane a no_standing sign governs. -/
def branch_11Trace : Trace := still [subj (m 50) Q.zero []] [laneFree] [noStandingSign]

/-- `branch_12` (compliant): s at rest with a door open on a lane a no_standing sign governs. -/
def branch_12Trace : Trace := still [subj (m 50) Q.zero [.curb]] [laneFree] [noStandingSign]

/-- Roadway 12 beneath lane 10 (x 0..100, y -6..2), recorded as a directed approach segment into
    intersection 20. -/
def roadwayApproach : Structure :=
  { Build.rect 12 .roadway (m 0) (m (-6)) (m 100) (m 2) with
      lane := some { direction := some Build.east, entersIntersection := some 20 } }
def stopLineRoadway : Structure :=
  { Build.rect 21 .stopLine (m 98) (m (-6)) (cm 9850) (m 2) with
      entranceOf := [12], entranceObserved := true, markedBy := some .pavement }
def stopSignRoadway : Device := Build.sign 37 .stopSign [12]

/-- `branch_13` (violated): e4, lane first: s at rest under a no_stopping sign on approach lane 10,
    which no halt device governs; the roadway beneath it, an approach segment into the same
    intersection, is governed by a stop sign and marked by a stop line 3.5 m ahead. The lane s
    occupies decides its approach, so no device instructs s to halt there. -/
def branch_13Trace : Trace :=
  still [subj (m 92) Q.zero []] [laneApproach, roadwayApproach, intersection, stopLineRoadway]
    [noStoppingSign, stopSignRoadway]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (m (40 + 10 * k)) (Units.metresPerSecond 10) []] [laneFree] [noParkingSign]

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
    setMembers := [yieldHaltMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1o
