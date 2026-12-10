/-
  Witnesses for NRS_484B_510.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a lane (region 10), x from -50 m to 100 m, y from 0 to 4 m, eastbound;
  - a restricted_parking curb zone (region 11) along it, x from 20 m to 60 m, y from 0 to 3 m;
  - a parking_restricted zone sign (device 20) governing the lane; its legend states a vehicle class:
    taxicab (the subject, a plain motor vehicle, does not meet it), or, in `branch_1`, motor_vehicle
    within a weekday 08:00–18:00 window that the scene's civil time (a Wednesday, 10:00) falls in;
  - the subject car (track 1), half-extents 2.25 m × 0.9 m × 0.75 m, halted at (26, 2): its footprint
    overlaps both the lane and the curb zone; its doors closed unless stated.
  Instants: three observations one second apart (0, 1, 2 s), except `branch_9` (0 … 70 s every 10 s,
  longer than the 60 s passenger time). Every witness names its whole trace as its window.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_510
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_510

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def laneR : Structure := Build.rect 10 .lane (m (-50)) (m 0) (m 100) (m 4)
def zoneR : Structure :=
  { Build.rect 11 .curbZone (m 20) (m 0) (m 60) (m 3) with curbKind := some .restrictedParking }

/-- The zone sign: its legend states a vehicle class the subject does not carry. -/
def taxiSign : Device :=
  Build.zoneSign 20 [10] .parkingRestricted false (some { vehicleClass := some .taxicab })

/-- The zone sign whose time window and vehicle class the subject meets (`branch_1`). -/
def carSign : Device :=
  Build.zoneSign 20 [10] .parkingRestricted false
    (some { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 480, endMinute := 1080 }]
            vehicleClass := some .motorVehicle })

/-- Wednesday 9 December 2026, 10:00. -/
def envW : Env :=
  { civilTime := some { year := 2026, month := 12, day := 9, weekday := 2, minuteOfDay := 600 } }

def doors (u : RoadUser) (open_ : List DoorSide) : RoadUser :=
  Build.withSignals u (fun g => { g with doorsOpen := some open_ })

/-- The subject car at x along y = 2, heading east, at a speed, with its doors as given. -/
def car (x : Q) (speed : Q) (open_ : List DoorSide := []) : RoadUser :=
  doors (Build.user 1 [.motorVehicle] (x, m 2) Build.east speed carExtent) open_

def halted : RoadUser := car (m 26) Q.zero

def sceneWith (t : Timestamp) (users : List RoadUser) (structs : List Structure)
    (devs : List Device) (env : Env := envW) : Scene :=
  Build.scene t (some 1) users structs devs (env := env)

/-- `forbid` (violated): A car comes to rest on a restricted_parking curb zone with every door closed; a parking_restricted zone sign governing its lane states a vehicle class condition the car does not meet; no other road user and no directing device is in the scene: s is halted there for no excepted purpose, decided with s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [taxiSign]

def officer : Device :=
  { Build.device 21 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `permit` (compliant): A car comes to rest on the restricted_parking curb zone with every door closed, its lane governed by a parking_restricted zone sign whose vehicle class it does not meet, while a police officer's direction with indication stop governs that lane at every observation of its halt; no other road user is in the scene: the halt is made in compliance with the directions of a police officer, which the defined word stop excepts. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [taxiSign, officer]

/-- `idle` (not_applicable): A car comes to rest at a curb with no curb zone: the rule does not apply. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR] []

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A car comes to rest on the restricted_parking curb zone with doors closed, and the governing parking_restricted zone sign's conditions hold for it (its time window and class met): parking for the zone's purpose. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [carSign]

/-- The waiting taxicab (track 2), halted off the zone behind the car at (12, 2), heading east:
    the car lies in its path ahead, 9.5 m between the bodies. -/
def waitingTaxi : RoadUser :=
  doors (Build.user 2 [.motorVehicle, .taxicab] (m 12, m 2) Build.east Q.zero carExtent) []

/-- `branch_2` (violated): A car comes to rest on the restricted_parking curb zone, its lane governed by a parking_restricted zone sign whose vehicle class it does not meet, opens a door at once and leaves within the passenger time, while a vehicle for which the zone sign's conditions hold stands off the zone behind the car with the car in its path ahead within the reach: the passenger halt interferes, and the car does not meet the zone's conditions itself. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let s := if k < 2 then car (m 26) Q.zero [.curb] else car (m 29) (Units.metresPerSecond 3)
    sceneWith t [s, waitingTaxi] [laneR, zoneR] [taxiSign]

