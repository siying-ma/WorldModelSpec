/-
  Witnesses for NRS_484B_223_4a.

  Geometry (the witness's own figures): a carriageway northbound along +y, from y = -60 to y = 60.
  Lane 10 (through lane, kind `lane`) spans x ∈ [0, 4], ordinal 1 of 2; lane 11 (turn lane, side
  right) spans x ∈ [4, 8], ordinal 2 of 2, its left neighbour lane 10 and no right neighbour. In
  `branch_1` a second right turn lane 12 spans x ∈ [8, 12] to the right of lane 11 (lane 11 then
  ordinal 2 of 3, lane 12 ordinal 3 of 3).
  The subject (track 1, a motor vehicle, 4.6 m × 1.8 m) drives north at 10 m/s; in the turn lane
  its centre is at x = 6 (footprint x ∈ [5.1, 6.9], clear of x = 4 and x = 8), in the through lane
  at x = 2 (footprint x ∈ [1.1, 2.9], clear of lane 11). Three instants 1 s apart, occupancy
  derived from the polygons.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_4a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_4a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 x1 : Int) : List Vec :=
  [(m x0, m (-60)), (m x1, m (-60)), (m x1, m 60), (m x0, m 60)]

/-- The through lane, left of the turn lane. -/
def throughLane (count : Nat) : Structure :=
  Build.lane 10 (box 0 4) Build.north none (some 11) (some 1) (some count)

/-- The right turn lane 11; `right` its right neighbour where there is one. -/
def turnLane (right : Option RegionId) (count : Nat) : Structure :=
  { Build.lane 11 (box 4 8) Build.north (some 10) right (some 2) (some count) with
    kind := .turnLane, turnSide := some .right }

/-- A second right turn lane 12, right of lane 11 (branch_1). -/
def turnLane2 : Structure :=
  { Build.lane 12 (box 8 12) Build.north (some 11) none (some 3) (some 3) with
    kind := .turnLane, turnSide := some .right }

def subjectAt (x : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m (Int.ofNat k * 10 - 20)) Build.north (Units.metresPerSecond 10)
    (cm 230, cm 90, cm 75)

def rightTurnIntent (v : Bool) : DeclaredIntent :=
  { vehicle := 1, target := 11, values := [("int.right_turn", v)] }

def twoLanes : List Structure := [throughLane 2, turnLane none 2]

/-- `forbid` (violated): s drives in the single right turn lane l; the source declares int.right_turn false for s at l (its plan is to go straight through the junction). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 6 k] twoLanes [] (intents := [rightTurnIntent false])

/-- `permit` (compliant): s drives in l and the source declares int.right_turn true for s at l. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 6 k] twoLanes [] (intents := [rightTurnIntent true])

/-- `idle` (not_applicable): s drives in the through lane beside the right turn lane; its footprint never overlaps l. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 2 k] twoLanes [] (intents := [rightTurnIntent false])

/-- `blind` (unknown): Whether s's footprint overlaps l is not observed; the source declares int.right_turn false for s at l. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 6 k] twoLanes [] (intents := [rightTurnIntent false])

/-- `branch_1` (not_applicable): two right turn lanes side by side (11 and 12); s drives in lane 11
    and declares no right turn there — lane 11 is not the single right turn lane. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 6 k] [throughLane 3, turnLane (some 12) 3, turnLane2] []
      (intents := [rightTurnIntent false])

/-- `branch_2` (violated): a two-lane approach, lane 10 a left turn lane (side left) and lane 11 the
    right turn lane; a turn lane neighbours lane 11 but it is no right turn lane, so lane 11 is the
    single right turn lane; s drives in it and declares no right turn there. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt 6 k]
      [{ throughLane 2 with kind := .turnLane, turnSide := some .left }, turnLane none 2] []
      (intents := [rightTurnIntent false])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_4a"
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
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .violated ]

end TrafficSpecWitness.NRS_484B_223_4a
