/-
  Witnesses for NRS_484B_250_1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection i (10): the square (-5,-5)–(5,5);
  - c1 (11): x's eastbound approach lane, (-50,-5)–(-5,0), direction east, entering i, on
    highway A (20, the east–west strip (-50,-5)–(50,5));
  - c2 (12): the cross highway's northbound approach lane, (0,-50)–(5,-5), direction north,
    entering i, on highway B (21, the north–south strip);
  - c3 (13): a westbound approach lane from the east, (5,0)–(50,5), direction west, entering i,
    on highway A (branch_3: x's own highway) or on highway C (22: the offset junction of
    branch_2, branch_4, branch_5, branch_6);
  - bodies: half-length 2 m, half-width 1 m, half-height 1 m, motor vehicles; occupancy is derived
    from the footprints.
  Instants: every 0.5 s (4 scenes; 8 for no_effect_2_target), x entering i at the third scene
  (t = 1000 ms; t = 2500 ms in no_effect_2_target); branch_6 every 50 ms (30 scenes), x entering at
  t = 1400 ms.
  - forbid: x at (-5,-2.5) east 10 m/s, y at (2.5,-3.5) north 5 m/s: closest approach after
    0.64 s at about 2.46 m (below 4 m, within 3 s).
  - permit: y at (2.5,6.5) north 10 m/s, moving apart from x: no approach.
  - branch_2..5: y at (3,2) heading (-0.8,-0.6) at 5 m/s: closest approach after 0.61 s at about
    2.72 m. branch_6: y at rest at (2.6,0) after turning about 76° left since it entered i:
    closest approach after 0.935 s at 2.5 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: x ↦ 1 (y ↦ 2, quantified)

/-- A motor vehicle with yaw rate zero, indicator off and no hand signal. -/
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals
    (Build.withKin (Build.user track [.motorVehicle] pos heading speed (m 2, m 1, m 1))
      fun k => { k with yawRate := some Q.zero })
    fun s => { s with turnIndicator := some .off, handSignal := some .noSignal }

def interI : Structure := Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5)
def laneC1 : Structure :=
  { Build.lane 11 [(m (-50), m (-5)), (m (-5), m (-5)), (m (-5), m 0), (m (-50), m 0)] Build.east
      (enters := some 10) with ways := some [20] }
def laneCross : Structure :=
  { Build.lane 12 [(m 0, m (-50)), (m 5, m (-50)), (m 5, m (-5)), (m 0, m (-5))] Build.north
      (enters := some 10) with ways := some [21] }
def laneOpp (way : RegionId) : Structure :=
  { Build.lane 13 [(m 5, m 0), (m 50, m 0), (m 50, m 5), (m 5, m 5)] Build.west
      (enters := some 10) with ways := some [way] }
def hwyA : Structure := Build.rect 20 .highway (m (-50)) (m (-5)) (m 50) (m 5)
def hwyB : Structure := Build.rect 21 .highway (m (-5)) (m (-50)) (m 5) (m 50)
def hwyC : Structure := Build.rect 22 .highway (m 5) (m 0) (m 50) (m 5)

def crossStructures : List Structure := [interI, laneC1, laneCross, hwyA, hwyB]

/-- x on c1, east at 10 m/s, its front reaching i at scene 2. -/
def xAt (k : Nat) : RoadUser := car 1 (cm (-1500 + 500 * (k : Int)), cm (-250)) Build.east (m 10)

/-- y crossing from c2, north at 5 m/s, inside i at scene 2 in x's path. -/
def yCrossing (k : Nat) : RoadUser := car 2 (cm 250, cm (-850 + 250 * (k : Int))) Build.north (m 5)

/-- y from c2, north at 10 m/s, past x's path at scene 2. -/
def yPassed (k : Nat) (track : TrackId := 2) : RoadUser :=
  car track (cm 250, cm (-350 + 500 * (k : Int))) Build.north (m 10)

def crossTrace (devices : List Device) (withY : Bool) (passed : Bool := false) : Trace :=
  Build.trace 4 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      (if withY then [xAt k, if passed then yPassed k else yCrossing k] else [xAt k])
      crossStructures devices

