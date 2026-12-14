/-
  Witnesses for NRS_484B_400_1_o1.

  Geometry (+x east, +y north, metres). Intersection 10: the square x ∈ [0, 20], y ∈ [0, 20].
  s's approach from the south, northbound, y ∈ [-60, 0]:
    lane 11 (through lane), x ∈ [10, 14], direction north, enters 10;
    lane 12, x ∈ [14, 18], direction north, enters 10: a right turn lane (turn_lane, side right) in
    forbid, permit, idle and blind; an ordinary lane in branch_1 and branch_2.
  branch_2 adds on the opposite (northern) approach, southbound, y ∈ [20, 60]:
    lane 14, x ∈ [2, 6], direction south, enters 10, a right turn lane.
  s (track 1): a motor vehicle, half-length 2 m, half-width 1 m, heading north at 6 m/s; centre
  y = -11, -5, 1 at t = 0, 1, 2 s, so its footprint first overlaps 10 at t = 2 s, while still
  overlapping its approach lane (y ∈ [-1, 3]). Centre x = 12 (lane 11 only, x ∈ [11, 13]) or
  x = 16 (lane 12 only, x ∈ [15, 17]): 1 m clear of every lane edge.
  Declared intention of s at 10: right turn (true) in every scene, false in idle.
  Directions are axis-aligned: the dot product is 1 for lanes of one approach, -1 for opposite ones,
  against the tolerance 0.9.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersection : Structure := Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)

def throughLane : Structure :=
  Build.lane 11 [(m 10, m (-60)), (m 14, m (-60)), (m 14, m 0), (m 10, m 0)] Build.north
    (right := some 12) (enters := some 10)

/-- Lane 12 as an ordinary lane. -/
def rightLane : Structure :=
  Build.lane 12 [(m 14, m (-60)), (m 18, m (-60)), (m 18, m 0), (m 14, m 0)] Build.north
    (left := some 11) (enters := some 10)

/-- Lane 12 as a right turn lane. -/
def rightTurnLane : Structure :=
  { rightLane with kind := .turnLane, turnSide := some .right }

/-- Lane 14: a right turn lane on the opposite approach, southbound. -/
def oppositeRightTurnLane : Structure :=
  { Build.lane 14 [(m 2, m 20), (m 6, m 20), (m 6, m 60), (m 2, m 60)] Build.south
      (enters := some 10) with kind := .turnLane, turnSide := some .right }

def ys : List Int := [-11, -5, 1]

def subjectAt (x : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m (ys.getD k 0)) Build.north (Units.metresPerSecond 6)
    (m 2, m 1, m 1)

def intending (v : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.right_turn", v)] }]

def sceneTrace (x : Int) (structures : List Structure) (intent : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt x k] structures [] (intents := intending intent)

/-- `forbid` (violated): s intends a right turn at x (declared); its approach has a right turn lane entering x; s enters x from the through lane beside it, its footprint at entry overlapping only the through lane. -/
def forbidTrace : Trace :=
  sceneTrace 12 [intersection, throughLane, rightTurnLane] true

/-- `permit` (compliant): As forbid, but s enters x from the right turn lane. -/
def permitTrace : Trace :=
  sceneTrace 16 [intersection, throughLane, rightTurnLane] true

/-- `idle` (not_applicable): s enters x declared to go straight through: no right-turn intention at x. -/
def idleTrace : Trace :=
  sceneTrace 12 [intersection, throughLane, rightTurnLane] false

/-- `blind` (unknown): As forbid, but s's lane occupancy is unobserved, so neither its entry nor its lane is known. -/
def blindTrace : Trace :=
  sceneTrace 12 [intersection, throughLane, rightTurnLane] true

/-- `branch_1` (not_applicable): No right turn lane enters x on s's approach; s, intending a right turn, enters x from the second lane from the right: the case of the alternative node. -/
def branch_1Trace : Trace :=
  sceneTrace 12 [intersection, throughLane, rightLane] true

/-- `branch_2` (not_applicable): A right turn lane enters x on another approach of x only, opposite to s's; s, intending a right turn, enters x from its through lane. -/
def branch_2Trace : Trace :=
  sceneTrace 12 [intersection, throughLane, rightLane, oppositeRightTurnLane] true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_1_o1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_400_1_o1
