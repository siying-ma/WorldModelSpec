/-
  Witnesses for LVMC_11_60_080.

  Geometry (the witness's own figures, nowhere in the rule): an eastbound lane (region 10) from
  x = -200 m to 200 m, y = 0 … 3.5 m; along its curb-side strip a taxicab stand (curb zone 20,
  kind taxicab_stand) from x = 0 to 20 m, y = 1 … 3.5 m. The subject (track 1) is a passenger car,
  half-extents 2.25 × 0.9 × 0.75 m, heading east at y = 2.5 m: at x = 10 m its footprint
  (x 7.75 … 12.25) lies on the lane and on the stand. Other road users (tracks 2, 3) are on the
  same line. Devices (police officer, signal, stop sign, railway signal) govern the lane.
  Instants are one or ten seconds apart; a door open is the curb-side door.
  Against the reading: at rest is speed 0 (tolerance 0.1 m/s), moving is 2 or 3 m/s; the vehicle
  ahead stands 2 m off (spacing 4 m); a waiting taxicab stands 5 m behind (reach 12 m), a far one
  20 m behind; the door stays open 20 s (bound 60 s) or 180 s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_080
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_080

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)

def laneR : Structure := Build.rect 10 .lane (m (-200)) (m 0) (m 200) (cm 350)

def standAt (x0 : Int) : Structure :=
  { Build.rect 20 .curbZone (m x0) (m 1) (m (x0 + 20)) (cm 350) with curbKind := some .taxicabStand }

def stand : Structure := standAt 0

def doors (u : RoadUser) (ds : List DoorSide) : RoadUser :=
  Build.withSignals u fun g => { g with doorsOpen := some ds }

/-- A road user at `x` (centimetres) on the curb-side line, heading east. -/
def at' (track : TrackId) (classes : List RoadUserClass) (x : Int) (speed : Int) (ds : List DoorSide := []) : RoadUser :=
  doors (Build.user track classes (cm x, cm 250) Build.east (Units.metresPerSecond speed) carExt) ds

def car (x : Int) (speed : Int) (ds : List DoorSide := []) : RoadUser := at' 1 [.motorVehicle] x speed ds

def stillScene (t : Timestamp) (users : List RoadUser) (devices : List Device := []) (structs : List Structure := [laneR, stand]) : Scene :=
  Build.scene t (some 1) users structs devices

/-- `forbid` (violated): A passenger car, no taxicab and no emergency vehicle, is at rest with its doors closed and its footprint on a taxicab_stand curb zone; nothing lies in its path ahead and no device or officer governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => stillScene t [car 1000 0]

/-- `permit` (compliant): The same car halts on the taxicab stand with its curb-side door open while a passenger alights, for twenty seconds, no taxicab near; it then drives away. -/
def permitTrace : Trace :=
  Build.trace 25 0 (Units.seconds 1) fun k t =>
    let u :=
      if k == 0 then car 800 2
      else if k ≤ 21 then car 1000 0 [.curb]
      else car (1000 + 300 * (Int.ofNat k - 21)) 3
    stillScene t [u]

/-- `idle` (not_applicable): The car is at rest on a lane far from any taxicab stand. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0] [] [laneR, standAt 100]

/-- `blind` (unknown): The car's footprint is on the taxicab stand with its doors closed, but its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => stillScene t [car 1000 0]

/-- `branch_1` (violated): The car halts on the stand with its door open for twenty seconds while a taxicab, outside the stand, waits at rest directly behind it five metres back. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 10) fun _k t =>
    -- car at x = 3 m (footprint 0.75 … 5.25, on the stand); taxicab at x = -6.5 m
    -- (footprint -8.75 … -4.25, off the stand), gap 5 m.
    stillScene t [car 300 0 [.curb], at' 2 [.taxicab, .motorVehicle] (-650) 0]

/-- `branch_2` (violated): The car halts on the stand with its door open for three minutes, no taxicab near. -/
def branch_2Trace : Trace :=
  Build.trace 19 0 (Units.seconds 10) fun _k t => stillScene t [car 1000 0 [.curb]]

/-- `branch_3` (compliant): The car is at rest on the stand because a vehicle at rest lies directly in its path ahead two metres away. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    -- the vehicle ahead at x = 16.5 m: its rear at 14.25 m, the car's front at 12.25 m.
    stillScene t [car 1000 0, at' 2 [.motorVehicle] 1650 0]

/-- `branch_4` (not_applicable): An authorized emergency vehicle is at rest on the taxicab stand with its doors closed. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [at' 1 [.emergencyVehicle, .motorVehicle] 1000 0]

/-- `branch_5` (not_applicable): A taxicab stands on the taxicab stand with its doors closed. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [at' 1 [.taxicab, .motorVehicle] 1000 0]

/-- `branch_6` (compliant): The car is at rest on the stand at a police officer's stop direction governing its lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0]
      [{ Build.device 30 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_7` (compliant): The car is at rest on the stand at a traffic signal showing circular red that governs its lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0] [Build.signal 31 [10] [.circularRed]]

/-- `branch_8` (compliant): The car is at rest on the stand at a stop sign governing its lane. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0] [Build.sign 32 .stopSign [10]]

/-- `branch_9` (compliant): The car is at rest on the stand while a railway signal governing its lane flashes, its gate up. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0]
      [{ Build.device 33 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): The car is at rest on the stand while a railway gate governing its lane is down, its lights dark. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    stillScene t [car 1000 0]
      [{ Build.device 33 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (compliant): The car halts on the stand with its door open for twenty seconds while a taxicab, outside the stand, stands twenty metres behind it. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 10) fun _k t =>
    -- taxicab at x = -21.5 m: footprint -23.75 … -19.25, gap 20 m to the car's rear at 0.75 m.
    stillScene t [car 300 0 [.curb], at' 2 [.taxicab, .motorVehicle] (-2150) 0]

/-- `branch_12` (compliant): The car halts on the stand with its door open while a taxicab on the stand itself stands five metres behind it. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 10) fun _k t =>
    -- car at x = 15 m (footprint 12.75 … 17.25); taxicab at x = 5.5 m (footprint 3.25 … 7.75), on the stand.
    stillScene t [car 1500 0 [.curb], at' 2 [.taxicab, .motorVehicle] 550 0]

/-- `purpose_standing_or_parking_halt` (violated): A passenger car with its footprint on a taxicab stand, at rest with its doors closed, nothing ahead and no device governing it. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => stillScene t [car 1000 0]

/-- `purpose_standing_or_parking_move` (compliant): The same car on the same taxicab stand, moving through it at 2 m/s with its doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    stillScene t [car (800 + 200 * Int.ofNat k) 2]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_080"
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
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_60_080
