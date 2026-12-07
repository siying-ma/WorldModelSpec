/-
  Witnesses for NRS_484B_223_1b.

  Geometry (the witness's own figures, none of them in the rule): a highway region 10 (x from -100 to
  300 m, y from -2 to 14 m) carrying three eastbound lanes, 4 m wide: lane 1 (y 8..12, ordinal 1,
  leftmost looking east), lane 2 (y 4..8, ordinal 2), lane 3 (y 0..4, ordinal 3), count 3, each on the
  highway, broken white markings between them (solid edges outside). Region 20, where present, is an
  intersection over x 18..40 m.

  x (track 1) is a car (half extents 2.25 × 0.9 m) heading east at 20 m/s, 1 m per observation, 31
  observations 50 ms apart (t = 0..1500 ms). Changing lanes, its centre stays at y = 6 m up to
  observation 15 and then moves 25 cm left per observation: at t = 950 ms its left side is at 7.90 m
  (10 cm short of lane 1), at t = 1000 ms at 8.15 m, so the overlap with lane 1 begins there, x still
  overlapping lane 2. Keeping its lane, its centre stays at y = 6 m.

  y (track 2), where present, is a car in lane 1 (centre y = 10 m) heading east; its position at
  t = 1000 ms against x (centre at 20 m) sets the longitudinal gap the headway (reading: 1 s) is held
  against: abreast (overlap 4.5 m), 45.5 m ahead (x following at 20 m/s), 15 m ahead and slower
  (10 m/s; x at 20 m/s following too close), or 25 m behind and faster (30 m/s, following too close).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- A rectangle as a polygon. -/
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- A lane on highway 10 with its markings. -/
def marked (st : Structure) (ml mr : MarkingType × MarkingColour) : Structure :=
  { st with
    lane := st.lane.map fun li => { li with markingLeft := some ml, markingRight := some mr }
    ways := some [10] }

/-- The highway and its three eastbound lanes; `between12` is the marking shared by lanes 1 and 2. -/
def carriageway (between12 : MarkingType := .broken) : List Structure :=
  [ Build.rect 10 .highway (m (-100)) (m (-2)) (m 300) (m 14)
  , marked (Build.lane 1 (box (m (-100)) (m 8) (m 300) (m 12)) Build.east none (some 2) (some 1) (some 3))
      (.solid, .yellow) (between12, .white)
  , marked (Build.lane 2 (box (m (-100)) (m 4) (m 300) (m 8)) Build.east (some 1) (some 3) (some 2) (some 3))
      (between12, .white) (.broken, .white)
  , marked (Build.lane 3 (box (m (-100)) (m 0) (m 300) (m 4)) Build.east (some 2) none (some 3) (some 3))
      (.broken, .white) (.solid, .white) ]

/-- x's lateral position: changing into lane 1 (overlap begins at observation 20, t = 1000 ms). -/
def changeLat (k : Nat) : Q := if k ≤ 15 then cm 600 else cm (600 + 25 * ((k : Int) - 15))

/-- x's lateral position: keeping lane 2. -/
def keepLat (_k : Nat) : Q := cm 600

/-- x at observation `k`, with its indicator and arm signal. -/
def xUser (k : Nat) (lat : Nat → Q) (ti : Option TurnIndicatorState) (hs : HandSignal) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (k : Int), lat k) Build.east (Units.metresPerSecond 20) (cm 225, cm 90, cm 75))
    fun s => { s with turnIndicator := ti, handSignal := some hs }

/-- y in lane 1: centre at `c` cm at observation 0, moving east at `vy` m/s (vy·5 cm per observation). -/
def yUser (k : Nat) (c vy : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (c + vy * 5 * (k : Int)), m 10) Build.east (Units.metresPerSecond vy) (cm 225, cm 90, cm 75)

/-- A trace of 31 observations, 50 ms apart. -/
def run (users : Nat → List RoadUser) (structures : List Structure := carriageway) : Trace :=
  Build.trace 31 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) (users k) structures []

def leftAlways (_k : Nat) : Option TurnIndicatorState := some .left
def offAlways (_k : Nat) : Option TurnIndicatorState := some .off

