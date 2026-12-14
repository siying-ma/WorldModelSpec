/-
  Witnesses for LVMC_11_52_030_A.

  Geometry (the witness's own figures, none of them in the rule): the curb runs along y = 0, the
  sidewalk below it. Curb zone 10 is the strip x ∈ [0, 60], y ∈ [0, 3] (colour and kind per witness);
  lane 11 (eastbound) is x ∈ [0, 60], y ∈ [3, 7]. A mail drop box (obstruction 12) stands on the
  sidewalk at x ∈ [18, 19], y ∈ [-2, -1]. The subject (track 1) heads east; a passenger car has
  half-extents 2.3 × 0.9 m, a bus 6 × 1.3 m. Parked at y = 2 (car) or 1.5 (bus) the body lies in the
  zone only; at y = 2.8 a car straddles the zone and the lane. A car at x = 20, y = 2 has its body
  2.1 m from the drop box (reach 3 m). Moving scenes run at 5 m/s (tolerance 0.1 m/s).
  Short scenes are 3 observations 1 s apart; the bus loading scenes are 1 min apart, 4 of them
  (3 min at rest) or 35 of them (34 min at rest, beyond thirty minutes).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_030_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_030_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def zone (colour : CurbColour) (kind : CurbZoneKind) : Structure :=
  { Build.rect 10 .curbZone (m 0) (m 0) (m 60) (m 3) with
    curbColour := some colour, curbKind := some kind }

def laneR : Structure :=
  Build.lane 11 [(m 0, m 3), (m 60, m 3), (m 60, m 7), (m 0, m 7)] Build.east

def mailBox : Structure :=
  { Build.rect 12 .obstruction (m 18) (m (-2)) (m 19) (m (-1)) with
    obstructionKind := some .mailDropBox }

def carHalf : Q × Q × Q := (cm 230, cm 90, cm 75)
def busHalf : Q × Q × Q := (m 6, cm 130, cm 160)

def vehicle (classes : List RoadUserClass) (x y : Q) (speed : Q) (half : Q × Q × Q)
    (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, y) Build.east speed half)
    fun g => { g with doorsOpen := some doors }

def parkedCar (doors : List DoorSide) : RoadUser :=
  vehicle [.motorVehicle] (m 20) (m 2) Q.zero carHalf doors

def movingCar (k : Nat) : RoadUser :=
  vehicle [.motorVehicle] (m (10 + 5 * (k : Int))) (m 2) (Units.metresPerSecond 5) carHalf []

/-- A car at rest straddling the red zone and the lane, its traffic-side door open. -/
def straddlingCar : RoadUser :=
  vehicle [.motorVehicle] (m 20) (cm 280) Q.zero carHalf [.traffic]

def short (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): s, a passenger car of the vehicle aggregate, is at rest with every door closed on a red curb zone of kind no_stopping; no other road user, no mail drop box, no device directing it. -/
def forbidTrace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [parkedCar []] [zone .red .noStopping, laneR] []

/-- `permit` (compliant): s drives through the red curb zone well above the halt speed tolerance. -/
def permitTrace : Trace :=
  short fun k t =>
    Build.scene t (some 1) [movingCar k] [zone .red .noStopping, laneR] []

/-- `idle` (not_applicable): s is at rest on a curb zone of colour none: no red zone. -/
def idleTrace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [parkedCar []] [zone .none .noStopping, laneR] []

/-- `blind` (unknown): s is on the red curb zone; its speed is not observed. -/
def blindTrace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [parkedCar []] [zone .red .noStopping, laneR] []

/-- `branch_1` (compliant): s, of the tour_bus aggregate, is at rest on a red curb zone of kind tour_bus_loading for a few minutes with its curb-side door opened since it came to rest. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1)
      [vehicle [.bus, .tourOrShuttleBus] (m 20) (cm 150) Q.zero busHalf [.curb]]
      [zone .red .tourBusLoading, laneR] []

