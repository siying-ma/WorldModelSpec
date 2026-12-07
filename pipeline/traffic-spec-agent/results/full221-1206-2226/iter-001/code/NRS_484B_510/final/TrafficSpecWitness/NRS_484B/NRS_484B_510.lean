/-
  Witnesses for NRS_484B_510.

  Geometry: one eastbound lane (region 10, x ∈ [-60, 60], y ∈ [0, 4]) along the curb; a curb zone
  (region 11, x ∈ [-10, 10], y ∈ [0, 3]) of kind restricted_parking (no_parking in `idle`).
  The subject s (track 1) is a car of half-extent 2.25 × 0.9 × 0.75 m with its reference point at
  (0, 2), heading east: its footprint overlaps both the lane and the zone. A parking_restricted
  zone sign (device 20) governs the lane; its legend's class condition is `truck` (not met by the
  car) except in `branch_3`, where it is `motor_vehicle` (met). Three observations, 1 s apart, on a
  weekday at 10:00. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_510
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_510

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def laneR : Structure := Build.lane 10 [(m (-60), m 0), (m 60, m 0), (m 60, m 4), (m (-60), m 4)] Build.east (entersNone := true)

def zoneR (k : CurbZoneKind) : Structure :=
  { Build.rect 11 .curbZone (m (-10)) (m 0) (m 10) (m 3) with curbKind := some k }

def zoneSignFor (cls : RoadUserClass) : Device :=
  Build.zoneSign 20 [10] .parkingRestricted false (some { vehicleClass := some cls })

def env10 : Env :=
  { civilTime := some { year := 2026, month := 3, day := 4, weekday := 2, minuteOfDay := 600 } }

/-- The subject car at `x`, moving east at `v`, with the doors `doors` open. -/
def car (x : Q) (v : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 2) Build.east v carExtent)
    (fun g => { g with doorsOpen := some doors })

def sceneOf (t : Timestamp) (users : List RoadUser) (k : CurbZoneKind := .restrictedParking)
    (devices : List Device := [zoneSignFor .truck]) : Scene :=
  Build.scene t (some 1) users [laneR, zoneR k] devices (env := env10)

def staticTrace (users : List RoadUser) (k : CurbZoneKind := .restrictedParking)
    (devices : List Device := [zoneSignFor .truck]) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t users k devices

/-- `forbid` (violated): A car is at rest for two minutes with its footprint on a restricted_parking curb zone; the parking_restricted zone sign governing its lane has a class condition the car does not meet; doors closed; no other road user, no officer or device directs a stop. -/
def forbidTrace : Trace := staticTrace [car (m 0) (m 0) []]

/-- `permit` (compliant): A passenger car is at rest on the restricted_parking zone for 30 s with its curb-side door open; no vehicle is behind it; the posting's conditions do not hold for it. -/
def permitTrace : Trace := staticTrace [car (m 0) (m 0) [.curb]]

/-- `idle` (not_applicable): A car is at rest on a curb zone of kind no_parking; no restricted_parking zone is in the scene. -/
def idleTrace : Trace := staticTrace [car (m 0) (m 0) []] (k := .noParking)

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace := staticTrace [car (m 0) (m 0) []]

/-- A vehicle (a truck, so the zone sign's class condition holds for it) halted behind the car,
    5 m between the bodies, the car in its path ahead. -/
def waitingTruck : RoadUser :=
  Build.user 2 [.truck, .motorVehicle] (cm (-950), m 2) Build.east (m 0) carExtent

/-- `branch_1` (violated): As permit, but a vehicle meeting the posted conditions is halted 5 m behind the car with the car in its path ahead. -/
def branch_1Trace : Trace := staticTrace [car (m 0) (m 0) [.curb], waitingTruck]

/-- `branch_2` (compliant): The car is at rest on the zone, doors closed, held behind a vehicle stopped 2 m ahead in its path. -/
def branch_2Trace : Trace :=
  staticTrace [car (m 0) (m 0) [], Build.user 2 [.motorVehicle] (cm 650, m 2) Build.east (m 0) carExtent]

/-- `branch_3` (not_applicable): The car is at rest on the zone and the parking_restricted zone sign governing its lane has conditions that hold for it. -/
def branch_3Trace : Trace := staticTrace [car (m 0) (m 0) []] (devices := [zoneSignFor .motorVehicle])

/-- `branch_4` (compliant): as forbid, but a police officer directing the lane the car occupies
    signals it to stop. -/
def branch_4Trace : Trace :=
  staticTrace [car (m 0) (m 0) []]
    (devices := [zoneSignFor .truck,
      { Build.device 30 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop }])

/-- `branch_5` (compliant): as forbid, but a railway gate governing the lane the car occupies is
    down. -/
def branch_5Trace : Trace :=
  staticTrace [car (m 0) (m 0) []]
    (devices := [zoneSignFor .truck,
      { Build.device 31 .railwaySignalOrGate [10] with
          railLights := some .dark, gate := some .down }])

/-- `branch_6` (compliant): as forbid, but a car approaches from behind at 10 m/s along the same
    line: its centre reaches the subject's within the conflict horizon. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (m 0) (m 0) [],
      Build.user 2 [.motorVehicle] (Q.add (m (-26)) (m (10 * (k : Int))), m 2) Build.east (m 10) carExtent]

/-- `branch_7` (not_applicable): as forbid, but a parking_permitted regulatory sign with an
    unconditional legend also governs the lane: the car's halt is of the zone's purpose. -/
def branch_7Trace : Trace :=
  staticTrace [car (m 0) (m 0) []]
    (devices := [zoneSignFor .truck,
      { Build.sign 32 .regulatorySign [10] with
          code := some .parkingPermitted, conditions := some {} }])

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car is at rest on the restricted parking zone. -/
def purpose_standing_or_parking_haltTrace : Trace := staticTrace [car (m 0) (m 0) []]

/-- `purpose_standing_or_parking_move` (compliant): Same scene, but the car moves through the zone at 5 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (Q.add (m (-5)) (m (5 * (k : Int)))) (m 5) []]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_510"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_510