/-- `forbid` (violated): A highway with three lanes in one direction (count 3), broken white markings between them. x travels along lane 2, no other road user in the scene, indicator off and no hand signal, and its footprint begins to overlap lane 1 (the left neighbour) at t=1000 ms: no signal at t=950 or t=1000 ms, so violated. -/
def forbidTrace : Trace :=
  run fun k => [xUser k changeLat (offAlways k) .noSignal]

/-- `permit` (compliant): Same highway; no other road user in the scene. x shows the left indicator from t=0 and its footprint begins to overlap lane 1 at t=1000 ms: the signal held at t=950 and t=1000 ms and no traffic occupies lane 1, so compliant (the duty binds x alone). -/
def permitTrace : Trace :=
  run fun k => [xUser k changeLat (leftAlways k) .noSignal]

/-- `idle` (not_applicable): Same highway; x stays within lane 2 throughout, never beginning to overlap another lane: no lane change, not applicable. -/
def idleTrace : Trace :=
  run fun k => [xUser k keepLat (offAlways k) .noSignal]

/-- `blind` (unknown): Same as forbid, but the source does not observe x's turn indicator and records x's hand signal as no_signal: whether the appropriate signal was given is unknown. -/
def blindTrace : Trace :=
  run fun k => [xUser k changeLat none .noSignal]

/-- `branch_1` (violated): Same as permit, but a car y of traffic occupies lane 1 abreast of x (longitudinal overlap positive) at t=1000 ms: the gap is not safe, violated although the signal was given. -/
def branch_1Trace : Trace :=
  run fun k => [xUser k changeLat (leftAlways k) .noSignal, yUser k 0 20]

/-- `branch_2` (compliant): Same as branch_1, but y is in lane 1 well ahead of x, the longitudinal gap larger than x's speed times the headway: compliant. -/
def branch_2Trace : Trace :=
  run fun k => [xUser k changeLat (leftAlways k) .noSignal, yUser k 5000 20]

/-- `branch_3` (not_applicable): x's footprint begins to overlap lane 1 while it also overlaps an intersection region: no lane change, not applicable. -/
def branch_3Trace : Trace :=
  run (fun k => [xUser k changeLat (offAlways k) .noSignal])
    (carriageway ++ [Build.rect 20 .intersection (m 18) (m (-2)) (m 40) (m 14)])

/-- `branch_4` (not_applicable): Same as forbid, but lane 2's marking on its left side is of type none: the lanes are not shown clearly marked, not applicable. -/
def branch_4Trace : Trace :=
  run (fun k => [xUser k changeLat (offAlways k) .noSignal]) (carriageway .none)

/-- `branch_5` (violated): Same as permit, but x shows the right indicator while moving into lane 1, its left neighbour: the signal is not the appropriate one, violated. -/
def branch_5Trace : Trace :=
  run fun k => [xUser k changeLat (some .right) .noSignal]

/-- `branch_6` (compliant): Same as forbid, but x's driver gives the left arm signal throughout (indicator off): the appropriate signal by hand, compliant. -/
def branch_6Trace : Trace :=
  run fun k => [xUser k changeLat (offAlways k) .left]

/-- `branch_7` (violated): Same as permit, but the left indicator lights only at t=1000 ms, when the overlap with lane 1 begins: not given before the move, violated. -/
def branch_7Trace : Trace :=
  run fun k => [xUser k changeLat (if k ≥ 20 then some .left else some .off) .noSignal]

/-- `branch_8` (violated): Same as permit, but y in lane 1 is 25 m behind x at 30 m/s: the follower y's speed times the headway exceeds the gap, violated (x's own speed would not). -/
def branch_8Trace : Trace :=
  run fun k => [xUser k changeLat (leftAlways k) .noSignal, yUser k (-3950) 30]

/-- `branch_9` (violated): Same as permit, but y in lane 1 is 15 m ahead of x at 10 m/s: the follower x's speed times the headway exceeds the gap, violated (y's speed would not). -/
def branch_9Trace : Trace :=
  run fun k => [xUser k changeLat (leftAlways k) .noSignal, yUser k 2950 10]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_1b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, 1500)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.turn_indicator"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_223_1b
