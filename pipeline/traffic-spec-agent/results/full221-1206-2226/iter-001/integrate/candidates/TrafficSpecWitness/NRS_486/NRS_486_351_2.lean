/-
  Witnesses for NRS_486_351_2.

  Geometry: a straight eastbound carriageway of two lanes, lane 10 (y 0 … 4 m, the right lane) and
  lane 11 (y 4 … 8 m, its left neighbour), from x = -50 m to x = 300 m. Every road user heads east.
  Motorcycles and mopeds have half-extents 1.1 × 0.4 m, a trimobile 1.3 × 0.7 m, a car 2.3 × 0.9 m.
  Side by side in one lane, the bodies are 0.5 … 1.3 m apart across the heading (the reading's
  lateral bound is 3.7 m); wholly behind / ahead means a longitudinal gap of several metres. No body
  touches the line y = 4 except where it is meant to. Observations are one second apart. Every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_486.NRS_486_351_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_486_351_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def consent : FactId := "fact.consent_to_travel_abreast"

def moto : Q × Q × Q := (cm 110, cm 40, cm 70)
def trike : Q × Q × Q := (cm 130, cm 70, cm 70)
def car : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- Lane 10, the right lane, y 0 … 4 m. -/
def lane1 : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 300, m 0), (m 300, m 4), (m (-50), m 4)] Build.east
    (left := some 11)
/-- Lane 11, the left lane, y 4 … 8 m. -/
def lane2 : Structure :=
  Build.lane 11 [(m (-50), m 4), (m 300, m 4), (m 300, m 8), (m (-50), m 8)] Build.east
    (right := some 10)

def lanes : List Structure := [lane1, lane2]

/-- x of a body moving at 10 m/s from x = 20 m. -/
def xAt (k : Nat) : Q := m (20 + 10 * (k : Int))

/-- `forbid` (violated): s, a motorcycle, and b, a passenger car of the vehicle aggregate, travel the same way with both footprints overlapping one lane; their bodies overlap along s's heading (side by side). No consent is declared. (A) holds for b: violated. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto
      , Build.user 2 [.motorVehicle] (xAt k, cm 280) Build.east (m 10) car ]
      lanes
      [ ]

/-- `permit` (compliant): s, a motorcycle, travels alone in its lane; no other road user is in the scene. No b exists: compliant, the duty binding the subject alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, m 2) Build.east (m 10) moto ]
      lanes
      [ ]

/-- `idle` (not_applicable): s is a passenger car (no motorcycle, moped or trimobile class) travelling side by side with a motorcycle in one lane: the node does not apply to s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt k, cm 280) Build.east (m 10) car
      , Build.user 2 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto ]
      lanes
      [ ]

/-- `blind` (unknown): s, a motorcycle, and b, a car, both overlap one lane travelling the same way, but neither the longitudinal overlap nor the surface gap of their bodies, nor their extents, are observed on this source, so Core cannot compute them: whether s is abreast of b, or passes it, cannot be decided.
    The scenes are forbid's; the manifest withholds the three atoms. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto
      , Build.user 2 [.motorVehicle] (xAt k, cm 280) Build.east (m 10) car ]
      lanes
      [ ]

/-- Two motorcycles side by side in lane 10, with the consents given. -/
def pairScene (t : Timestamp) (k : Nat) (facts : List DeclaredFact) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto
    , Build.user 2 [.motorcycle] (xAt k, m 3) Build.east (m 10) moto ]
    lanes
    [ ]
    (facts := facts)

/-- `branch_1` (compliant): s and b, two motorcycles, ride side by side in one lane; fact.consent_to_travel_abreast is declared true for (s, b) and for (b, s); no third road user overlaps the lane abreast of s. The exception holds: compliant. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    pairScene t k [Build.fact consent [1, 2] true, Build.fact consent [2, 1] true]

/-- `branch_2` (violated): As branch_1, but the consent is declared true for (s, b) only and false for (b, s): the drivers' consent is not shown, the exception does not hold: violated. Differs from branch_1 only in the second driver's consent. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    pairScene t k [Build.fact consent [1, 2] true, Build.fact consent [2, 1] false]

