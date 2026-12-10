/-
  Witnesses for NRS_486_351_2.

  Geometry (the witness's own figures; none appears in the rule):
    * Lane 10: the strip x ∈ [-50, 200] m, y ∈ [0, 4] m, travelling east. Lane 11 (branch_5 only):
      y ∈ [4, 8] m, its neighbour to the north.
    * Every road user heads east. A motorcycle is 2 m long and 0.8 m wide (half-extents 1 m,
      0.4 m); a trimobile 2 m by 1.4 m; a car 4 m by 1.8 m.
    * Traces: three observations, one second apart (t = 0, 1000, 2000 ms). Occupancy is derived
      from the footprints, which keep clear of the lane edges by at least 0.2 m.
    * Abreast pairs keep a lateral gap between bodies of at most 2.7 m (reading bound 3.7 m) and
      share at least 0.5 m of length; pairs not abreast share no length (at least 0.5 m apart).
-/
import TrafficSpec.Rules.NRS_486.NRS_486_351_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_486_351_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def motoExt : Q × Q × Q := (m 1, cm 40, cm 70)
def trikeExt : Q × Q × Q := (m 1, cm 70, cm 70)
def carExt : Q × Q × Q := (m 2, cm 90, cm 75)

def lane1 : Structure := Build.rect 10 .lane (m (-50)) (m 0) (m 200) (m 4)
def lane2 : Structure := Build.rect 11 .lane (m (-50)) (m 4) (m 200) (m 8)

def consentId : String := "fact.consent_to_travel_abreast"

/-- Consent declared both ways between every two of the tracks. -/
def allConsents (ts : List TrackId) : List DeclaredFact :=
  ts.flatMap fun a => (ts.filter (· != a)).map fun b => Build.fact consentId [a, b] true

/-- `forbid` (violated): s, a motorcycle, and b, a car, travel the same way on one lane; s comes up from wholly behind b and draws ahead of it within the lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (5 + 30 * (k : Int)), m 1) Build.east (Units.metresPerSecond 30) motoExt
      , Build.user 2 [.motorVehicle] (m (20 + 10 * (k : Int)), cm 250) Build.east (Units.metresPerSecond 10) carExt ]
      [ lane1 ]
      [ ]

/-- `permit` (compliant): s, a motorcycle, travels alone on its lane; no other road user in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]

/-- `idle` (not_applicable): s is a car drawing ahead of another car within one lane; s is of no motorcycle, moped or trimobile class. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (5 + 30 * (k : Int)), cm 150) Build.east (Units.metresPerSecond 30) carExt
      , Build.user 2 [.motorVehicle] (m (20 + 10 * (k : Int)), cm 250) Build.east (Units.metresPerSecond 10) carExt ]
      [ lane1 ]
      [ ]

/-- `blind` (unknown): s, a motorcycle, rides abreast of a car b, but the lanes the two footprints overlap are not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 1) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorVehicle] (m (10 + 10 * (k : Int)), cm 280) Build.east (Units.metresPerSecond 10) carExt ]
      [ lane1 ]
      [ ]

/-- `branch_1` (compliant): s and b, two motorcycles, ride abreast on one lane; the source declares each driver's consent to ride abreast of the other; no third road user is in the rank. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 1) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorcycle] (m (10 + 10 * (k : Int)), m 3) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2])

/-- `branch_2` (violated): As branch_1, but the source declares b's driver has refused consent. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 1) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorcycle] (m (10 + 10 * (k : Int)), m 3) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := [Build.fact consentId [1, 2] true, Build.fact consentId [2, 1] false])

/-- `branch_3` (violated): Three motorcycles ride abreast on one lane, all consents declared. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), cm 60) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorcycle] (m (10 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 3 [.motorcycle] (m (10 + 10 * (k : Int)), cm 340) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2, 3])

/-- `branch_4` (violated): s, a trimobile, rides abreast of a motorcycle on one lane, both consents declared: the exception names motorcycles and mopeds only. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.trimobile] (m (10 + 10 * (k : Int)), m 1) Build.east (Units.metresPerSecond 10) trikeExt
      , Build.user 2 [.motorcycle] (m (10 + 10 * (k : Int)), m 3) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2])

/-- `branch_5` (compliant): s, a motorcycle, rides abreast of a car b that travels on the neighbouring lane; their footprints share no lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorVehicle] (m (10 + 10 * (k : Int)), m 6) Build.east (Units.metresPerSecond 10) carExt ]
      [ lane1, lane2 ]
      [ ]

/-- `branch_6` (violated): s, a motorcycle, rides abreast of a car b on one lane, both consents declared: the other road user of the rank is no motorcycle or moped. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (10 + 10 * (k : Int)), m 1) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorVehicle] (m (10 + 10 * (k : Int)), cm 280) Build.east (Units.metresPerSecond 10) carExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2])

/-- `branch_7` (violated): three motorcycles staggered on one lane, all consents declared: s abreast of
    b (track 2), and a third (track 3) abreast of b but not of s. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (cm (1000 + 1000 * (k : Int)), cm 60) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorcycle] (cm (1150 + 1000 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 3 [.motorcycle] (cm (1300 + 1000 * (k : Int)), cm 340) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2, 3])

/-- `branch_8` (violated): three motorcycles staggered on one lane, all consents declared: s in the
    middle, abreast of each of the others, which are not abreast of each other. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (cm (1150 + 1000 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 2 [.motorcycle] (cm (1000 + 1000 * (k : Int)), cm 60) Build.east (Units.metresPerSecond 10) motoExt
      , Build.user 3 [.motorcycle] (cm (1300 + 1000 * (k : Int)), cm 340) Build.east (Units.metresPerSecond 10) motoExt ]
      [ lane1 ]
      [ ]
      (facts := allConsents [1, 2, 3])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_486_351_2"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_486_351_2
