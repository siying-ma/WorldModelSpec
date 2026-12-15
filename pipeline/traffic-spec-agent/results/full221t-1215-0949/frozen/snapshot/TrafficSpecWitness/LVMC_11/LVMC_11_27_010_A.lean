/-
  Witnesses for LVMC_11_27_010_A.

  Geometry (the witness's own figures, none in the rule): a trail, a bicycle lane or path `trail`,
  the rectangle x ∈ [0, 200] m, y ∈ [-3, 3] m; beside it a roadway `road`, x ∈ [0, 200] m,
  y ∈ [5, 13] m. A trail zone sign `zs` (kind trail, not an end sign) and a regulatory sign `mv`
  (code motor_vehicles_prohibited, legend unconditional: `conditions := some {}`) govern `trail`
  where the scene posts them. The subject, track 1 (half-extent 2 m × 1 m × 80 cm), heads east
  along y = 0 (on the trail) or y = 9 (on the roadway), starting at x = 10 m; its position advances
  with its speed. Three observations, one second apart. Speeds: drive 10 m/s, creep 1 m/s (walking
  pace, ten times the halt tolerance), halt 0 m/s. Each scene declares asm.trails_dedicated_to_city
  true and fact.maintenance_work_on_region for (1, trail) — false unless the scene is the
  maintenance branch.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_27_010_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_27_010_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

-- Regions: trail ↦ 10, road ↦ 11. Devices: zs ↦ 20, mv ↦ 21.
def trail : Structure := Build.rect 10 .bicycleLaneOrPath (m 0) (m (-3)) (m 200) (m 3)
def road : Structure := Build.rect 11 .roadway (m 0) (m 5) (m 200) (m 13)

def trailSign : Device := Build.zoneSign 20 [10] .trail false (some {})
def mvSign : Device :=
  { Build.sign 21 .regulatorySign [10] with
      code := some .motorVehiclesProhibited, conditions := some {} }

/-- The subject at step `k`, of the classes given, at lateral offset `y`, moving east at `v` m/s. -/
def subject (classes : List RoadUserClass) (y : Int) (v : Int) (k : Nat) : RoadUser :=
  Build.user 1 classes (m (10 + v * (k : Int)), m y) Build.east (Units.metresPerSecond v)
    (m 2, m 1, cm 80)

/-- A trace of three scenes, one second apart. -/
def mkTrace (u : Nat → RoadUser) (devices : List Device) (maintenance : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [u k] [trail, road] devices
      (assumptions := [("asm.trails_dedicated_to_city", true)])
      (facts := [Build.fact "fact.maintenance_work_on_region" [1] maintenance [10]])

def car : List RoadUserClass := [.motorVehicle]

/-- `forbid` (violated): A car drives along a path governed by a trail zone sign and an unconditional motor_vehicles_prohibited sign; the trace declares asm.trails_dedicated_to_city; the maintenance fact is declared false. -/
def forbidTrace : Trace := mkTrace (subject car 0 10) [trailSign, mvSign]

/-- `permit` (compliant): The same car at rest on that path (speed below the halt tolerance). -/
def permitTrace : Trace := mkTrace (subject car 0 0) [trailSign, mvSign]

/-- `idle` (not_applicable): A car drives on an ordinary roadway that no trail or prohibition sign governs. -/
def idleTrace : Trace := mkTrace (subject car 9 10) [trailSign, mvSign]

/-- `blind` (unknown): A car moves beside the posted trail; whether its footprint overlaps the trail region is not observed. -/
def blindTrace : Trace := mkTrace (subject car 9 10) [trailSign, mvSign]

/-- `branch_1` (not_applicable): An ambulance (ru.emergency_vehicle) drives along the posted trail. -/
def branch_1Trace : Trace :=
  mkTrace (fun k => { subject [.motorVehicle, .emergencyVehicle] 0 10 k with
                        emergencyKind := some .ambulance })
    [trailSign, mvSign]

/-- `branch_2` (not_applicable): A maintenance truck drives along the posted trail with fact.maintenance_work_on_region declared true for it and the trail region. -/
def branch_2Trace : Trace :=
  mkTrace (subject [.motorVehicle, .truck] 0 10) [trailSign, mvSign] (maintenance := true)

/-- `branch_3` (not_applicable): A car drives along a path governed by a trail zone sign only, with no motor_vehicles_prohibited sign. -/
def branch_3Trace : Trace := mkTrace (subject car 0 10) [trailSign]

/-- `stop_on_posted_trail_halt` (compliant): A car on the posted trail (both signs governing, assumption declared, maintenance fact false) is at rest. -/
def stop_on_posted_trail_haltTrace : Trace := mkTrace (subject car 0 0) [trailSign, mvSign]

/-- `stop_on_posted_trail_drive` (violated): The same car on the same trail moves at ordinary driving speed. -/
def stop_on_posted_trail_driveTrace : Trace := mkTrace (subject car 0 10) [trailSign, mvSign]

/-- `stop_on_posted_trail_creep` (violated): The same car on the same trail creeps at a walking pace above the halt tolerance. -/
def stop_on_posted_trail_creepTrace : Trace := mkTrace (subject car 0 1) [trailSign, mvSign]

/-- `purpose_device_instruction_on` (violated): A car drives along the path that the trail zone sign and the motor_vehicles_prohibited sign govern, assumption declared, maintenance fact false. -/
def purpose_device_instruction_onTrace : Trace := mkTrace (subject car 0 10) [trailSign, mvSign]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the two signs. -/
def purpose_device_instruction_offTrace : Trace := mkTrace (subject car 0 10) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_27_010_A"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "stop_on_posted_trail_halt" stop_on_posted_trail_haltTrace .compliant
  , witness "stop_on_posted_trail_drive" stop_on_posted_trail_driveTrace .violated
  , witness "stop_on_posted_trail_creep" stop_on_posted_trail_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_27_010_A