/-- `branch_3` (violated): As branch_1 (two motorcycles abreast with mutual consent), but a third motorcycle also overlaps the same lane abreast of s: the rank is three, more than the literal two: violated. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, m 2) Build.east (m 10) moto
      , Build.user 2 [.motorcycle] (xAt k, cm 70) Build.east (m 10) moto
      , Build.user 3 [.motorcycle] (xAt k, cm 330) Build.east (m 10) moto ]
      lanes
      [ ]
      (facts := [ Build.fact consent [1, 2] true, Build.fact consent [2, 1] true
                , Build.fact consent [1, 3] true, Build.fact consent [3, 1] true
                , Build.fact consent [2, 3] true, Build.fact consent [3, 2] true ])

/-- `branch_4` (violated): s, a trimobile, rides abreast of b, a motorcycle, in one lane with mutual consent declared: subsection 3 names only motorcycles and mopeds, so the exception does not hold: violated. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.trimobile] (xAt k, m 1) Build.east (m 10) trike
      , Build.user 2 [.motorcycle] (xAt k, m 3) Build.east (m 10) moto ]
      lanes
      [ ]
      (facts := [Build.fact consent [1, 2] true, Build.fact consent [2, 1] true])

/-- `branch_5` (violated): s, a motorcycle, comes up from wholly behind b, a motorcycle, in the same lane, with mutual consent declared, stays in that lane alongside b and draws wholly ahead of it while both still overlap that lane: at the observation of drawing ahead (B) holds: violated, consent excusing only riding abreast.
    s at x = 0, 15, 30, 45 m (y = 1 m); b at x = 20, 25, 30, 35 m (y = 3 m): wholly behind at
    0 s and 1 s, abreast at 2 s, wholly ahead at 3 s, both in lane 10 throughout. -/
def branch_5Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (m (15 * (k : Int)), m 1) Build.east (m 15) moto
      , Build.user 2 [.motorcycle] (m (20 + 5 * (k : Int)), m 3) Build.east (m 5) moto ]
      lanes
      [ ]
      (facts := [Build.fact consent [1, 2] true, Build.fact consent [2, 1] true])

/-- s's position in branch_6, per observation. -/
def b6s : Nat → Q × Q
  | 0 => (m 0, m 2)
  | 1 => (m 15, m 6)
  | 2 => (m 40, m 6)
  | 3 => (m 60, m 6)
  | _ => (m 75, m 2)

/-- `branch_6` (compliant): s, a motorcycle, behind b, a car, in lane 1, moves wholly into the adjacent lane 2, passes b there (no lane shared while abreast), and returns to lane 1 wholly ahead of b: (A) never holds and (B) fails because s and b did not share a lane at every observation since s was last wholly behind b: compliant.
    b at x = 30 + 5k m, y = 2 m (lane 10 only); s behind in lane 10 at 0 s, wholly in lane 11 at
    1 s (still wholly behind), abreast in lane 11 at 2 s, wholly ahead in lane 11 at 3 s, back in
    lane 10 ahead at 4 s. -/
def branch_6Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (b6s k) Build.east (m 15) moto
      , Build.user 2 [.motorVehicle] (m (30 + 5 * (k : Int)), m 2) Build.east (m 5) car ]
      lanes
      [ ]

/-- `branch_7` (violated): s, a motorcycle, rides abreast of b, a car, in one lane with mutual consent declared: the exception names motorcycles and mopeds only, and b is neither: violated. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto
      , Build.user 2 [.motorVehicle] (xAt k, cm 280) Build.east (m 10) car ]
      lanes
      [ ]
      (facts := [Build.fact consent [1, 2] true, Build.fact consent [2, 1] true])

/-- `branch_8` (compliant): s and b, two motorcycles, ride abreast in lane 10 with mutual consent;
    a third motorcycle c rides abreast of s wholly in lane 11, and a fourth d rides in lane 10 well
    ahead of s: neither counts in the rank of lane 10, which is two: compliant. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt k, cm 280) Build.east (m 10) moto
      , Build.user 2 [.motorcycle] (xAt k, m 1) Build.east (m 10) moto
      , Build.user 3 [.motorcycle] (xAt k, m 5) Build.east (m 10) moto
      , Build.user 4 [.motorcycle] (xAt k + m 30, m 2) Build.east (m 10) moto ]
      lanes
      [ ]
      (facts := [Build.fact consent [1, 2] true, Build.fact consent [2, 1] true])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_486_351_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated (window := some (0, 3000))
  , witness "branch_6" branch_6Trace .compliant (window := some (0, 4000))
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_486_351_2
