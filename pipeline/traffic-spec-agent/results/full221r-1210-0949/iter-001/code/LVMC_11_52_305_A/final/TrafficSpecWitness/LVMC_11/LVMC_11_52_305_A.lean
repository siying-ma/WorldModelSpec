/-
  Witnesses for LVMC_11_52_305_A.

  Geometry: one highway (region 1) spanning x ∈ [-60, 60] m, y ∈ [-10, 10] m, with an eastbound lane
  (region 2) at y ∈ [-4, 0] m. The subject (track 1) is centred at y = -2 m heading east. A
  commercial truck is 9 m long (half-length 4.5 m) and 12000 kg unladen; the van of `blind` is 6 m
  long with no recorded mass; the passenger car of `idle` is 4.5 m long and 1500 kg; the trailer of
  `branch_2` is 8 m long and 3000 kg. Traces are 3 observations at 1 s unless noted: the loading
  witnesses use 60 s spacing (3 minutes, `branch_1`) and 1000 s spacing (2000 s at rest with a door
  open, `branch_4`). The scenes declare `asm.within_city_limits` and `asm.in_residence_district`
  (true unless noted) and `fact.essential_work_nearby` for the subject. Every figure here is the
  witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_305_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_305_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 1 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def lane : Structure := Build.rect 2 .lane (m (-60)) (m (-4)) (m 60) (m 0)
def structures : List Structure := [highway, lane]

def truckClasses : List RoadUserClass := [.truck, .commercialMotorVehicle, .motorVehicle]

/-- A road user with its doors observed and its unladen mass set. -/
def body (classes : List RoadUserClass) (x : Q) (speed : Q) (halfLen : Q) (mass : Option Q)
    (doors : List DoorSide) (y : Q := m (-2)) : RoadUser :=
  let u := Build.user 1 classes (x, y) Build.east speed (halfLen, cm 125, cm 150)
  let u := Build.withSignals u fun g => { g with doorsOpen := some doors }
  { u with unladenMass := mass }

def truck (x : Q) (speed : Q) (doors : List DoorSide := []) (y : Q := m (-2)) : RoadUser :=
  body truckClasses x speed (cm 450) (some (Units.kilograms 12000)) doors y

def asmDefault : List (AsmId × Bool) :=
  [("asm.within_city_limits", true), ("asm.in_residence_district", true)]

def essential (v : Bool) : List DeclaredFact := [Build.fact "fact.essential_work_nearby" [1] v]

def sceneOf (t : Timestamp) (u : RoadUser) (devices : List Device := [])
    (asms : List (AsmId × Bool) := asmDefault) (work : Bool := false) : Scene :=
  Build.scene t (some 1) [u] structures devices (assumptions := asms) (facts := essential work)

/-- `forbid` (violated): A commercial-vehicle truck 9 m long stands at rest with doors closed on a highway; the trace declares asm.within_city_limits and asm.in_residence_district; no sign governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (truck Q.zero Q.zero)

/-- `permit` (compliant): The same truck on the same street drives along at 8 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (truck (m (-20 + 8 * (k : Int))) (Units.metresPerSecond 8))

/-- `idle` (not_applicable): A passenger car of no commercial, trailer or combination class, 4.5 m long and 1500 kg unladen, stands at rest on the same street. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (body [.motorVehicle] Q.zero Q.zero (cm 225) (some (Units.kilograms 1500)) [])

/-- `blind` (unknown): A commercial-vehicle van 6 m long whose unladen mass is not recorded stands at rest with doors closed on the street in a declared residence district. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (body [.commercialMotorVehicle, .motorVehicle] Q.zero Q.zero (cm 300) none [])

/-- `branch_1` (not_applicable): The 9 m commercial truck has been at rest for 3 minutes with its curb-side door open (B(1)). -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t => sceneOf t (truck Q.zero Q.zero [.curb])

/-- `branch_2` (violated): A trailer tracked on its own, 8 m long and of no commercial class, stands at rest on the street in a declared residence district. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (body [.trailer] Q.zero Q.zero (cm 400) (some (Units.kilograms 3000)) [])

/-- `branch_3` (not_applicable): The 9 m commercial truck stands at rest while the source declares fact.essential_work_nearby true for it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (truck Q.zero Q.zero) (work := true)

/-- `purpose_standing_or_parking_halt` (violated): The 9 m commercial truck is at rest with its doors closed on the street of a declared residence district. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (truck Q.zero Q.zero)

/-- `purpose_standing_or_parking_move` (compliant): On the same street the truck moves at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (truck (m (3 * (k : Int))) (Units.metresPerSecond 3))

/-- `branch_4` (compliant): The 9 m commercial truck has been at rest 2000 s with its traffic-side
    door open: past the dwell time the loading exception no longer lifts the duty, and a halt with a
    door open is not standing. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1000) fun _k t => sceneOf t (truck Q.zero Q.zero [.traffic])

/-- `branch_5` (not_applicable): The 9 m commercial truck stands in a lane governed by an
    unconditional parking_permitted sign. -/
def permitSign : Device :=
  { Build.sign 1 .regulatorySign [2] with code := some .parkingPermitted, conditions := some {} }

def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (truck Q.zero Q.zero) [permitSign]

/-- `branch_6` (violated): A vehicle combination tracked as one body, 15 m long, stands at rest. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (body [.vehicleCombination] Q.zero Q.zero (cm 750) (some (Units.kilograms 9000)) [])

/-- `branch_7` (violated): The 9 m truck stands at rest on a street declared outside a residence
    district but adjacent to a public school or park. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (truck Q.zero Q.zero)
      (asms := [("asm.within_city_limits", true), ("asm.in_residence_district", false),
                ("asm.adjacent_to_public_school_or_park", true)])

/-- `branch_8` (violated): A commercial van 6 m long and 4000 kg unladen stands at rest. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (body [.commercialMotorVehicle, .motorVehicle] Q.zero Q.zero (cm 300)
      (some (Units.kilograms 4000)) [])

/-- `branch_9` (not_applicable): The 9 m truck stands at rest in a scene declared outside city limits. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t (truck Q.zero Q.zero)
      (asms := [("asm.within_city_limits", false), ("asm.in_residence_district", true)])

/-- `branch_10` (not_applicable): The 9 m truck stands at rest off the highway, on private ground. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t (truck Q.zero Q.zero (y := m 30))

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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_305_A
