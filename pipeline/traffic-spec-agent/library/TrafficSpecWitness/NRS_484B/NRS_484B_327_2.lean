/-
  Witnesses for NRS_484B_327_2.

  Geometry (the witness's own figures, none in the rule): a highway region 10, the rectangle
  x ∈ [0, 100] m, y ∈ [-10, 10] m; on it an eastbound lane 11, x ∈ [0, 100] m, y ∈ [-2, 2] m,
  recorded as lying on highway 10. Device 100 is a regulatory sign of code closed_to_traffic with
  an unconditional legend (`conditions := some {}`) governing lane 11; device 101 a temporary
  traffic control device (a barricade) governing lane 11. Track 1 is the subject: a passenger car
  (half-extent 2.5 × 1 × 0.8 m) or a pedestrian (0.3 × 0.3 × 0.9 m), starting at x = 20 m on the
  lane's centre line heading east, its position advancing with its speed. Three observations one
  second apart. Speeds: at rest 0 m/s, a walking pace 1 m/s (ten times the 0.1 m/s halt
  tolerance), a pedestrian's walk 1.5 m/s, an urban drive 13 m/s; at 13 m/s the car stays on
  the lane (x ≤ 46 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_327_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_327_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 100) (m 10)
def lane : Structure := { Build.rect 11 .lane (m 0) (m (-2)) (m 100) (m 2) with ways := some [10] }

/-- The closed_to_traffic regulatory sign governing the lane, with an unconditional legend. -/
def closureSign : Device :=
  { Build.sign 100 .regulatorySign [11] with
    code := some .closedToTraffic
    conditions := some {} }

/-- The same sign, the regions it governs not observed. -/
def closureSignBlind : Device :=
  { closureSign with governs := [], governsObserved := false }

/-- A barricade (temporary traffic control device) governing the lane. -/
def barricade : Device := Build.device 101 .temporaryTrafficControl [11]

def env : Env :=
  { civilTime := some { year := 2026, month := 12, day := 14, weekday := 0, minuteOfDay := 600 } }

def car : List RoadUserClass := [.motorVehicle]
def ped : List RoadUserClass := [.pedestrian]

/-- Track 1 at instant k, moving east at `v` from x = 20 m. -/
def subject (cls : List RoadUserClass) (half : Q × Q × Q) (v : Q) (k : Nat) : RoadUser :=
  Build.user 1 cls (Q.add (m 20) (Q.mul v (Q.ofInt (Int.ofNat k))), Q.zero) Build.east v half

def carHalf : Q × Q × Q := (cm 250, m 1, cm 80)
def pedHalf : Q × Q × Q := (cm 30, cm 30, cm 90)

def sceneTrace (cls : List RoadUserClass) (half : Q × Q × Q) (v : Q) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject cls half v k] [highway, lane] devs (env := env)

/-- `forbid` (violated): s, a passenger car, drives along a lane governed by a closed_to_traffic regulatory sign with no conditions; no other road user is in the scene. -/
def forbidTrace : Trace := sceneTrace car carHalf (Units.metresPerSecond 13) [closureSign]

/-- `permit` (compliant): s is at rest on that lane. -/
def permitTrace : Trace := sceneTrace car carHalf Q.zero [closureSign]

/-- `idle` (not_applicable): s drives along a lane that no closure sign and no temporary traffic control device governs. -/
def idleTrace : Trace := sceneTrace car carHalf (Units.metresPerSecond 13) []

/-- `blind` (unknown): s drives along a lane near a closed_to_traffic sign whose governed regions are not observed. -/
def blindTrace : Trace := sceneTrace car carHalf (Units.metresPerSecond 13) [closureSignBlind]

/-- `branch_1` (violated): s, a pedestrian, walks along a lane governed by a barricade (temporary traffic control device). -/
def branch_1Trace : Trace := sceneTrace ped pedHalf (Units.ratio 3 2) [barricade]

/-- `stop_on_closed_highway_halt` (compliant): s, a passenger car, has its footprint on a lane governed by a closed_to_traffic sign without conditions and is at rest there. -/
def stop_on_closed_highway_haltTrace : Trace := sceneTrace car carHalf Q.zero [closureSign]

/-- `stop_on_closed_highway_drive` (violated): The same scene, s driving along that lane at an urban speed. -/
def stop_on_closed_highway_driveTrace : Trace :=
  sceneTrace car carHalf (Units.metresPerSecond 13) [closureSign]

/-- `stop_on_closed_highway_creep` (violated): The same scene, s moving along that lane at a walking pace, above the halt tolerance. -/
def stop_on_closed_highway_creepTrace : Trace :=
  sceneTrace car carHalf (Units.metresPerSecond 1) [closureSign]

/-- `purpose_device_instruction_on` (violated): The forbid scene: s drives along the lane the closed_to_traffic sign governs. -/
def purpose_device_instruction_onTrace : Trace :=
  sceneTrace car carHalf (Units.metresPerSecond 13) [closureSign]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no closure sign and no temporary traffic control device: s drives along the lane. -/
def purpose_device_instruction_offTrace : Trace :=
  sceneTrace car carHalf (Units.metresPerSecond 13) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_327_2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .violated
  , witness "stop_on_closed_highway_halt" stop_on_closed_highway_haltTrace .compliant
  , witness "stop_on_closed_highway_drive" stop_on_closed_highway_driveTrace .violated
  , witness "stop_on_closed_highway_creep" stop_on_closed_highway_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_327_2
