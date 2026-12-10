/-
  Witnesses for NRS_484B_517.

  Geometry: a curb zone (region 10) along the edge of a street running east, x 0..30 m,
  y 0..3 m, of kind bus_stop (or taxicab_stand in branch_9). Where a device is needed, a lane
  (region 20) x -50..50 m, y 0..3.5 m overlaps it and the device (id 30) governs the lane. The
  subject s (track 1) is a car (motor_vehicle) of half-extent 2.25 × 0.9 × 0.75 m, heading east at
  y = 1.5 m, its centre at x = 15 m when halted. Other road users are track 2. Instants are 1 s
  apart unless stated; every figure is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_517
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_517

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)
def busHalf : Q × Q × Q := (m 6, cm 125, cm 150)

/-- The subject: a car at `x`, heading east at `v`, with the doors `doors` open. -/
def car (cls : List RoadUserClass) (x v : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 cls (x, cm 150) Build.east v carHalf) fun g =>
    { g with doorsOpen := some doors }

def other (cls : List RoadUserClass) (x v : Q) (half : Q × Q × Q) : RoadUser :=
  Build.withSignals (Build.user 2 cls (x, cm 150) Build.east v half) fun g =>
    { g with doorsOpen := some [] }

def zone (k : CurbZoneKind) : Structure :=
  { Build.rect 10 .curbZone (m 0) (m 0) (m 30) (m 3) with curbKind := some k }

def lane20 : Structure := Build.rect 20 .lane (m (-50)) (m 0) (m 50) (cm 350)

/-- A car halted with its doors closed on a zone of kind `k`, with the other users, structures and
    devices given. -/
def haltedTrace (k : CurbZoneKind) (others : List RoadUser) (extra : List Structure)
    (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      (car [.motorVehicle] (m 15) Q.zero [] :: others) (zone k :: extra) devs

/-- `forbid` (violated): A car of no bus or taxicab class comes to rest on a bus_stop curb zone with doors closed; no other road user and no directing device in the scene: decided with s alone. -/
def forbidTrace : Trace := haltedTrace .busStop [] [] []

/-- `permit` (compliant): A car of the passenger-vehicle aggregate comes to rest on the bus_stop zone, opens a door at once and leaves within the passenger time; no bus waits behind it.
    At rest with the curb door open for 5 s, then off at 3 m/s with the doors closed. -/
def permitScene (withBus : Bool) (k : Nat) (t : Timestamp) : Scene :=
  let s :=
    if k < 5 then car [.motorVehicle] (m 15) Q.zero [.curb]
    else car [.motorVehicle] (Q.add (m 15) (m (3 * (k - 4)))) (m 3) []
  let bus := other [.bus] (m (-7)) Q.zero busHalf
  Build.scene t (some 1) (if withBus then [s, bus] else [s]) [zone .busStop] []

def permitTrace : Trace := Build.trace 8 0 (Units.seconds 1) (permitScene false)

/-- `idle` (not_applicable): A bus comes to rest on a bus_stop curb zone: the rule does not apply to a bus there. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.withSignals (Build.user 1 [.bus] (m 15, cm 150) Build.east Q.zero busHalf) fun g =>
          { g with doorsOpen := some [] } ]
      [ zone .busStop ] [ ]

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := haltedTrace .busStop [] [] []

/-- `branch_1` (violated): As permit, but a bus stands just behind the bus_stop zone with the car in its path ahead within the reach: the passenger halt interferes with a bus waiting to enter.
    The bus's front is 1 m short of the zone, 13.75 m behind the car's rear. -/
def branch_1Trace : Trace := Build.trace 8 0 (Units.seconds 1) (permitScene true)

/-- `purpose_standing_or_parking_halt` (violated): A car of no bus or taxicab class on a bus_stop curb zone comes to rest there with doors closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace := haltedTrace .busStop [] [] []

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the bus_stop curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car [.motorVehicle] (m (6 + 3 * k)) (m 3) [] ]
      [ zone .busStop ] [ ]

/-- `branch_2` (compliant): as forbid, with another car at rest 1 m ahead of s: s is held in a queue. -/
def branch_2Trace : Trace :=
  haltedTrace .busStop [other [.motorVehicle] (cm 2050) Q.zero carHalf] [] []

/-- `branch_3` (compliant): as forbid, with another car closing on s from behind at 5 m/s, 10 to 12 m
    away (0.2 s apart): it would reach s within the conflict horizon. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [ car [.motorVehicle] (m 15) Q.zero [], other [.motorVehicle] (m (3 + k)) (m 5) carHalf ]
      [ zone .busStop ] [ ]

/-- `branch_4` (compliant): as forbid, a police officer directing stop governs the lane s overlaps. -/
def branch_4Trace : Trace :=
  haltedTrace .busStop [] [lane20]
    [ { Build.device 30 .humanDirection [20] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_5` (compliant): as forbid, a stop sign governs the lane s overlaps. -/
def branch_5Trace : Trace := haltedTrace .busStop [] [lane20] [Build.sign 30 .stopSign [20]]

/-- `branch_6` (compliant): as forbid, a signal head showing circular red governs the lane. -/
def branch_6Trace : Trace := haltedTrace .busStop [] [lane20] [Build.signal 30 [20] [.circularRed]]

/-- `branch_7` (compliant): as forbid, a railway signal with lights flashing (gate up) governs the lane. -/
def branch_7Trace : Trace :=
  haltedTrace .busStop [] [lane20]
    [ { Build.device 30 .railwaySignalOrGate [20] with railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (compliant): as forbid, a railway gate down (lights dark) governs the lane. -/
def branch_8Trace : Trace :=
  haltedTrace .busStop [] [lane20]
    [ { Build.device 30 .railwaySignalOrGate [20] with railLights := some .dark, gate := some .down } ]

/-- `branch_9` (violated): a car halted with its doors closed on a taxicab_stand curb zone. -/
def branch_9Trace : Trace := haltedTrace .taxicabStand [] [] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_517"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 2000))
  , witness "permit" permitTrace .compliant (window := some (0, 7000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (window := some (0, 2000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 7000))
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
      (window := some (0, 2000))
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
      (window := some (0, 2000))
  , witness "branch_2" branch_2Trace .compliant (window := some (0, 2000))
  , witness "branch_3" branch_3Trace .compliant (window := some (0, 400))
  , witness "branch_4" branch_4Trace .compliant (window := some (0, 2000))
  , witness "branch_5" branch_5Trace .compliant (window := some (0, 2000))
  , witness "branch_6" branch_6Trace .compliant (window := some (0, 2000))
  , witness "branch_7" branch_7Trace .compliant (window := some (0, 2000))
  , witness "branch_8" branch_8Trace .compliant (window := some (0, 2000))
  , witness "branch_9" branch_9Trace .violated (window := some (0, 2000)) ]

end TrafficSpecWitness.NRS_484B_517