/-- `branch_2` (violated): As in branch_1, but s has been at rest for longer than thirty minutes. -/
def branch_2Trace : Trace :=
  Build.trace 35 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1)
      [vehicle [.bus, .tourOrShuttleBus] (m 20) (cm 150) Q.zero busHalf [.curb]]
      [zone .red .tourBusLoading, laneR] []

/-- `branch_3` (compliant): s, an official vehicle of kind armored_car, is at rest on the red curb zone; the source declares fact.business_call_at_region of s and the zone. -/
def branch_3Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1)
      [{ vehicle [.motorVehicle, .officialVehicle] (m 20) (m 2) Q.zero carHalf [] with
          officialKind := some .armoredCar }]
      [zone .red .noStopping, laneR] []
      (facts := [Build.fact "fact.business_call_at_region" [1] true [10]])

/-- `branch_4` (compliant): s is at rest briefly on the red curb zone with a mail drop box within reach of its body. -/
def branch_4Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [parkedCar []] [zone .red .noStopping, laneR, mailBox] []

/-- `purpose_standing_or_parking_halt` (violated): s, a passenger car, on the red curb zone with every door closed, no other road user, no mail drop box and no device: s is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [parkedCar []] [zone .red .noStopping, laneR] []

/-- `purpose_standing_or_parking_move` (compliant): The same situation; s moves along the curb zone well above the halt speed tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  short fun k t =>
    Build.scene t (some 1) [movingCar k] [zone .red .noStopping, laneR] []

/-- `branch_5` (compliant): s, a car at rest on the red zone with its traffic-side door open, halts
    while another car approaches in the lane, passing 1.5 m from its centre within a second or two. -/
def branch_5Trace : Trace :=
  short fun k t =>
    Build.scene t (some 1)
      [ parkedCar [.traffic]
      , Build.user 2 [.motorVehicle] (m (30 - 4 * (k : Int)), cm 350) Build.west
          (Units.metresPerSecond 4) carHalf ]
      [zone .red .noStopping, laneR] []

/-- `branch_6` (compliant): s, a car at rest across the red zone and the lane, its door open, halts as
    a police officer governing the lane directs stop. -/
def branch_6Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [straddlingCar] [zone .red .noStopping, laneR]
      [{ Build.device 20 .humanDirection [11] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_7` (compliant): as branch_6, but a signal head governing the lane shows circular red. -/
def branch_7Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [straddlingCar] [zone .red .noStopping, laneR]
      [Build.signal 21 [11] [.circularRed]]

/-- `branch_8` (compliant): as branch_6, but a stop sign governs the lane. -/
def branch_8Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [straddlingCar] [zone .red .noStopping, laneR]
      [Build.sign 22 .stopSign [11]]

/-- `branch_9` (compliant): s, an RTC transit bus, at rest a few minutes on a red bus_stop zone with
    its curb-side door open since it came to rest. -/
def branch_9Trace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1)
      [vehicle [.bus, .transitBus] (m 20) (cm 150) Q.zero busHalf [.curb]]
      [zone .red .busStop, laneR] []

/-- `branch_10` (compliant): s, an authorized emergency vehicle, at rest on the red zone; the source
    declares fact.business_call_at_region of s and the zone. -/
def branch_10Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1)
      [{ vehicle [.motorVehicle, .emergencyVehicle] (m 20) (m 2) Q.zero carHalf [] with
          emergencyKind := some .ambulance }]
      [zone .red .noStopping, laneR] []
      (facts := [Build.fact "fact.business_call_at_region" [1] true [10]])

/-- `branch_11` (compliant): s, a limousine, at rest a few minutes on a red tour_bus_loading zone with
    its curb-side door open since it came to rest. -/
def branch_11Trace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    Build.scene t (some 1)
      [vehicle [.motorVehicle, .limousine] (m 20) (m 2) Q.zero carHalf [.curb]]
      [zone .red .tourBusLoading, laneR] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_030_A"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_030_A
