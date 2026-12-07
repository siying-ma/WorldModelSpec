/-
  Witnesses for NRS_484B_363_4.

  Geometry (the witness's own figures, none of them in the rule): an eastbound two-lane carriageway,
  lane 10 (y ∈ [0, 4]) and lane 11 (y ∈ [4, 8]) from x = -20 to x = 200; in `idle` a third lane 12
  (y ∈ [8, 12]). Subject s (track 1) drives in lane 10 at y = 2; the other car b (track 2) drives in
  lane 11 at y = 6. Both bodies are 5 m long, 2 m wide (half-extent 2.5 × 1 × 0.75 m), heading east
  (cosine of the heading difference 1, above the reading's 0.9).
  Five instants, 1 s apart. In the passing scenes s starts at x = 0 at 15 m/s and b at x = 20 at
  5 m/s: s is wholly behind b at t = 0 and 1 s (front 2.5 / 17.5 vs b's rear 17.5 / 22.5),
  overlaps it at 2 s, and is wholly ahead at 3 s (rear 42.5 vs b's front 37.5): the pass.
  In `permit` s runs at 5 m/s, 20 m behind b throughout. In `branch_2` b stands at x = 30 at 0 m/s
  (below the 0.1 m/s tolerance) and s passes it at 3 s.
  Devices: zone sign 100 (school, not an end sign, legend read with no restriction) governing lanes
  10 and 11 (in `idle`, lane 12 only); in `branch_3` speed limit beacon 101 governing lanes 10 and
  11, not flashing. Declared: school session day and operating period true everywhere but
  `branch_4` (session day false); pupils in class true in `branch_3`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 250, m 1, cm 75)

def lane10 : Structure :=
  Build.lane 10 [(m (-20), m 0), (m 200, m 0), (m 200, m 4), (m (-20), m 4)] Build.east
    (left := some 11)
def lane11 : Structure :=
  Build.lane 11 [(m (-20), m 4), (m 200, m 4), (m 200, m 8), (m (-20), m 8)] Build.east
    (right := some 10)
def lane12 : Structure :=
  Build.lane 12 [(m (-20), m 8), (m 200, m 8), (m 200, m 12), (m (-20), m 12)] Build.east
    (right := some 11)

def schoolSign : Device := Build.zoneSign 100 [10, 11] .school false (some {})
def schoolSignElsewhere : Device := Build.zoneSign 100 [12] .school false (some {})
def darkBeacon : Device :=
  { Build.device 101 .speedLimitBeacon [10, 11] with flashing := some false }

def sessionAsms : List (AsmId × Bool) :=
  [("asm.school_session_day", true), ("asm.school_operation_half_hour_period", true)]

/-- s at x = x0 + v·k in lane 10; b at x = 20 + vb·k in lane 11. -/
def subjectAt (k : Nat) (v : Int) (x0 : Int := 0) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (x0 + v * (k : Int)), m 2) Build.east (Units.metresPerSecond v) ext
def otherAt (k : Nat) (v : Int) (x0 : Int := 20) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 + v * (k : Int)), m 6) Build.east (Units.metresPerSecond v) ext

def passingTrace (structures : List Structure) (devices : List Device)
    (asms : List (AsmId × Bool)) : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt k 15, otherAt k 5] structures devices
      (assumptions := asms)

/-- `forbid` (violated): Session day and operating period declared; no beacon; the zone sign's conditions hold; s, in a zone lane, comes up from wholly behind a moving car b travelling the same way in the adjacent lane and draws wholly ahead of it. -/
def forbidTrace : Trace := passingTrace [lane10, lane11] [schoolSign] sessionAsms

/-- `permit` (compliant): As forbid, but s stays behind b throughout. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt k 5, otherAt k 5] [lane10, lane11] [schoolSign]
      (assumptions := sessionAsms)

/-- `idle` (not_applicable): s passes b on a lane no school zone or school crossing zone sign governs. -/
def idleTrace : Trace :=
  passingTrace [lane10, lane11, lane12] [schoolSignElsewhere] sessionAsms

/-- `blind` (unknown): As forbid, but the bearing between s and b, their longitudinal overlap and their positions are unobserved, so whether s passes b is unknown. -/
def blindTrace : Trace := passingTrace [lane10, lane11] [schoolSign] sessionAsms

/-- `branch_1` (compliant): s drives through the zone with no other road user in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt k 15] [lane10, lane11] [schoolSign]
      (assumptions := sessionAsms)

/-- `branch_2` (compliant): As forbid, but b is parked at rest at the curb: b is not traveling. -/
def branch_2Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt k 15, otherAt k 0 30] [lane10, lane11] [schoolSign]
      (assumptions := sessionAsms)

/-- `branch_3` (not_applicable): A beacon governs the zone's lane, pupils in class declared, beacon not flashing: exception (c). -/
def branch_3Trace : Trace :=
  passingTrace [lane10, lane11] [schoolSign, darkBeacon]
    (sessionAsms ++ [("asm.pupils_in_class_hours", true)])

/-- `branch_4` (not_applicable): The trace declares a day on which the school is not in session: exception (a). -/
def branch_4Trace : Trace :=
  passingTrace [lane10, lane11] [schoolSign]
    [("asm.school_session_day", false), ("asm.school_operation_half_hour_period", true)]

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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.position", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_363_4
