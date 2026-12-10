/-
  Witnesses for LVMC_11_52_130_A1.

  Geometry (every figure the witness's own, none in the rule): an eastbound lane (region 1) along
  y ∈ [0, 4] m; the subject s (track 1) a car of half-extents 2.5 × 1 × 0.8 m, its centre at
  y = 1.5 m, heading east, doors closed unless stated; a curb zone (region 2) along y ∈ [0, 1] m,
  x ∈ [20, 40] m (or [40, 58] m in the device scenes), which the car's footprint overlaps.
  Devices govern lane 1. Halt-place scenes: a stop line (3) at x = 50 m, a crosswalk (4) over
  x ∈ [52, 56] m, an intersection (9) from x = 58 m that lane 1 enters, a railway crossing (10)
  over x ∈ [58, 62] m; the car's front lies 1 to 2 m from the mark (tolerance 5 m), and 8 m or more
  from any other one. Period scenes: a sign whose legend states a 60 s limit; the car at rest
  90 s (violated) or 40 s (compliant). Conflict: a second car (track 2) 2 m ahead in the same path
  (gap bound 4 m). Moving scenes: 5 m/s (tolerance 0.1 m/s). Instants 1 s apart unless stated.
  Every witness ranges `requiredBy` over one small rule of its own (a flagger's stop), which holds
  only in `branch_19`.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfCar : Q × Q × Q := (cm 250, m 1, cm 80)
def stopped : Q := Units.metresPerSecond 0
def cruising : Q := Units.metresPerSecond 5

/-- The subject at `x`, doors closed. -/
def car (x : Q) (speed : Q) (classes : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, cm 150) Build.east speed halfCar)
    fun g => { g with doorsOpen := some [] }

def laneMain : Structure :=
  Build.lane 1 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (entersNone := true)
def laneToIntersection : Structure :=
  Build.lane 1 [(m 0, m 0), (m 58, m 0), (m 58, m 4), (m 0, m 4)] Build.east (enters := some 9)
def laneToCrossing : Structure :=
  Build.lane 1 [(m 0, m 0), (m 58, m 0), (m 58, m 4), (m 0, m 4)] Build.east (entersNone := true)

def curbZone (k : CurbZoneKind) (x0 x1 : Int := 20) : Structure :=
  { Build.rect 2 .curbZone (m x0) (m 0) (m x1) (m 1) with curbKind := some k }
def curb (k : CurbZoneKind) : Structure := curbZone k 20 40
def curbNear : Structure := curbZone .noStopping 40 58

def stopLine : Structure :=
  { Build.rect 3 .stopLine (m 50) (m 0) (cm 5050) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 4 .crosswalk (m 52) (m 0) (m 56) (m 4) with
      entranceOf := [1], entranceObserved := true, marked := some true }
def intersection : Structure := Build.rect 9 .intersection (m 58) (m (-10)) (m 75) (m 14)
def railCrossing : Structure :=
  { Build.rect 10 .railwayCrossing (m 58) (m (-2)) (m 62) (m 6) with crossingKind := some .railroad }
def highway : Structure := Build.rect 13 .highway (m 0) (m (-5)) (m 100) (m 10)

def limit60 : Conditions := { durationLimit := some (Units.seconds 60) }
def regSign (code : SignCode) (cond : Conditions := {}) : Device :=
  { Build.sign 6 .regulatorySign [1] with code := some code, conditions := some cond }
def zoneSign60 : Device := Build.zoneSign 5 [1] .parkingRestricted false (some limit60)
def human (role : HumanRole) : Device :=
  { Build.device 7 .humanDirection [1] with humanRole := some role, humanIndication := some .stop }
def stopSign : Device := Build.sign 12 .stopSign [1]
def redSignal : Device := Build.signal 8 [1] [.circularRed]
def railDevice (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 11 .railwaySignalOrGate [1] with railLights := some lights, gate := some gate }

def onBusiness (v : Bool) : DeclaredFact := Build.fact "fact.on_official_business" [1] v

/-- Three instants 1 s apart, nothing moving but as the users say. -/
def still (users : List RoadUser) (ss : List Structure) (ds : List Device)
    (facts : List DeclaredFact := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users ss ds (facts := facts)

/-- The subject moving east at 5 m/s through x = 25, 30, 35 m. -/
def moving (ss : List Structure) (ds : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (25 + 5 * (k : Int))) cruising] ss ds

/-- The subject at rest at x = 30 m for `n` instants `dt` apart. -/
def restingFor (n : Nat) (dt : Q) (ss : List Structure) (ds : List Device) : Trace :=
  Build.trace n 0 dt fun _k t => Build.scene t (some 1) [car (m 30) stopped] ss ds

/-- The small rule `requiredBy` ranges over: a flagger's stop governing the road user's lane. -/
def flaggerHalt : Rule :=
  let x : Arg := .var "x"
  { id := "W_FLAGGER_HALT"
    laws := []
    binders := [{ name := "x", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "dev_governs" [.var "h", .var "c"] [])
                    (.atom "rel_occupies" [x, .var "c"] [])))))
    obligation := .derived "drv_motion_at_rest" [x] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_flagger", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [x] [.param "p.halt_speed_tolerance"] } ] }

