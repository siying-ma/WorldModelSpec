/-
  Witnesses for NRS_484D_400_5.

  One vehicle, track 1, drives east at 10 m/s along y = 0 from x = 0 (a body 5 m by 2 m by 1.5 m),
  observed at three instants one second apart. No structure is needed: the rule reads only the
  vehicle's class, its siren, its warning lamps and the declared facts. The emergency vehicle
  carries the class `emergency_vehicle` (included in the aggregate); the idle car carries only
  `motor_vehicle`. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_400_5
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_400_5

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The vehicle at instant `k`, of the given classes, with signals set by `f`. -/
def vehicle (k : Nat) (classes : List RoadUserClass) (f : Signals → Signals) : RoadUser :=
  Build.withSignals
    (Build.user 1 classes (m (10 * Int.ofNat k), m 0) Build.east (Units.metresPerSecond 10)
      (cm 250, m 1, cm 75) (some (m (10 * Int.ofNat k))))
    f

def callFact (v : Bool) : DeclaredFact := Build.fact "fact.emergency_call_response" [1] v
def pursuitFact (v : Bool) : DeclaredFact := Build.fact "fact.pursuit_of_violator" [1] v

def sceneOf (t : Timestamp) (u : RoadUser) (facts : List DeclaredFact) : Scene :=
  Build.scene t (some 1) [u] [] [] (facts := facts)

/-- `forbid` (violated): s, an authorized emergency vehicle, travels with sig.siren sounding; the source declares fact.emergency_call_response and fact.pursuit_of_violator false for s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.emergencyVehicle] fun g => { g with siren := some true, warningLamps := some [] })
      [callFact false, pursuitFact false]

/-- `permit` (compliant): s travels with sig.siren sounding; the source declares fact.emergency_call_response true for s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.emergencyVehicle] fun g => { g with siren := some true, warningLamps := some [] })
      [callFact true]

/-- `idle` (not_applicable): s, a car that is not an authorized emergency vehicle, travels with sig.siren sounding. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.motorVehicle] fun g => { g with siren := some true, warningLamps := some [] })
      []

/-- `blind` (unknown): s, an authorized emergency vehicle, travels; whether its siren sounds is not observed; both facts are declared false. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.emergencyVehicle] fun g => { g with warningLamps := some [] })
      [callFact false, pursuitFact false]

/-- `branch_1` (compliant): s travels with sig.siren sounding; the source declares fact.pursuit_of_violator true for s and fact.emergency_call_response false. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.emergencyVehicle] fun g => { g with siren := some true, warningLamps := some [] })
      [callFact false, pursuitFact true]

/-- `branch_2` (compliant): s travels with a red warning lamp lit (sig.warning_lamp) and sig.siren silent; both facts are declared false. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t (vehicle k [.emergencyVehicle] fun g =>
        { g with siren := some false
                 warningLamps := some [{ colour := .red, mode := .flashing, facing := .front }] })
      [callFact false, pursuitFact false]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_400_5"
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
  , witness "blind" blindTrace (.unknown []) ["sig.siren"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484D_400_5
