/-
  Witnesses for LVMC_11_52_030_B.

  Geometry (the witness's own figures, none of them in the rule): an eastbound lane (region 1),
  x 0..60 m, y 0..4 m. A curb zone (region 2) along its south edge, x 20..40 m, y -1..0.5 m,
  painted yellow (white in `idle`). The subject (track 1) is a car of half-extent 2.4 × 0.9 m,
  its centre at y = 1 m, so its footprint (y 0.1..1.9 m) overlaps both the lane and the curb zone.
  At rest it stands at x = 30 m; moving it passes x = 25, 30, 35 m at 5 m/s (well above the
  reading's 0.1 m/s halt tolerance). A parking_restricted zone sign (device 10) governs the lane,
  posting weekdays (Mon–Fri) 07:00–18:00. The scene's civil time is Monday 20:00 (outside those
  hours) or, in `branch_3`, Monday 10:00 (inside). Three observations, one second apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_030_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_030_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneRegion : Structure :=
  Build.lane 1 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east

def curbZone (c : CurbColour) : Structure :=
  { Build.rect 2 .curbZone (m 20) (m (-1)) (m 40) (cm 50) with curbColour := some c }

def postedHours : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 1080 }] }

def restrictedSign : Device :=
  Build.zoneSign 10 [1] .parkingRestricted false (some postedHours)

/-- Monday, 7 December 2026, at the given minute of the day. -/
def envAt (minute : Nat) : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := minute } }

def outsideHours : Env := envAt 1200   -- 20:00
def insideHours : Env := envAt 600     -- 10:00

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- The subject at rest at x = 30 m, with the given doors open (`none`: not observed). -/
def atRest (classes : List RoadUserClass) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals (Build.user 1 classes (m 30, m 1) Build.east Q.zero carExtent)
    fun g => { g with doorsOpen := doors }

/-- The subject moving east at 5 m/s, at x = 25 + 5k m, doors closed. -/
def moving (k : Nat) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (Q.add (m 25) (m (5 * Int.ofNat k)), m 1) Build.east
      (Units.metresPerSecond 5) carExtent)
    fun g => { g with doorsOpen := some [] }

/-- `forbid` (violated): A private passenger car (a vehicle, neither a commercial vehicle nor a taxicab) is at rest with all doors closed, its footprint over a yellow curb zone. A parking_restricted zone sign governs its lane, posting weekday hours 07:00–18:00. The scene's civil time is a weekday at 20:00, outside those hours, so the sign's conditions do not hold for the car. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle] (some []) ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

/-- `permit` (compliant): The private car is at rest over the yellow curb zone with its curb-side door open, unloading. No zone sign governs its lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle] (some [.curb]) ]
      [ laneRegion, curbZone .yellow ]
      [ ]
      (env := outsideHours)

/-- `idle` (not_applicable): The private car is at rest with its doors closed over a white curb zone. No yellow curb zone is under it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle] (some []) ]
      [ laneRegion, curbZone .white ]
      [ ]
      (env := outsideHours)

/-- `blind` (unknown): The private car is at rest over the yellow curb zone. The parking_restricted zone sign governing its lane has conditions that do not hold (outside the posted hours). The state of its doors is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle] none ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

/-- `branch_1` (compliant): The private car drives along the lane, its footprint passing over the yellow curb zone without halting. Its doors are closed, and the parking_restricted zone sign governing its lane has conditions that do not hold. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ moving k ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

/-- `branch_2` (violated): A taxicab is at rest with its doors closed over the yellow curb zone. A parking_restricted zone sign governing its lane has conditions that do not hold for it (outside the posted hours). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle, .taxicab] (some []) ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

/-- `branch_3` (violated): A trailer (a vehicle outside the taxicab aggregate) stands, doors
    closed, over the yellow curb zone within the sign's posted hours: the sign's conditions hold,
    but the taxicab exception fails on membership. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.trailer] (some []) ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := insideHours)

/-- `purpose_standing_or_parking_halt` (violated): A private car with its doors closed is at rest over a yellow curb zone. Its lane is governed by a parking_restricted zone sign whose posted hours do not include the scene's time. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atRest [.motorVehicle] (some []) ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

/-- `purpose_standing_or_parking_move` (compliant): The same car, in the same place, under the same sign and at the same time, is moving along the lane with its doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ moving k ]
      [ laneRegion, curbZone .yellow ]
      [ restrictedSign ]
      (env := outsideHours)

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
