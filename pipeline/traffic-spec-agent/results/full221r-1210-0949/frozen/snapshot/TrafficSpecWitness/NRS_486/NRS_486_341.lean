/-
  Witnesses for NRS_486_341.

  Geometry (the witness's own figures, nowhere in the rule): a highway region x 0…200, y −1…8;
  two eastbound lanes, L (track 10, y 0…3.5) and L2 (track 11, y 3.5…7), L2 left of L.
  The motorcycle m (track 2, half extents 1.1 × 0.4 × 0.7) rides at y 1.0 in L.
  The car s (track 1, half extents 2.3 × 0.9 × 0.8):
    forbid   at y 2.6 in L, abreast of m (reference point in L: intrusion 0.9 m, beyond 0.3 m);
    permit   at y 5.4 in L2, abreast of m (its side 1.0 m clear of L: intrusion −1.0 m);
    idle     a bicycle at y 2.6 in L abreast of m (no motor vehicle);
    blind    as forbid, with extents and the longitudinal overlap masked (occupancy stated);
    branch_1 alone in L;
    branch_2 in L, 15 m behind m (longitudinal overlap negative).
  Three instants 1 s apart at 10 m/s.
-/
import TrafficSpec.Rules.NRS_486.NRS_486_341
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_486_341

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 20 .highway (m 0) (m (-1)) (m 200) (m 8)
def laneL : Structure :=
  Build.lane 10 [(m 0, m 0), (m 200, m 0), (m 200, cm 350), (m 0, cm 350)] Build.east (some 11) none
def laneL2 : Structure :=
  Build.lane 11 [(m 0, cm 350), (m 200, cm 350), (m 200, m 7), (m 0, m 7)] Build.east none (some 10)
def structures : List Structure := [highway, laneL, laneL2]

def speed : Q := Units.metresPerSecond 10
def carExt : Q × Q × Q := (cm 230, cm 90, cm 80)
def bikeExt : Q × Q × Q := (cm 110, cm 40, cm 70)

def xAt (x0 : Int) (k : Nat) : Q := m (x0 + 10 * (k : Int))

def moto (k : Nat) : RoadUser := Build.user 2 [.motorcycle] (xAt 20 k, m 1) Build.east speed bikeExt

/-- `forbid` (violated): s, a car, travels in lane L of a highway abreast of a motorcycle m that also occupies L (rel.longitudinal_overlap of s and m positive), s's body reaching well into L beyond p.lane_intrusion_tolerance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 20 k, cm 260) Build.east speed carExt, moto k ]
      structures
      [ ]

/-- `permit` (compliant): s travels in the neighbouring lane abreast of the motorcycle m in L, its body clear of L (lateral intrusion into L below zero). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 20 k, cm 540) Build.east speed carExt, moto k ]
      structures
      [ ]

/-- `idle` (not_applicable): s, a bicycle (no motor vehicle), rides in L abreast of the motorcycle m. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.bicycle] (xAt 20 k, cm 260) Build.east speed (cm 90, cm 30, cm 90), moto k ]
      structures
      [ ]

/-- `blind` (unknown): s's body lies within L, which the motorcycle m occupies, but the longitudinal overlap of s and m is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 20 k, cm 260) Build.east speed carExt, moto k ]
      structures
      [ ]
      (occupies := some [(1, 20), (1, 10), (2, 20), (2, 10)])

/-- `branch_1` (compliant): s travels alone on a highway lane; no motorcycle or moped is in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 20 k, cm 260) Build.east speed carExt ]
      structures
      [ ]

/-- `branch_2` (compliant): s follows the motorcycle m in L, wholly behind it (rel.longitudinal_overlap negative). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 5 k, cm 260) Build.east speed carExt, moto k ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_486_341"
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_486_341
