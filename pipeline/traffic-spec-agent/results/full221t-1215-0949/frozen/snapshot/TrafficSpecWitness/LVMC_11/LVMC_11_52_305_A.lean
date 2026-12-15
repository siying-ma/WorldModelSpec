/-
  Witnesses for LVMC_11_52_305_A.

  Geometry (the witness's own figures, none of them in the rule): a highway (region 100) spanning
  x ∈ [-60, 60] m, y ∈ [-10, 10] m, with an eastbound lane (region 101) at y ∈ [-5, 0] m. The
  subject (track 1) heads east with its reference point at y = -2.5 m, inside the lane and the
  highway; occupancy is derived from the footprint. Bodies: a commercial truck 9 m long and
  3000 kg unladen (so the length alone decides p12/p13; 24 ft = 7.3152 m, 8000 lb ≈ 3628.7 kg), a
  commercial van 6 m long (5000 kg, or unrecorded in `blind`), a vehicle combination 15 m long and
  9000 kg, a passenger car 4.5 m and 1500 kg, a non-commercial truck 9 m.
  Every scene declares asm.within_city_limits, and by default asm.in_residence_district true and
  asm.adjacent_to_public_school_or_park false, and fact.essential_work_nearby false for track 1
  (true in branch_3). Doors are recorded closed (`some []`) unless a curb-side door is open.
  Instants: 3 scenes 1 s apart, except branch_1 (90 s apart: at rest 0 to 180 s, within the
  1200 s dwell) and branch_8 (700 s apart: at rest 0 to 1400 s, past the dwell at the last one).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_305_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_305_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def lane : Structure := Build.rect 101 .lane (m (-60)) (m (-5)) (m 60) (m 0)

def laneY : Q := cm (-250)

/-- A road user heading east along the lane at `x`, with its classes, half-length, unladen mass
    and open doors. -/
def body (classes : List RoadUserClass) (x : Q) (speed : Q) (halfLen : Q) (mass : Option Q)
    (doors : List DoorSide := []) : RoadUser :=
  { Build.user 1 classes (x, laneY) Build.east speed (halfLen, cm 125, cm 175) with
      unladenMass := mass
      sig := { doorsOpen := some doors } }

def commercialTruckClasses : List RoadUserClass := [.truck, .motorVehicle, .commercialMotorVehicle]

/-- The commercial truck, 9 m long, 3000 kg unladen. -/
def truck (x speed : Q) (doors : List DoorSide := []) : RoadUser :=
  body commercialTruckClasses x speed (cm 450) (some (Units.kilograms 3000)) doors

def residence : List (AsmId × Bool) :=
  [("asm.within_city_limits", true), ("asm.in_residence_district", true),
   ("asm.adjacent_to_public_school_or_park", false)]

def nearSchoolOrPark : List (AsmId × Bool) :=
  [("asm.within_city_limits", true), ("asm.in_residence_district", false),
   ("asm.adjacent_to_public_school_or_park", true)]

def street (t : Timestamp) (u : RoadUser) (devices : List Device := [])
    (asms : List (AsmId × Bool) := residence) (work : Bool := false) (env : Env := {}) : Scene :=
  Build.scene t (some 1) [u] [highway, lane] devices (env := env) (assumptions := asms)
    (facts := [Build.fact "fact.essential_work_nearby" [1] work])

/-- `forbid` (violated): A commercial-vehicle truck 9 m long stands at rest with doors closed on a highway; the trace declares asm.within_city_limits and asm.in_residence_district; no sign governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => street t (truck Q.zero Q.zero)

/-- `permit` (compliant): The same truck on the same street drives along at 8 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    street t (truck (m (-20 + 8 * (k : Int))) (Units.metresPerSecond 8))

/-- `idle` (not_applicable): A passenger car of no commercial, trailer or combination class, 4.5 m long and 1500 kg unladen, stands at rest on the same street. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (body [.motorVehicle] Q.zero Q.zero (cm 225) (some (Units.kilograms 1500)))

/-- `blind` (unknown): A commercial-vehicle van 6 m long whose unladen mass is not recorded stands at rest with doors closed on the street in a declared residence district. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (body [.motorVehicle, .commercialMotorVehicle] Q.zero Q.zero (cm 300) none)

/-- `branch_1` (not_applicable): The 9 m commercial truck has been at rest for 3 minutes with its curb-side door open (B(1)). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 90) fun _k t => street t (truck Q.zero Q.zero [.curb])

/-- `branch_2` (violated): A vehicle combination tracked as one body (a pickup drawing a utility trailer), 15 m long and 9000 kg unladen, of no commercial class, stands at rest with doors closed on the street in a declared residence district within city limits; no sign governs its lane. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (body [.vehicleCombination] Q.zero Q.zero (cm 750) (some (Units.kilograms 9000)))

/-- `branch_3` (not_applicable): The 9 m commercial truck stands at rest while the source declares fact.essential_work_nearby true for it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => street t (truck Q.zero Q.zero) (work := true)

/-- `branch_4` (violated): the 9 m commercial truck at rest, doors closed, on a street declared
    not in a residence district but adjacent to a public school or park, within city limits. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (truck Q.zero Q.zero) (asms := nearSchoolOrPark)

/-- `branch_5` (violated): a commercial van 6 m long (under 24 ft) but 5000 kg unladen (over
    8000 lb) at rest, doors closed: the weight alone brings it under the duty. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (body [.motorVehicle, .commercialMotorVehicle] Q.zero Q.zero (cm 300)
      (some (Units.kilograms 5000)))

/-- A parking_permitted regulatory sign with no restriction on its legend, governing the lane. -/
def permitSign : Device :=
  { Build.sign 50 .regulatorySign [101] with
      code := some .parkingPermitted
      conditions := some {} }

def tuesdayMorning : Env :=
  { civilTime := some { year := 2026, month := 3, day := 10, weekday := 1, minuteOfDay := 600 } }

/-- `branch_6` (not_applicable): the 9 m commercial truck at rest, doors closed, in a lane a
    posted parking_permitted sign with no restriction governs (p2). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (truck Q.zero Q.zero) (devices := [permitSign]) (env := tuesdayMorning)

/-- `branch_7` (not_applicable): a 9 m truck of no commercial, trailer or combination class at
    rest, doors closed, on the street. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    street t (body [.truck, .motorVehicle] Q.zero Q.zero (cm 450) (some (Units.kilograms 3000)))

/-- `branch_8` (compliant): the 9 m commercial truck at rest with its curb-side door open for
    1400 s, past the loading dwell: the exception lapses, and a halt with a door open is not
    standing. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 700) fun _k t => street t (truck Q.zero Q.zero [.curb])

/-- `purpose_standing_or_parking_halt` (violated): The 9 m commercial truck is at rest with its doors closed on the street of a declared residence district. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => street t (truck Q.zero Q.zero)

/-- `purpose_standing_or_parking_move` (compliant): On the same street the truck moves at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    street t (truck (m (3 * (k : Int))) (Units.metresPerSecond 3))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_305_A"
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
  , witness "blind" blindTrace (.unknown []) ["ru.unladen_mass"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_305_A
