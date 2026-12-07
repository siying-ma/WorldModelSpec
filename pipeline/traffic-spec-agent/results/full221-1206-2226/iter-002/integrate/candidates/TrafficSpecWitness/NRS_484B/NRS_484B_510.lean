/-
  Witnesses for NRS_484B_510.

  Geometry. An eastbound lane 10 (x 0..100 m, y 0..4 m) with, along its right edge, curb zone 11
  (x 10..60 m, y 0..2.5 m), of kind restricted_parking unless stated. A parking_restricted zone
  sign 50 governs lane 10 with a class condition (bus) the subject car does not meet. The subject
  (track 1) is a car (half-extents 2.25 × 0.9 × 0.75 m) at (30, 1.5), its footprint
  x 27.75..32.25, y 0.6..2.4 overlapping lane 10 and zone 11 (occupancy derived from geometry);
  doors closed unless stated. The intersection witnesses (branch_7, branch_8) use a shorter lane 10
  (x 0..60) entering intersection 20 (x 60..80), stop line 30 (x 57.5..58) marking lane 10's
  entrance, zone 11 at x 30..57, and the subject at (55, 1.5), 0.25 m short of the line.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_510
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_510

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def still : Q := Q.zero
def carDims : Q × Q × Q := (cm 225, cm 90, cm 75)
def busDims : Q × Q × Q := (cm 500, cm 125, cm 150)

/-- The subject at x, on y = 1.5 m, heading east at `speed`, with the doors listed open. -/
def subjectOf (cls : List RoadUserClass) (x : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 cls (x, cm 150) Build.east speed carDims)
    (fun g => { g with doorsOpen := some doors })

def subjectAt (x : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  subjectOf [.motorVehicle] x speed doors

def mainLane : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (entersNone := true)

def zone (k : CurbZoneKind) : Structure :=
  { Build.rect 11 .curbZone (m 10) (m 0) (m 60) (cm 250) with curbKind := some k }

def busOnly : Conditions := { vehicleClass := some .bus }

def zoneSignBus : Device := Build.zoneSign 50 [10] .parkingRestricted false (some busOnly)

/-- The standard scene: lane, zone of kind `k`, the zone sign with the bus condition, extra devices. -/
def baseScene (t : Timestamp) (users : List RoadUser) (k : CurbZoneKind := .restrictedParking)
    (devices : List Device := [zoneSignBus]) : Scene :=
  Build.scene t (some 1) users [mainLane, zone k] devices

/-- `forbid` (violated): A car is at rest for two minutes with its footprint on a restricted_parking curb zone; the parking_restricted zone sign governing its lane has a class condition the car does not meet; doors closed; no other road user, no officer or device directs a stop. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    baseScene t [subjectAt (m 30) still []]

def officer : Device :=
  { Build.device 60 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `permit` (compliant): As forbid, but a police officer directing traffic in the lane the car's footprint overlaps signals it to stop: its halt is in compliance with the officer's directions. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    baseScene t [subjectAt (m 30) still []] (devices := [zoneSignBus, officer])

/-- `idle` (not_applicable): A car is at rest on a curb zone of kind no_parking; no restricted_parking zone is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    baseScene t [subjectAt (m 30) still []] (k := .noParking)

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    baseScene t [Build.withKin (subjectAt (m 30) still []) (fun k => { k with speed := none })]

/-- A bus at rest behind the subject, its front 5 m short of the subject's rear (centre x 17.75). -/
def waitingBus : RoadUser := Build.user 2 [.bus] (cm 1775, cm 150) Build.east still busDims

/-- `branch_1` (violated): A car is at rest on the restricted_parking zone for 30 s with its curb-side door open, and a vehicle meeting the posted conditions is halted 5 m behind it with the car in its path ahead: the halt interferes with a vehicle waiting for the zone, so the passenger exception fails whatever the car's class. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 15) fun _k t =>
    baseScene t [subjectAt (m 30) still [.curb], waitingBus]

/-- `branch_2` (compliant): The car is at rest on the zone, doors closed, held behind a vehicle stopped 2 m ahead in its path. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still [], Build.user 2 [.motorVehicle] (cm 3650, cm 150) Build.east still carDims]

/-- `branch_3` (not_applicable): The car is at rest on the zone and the parking_restricted zone sign governing its lane has conditions that hold for it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still []]
      (devices := [Build.zoneSign 50 [10] .parkingRestricted false (some { vehicleClass := some .motorVehicle })])

