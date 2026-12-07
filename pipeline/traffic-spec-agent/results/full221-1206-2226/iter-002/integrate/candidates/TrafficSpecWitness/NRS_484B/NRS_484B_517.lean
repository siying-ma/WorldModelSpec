/-
  Witnesses for NRS_484B_517.

  Geometry (every figure is the witness's own and appears nowhere in the rule): +x east, the curb
  along y = 0. The curb zone (id 20, bus_stop or taxicab_stand) is the strip x ∈ [-40, -1],
  y ∈ [0, 2.5]; the travel lane (id 10, eastbound) is x ∈ [-60, 0], y ∈ [2.5, 6], either recorded
  as entering no intersection or as entering the intersection (id 11, x ∈ [0, 20]) whose entrance
  is marked by a stop line (id 12, x ∈ [-1, -0.5]). The subject (track 1) stands with its centre
  on y = 2, its body (half-length 2.25 m, half-width 0.9 m) straddling zone and lane; normally at
  x = -15, at x = -4 (front 0.75 m short of the stop line) in the device-stop witnesses. Other
  road users are on y = 2 heading east. Reading values used: halt tolerance 0.1 m/s, standstill
  gap 4 m, conflict horizon 3 s and clearance 2.5 m, stop-point tolerance 5 m, loading stop 180 s,
  door time 60 s, approach reach 12 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_517
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_517

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def kq (k : Nat) : Q := Q.ofInt (Int.ofNat k)

-- Binders ↦ tracks: s ↦ 1

def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)
def halfBus : Q × Q × Q := (m 6, cm 125, cm 150)
def halfMoto : Q × Q × Q := (cm 110, cm 50, cm 70)

/-- A road user on the line y = 2 heading east, its doors as listed. -/
def at2 (track : TrackId) (cls : List RoadUserClass) (x speed : Q) (half : Q × Q × Q)
    (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user track cls (x, cm 200) Build.east speed half)
    fun g => { g with doorsOpen := some doors }

def car (x speed : Q) (doors : List DoorSide := []) : RoadUser :=
  at2 1 [.motorVehicle] x speed halfCar doors

def zone (k : CurbZoneKind) : Structure :=
  { Build.rect 20 .curbZone (m (-40)) (m 0) (m (-1)) (cm 250) with curbKind := some k }

def laneBoundary : List Vec := [(m (-60), cm 250), (m 0, cm 250), (m 0, m 6), (m (-60), m 6)]
def laneOpen : Structure := Build.lane 10 laneBoundary Build.east (entersNone := true)
def laneEnters : Structure := Build.lane 10 laneBoundary Build.east (enters := some 11)
def intersection : Structure := Build.rect 11 .intersection (m 0) (m (-10)) (m 20) (m 16)
def stopLine : Structure :=
  { Build.rect 12 .stopLine (m (-1)) (cm 250) (cm (-50)) (m 6) with
    entranceOf := [10], entranceObserved := true, markedBy := some .pavement }

def busStop : List Structure := [zone .busStop, laneOpen]
def taxiStand : List Structure := [zone .taxicabStand, laneOpen]
def junction : List Structure := [zone .busStop, laneEnters, intersection, stopLine]

def sc (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices

/-- `forbid` (violated): A car (not a bus) is at rest for two minutes, doors closed, on a bus_stop curb zone; no other road user, officer or device. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t => sc t [car (m (-15)) Q.zero] busStop

/-- `permit` (compliant): A car (not a taxicab) drives along a taxicab_stand curb zone at 5 m/s without halting; no other road user, officer or device. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (Q.add (m (-25)) (Q.mul (m 5) (kq k))) (Units.metresPerSecond 5)] taxiStand

/-- `idle` (not_applicable): A bus is at rest on a bus_stop curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sc t [at2 1 [.bus] (m (-15)) Q.zero halfBus] busStop

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    sc t [Build.withKin (car (m (-15)) Q.zero) fun k => { k with speed := none }] busStop

/-- `branch_1` (violated): A car is at rest on a taxicab_stand curb zone for 30 s with its curb door opened 20 s ago, and a taxicab is halted 6 m behind the car with the car in its path ahead: the passenger exception fails whatever the car's passenger-vehicle membership. -/
def branch_1Trace : Trace :=
  Build.trace 7 0 (Units.seconds 5) fun k t =>
    sc t [ car (m (-15)) Q.zero (if k < 2 then [] else [.curb])
         , at2 2 [.taxicab] (cm (-2550)) Q.zero halfCar ] taxiStand

