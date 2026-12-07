/-
  Witnesses for LVMC_11_46_030_o1.

  Geometry (all figures the witness's own; none appears in the rule):
  - highway h (100): rectangle x ∈ [-50, 150], y ∈ [-10, 20];
  - lane k (10): x ∈ [-50, 150], y ∈ [0, 4], direction east, on h;
    lane 11: x ∈ [-50, 150], y ∈ [4, 8], direction east, on h (a carrier s does not occupy);
  - crosswalk c (20): x ∈ [50, 54], y ∈ [-2, 10], on h, marked;
  - s (track 1): a motor vehicle, half-length 2 m, half-width 1 m, reference point at y = 2,
    heading east. Its gap to c along k is 48 − x, its offset 50 − x (x its reference point), so the
    fifty-foot zone (15.24 m) begins at x ≈ 32.76: x = 20 (gap 28 m) and x = 30 (gap 18 m) are
    outside it, x = 40 (gap 8 m) inside it;
  - devices: zone sign 30 (school_crossing, not an end), crossing warning signal 31, person
    directing traffic 32 (school crossing guard), each governing lane k unless stated.
  Instants every second from t = 0; the rule looks back (`since`, `rises`), so each witness's
  window is its whole trace.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_46_030_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_46_030_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayH : Structure := Build.rect 100 .highway (m (-50)) (m (-10)) (m 150) (m 20)

def laneK : Structure :=
  { Build.lane 10 [(m (-50), m 0), (m 150, m 0), (m 150, m 4), (m (-50), m 4)] Build.east
      with ways := some [100] }

def laneOther : Structure :=
  { Build.lane 11 [(m (-50), m 4), (m 150, m 4), (m 150, m 8), (m (-50), m 8)] Build.east
      with ways := some [100] }

def crosswalkC : Structure :=
  { Build.rect 20 .crosswalk (m 50) (m (-2)) (m 54) (m 10)
      with ways := some [100], marked := some true }

def structures : List Structure := [highwayH, laneK, laneOther, crosswalkC]

def zoneSign (kind : ZoneKind := .schoolCrossing) (isEnd : Bool := false)
    (governs : List RegionId := [10]) : Device :=
  Build.zoneSign 30 governs kind isEnd (some {})

def cws (active : Bool) (governs : List RegionId := [10]) : Device :=
  { Build.device 31 .crossingWarningSignal governs with active := some active }

def guard (ind : HumanIndication) (governs : List RegionId := [10]) : Device :=
  { Build.device 32 .humanDirection governs with
      humanRole := some .schoolCrossingGuard, humanIndication := some ind }

def vehicle (x : Int) (speed : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 2) Build.east (Units.metresPerSecond speed) (m 2, m 1, m 1)

/-- A trace of `n` scenes, s at `pos k` with speed `spd k`, devices `devs k`. -/
def run (n : Nat) (pos spd : Nat → Int) (devs : Nat → List Device) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [vehicle (pos k) (spd k)] structures (devs k)

/-- s drives at 10 m/s from x = 10 to x = 40: into the zone at the last instant, never at rest. -/
def drivePos (k : Nat) : Int := 10 + 10 * k
def driveSpd (_k : Nat) : Int := 10

def onDevices : List Device := [zoneSign, cws true]

/-- `forbid` (violated): s travels on lane k of highway h; a school_crossing zone sign and an active crossing warning signal govern k; crosswalk c on h lies ahead along k; s moves well above the halt speed tolerance from beyond the fifty-foot zone into it without coming to rest. -/
def forbidTrace : Trace := run 4 drivePos driveSpd fun _ => onDevices

/-- `permit` (compliant): Same scene; s comes to rest on k ahead of the fifty-foot zone and stays there while the warning is active. -/
def permitTrace : Trace :=
  run 4 (fun k => if k == 0 then 10 else 20) (fun k => if k == 0 then 10 else 0) fun _ => onDevices

/-- `idle` (not_applicable): Same scene, but the crossing warning signal is inactive and no person directing traffic governs k: no warning is given. -/
def idleTrace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign, cws false]

/-- `blind` (unknown): s moves into the fifty-foot zone without halting; what the crossing warning signal and the zone sign govern is not observed. -/
def blindTrace : Trace :=
  run 4 drivePos driveSpd fun _ =>
    [ { zoneSign with governs := [], governsObserved := false }
    , { cws true with governs := [], governsObserved := false } ]

/-- `purpose_device_instruction_on` (violated): As in forbid: the active crossing warning signal governing k is present while s crosses into the fifty-foot zone without halting. -/
def purpose_device_instruction_onTrace : Trace := run 4 drivePos driveSpd fun _ => onDevices

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the crossing warning signal and without any person directing traffic: s crosses into the zone and no warning is given. The paired purpose control requires this
    witness to hold no device at all, so the zone sign is absent too. -/
def purpose_device_instruction_offTrace : Trace := run 4 drivePos driveSpd fun _ => []

/-- `branch_1` (compliant): s halts at x = 20, outside the zone, under the warning, then proceeds
    into the zone while the warning continues. -/
def branch1Trace : Trace :=
  run 5 (fun k => match k with | 0 => 15 | 1 => 20 | 2 => 20 | 3 => 30 | _ => 40)
    (fun k => match k with | 0 => 5 | 1 => 0 | 2 => 0 | _ => 10) fun _ => onDevices

/-- `branch_2` (violated): no signal device; a school crossing guard governing k shows stop, and s
    drives into the zone without halting. -/
def branch2Trace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign, guard .stop]

/-- `branch_3` (not_applicable): the zone sign is a school sign, not a school_crossing sign. -/
def branch3Trace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign .school, cws true]

/-- `branch_4` (not_applicable): the school_crossing zone sign ends the zone. -/
def branch4Trace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign .schoolCrossing true, cws true]

/-- `branch_5` (violated): s halts outside the zone, but the warning lapses at the second instant
    (s still at rest) and is given again before s drives into the zone: the halt was not during the
    current warning. -/
def branch5Trace : Trace :=
  run 4 (fun k => match k with | 0 => 20 | 1 => 20 | 2 => 30 | _ => 40)
    (fun k => match k with | 0 => 0 | 1 => 0 | _ => 10)
    fun k => if k == 1 then [zoneSign, cws false] else onDevices

/-- `branch_6` (not_applicable): the guard governing k shows proceed; no signal device. -/
def branch6Trace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign, guard .proceed]

/-- `branch_7` (not_applicable): the active crossing warning signal governs the other lane only. -/
def branch7Trace : Trace := run 4 drivePos driveSpd fun _ => [zoneSign, cws true [11]]

/-- `branch_8` (not_applicable): the school_crossing sign governs the other lane only. -/
def branch8Trace : Trace :=
  run 4 drivePos driveSpd fun _ => [zoneSign .schoolCrossing false [11], cws true]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_46_030_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 5000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .notApplicable
  , witness "branch_7" branch7Trace .notApplicable
  , witness "branch_8" branch8Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_46_030_o1