/-- `forbid` (violated): s, a vehicle, at rest with its footprint on a curb zone of kind no_stopping; no other road user in the scene; no device or officer governs its lane; no rule requires it to halt; it is no postal vehicle: violated -/
def forbidTrace : Trace := still [car (m 30) stopped] [laneMain, curb .noStopping] []

/-- `permit` (compliant): s at rest on a curb zone of kind passenger_loading with its curb-side door open (sig.door_open), so it is not standing; alone in the scene: compliant -/
def permitTrace : Trace :=
  still [Build.withSignals (car (m 30) stopped) fun g => { g with doorsOpen := some [.curb] }]
    [laneMain, curb .passengerLoading] []

/-- `idle` (not_applicable): s at rest on a lane no sign governs, overlapping no curb zone, alone: not_applicable -/
def idleTrace : Trace := still [car (m 30) stopped] [laneMain] []

/-- `blind` (unknown): s at rest near a curb zone of kind no_stopping, but the source does not record which regions s's footprint overlaps: unknown -/
def blindTrace : Trace := still [car (m 30) stopped] [laneMain, curb .noStopping] []

/-- `branch_1` (violated): s at rest on a lane governed by a zone sign of kind parking_restricted whose conditions hold and whose legend states a duration limit; s came to rest longer ago than that limit: violated -/
def branch_1Trace : Trace := restingFor 4 (Units.seconds 30) [laneMain] [zoneSign60]

/-- `branch_2` (compliant): the same sign and place, s having come to rest more recently than the limit: compliant -/
def branch_2Trace : Trace :=
  Build.trace 6 0 (Units.seconds 10) fun k t =>
    Build.scene t (some 1)
      [if k == 0 then car (m 28) (Units.micrometresPerSecond 200000) else car (m 30) stopped]
      [laneMain] [zoneSign60]

/-- `branch_3` (not_applicable): s is ru.official_vehicle of kind postal, at rest with doors closed on a curb zone of kind no_parking; the trace declares fact.on_official_business true for s: not_applicable -/
def postalCar : RoadUser :=
  { car (m 30) stopped [.motorVehicle, .officialVehicle] with officialKind := some .postal }
def branch_3Trace : Trace := still [postalCar] [laneMain, curb .noParking] [] [onBusiness true]

/-- `branch_4` (violated): the same scene, the trace declaring fact.on_official_business false for s (it is off its run): violated -/
def branch_4Trace : Trace := still [postalCar] [laneMain, curb .noParking] [] [onBusiness false]

/-- `branch_5` (compliant): s, listed ru.transit_bus, at rest with doors closed on a curb zone of kind bus_stop: the painting permits a bus to halt there: compliant -/
def branch_5Trace : Trace :=
  still [car (m 30) stopped [.motorVehicle, .transitBus]] [laneMain, curb .busStop] []

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle that is no bus or postal vehicle, at rest with doors closed on a curb zone of kind no_parking, alone: violated -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 30) stopped] [laneMain, curb .noParking] []

/-- `purpose_standing_or_parking_move` (compliant): the same scene and curb zone, s moving along it at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace := moving [laneMain, curb .noParking] []

-- Further branches: each leaf of the rule exercised.

/-- `branch_6` (violated): a regulatory sign no_stopping (unconditional) governs s's lane; s at rest. -/
def branch_6Trace : Trace := still [car (m 30) stopped] [laneMain] [regSign .noStopping]
/-- `branch_7` (violated): a regulatory sign no_parking governs s's lane; s standing. -/
def branch_7Trace : Trace := still [car (m 30) stopped] [laneMain] [regSign .noParking]
/-- `branch_8` (violated): a regulatory sign parking_permitted, 60 s limit, governs the lane; s at rest 90 s. -/
def branch_8Trace : Trace := restingFor 4 (Units.seconds 30) [laneMain] [regSign .parkingPermitted limit60]
/-- `branch_9` (violated): s standing (doors closed) on a passenger_loading curb zone. -/
def branch_9Trace : Trace := still [car (m 30) stopped] [laneMain, curb .passengerLoading] []
/-- `branch_10` (compliant): s, listed ru.bus, at rest on a bus_stop curb zone. -/
def branch_10Trace : Trace := still [car (m 30) stopped [.motorVehicle, .bus]] [laneMain, curb .busStop] []
/-- `branch_11` (violated): s, no bus, at rest on a bus_stop curb zone. -/
def branch_11Trace : Trace := still [car (m 30) stopped] [laneMain, curb .busStop] []
/-- `branch_12` (violated): s, no taxicab, at rest on a taxicab_stand. -/
def branch_12Trace : Trace := still [car (m 30) stopped] [laneMain, curb .taxicabStand] []
/-- `branch_13` (compliant): s, a taxicab, at rest on a taxicab_stand. -/
def branch_13Trace : Trace :=
  still [car (m 30) stopped [.motorVehicle, .taxicab]] [laneMain, curb .taxicabStand] []
