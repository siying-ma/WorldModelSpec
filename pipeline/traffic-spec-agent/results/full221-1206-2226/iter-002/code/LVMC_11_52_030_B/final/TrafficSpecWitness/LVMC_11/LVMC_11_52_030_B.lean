/-
  Witnesses for LVMC_11_52_030_B.

  Geometry (the witness's own figures, nowhere in the rule): an eastbound lane (region 1) from
  x = 0 to 50 m, y = 0 to 3.5 m; a curb zone (region 10) along its south edge, x = 0 to 50 m,
  y = 0 to 1 m, painted yellow (white in `idle`). The car (track 1), half-extents 2.25 × 0.9 ×
  0.75 m, stands at (10, 1.5) — its footprint (y 0.6 … 2.4) overlaps both the lane and the curb
  zone — or drives east at 5 m/s from x = 5 (it stays over the zone for the 3 instants, 1 s
  apart). A parking_restricted zone sign (device 100) governs the lane, posting weekdays
  07:00–18:00. The civil time is a Wednesday at 20:00 (conditions do not hold) or 10:00 (they do).
  At rest is speed 0, clear of the 0.1 m/s tolerance; moving is 5 m/s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_030_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_030_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 1
def zoneId : RegionId := 10
def signId : DeviceId := 100

def lane : Structure := Build.rect laneId .lane (m 0) (m 0) (m 50) (cm 350)

def curbZone (c : CurbColour) : Structure :=
  { Build.rect zoneId .curbZone (m 0) (m 0) (m 50) (m 1) with curbColour := some c }

def postedHours : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 1080 }] }

def sign : Device := Build.zoneSign signId [laneId] .parkingRestricted false (some postedHours)

/-- Wednesday 2026-12-09 at 20:00: outside the posted hours. -/
def evening : Env :=
  { civilTime := some { year := 2026, month := 12, day := 9, weekday := 2, minuteOfDay := 1200 } }

/-- Wednesday 2026-12-09 at 10:00: inside the posted hours. -/
def morning : Env :=
  { civilTime := some { year := 2026, month := 12, day := 9, weekday := 2, minuteOfDay := 600 } }

def ext : Q × Q × Q := (cm 225, cm 90, cm 75)

def doors (u : RoadUser) (open_ : List DoorSide) : RoadUser :=
  Build.withSignals u (fun g => { g with doorsOpen := some open_ })

/-- The subject at rest at (10, 1.5). -/
def parked (classes : List RoadUserClass) (open_ : List DoorSide) : RoadUser :=
  doors (Build.user 1 classes (m 10, cm 150) Build.east Q.zero ext) open_

/-- The subject driving east at 5 m/s, at x = 5 + 5k. -/
def driving (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  doors (Build.user 1 classes (m (5 + 5 * (k : Int)), cm 150) Build.east
    (Units.metresPerSecond 5) ext) []

def car : List RoadUserClass := [.motorVehicle]

/-- `forbid` (violated): A private passenger car (a vehicle, neither a commercial vehicle nor a taxicab) is at rest with all doors closed, its footprint over a yellow curb zone. A parking_restricted zone sign governs its lane, posting weekday hours 07:00–18:00. The scene's civil time is a weekday at 20:00, outside those hours, so the sign's conditions do not hold for the car. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked car [] ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

/-- `permit` (compliant): The private car is at rest over the yellow curb zone with its curb-side door open, unloading. No zone sign governs its lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked car [.curb] ]
      [ lane, curbZone .yellow ]
      [ ]
      (env := evening)

/-- `idle` (not_applicable): The private car is at rest with its doors closed over a white curb zone. No yellow curb zone is under it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked car [] ]
      [ lane, curbZone .white ]
      [ ]
      (env := evening)

/-- `blind` (unknown): The private car is at rest over the yellow curb zone. The parking_restricted zone sign governing its lane has conditions that do not hold (outside the posted hours). The state of its doors is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked car [] ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

/-- `branch_1` (compliant): The private car drives along the lane, its footprint passing over the yellow curb zone without halting. Its doors are closed, and the parking_restricted zone sign governing its lane has conditions that do not hold. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ driving car k ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

/-- `branch_2` (violated): A taxicab is at rest with its doors closed over the yellow curb zone. A parking_restricted zone sign governing its lane has conditions that do not hold for it (outside the posted hours). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked [.motorVehicle, .taxicab] [] ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

/-- `branch_3` (violated): A trailer (a vehicle, by the reading no taxicab) stands with its doors
    closed over the yellow curb zone, inside the posted hours of the sign governing its lane: the
    taxicab exception fails on its class alone. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked [.trailer] [] ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := morning)

/-- `purpose_standing_or_parking_halt` (violated): A private car with its doors closed is at rest over a yellow curb zone. Its lane is governed by a parking_restricted zone sign whose posted hours do not include the scene's time. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ parked car [] ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

/-- `purpose_standing_or_parking_move` (compliant): The same car, in the same place, under the same sign and at the same time, is moving along the lane with its doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ driving car k ]
      [ lane, curbZone .yellow ]
      [ sign ]
      (env := evening)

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
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_030_B
