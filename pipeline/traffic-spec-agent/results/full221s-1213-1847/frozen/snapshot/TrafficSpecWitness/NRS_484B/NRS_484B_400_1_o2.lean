/-
  Witnesses for NRS_484B_400_1_o2.

  Geometry (the witness's own figures; none appears in the rule). A northbound approach ends at
  y = 0 on intersection 10, the rectangle x ∈ [-10, 24] m, y ∈ [0, 24] m. Its lanes, all directed
  north, run from y = -60 m to y = 0 and each enters intersection 10:
    lane 21: x ∈ [0, 3.5] m, ordinal 1;
    lane 22: x ∈ [3.5, 7] m, ordinal 2;
    lane 23 (branch_1 only): a turn lane of side right, x ∈ [7, 10.5] m, ordinal 3.
  The count in the direction is 2 without lane 23 and 3 with it.
  Track 1, the subject s, is a motor vehicle 4.8 m long and 1.8 m wide heading north at 5 m/s,
  centred on its lane; its centre is at y = -9, -4, 1 m at t = 0, 1, 2 s, so its footprint first
  overlaps the intersection at t = 2 s (from y = -1.4 to 3.4 m), while still overlapping its lane.
  Occupancy is derived from the geometry. The declaration of s at intersection 10 is current in
  every scene: int.right_turn true (forbid, permit, blind, branch_1) or false (idle).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def intersection : Structure := Build.rect 10 .intersection (m (-10)) (m 0) (m 24) (m 24)

/-- The approach lanes; `withTurnLane` adds the right turn lane 23 beside lane 22. -/
def lanes (withTurnLane : Bool) : List Structure :=
  let count := if withTurnLane then 3 else 2
  let l1 := Build.lane 21 (box (m 0) (m (-60)) (cm 350) (m 0)) Build.north none (some 22)
    (some 1) (some count) none (some 10)
  let l2 := Build.lane 22 (box (cm 350) (m (-60)) (m 7) (m 0)) Build.north (some 21)
    (if withTurnLane then some 23 else none) (some 2) (some count) none (some 10)
  let l3 : Structure :=
    { Build.lane 23 (box (m 7) (m (-60)) (cm 1050) (m 0)) Build.north (some 22) none
        (some 3) (some 3) none (some 10) with kind := .turnLane, turnSide := some .right }
  if withTurnLane then [l1, l2, l3] else [l1, l2]

/-- The subject's centre y at step k. -/
def yAt (k : Nat) : Q := m (-9 + 5 * (Int.ofNat k))

/-- A three-scene approach: s centred at `xc`, entering intersection 10 at t = 2 s. -/
def approach (xc : Q) (withTurnLane : Bool) (rightTurn : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xc, yAt k) Build.north (Units.metresPerSecond 5)
          (cm 240, cm 90, cm 75) ]
      (intersection :: lanes withTurnLane)
      []
      (intents := [{ vehicle := 1, target := 10, values := [("int.right_turn", rightTurn)] }])

/-- `forbid` (violated): No right turn lane enters x on s's approach, which has two lanes in its direction; s, declared to intend a right turn at x, enters x from the left lane (ordinal 1 of 2). -/
def forbidTrace : Trace := approach (cm 175) false true

/-- `permit` (compliant): As forbid, but s enters x from the right lane (ordinal 2 of 2). -/
def permitTrace : Trace := approach (cm 525) false true

/-- `idle` (not_applicable): s enters x declared to go straight through: no right-turn intention at x. -/
def idleTrace : Trace := approach (cm 175) false false

/-- `blind` (unknown): As forbid, but the ordinal and count of s's approach lane are unobserved. -/
def blindTrace : Trace := approach (cm 175) false true

/-- `branch_1` (not_applicable): A right turn lane enters x on s's approach; s, intending a right turn, enters x from the through lane beside it: the case of node NRS_484B_400_1_o1. -/
def branch_1Trace : Trace := approach (cm 525) true true

/-- `branch_2` (compliant): two adjacent intersections, 10 (x ∈ [-10, 4] m) and 11 (x ∈ [4, 24] m),
    both y ∈ [0, 24] m. Lane 31 (x ∈ [0, 3.5] m, ordinal 1 of 1) enters 10; lane 32 (x ∈ [3.5, 7] m,
    ordinal 1 of 2) and the right turn lane 33 (x ∈ [7, 10.5] m, ordinal 2 of 2) enter 11, all
    directed north. s, centred on x = 3.5 m (straddling 31 and 32), declared to turn right at both,
    enters both at t = 2 s. At 10 no right turn lane is on its approach and it enters from the
    extreme right lane 31; at 11 a right turn lane is on its approach (lane 32), so the duty is not
    owed there although 32 is not the extreme right lane: compliant. This exercises the condition
    restated in the obligation's selection of each intersection. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (cm 350, yAt k) Build.north (Units.metresPerSecond 5)
          (cm 240, cm 90, cm 75) ]
      [ Build.rect 10 .intersection (m (-10)) (m 0) (m 4) (m 24)
      , Build.rect 11 .intersection (m 4) (m 0) (m 24) (m 24)
      , Build.lane 31 (box (m 0) (m (-60)) (cm 350) (m 0)) Build.north none none
          (some 1) (some 1) none (some 10)
      , Build.lane 32 (box (cm 350) (m (-60)) (m 7) (m 0)) Build.north none (some 33)
          (some 1) (some 2) none (some 11)
      , { Build.lane 33 (box (m 7) (m (-60)) (cm 1050) (m 0)) Build.north (some 32) none
            (some 2) (some 2) none (some 11) with kind := .turnLane, turnSide := some .right } ]
      []
      (intents := [ { vehicle := 1, target := 10, values := [("int.right_turn", true)] }
                  , { vehicle := 1, target := 11, values := [("int.right_turn", true)] } ])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484B_400_1_o2
