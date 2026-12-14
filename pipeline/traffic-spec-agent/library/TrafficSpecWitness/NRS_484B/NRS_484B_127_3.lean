/-
  Witnesses for NRS_484B_127_3.

  Geometry: a highway region x ∈ [-50, 400] m, y ∈ [-10, 10] m, holding one eastbound lane
  (y ∈ [-2, 2]). Every vehicle is 5 m long, 2 m wide (half-extent 2.5, 1, 0.75), heading east at
  25 m/s, advancing 25 m per 1 s scene over three scenes. Track 1 is the subject; track 2 is the
  vehicle ahead of it in the same lane. With the run's reading the space required is
  6 m + 2 s · 25 m/s = 56 m.
    forbid:   the centres 12 m apart, a 7 m body gap (49 m short), motorcade fact true, scene declared
              outside a business district.
    permit:   the centres 90 m apart, an 85 m body gap (29 m spare).
    idle:     as forbid, the fact declared false for (1, 2).
    blind:    as forbid, the surface gap and the extents unobserved.
    branch_1: track 2 is 12 m behind the subject in its lane; no road user ahead of the subject.
    branch_2: as forbid, the scene declared within a business district.
    branch_3: as forbid, both vehicles tracked as combinations of vehicles (vehicle_combination).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def highwayRegion : Structure := Build.rect 100 .highway (m (-50)) (m (-10)) (m 400) (m 10)
def laneRegion : Structure :=
  Build.lane 101 [(m (-50), m (-2)), (m 400, m (-2)), (m 400, m 2), (m (-50), m 2)] Build.east

/-- The procession scene: subject 1 at x = 25k, the other vehicle at x = 25k + offset. -/
def procession (offset : Int) (cls : List RoadUserClass) (factValue : Bool)
    (inBusiness : Bool) (k : Nat) (t : Timestamp) : Scene :=
  let x : Int := 25 * (k : Int)
  Build.scene t (some 1)
    [ Build.user 1 cls (m x, m 0) Build.east (Units.metresPerSecond 25) carExtent
    , Build.user 2 cls (m (x + offset), m 0) Build.east (Units.metresPerSecond 25) carExtent ]
    [ highwayRegion, laneRegion ]
    []
    (assumptions := [("asm.in_business_district", inBusiness)])
    (facts := [Build.fact "fact.same_procession_members" [1, 2] factValue])

/-- `forbid` (violated): Outside a business district (assumption declared false), a car declared a member of a motorcade together with the car ahead of it follows that car in the same lane of a highway at highway speed with a gap barely longer than a car. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 12 [.motorVehicle] true false k t

/-- `permit` (compliant): The same motorcade, the gap well over a car length plus the re-entry headway times the speed. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 90 [.motorVehicle] true false k t

/-- `idle` (not_applicable): The car follows closely a car the source records as belonging to no caravan or motorcade (fact declared false). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 12 [.motorVehicle] false false k t

/-- `blind` (unknown): The forbid motorcade, but neither the gap between the bodies nor their extents are observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 12 [.motorVehicle] true false k t

/-- `branch_1` (not_applicable): A motorcade member travels with no road user ahead of it in its lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession (-12) [.motorVehicle] true false k t

/-- `branch_2` (not_applicable): The forbid motorcade, but the trace declares the scene within a business district. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 12 [.motorVehicle] true true k t

/-- `branch_3` (violated): the forbid motorcade, both members tracked as combinations of vehicles. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => procession 12 [.vehicleCombination] true false k t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_127_3"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_127_3
