/-
  Witnesses for NRS_484B_223_1b.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - A one-direction roadway heading east, x from -100 m to 300 m, two lanes 4 m wide:
    lane 101 (ordinal 1, the left lane) y ∈ [4, 8], lane 102 (ordinal 2) y ∈ [0, 4]. Lane 101's
    right neighbour is 102, lane 102's left neighbour is 101. The line between them is broken
    white (type none in `branch_2`); the outer edges are solid white.
  - The subject (track 1), a motor vehicle 4.5 m × 1.8 m, heading east at 15 m/s, observed at
    t = 0, 1, 2, 3 s, x = 15·k m. In a lane change its centre's y is 2.0, 2.6, 3.4, 4.6 m: its body
    first reaches lane 101 at t = 2 s (body y ∈ [2.5, 4.3]); in `idle` it keeps y = 2.0 m.
  - Reading: critical gap 2 s, conflict horizon 3 s, conflict clearance 2.5 m.
  - `branch_1`: another car (track 2) in lane 101 alongside, y = 6.5 m, same x and speed: lateral
    surface gap 1.3 m at t = 2 s against a bound of 30 m.
  - `branch_3`: another car (track 2) in lane 101 ahead at 5 m/s, y = 6.5 m, centre 16.5 m ahead at
    t = 2 s: surface gap ≈ 12.1 m, below 15 m/s · 2 s = 30 m (the larger speed) though above
    5 m/s · 2 s = 10 m; closest centre approach 3.1 m ≥ 2.5 m.
  - `branch_4`: another car (track 2) behind in lane 102 at 25 m/s, y = 2.0 m, centre 12 m behind
    at t = 2 s: centres approach within 1.2 s to 1.4 m, below 2.5 m; lane 101 is empty.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A lane with its two markings. -/
def withMarkings (st : Structure) (l r : MarkingType × MarkingColour) : Structure :=
  { st with lane := st.lane.map fun li => { li with markingLeft := some l, markingRight := some r } }

/-- The two lanes of the one-direction roadway, with the line `between` them. -/
def lanes (between : MarkingType) : List Structure :=
  [ withMarkings
      (Build.lane 101 [(m (-100), m 4), (m 300, m 4), (m 300, m 8), (m (-100), m 8)] Build.east
        none (some 102) (some 1) (some 2) (entersNone := true))
      (MarkingType.solid, MarkingColour.white) (between, MarkingColour.white)
  , withMarkings
      (Build.lane 102 [(m (-100), m 0), (m 300, m 0), (m 300, m 4), (m (-100), m 4)] Build.east
        (some 101) none (some 2) (some 2) (entersNone := true))
      (between, MarkingColour.white) (MarkingType.solid, MarkingColour.white) ]

def car (track : TrackId) (x y : Q) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east v (cm 225, cm 90, cm 75)

/-- The subject's lateral position in a lane change. -/
def changeY : Nat → Q
  | 0 => cm 200
  | 1 => cm 260
  | 2 => cm 340
  | _ => cm 460

def subject (k : Nat) (y : Q) (ind : TurnIndicatorState) : RoadUser :=
  Build.withSignals (car 1 (m (15 * Int.ofNat k)) y (Units.metresPerSecond 15)) fun sg =>
    { sg with turnIndicator := some ind, handSignal := some .noSignal }

def changeTrace (between : MarkingType) (ind : TurnIndicatorState)
    (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (subject k (changeY k) ind :: others k) (lanes between) []

/-- `forbid` (violated): A car alone on a two-lane one-direction roadway with a broken white line between the lanes moves from lane 2 into lane 1, its left neighbour, with the indicator off and no hand signal. -/
def forbidTrace : Trace := changeTrace .broken .off

/-- `permit` (compliant): The same move with the left indicator on when the body reaches lane 1; lane 1 is empty and no road user approaches. -/
def permitTrace : Trace := changeTrace .broken .left

/-- `idle` (not_applicable): The car keeps to lane 2 throughout. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject k (cm 200) .off] (lanes .broken) []

/-- `blind` (unknown): The same move into an empty lane 1, but this source observes neither the turn indicator nor hand signals. -/
def blindTrace : Trace := changeTrace .broken .left

/-- `branch_1` (violated): The car signals left and moves into lane 1 while another car travels in lane 1 alongside it, the surface gap between them far below the critical gap times their speed. -/
def branch_1Trace : Trace :=
  changeTrace .broken .left fun k =>
    [car 2 (m (15 * Int.ofNat k)) (cm 650) (Units.metresPerSecond 15)]

/-- `branch_2` (not_applicable): The two lanes are separated by no painted marking (type none); the car moves into the left neighbour without signalling. -/
def branch_2Trace : Trace := changeTrace MarkingType.none .off

/-- `branch_3` (violated): The car signals left and moves into lane 1 behind a slower car in lane 1;
    the gap is below the subject's (the larger) speed times the critical gap, though above the other
    car's speed times it, and the centres do not come near. -/
def branch_3Trace : Trace :=
  changeTrace .broken .left fun k =>
    [car 2 (cm (3650 + 500 * Int.ofNat k)) (cm 650) (Units.metresPerSecond 5)]

/-- `branch_4` (violated): The car signals left and moves into an empty lane 1 while a faster car
    closes on it from behind in lane 2, its centre coming within the clearance inside the horizon. -/
def branch_4Trace : Trace :=
  changeTrace .broken .left fun k =>
    [car 2 (m (-32 + 25 * Int.ofNat k)) (cm 200) (Units.metresPerSecond 25)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_1b"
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
  , witness "blind" blindTrace (.unknown []) ["sig.turn_indicator", "sig.hand_signal"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_223_1b
