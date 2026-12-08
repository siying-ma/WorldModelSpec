/-
  Witnesses for NRS_484B_250_2.

  Geometry (every figure is the witness's own and appears nowhere in the rule). A four-leg
  junction: intersection 10 is the square [-10,10]²; four approach carriers (lanes), each half
  a roadway wide and 50 m long, enter it: c1 = 1 (x ∈ [0,10], y ≤ -10, northbound, on
  highway 101, the south leg), c2 = 2 (y ∈ [0,10], x ≥ 10, westbound, on highway 102),
  c3 = 3 (y ∈ [-10,0], x ≤ -10, eastbound, on highway 102), c4 = 4 (x ∈ [-10,0], y ≥ 10,
  southbound, on highway 103, the north leg, a different way from the south leg). Cars are
  4 m × 2 m, observed every 50 ms, every signal off and every yaw rate zero unless stated.
  x (track 1) runs north up c1 at 10 m/s and its footprint first overlaps the intersection at
  t = 1.0 s, the judged observation. y (track 2) is the other vehicle.

  - forbid / no_effect_1_node / branch_2 / branch_4 / branch_10: y runs west down c2 at 8 m/s
    and enters at 1.85 s; at 1.0 s the constant-velocity paths meet (closest approach 0 m in
    1.69 s), y on x's right, x on y's left.
  - permit / no_effect_2_node: y creeps west at 1 m/s and enters at 1.45 s; closest approach
    5.7 m in 1.75 s.
  - idle: y runs east up c3 (x's left) as in forbid.
  - branch_1: y enters at 4.0 s, 3 s after x.
  - branch_5: y entered 0.5 s before x (closest approach 8.3 m: compliant).
  - branch_6..9, branch_12: opposite approaches: x heads north-north-west, (-0.6, 0.8), through
    c1; y comes south through c4; the bearings still put y on x's right and x on y's left.
    branch_6/7/8/9 each show one limb of the left-turn exception (x's indicator, y's arm signal,
    x yawing left in the intersection, y having turned left since its entry); branch_12 has none.
  - branch_10: forbid with x signalling left (approaches not opposite: still violated).
  - branch_11: forbid with a stop sign on an exit lane (5) that enters no intersection.
  - no_effect_1_target: an inoperative signal head governs the four approaches.
  - no_effect_2_target: x halts at c1's pavement stop line (20) until 1.0 s, then enters at
    1.5 s; an inoperative signal head governs the intersection.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
/-- Hundredths of a metre (a position written to the centimetre). -/
def hm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- The time, in seconds, of step k (50 ms steps). -/
def secs (k : Nat) : Q := Units.milliseconds (Int.ofNat (50 * k))

/-- A position moved along a velocity for a time. -/
def moved (p0 : Vec) (v : Vec) (t : Q) : Vec := (Q.add p0.1 (Q.mul v.1 t), Q.add p0.2 (Q.mul v.2 t))

/-- A passenger car at a position, heading and speed; signals off, yaw rate zero. -/
def car (track : TrackId) (pos heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals
    (Build.withKin (Build.user track [.motorVehicle] pos heading speed (m 2, m 1, cm 75))
      (fun k => { k with yawRate := some (Units.degrees 0) }))
    (fun s => { s with turnIndicator := some .off, handSignal := some .noSignal })

/-- A car moving at constant velocity from `p0` (its position at t = 0). -/
def carAt (track : TrackId) (p0 heading : Vec) (speed : Q) (k : Nat) : RoadUser :=
  car track (moved p0 (Build.scale heading speed) (secs k)) heading speed

def withTurnIndicator (u : RoadUser) (s : TurnIndicatorState) : RoadUser :=
  Build.withSignals u (fun g => { g with turnIndicator := some s })
def withHandSignal (u : RoadUser) (h : HandSignal) : RoadUser :=
  Build.withSignals u (fun g => { g with handSignal := some h })
def withYaw (u : RoadUser) (r : Q) : RoadUser :=
  Build.withKin u (fun k => { k with yawRate := some r })

-- Map ---------------------------------------------------------------------------------------

def junction : Structure :=
  { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [101, 102, 103] }
def laneC1 : Structure :=
  { Build.lane 1 [(m 0, m (-60)), (m 10, m (-60)), (m 10, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10) with ways := some [101] }
def laneC2 : Structure :=
  { Build.lane 2 [(m 10, m 0), (m 60, m 0), (m 60, m 10), (m 10, m 10)] Build.west
      (enters := some 10) with ways := some [102] }
def laneC3 : Structure :=
  { Build.lane 3 [(m (-60), m (-10)), (m (-10), m (-10)), (m (-10), m 0), (m (-60), m 0)] Build.east
      (enters := some 10) with ways := some [102] }
def laneC4 : Structure :=
  { Build.lane 4 [(m (-10), m 10), (m 0, m 10), (m 0, m 60), (m (-10), m 60)] Build.south
      (enters := some 10) with ways := some [103] }
def highwaySouth : Structure := Build.rect 101 .highway (m (-10)) (m (-60)) (m 10) (m 10)
def highwayEastWest : Structure := Build.rect 102 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def highwayNorth : Structure := Build.rect 103 .highway (m (-10)) (m (-10)) (m 10) (m 60)

def map : List Structure :=
  [junction, laneC1, laneC2, laneC3, laneC4, highwaySouth, highwayEastWest, highwayNorth]

-- Movers ------------------------------------------------------------------------------------

/-- x northbound at 10 m/s, first overlapping the intersection at t = 1.0 s (centre y = -11.9). -/
def xNorth (k : Nat) : RoadUser := carAt 1 (m 5, hm (-2190)) Build.north (Units.metresPerSecond 10) k
/-- x heading north-north-west (-0.6, 0.8) at 10 m/s, first overlapping the intersection at 1.0 s
    at centre (2.5, -12). -/
def nnw : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)
def xNNW (k : Nat) : RoadUser := carAt 1 (hm 850, m (-20)) nnw (Units.metresPerSecond 10) k

/-- y westbound on c2 at 8 m/s: at 1.0 s at x = 18.52, entering at 1.85 s; a conflict with xNorth. -/
def yWestConflict (k : Nat) : RoadUser := carAt 2 (hm 2652, m 5) Build.west (Units.metresPerSecond 8) k
/-- y westbound on c2 at 1 m/s, entering at 1.45 s; no conflict with xNorth. -/
def yWestSlow (k : Nat) : RoadUser := carAt 2 (hm 1342, m 5) Build.west (Units.metresPerSecond 1) k
/-- y eastbound on c3 at 8 m/s, entering at 1.85 s: on x's left. -/
def yEastLeft (k : Nat) : RoadUser := carAt 2 (hm (-2652), m (-5)) Build.east (Units.metresPerSecond 8) k
/-- y westbound on c2 at 8 m/s, entering at 4.0 s. -/
def yWestLate (k : Nat) : RoadUser := carAt 2 (hm 4390, m 5) Build.west (Units.metresPerSecond 8) k
/-- y westbound on c2 at 8 m/s, entering at 0.5 s, before x. -/
def yWestEarly (k : Nat) : RoadUser := carAt 2 (hm 1590, m 5) Build.west (Units.metresPerSecond 8) k
/-- y southbound on c4 at 8 m/s, centre x = -2.5, entering at 1.1 s. -/
def ySouth (k : Nat) : RoadUser := carAt 2 (hm (-250), hm 2050) Build.south (Units.metresPerSecond 8) k

/-- y comes through c4 heading (-0.8, -0.6) at 1 m/s, enters the intersection at 0.2 s, turns to
    the left (yaw 90 deg/s from 0.25 s to 0.95 s) until it heads south, and at 1.0 s is in the
    intersection, no longer yawing, having turned left since its entry. -/
def ySouthTurned (k : Nat) : RoadUser :=
  let wsw : Vec := (Units.ratio (-4) 5, Units.ratio (-3) 5)
  let p0 : Vec := (m (-3), hm 1210)
  -- the heading swings from (-0.8, -0.6) at step 4 to south at step 19, a little every step
  let j : Int := if k ≤ 4 then 0 else if k ≥ 19 then 15 else Int.ofNat k - 4
  let h : Vec := (Q.add (Units.ratio (-4) 5) (Units.ratio (4 * j) 75),
                  Q.sub (Units.ratio (-3) 5) (Units.ratio (2 * j) 75))
  let pos : Vec :=
    if k ≤ 12 then moved p0 wsw (secs k)
    else moved (moved p0 wsw (secs 12)) Build.south (Q.sub (secs k) (secs 12))
  let u := car 2 pos h (Units.metresPerSecond 1)
  if 5 ≤ k ∧ k ≤ 19 then withYaw u (Units.degrees 90) else u

/-- x as in xNNW, but heading a little to the right of its course, (-0.59, 0.8), before 1.0 s,
    and yawing to the left (10 deg/s) at 1.0 s, its entry, as its heading swings to (-0.6, 0.8). -/
def xNNWYawing (k : Nat) : RoadUser :=
  let h : Vec := if k ≤ 19 then (Units.ratio (-59) 100, Units.ratio 4 5) else nnw
  let u := car 1 (moved (hm 850, m (-20)) (Build.scale nnw (Units.metresPerSecond 10)) (secs k)) h
    (Units.metresPerSecond 10)
  if k = 20 then withYaw u (Units.degrees 10) else u

-- Traces ------------------------------------------------------------------------------------

def sceneOf (users : List RoadUser) (devices : List Device) (t : Timestamp)
    (extra : List Structure := []) : Scene :=
  Build.scene t (some 1) users (map ++ extra) devices

def mkTrace (n : Nat) (f : Nat → List RoadUser) (devices : List Device := [])
    (extra : List Structure := []) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t => sceneOf (f k) devices t extra

/-- `forbid` (violated): Uncontrolled intersection of two highways. x enters from its approach lane c1; y, approaching from x's right on the cross highway, enters i one second later, within p.simultaneous_entry_window; at x's entry their predicted closest approach within p.conflict_horizon is below p.conflict_clearance. -/
def forbidTrace : Trace := mkTrace 51 fun k => [xNorth k, yWestConflict k]

/-- `permit` (compliant): As in forbid, y on x's right entering within the window, but y is slowing to turn right into the far side and the predicted closest approach stays above p.conflict_clearance at x's entry. -/
def permitTrace : Trace := mkTrace 51 fun k => [xNorth k, yWestSlow k]

/-- `idle` (not_applicable): As in forbid, but y approaches from x's left: x is the vehicle on the right. -/
def idleTrace : Trace := mkTrace 51 fun k => [xNorth k, yEastLeft k]

/-- `blind` (unknown): As in forbid, but the source supplies neither the bearing between the vehicles nor their headings, from which Core would compute it, so which is on the right cannot be decided while the conflict holds. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): y on x's right enters i long after x, beyond p.simultaneous_entry_window in both directions: the entries are not at approximately the same time. -/
def branch_1Trace : Trace := mkTrace 91 fun k => [xNorth k, yWestLate k]

/-- `branch_2` (not_applicable): As in forbid, but a yield sign governs y's approach lane: the intersection is controlled by an official traffic-control device. -/
def branch_2Trace : Trace :=
  mkTrace 51 (fun k => [xNorth k, yWestConflict k]) [Build.sign 201 .yieldSign [2]]

/-- `branch_3` (not_applicable): x enters the uncontrolled intersection with no other vehicle entering within the window: a decided verdict with no other party. -/
def branch_3Trace : Trace := mkTrace 51 fun k => [xNorth k]

/-- `branch_4` (not_applicable): As in forbid, but a stop sign governs the intersection itself. -/
def branch_4Trace : Trace :=
  mkTrace 51 (fun k => [xNorth k, yWestConflict k]) [Build.sign 202 .stopSign [10]]

/-- `branch_5` (compliant): y on x's right entered 0.5 s before x (within the window behind);
    the predicted closest approach at x's entry is 8.3 m. -/
def branch_5Trace : Trace := mkTrace 51 fun k => [xNorth k, yWestEarly k]

/-- `branch_6` (not_applicable): opposite approaches (c1 north, c4 south, different highways),
    y on x's right, and x's turn indicator shows left: the left-turn exception. -/
def branch_6Trace : Trace :=
  mkTrace 51 fun k => [withTurnIndicator (xNNW k) .left, ySouth k]

/-- `branch_7` (not_applicable): as branch_6, but y gives an arm signal for a left turn. -/
def branch_7Trace : Trace :=
  mkTrace 51 fun k => [xNNW k, withHandSignal (ySouth k) .left]

/-- `branch_8` (not_applicable): as branch_6 without signals, but x is yawing to the left
    (10 deg/s) while it enters the intersection: making a left turn. -/
def branch_8Trace : Trace :=
  mkTrace 51 fun k => [xNNWYawing k, ySouth k]

/-- `branch_9` (not_applicable): opposite approaches; y entered from c4 0.8 s before x and has
    turned left by more than p.turn_heading_change_min since, no longer yawing at x's entry. -/
def branch_9Trace : Trace := mkTrace 51 fun k => [xNNW k, ySouthTurned k]

/-- `branch_10` (violated): as forbid (perpendicular approaches), with x's turn indicator left:
    the left-turn signal lifts nothing where the approaches are not opposite. -/
def branch_10Trace : Trace :=
  mkTrace 51 fun k => [withTurnIndicator (xNorth k) .left, yWestConflict k]

/-- An exit lane on the north leg, entering no intersection. -/
def exitNorth : Structure :=
  { Build.lane 5 [(m 0, m 10), (m 10, m 10), (m 10, m 60), (m 0, m 60)] Build.north
      (entersNone := true) with ways := some [103] }

/-- `branch_11` (violated): as forbid, with a stop sign that governs only an exit lane entering
    no intersection: no device controls this intersection. -/
def branch_11Trace : Trace :=
  mkTrace 51 (fun k => [xNorth k, yWestConflict k]) [Build.sign 205 .stopSign [5]] [exitNorth]

/-- y southbound on c4 at 8 m/s with centre x = -4, entering at 1.1 s, its heading drifting to the
    left ((0.002 k, -1) at step k) and yawing 10 deg/s to the left while still outside the
    intersection. -/
def ySouthDrifting (k : Nat) : RoadUser :=
  let h : Vec := (Units.ratio (2 * Int.ofNat k) 1000, Units.metres (-1))
  withYaw (car 2 (moved (m (-4), hm 2050) (Build.scale Build.south (Units.metresPerSecond 8)) (secs k)) h
    (Units.metresPerSecond 8)) (Units.degrees 10)

/-- `branch_12` (violated): opposite approaches, no signal, x going straight; y yaws to the left
    but has not entered the intersection at x's entry, so neither is making a left turn there;
    the predicted closest approach is 3.0 m. -/
def branch_12Trace : Trace := mkTrace 51 fun k => [xNNW k, ySouthDrifting k]

/-- An installed, uncovered traffic signal head showing no indication. -/
def deadSignal (id : DeviceId) (governs : List RegionId) : Device :=
  { Build.signal id governs [.dark] with uncovered := some true, inoperative := some true }

/-- `no_effect_1_target` (not_applicable): x enters an intersection whose approach lanes are governed by an installed, uncovered, inoperative traffic signal, where NRS_484B_250_4_o1 applies to x; y on x's right enters at the same time in conflict. This node does not apply. -/
def no_effect_1_targetTrace : Trace :=
  mkTrace 51 (fun k => [xNorth k, yWestConflict k]) [deadSignal 203 [1, 2, 3, 4]]

/-- `no_effect_1_node` (violated): Uncontrolled intersection without a signal, where NRS_484B_250_4_o1 does not apply; x and y (on x's right) enter at the same time in a predicted conflict. -/
def no_effect_1_nodeTrace : Trace := forbidTrace

/-- x halted at the pavement stop line of c1 until 1.0 s (centre y = -13.9), then at 4 m/s,
    first overlapping the intersection at 1.5 s. -/
def xStopThenGo (k : Nat) : RoadUser :=
  if k ≤ 20 then car 1 (m 5, hm (-1390)) Build.north (Units.metresPerSecond 0)
  else car 1 (moved (m 5, hm (-1390)) (Build.scale Build.north (Units.metresPerSecond 4))
      (Q.sub (secs k) (secs 20))) Build.north (Units.metresPerSecond 4)

/-- y westbound on c2 at 8 m/s, entering at 2.0 s. -/
def yWestAfterStop (k : Nat) : RoadUser := carAt 2 (hm 2790, m 5) Build.west (Units.metresPerSecond 8) k

/-- The pavement stop line marking c1's entrance. -/
def stopLineC1 : Structure :=
  { Build.rect 20 .stopLine (m 0) (hm (-1250)) (m 10) (m (-12)) with
      markedBy := some .pavement, entranceOf := [1], entranceObserved := true, ways := some [101] }

/-- `no_effect_2_target` (not_applicable): x enters an intersection controlled by an inoperative traffic signal, where NRS_484B_250_4_o2 applies to x; this node does not apply. -/
def no_effect_2_targetTrace : Trace :=
  mkTrace 51 (fun k => [xStopThenGo k, yWestAfterStop k]) [deadSignal 204 [10]] [stopLineC1]

/-- `no_effect_2_node` (compliant): Uncontrolled intersection without a signal, where NRS_484B_250_4_o2 does not apply; x and y (on x's right) enter at the same time without a predicted conflict. -/
def no_effect_2_nodeTrace : Trace := permitTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, (τ.length - 1) * 50)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant ]

end TrafficSpecWitness.NRS_484B_250_2
