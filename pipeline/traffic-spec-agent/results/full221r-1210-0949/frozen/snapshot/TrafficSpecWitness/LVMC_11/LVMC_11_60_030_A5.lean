/-
  Witnesses for LVMC_11_60_030_A5.

  Geometry (the witness's own figures, nowhere in the rule):
  - lane 11: x 0…600 m, y 0…3.5 m, eastbound;
  - curb zone 10: x 0…600 m, y −3…0 m, kind bus_stop (a long stop, so that a bus creeping at
    1 m/s for eight minutes stays on it);
  - curb zone 12 (branch_4): the same rectangle, kind passenger_loading;
  - zone sign 20 (parking_restricted) governing lane 11, duration limit five minutes;
  - regulatory sign 21 (branch_2) governing lane 11, duration limit five minutes;
  - the bus, track 1: half-length 6 m, half-width 1.25 m, centre at y = 0.5 m so its footprint
    (y −0.75…1.75 m) overlaps both the curb zone and the lane; at y = 1.75 m (branch_2) it lies on
    the lane alone.
  Instants: one observation a minute, 0…8 min (nine observations); the bus standing from the first
  one has stood 8 min at the last (limit 5 min). `idle` samples once a second.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_030_A5
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_030_A5

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def factId : FactId := "fact.route_terminus_at_region"

def laneR : Structure := Build.lane 11 [(m 0, m 0), (m 600, m 0), (m 600, cm 350), (m 0, cm 350)] Build.east
def busStop : Structure :=
  { Build.rect 10 .curbZone (m 0) (m (-3)) (m 600) (m 0) with curbKind := some .busStop }
def loadingZone : Structure :=
  { Build.rect 12 .curbZone (m 0) (m (-3)) (m 600) (m 0) with curbKind := some .passengerLoading }

def fiveMinutes : Conditions := { durationLimit := some (Units.minutes 5) }
def zoneSignR : Device := Build.zoneSign 20 [11] .parkingRestricted false (some fiveMinutes)
def regSignR : Device := { Build.sign 21 .regulatorySign [11] with conditions := some fiveMinutes }

/-- The bus at `(x, y)` heading east at `speed`, with the doors `doors` open. -/
def bus (classes : List RoadUserClass) (x y : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 classes (x, y) Build.east speed (m 6, cm 125, cm 150))
    (fun g => { g with doorsOpen := some doors })

def stopped (classes : List RoadUserClass := [.bus]) (doors : List DoorSide := []) : RoadUser :=
  bus classes (m 100) (cm 50) Q.zero doors

def minute : Q := Units.seconds 60

/-- `forbid` (violated): A bus that is no tour bus stands, doors closed and at rest, with its footprint on a bus_stop curb zone and the lane beside it; a zone sign governing that lane states a duration limit of five minutes; the bus has stood there continuously for eight minutes. -/
def forbidTrace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [stopped] [busStop, laneR] [zoneSignR]

/-- `permit` (compliant): The same bus and sign; the bus has stood there for three minutes and then drives away. -/
def permitTrace : Trace :=
  Build.trace 6 0 minute fun k t =>
    let u := if k ≤ 3 then stopped
             else bus [.bus] (m (100 + 600 * ((k : Int) - 3))) (cm 50) (Units.metresPerSecond 10) []
    Build.scene t (some 1) [u] [busStop, laneR] [zoneSignR]

/-- `idle` (not_applicable): A bus drives along a lane on which there is no bus stop and no declared origin or destination point. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [bus [.bus] (m (100 + 10 * (k : Int))) (cm 175) (Units.metresPerSecond 10) []]
      [laneR] []
      (facts := [Build.fact factId [1] false [11]])

/-- `blind` (unknown): The bus has been at rest beside the bus stop for eight minutes under the same sign, but the source does not observe whether its footprint overlaps the bus stop curb zone or the lane. -/
def blindTrace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [stopped] [busStop, laneR] [zoneSignR]
      (facts := [Build.fact factId [1] false [10], Build.fact factId [1] false [11]])

/-- `branch_1` (not_applicable): A tour bus (member of DEF-LVMC-11-02-150::tour_bus) stands at the same bus stop for eight minutes under the same sign. -/
def branch_1Trace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [stopped [.bus, .tourOrShuttleBus]] [busStop, laneR] [zoneSignR]

/-- `branch_2` (violated): A bus stands for eight minutes on a lane region the source declares an origin or destination point of its route (fact.route_terminus_at_region true), the lane governed by a regulatory sign stating a five-minute limit. -/
def branch_2Trace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [bus [.bus] (m 100) (cm 175) Q.zero []] [laneR] [regSignR]
      (facts := [Build.fact factId [1] true [11]])

/-- `branch_3` (compliant): A bus at the bus stop for eight minutes keeps its curb-side door open throughout while passengers board: it is not standing. -/
def branch_3Trace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [stopped [.bus] [.curb]] [busStop, laneR] [zoneSignR]

/-- `branch_4` (violated): A bus stands for eight minutes on a passenger-loading curb zone (no bus stop) the source declares an origin or destination point of its route, beside the lane governed by the five-minute zone sign. -/
def branch_4Trace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [stopped] [loadingZone, laneR] [zoneSignR]
      (facts := [Build.fact factId [1] true [12]])

/-- `purpose_standing_or_parking_halt` (violated): A bus at a bus stop under a sign stating a five-minute limit, at rest with doors closed for eight minutes. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 9 0 minute fun _k t =>
    Build.scene t (some 1) [bus [.bus] (m 50) (cm 50) Q.zero []] [busStop, laneR] [zoneSignR]

/-- `purpose_standing_or_parking_move` (compliant): The same bus at the same bus stop under the same sign, eight minutes after it arrived, creeping forward along the stop at 1 m/s with doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 9 0 minute fun k t =>
    Build.scene t (some 1)
      [bus [.bus] (m (50 + 60 * (k : Int))) (cm 50) (Units.metresPerSecond 1) []]
      [busStop, laneR] [zoneSignR]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_60_030_A5"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def eightMinutes : Option (Timestamp × Timestamp) := some (0, 480000)

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := eightMinutes)
  , witness "permit" permitTrace .compliant (window := some (0, 300000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (window := eightMinutes)
  , witness "branch_1" branch_1Trace .notApplicable (window := eightMinutes)
  , witness "branch_2" branch_2Trace .violated (window := eightMinutes)
  , witness "branch_3" branch_3Trace .compliant (window := eightMinutes)
  , witness "branch_4" branch_4Trace .violated (window := eightMinutes)
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (window := eightMinutes)
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant (window := eightMinutes) ]

end TrafficSpecWitness.LVMC_11_60_030_A5