/-- An installed, uncovered, inoperative traffic signal governing c1. -/
def deadSignal : Device :=
  { Build.signal 31 [11] [.dark] with inoperative := some true, uncovered := some true }

/-- `forbid` (violated): Uncontrolled four-way intersection i of two highways. y entered i from the cross highway's approach lane and is crossing; x, on its own approach lane c1 entering i, enters i while y's predicted closest approach to x within p.conflict_horizon is below p.conflict_clearance. -/
def forbidTrace : Trace := crossTrace [] true

/-- `permit` (compliant): Same intersection; y entered i from the cross highway and has already passed x's path, moving away, when x enters i: no closest approach within the horizon. -/
def permitTrace : Trace := crossTrace [] true (passed := true)

/-- `idle` (not_applicable): As in forbid, but a stop sign governs x's approach lane c1 (dev.governs): the intersection is controlled by an official traffic-control device. -/
def idleTrace : Trace := crossTrace [Build.sign 30 .stopSign [11]] true

/-- `blind` (unknown): As in forbid (both approach carriers are lanes whose entrance into i the source records), but the source does not record which highway the approach lanes lie on, so whether y entered from a different highway cannot be decided while the conflict holds. -/
def blindTrace : Trace := crossTrace [] true

/-- `branch_1` (not_applicable): x enters the uncontrolled intersection alone: no other vehicle is within it, so no vehicle is owed the right-of-way; a decided verdict with no other party. -/
def branch_1Trace : Trace := crossTrace [] false

/-- y coming from c3 (westbound), turning toward the south-west inside i: velocity (-4,-3) m/s,
    its heading turning left from (-4,-1) to (-4,-4) over the four scenes. -/
def yOpp (k : Nat) (sig : Signals → Signals) (yaw : Q) : RoadUser :=
  Build.withKin
    (Build.withSignals
      (car 2 (cm (700 - 200 * (k : Int)), cm (500 - 150 * (k : Int)))
        (m (-4), m (-1 - (k : Int))) (m 5)) sig)
    fun kn => { kn with yawRate := some yaw, velocity := some (m (-4), m (-3)) }

/-- The offset-junction (or same-highway) scene: c1 and c3 opposite, c3 on highway `way`. With
    `withY2`, a second vehicle (track 3) that entered from c2 has passed x's path: it makes the rule
    apply without a conflict, so the verdict turns on whether y (track 2) is excepted. -/
def oppTrace (way : RegionId) (sig : Signals → Signals) (yaw : Q) (withY2 : Bool := false) : Trace :=
  Build.trace 4 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      (if withY2 then [xAt k, yOpp k sig yaw, yPassed k 3] else [xAt k, yOpp k sig yaw])
      (if withY2 then [interI, laneC1, laneOpp way, laneCross, hwyA, hwyB, hwyC]
       else [interI, laneC1, laneOpp way, hwyA, hwyC]) []

/-- `branch_2` (not_applicable): Offset junction: y entered i from an approach lane of a different highway whose designated direction is opposite to c1's, and y shows a left turn indicator; x enters in a predicted conflict with y. The opposite-direction left-turn exception removes the duty. -/
def branch_2Trace : Trace :=
  oppTrace 22 (fun s => { s with turnIndicator := some .left }) Q.zero

/-- `branch_3` (not_applicable): y entered i from the opposite approach lane of x's own highway and crosses x's path; x enters in a predicted conflict. y did not enter from a different highway. -/
def branch_3Trace : Trace := oppTrace 20 id Q.zero

/-- `branch_4` (not_applicable): as branch_2, but y gives a left hand signal, its indicator off. -/
def branch_4Trace : Trace :=
  oppTrace 22 (fun s => { s with handSignal := some .left }) Q.zero

/-- `branch_5` (not_applicable): as branch_2, but y gives no signal and is yawing left in i. -/
def branch_5Trace : Trace := oppTrace 22 id (Units.degrees 10)

