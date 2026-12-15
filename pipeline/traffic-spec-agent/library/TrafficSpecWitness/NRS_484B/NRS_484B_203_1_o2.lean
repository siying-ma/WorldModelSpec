/-
  Witnesses for NRS_484B_203_1_o2.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  a straight road along x from -50 m to 50 m, its centre on y = 0.
  - Two-lane two-way road: lane 10 (y -3.5 … 0, eastbound, one lane in its direction) and lane 11
    (y 0 … 3.5, westbound, one lane in its direction).
  - Four-lane road (`idle`): eastbound lanes 10 (y -7 … -3.5) and 12 (y -3.5 … 0), westbound lanes
    11 (y 0 … 3.5) and 13 (y 3.5 … 7), two lanes in each direction.
  - Subject 1: a car heading east at 10 m/s, half-length 2.5 m, half-width 1 m; x = k m at instant k
    (instants 100 ms apart).
  - Oncoming 2: a car heading west at 10 m/s, half-length 2.5 m, half-width 0.9 m, its reference
    point on y = 1.75 m (body 0.85 … 2.65 m, in lane 11); x = 4.5 - k m, so the two bodies are
    abreast (projections overlapping by 0.5 m to 4.5 m) and closing at every instant.
  - `forbid`: subject's reference point at y = -0.4 m; its left side at y = 0.6 m, 0.6 m across the
    centre into lane 11 (tolerance 0.3 m).
  - `permit`: subject at y = -1.75 m; its left side at y = -0.75 m, 0.75 m short of lane 11.
  - `branch_1`: subject alone at y = 0 (straddling the centre).
  Occupancy is derived from the footprints.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_203_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_203_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- Two-lane two-way road: one lane in each direction. -/
def twoLaneRoad : List Structure :=
  [ Build.lane 10 (rectPoly (m (-50)) (cm (-350)) (m 50) (m 0)) Build.east (ordinal := some 1) (count := some 1)
  , Build.lane 11 (rectPoly (m (-50)) (m 0) (m 50) (cm 350)) Build.west (ordinal := some 1) (count := some 1) ]

/-- Four-lane road: two lanes in each direction. -/
def fourLaneRoad : List Structure :=
  [ Build.lane 10 (rectPoly (m (-50)) (m (-7)) (m 50) (cm (-350))) Build.east (left := some 12) (ordinal := some 2) (count := some 2)
  , Build.lane 12 (rectPoly (m (-50)) (cm (-350)) (m 50) (m 0)) Build.east (right := some 10) (ordinal := some 1) (count := some 2)
  , Build.lane 11 (rectPoly (m (-50)) (m 0) (m 50) (cm 350)) Build.west (right := some 13) (ordinal := some 1) (count := some 2)
  , Build.lane 13 (rectPoly (m (-50)) (cm 350) (m 50) (m 7)) Build.west (left := some 11) (ordinal := some 2) (count := some 2) ]

/-- The subject car at instant k, its reference point at lateral position y. -/
def subjectCar (k : Nat) (y : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (k : Int), y) Build.east (Units.metresPerSecond 10) (cm 250, m 1, cm 75)

/-- The oncoming car at instant k, in the westbound lane. -/
def oncomingCar (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.sub (cm 450) (m (k : Int)), cm 175) Build.west (Units.metresPerSecond 10) (cm 250, cm 90, cm 75)

def meeting (y : Q) (road : List Structure) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [subjectCar k y, oncomingCar k] road []

/-- `forbid` (violated): On a two-lane two-way road (one lane each way) a car meets an oncoming car and passes it abreast with its own left side well across the centre into the oncoming car's lane. -/
def forbidTrace : Trace := meeting (cm (-40)) twoLaneRoad

/-- `permit` (compliant): The same meeting, the car keeping its body within its own lane. -/
def permitTrace : Trace := meeting (cm (-175)) twoLaneRoad

/-- `idle` (not_applicable): The same encroaching meeting on a road with two lanes in each direction. -/
def idleTrace : Trace := meeting (cm (-40)) fourLaneRoad

/-- `blind` (unknown): The forbid meeting, but neither the subject's width nor the longitudinal overlap of the two bodies is observed. -/
def blindTrace : Trace := meeting (cm (-40)) twoLaneRoad

/-- `branch_1` (not_applicable): A car straddles the centre of a two-lane two-way road with no other road user present. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [subjectCar k (m 0)] twoLaneRoad []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_203_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_203_1_o2
