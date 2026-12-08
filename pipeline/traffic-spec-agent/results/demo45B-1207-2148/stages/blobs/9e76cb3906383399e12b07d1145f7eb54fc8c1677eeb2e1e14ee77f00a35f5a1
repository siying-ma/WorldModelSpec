/-
  Witnesses for NRS_484B_253_o2.

  The map (static in every scene): an uncontrolled intersection i (region 10), the square
  (-10, -10)–(10, 10) m; y's approach lane c1 (region 11), x ∈ [0, 4], y ∈ [-16, -10], designated
  north, entering i; x's approach lane c2 (region 12), x ∈ [-4, 0], y ∈ [10, 100], designated south,
  entering i. Every body is a motor vehicle 5 m × 2 m. Scenes every 50 ms (the acquisition step, so
  that a heading change since entering i is integrated).

  y (track 2): from (2, -19) (on no region) north at 10 m/s; it occupies c1 from step 1, i from
  step 13, and i alone from step 24; at step 28 it is at (2, -5). From step 29 it turns: its
  heading rotates to the left with a yaw rate above the 2 deg/s resolution and it moves slowly
  across i. Step 29 is the onset of its turn.

  x (track 1): southbound on c2 at 10 m/s along x = -2, its front reaching i's edge (y = 10) at
  the entry step (128 in most witnesses): at the onset its front is 59.5 m from i, a gap of 49.5 m
  against 10 m/s × 4.1 s = 41 m, so it is no immediate hazard. At the entry, y is at (-2, -1)
  moving (-0.8, 0.8) m/s: the predicted closest approach is about 1.2 s ahead at about 1 m
  (below 4 m within 3 s): forbid. In permit y is at (-7, -1) moving (-1.8, 0.8) m/s: closest
  approach about 7.2 m.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.micrometresPerSecond n
def deg (n : Int) : Q := Units.degrees n
def num (n : Int) : Q := Units.ratio n 1

-- Binders ↦ tracks: x ↦ 1 (y is track 2, a third vehicle z track 3)

def dt : Q := Units.milliseconds 50

def body : Q × Q × Q := (cm 250, m 1, cm 75)

def intersectionI : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneC1 : Structure :=
  Build.lane 11 [(m 0, m (-16)), (m 4, m (-16)), (m 4, m (-10)), (m 0, m (-10))] Build.north (enters := some 10)
def laneC2 : Structure :=
  Build.lane 12 [(m (-4), m 10), (m 0, m 10), (m 0, m 100), (m (-4), m 100)] Build.south (enters := some 10)
def theMap : List Structure := [intersectionI, laneC1, laneC2]

/-- A motor vehicle with its position, heading, velocity, speed and yaw rate. -/
def vehicle (track : TrackId) (pos heading vel : Vec) (speed yaw : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed body) fun k =>
    { k with velocity := some vel, yawRate := some yaw }

def signalling (u : RoadUser) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  Build.withSignals u fun s => { s with turnIndicator := some ind, handSignal := some hand }

/-- x southbound on c2 at 10 m/s, its front reaching i's edge at step `entry`. -/
def xAt (entry k : Nat) : RoadUser :=
  let cy : Q := Q.add (cm 1250) (Q.mul (cm 50) (Q.ofInt (Int.ofNat entry - Int.ofNat k)))
  vehicle 1 (m (-2), cy) Build.south (Q.zero, mps (-10000000)) (mps 10000000) (deg 0)

def approachSteps : Nat := 28

/-- y: straight north at 10 m/s up to step 28 (at (2, -5)), then, at step 28 + j, at
    (2, -5) + j · step with the heading, velocity, speed and yaw rate given. -/
def yAt (step vel : Vec) (speed : Q) (heading : Nat → Vec) (yaw : Nat → Q) (k : Nat) : RoadUser :=
  if k ≤ approachSteps then
    vehicle 2 (m 2, Q.add (m (-19)) (Q.mul (cm 50) (Q.ofInt (Int.ofNat k)))) Build.north
      (Q.zero, mps 10000000) (mps 10000000) (deg 0)
  else
    let j := k - approachSteps
    vehicle 2 (Q.add (m 2) (Q.mul step.1 (Q.ofInt (Int.ofNat j))), Q.add (m (-5)) (Q.mul step.2 (Q.ofInt (Int.ofNat j))))
      (heading j) vel speed (yaw j)

/-- The forbid turn: towards (-2, -1) in 100 steps, heading rotating left at 8 deg/s (40° in 5 s,
    short of the turn angle, so the turn is read through the yaw rate). -/
def yForbidKin (k : Nat) : RoadUser :=
  yAt (cm (-4), cm 4) (mps (-800000), mps 800000) (mps 1131371)
    (fun j => (num (-(Int.ofNat j)), num 120)) (fun _ => deg 8) k

