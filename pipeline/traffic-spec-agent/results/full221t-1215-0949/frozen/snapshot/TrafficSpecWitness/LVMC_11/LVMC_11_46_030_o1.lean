/-
  Witnesses for LVMC_11_46_030_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - highway 100: x ∈ [-100, 200], y ∈ [-4, 12].
  - lane 10 (eastbound, direction east): x ∈ [-100, 200], y ∈ [0, 4]; lane 11 (westbound):
    y ∈ [4, 8]. Both lie on highway 100.
  - crosswalk 20: x ∈ [0, 4], y ∈ [0, 8]; crosswalk 21 (branch_2 only): x ∈ [60, 64]. Both on 100.
  - roadway 30 (branch_3 only, written without lanes, direction east): x ∈ [-100, 200], y ∈ [0, 8].
  - s (track 1): a motor vehicle at y = 2 heading east, half-length 2 m, half-width 1 m; its front
    is at x + 2, so its body is (-(x + 2)) m from crosswalk 20 while x < -2. The literal fifty feet
    is 15.24 m: x = -20 is 18 m (at least fifty feet), x = -10 is 8 m (below it).
  - devices: a school crossing guard (50) or an active crossing warning signal (51).
  One observation per second; speeds are in m/s, a halted s reads speed 0.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_46_030_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_46_030_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-100)) (m (-4)) (m 200) (m 12)

def lane10 : Structure :=
  { Build.lane 10 [(m (-100), m 0), (m 200, m 0), (m 200, m 4), (m (-100), m 4)] Build.east with
    ways := some [100] }

def lane11 : Structure :=
  { Build.lane 11 [(m (-100), m 4), (m 200, m 4), (m 200, m 8), (m (-100), m 8)] Build.west with
    ways := some [100] }

def crosswalk20 : Structure :=
  { Build.rect 20 .crosswalk (m 0) (m 0) (m 4) (m 8) with ways := some [100], marked := some true }

def crosswalk21 : Structure :=
  { Build.rect 21 .crosswalk (m 60) (m 0) (m 64) (m 8) with ways := some [100], marked := some true }

def roadway30 : Structure :=
  { Build.rect 30 .roadway (m (-100)) (m 0) (m 200) (m 8) with
    lane := some { direction := some Build.east }, ways := some [100] }

def laneScene : List Structure := [highway, lane10, lane11, crosswalk20]

def guard (governs : List RegionId) (ind : HumanIndication) : Device :=
  { Build.device 50 .humanDirection governs with
    humanRole := some .schoolCrossingGuard, humanIndication := some ind }

def warningSignal (governs : List RegionId) : Device :=
  { Build.device 51 .crossingWarningSignal governs with active := some true }

def car (x spd : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 2) Build.east (Units.metresPerSecond spd) (m 2, m 1, m 1)

/-- A trace of s's (x, speed) per second, over the structures, with the devices of each instant. -/
def mkTrace (xs : List (Int × Int)) (structs : List Structure) (devs : Nat → List Device) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    let p := xs.getD k (0, 0)
    Build.scene t (some 1) [car p.1 p.2] structs (devs k)
      (assumptions := [("asm.within_city_limits", true)])

/-- s drives on lane 10 from x = -80 to x = -10 at 10 m/s, never halting. -/
def approach : List (Int × Int) :=
  [(-80, 10), (-70, 10), (-60, 10), (-50, 10), (-40, 10), (-30, 10), (-20, 10), (-10, 10)]

/-- `forbid` (violated): A school crossing guard showing stop governs lane c; crosswalk k lies ahead on c's highway. s approaches on c from beyond the literal distance, never comes to rest, and comes within the literal distance of k while the guard still shows stop.
    The guard shows proceed for the first two seconds, then stop; s crosses fifty feet at 7 s. -/
def forbidTrace : Trace :=
  mkTrace approach laneScene fun k => [guard [10] (if k < 2 then .proceed else .stop)]

/-- `permit` (compliant): Same; s comes to rest with its body beyond the literal distance from k, and later moves on after the guard shows proceed.
    s halts at x = -45 (41 m from k) at 2–3 s while the guard shows stop, moves on and crosses
    fifty feet at 6 s with the halt on record (compliant); the guard shows proceed at 7 s. -/
def permitTrace : Trace :=
  mkTrace [(-60, 10), (-50, 10), (-45, 0), (-45, 0), (-35, 10), (-25, 10), (-15, 10), (-5, 10)]
    laneScene fun k => [guard [10] (if k < 7 then .stop else .proceed)]

