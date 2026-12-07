/-
  Witnesses for LVMC_11_28_060_o4.

  Geometry: a straight eastbound roadway, the rectangle x ∈ [-50, 300], y ∈ [-10, 10]. Three
  observations, 1 s apart (t = 0, 1000, 2000 ms).
  - The subject (track 1) is an ambulance (or, in branch_2, a police car) starting at (0, 0),
    heading east; half-extent 2.5 × 1 × 1.25 m.
  - forbid / permit / idle / blind: a car (track 2) 40 m ahead in the same lane at 10 m/s, the
    ambulance at 20 m/s: the centres meet head-to-tail in 4 s (then 3 s, 2 s), at a closest-approach
    centre distance of 0 m — well inside an 8 s horizon and a 5 m clearance.
  - branch_1: the ambulance alone on the road.
  - branch_2: a police car at 15 m/s; a pedestrian (track 3) crossing northward at 1 m/s from
    (40, -3): closest approach in ≈2.7 s at ≈0.3 m.
  - branch_3: the car 40 m ahead but 10 m to the side (another carriageway lane), closing:
    closest-approach distance 10 m, beyond the clearance; no siren, compliant.
  - branch_4: the car 40 m ahead pulling away at 30 m/s: the centres do not approach; no siren,
    compliant.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_28_060_o4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_28_060_o4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def road : Structure := Build.rect 100 .roadway (m (-50)) (m (-10)) (m 300) (m 10)

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def evExtent : Q × Q × Q := (cm 250, m 1, cm 125)

/-- The ambulance at step `k`, speed `v` m/s, siren as given. -/
def ambulance (k : Nat) (v : Int) (siren : Option Bool) : RoadUser :=
  Build.withSignals
    { Build.user 1 [.emergencyVehicle, .motorVehicle] (m (v * (k : Int)), m 0) Build.east
        (Units.metresPerSecond v) evExtent with emergencyKind := some .ambulance }
    (fun sg => { sg with siren := siren })

/-- A car starting at (x0, y0) heading east at `v` m/s. -/
def car (k : Nat) (x0 y0 v : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 + v * (k : Int)), m y0) Build.east
    (Units.metresPerSecond v) carExtent

def callFacts (call pursuit : Bool) : List DeclaredFact :=
  [ Build.fact "fact.emergency_call_response" [1] call
  , Build.fact "fact.pursuit_of_violator" [1] pursuit ]

/-- `forbid` (violated): An ambulance answering an emergency call (fact declared true) closes on a car ahead in its lane within the warning horizon, the closest approach below the clearance, with no siren sounding. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some false), car k 40 0 10 ]
      [ road ]
      []
      (facts := callFacts true false)

/-- `permit` (compliant): The same ambulance and car, with the siren sounding. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some true), car k 40 0 10 ]
      [ road ]
      []
      (facts := callFacts true false)

/-- `idle` (not_applicable): An ambulance on a routine trip, both facts declared false, closes on a car ahead without a siren. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some false), car k 40 0 10 ]
      [ road ]
      []
      (facts := callFacts false false)

/-- `blind` (unknown): The ambulance answering an emergency call closes on a car ahead; whether its siren sounds is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 none, car k 40 0 10 ]
      [ road ]
      []
      (facts := callFacts true false)

/-- `branch_1` (compliant): An ambulance answering an emergency call drives on an empty road with no other road user in the scene and no siren sounding. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some false) ]
      [ road ]
      []
      (facts := callFacts true false)

/-- `branch_2` (violated): A police car in immediate pursuit (fact.pursuit_of_violator declared true) approaches a pedestrian crossing ahead within the horizon and below the clearance, with no siren sounding. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          { Build.user 1 [.emergencyVehicle, .motorVehicle] (m (15 * (k : Int)), m 0) Build.east
              (Units.metresPerSecond 15) evExtent with emergencyKind := some .police }
          (fun sg => { sg with siren := some false })
      , Build.user 3 [.pedestrian] (m 40, m (-3 + (k : Int))) Build.north
          (Units.metresPerSecond 1) (cm 25, cm 25, cm 90) ]
      [ road ]
      []
      (facts := callFacts false true)

/-- `branch_3` (compliant): The ambulance answering a call closes on a car 10 m to the side; the closest approach lies beyond the clearance, so no warning is necessary and no siren sounds. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some false), car k 40 (-10) 10 ]
      [ road ]
      []
      (facts := callFacts true false)

/-- `branch_4` (compliant): The ambulance answering a call follows a car ahead that pulls away faster; they do not approach, and no siren sounds. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ambulance k 20 (some false), car k 40 0 30 ]
      [ road ]
      []
      (facts := callFacts true false)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_28_060_o4"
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
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.LVMC_11_28_060_o4
