/-
  Witnesses for LVMC_11_30_060_A.

  Geometry (the witness's own figures, none in the rule): roadway 1 is the rectangle
  x ∈ [-50, 50] m, y ∈ [-5, 5] m. A marked crosswalk 2, where built, spans x ∈ [-2, 2] m across
  the whole roadway. The pedestrian (track 1, half-extent 0.25 × 0.25 × 0.9 m) starts at (0, 0)
  and heads north; walking is 1.4 m/s, creeping 0.3 m/s, at rest 0. The car (track 2,
  motor_vehicle, half-extent 2.3 × 0.9 × 0.75 m) heads east along y = 0 at 8 m/s from x = -12 m.
  Three observations 0.5 s apart (car at x = -12, -8, -4).

  Conflict against the reading (horizon 3 s, clearance 3 m): with the car's relative velocity
  (8, -v_ped), the closest approach comes after 1.5 s, 1 s, 0.5 s and lies at a centre distance of
  12·v_ped/|v_rel|: about 2.07 m walking, 0.45 m creeping, 0 m at rest — all within the horizon and
  below the clearance. At rest the pedestrian's speed 0 is under the 0.1 m/s tolerance; walking and
  creeping are well above it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_060_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_060_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 500

def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)
def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- The pedestrian at observation `k`, at `x`, walking north at `speedCm` cm/s. -/
def ped (k : Nat) (x : Q) (speedCm : Int) : RoadUser :=
  Build.user 1 [.pedestrian] (x, Q.mul (Q.ofInt (k : Int)) (Q.mul (cm speedCm) dt)) Build.north
    (cm speedCm) pedExtent

/-- The car at observation `k`, east-bound at 8 m/s from x = -12 m along y = 0. -/
def car (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.add (m (-12)) (Q.mul (Q.ofInt (k : Int)) (m 4)), m 0) Build.east
    (Units.metresPerSecond 8) carExtent

def roadway : Structure := Build.rect 1 .roadway (m (-50)) (m (-5)) (m 50) (m 5)
def crosswalk : Structure := { Build.rect 2 .crosswalk (m (-2)) (m (-5)) (m 2) (m 5) with marked := some true }

def pedProhibited : Device :=
  { Build.sign 1 .regulatorySign [1] with code := some .pedestriansProhibited, conditions := some {} }

/-- The mid-block scene with the car, the pedestrian moving at `speedCm`. -/
def midBlock (speedCm : Int) : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ped k (m 0) speedCm, car k] [roadway] []

/-- `forbid` (violated): A pedestrian walks across a roadway mid-block, outside any crosswalk, while a car on that roadway approaches with its closest approach within the horizon and below the clearance. -/
def forbidTrace : Trace := midBlock 140

/-- `permit` (compliant): A pedestrian walks across a roadway mid-block with no vehicle in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ped k (m 0) 140] [roadway] []

/-- `idle` (not_applicable): A pedestrian walks within a marked crosswalk while a car approaches. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ped k (m 0) 140, car k] [roadway, crosswalk] []

/-- `blind` (unknown): A pedestrian walks across the roadway near a crosswalk while a car approaches in conflict; whether the pedestrian's footprint overlaps the crosswalk is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ped k (cm 250) 140, car k] [roadway, crosswalk] []

/-- `branch_1` (compliant): A pedestrian stands at rest on the roadway mid-block while a car on the roadway approaches in conflict and brakes. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let carX : Q := match k with | 0 => cm (-1200) | 1 => cm (-850) | _ => cm (-600)
    let carV : Q := match k with | 0 => cm 800 | 1 => cm 600 | _ => cm 400
    Build.scene t (some 1)
      [ped k (m 0) 0, Build.user 2 [.motorVehicle] (carX, m 0) Build.east carV carExtent]
      [roadway] []

/-- `branch_2` (not_applicable): A pedestrian walks across a roadway that a pedestrians_prohibited sign governs while a car approaches in conflict. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [ped k (m 0) 140, car k] [roadway] [pedProhibited]

/-- `branch_3` (compliant): two adjacent roadways, 1 (y ∈ [-5, 0] m, governed by a
    pedestrians_prohibited sign) and 3 (y ∈ [0, 5] m, ungoverned); the pedestrian walks east at
    1.4 m/s along their seam (y = 0, its footprint on both), a car east-bound at 8 m/s on roadway 1
    only (y = -1 m) closes on it in conflict (closest approach 1 m, after 1.8 s, 1.3 s, 0.8 s). The
    rule applies through roadway 3, but the sign lifts the duty toward the vehicles of roadway 1. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (Q.mul (Q.ofInt (k : Int)) (cm 70), m 0) Build.east (cm 140) pedExtent
      , Build.user 2 [.motorVehicle] (Q.add (m (-12)) (Q.mul (Q.ofInt (k : Int)) (m 4)), m (-1)) Build.east
          (Units.metresPerSecond 8) carExtent ]
      [ Build.rect 1 .roadway (m (-50)) (m (-5)) (m 50) (m 0)
      , Build.rect 3 .roadway (m (-50)) (m 0) (m 50) (m 5) ]
      [pedProhibited]

/-- `stop_conflict_with_vehicle_on_roadway_halt` (compliant): A pedestrian on the roadway mid-block, a car on that roadway heading straight at the pedestrian's position in conflict; the pedestrian is at rest. -/
def stop_conflict_with_vehicle_on_roadway_haltTrace : Trace := midBlock 0

/-- `stop_conflict_with_vehicle_on_roadway_drive` (violated): The same place and car; the pedestrian walks across at a normal walking speed, still in conflict. -/
def stop_conflict_with_vehicle_on_roadway_driveTrace : Trace := midBlock 140

/-- `stop_conflict_with_vehicle_on_roadway_creep` (violated): The same place and car; the pedestrian shuffles forward slowly above the halt tolerance, still in conflict. -/
def stop_conflict_with_vehicle_on_roadway_creepTrace : Trace := midBlock 30

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_060_A"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "stop_conflict_with_vehicle_on_roadway_halt" stop_conflict_with_vehicle_on_roadway_haltTrace .compliant
  , witness "stop_conflict_with_vehicle_on_roadway_drive" stop_conflict_with_vehicle_on_roadway_driveTrace .violated
  , witness "stop_conflict_with_vehicle_on_roadway_creep" stop_conflict_with_vehicle_on_roadway_creepTrace .violated ]

end TrafficSpecWitness.LVMC_11_30_060_A