/-- `branch_14` (violated): s, no tour bus, at rest on a tour_bus_loading zone. -/
def branch_14Trace : Trace := still [car (m 30) stopped] [laneMain, curb .tourBusLoading] []
/-- `branch_15` (compliant): s, a tour or shuttle bus, at rest on a tour_bus_loading zone. -/
def branch_15Trace : Trace :=
  still [car (m 30) stopped [.motorVehicle, .tourOrShuttleBus]] [laneMain, curb .tourBusLoading] []
/-- `branch_16` (compliant): s moving along a restricted_parking curb zone no zone sign governs. -/
def branch_16Trace : Trace := moving [laneMain, curb .restrictedParking] []
/-- `branch_17` (compliant): s standing 40 s on a restricted_parking curb zone whose lane a
    parking_restricted zone sign (60 s) governs. -/
def branch_17Trace : Trace := restingFor 3 (Units.seconds 20) [laneMain, curb .restrictedParking] [zoneSign60]
/-- `branch_18` (not_applicable): s at rest on a no_stopping curb zone, a car at rest 2 m ahead in its path. -/
def branch_18Trace : Trace :=
  still [car (m 30) stopped,
         Build.withSignals (Build.user 2 [.motorVehicle] (m 37, cm 150) Build.east stopped halfCar)
           fun g => { g with doorsOpen := some [] }]
    [laneMain, curb .noStopping] []
/-- `branch_19` (not_applicable): a flagger directs stop on s's lane (a rule requires the halt);
    s at rest on a no_stopping curb zone. -/
def branch_19Trace : Trace := still [car (m 30) stopped] [laneMain, curb .noStopping] [human .flagger]
/-- `branch_20` (not_applicable): a police officer directs stop on s's lane; s at rest on a no_stopping curb zone. -/
def branch_20Trace : Trace := still [car (m 30) stopped] [laneMain, curb .noStopping] [human .policeOfficer]
/-- `branch_21` (not_applicable): a stop sign governs s's lane; s at rest 1.5 m before the stop
    line marking its entrance, on a no_stopping curb zone. -/
def branch_21Trace : Trace :=
  still [car (m 46) stopped] [laneToIntersection, curbNear, stopLine, intersection] [stopSign]
/-- `branch_22` (not_applicable): a signal head showing circular red governs s's lane; s at rest
    2 m before the crosswalk marking its entrance, on a no_stopping curb zone. -/
def branch_22Trace : Trace :=
  still [car (cm 4750) stopped] [laneToIntersection, curbNear, crosswalk, intersection] [redSignal]
/-- `branch_23` (not_applicable): a stop sign governs s's lane, no line or crosswalk; s at rest
    1 m before the intersection its lane enters, on a no_stopping curb zone. -/
def branch_23Trace : Trace :=
  still [car (cm 5450) stopped] [laneToIntersection, curbNear, intersection] [stopSign]
/-- `branch_24` (not_applicable): a railway signal with lights flashing (gate up) governs s's lane;
    s at rest 1 m before the railway crossing, on a no_stopping curb zone. -/
def branch_24Trace : Trace :=
  still [car (cm 5450) stopped] [laneToCrossing, curbNear, railCrossing] [railDevice .flashing .up]
/-- `branch_25` (not_applicable): the same with the lights dark and the gate down. -/
def branch_25Trace : Trace :=
  still [car (cm 5450) stopped] [laneToCrossing, curbNear, railCrossing] [railDevice .dark .down]
/-- `branch_26` (not_applicable): s at rest on a highway, on a red no_stopping curb zone: Paragraph (3) applies. -/
def branch_26Trace : Trace :=
  still [car (m 30) stopped] [laneMain, highway, { curb .noStopping with curbColour := some .red }] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .compliant
  , witness "branch_16" branch_16Trace .compliant
  , witness "branch_17" branch_17Trace .compliant
  , witness "branch_18" branch_18Trace .notApplicable
  , witness "branch_19" branch_19Trace .notApplicable
  , witness "branch_20" branch_20Trace .notApplicable
  , witness "branch_21" branch_21Trace .notApplicable
  , witness "branch_22" branch_22Trace .notApplicable
  , witness "branch_23" branch_23Trace .notApplicable
  , witness "branch_24" branch_24Trace .notApplicable
  , witness "branch_25" branch_25Trace .notApplicable
  , witness "branch_26" branch_26Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_130_A1
