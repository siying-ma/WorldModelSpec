/-
  Witnesses for NRS_484B_413_2.

  Turn witnesses (forbid, permit, idle, blind, branch_3): one intersection, the square
  x ∈ [0, 20], y ∈ [-10, 10] (region 10). Car 1 (motor vehicle, half-length 2 m, half-width 1 m)
  drives east along y = −3 at 10 m/s from x = −150: one scene a second for t = 0 … 14 s (x up to
  −10 m, path 140 m), then one scene every 50 ms for t = 14.05 … 15.5 s (index i = 1 … 30,
  x = −10 + i/2 m). Its front touches the intersection at i = 16 (x = −2 m, path 148 m): the entry.
  From i = 17 a turning car yaws at 120 deg/s (left positive) and its heading vector turns with
  it, so its heading change since entry is 6·(i − 16) deg: 48 deg at i = 24, past the 45 deg
  threshold, the one observation at which the turn is recognised. Path before the entry: 148 m,
  more than 300 ft (91.44 m).
  Lane-change witnesses (branch_1, branch_2, branch_4): a one-direction roadway of two lanes heading
  east, lane 1 (left, y ∈ [0, 4]) and lane 2 (right, y ∈ [−4, 0]), recorded as each other's
  neighbours, ordinals 1 and 2 of 2. Car 1 drives east at 10 m/s, one scene a second for 13 s
  (x = 10k, path 10k m); at k = 12 its body first touches the other lane (path 121 m). In
  branch_1/2 the left indicator is on from k = 7 (path 70 m, i.e. 51 m before the change: more than
  100 ft = 30.48 m, less than 300 ft = 91.44 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_413_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, cm 75)

/-- One scene of the turn approach. -/
def turnScene (t : Timestamp) (x path : Q) (h : Vec) (yaw : Q)
    (ind : TurnIndicatorState) (hand : HandSignal) (asm : List (AsmId × Bool)) : Scene :=
  Build.scene t (some 1)
    [ Build.withSignals
        (Build.withKin
          (Build.user 1 [.motorVehicle] (x, m (-3)) h (Units.metresPerSecond 10) carExtent (some path))
          (fun k => { k with yawRate := some yaw }))
        (fun g => { g with turnIndicator := some ind, handSignal := some hand }) ]
    [ Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10) ]
    []
    (assumptions := asm)

/-- The approach and passage through the intersection; `side` 1 turns left, −1 right, 0 straight. -/
def turnTrace (side : Int) (ind : TurnIndicatorState) (asm : List (AsmId × Bool) := []) : Trace :=
  Build.trace 15 0 (Units.seconds 1) (fun k t =>
      turnScene t (m (-150 + 10 * Int.ofNat k)) (m (10 * Int.ofNat k)) Build.east (Units.degrees 0)
        ind .noSignal asm)
  ++ Build.trace 30 14050 (Units.milliseconds 50) (fun j t =>
      let i : Int := Int.ofNat j + 1
      let turning : Bool := side != 0 && i > 16
      turnScene t (cm (-1000 + 50 * i)) (cm (14000 + 50 * i))
        (if turning then (m 20, m (side * (i - 16))) else Build.east)
        (if turning then Units.degrees (120 * side) else Units.degrees 0)
        ind .noSignal asm)

def turnWindow : Option (Timestamp × Timestamp) := some (0, 15500)

/-- The two lanes of the one-direction roadway. -/
def lanes : List Structure :=
  [ Build.lane 1 [(m (-10), m 0), (m 200, m 0), (m 200, m 4), (m (-10), m 4)] Build.east
      none (some 2) (some 1) (some 2)
  , Build.lane 2 [(m (-10), m (-4)), (m 200, m (-4)), (m 200, m 0), (m (-10), m 0)] Build.east
      (some 1) none (some 2) (some 2) ]

/-- One scene of a lane change; the body reaches the other lane at k = 12. -/
def laneTrace (yFrom yTo : Q) (ind : Nat → TurnIndicatorState) (hand : HandSignal)
    (asm : List (AsmId × Bool)) : Trace :=
  Build.trace 13 0 (Units.seconds 1) fun k t =>
    let y := if k < 12 then yFrom else yTo
    let path := if k < 12 then m (10 * Int.ofNat k) else m 121
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.motorVehicle] (m (10 * Int.ofNat k), y) Build.east
            (Units.metresPerSecond 10) carExtent (some path))
          (fun g => { g with turnIndicator := some (ind k), handSignal := some hand }) ]
      lanes
      []
      (assumptions := asm)

def laneWindow : Option (Timestamp × Timestamp) := some (0, 12000)

/-- `forbid` (violated): indicator off and no hand signal over the whole approach; left turn. -/
def forbidTrace : Trace := turnTrace 1 .off

/-- `permit` (compliant): the same left turn with the left indicator on from the trace's start
    (148 m before the entry, more than 300 ft). -/
def permitTrace : Trace := turnTrace 1 .left

/-- `idle` (not_applicable): straight through the intersection, yaw rate zero, no lanes. -/
def idleTrace : Trace := turnTrace 0 .off

/-- `blind` (unknown): the forbid left turn; indicator and hand signal unobserved. The scene is
    declared outside any business or residence district, so only the masked signal is undecided. -/
def blindTrace : Trace := turnTrace 1 .off [("asm.in_business_or_residence_district", false)]

/-- `branch_1` (compliant): business district declared; lane 2 → lane 1 (left) with the left
    indicator on over the last 51 m (more than 100 ft, less than 300 ft). -/
def branch_1Trace : Trace :=
  laneTrace (m (-2)) (m (-1)) (fun k => if k ≥ 7 then .left else .off) .noSignal
    [("asm.in_business_or_residence_district", true)]

/-- `branch_2` (violated): as branch_1, the scene declared outside any business or residence
    district. -/
def branch_2Trace : Trace :=
  laneTrace (m (-2)) (m (-1)) (fun k => if k ≥ 7 then .left else .off) .noSignal
    [("asm.in_business_or_residence_district", false)]

/-- `branch_3` (violated): a right turn at the intersection with the left indicator on throughout. -/
def branch_3Trace : Trace := turnTrace (-1) .left

/-- `branch_4` (compliant): lane 1 → lane 2 (right) with a right hand signal and the indicator off
    over the whole trace (121 m, more than 300 ft); no district declared. -/
def branch_4Trace : Trace :=
  laneTrace (m 2) (m 1) (fun _ => .off) .right []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_413_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := turnWindow)
  , witness "permit" permitTrace .compliant (window := turnWindow)
  , witness "idle" idleTrace .notApplicable (window := turnWindow)
  , witness "blind" blindTrace (.unknown []) ["sig.turn_indicator", "sig.hand_signal"] (window := turnWindow)
  , witness "branch_1" branch_1Trace .compliant (window := laneWindow)
  , witness "branch_2" branch_2Trace .violated (window := laneWindow)
  , witness "branch_3" branch_3Trace .violated (window := turnWindow)
  , witness "branch_4" branch_4Trace .compliant (window := laneWindow) ]

end TrafficSpecWitness.NRS_484B_413_2
