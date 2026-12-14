/-
  Witnesses for NRS_484B_250_1.

  Geometry (metres, +x east, +y north). Intersection x (region 10) is the square [-5,5]², lying on
  highways 20 (south leg, N–S), 21 (E–W) and 22 (north leg, a street of another name). Approach
  lanes, each recorded as entering x:
    - lane 11, northbound, x ∈ [0,5], y ∈ [-60,-5], on highway 20 — s's lane;
    - lane 12, eastbound, x ∈ [-60,-5], y ∈ [-5,0], on highway 21 — the cross street;
    - lane 13, southbound, x ∈ [-5,0], y ∈ [5,60], on highway 22 — the opposite approach.
  Bodies are 4 m × 2 m (half-extents 2, 1, 1). Scenes every 50 ms (the heading-change step).
  s (track 1) drives north at x = 2.5 at 5 m/s from y = -12.1: its front reaches y = -4.85 and it
  enters x at k = 21 (forbid). The other road user (track 2):
    - cross: eastbound at y = -2.5, 10 m/s from x = -9: enters x at k = 4 (touching both lane 12
      and x), and is still in x through k = 23;
    - opposed: southbound at x = -2.5, 10 m/s from y = 9: enters x at k = 4, in x through k = 23;
    - ahead: northbound on lane 11 ahead of s, 10 m/s from y = -8: enters x at k = 2.
  Lane directions north·east = 0 (not opposed), north·south = -1 < -0.9 (opposed).
  Heading change of the opposed vehicle since its entry at k = 4: yaw 90 deg/s gives 76.5 deg at
  k = 21 (≥ 45, a left turn), yaw 0 gives 0 (no turn).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 50

def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(cm x0, cm y0), (cm x1, cm y0), (cm x1, cm y1), (cm x0, cm y1)]

def inter : Structure :=
  { Build.rect 10 .intersection (m (-5)) (m (-5)) (m 5) (m 5) with ways := some [20, 21, 22] }
def laneS : Structure :=
  { Build.lane 11 (box 0 (-6000) 500 (-500)) Build.north (enters := some 10) with ways := some [20] }
def laneV : Structure :=
  { Build.lane 12 (box (-6000) (-500) (-500) 0) Build.east (enters := some 10) with ways := some [21] }
def laneO : Structure :=
  { Build.lane 13 (box (-500) 500 0 6000) Build.south (enters := some 10) with ways := some [22] }
def hwy1 : Structure := Build.rect 20 .highway (m (-5)) (m (-60)) (m 5) (m 5)
def hwy2 : Structure := Build.rect 21 .highway (m (-60)) (m (-5)) (m 60) (m 5)
def hwy3 : Structure := Build.rect 22 .highway (m (-5)) (m 5) (m 5) (m 60)
/-- A pavement stop line across lane 11 at x's edge, y ∈ [-5.3, -5]. -/
def stopLine : Structure :=
  { Build.rect 14 .stopLine (m 0) (cm (-530)) (m 5) (m (-5)) with
      entranceOf := [11], entranceObserved := true, markedBy := some .pavement }

def structs : List Structure := [inter, laneS, laneV, laneO, hwy1, hwy2, hwy3]

def half : Q × Q × Q := (m 2, m 1, m 1)

def car (id : TrackId) (cls : List RoadUserClass) (pos heading : Vec) (speed yaw : Q) : RoadUser :=
  Build.withKin (Build.user id cls pos heading speed half) fun k => { k with yawRate := some yaw }

/-- s at y (cm), northbound on lane 11. -/
def subj (y : Int) (speed : Q := Units.metresPerSecond 5) : RoadUser :=
  car 1 [.motorVehicle] (cm 250, cm y) Build.north speed Q.zero

/-- s in the forbid timing: enters x at k = 21. -/
def sY (k : Nat) : Int := -1210 + 25 * (k : Int)

/-- The cross-street vehicle, eastbound on lane 12 then in x. -/
def crossV (k : Nat) (cls : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  car 2 cls (cm (-900 + 50 * (k : Int)), cm (-250)) Build.east (Units.metresPerSecond 10) Q.zero

/-- The opposed vehicle, southbound on lane 13 then in x, with its yaw rate and signals. -/
def opposedV (k : Nat) (yaw : Q) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  Build.withSignals
    (car 2 [.motorVehicle] (cm (-250), cm (900 - 50 * (k : Int))) Build.south (Units.metresPerSecond 10) yaw)
    fun g => { g with turnIndicator := some ind, handSignal := some hand }

def leftIntent (b : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.left_turn", b)] }]

def sceneAt (t : Timestamp) (users : List RoadUser) (devices : List Device)
    (intents : List DeclaredIntent := []) (extra : List Structure := []) : Scene :=
  Build.scene t (some 1) users (structs ++ extra) devices (intents := intents)

/-- The uncovered, dark, inoperative head governing lane 11. -/
def darkHead : Device :=
  { Build.signal 30 [11] [.dark] with uncovered := some true, inoperative := some true }

/-- `forbid` (violated): An intersection x with no signal, stop or yield device; v entered x from the cross street and is crossing; s, on its approach lane, enters x while v is still in it. -/
def forbidTrace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k), crossV k] []

