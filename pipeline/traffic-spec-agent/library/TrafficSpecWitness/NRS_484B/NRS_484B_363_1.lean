/-
  Witnesses for NRS_484B_363_1.

  Geometry: one eastbound lane (region 10), x ∈ [0, 200] m, y ∈ [0, 4] m. The subject (track 1),
  a car (half-length 2 m, half-width 0.9 m) on the lane's centre line at x = 20 + 10·k m, three
  instants one second apart. A school zone sign (device 20, not an end sign) governs the lane;
  its legend reads Monday–Friday 07:00–17:00. Where a beacon appears it is device 30, governing
  the lane. Civil time is Monday 2026-12-07, 08:00 (inside the window) or 20:00 (outside it).
  Fast: 13 m/s (≈ 29 mph); slow: 4 m/s (≈ 9 mph); the text's bound is 15 mph ≈ 6.7 m/s.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def fast : Q := Units.metresPerSecond 13
def slow : Q := Units.metresPerSecond 4

def laneR : Structure := Build.rect 10 .lane (m 0) (m 0) (m 200) (m 4)

def schoolHours : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 1020 }] }

def zone : Device := Build.zoneSign 20 [10] .school false (some schoolHours)

def beacon (flashing : Bool) : Device :=
  { Build.device 30 .speedLimitBeacon [10] with flashing := some flashing }

def civil (minute : Nat) : CivilTime :=
  { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := minute }

def asms (session period pupils : Bool) : List (AsmId × Bool) :=
  [ ("asm.school_session_day", session)
  , ("asm.school_operation_half_hour_period", period)
  , ("asm.pupils_in_class_hours", pupils) ]

/-- The generic scene: the subject's speed, the devices, the civil minute, the declared assumptions. -/
def mkTrace (speed : Q) (devices : List Device) (minute : Nat)
    (assumptions : List (AsmId × Bool)) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (20 + 10 * (k : Int)), m 2) Build.east speed
          (m 2, cm 90, cm 75) ]
      [ laneR ]
      devices
      (env := { civilTime := some (civil minute) })
      (assumptions := assumptions)

/-- `forbid` (violated): The trace declares a school session day, an observation within the half-hour operating period and pupils in class; s, a car, drives in a lane governed by a school zone sign whose conditions hold at the civil time, no beacon governs the lane, and s's speed exceeds 15 miles per hour. -/
def forbidTrace : Trace := mkTrace fast [zone] 480 (asms true true true)

/-- `permit` (compliant): As forbid, but s drives through the zone at a speed below 15 miles per hour. -/
def permitTrace : Trace := mkTrace slow [zone] 480 (asms true true true)

/-- `idle` (not_applicable): s drives above 15 miles per hour in a lane that no school zone sign governs. -/
def idleTrace : Trace := mkTrace fast [] 480 (asms true true true)

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := mkTrace fast [zone] 480 (asms true true true)

/-- `branch_1` (not_applicable): A speed limit beacon governs the zone's lane, the trace declares pupils in class, the beacon is not flashing, and s exceeds 15 miles per hour: exception (c). -/
def branch_1Trace : Trace := mkTrace fast [zone, beacon false] 480 (asms true true true)

/-- `branch_2` (violated): A speed limit beacon governs the zone's lane and is flashing, the trace declares session day and operating period, and s exceeds 15 miles per hour. -/
def branch_2Trace : Trace := mkTrace fast [zone, beacon true] 480 (asms true true true)

/-- `branch_3` (not_applicable): No beacon governs the zone's lane and the civil time falls outside the zone sign's time windows, so its conditions do not hold: exception (d). -/
def branch_3Trace : Trace := mkTrace fast [zone] 1200 (asms true true true)

/-- `branch_4` (not_applicable): The trace declares that the observations fall on a day on which school is not in session: exception (a). -/
def branch_4Trace : Trace := mkTrace fast [zone] 480 (asms false true true)

/-- `branch_5` (not_applicable): The trace declares the observations outside the period from a half hour before school is in operation to a half hour after: exception (b). -/
def branch_5Trace : Trace := mkTrace fast [zone] 480 (asms true false true)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_363_1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_363_1
