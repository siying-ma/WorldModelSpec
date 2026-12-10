/-
  Witnesses for LVMC_11_30_060_B.

  Geometry (all figures the witness's own):
  - Roadway region 1: an east-west carriageway, x from -60 m to 120 m, y from 0 m to 10 m.
  - Overpass region 2 (pedestrian_grade_separation): the footprint of an overhead pedestrian
    crossing over the roadway, x from -3 m to 3 m, y from -2 m to 12 m. In `idle` it stands far
    away instead, x from 90 m to 96 m.
  - Pedestrian, track 1 (the subject): starts at (0, 5) m, heading north, half-extent 0.3 × 0.3 m;
    walking at 1.4 m/s (forbid, permit, idle, blind, branch_1, drive), creeping at 0.3 m/s (creep),
    at rest (halt). Its footprint overlaps the roadway and, except in idle, the overpass region.
  - Car, track 2 (motor_vehicle): at (-10, 5) m, heading east at 10 m/s along y = 5, half-length
    2.4 m; it occupies the roadway only. Its closest approach to the pedestrian comes within about
    0.6–1.0 s (horizon 3 s) at a centre distance under 1.4 m (clearance 3 m), whichever of the
    three pedestrian motions.
  - Sign, device 10 (branch_1 only): a regulatory sign of code pedestrians_prohibited governing the
    roadway, with no further conditions.
  Three observations, 0.2 s apart; positions advance with the speeds.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_060_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_060_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 200

def roadway : Structure := Build.rect 1 .roadway (m (-60)) (m 0) (m 120) (m 10)
def overpass : Structure := Build.rect 2 .pedestrianGradeSeparation (m (-3)) (m (-2)) (m 3) (m 12)
def overpassFar : Structure := Build.rect 2 .pedestrianGradeSeparation (m 90) (m (-2)) (m 96) (m 12)

/-- The pedestrian at observation `k`, moving north at `speedCm` cm/s (path per 0.2 s: speedCm/5 cm). -/
def pedestrian (speedCm : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.pedestrian] (m 0, Q.add (m 5) (cm (speedCm * (k : Int) / 5))) Build.north
    (cm speedCm) (cm 30, cm 30, cm 90)

/-- The car at observation `k`, eastbound at 10 m/s along y = 5. -/
def car (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.add (m (-10)) (m (2 * (k : Int))), m 5) Build.east
    (Units.metresPerSecond 10) (cm 240, cm 90, cm 75)

def prohibitionSign : Device :=
  { Build.sign 10 .regulatorySign [1] with
      code := some .pedestriansProhibited, conditions := some {} }

def sceneTrace (users : Nat → List RoadUser) (structures : List Structure)
    (devices : List Device := []) : Trace :=
  Build.trace 3 0 dt fun k t => Build.scene t (some 1) (users k) structures devices

/-- `forbid` (violated): A pedestrian walks across the roadway beneath a pedestrian overpass while a car on that roadway approaches with its closest approach within the horizon and below the clearance. -/
def forbidTrace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k, car k]) [roadway, overpass]

/-- `permit` (compliant): A pedestrian walks across the roadway beneath the overpass with no vehicle in the scene. -/
def permitTrace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k]) [roadway, overpass]

/-- `idle` (not_applicable): A pedestrian walks across a roadway mid-block far from any pedestrian tunnel or overpass. -/
def idleTrace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k, car k]) [roadway, overpassFar]

/-- `blind` (unknown): A pedestrian walks across the roadway near an overpass while a car approaches in conflict; whether the pedestrian's footprint overlaps the overpass region is not observed. -/
def blindTrace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k, car k]) [roadway, overpass]

/-- `branch_1` (not_applicable): A pedestrian walks across the roadway beneath the overpass where a pedestrians_prohibited sign governs that roadway, while a car approaches in conflict. -/
def branch_1Trace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k, car k]) [roadway, overpass] [prohibitionSign]

/-- `stop_conflict_with_vehicle_on_roadway_halt` (compliant): A pedestrian on the roadway beneath the overpass, a car on that roadway heading straight at the pedestrian's position in conflict; the pedestrian is at rest. -/
def stop_conflict_with_vehicle_on_roadway_haltTrace : Trace :=
  sceneTrace (fun k => [pedestrian 0 k, car k]) [roadway, overpass]

/-- `stop_conflict_with_vehicle_on_roadway_drive` (violated): The same place and car; the pedestrian walks across at a normal walking speed, still in conflict. -/
def stop_conflict_with_vehicle_on_roadway_driveTrace : Trace :=
  sceneTrace (fun k => [pedestrian 140 k, car k]) [roadway, overpass]

/-- `stop_conflict_with_vehicle_on_roadway_creep` (violated): The same place and car; the pedestrian shuffles forward slowly above the halt tolerance, still in conflict. -/
def stop_conflict_with_vehicle_on_roadway_creepTrace : Trace :=
  sceneTrace (fun k => [pedestrian 30 k, car k]) [roadway, overpass]

/-- Divided highway for `branch_2`: southern roadway 1 (y from -10 m to 5 m), northern roadway 3
    (y from 5 m to 20 m), the overpass over both; the pedestrian starts at (0, 4.72) m so that its
    footprint straddles the dividing line at every observation. -/
def roadwaySouth : Structure := Build.rect 1 .roadway (m (-60)) (m (-10)) (m 120) (m 5)
def roadwayNorth : Structure := Build.rect 3 .roadway (m (-60)) (m 5) (m 120) (m 20)
def overpassWide : Structure := Build.rect 2 .pedestrianGradeSeparation (m (-3)) (m (-12)) (m 3) (m 22)

def pedestrianStraddling (k : Nat) : RoadUser :=
  Build.user 1 [.pedestrian] (m 0, Q.add (cm 472) (cm (28 * (k : Int)))) Build.north
    (cm 140) (cm 30, cm 30, cm 90)

/-- The car eastbound at 10 m/s along y = 8, on the northern roadway only. -/
def carNorth (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.add (m (-10)) (m (2 * (k : Int))), m 8) Build.east
    (Units.metresPerSecond 10) (cm 240, cm 90, cm 75)

def prohibitionSignNorth : Device :=
  { Build.sign 10 .regulatorySign [3] with
      code := some .pedestriansProhibited, conditions := some {} }

/-- `branch_2` (compliant): the pedestrian walks beneath the overpass straddling two roadways of a
    divided highway; a pedestrians_prohibited sign governs only the northern one, and the car in
    conflict is on that northern roadway only: the southern roadway engages the rule, the northern
    one is excluded by the exception and raises no duty. -/
def branch_2Trace : Trace :=
  sceneTrace (fun k => [pedestrianStraddling k, carNorth k]) [roadwaySouth, roadwayNorth, overpassWide]
    [prohibitionSignNorth]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_060_B"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "stop_conflict_with_vehicle_on_roadway_halt" stop_conflict_with_vehicle_on_roadway_haltTrace .compliant
  , witness "stop_conflict_with_vehicle_on_roadway_drive" stop_conflict_with_vehicle_on_roadway_driveTrace .violated
  , witness "stop_conflict_with_vehicle_on_roadway_creep" stop_conflict_with_vehicle_on_roadway_creepTrace .violated ]

end TrafficSpecWitness.LVMC_11_30_060_B
