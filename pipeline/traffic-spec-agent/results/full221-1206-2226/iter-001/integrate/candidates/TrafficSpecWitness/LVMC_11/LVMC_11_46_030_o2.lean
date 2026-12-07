/-
  Witnesses for LVMC_11_46_030_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - highway h (100): x 0…120 m, y −6…10 m.
  - lane k (101): x 0…120 m, y 0…4 m, direction east, on h.
  - crosswalk c (102): x 55…59 m, y 0…4 m, on h, across k.
  - devices: school_crossing zone sign (200, not an end sign) governing k; a school crossing guard
    (201) governing k, indication stop or proceed; a crossing warning signal (202) governing k,
    active.
  - s (track 1): a motor vehicle, half-length 2.5 m, heading east on k at y = 2 m, reference point
    from x = 45 m (front at 47.5 m, 7.5 m before c's near side, far below fifty feet = 15.24 m;
    offset to c +10 m). Instants 0, 200, 400 ms; it advances speed × 0.2 s per instant: at 5 m/s
    (drive) to x = 47 m (gap 5.5 m), at 1 m/s (creep) to x = 45.4 m, at rest it stays at 45 m.
    Halt tolerance 0.1 m/s: 5 m/s and 1 m/s break it by a wide margin, 0 keeps it.
  - branch_2: s from x = 20 m (front 22.5 m, gap 32.5 m > 15.24 m): outside the zone.
  - branch_3: s from x = 70 m, past the crosswalk (offset negative).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_46_030_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_46_030_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m 0) (m (-6)) (m 120) (m 10)

def laneK : Structure :=
  { Build.lane 101 [(m 0, m 0), (m 120, m 0), (m 120, m 4), (m 0, m 4)] Build.east with
    ways := some [100] }

def crosswalkC : Structure :=
  { Build.rect 102 .crosswalk (m 55) (m 0) (m 59) (m 4) with ways := some [100] }

def structures : List Structure := [highway, laneK, crosswalkC]

def zone (isEnd : Bool := false) : Device := Build.zoneSign 200 [101] .schoolCrossing isEnd

def guard (ind : HumanIndication) : Device :=
  { Build.device 201 .humanDirection [101] with
    humanRole := some .schoolCrossingGuard, humanIndication := some ind }

def warningSignal : Device :=
  { Build.device 202 .crossingWarningSignal [101] with active := some true }

/-- s at instant `k`, starting at `x0Cm` (cm), moving east at `speedCm` cm/s, 0.2 s per instant. -/
def vehicle (x0Cm : Int) (speedCm : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm (x0Cm + speedCm * (k : Int) / 5), m 2) Build.east (cm speedCm)
    (cm 250, cm 90, cm 75)

def mkTrace (x0Cm speedCm : Int) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1) [vehicle x0Cm speedCm k] structures devices

/-- `forbid` (violated): A school_crossing zone sign and a person directing stop govern lane k; crosswalk c on the same highway lies just ahead of s, well within fifty feet; s moves forward well above the halt speed tolerance. -/
def forbidTrace : Trace := mkTrace 4500 500 [zone, guard .stop]

/-- `permit` (compliant): Same scene; s stays at rest while the person directs stop. -/
def permitTrace : Trace := mkTrace 4500 0 [zone, guard .stop]

/-- `idle` (not_applicable): Same scene, but the person governing k now shows indication proceed: the warning has ended. -/
def idleTrace : Trace := mkTrace 4500 500 [zone, guard .proceed]

/-- `blind` (unknown): Same scene as forbid; the speed of s is not observed. -/
def blindTrace : Trace := mkTrace 4500 500 [zone, guard .stop]

/-- `stop_within_warned_crossing_zone_halt` (compliant): A school_crossing zone sign and an active crossing warning signal govern lane k; crosswalk c lies just ahead of s, within fifty feet; s is at rest. -/
def stop_within_warned_crossing_zone_haltTrace : Trace := mkTrace 4500 0 [zone, warningSignal]

/-- `stop_within_warned_crossing_zone_drive` (violated): The same situation; s moves toward the crosswalk at an ordinary urban speed. -/
def stop_within_warned_crossing_zone_driveTrace : Trace := mkTrace 4500 500 [zone, warningSignal]

/-- `stop_within_warned_crossing_zone_creep` (violated): The same situation; s creeps toward the crosswalk at a walking pace, still above the halt speed tolerance. -/
def stop_within_warned_crossing_zone_creepTrace : Trace := mkTrace 4500 100 [zone, warningSignal]

/-- `purpose_device_instruction_on` (violated): As in forbid: the person directing stop governs k while s moves within the zone. -/
def purpose_device_instruction_onTrace : Trace := mkTrace 4500 500 [zone, guard .stop]

/-- `purpose_device_instruction_off` (not_applicable): The same scene without the person directing traffic and without any crossing warning signal: s moves within the zone and no warning is given. -/
def purpose_device_instruction_offTrace : Trace := mkTrace 4500 500 []

/-- `branch_1` (not_applicable): an active crossing warning signal governs k, but the guard
    governing k has given the signal to go (d9): the duty is lifted while s moves. -/
def branch_1Trace : Trace := mkTrace 4500 500 [zone, warningSignal, guard .proceed]

/-- `branch_2` (not_applicable): guard directing stop, but s is well beyond fifty feet upstream. -/
def branch_2Trace : Trace := mkTrace 2000 500 [zone, guard .stop]

/-- `branch_3` (not_applicable): guard directing stop, but s is already past the crosswalk. -/
def branch_3Trace : Trace := mkTrace 7000 500 [zone, guard .stop]

/-- `branch_4` (not_applicable): the zone sign governing k ends the school_crossing zone. -/
def branch_4Trace : Trace := mkTrace 4500 500 [zone true, guard .stop]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_46_030_o2"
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
  , witness "stop_within_warned_crossing_zone_halt" stop_within_warned_crossing_zone_haltTrace .compliant
  , witness "stop_within_warned_crossing_zone_drive" stop_within_warned_crossing_zone_driveTrace .violated
  , witness "stop_within_warned_crossing_zone_creep" stop_within_warned_crossing_zone_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_46_030_o2