/-- `branch_3` (compliant): the car is held on the zone by a vehicle standing 1.5 m ahead in its path
    (queue standstill): the defined word stop excepts a halt to avoid conflict with other traffic. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t
      [halted, doors (Build.user 2 [.motorVehicle] (m 32, m 2) Build.east Q.zero carExtent) []]
      [laneR, zoneR] [taxiSign]

/-- `branch_4` (compliant): the car halts while another vehicle closes on it from behind at 5 m/s on a
    line 2.2 m to its left, so the centres come to 2.2 m within the conflict horizon: a halt to avoid
    conflict with other traffic. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let o := doors (Build.user 2 [.motorVehicle] (m (14 + 5 * (k : Int)), cm 420) Build.east
      (Units.metresPerSecond 5) carExtent) []
    sceneWith t [halted, o] [laneR, zoneR] [taxiSign]

/-- `branch_5` (compliant): a stop sign governs the car's lane while it halts. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [taxiSign, Build.sign 22 .stopSign [10]]

/-- `branch_6` (compliant): a traffic signal head showing circular red governs the car's lane while it
    halts. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [taxiSign, Build.signal 23 [10] [.circularRed]]

/-- `branch_7` (compliant): a railway signal governing the car's lane flashes its lights (gate up)
    while it halts. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR]
      [taxiSign, { Build.device 24 .railwaySignalOrGate [10] with
                     railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): a railway gate governing the car's lane is down (lights dark) while it
    halts. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR]
      [taxiSign, { Build.device 24 .railwaySignalOrGate [10] with
                     railLights := some .dark, gate := some .down }]

/-- `branch_9` (violated): the car stands on the zone with a curb door open for 70 s, longer than the
    passenger time, no other road user: once it has been at rest for the whole passenger time, the
    temporary passenger stop is over. -/
def branch_9Trace : Trace :=
  Build.trace 8 0 (Units.seconds 10) fun _k t =>
    sceneWith t [car (m 26) Q.zero [.curb]] [laneR, zoneR] [taxiSign]

/-- The car's passenger halt: at rest with its curb door open at 0 and 1 s, driving off at 2 s. -/
def passengerHalt (k : Nat) : RoadUser :=
  if k < 2 then car (m 26) Q.zero [.curb] else car (m 29) (Units.metresPerSecond 3)

/-- A second restricted_parking curb zone (region 12), x from 0 to 18 m, behind the car's. -/
def zoneBehind : Structure :=
  { Build.rect 12 .curbZone (m 0) (m 0) (m 18) (m 3) with curbKind := some .restrictedParking }

/-- `branch_10` (violated): as `branch_2`, but the waiting taxicab stands on another restricted
    parking zone behind, not on the car's: it is still off the car's zone, waiting to enter it, and
    the passenger halt interferes. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [passengerHalt k, waitingTaxi] [laneR, zoneR, zoneBehind] [taxiSign]

/-- The car's restricted parking zone starting at 24 m (region 11), and a passenger_loading curb zone
    (region 12) from 5 to 24 m: the halted car straddles their common end, the taxicab stands on the
    loading zone only. -/
def zoneFrom24 : Structure :=
  { Build.rect 11 .curbZone (m 24) (m 0) (m 60) (m 3) with curbKind := some .restrictedParking }
def loadingZone : Structure :=
  { Build.rect 12 .curbZone (m 5) (m 0) (m 24) (m 3) with curbKind := some .passengerLoading }

/-- `branch_11` (violated): as `branch_2`, but the car straddles the end of a passenger_loading curb
    zone on which the waiting taxicab stands; the taxicab is off the restricted parking zone, waiting
    to enter it, and the passenger halt interferes. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [passengerHalt k, waitingTaxi] [laneR, zoneFrom24, loadingZone] [taxiSign]

/-- `branch_12` (violated): an enclosed motorcycle — a vehicle, but of no class the reading admits as
    a passenger vehicle — halts on the zone with its curb door open and drives off within the
    passenger time, no other road user: the passenger-loading exception is a passenger vehicle's. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let mc := if k < 2 then
        doors (Build.user 1 [.motorcycle] (m 26, m 2) Build.east Q.zero carExtent) [.curb]
      else doors (Build.user 1 [.motorcycle] (m 29, m 2) Build.east (Units.metresPerSecond 3) carExtent) []
    sceneWith t [mc] [laneR, zoneR] [taxiSign]

/-- `purpose_standing_or_parking_halt` (violated): A car on the restricted_parking curb zone whose governing zone sign's conditions it does not meet comes to rest there with doors closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [halted] [laneR, zoneR] [taxiSign]

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the restricted_parking curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [car (m (24 + 2 * (k : Int))) (Units.metresPerSecond 2)] [laneR, zoneR] [taxiSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (last : Timestamp := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_510"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated (last := 70000)
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_510