def railway (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 61 .railwaySignalOrGate [10] with railLights := some lights, gate := some gate }

/-- `branch_4` (compliant): As forbid, but a railway gate governing the lane the car's footprint overlaps is down. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still []] (devices := [zoneSignBus, railway .dark .down])

/-- `branch_5` (compliant): As forbid, but another car approaches from behind along the same line at 10 m/s, its centre reaching the subject's within the conflict horizon below the conflict clearance. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    baseScene t [subjectAt (m 30) still [],
      Build.user 2 [.motorVehicle] (m (10 + (k : Int)), cm 150) Build.east (Units.metresPerSecond 10) carDims]

/-- `branch_6` (compliant): As forbid, but a railway signal governing the lane shows flashing lights, its gate up. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still []] (devices := [zoneSignBus, railway .flashing .up])

def approachLane : Structure :=
  Build.lane 10 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 60) (m (-10)) (m 80) (m 14)
def stopLine : Structure :=
  { Build.rect 30 .stopLine (cm 5750) (m 0) (m 58) (m 4) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
def approachZone : Structure :=
  { Build.rect 11 .curbZone (m 30) (m 0) (m 57) (cm 250) with curbKind := some .restrictedParking }

def approachScene (t : Timestamp) (dev : Device) : Scene :=
  Build.scene t (some 1) [subjectAt (m 55) still []] [approachLane, junction, stopLine, approachZone]
    [zoneSignBus, dev]

/-- `branch_7` (compliant): The car is at rest on the zone at the stop line of its lane's entrance into an intersection, the lane governed by a stop sign. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    approachScene t (Build.sign 40 .stopSign [10])

/-- `branch_8` (compliant): As branch_7, but the lane is governed by a signal head showing circular red. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    approachScene t (Build.signal 41 [10] [.circularRed])

def permittedSign (c : Conditions) : Device :=
  { Build.sign 52 .regulatorySign [10] with code := some .parkingPermitted, conditions := some c }

/-- `branch_9` (not_applicable): The car is at rest on the zone and an unconditional parking_permitted sign governs its lane. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still []] (devices := [zoneSignBus, permittedSign {}])

/-- `branch_10` (violated): The car is at rest on the zone with a door open, no other road user, for four minutes: the halt is no longer temporary. -/
def branch_10Trace : Trace :=
  Build.trace 5 0 (Units.seconds 60) fun _k t =>
    baseScene t [subjectAt (m 30) still [.curb]]

/-- `branch_11` (violated): A motorcycle (no passenger vehicle) is at rest on the zone briefly with a door/pannier recorded open, no other road user: the passenger exception does not reach it. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectOf [.motorcycle] (m 30) still [.curb]]

/-- `branch_12` (violated): As branch_1, but the posting is a parking_permitted sign whose bus condition the waiting bus meets (no zone sign). -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 15) fun _k t =>
    baseScene t [subjectAt (m 30) still [.curb], waitingBus] (devices := [permittedSign busOnly])

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car is at rest on the restricted parking zone. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    baseScene t [subjectAt (m 30) still []]

/-- `purpose_standing_or_parking_move` (compliant): Same scene, but the car moves through the zone at 5 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    baseScene t [subjectAt (m (25 + 5 * (k : Int))) (Units.metresPerSecond 5) []]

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
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_510