/-- `branch_6` (not_applicable): offset junction sampled every 50 ms; y entered i from c3 and
    has turned left by about 76° since, now at rest in x's path, no signal, not yawing; x enters
    in a predicted conflict. y has made the left turn: the exception removes the duty. -/
def yTurned (k : Nat) : RoadUser :=
  let moving := k < 20
  let kk : Int := if moving then (k : Int) else 20
  let yaw : Q := if 1 ≤ k ∧ k ≤ 18 then Units.degrees 90 else Q.zero
  let hk : Int := if k ≤ 18 then (k : Int) else 18
  Build.withKin (car 2 (mm (7100 - 225 * kk), mm (2500 - 125 * kk)) (m (-20), m (-hk)) (m 0))
    fun kn => { kn with
      yawRate := some yaw
      velocity := some (if moving then (mm (-4500), mm (-2500)) else (Q.zero, Q.zero))
      speed := some (if moving then mm 5148 else Q.zero) }

/-- With `withY2`, a second vehicle (track 3) entered i from c2 and is past x's path, north at
    10 m/s, when x enters: no conflict with it. -/
def turnedTrace (withY2 : Bool := false) : Trace :=
  Build.trace 30 0 (Units.milliseconds 50) fun k t =>
    let x := car 1 (mm (-20750 + 500 * (k : Int)), cm (-250)) Build.east (m 10)
    let y2 := car 3 (cm 250, mm (-7400 + 500 * (k : Int))) Build.north (m 10)
    Build.scene t (some 1)
      (if withY2 then [x, yTurned k, y2] else [x, yTurned k])
      (if withY2 then [interI, laneC1, laneOpp 22, laneCross, hwyA, hwyB, hwyC]
       else [interI, laneC1, laneOpp 22, hwyA, hwyC]) []

def branch_6Trace : Trace := turnedTrace

/-- `branch_7` (not_applicable): as forbid, but a yield sign governs the intersection i itself. -/
def branch_7Trace : Trace := crossTrace [Build.sign 32 .yieldSign [10]] true

/-- `branch_8` (compliant): as branch_2 (y opposite, left indicator, in conflict), with a second
    vehicle from the cross highway past x's path: the excepted y is owed nothing, the other is not
    in conflict. -/
def branch_8Trace : Trace :=
  oppTrace 22 (fun s => { s with turnIndicator := some .left }) Q.zero (withY2 := true)

/-- `branch_9` (compliant): as branch_8, y giving a left hand signal instead. -/
def branch_9Trace : Trace :=
  oppTrace 22 (fun s => { s with handSignal := some .left }) Q.zero (withY2 := true)

/-- `branch_10` (compliant): as branch_8, y giving no signal and yawing left in i. -/
def branch_10Trace : Trace := oppTrace 22 id (Units.degrees 10) (withY2 := true)

/-- `branch_11` (compliant): as branch_6 (y has turned left since entering i), with a second
    vehicle from the cross highway past x's path. -/
def branch_11Trace : Trace := turnedTrace (withY2 := true)

/-- Two abutting intersection regions x enters at once, straddling the line between its two
    eastbound lanes: i1 (50, south half) entered by c1a (51) and by the cross lane cA (53); i2 (60,
    north half) entered by c1b (61) and by the southbound cross lane cB (63). yA (track 2) entered
    i1 from cA and turned east at 15 m/s, moving away from x; yB (track 3) entered i2 from cB and
    crosses x's path (closest approach after 0.76 s at about 0.22 m). -/
def i1 : Structure := Build.rect 50 .intersection (m (-5)) (m (-5)) (m 5) (m 0)
def i2 : Structure := Build.rect 60 .intersection (m (-5)) (m 0) (m 5) (m 5)
def c1a : Structure :=
  { Build.lane 51 [(m (-50), m (-5)), (m (-5), m (-5)), (m (-5), m 0), (m (-50), m 0)] Build.east
      (enters := some 50) with ways := some [20] }
def c1b : Structure :=
  { Build.lane 61 [(m (-50), m 0), (m (-5), m 0), (m (-5), m 5), (m (-50), m 5)] Build.east
      (enters := some 60) with ways := some [20] }