/-- `permit` (compliant): Same intersection; s waits on its lane until v has left x, then enters.
    v at 15 m/s from x = -8 leaves x at k = 21; s, 1 m further back, enters x at k = 25. -/
def permitTrace : Trace :=
  Build.trace 28 0 dt fun k t =>
    sceneAt t
      [ subj (-1310 + 25 * (k : Int))
      , car 2 [.motorVehicle] (cm (-800 + 75 * (k : Int)), cm (-250)) Build.east
          (Units.metresPerSecond 15) Q.zero ]
      []

/-- `idle` (not_applicable): A stop sign governs s's approach lane into x. -/
def idleTrace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k), crossV k] [Build.sign 30 .stopSign [11]]

/-- `blind` (unknown): As forbid, but the regions the scene's stop sign governs are not observed, so whether x is device-controlled is unknown. -/
def blindTrace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), crossV k]
      [{ Build.sign 30 .stopSign [] with governsObserved := false }]

/-- `branch_1` (compliant): Uncontrolled x, no other road user in the scene; s enters x. -/
def branch_1Trace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k)] []

/-- `branch_2` (compliant): v entered x from the opposite approach of the other road (opposed lane directions) showing a left turn indicator; s enters x while v is in it: the exception lifts the duty toward v. -/
def branch_2Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), opposedV k Q.zero .left .noSignal] [] (leftIntent false)

/-- sin(4.5° · j) in millionths, j = 0 … 20. -/
def sinTable : List Int :=
  [0, 78459, 156434, 233445, 309017, 382683, 453990, 522499, 587785, 649448, 707107,
   760406, 809017, 852640, 891007, 923880, 951057, 972370, 987688, 996917, 1000000]

/-- The turning vehicle's heading after j steps of 4.5° to the left from south:
    (sin θ, -cos θ). -/
def turnHeading (j : Nat) : Vec :=
  (Q.mk' (sinTable.getD j 0) 1000000, Q.mk' (- sinTable.getD (20 - j) 0) 1000000)

/-- Steps turned at scene k: none up to its entry at k = 4, one (4.5°, 90 deg/s held over the
    50 ms interval before the scene) per scene after it. -/
def turnSteps (k : Nat) : Nat := if k ≤ 4 then 0 else k - 4

/-- `branch_3` (compliant): as branch_2, v gives no signal but is turning left (heading change
    since its entry ≥ p.turn_heading_min: 76.5° when s enters at k = 21). -/
def branch_3Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t
      [ subj (sY k)
      , Build.withSignals
          (car 2 [.motorVehicle] (cm (-250), cm (900 - 50 * (k : Int))) (turnHeading (turnSteps k))
            (Units.metresPerSecond 10) (if k ≥ 5 then Units.degrees 90 else Q.zero))
          fun g => { g with turnIndicator := some .off, handSignal := some .noSignal } ]
      [] (leftIntent false)

/-- `branch_4` (violated): as branch_2, but v gives no signal and goes straight, and s declares no
    left turn: the exception does not hold. -/
def branch_4Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), opposedV k Q.zero .off .noSignal] [] (leftIntent false)

/-- `branch_5` (compliant): as branch_4, but s declares it intends a left turn at x. -/
def branch_5Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), opposedV k Q.zero .off .noSignal] [] (leftIntent true)

/-- `branch_6` (compliant): as branch_4, but v gives a left arm signal. -/
def branch_6Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), opposedV k Q.zero .off .left] [] (leftIntent false)

/-- `branch_7` (compliant): v entered x ahead of s from s's own lane (the same highway); s enters x
    while v is in it: no vehicle entered from a different highway. -/
def branch_7Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t
      [ subj (sY k)
      , car 2 [.motorVehicle] (cm 250, cm (-800 + 50 * (k : Int))) Build.north
          (Units.metresPerSecond 10) Q.zero ]
      []

/-- `branch_8` (not_applicable): as forbid, with a yield sign governing x itself. -/
def branch_8Trace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k), crossV k] [Build.sign 30 .yieldSign [10]]

