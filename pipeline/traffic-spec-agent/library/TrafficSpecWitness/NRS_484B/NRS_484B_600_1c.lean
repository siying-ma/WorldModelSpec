/-
  Witnesses for NRS_484B_600_1c.

  Geometry: one eastbound lane `1` from (0, 0) to (300, 4). A car (track 1, half-extent 2 × 1 × 1 m)
  starts at (20, 2) and moves east at its speed, observed at 0, 1 and 2 s; its footprint stays in
  the lane throughout. Device 10 is a speed limit sign governing the lane (maximum 29 m/s in
  `forbid`/`permit`/`blind`, zone 11 m/s in the branches); device 11 a speed limit beacon governing
  the lane (branches only). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 1

def theLane : Structure := Build.rect laneId .lane (m 0) (m 0) (m 300) (m 4)

/-- The car at instant `k`, moving east at `v` m/s. -/
def car (v : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (20 + v * (k : Int)), m 2) Build.east
    (Units.metresPerSecond v) (m 2, m 1, m 1)

def maxSign : Device := Build.speedLimit 10 [laneId] (Units.metresPerSecond 29) .maximum
def zoneSign : Device := Build.speedLimit 10 [laneId] (Units.metresPerSecond 11) .zone
def beacon (flashing : Bool) : Device :=
  { Build.device 11 .speedLimitBeacon [laneId] with flashing := some flashing }

def sceneTrace (v : Int) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car v k] [theLane] devices

/-- `forbid` (violated): A car travels at 30 m/s in a lane governed by a maximum speed limit sign of value 29 m/s; no beacon governs the lane. -/
def forbidTrace : Trace := sceneTrace 30 [maxSign]

/-- `permit` (compliant): A car travels at 25 m/s in the same lane. -/
def permitTrace : Trace := sceneTrace 25 [maxSign]

/-- `idle` (not_applicable): A car travels in a lane no speed limit sign governs. -/
def idleTrace : Trace := sceneTrace 30 []

/-- `blind` (unknown): A car travels in a lane governed by a maximum sign of value 29 m/s; its speed is unobserved. -/
def blindTrace : Trace := sceneTrace 30 [maxSign]

/-- `branch_1` (not_applicable): A car travels at 20 m/s in a lane governed by a zone speed limit sign of value 11 m/s and by a speed limit beacon that is not flashing: the limit is not in effect. -/
def branch_1Trace : Trace := sceneTrace 20 [zoneSign, beacon false]

/-- `branch_2` (violated): the same lane, zone sign 11 m/s, the beacon flashing: the limit is in effect and 20 m/s exceeds it. -/
def branch_2Trace : Trace := sceneTrace 20 [zoneSign, beacon true]

def lane2Id : RegionId := 2

def secondLane : Structure := Build.rect lane2Id .lane (m 0) (m 4) (m 300) (m 8)

/-- A two-lane trace: the car centred at height `y`. -/
def twoLaneTrace (v y : Int) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m (20 + v * (k : Int)), m y) Build.east
        (Units.metresPerSecond v) (m 2, m 1, m 1)]
      [theLane, secondLane] devices

/-- `branch_3` (not_applicable): the car at 20 m/s in lane 1, governed by a zone sign of 11 m/s and a
    beacon that is not flashing; a maximum sign of 29 m/s governs only the adjacent lane 2. -/
def branch_3Trace : Trace :=
  twoLaneTrace 20 2
    [zoneSign, beacon false, Build.speedLimit 12 [lane2Id] (Units.metresPerSecond 29) .maximum]

/-- `branch_4` (compliant): the car at 20 m/s straddles lane 1 (maximum sign 29 m/s, no beacon) and
    lane 2 (zone sign 11 m/s with a beacon not flashing): only the 29 m/s limit is in effect. -/
def branch_4Trace : Trace :=
  twoLaneTrace 20 4
    [maxSign, Build.speedLimit 12 [lane2Id] (Units.metresPerSecond 11) .zone,
     { Build.device 11 .speedLimitBeacon [lane2Id] with flashing := some false }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1c"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_600_1c
