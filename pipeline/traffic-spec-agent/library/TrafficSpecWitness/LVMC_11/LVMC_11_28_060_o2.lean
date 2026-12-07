/-
  Witnesses for LVMC_11_28_060_o2.

  Geometry: one road user, track 1, starting at the origin heading east at 10 m/s, observed at
  three instants one second apart; a car or police car is 2 m half-length, 1 m half-width, 1 m
  half-height, a bicycle 1 m by 0.3 m by 1 m. No structure is needed: the rule reads the user's
  class, its siren and the declared facts only. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_28_060_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_28_060_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A private car at instant `k`, its siren as given. -/
def car (k : Nat) (siren : Option Bool) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (10 * k), m 0) Build.east (Units.metresPerSecond 10)
      (m 2, m 1, m 1))
    (fun g => { g with siren := siren })

/-- A police car at instant `k`, its siren sounding. -/
def policeCar (k : Nat) : RoadUser :=
  let u := Build.withSignals
    (Build.user 1 [.emergencyVehicle] (m (10 * k), m 0) Build.east (Units.metresPerSecond 10)
      (m 2, m 1, m 1))
    (fun g => { g with siren := some true })
  { u with emergencyKind := some .police }

/-- `forbid` (violated): A private car (ru.motor_vehicle) sounds a siren while driving. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k (some true) ] [ ] [ ]

/-- `permit` (compliant): A private car drives with no siren, whistle or bell sounding. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k (some false) ] [ ] [ ]

/-- `idle` (not_applicable): A bicycle, which is no vehicle, rings its bell. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.bicycle] (m (5 * k), m 0) Build.east (Units.metresPerSecond 5)
            (m 1, cm 30, m 1))
          (fun g => { g with siren := some true }) ]
      [ ] [ ]

/-- `blind` (unknown): A private car drives; whether a siren sounds upon it is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k none ] [ ] [ ]

/-- `branch_1` (not_applicable): A police car (authorized emergency vehicle) sounds its siren with fact.emergency_call_response declared true. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ policeCar k ] [ ] [ ]
      (facts := [Build.fact "fact.emergency_call_response" [1] true])

/-- `branch_2` (violated): A police car sounds its siren with both fact.emergency_call_response and fact.pursuit_of_violator declared false. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ policeCar k ] [ ] [ ]
      (facts := [ Build.fact "fact.emergency_call_response" [1] false
                , Build.fact "fact.pursuit_of_violator" [1] false ])

/-- `branch_3` (not_applicable): A police car in immediate pursuit of a violator (answering no
    emergency call) sounds its siren. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ policeCar k ] [ ] [ ]
      (facts := [ Build.fact "fact.emergency_call_response" [1] false
                , Build.fact "fact.pursuit_of_violator" [1] true ])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_28_060_o2"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_28_060_o2
