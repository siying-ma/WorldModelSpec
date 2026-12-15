/-
  Witnesses for LVMC_11_16_020.

  Geometry (the witness's own figures, nowhere in the rule): one eastbound lane, region 10, the
  rectangle x ∈ [0, 200] m, y ∈ [0, 4] m. The subject, track 1, a motor vehicle of half-extent
  2 m × 1 m × 1 m, drives east along y = 2 m from x = 20 m, its position advancing by its speed
  each second; three instants, 0, 1 and 2 s. Occupancy is derived from the geometry: the subject
  overlaps the lane throughout.
  Devices: in `forbid`, `permit` and `blind` a zone sign of kind school (device 100) governs the
  lane; in `idle` a zone sign of kind speed_zone governs it instead (no school zone sign);
  `branch_1` has no device.
  The limit is 15 mph = 6.7056 m/s: 12 m/s and 10 m/s break it, 6 m/s keeps it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10

def lane : Structure := Build.rect laneId .lane (m 0) (m 0) (m 200) (m 4)

def subject (speed : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (20 + speed * (k : Int)), m 2) Build.east
    (Units.metresPerSecond speed) (m 2, m 1, m 1)

def schoolSign : Device := Build.zoneSign 100 [laneId] .school false

def speedZoneSign : Device := Build.zoneSign 100 [laneId] .speedZone false

def schoolHours : List (AsmId × Bool) :=
  [ ("asm.pupils_in_class_hours", true)
  , ("asm.school_session_day", true)
  , ("asm.on_school_grounds_or_parking_lot", false) ]

def zoneTrace (speed : Int) (devices : List Device) (asms : List (AsmId × Bool)) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject speed k] [lane] devices (assumptions := asms)

/-- `forbid` (violated): s travels at 12 m/s on a lane governed by a school zone sign; the trace declares asm.pupils_in_class_hours and asm.school_session_day. -/
def forbidTrace : Trace := zoneTrace 12 [schoolSign] schoolHours

/-- `permit` (compliant): as forbid, s travels at 6 m/s. -/
def permitTrace : Trace := zoneTrace 6 [schoolSign] schoolHours

/-- `idle` (not_applicable): s travels at 12 m/s on a lane no school zone sign governs (a speed-zone
    sign governs it); the trace declares asm.on_school_grounds_or_parking_lot false. -/
def idleTrace : Trace := zoneTrace 12 [speedZoneSign] schoolHours

/-- `blind` (unknown): as forbid, s's speed is not observed. -/
def blindTrace : Trace := zoneTrace 12 [schoolSign] schoolHours

/-- `branch_1` (violated): no school zone sign; the trace declares asm.on_school_grounds_or_parking_lot; s travels at 10 m/s. -/
def branch_1Trace : Trace :=
  zoneTrace 10 []
    [ ("asm.pupils_in_class_hours", false)
    , ("asm.school_session_day", false)
    , ("asm.on_school_grounds_or_parking_lot", true) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_16_020"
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
  , witness "branch_1" branch_1Trace .violated ]

end TrafficSpecWitness.LVMC_11_16_020
