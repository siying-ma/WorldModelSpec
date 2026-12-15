/-
  Witnesses for LVMC_11_22_070.

  Geometry (world frame, +x east): a painted safety-zone island, region 10, the rectangle
  x ∈ [0, 40] m, y ∈ [-1, 1] m, beside a lane, region 20, x ∈ [-20, 60] m, y ∈ [2, 6] m. The subject
  is track 1, a car (ru.motor_vehicle) of half-extent 2 m × 1 m × 75 cm, heading east. Three
  observations, one second apart. Driving speed is 10 m/s, creeping speed 1 m/s (both far above
  the 0.1 m/s halt tolerance), rest is 0 m/s. Occupancy is derived from the footprints. Every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_070
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_070

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfExtent : Q × Q × Q := (m 2, m 1, cm 75)

def zone : Structure := Build.rect 10 .safetyZone (m 0) (m (-1)) (m 40) (m 1)
def laneR : Structure := Build.rect 20 .lane (m (-20)) (m 2) (m 60) (m 6)
def structures : List Structure := [zone, laneR]

/-- The car at `(x, y)`, heading east at `v`. -/
def car (x y : Int) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) Build.east v halfExtent

def oneCar (f : Nat → RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [f k] structures []

/-- `forbid` (violated): A car (ru.motor_vehicle) drives across a painted safety zone island; its footprint overlaps the st.safety_zone region while its speed is well above the halt tolerance. -/
def forbidTrace : Trace :=
  oneCar fun k => car (5 + 10 * (k : Int)) 0 (Units.metresPerSecond 10)

/-- `permit` (compliant): A car is at rest with its front corner overlapping a safety zone (speed below the halt tolerance). -/
def permitTrace : Trace :=
  oneCar fun _ => car (-1) 0 Q.zero

/-- `idle` (not_applicable): A car drives along a lane; no safety zone overlaps its footprint. -/
def idleTrace : Trace :=
  oneCar fun k => car (5 + 10 * (k : Int)) 4 (Units.metresPerSecond 10)

/-- `blind` (unknown): A moving car passes beside a safety zone; whether its footprint overlaps the zone is not observed. -/
def blindTrace : Trace :=
  oneCar fun k => car (5 + 10 * (k : Int)) 3 (Units.metresPerSecond 10)

/-- `stop_within_safety_zone_halt` (compliant): A car whose footprint overlaps a safety zone is at rest (speed below the halt tolerance). -/
def stop_within_safety_zone_haltTrace : Trace :=
  oneCar fun _ => car 20 0 Q.zero

/-- `stop_within_safety_zone_drive` (violated): The same car, in the same place over the safety zone, moves at ordinary driving speed. -/
def stop_within_safety_zone_driveTrace : Trace :=
  oneCar fun k => car (10 + 10 * (k : Int)) 0 (Units.metresPerSecond 10)

/-- `stop_within_safety_zone_creep` (violated): The same car, in the same place over the safety zone, creeps at a walking pace above the halt tolerance. -/
def stop_within_safety_zone_creepTrace : Trace :=
  oneCar fun k => car (20 + (k : Int)) 0 (Units.metresPerSecond 1)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_070"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "stop_within_safety_zone_halt" stop_within_safety_zone_haltTrace .compliant
  , witness "stop_within_safety_zone_drive" stop_within_safety_zone_driveTrace .violated
  , witness "stop_within_safety_zone_creep" stop_within_safety_zone_creepTrace .violated ]

end TrafficSpecWitness.LVMC_11_22_070
