/-
  Witnesses for NRS_484B_127_2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - Two-lane two-way road (`twoWay`): lane 10 eastbound, y ∈ [0, 4] m, and lane 11 westbound,
    y ∈ [4, 8] m, each one lane in its direction, x ∈ [-100, 1000] m.
  - Multi-lane road (`twoEast`, branch_1): lanes 10 (y ∈ [0, 4]) and 11 (y ∈ [4, 8]), both
    eastbound, two lanes in that direction.
  - Bodies: trucks and combinations 12 m long, 2.5 m wide (98 in, above 80 in), 4 m high; a
    passenger car 4 m long, 1.8 m wide.
  - Instants: one per second from t = 0; the recovery window of the reading is 10 s, so a gap
    shortfall held from t = 0 counts from t = 10 s.
  - forbid / blind / branch_1: truck x at 20·t m, truck y at 20·t + 50 m, both at 20 m/s in lane
    10: surface gap 38 m, well under 500 ft (152.4 m), for 16 s.
  - permit: y a combination at 20·t + 210 m: surface gap 198 m, above 500 ft.
  - idle: only a passenger car ahead of x in its lane.
  - branch_2: as forbid with a 15 m gap until t = 11 s; from t = 12 s x straddles lanes 10 and 11
    (centre at y = 5 m) at 30 m/s, closing on y's rear: x follows y and is overtaking it.
  - branch_3: y (25 m/s in lane 11, ahead of x) cuts into lane 10 at t = 9 s, 40 m ahead of x;
    the shortfall lasts 7 s, shorter than the window, when the trace ends.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- Truck or combination body: half-length 6 m, half-width 1.25 m, half-height 2 m. -/
def heavy : Q × Q × Q := (m 6, cm 125, m 2)
/-- Passenger car body: half-length 2 m, half-width 0.9 m, half-height 0.75 m. -/
def car : Q × Q × Q := (m 2, cm 90, cm 75)

def laneBox (y0 y1 : Int) : List Vec := [(m (-100), m y0), (m 1000, m y0), (m 1000, m y1), (m (-100), m y1)]

/-- Two-lane two-way highway: one lane in each direction. -/
def twoWay : List Structure :=
  [ Build.lane 10 (laneBox 0 4) Build.east (ordinal := some 1) (count := some 1)
  , Build.lane 11 (laneBox 4 8) Build.west (ordinal := some 1) (count := some 1) ]

/-- Two eastbound lanes: lane 11 (north) is first from the left, lane 10 second. -/
def twoEast : List Structure :=
  [ Build.lane 10 (laneBox 0 4) Build.east (left := some 11) (ordinal := some 2) (count := some 2)
  , Build.lane 11 (laneBox 4 8) Build.east (right := some 10) (ordinal := some 1) (count := some 2) ]

def kI (k : Nat) : Int := (k : Int)

/-- Truck x following truck y in lane 10 at 50 m between centres (38 m surface gap). -/
def closeFollowing (road : List Structure) : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.truck] (m (20 * kI k), m 2) Build.east (Units.metresPerSecond 20) heavy
      , Build.user 2 [.truck] (m (20 * kI k + 50), m 2) Build.east (Units.metresPerSecond 20) heavy ]
      road
      []

/-- `forbid` (violated): Two-lane two-way highway (lane count one in each direction). Truck x, wider than 80 in, follows truck y, wider than 80 in, in the same lane with a surface gap well under 500 ft, for longer than the recovery window; no overtaking. -/
def forbidTrace : Trace := closeFollowing twoWay

/-- `permit` (compliant): Same road; x follows y with a surface gap above 500 ft throughout. -/
def permitTrace : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.truck] (m (20 * kI k), m 2) Build.east (Units.metresPerSecond 20) heavy
      , Build.user 2 [.vehicleCombination] (m (20 * kI k + 210), m 2) Build.east (Units.metresPerSecond 20) heavy ]
      twoWay
      []

/-- `idle` (not_applicable): x drives with no truck or combination ahead of it in its lane. -/
def idleTrace : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.truck] (m (20 * kI k), m 2) Build.east (Units.metresPerSecond 20) heavy
      , Build.user 2 [.motorVehicle] (m (20 * kI k + 50), m 2) Build.east (Units.metresPerSecond 20) car ]
      twoWay
      []

/-- `blind` (unknown): As forbid, but st.lane_adjacency is not observed for x's lane, so whether two lanes serve its direction is unknown. -/
def blindTrace : Trace := closeFollowing twoWay

/-- `branch_1` (not_applicable): As forbid, but on a highway whose lanes in x's direction count two. -/
def branch_1Trace : Trace := closeFollowing twoEast

/-- x's position along the road in branch_2: 20 m/s until t = 12 s, then 30 m/s. -/
def b2xPos (k : Nat) : Int := if k ≤ 12 then 73 + 20 * kI k else 313 + 30 * (kI k - 12)

/-- `branch_2` (not_applicable): As forbid, but x has pulled into the opposing lane and, faster than y, is abreast of y's rear: x is overtaking y. -/
def branch_2Trace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let pulledOut := decide (k ≥ 12)
    Build.scene t (some 1)
      [ Build.user 1 [.truck] (m (b2xPos k), if pulledOut then m 5 else m 2) Build.east
          (if pulledOut then Units.metresPerSecond 30 else Units.metresPerSecond 20) heavy
      , Build.user 2 [.truck] (m (100 + 20 * kI k), m 2) Build.east (Units.metresPerSecond 20) heavy ]
      twoWay
      []

/-- `branch_3` (compliant): y cut in ahead of x: the gap is under 500 ft only for a time shorter than the recovery window. -/
def branch_3Trace : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t =>
    let cutIn := decide (k ≥ 9)
    Build.scene t (some 1)
      [ Build.user 1 [.vehicleCombination] (m (20 * kI k), m 2) Build.east (Units.metresPerSecond 20) heavy
      , if cutIn then
          Build.user 2 [.truck] (m (20 * kI k + 52), m 2) Build.east (Units.metresPerSecond 20) heavy
        else
          Build.user 2 [.truck] (m (25 * kI k + 7), m 6) Build.east (Units.metresPerSecond 25) heavy ]
      twoWay
      []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 15000)) : Scenario :=
  { name := name
    rule := "NRS_484B_127_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .notApplicable
  -- judged only while x straddles the lanes, following y and overtaking it
  , witness "branch_2" branch_2Trace .notApplicable (window := some (12000, 14000))
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.NRS_484B_127_2
