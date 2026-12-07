/-
  Witnesses for LVMC_11_52_305_A.

  Geometry (the witness's own figures, none of them in the rule): a city street, the highway
  region 2 spanning x ∈ [-60, 60], y ∈ [-10, 10]; its eastbound lane 3 spans y ∈ [0, 4]. The subject
  (track 1) heads east on the lane's centre line y = 2. A 9 m vehicle has half-extents
  (4.5, 1.25, 1.5) m, well above twenty-four feet (7.3152 m); the passenger car 4.5 m, 1500 kg is
  below both twenty-four feet and eight thousand pounds (3628.7 kg). Three observations one second
  apart unless stated; doors closed is `doorsOpen := some []`. The city-limits and adjacency
  assumptions are declared in every scene; the essential-work fact is declared false unless a
  witness states otherwise.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_305_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_305_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) :=
  [("asm.within_city_limits", true), ("asm.street_adjacent_to_residence_school_or_park", true)]

def street : List Structure :=
  [ Build.rect 2 .highway (m (-60)) (m (-10)) (m 60) (m 10)
  , Build.rect 3 .lane (m (-60)) (m 0) (m 60) (m 4) ]

def commercialClasses : List RoadUserClass := [.truck, .commercialMotorVehicle]

def halfNine : Q × Q × Q := (cm 450, cm 125, cm 150)

/-- A vehicle of track 1 at x, heading east at speed v, doors as given. -/
def veh (classes : List RoadUserClass) (x : Q) (v : Q) (half : Q × Q × Q)
    (doors : List DoorSide := []) (mass : Option Q := none) : RoadUser :=
  let u := Build.withSignals (Build.user 1 classes (x, m 2) Build.east v half)
    (fun s => { s with doorsOpen := some doors })
  { u with unladenMass := mass }

def noWork : List DeclaredFact := [Build.fact "fact.essential_work_nearby" [1] false]

def sceneWith (t : Timestamp) (u : RoadUser) (devices : List Device := [])
    (facts : List DeclaredFact := noWork) : Scene :=
  Build.scene t (some 1) [u] street devices (assumptions := asms) (facts := facts)

/-- `forbid` (violated): A commercial vehicle (truck class with the commercial-vehicle aggregate), 9 m long, stands on a city street with its doors closed; the trace declares the city-limits and adjacency assumptions; no parking_permitted sign governs its lane, and the source holds a record that it has no essential work under way. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine)

/-- `permit` (compliant): The same 9 m commercial vehicle drives along the same street at 8 m/s, assumptions declared. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (veh commercialClasses (m (-8 + 8 * (k : Int))) (Units.metresPerSecond 8) halfNine)

/-- `idle` (not_applicable): A passenger car 4.5 m long with an unladen mass of 1500 kg, of no listed kind, stands on the same street. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh [.motorVehicle] (m 0) Q.zero (cm 225, cm 90, cm 75)
      (mass := some (Units.kilograms 1500)))

/-- `blind` (unknown): The 9 m commercial vehicle is at rest with doors closed, assumptions declared, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine)

/-- `branch_1` (not_applicable): The 9 m commercial vehicle stands with doors closed on the street, and the source declares fact.essential_work_nearby true for it (a repair crew working on the abutting property). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine)
      (facts := [Build.fact "fact.essential_work_nearby" [1] true])

/-- The parking_permitted sign governing lane 3, its legend stating no restriction. -/
def permitSign : Device :=
  { Build.sign 10 .regulatorySign [3] with
      code := some .parkingPermitted, conditions := some {}, position := some (m 10, m (-1)) }

/-- `branch_2` (not_applicable): A recreational vehicle 8 m long stands with doors closed in a lane governed by a parking_permitted regulatory sign whose conditions hold for it. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh [.motorVehicle] (m 0) Q.zero (cm 400, cm 125, cm 160)) [permitSign] []

/-- `branch_3` (violated): a commercial vehicle only 6 m long (under twenty-four feet) but with an
    unladen mass of 5000 kg (over eight thousand pounds) stands with doors closed. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero (cm 300, cm 125, cm 150)
      (mass := some (Units.kilograms 5000)))

/-- `branch_4` (violated): a vehicle combination tracked as one body, 15 m long, of no
    commercial class, stands with doors closed. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh [.vehicleCombination] (m 0) Q.zero (cm 750, cm 125, cm 200))

/-- `branch_5` (not_applicable): the 9 m commercial vehicle at rest with its curb door open,
    loading, for two seconds — well within the dwell time. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine [.curb])

/-- `branch_6` (compliant): the 9 m commercial vehicle at rest with its traffic-side door open for
    1400 s, past the dwell time: subsection (B) no longer lifts the duty, and a vehicle at rest
    with a door open is not standing. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 700) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine [.traffic])

/-- `purpose_standing_or_parking_halt` (violated): A 9 m commercial vehicle with doors closed is at rest on the city street, assumptions declared, no permitting sign, a record that it has no essential work under way. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (veh commercialClasses (m 0) Q.zero halfNine)

/-- `purpose_standing_or_parking_move` (compliant): The same vehicle in the same situation moves along the street at 4 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (veh commercialClasses (m (-4 + 4 * (k : Int))) (Units.metresPerSecond 4) halfNine)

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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_305_A
