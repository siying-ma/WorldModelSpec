/-
  Witnesses for NRS_484B_363_2.

  Geometry: two eastbound lanes, 300 m long and 4 m wide: lane 10 (y ∈ [-2, 2]) and lane 11
  (y ∈ [2, 6]). The subject, track 1, is a 4 m × 2 m body heading east, at y = 0 (inside lane 10
  only) or, in branch_8, at y = 4 (inside lane 11 only); it is at x = 20, 30, 40 at the three
  instants t = 0, 1, 2 s. A fast subject drives at 15 m/s (about 33.6 mph, well above 25 mph =
  11.176 m/s); a slow one at 8 m/s (about 17.9 mph).
  Devices: 100, a school crossing zone sign governing lane 10 (legend unconditional); 101, a speed
  limit beacon governing lane 10 (flashing or not); 102, a school zone sign governing lane 10
  whose legend is weekdays 07:00–08:00 (not holding at the civil time) or weekdays 07:00–13:00
  (holding). The civil time is Monday 7 December 2026, 12:00.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def lane10 : Structure :=
  Build.lane 10 [(m 0, m (-2)), (m 300, m (-2)), (m 300, m 2), (m 0, m 2)] Build.east
def lane11 : Structure :=
  Build.lane 11 [(m 0, m 2), (m 300, m 2), (m 300, m 6), (m 0, m 6)] Build.east

def crossingSign (isEnd : Bool := false) : Device :=
  Build.zoneSign 100 [10] .schoolCrossing isEnd (some {})

def beacon (fl : Bool) : Device :=
  { Build.device 101 .speedLimitBeacon [10] with flashing := some fl }

/-- A school zone sign whose legend window is weekdays 07:00 to `endMinute`. -/
def schoolSign (endMinute : Nat) (isEnd : Bool := false) : Device :=
  Build.zoneSign 102 [10] .school isEnd
    (some { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := endMinute }] })

def monNoon : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 720 } }

def asms (day period pupils : Bool) : List (AsmId × Bool) :=
  [ ("asm.school_session_day", day)
  , ("asm.school_operation_half_hour_period", period)
  , ("asm.pupils_in_class_hours", pupils) ]

def allAsm : List (AsmId × Bool) := asms true true true

def fast : Q := Units.metresPerSecond 15
def slow : Q := Units.metresPerSecond 8

def mk (speed : Q) (devices : List Device) (decl : List (AsmId × Bool))
    (classes : List RoadUserClass := [.motorVehicle]) (y : Int := 0) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 classes (m (20 + 10 * (k : Int)), m y) Build.east speed (m 2, m 1, cm 75) ]
      [ lane10, lane11 ]
      devices (env := monNoon) (assumptions := decl)

/-- `forbid` (violated): The trace declares a school session day, the half-hour operating period and pupils in class; s, a car, drives in a lane governed by a school crossing zone sign whose conditions hold, no beacon governs the lane, and s's speed exceeds 25 miles per hour. -/
def forbidTrace : Trace := mk fast [crossingSign] allAsm

/-- `permit` (compliant): As forbid, but s drives through the crossing zone below 25 miles per hour. -/
def permitTrace : Trace := mk slow [crossingSign] allAsm

/-- `idle` (not_applicable): s drives above 25 miles per hour in a lane governed only by a school zone sign of kind school, no school crossing zone sign governing it. -/
def idleTrace : Trace := mk fast [schoolSign 780] allAsm

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := mk fast [crossingSign] allAsm

/-- `branch_1` (not_applicable): A speed limit beacon governs the crossing zone's lane, the trace declares pupils in class, and the beacon is not flashing: exception (c). -/
def branch_1Trace : Trace := mk fast [crossingSign, beacon false] allAsm

/-- `branch_2` (violated): A beacon governs the crossing zone's lane and is flashing; session day and operating period declared; s exceeds 25 miles per hour. -/
def branch_2Trace : Trace := mk fast [crossingSign, beacon true] allAsm

/-- `branch_3` (not_applicable): No beacon governs the lane; the lane is governed by both the crossing zone sign and a school zone sign, and the school zone sign's conditions do not hold at the civil time: exception (d). -/
def branch_3Trace : Trace := mk fast [crossingSign, schoolSign 480] allAsm

/-- `branch_4` (not_applicable): The trace declares a day on which school is not in session: exception (a). -/
def branch_4Trace : Trace := mk fast [crossingSign] (asms false true true)

/-- `branch_5` (not_applicable): The trace declares the observations outside the half-hour operating period: exception (b). -/
def branch_5Trace : Trace := mk fast [crossingSign] (asms true false true)

/-- `branch_6` (violated): A beacon governs the lane and is not flashing, but the trace declares pupils not in class: exception (c) does not hold; s exceeds 25 mph. -/
def branch_6Trace : Trace := mk fast [crossingSign, beacon false] (asms true true false)

/-- `branch_7` (not_applicable): The school crossing zone sign governing the lane is an end sign. -/
def branch_7Trace : Trace := mk fast [crossingSign true] allAsm

/-- `branch_8` (not_applicable): s drives fast in lane 11, which the crossing zone sign does not govern. -/
def branch_8Trace : Trace := mk fast [crossingSign] allAsm (y := 4)

/-- `branch_9` (not_applicable): s is a bicycle, no motor vehicle, fast in the crossing zone. -/
def branch_9Trace : Trace := mk fast [crossingSign] allAsm (classes := [.bicycle])

/-- `branch_10` (violated): No beacon; a school zone sign governs the lane and its conditions hold at the civil time: exception (d) does not hold; s exceeds 25 mph. -/
def branch_10Trace : Trace := mk fast [crossingSign, schoolSign 780] allAsm

/-- `branch_11` (violated): No beacon; the school zone sign governing the lane, whose conditions do not hold, is an end sign: exception (d) does not hold; s exceeds 25 mph. -/
def branch_11Trace : Trace := mk fast [crossingSign, schoolSign 480 true] allAsm

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_363_2"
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
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated ]

end TrafficSpecWitness.NRS_484B_363_2