/-- The permit turn: towards (-7, -1) in 100 steps, heading rotating left at 18 deg/s to west. -/
def yPermitKin (k : Nat) : RoadUser :=
  yAt (cm (-9), cm 4) (mps (-1800000), mps 800000) (mps 1969772)
    (fun j => (num (-(Int.ofNat j)), num (100 - Int.ofNat j))) (fun _ => deg 18) k

/-- branch_4's turn: as forbid's path, but 18 deg/s for 60 steps (54°, beyond the turn angle),
    then no yaw: at x's entry the turn is read through the heading change since entering i. -/
def yTurnedKin (k : Nat) : RoadUser :=
  yAt (cm (-4), cm 4) (mps (-800000), mps 800000) (mps 1131371)
    (fun j => if j ≤ 60 then (num (-(Int.ofNat j)), num (100 - Int.ofNat j)) else (num (-60), num 40))
    (fun j => if j ≤ 60 then deg 18 else deg 0) k

/-- idle's y: on through i straight north at 2 m/s, no yaw. -/
def yStraightKin (k : Nat) : RoadUser :=
  yAt (cm 0, cm 10) (Q.zero, mps 2000000) (mps 2000000) (fun _ => Build.north) (fun _ => deg 0) k

/-- The left indicator while y is on c1 only (steps 0–12), off from its entry into i. -/
def indicatorOnApproach (u : RoadUser) (k : Nat) : RoadUser :=
  signalling u (if k ≤ 12 then .left else .off) .noSignal

def sceneOf (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users theMap []

/-- `forbid` (violated): Uncontrolled intersection i. y entered i from its approach lane c1 with its left indicator on, began its left turn when no opposite vehicle was within i or within its speed times p.left_turn_critical_gap of i, and is turning across i; NRS_484B_413_2 is complied with for y. x, on the opposite approach lane c2, enters i while its predicted closest approach to y within p.conflict_horizon is below p.conflict_clearance. -/
def forbidTrace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, indicatorOnApproach (yForbidKin k) k]

/-- `permit` (compliant): As in forbid, but x enters i after y has completed most of its turn and moves away; no predicted conflict at x's entry. -/
def permitTrace : Trace :=
  Build.trace 130 0 dt fun k t =>
    sceneOf t [xAt 128 k, indicatorOnApproach (yPermitKin k) k]

/-- `idle` (not_applicable): x enters i from c2 while y, from the opposite approach, goes straight through i without yawing left and without having turned left: no vehicle is making a left turn. -/
def idleTrace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, indicatorOnApproach (yStraightKin k) k]

/-- `blind` (unknown): As in forbid, but the approach lanes carry no recorded direction, so whether x approaches from the direction opposite y's cannot be decided while the conflict holds. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As in forbid, but when y began its left turn x was already closer to i along c2 than its speed times p.left_turn_critical_gap and in a predicted conflict with y: y had not yielded, so x owes it no yield; differs from forbid only in whether y yielded.
    (x's front is 10 m from i at the onset, against 41 m, closest approach about 2.6 s ahead at
    about 1.9 m; it enters i at step 49.) -/
def branch_1Trace : Trace :=
  Build.trace 52 0 dt fun k t =>
    sceneOf t [xAt 49 k, indicatorOnApproach (yForbidKin k) k]

/-- `branch_2` (not_applicable): As in forbid, but y showed neither a left turn indicator nor a left hand signal while on c1 or in i: y did not give a signal; differs from forbid only in the signal. -/
def branch_2Trace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, signalling (yForbidKin k) .off .noSignal]

/-- `branch_3` (not_applicable): x enters the uncontrolled intersection alone: no turning vehicle, a decided verdict with no other party. -/
def branch_3Trace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k]

/-- `branch_4` (violated): as forbid, but y has turned 54° since entering i and no longer yaws
    when x enters: the vehicle making the left turn read through the turn made since entering i. -/
def branch_4Trace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, indicatorOnApproach (yTurnedKin k) k]

/-- z (track 3): southbound from c2 into i at 5 m/s along x = -2, overlapping c2 and i at step 0
    and within i alone at y's onset, in a predicted conflict with y then (about 1.7 s ahead at
    about 2.6 m). -/
def zAt (k : Nat) : RoadUser :=
  vehicle 3 (m (-2), Q.sub (m 12) (Q.mul (cm 25) (Q.ofInt (Int.ofNat k)))) Build.south
    (Q.zero, mps (-5000000)) (mps 5000000) (deg 0)

/-- `branch_5` (not_applicable): as forbid, but when y began its turn another vehicle z from the
    opposite approach was within i in a predicted conflict with it: y had not yielded. -/
def branch_5Trace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, indicatorOnApproach (yForbidKin k) k, zAt k]

/-- `branch_6` (violated): as forbid, but y never shows its indicator and gives a left hand signal
    once it is in i alone (from step 24): the signal given within i. -/
