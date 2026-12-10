/-
  Witnesses for NRS_484B_110.

  Geometry (all figures the witnesses' own; none appears in the rule):
  - a safety zone (region 20), the rectangle x ∈ [0, 40] m, y ∈ [0, 4] m;
  - an eastbound lane (region 10) beside it, x ∈ [0, 40] m, y ∈ [-4, 0] m;
  - the subject car (track 1), half-length 2 m, half-width 1 m, heading east.
  Three observations at 1 s spacing. Occupancy is derived from the footprints.
  - forbid: the car at y = 2 (footprint y ∈ [1, 3], wholly in the zone), 5 m/s, x = 5, 10, 15.
  - permit: the car at x = -1, y = 2 (footprint x ∈ [-3, 1], over the zone's west edge), at rest.
  - idle: the car in the lane at y = -2 (footprint y ∈ [-3, -1], 1 m clear of the zone), 5 m/s.
  - blind: the car at y = 0, 5 m/s; rel.occupies masked.
  - stop_within_safety_zone_{halt,drive,creep}: the car in the zone at y = 2 from x = 10, at rest,
    at 5 m/s, and at 0.5 m/s; footprint in the zone throughout in all three, so the external
    situation is the same. The halt tolerance (0.1 m/s) is kept by 0 and broken by 0.5 and 5.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_110
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_110

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def zoneId : RegionId := 20
def laneId : RegionId := 10

def structures : List Structure :=
  [ Build.rect zoneId .safetyZone (m 0) (m 0) (m 40) (m 4)
  , Build.lane laneId [(m 0, m (-4)), (m 40, m (-4)), (m 40, m 0), (m 0, m 0)] Build.east ]

def ext : Q × Q × Q := (m 2, m 1, cm 75)

def car (pos : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos Build.east speed ext

def sceneWith (t : Timestamp) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] structures []

/-- `forbid` (violated): A car moves at 5 m/s with its footprint overlapping a safety zone region. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (car (m (5 + 5 * (k : Int)), m 2) (mps 5))

/-- `permit` (compliant): A car whose footprint overlaps the edge of a safety zone is at rest there. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (car (m (-1), m 2) (mps 0))

/-- `idle` (not_applicable): A car drives along a lane beside a safety zone, its footprint never overlapping it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (car (m (5 + 5 * (k : Int)), m (-2)) (mps 5))

/-- `blind` (unknown): A car moves next to a safety zone; whether its footprint overlaps the zone is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (car (m (5 + 5 * (k : Int)), m 0) (mps 5))

/-- `stop_within_safety_zone_halt` (compliant): A car's footprint overlaps a safety zone and the car is at rest (speed 0). -/
def stop_within_safety_zone_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (car (m 10, m 2) (mps 0))

/-- `stop_within_safety_zone_drive` (violated): The same car, its footprint on the same safety zone, moving at 5 m/s. -/
def stop_within_safety_zone_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (car (m (10 + 5 * (k : Int)), m 2) (mps 5))

/-- `stop_within_safety_zone_creep` (violated): The same car, its footprint on the same safety zone, creeping at 0.5 m/s. -/
def stop_within_safety_zone_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (car (cm (1000 + 50 * (k : Int)), m 2) (Units.micrometresPerSecond 500000))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_110"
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

end TrafficSpecWitness.NRS_484B_110