/-- `idle` (not_applicable): No warning device or person governs c; s drives up to k without halting.
    The guard showing stop governs only the opposite lane 11. -/
def idleTrace : Trace :=
  mkTrace approach laneScene fun _ => [guard [11] .stop]

/-- `blind` (unknown): As forbid, but what the guard's direction governs is not observed, so whether the warning is given for s's carrier is unknown. -/
def blindTrace : Trace :=
  mkTrace approach laneScene fun _ => [guard [10] .stop]

/-- `branch_1` (violated): An active crossing warning signal device governs c; s comes to rest only after its body is within the literal distance of k. -/
def branch_1Trace : Trace :=
  mkTrace [(-60, 10), (-50, 10), (-40, 10), (-30, 10), (-20, 10), (-10, 3), (-8, 0), (-8, 0)]
    laneScene fun _ => [warningSignal [10]]

/-- `history_boundary` (violated): The recording begins with the warning already given and s on c beyond the literal distance, moving; s never comes to rest in the recording and comes within the literal distance. No observation without the warning and no previous event is recorded; history before the recording is not counted, so the recording holds no halt. -/
def history_boundaryTrace : Trace :=
  mkTrace [(-40, 10), (-30, 10), (-20, 10), (-10, 10)] laneScene fun _ => [guard [10] .stop]

/-- `purpose_device_instruction_on` (violated): An active crossing warning signal device governs lane c with crosswalk k ahead; s approaches from beyond the literal distance, never comes to rest, and comes within it. -/
def purpose_device_instruction_onTrace : Trace :=
  mkTrace approach laneScene fun _ => [warningSignal [10]]

/-- `purpose_device_instruction_off` (not_applicable): The same scene and the same motion of s, with no warning device or person in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  mkTrace approach laneScene fun _ => []

/-- `branch_2` (violated): two crosswalks ahead on lane 10's highway; s halts beyond fifty feet of
    the nearer one (20) and crosses fifty feet of it compliantly, passes through it, and then comes
    within fifty feet of the farther one (21) without halting again: the warning for 21 begins
    only once 20 is no longer ahead, so the earlier halt does not count for it. -/
def branch_2Trace : Trace :=
  mkTrace [(-60, 10), (-45, 0), (-45, 0), (-30, 10), (-15, 10), (2, 10), (20, 10), (35, 10), (50, 10)]
    [highway, lane10, lane11, crosswalk20, crosswalk21] fun _ => [guard [10] .stop]

/-- A second way north of highway 100, with a lane and a crosswalk of its own. -/
def highway101 : Structure := Build.rect 101 .highway (m (-100)) (m 16) (m 200) (m 40)

def lane12 : Structure :=
  { Build.lane 12 [(m (-100), m 20), (m 200, m 20), (m 200, m 24), (m (-100), m 24)] Build.east with
    ways := some [101] }

def crosswalk22 : Structure :=
  { Build.rect 22 .crosswalk (m (-6)) (m 20) (m (-2)) (m 28) with ways := some [101], marked := some true }

/-- `branch_3` (violated): a roadway written without lanes carries s (a lane exists in the scene,
    on another way, but s occupies none); the guard showing stop governs the roadway; s never
    halts and comes within fifty feet of k. -/
def branch_3Trace : Trace :=
  mkTrace approach [highway, roadway30, crosswalk20, highway101, lane12] fun _ => [guard [30] .stop]

/-- `branch_4` (violated): as forbid, with the guard showing stop throughout; a crosswalk (22) of
    another way lies ahead of s along lane 10's direction, nearer than k, but not on lane 10's
    highway: it does not displace k as the nearest crosswalk ahead. -/
def branch_4Trace : Trace :=
  mkTrace approach (laneScene ++ [highway101, crosswalk22]) fun _ => [guard [10] .stop]

/-- `last` is the last observation's index (seconds): the window is the whole recording. -/
def witness (name : String) (τ : Trace) (last : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_46_030_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 7 .violated
  , witness "permit" permitTrace 7 .compliant
  , witness "idle" idleTrace 7 .notApplicable
  , witness "blind" blindTrace 7 (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace 7 .violated
  , witness "history_boundary" history_boundaryTrace 3 .violated (boundary := "the observations before the recording at which the warning began and at which s may have halted")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace 7 .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace 7 .notApplicable
  , witness "branch_2" branch_2Trace 8 .violated
  , witness "branch_3" branch_3Trace 7 .violated
  , witness "branch_4" branch_4Trace 7 .violated ]

end TrafficSpecWitness.LVMC_11_46_030_o1
