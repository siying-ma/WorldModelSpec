/-
  Witnesses for NRS_484B_510.

  Geometry (every figure is the witness's own and appears nowhere in the rule): an eastbound lane
  (region 10) from x = 0 to 200 m, y = -2 to 2 m; along its right edge a restricted_parking curb
  zone (region 20) from x = 60 to 100 m, y = -2 to 0 m. The car s (track 1, half-extent
  2 × 1 × 0.75 m) arrives at 4 m/s at x = 64 m, y = -1 m at t = 0 s and rests at x = 68 m
  (footprint 66..70 m, on both the lane and the curb zone) from t = 1 s. A parking_restricted zone
  sign (device 30) governs the lane; its legend states a vehicle class (bus) the car does not carry,
  except in branch_1, where its window (weekdays 08:00-18:00, the scene at Monday 10:00) and class
  (motor_vehicle) are met. Six observations at 1 s; the window spans them all.
  In branch_2 a bus (track 2, half-extent 6 × 1 × 1.5 m) stands at x = 50 m, y = -1 m, off the zone
  (footprint 44..56 m), with the car 10 m ahead of its front, within the 15 m reach.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_510
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_510

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10
def zoneId : RegionId := 20
def signId : DeviceId := 30

def lane : Structure := Build.rect laneId .lane (m 0) (m (-2)) (m 200) (m 2)
def zone : Structure :=
  { Build.rect zoneId .curbZone (m 60) (m (-2)) (m 100) (m 0) with curbKind := some .restrictedParking }

/-- A parking_restricted zone sign over the lane whose class (bus) the car does not carry. -/
def busOnlySign : Device :=
  Build.zoneSign signId [laneId] .parkingRestricted false (some { vehicleClass := some .bus })

/-- A parking_restricted zone sign whose window and class the car meets. -/
def carSign : Device :=
  Build.zoneSign signId [laneId] .parkingRestricted false
    (some { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 480, endMinute := 1080 }]
            vehicleClass := some .motorVehicle })

def monday10 : Env := { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 600 } }

/-- The car: arriving at k = 0, at rest from k = 1 to `restUntil`, leaving after it. -/
def car (k : Nat) (restUntil : Nat) (doors : List DoorSide) : RoadUser :=
  let u :=
    if k == 0 then Build.user 1 [.motorVehicle] (m 64, m (-1)) Build.east (Units.metresPerSecond 4) (m 2, m 1, cm 75)
    else if k ≤ restUntil then Build.user 1 [.motorVehicle] (m 68, m (-1)) Build.east Q.zero (m 2, m 1, cm 75)
    else Build.user 1 [.motorVehicle] (Q.add (m 68) (m (4 * (k - restUntil : Nat))), m (-1)) Build.east
           (Units.metresPerSecond 4) (m 2, m 1, cm 75)
  Build.withSignals u fun sg => { sg with doorsOpen := some doors }

/-- The car driving along the zone without stopping. -/
def movingCar (k : Nat) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (Q.add (m 64) (m (5 * k)), m (-1)) Build.east (Units.metresPerSecond 5) (m 2, m 1, cm 75))
    fun sg => { sg with doorsOpen := some [] }

/-- The car at rest on the zone throughout. -/
def restingCar : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m 68, m (-1)) Build.east Q.zero (m 2, m 1, cm 75))
    fun sg => { sg with doorsOpen := some [] }

/-- The bus waiting off the zone, behind the car. -/
def waitingBus : RoadUser :=
  Build.user 2 [.bus, .motorVehicle] (m 50, m (-1)) Build.east Q.zero (m 6, m 1, cm 150)

/-- `forbid` (violated): A car comes to rest on a restricted_parking curb zone with every door closed; a parking_restricted zone sign governing its lane states a vehicle class condition the car does not meet; no other road user and no directing device is in the scene: s is halted there for no excepted purpose, decided with s alone. -/
def forbidTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k 5 []] [lane, zone] [busOnlySign]

/-- `permit` (compliant): A car of the passenger-vehicle aggregate comes to rest on the restricted_parking curb zone, opens a door at once and leaves within the passenger time; no vehicle waits behind it. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k 3 (if 1 ≤ k ∧ k ≤ 3 then [.curb] else [])] [lane, zone] [busOnlySign]

/-- `idle` (not_applicable): A car comes to rest at a curb with no curb zone: the rule does not apply. -/
def idleTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k 5 []] [lane] []

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A car comes to rest on the restricted_parking curb zone with doors closed, and the governing parking_restricted zone sign's conditions hold for it (its time window and class met): parking for the zone's purpose. -/
def branch_1Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k 5 []] [lane, zone] [carSign] (env := monday10)

/-- `branch_2` (violated): As permit, but a vehicle for which the zone sign's conditions hold stands off the zone behind the car with the car in its path ahead within the reach: the passenger halt interferes, and the car does not meet the zone's conditions itself. -/
def branch_2Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k 3 (if 1 ≤ k ∧ k ≤ 3 then [.curb] else []), waitingBus] [lane, zone] [busOnlySign]

/-- `purpose_standing_or_parking_halt` (violated): A car on the restricted_parking curb zone whose governing zone sign's conditions it does not meet comes to rest there with doors closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [restingCar] [lane, zone] [busOnlySign]

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the restricted_parking curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [movingCar k] [lane, zone] [busOnlySign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_510"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 5000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_510