/-- `branch_2` (compliant): A car is at rest on a bus_stop curb zone, doors closed, held behind a vehicle stopped 2 m ahead in its path. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-15)) Q.zero, at2 2 [.motorVehicle] (cm (-850)) Q.zero halfCar] busStop

/-- `branch_3` (compliant): A car is at rest on a bus_stop curb zone, doors closed, where a police officer's stop direction governs the lane its footprint overlaps. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-15)) Q.zero] busStop
      [{ Build.device 50 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_4` (not_applicable): A taxicab is at rest on a taxicab_stand curb zone. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sc t [at2 1 [.taxicab] (m (-15)) Q.zero halfCar] taxiStand

/-- `branch_5` (compliant): A car is at rest on a bus_stop curb zone, doors closed, while a car
    closes on it from behind at 5 m/s (10 m centre distance at the start, contact within 2 s):
    stopping there avoids conflict with other traffic. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sc t [ car (m (-15)) Q.zero
         , at2 2 [.motorVehicle] (Q.add (m (-25)) (Q.mul (cm 250) (kq k))) (Units.metresPerSecond 5) halfCar ]
      busStop

/-- `branch_6` (compliant): A car is at rest on a near-side bus_stop curb zone, front 0.75 m short of
    the stop line of its lane, which a stop sign governs. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-4)) Q.zero] junction [Build.sign 40 .stopSign [10]]

/-- `branch_7` (compliant): As branch_6, but a signal head showing circular red governs the lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-4)) Q.zero] junction [Build.signal 41 [10] [.circularRed]]

/-- `branch_8` (compliant): A car is at rest on a bus_stop curb zone, doors closed, its lane governed
    by a railway crossing signal whose lights flash (gate still up). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-15)) Q.zero] busStop
      [{ Build.device 42 .railwaySignalOrGate [10] with
          railLights := some .flashing, gate := some GateState.up }]

/-- `branch_9` (compliant): As branch_8, but the gate is down (lights not observed). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sc t [car (m (-15)) Q.zero] busStop
      [{ Build.device 42 .railwaySignalOrGate [10] with gate := some GateState.down }]

/-- `branch_10` (violated): As branch_1 on a bus_stop curb zone, with a bus halted 6 m behind the car
    and the car in its path ahead. -/
def branch_10Trace : Trace :=
  Build.trace 7 0 (Units.seconds 5) fun k t =>
    sc t [ car (m (-15)) Q.zero (if k < 2 then [] else [.curb])
         , at2 2 [.bus] (cm (-2925)) Q.zero halfBus ] busStop

/-- `branch_11` (violated): A motorcycle (no passenger vehicle) at rest on a bus_stop curb zone for
    10 s, a door open, no bus or taxicab about: the passenger exception is false by its class. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 5) fun _k t =>
    sc t [at2 1 [.motorcycle] (m (-15)) Q.zero halfMoto [.curb]] busStop

/-- `branch_12` (violated): A car at rest on a bus_stop curb zone for 210–240 s, its curb door opened
    at 210 s: the halt is no longer temporary. -/
def branch_12Trace : Trace :=
  Build.trace 9 0 (Units.seconds 30) fun k t =>
    sc t [car (m (-15)) Q.zero (if k < 7 then [] else [.curb])] busStop

/-- `branch_13` (violated): A car at rest on a bus_stop curb zone for 120–150 s, its curb door open
    since 30 s: the loading is not expeditious. -/
def branch_13Trace : Trace :=
  Build.trace 6 0 (Units.seconds 30) fun k t =>
    sc t [car (m (-15)) Q.zero (if k < 1 then [] else [.curb])] busStop

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car is at rest on the bus stop. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sc t [car (m (-15)) Q.zero] busStop

/-- `purpose_standing_or_parking_move` (compliant): Same scene, but the car moves along the bus stop at 4 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car (Q.add (m (-20)) (Q.mul (m 4) (kq k))) (Units.metresPerSecond 4)] busStop

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_517"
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
  , { witness "branch_1" branch_1Trace .violated with window := some (10000, 30000) }
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , { witness "branch_10" branch_10Trace .violated with window := some (10000, 30000) }
  , witness "branch_11" branch_11Trace .violated
  , { witness "branch_12" branch_12Trace .violated with window := some (210000, 240000) }
  , { witness "branch_13" branch_13Trace .violated with window := some (120000, 150000) }
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_517
