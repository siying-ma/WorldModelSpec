/-
  Witnesses for LVMC_11_46_030_o2.

  Geometry (the witness's own figures, none in the rule): highway 30 is the rectangle
  x ∈ [-10, 200], y ∈ [-10, 20]. Lane 10 runs east, x ∈ [0, 100], y ∈ [0, 4], on highway 30.
  Crosswalk 20 spans x ∈ [60, 64], y ∈ [-4, 8], on highway 30. Shoulder 11 (branch_2, branch_3)
  runs east, x ∈ [0, 100], y ∈ [-3, 0], on highway 30. The vehicle s (track 1, a motor vehicle,
  half-extent 2 × 1 × 1 m) stands with its reference point at (40, 2) on lane 10, so crosswalk 20
  lies 20 m ahead along the lane's direction. Observations are 1 s apart (t = 0, 1000, 2000 ms);
  s is at rest (speed 0) at t = 0 and t = 1000 and its motion at t = 2000 is the witness's: 3 m/s
  when it moves on (50 cm/s when it creeps), against the reading's halt tolerance of 0.1 m/s.
  Device 50 is a school crossing guard (or police officer, flagger) governing the carrier; device
  51 is a crossing warning signal governing the carrier. Every scene declares the scene within
  city limits.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_46_030_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_46_030_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def cmps (n : Int) : Q := Units.micrometresPerSecond (n * 10000)

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 30 .highway (m (-10)) (m (-10)) (m 200) (m 20)

def laneC : Structure :=
  { Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east with
    ways := some [30] }

def shoulder : Structure :=
  { Build.rect 11 .shoulder (m 0) (m (-3)) (m 100) (m 0) with
    lane := some { direction := some Build.east }
    ways := some [30] }

def crosswalk : Structure :=
  { Build.rect 20 .crosswalk (m 60) (m (-4)) (m 64) (m 8) with ways := some [30] }

/-- A crosswalk behind s on the same highway (branch_4). -/
def crosswalkBehind : Structure :=
  { Build.rect 21 .crosswalk (m 10) (m (-4)) (m 14) (m 8) with ways := some [30] }

/-- A second highway, overlapping, and a crosswalk ahead of s lying on it only (branch_4). -/
def otherHighway : Structure := Build.rect 31 .highway (m 45) (m (-10)) (m 55) (m 20)
def crosswalkOtherWay : Structure :=
  { Build.rect 22 .crosswalk (m 50) (m (-4)) (m 53) (m 8) with ways := some [31] }

def baseStructures : List Structure := [highway, laneC, crosswalk]

/-- A person directing traffic with a role and an indication, governing `gov`. -/
def person (role : HumanRole) (ind : HumanIndication) (gov : List RegionId) : Device :=
  { Build.device 50 .humanDirection gov with
    humanRole := some role
    humanIndication := some ind }

def guard (ind : HumanIndication) : Device := person .schoolCrossingGuard ind [10]

/-- A crossing warning signal governing lane 10, active or not. -/
def warnSignal (on : Bool) : Device :=
  { Build.device 51 .crossingWarningSignal [10] with active := some on }

/-- s at a position with a speed. -/
def vehicle (x y : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) Build.east speed (m 2, m 1, m 1)

def scn (t : Timestamp) (u : RoadUser) (ss : List Structure) (ds : List Device) : Scene :=
  Build.scene t (some 1) [u] ss ds (assumptions := [("asm.within_city_limits", true)])

/-- Speed of s at observation k: at rest at the first two, `last` at the third. -/
def speedAt (last : Q) (k : Nat) : Q := if k < 2 then Q.zero else last

/-- `forbid` (violated): A school crossing guard showing stop governs lane c with crosswalk k ahead; s came to rest on c; while the guard still shows stop, s moves on. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures [guard .stop]

/-- `permit` (compliant): Same; s stays at rest until the guard shows proceed, then moves on. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (if k < 3 then Q.zero else mps 3)) baseStructures
      [guard (if k < 2 then .stop else .proceed)]

/-- `idle` (not_applicable): No warning device or person governs c; s halts and moves on. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures []

/-- `blind` (unknown): As forbid, but what the guard's direction governs is not observed after the halt, so whether the warning is still given for s is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures [guard .stop]

/-- `branch_1` (compliant): An active crossing warning signal device governs c; s halts; the device turns inactive and s then moves on. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures [warnSignal (k < 2)]

/-- `branch_2` (not_applicable): s straddles lane 10 and shoulder 11; a police officer showing stop
    governs the shoulder only; lanes first, the carrier of s is the lane, which no warning governs. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 0 (speedAt (mps 3) k)) (baseStructures ++ [shoulder])
      [person .policeOfficer .stop [11]]

/-- `branch_3` (violated): s travels on shoulder 11 only, occupying no lane; a flagger showing stop
    governs the shoulder; s halts and moves on while the flagger still shows stop. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 (-2) (speedAt (mps 3) k)) (baseStructures ++ [shoulder])
      [person .flagger .stop [11]]

/-- `branch_4` (violated): as forbid, with a further crosswalk behind s on the same way and one
    ahead lying on another way only; crosswalk 20 is still the nearest ahead on the lane's way. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k))
      (baseStructures ++ [crosswalkBehind, otherHighway, crosswalkOtherWay]) [guard .stop]

/-- `stop_warning_still_given_halt` (compliant): A school crossing guard showing stop governs lane c with crosswalk k ahead; s came to rest on c while the guard showed stop and the guard still shows stop; s is at rest at the judged observation. -/
def stop_warning_still_given_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt Q.zero k)) baseStructures [guard .stop]

/-- `stop_warning_still_given_drive` (violated): The same situation; at the judged observation s moves on at an ordinary driving speed while the guard still shows stop. -/
def stop_warning_still_given_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures [guard .stop]

/-- `stop_warning_still_given_creep` (violated): The same situation; at the judged observation s creeps forward slowly, its speed above p.halt_speed_tolerance, while the guard still shows stop. -/
def stop_warning_still_given_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (cmps 50) k)) baseStructures [guard .stop]

/-- `purpose_device_instruction_on` (violated): An active crossing warning signal device governs lane c with crosswalk k ahead; s came to rest on c and moves on while the device is still active. -/
def purpose_device_instruction_onTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures [warnSignal true]

/-- `purpose_device_instruction_off` (not_applicable): The same scene and the same halt and departure of s, with no warning device or person in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t (vehicle 40 2 (speedAt (mps 3) k)) baseStructures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_46_030_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "stop_warning_still_given_halt" stop_warning_still_given_haltTrace .compliant
  , witness "stop_warning_still_given_drive" stop_warning_still_given_driveTrace .violated
  , witness "stop_warning_still_given_creep" stop_warning_still_given_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_46_030_o2