/-- `branch_9` (violated): as forbid, with a covered signal head governing s's lane: no device
    controls x. -/
def branch_9Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), crossV k]
      [{ Build.signal 30 [11] [.dark] with uncovered := some false }]

/-- `branch_10` (compliant): as forbid, but the road user crossing x is a bicycle, no vehicle. -/
def branch_10Trace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k), crossV k [.bicycle]] []

/-- Roadway approach segments in place of lanes 11 and 12 (recorded as entering x), and two lanes
    recorded as entering no intersection, each touching one of the bodies: lane 15 along s's right
    side (x ∈ [3.5, 8.5]), lane 16 along the cross vehicle's left side (y ∈ [-1.5, 3.5]). -/
def roadS : Structure := { laneS with kind := .roadway }
def roadV : Structure := { laneV with kind := .roadway }
def lane15 : Structure :=
  { Build.lane 15 (box 350 (-6000) 850 (-500)) Build.north (entersNone := true) with ways := some [20] }
def lane16 : Structure :=
  { Build.lane 16 (box (-6000) (-150) (-500) 350) Build.east (entersNone := true) with ways := some [21] }

/-- `branch_11` (violated): as forbid, but s and v approach x on roadway segments recorded as
    entering x, each also touching a lane that enters no intersection: no lane either occupies
    enters x, so the roadway segments are their approach carriers. -/
def branch_11Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    Build.scene t (some 1) [subj (sY k), crossV k]
      [inter, roadS, roadV, laneO, hwy1, hwy2, hwy3, lane15, lane16] []

/-- A second intersection far to the north-east, and its own approach lane. -/
def inter2 : Structure := { Build.rect 17 .intersection (m 100) (m 100) (m 110) (m 110) with ways := some [] }
def lane18 : Structure :=
  { Build.lane 18 (box 10500 4000 11000 10000) Build.north (enters := some 17) with ways := some [] }

/-- `branch_12` (violated): as forbid, with a stop sign governing another intersection and that
    intersection's approach lane: nothing controls x. -/
def branch_12Trace : Trace :=
  Build.trace 24 0 dt fun k t =>
    sceneAt t [subj (sY k), crossV k] [Build.sign 30 .stopSign [17, 18]] [] [inter2, lane18]

/-- `no_effect_1_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s enters x: NRS_484B_250_4_o1 applies and this node does not. -/
def no_effect_1_targetTrace : Trace :=
  Build.trace 24 0 dt fun k t => sceneAt t [subj (sY k)] [darkHead]

/-- `no_effect_1_node` (compliant): Uncontrolled x; s enters it with x empty: this node applies, NRS_484B_250_4_o1 does not. -/
def no_effect_1_nodeTrace : Trace := branch_1Trace

/-- `no_effect_2_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s enters x: NRS_484B_250_4_o2 applies and this node does not. -/
def no_effect_2_targetTrace : Trace := no_effect_1_targetTrace

/-- `no_effect_2_node` (compliant): Uncontrolled x; s enters it with x empty: this node applies, NRS_484B_250_4_o2 does not. -/
def no_effect_2_nodeTrace : Trace := branch_1Trace

/-- s's path for no_effect_3_target: approaches, rests from k = 16 to 25 with its front 0.1 m
    short of the stop line (y = -5.4), then enters x at k = 27 and stays in it. -/
def haltY (k : Nat) : Int :=
  if k ≤ 16 then -1140 + 25 * (k : Int)
  else if k ≤ 25 then -740
  else -740 + 25 * ((k : Int) - 25)

def haltSpeed (k : Nat) : Q :=
  if 16 ≤ k ∧ k ≤ 25 then Q.zero else Units.metresPerSecond 5

/-- `no_effect_3_target` (not_applicable): The head governing s's lane into x is uncovered and dark; s halted at the stop line and is within x: NRS_484B_250_4_o3 applies and this node does not. -/
def no_effect_3_targetTrace : Trace :=
  Build.trace 32 0 dt fun k t =>
    sceneAt t [subj (haltY k) (haltSpeed k)] [darkHead] [] [stopLine]

/-- `no_effect_3_node` (compliant): Uncontrolled x; s enters it with x empty: this node applies, NRS_484B_250_4_o3 does not. -/
def no_effect_3_nodeTrace : Trace := branch_1Trace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_1"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "no_effect_3_target" no_effect_3_targetTrace .notApplicable
  , witness "no_effect_3_node" no_effect_3_nodeTrace .compliant ]

end TrafficSpecWitness.NRS_484B_250_1
