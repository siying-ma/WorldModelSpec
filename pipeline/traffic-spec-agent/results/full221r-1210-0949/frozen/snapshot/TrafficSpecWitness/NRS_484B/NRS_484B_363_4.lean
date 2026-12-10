/-
  Witnesses for NRS_484B_363_4.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a two-lane street
  running east, lane 10 (y 0..4, the passing lane) and lane 11 (y -4..0, the curb lane), x 0..300.
  Four observations one second apart (k = 0..3). s (track 1, a motor vehicle, 4 m long, 2 m wide)
  runs east in lane 10 at 15 m/s from x = 10 (x = 10 + 15k, y = 2). b (track 2, a motor vehicle of
  the same size) runs east in lane 11 at 5 m/s from x = 30 (x = 30 + 5k, y = -2); at k = 0 s lies
  wholly behind b (a 16 m gap between the projections), at k = 1, 2 the bodies overlap along the
  heading, at k = 3 b lies wholly behind s (a 6 m gap): s draws ahead of b at k = 3. Speeds are far
  from p.halt_speed_tolerance (0.1 m/s) and the headings are equal (cosine 1 > 0.9).
  In branch_5, b stands at the curb at x = 40, y = -2, speed 0 (at rest).
  The zone sign (device 100, kind school) governs both lanes; its legend reads weekdays 07:00–16:00;
  the civil time is Tuesday 08:00 (conditions hold) or 20:00 (branch_3, conditions do not hold).
  The beacon (device 200) governs both lanes in branch_1 (not flashing) and branch_2 (flashing).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfExt : Q × Q × Q := (m 2, m 1, m 1)

def lanes : List Structure :=
  [ Build.rect 10 .lane (m 0) (m 0) (m 300) (m 4)
  , Build.rect 11 .lane (m 0) (m (-4)) (m 300) (m 0) ]

def subjectAt (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (10 + 15 * (k : Int)), m 2) Build.east (Units.metresPerSecond 15) halfExt

def movingOtherAt (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (30 + 5 * (k : Int)), m (-2)) Build.east (Units.metresPerSecond 5) halfExt

def parkedOther : RoadUser :=
  Build.user 2 [.motorVehicle] (m 40, m (-2)) Build.east (Units.metresPerSecond 0) halfExt

def schoolHours : Conditions :=
  { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 960 }] }

def schoolSign : Device := Build.zoneSign 100 [10, 11] .school false (some schoolHours)

def blindSchoolSign : Device := { schoolSign with governs := [], governsObserved := false }

def beacon (flashing : Bool) : Device :=
  { Build.device 200 .speedLimitBeacon [10, 11] with flashing := some flashing }

def envAt (minute : Nat) : Env :=
  { civilTime := some { year := 2026, month := 3, day := 10, weekday := 1, minuteOfDay := minute } }

def schoolDeclared : List (AsmId × Bool) :=
  [("asm.school_session_day", true), ("asm.school_operation_half_hour_period", true)]

/-- The common trace: s and the other road users at step k, the devices, the civil minute, the
    declarations. -/
def passTrace (others : Nat → List RoadUser) (devices : List Device) (minute : Nat)
    (asms : List (AsmId × Bool)) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (subjectAt k :: others k) lanes devices
      (env := envAt minute) (assumptions := asms)

def withMoving : Nat → List RoadUser := fun k => [movingOtherAt k]

/-- `forbid` (violated): The trace declares a school session day and the school operation period; s, a vehicle, travels in a lane governed by a school zone sign whose conditions hold, no beacon governing it; another vehicle b moves the same way ahead of s; s comes up from wholly behind b and draws ahead until b lies wholly behind s, all within the zone. -/
def forbidTrace : Trace := passTrace withMoving [schoolSign] 480 schoolDeclared

/-- `permit` (compliant): Same zone and declarations; s travels through the zone alone, no other road user in the scene. -/
def permitTrace : Trace := passTrace (fun _ => []) [schoolSign] 480 schoolDeclared

/-- `idle` (not_applicable): s draws ahead of a moving vehicle b on a street that no school or school_crossing zone sign governs. -/
def idleTrace : Trace := passTrace withMoving [] 480 schoolDeclared

/-- `blind` (unknown): s draws ahead of b as in forbid, but the source does not observe which travel regions the zone sign governs, so whether s is in the zone is unknown. -/
def blindTrace : Trace := passTrace withMoving [blindSchoolSign] 480 schoolDeclared

/-- `branch_1` (not_applicable): A speed limit beacon governs the zone, the trace declares the pupils' class hours, and the beacon is not flashing; s draws ahead of b within the zone (exception (c)). -/
def branch_1Trace : Trace :=
  passTrace withMoving [schoolSign, beacon false] 480 (schoolDeclared ++ [("asm.pupils_in_class_hours", true)])

/-- `branch_2` (violated): A speed limit beacon governs the zone, the class hours are declared, and the beacon is flashing; s draws ahead of b within the zone. -/
def branch_2Trace : Trace :=
  passTrace withMoving [schoolSign, beacon true] 480 (schoolDeclared ++ [("asm.pupils_in_class_hours", true)])

/-- `branch_3` (not_applicable): No beacon governs the zone and the zone sign's posted times do not cover the observation (its conditions do not hold); s draws ahead of b (exception (d)). -/
def branch_3Trace : Trace := passTrace withMoving [schoolSign] 1200 schoolDeclared

/-- `branch_4` (not_applicable): The trace declares that the observation falls on a day the school is not in session; s draws ahead of b in the zone (exception (a)). -/
def branch_4Trace : Trace :=
  passTrace withMoving [schoolSign] 480
    [("asm.school_session_day", false), ("asm.school_operation_half_hour_period", true)]

/-- `branch_5` (compliant): In the zone, with the declarations of forbid, s draws ahead of a vehicle b parked at rest at the curb: b is not traveling. -/
def branch_5Trace : Trace := passTrace (fun _ => [parkedOther]) [schoolSign] 480 schoolDeclared

/-- `branch_6` (not_applicable): as forbid, but the trace declares the observation outside the
    school operation period widened by a half hour at each end (exception (b)). -/
def branch_6Trace : Trace :=
  passTrace withMoving [schoolSign] 480
    [("asm.school_session_day", true), ("asm.school_operation_half_hour_period", false)]

/-- `branch_7` (violated): a flashing beacon governs the zone and the class hours are declared,
    while the sign's posted times do not cover the observation; the zone is designated by a beacon,
    so exception (d) does not reach it, and s draws ahead of b. -/
def branch_7Trace : Trace :=
  passTrace withMoving [schoolSign, beacon true] 1200 (schoolDeclared ++ [("asm.pupils_in_class_hours", true)])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_363_4"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated ]

end TrafficSpecWitness.NRS_484B_363_4
