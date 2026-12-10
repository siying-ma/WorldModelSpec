/-
  Witnesses for NRS_484B_307_6a.

  Geometry (the witness's own figures): an eastbound approach lane c (region 10, x ∈ [-60, 0],
  y ∈ [0, 4]) and its left neighbour (region 11, y ∈ [4, 8]), both entering intersection x
  (region 30, x ∈ [0, 20], y ∈ [-8, 12]); an exit lane (region 12, x ∈ [20, 80], y ∈ [0, 4]) that
  enters no intersection. One traffic signal head (device 100) governs lane 10 (lane 11 in
  `purpose_device_instruction_off`). The subject, track 1, a motor vehicle 4 m long and 2 m wide,
  centred on y = 2, heading east; its centre's x is listed per observation, one second apart.
  Occupancy is derived from the footprint.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_6a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.lane 10 [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east
      (enters := some 30)
  , Build.lane 11 [(m (-60), m 4), (m 0, m 4), (m 0, m 8), (m (-60), m 8)] Build.east
      (enters := some 30)
  , Build.rect 30 .intersection (m 0) (m (-8)) (m 20) (m 12)
  , Build.lane 12 [(m 20, m 0), (m 80, m 0), (m 80, m 4), (m 20, m 4)] Build.east
      (entersNone := true) ]

def car (x v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

def Y : List SignalIndication := [.circularYellow]
def R : List SignalIndication := [.circularRed]
def G : List SignalIndication := [.circularGreen]

/-- A trace from per-observation steps (centre x, speed, head's indications); the head governs
    `governs`. -/
def traceOf (steps : List (Int × Int × List SignalIndication)) (governs : List RegionId)
    (withHead : Bool := true) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (x, v, sh) := steps.getD k (0, 0, [])
    Build.scene t (some 1) [car x v] structures
      (if withHead then [Build.signal 100 governs sh] else [])

/-- Car on c under yellow alone, then red, then its footprint straddles c and x (front at 1 m). -/
def enterOnRed : List (Int × Int × List SignalIndication) :=
  [ (-20, 10, Y), (-10, 10, R), (-1, 9, R) ]

/-- `forbid` (violated): A car on approach lane c faces the head governing c displaying circular_yellow alone; the head turns to circular_red and the car's footprint then enters x. -/
def forbidTrace : Trace := traceOf enterOnRed [10]

/-- `permit` (compliant): The car faces the steady yellow alone, the head turns to circular_red, and the car halts on c short of x. -/
def permitTrace : Trace :=
  traceOf [ (-20, 10, Y), (-10, 4, R), (-6, 0, R), (-6, 0, R) ] [10]

/-- `idle` (not_applicable): The head governing c displays circular_green throughout; the car enters x. -/
def idleTrace : Trace :=
  traceOf [ (-20, 10, G), (-10, 10, G), (-1, 9, G), (8, 9, G) ] [10]

/-- `blind` (unknown): The car faces a head turning from yellow to red and enters x, but which travel regions the head governs is not observed. -/
def blindTrace : Trace := traceOf enterOnRed [10]

/-- `purpose_device_instruction_on` (violated): A car on c faces the head governing c, which displays circular_yellow alone and then circular_red; the car's footprint enters x while the red is displayed. -/
def purpose_device_instruction_onTrace : Trace := traceOf enterOnRed [10]

/-- `purpose_device_instruction_off` (not_applicable): The same car enters x at the same moment, but the head that turned from yellow to red governs only the neighbouring lane and no head governs c.
    Built as the purpose control requires (`Build.purposeControls`, deviceInstruction): the same
    scenes with no device at all, so no head governs c. -/
def purpose_device_instruction_offTrace : Trace := traceOf enterOnRed [10] (withHead := false)

/-- `branch_1` (compliant): The car enters x while the head displays circular_yellow alone; the head turns red while the car is within x, and it leaves x without a new entry. -/
def branch_1Trace : Trace :=
  traceOf [ (-10, 9, Y), (-1, 9, Y), (1, 9, R), (10, 9, R), (19, 9, R), (30, 9, R) ] [10]

/-- `branch_2` (violated): The car faces the steady yellow alone on c; the head turns to circular_red and, between two observations, the car's footprint passes from c wholly into x, so at the entry it no longer overlaps c but left c at that observation. -/
def branch_2Trace : Trace :=
  traceOf [ (-20, 10, Y), (-3, 10, R), (3, 6, R) ] [10]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_6a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 3000
  , witness "idle" idleTrace .notApplicable 3000
  , witness "blind" blindTrace (.unknown []) 2000 ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated 2000
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable 2000
  , witness "branch_1" branch_1Trace .compliant 5000
  , witness "branch_2" branch_2Trace .violated 2000 ]

end TrafficSpecWitness.NRS_484B_307_6a
