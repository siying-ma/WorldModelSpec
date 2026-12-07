/-
  Witnesses for LVMC_11_28_060_o3.

  Geometry: one emergency vehicle (track 1), half-extent 2.5 m × 1 m × 0.9 m, driving east at
  12 m/s from (0, 0), observed at three instants 1 s apart (t = 0, 1000, 2000 ms). No structure or
  device is needed: the rule reads only the subject's class, its siren and the two declared facts.
  Police cars carry `emergency_vehicle` with kind `police`; the fire engine also carries
  `fire_apparatus` with kind `fire`. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_28_060_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_28_060_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject at instant `k`, with its classes, emergency kind and siren state. -/
def car (k : Nat) (classes : List RoadUserClass) (kind : EmergencyKind) (siren : Option Bool) :
    RoadUser :=
  let u := Build.user 1 classes (m (12 * (k : Int)), m 0) Build.east (Units.metresPerSecond 12)
    (cm 250, m 1, cm 90)
  { (Build.withSignals u fun sg => { sg with siren := siren }) with emergencyKind := some kind }

/-- A one-car scene with the declared facts. -/
def oneCar (t : Timestamp) (u : RoadUser) (fs : List DeclaredFact) : Scene :=
  Build.scene t (some 1) [u] [] [] (facts := fs)

def patrolFacts : List DeclaredFact :=
  [ Build.fact "fact.emergency_call_response" [1] false
  , Build.fact "fact.pursuit_of_violator" [1] false ]

/-- `forbid` (violated): A police car on routine patrol sounds its siren; both facts are declared false. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    oneCar t (car k [.emergencyVehicle] .police (some true)) patrolFacts

/-- `permit` (compliant): A police car on routine patrol, facts declared false, drives with no siren sounding. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    oneCar t (car k [.emergencyVehicle] .police (some false)) patrolFacts

/-- `idle` (not_applicable): A fire engine answering an emergency call (fact.emergency_call_response declared true) sounds its siren. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    oneCar t (car k [.emergencyVehicle, .fireApparatus] .fire (some true))
      [ Build.fact "fact.emergency_call_response" [1] true ]

/-- `blind` (unknown): A police car on patrol, facts declared false; whether its siren sounds is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    oneCar t (car k [.emergencyVehicle] .police none) patrolFacts

/-- `branch_1` (not_applicable): A police car in immediate pursuit of a suspected violator (fact.pursuit_of_violator declared true) sounds its siren. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    oneCar t (car k [.emergencyVehicle] .police (some true))
      [ Build.fact "fact.pursuit_of_violator" [1] true ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_28_060_o3"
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
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_28_060_o3