def branch_6Trace : Trace :=
  Build.trace 131 0 dt fun k t =>
    sceneOf t [xAt 128 k, signalling (yForbidKin k) .off (if k ≥ 24 then .left else .noSignal)]

/-! Near-miss witnesses (branch_7 … branch_12), all violated: x as in forbid but entering at step
    125; y (`y7At`) north at 20 m/s to (2, 5), then turning (8 deg/s) while moving west at 0.6 m/s,
    its onset at step 25 where it still moves (-0.6, 3) m/s (it brakes then). At the onset one
    other road user z (track 3), north of y, fails exactly one condition of being owed the yield,
    so y has yielded and x, entering into conflict with y, violates the duty. -/

/-- A carrier north of i, east of c2: x ∈ [0, 10], y ∈ [10, 40]. -/
def northCarrier (id : RegionId) (dir : Vec) (enters : Option RegionId) (entersNone : Bool) : Structure :=
  Build.lane id [(m 0, m 10), (m 10, m 10), (m 10, m 40), (m 0, m 40)] dir (enters := enters) (entersNone := entersNone)
/-- c6: southbound, an approach to i. -/
def laneC6 : Structure := northCarrier 13 Build.south (some 10) false
/-- c4: southbound, recorded to enter no intersection. -/
def laneC4 : Structure := northCarrier 14 Build.south none true
/-- c5: an approach to i designated south-east, not opposite c1 (dot -0.71 against -0.866). -/
def laneC5 : Structure := northCarrier 15 (num 1, num (-1)) (some 10) false

def y7At (onsetVel : Vec) (onsetSpeed : Q) (k : Nat) : RoadUser :=
  let u :=
    if k ≤ 24 then
      vehicle 2 (m 2, Q.add (m (-19)) (Q.ofInt (Int.ofNat k))) Build.north (Q.zero, mps 20000000) (mps 20000000) (deg 0)
    else
      let j := k - 24
      vehicle 2 (Q.sub (m 2) (Q.mul (cm 3) (Q.ofInt (Int.ofNat j))), m 5) (num (-(Int.ofNat j)), num 120)
        (if j == 1 then onsetVel else (mps (-600000), Q.zero)) (if j == 1 then onsetSpeed else mps 600000) (deg 8)
  signalling u .left .noSignal

def y7 : Nat → RoadUser := y7At (mps (-600000), mps 3000000) (mps 3059412)

/-- A road user at rest, heading south. -/
def standing (classes : List RoadUserClass) (pos : Vec) : RoadUser :=
  Build.withKin (Build.user 3 classes pos Build.south Q.zero body) fun k =>
    { k with velocity := some (Q.zero, Q.zero), yawRate := some (deg 0) }

def nearMiss (extra : Structure) (y : Nat → RoadUser) (z : RoadUser) : Trace :=
  Build.trace 128 0 dt fun k t =>
    Build.scene t (some 1) [xAt 125 k, y k, z] (theMap ++ [extra]) []

/-- `branch_7` (violated): z at rest on c6 just short of i (gap 1 m), in conflict with y: at rest
    it is no immediate hazard (its gap is not below its speed times the critical gap) and not
    within i. -/
def branch_7Trace : Trace := nearMiss laneC6 y7 (standing [.motorVehicle] (m 2, cm 1350))

/-- `branch_8` (violated): z a bicycle, within i from c6 and in conflict with y: no vehicle. -/
def branch_8Trace : Trace := nearMiss laneC6 y7 (standing [.bicycle] (m 2, m 11))

/-- `branch_9` (violated): z within i from c4, which enters no intersection, never on c2, in
    conflict with y: it approaches through no approach of i. -/
def branch_9Trace : Trace := nearMiss laneC4 y7 (standing [.motorVehicle] (m 2, m 11))

/-- `branch_10` (violated): z within i from c5, an approach of i not opposite c1, never on c2,
    in conflict with y: it does not approach from the opposite direction. -/
def branch_10Trace : Trace := nearMiss laneC5 y7 (standing [.motorVehicle] (m 2, m 11))

/-- `branch_11` (violated): z within i from c6, but y moves slower at its onset ((-0.3, 1.5) m/s):
    their closest approach is about 3.8 s ahead, beyond the horizon. -/
def branch_11Trace : Trace :=
  nearMiss laneC6 (y7At (mps (-300000), mps 1500000) (mps 1529706)) (standing [.motorVehicle] (m 2, m 11))

/-- `branch_12` (violated): z within i from c6 at (8, 11): the closest approach is within the
    horizon (about 1.5 s) but at about 7.1 m. -/
def branch_12Trace : Trace := nearMiss laneC6 y7 (standing [.motorVehicle] (m 8, m 11))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated ]

end TrafficSpecWitness.NRS_484B_253_o2
