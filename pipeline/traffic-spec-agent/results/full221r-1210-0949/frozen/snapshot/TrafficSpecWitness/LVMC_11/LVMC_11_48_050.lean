/-
  Witnesses for LVMC_11_48_050.

  Geometry: a highway region 10, x ∈ [-60, 60] m, y ∈ [-10, 10] m, carrying an eastbound lane 11,
  y ∈ [-2, 2] m. The subject (track 1, a truck) is 12 m long, 2.5 m wide, centred on y = 0 and
  starting at x = -20 m, heading east; it advances by its speed each second. Three observations,
  one second apart. A regulatory sign 20 of code no_parking governs the lane in every scene (so the
  sign-code leaf decides in the base scenes); in `branch_1` the sign is of code truck_route.
  Unladen mass 20000 lb (heavy) or 4000 lb (light, `idle`). Speeds: drive 10 m/s, creep 1 m/s
  (still above the 0.1 m/s tolerance by tenfold), halt 0. Every scene declares the city,
  residence-district and night-hours assumptions true and the permit fact false (true in
  `branch_2`). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_48_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_48_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def heavyMass : Q := Units.pounds 20000
def lightMass : Q := Units.pounds 4000

def driveSpeed : Q := Units.metresPerSecond 10
def creepSpeed : Q := Units.metresPerSecond 1
def haltSpeed : Q := Q.zero

/-- The subject at observation `k`, moving east at `speed`. -/
def vehicle (mass : Option Q) (speed : Q) (k : Nat) : RoadUser :=
  { Build.user 1 [.truck] (Q.add (m (-20)) (Q.mul speed (Q.ofInt (Int.ofNat k))), m 0)
      Build.east speed (m 6, cm 125, cm 175)
    with unladenMass := mass }

def structures : List Structure :=
  [ Build.rect 10 .highway (m (-60)) (m (-10)) (m 60) (m 10)
  , Build.rect 11 .lane (m (-60)) (m (-2)) (m 60) (m 2) ]

def signOf (code : SignCode) : Device :=
  { Build.sign 20 .regulatorySign [11] with code := some code, conditions := some {} }

def asms : List (AsmId × Bool) :=
  [ ("asm.within_city_limits", true)
  , ("asm.in_residence_district", true)
  , ("asm.between_seven_pm_and_six_am", true) ]

def sceneTrace (mass : Option Q) (speed : Q) (code : SignCode) (permit : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle mass speed k ]
      structures
      [ signOf code ]
      (assumptions := asms)
      (facts := [Build.fact "fact.special_movement_permit" [1] permit])

/-- `forbid` (violated): s, a vehicle whose recorded unladen mass is well above eight thousand pounds, moves well above the halt speed tolerance on a lane of a highway no truck_route sign governs; the trace declares the city, residence-district and night-hours assumptions; the source declares fact.special_movement_permit false for s. -/
def forbidTrace : Trace := sceneTrace (some heavyMass) driveSpeed .noParking false

/-- `permit` (compliant): Same scene; s is at rest. -/
def permitTrace : Trace := sceneTrace (some heavyMass) haltSpeed .noParking false

/-- `idle` (not_applicable): Same scene; the recorded unladen mass of s is well below eight thousand pounds. -/
def idleTrace : Trace := sceneTrace (some lightMass) driveSpeed .noParking false

/-- `blind` (unknown): Same scene as forbid; the unladen mass of s is not recorded. -/
def blindTrace : Trace := sceneTrace none driveSpeed .noParking false

/-- `branch_1` (not_applicable): Same scene as forbid, but the lane s occupies is governed by a truck_route regulatory sign. -/
def branch_1Trace : Trace := sceneTrace (some heavyMass) driveSpeed .truckRoute false

/-- `branch_2` (not_applicable): Same scene as forbid, but the source declares fact.special_movement_permit true for s. -/
def branch_2Trace : Trace := sceneTrace (some heavyMass) driveSpeed .noParking true

/-- `stop_heavy_vehicle_on_residence_street_at_night_halt` (compliant): s at rest. -/
def stop_heavy_vehicle_on_residence_street_at_night_haltTrace : Trace :=
  sceneTrace (some heavyMass) haltSpeed .noParking false

/-- `stop_heavy_vehicle_on_residence_street_at_night_drive` (violated): s drives at an ordinary urban speed. -/
def stop_heavy_vehicle_on_residence_street_at_night_driveTrace : Trace :=
  sceneTrace (some heavyMass) driveSpeed .noParking false

/-- `stop_heavy_vehicle_on_residence_street_at_night_creep` (violated): s creeps at a walking pace, still above the halt speed tolerance. -/
def stop_heavy_vehicle_on_residence_street_at_night_creepTrace : Trace :=
  sceneTrace (some heavyMass) creepSpeed .noParking false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_48_050"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "stop_heavy_vehicle_on_residence_street_at_night_halt" stop_heavy_vehicle_on_residence_street_at_night_haltTrace .compliant
  , witness "stop_heavy_vehicle_on_residence_street_at_night_drive" stop_heavy_vehicle_on_residence_street_at_night_driveTrace .violated
  , witness "stop_heavy_vehicle_on_residence_street_at_night_creep" stop_heavy_vehicle_on_residence_street_at_night_creepTrace .violated ]

end TrafficSpecWitness.LVMC_11_48_050
