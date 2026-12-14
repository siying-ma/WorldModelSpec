/-
  Witnesses for LVMC_11_52_050.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - Alley: region 10 (alley), x ∈ [-50, 50] m, y ∈ [0, 5] m; road edges 11 (y ∈ [-0.2, 0]) and
    12 (y ∈ [5, 5.2]).
  - Street: region 20 (highway), x ∈ [-50, 50] m, y ∈ [0, 12] m; road edges 21 (y ∈ [-0.2, 0]) and
    22 (y ∈ [12, 12.2]).
  - Car (track 1, motor vehicle), heading east, half-extents 2.25 × 1 × 0.75 m, doors closed.
    In the alley at y = 2.5: body y ∈ [1.5, 3.5], 1.5 m from each edge (< 3.048 m on both sides).
    At the right curb of the street at y = 1.2: body y ∈ [0.2, 2.2], 0.2 m from the right edge,
    9.8 m from the left edge (≥ 3.048 m).
  - Truck (track 2), heading east at (0, 5.45), half-extents 5 × 1.25 × 1.5 m, at rest: body
    y ∈ [4.2, 6.7], abreast of the car on its left, 2 m across from it.
  - Three observations one second apart; moving witnesses advance along x.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The car, doors closed. -/
def car (pos : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos Build.east speed (cm 225, m 1, cm 75))
    fun g => { g with doorsOpen := some [] }

/-- The truck, at rest. -/
def truck (pos : Vec) : RoadUser :=
  Build.withSignals (Build.user 2 [.truck] pos Build.east Q.zero (m 5, cm 125, cm 150))
    fun g => { g with doorsOpen := some [] }

def alley : List Structure :=
  [ Build.rect 10 .alley (m (-50)) (m 0) (m 50) (m 5)
  , Build.rect 11 .roadEdge (m (-50)) (cm (-20)) (m 50) (m 0)
  , Build.rect 12 .roadEdge (m (-50)) (m 5) (m 50) (cm 520) ]

def street : List Structure :=
  [ Build.rect 20 .highway (m (-50)) (m 0) (m 50) (m 12)
  , Build.rect 21 .roadEdge (m (-50)) (cm (-20)) (m 50) (m 0)
  , Build.rect 22 .roadEdge (m (-50)) (m 12) (m 50) (cm 1220) ]

/-- `forbid` (violated): A car is at rest, doors closed, in the middle of a five-metre alley, a metre and a half from each edge. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car (m 0, cm 250) Q.zero ] alley [ ]

/-- `permit` (compliant): The car is at rest, doors closed, at the right curb of a twelve-metre street, the far edge more than nine metres from its body; no other road user is present. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car (m 0, cm 120) Q.zero ] street [ ]

/-- `idle` (not_applicable): The car drives along the twelve-metre street. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car (m (-20 + 10 * (k : Int)), cm 120) (m 10) ] street [ ]

/-- `blind` (unknown): The car is at rest in the alley; the geometry of the road edges is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car (m 0, cm 250) Q.zero ] alley [ ]

/-- `branch_1` (violated): The car is at rest at the right curb of the twelve-metre street while a truck is at rest abreast of it on its left, two metres away, with the right curb close on the other side. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car (m 0, cm 120) Q.zero, truck (m 0, cm 545) ] street [ ]

/-- `purpose_standing_or_parking_halt` (violated): A car with doors closed in the middle of the five-metre alley, a metre and a half from each edge, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car (m 0, cm 250) Q.zero ] alley [ ]

/-- `purpose_standing_or_parking_move` (not_applicable): The same car in the same place is moving along the alley. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car (m (-5 + 5 * (k : Int)), cm 250) (m 5) ] alley [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_050"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_050
