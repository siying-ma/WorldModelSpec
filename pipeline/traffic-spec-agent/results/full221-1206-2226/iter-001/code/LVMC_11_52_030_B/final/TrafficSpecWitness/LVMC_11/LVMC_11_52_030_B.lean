/-
  Witnesses for LVMC_11_52_030_B.

  Geometry: one eastbound lane (region 10) from x = 0 to 100 m, y = 0 to 4 m; along its south
  edge a curb zone (region 20) from x = 40 to 60 m, y = -1 to 0.5 m, painted yellow (white in
  `idle`). The subject (track 1), half-extent 2.3 × 0.9 × 0.75 m, heading east, at (50, 1.2) m:
  its footprint spans y 0.3 … 2.1 m, so it overlaps both the lane and the curb zone. At rest the
  speed is 0 (tolerance 0.1 m/s); moving, it travels at 10 m/s from x = 40 to 60 m, its footprint
  over the curb zone at each instant. In `branch_1` and `branch_3` a parking_restricted zone sign
  (device 30) governs the lane, its legend Monday–Friday 07:00–18:00; the scene's civil time is
  Monday 10:00 (inside) in `branch_1`, Monday 20:00 (outside) in `branch_3`. Three instants, 1 s
  apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_030_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_030_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10
def zoneId : RegionId := 20
def signId : DeviceId := 30

def lane : Structure := Build.rect laneId .lane (m 0) (m 0) (m 100) (m 4)

def curbZone (c : CurbColour) : Structure :=
  { Build.rect zoneId .curbZone (m 40) (m (-1)) (m 60) (cm 50) with curbColour := some c }

def body : Q × Q × Q := (cm 230, cm 90, cm 75)

def privateCar : List RoadUserClass := [.motorVehicle]
def taxi : List RoadUserClass := [.motorVehicle, .taxicab]
def lorry : List RoadUserClass := [.motorVehicle, .truck, .commercialMotorVehicle]

/-- The subject at rest over the zone, with the doors given. -/
def parked (classes : List RoadUserClass) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals (Build.user 1 classes (m 50, cm 120) Build.east Q.zero body)
    (fun g => { g with doorsOpen := doors })

/-- The subject moving east at 10 m/s, at x = 40 + 10k. -/
def moving (k : Nat) : RoadUser :=
  Build.withSignals
    (Build.user 1 privateCar (Q.add (m 40) (m (10 * (k : Int))), cm 120) Build.east
      (Units.metresPerSecond 10) body)
    (fun g => { g with doorsOpen := some [] })

def weekdayHours : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 1080 }] }

def restrictedSign : Device :=
  Build.zoneSign signId [laneId] .parkingRestricted false (some weekdayHours)

def clock (minute : Nat) : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := minute } }

/-- `forbid` (violated): A private passenger car (vehicle, neither commercial vehicle nor taxicab) is at rest with all doors closed, its footprint over a yellow curb zone; no zone sign governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked privateCar (some [])] [lane, curbZone .yellow] []
      (env := clock 600)

/-- `permit` (compliant): A taxicab is at rest with its doors closed over the same yellow curb zone; no zone sign governs its lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked taxi (some [])] [lane, curbZone .yellow] []
      (env := clock 600)

/-- `idle` (not_applicable): The private car is at rest with its doors closed over a white curb zone; no yellow curb zone is under it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked privateCar (some [])] [lane, curbZone .white] []
      (env := clock 600)

/-- `blind` (unknown): The private car is at rest over the yellow curb zone; the state of its doors is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked privateCar none] [lane, curbZone .yellow] []
      (env := clock 600)

/-- `branch_1` (compliant): A commercial vehicle is at rest over the yellow curb zone with its curb-side door open; a parking_restricted zone sign whose conditions hold for it governs its lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked lorry (some [.curb])] [lane, curbZone .yellow] [restrictedSign]
      (env := clock 600)

/-- `branch_2` (compliant): The private car drives along the lane, its footprint passing over the yellow curb zone without halting. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [moving k] [lane, curbZone .yellow] []
      (env := clock 600)

/-- `branch_3` (violated): A taxicab is at rest over the yellow curb zone while a parking_restricted zone sign governing its lane has conditions that do not hold for it (outside the posted hours). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked taxi (some [])] [lane, curbZone .yellow] [restrictedSign]
      (env := clock 1200)

/-- `purpose_standing_or_parking_halt` (violated): A private car with doors closed over a yellow curb zone, no sign governing its lane, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [parked privateCar (some [])] [lane, curbZone .yellow] []
      (env := clock 600)

/-- `purpose_standing_or_parking_move` (compliant): The same car in the same place, doors closed, is moving along the lane. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [moving k] [lane, curbZone .yellow] []
      (env := clock 600)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_030_B"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_030_B