def cA : Structure :=
  { Build.lane 53 [(m 0, m (-50)), (m 5, m (-50)), (m 5, m (-5)), (m 0, m (-5))] Build.north
      (enters := some 50) with ways := some [21] }
def cB : Structure :=
  { Build.lane 63 [(m 0, m 5), (m 5, m 5), (m 5, m 50), (m 0, m 50)] Build.south
      (enters := some 60) with ways := some [21] }

def yA (k : Nat) : RoadUser :=
  if k < 2 then car 2 (cm 250, cm (-800 + 250 * (k : Int))) Build.north (m 5)
  else car 2 (cm (400 + 750 * ((k : Int) - 2)), m (-3)) Build.east (m 15)

def yB (k : Nat) : RoadUser := car 3 (cm 250, cm (900 - 250 * (k : Int))) Build.south (m 5)

def twoJunctionTrace (devices : List Device) : Trace :=
  Build.trace 4 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [car 1 (cm (-1500 + 500 * (k : Int)), m 0) Build.east (m 10), yA k, yB k]
      [i1, i2, c1a, c1b, cA, cB, hwyA, hwyB] devices

/-- `branch_12` (compliant): the two intersections; a stop sign governs c1b, so i2 is controlled
    and yB is owed nothing under this section; at i1 yA is not in conflict. -/
def branch_12Trace : Trace := twoJunctionTrace [Build.sign 33 .stopSign [61]]

/-- `branch_13` (compliant): as branch_12, but a yield sign governs i2 itself. -/
def branch_13Trace : Trace := twoJunctionTrace [Build.sign 34 .yieldSign [60]]

/-- `no_effect_1_target` (not_applicable): x enters an intersection whose approach lanes are governed by an installed, uncovered, inoperative traffic signal (dev.inoperative), where NRS_484B_250_4_o1 applies to x; y entered from the cross highway and conflicts with x. This node does not apply: the intersection is controlled by a traffic signal. -/
def no_effect_1_targetTrace : Trace := crossTrace [deadSignal] true

/-- `no_effect_1_node` (violated): Uncontrolled intersection with no traffic signal, where NRS_484B_250_4_o1 does not apply; x enters while y, which entered from the cross highway, is in a predicted conflict. -/
def no_effect_1_nodeTrace : Trace := crossTrace [] true

/-- A pavement-marked stop line marking c1, just before i. -/
def stopLine : Structure :=
  { Build.rect 40 .stopLine (cm (-600)) (m (-5)) (cm (-550)) (m 0) with
      markedBy := some .pavement, entranceOf := [11], entranceObserved := true, ways := some [20] }

/-- x at rest at the stop line for 2.5 s, then entering i at scene 5. -/
def xStopThenGo (k : Nat) : RoadUser :=
  if k < 5 then car 1 (cm (-760), cm (-250)) Build.east (m 0)
  else car 1 (cm (-650 + 150 * ((k : Int) - 5)), cm (-250)) Build.east (m 3)

/-- `no_effect_2_target` (not_applicable): x enters an intersection controlled by an installed, uncovered, inoperative traffic signal, where NRS_484B_250_4_o2 applies to x; y within i from the cross highway. This node does not apply there. -/
def no_effect_2_targetTrace : Trace :=
  Build.trace 8 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [xStopThenGo k, car 2 (cm 250, cm (-350 + 250 * ((k : Int) - 5))) Build.north (m 5)]
      (crossStructures ++ [stopLine]) [deadSignal]

/-- `no_effect_2_node` (compliant): Uncontrolled intersection without any signal, where NRS_484B_250_4_o2 does not apply; x enters after y, which entered from the cross highway, has passed x's path. -/
def no_effect_2_nodeTrace : Trace := crossTrace [] true (passed := true)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 1500)) : Scenario :=
  { name := name
    rule := "NRS_484B_250_1"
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
  , witness "blind" blindTrace (.unknown []) ["st.on_way"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable (window := some (0, 1450))
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant (window := some (0, 1450))
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable (window := some (0, 3500))
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant ]

end TrafficSpecWitness.NRS_484B_250_1
