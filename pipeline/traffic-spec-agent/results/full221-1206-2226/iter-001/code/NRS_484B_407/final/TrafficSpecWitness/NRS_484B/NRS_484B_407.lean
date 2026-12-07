/-
  Witnesses for NRS_484B_407.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - One vehicle, track 1 (motor vehicle), body 4 m × 2 m, 5 m/s, observed every 1 s from t = 0.
    It drives east along y = 0 from `x0`. Where it turns, the turn begins after observation T:
    observations T+1 … T+9 carry a yaw rate of 20 deg/s (left), so the heading change over the
    20 s window reaches 140 deg at T+7 (recognition) and 180 deg at T+9; the heading reads east
    up to T+2, north T+3 … T+6 and west from T+7, the position advancing 5 m per observation along
    it: (X+5,0), (X+10,0), (X+10,5) … (X+10,20), (X+5,20), … with X = x0 + 5T.
    Outside the turn the yaw rate is 0, except where the vehicle follows a curve (3 deg/s).
  - The roadway is a rectangle x ∈ [-1000, 1000], y ∈ [-100, 100] (region 10) carrying the sight
    distance; a smaller roadway region (11) with its own sight distance stands for a stretch of
    shorter (or longer) sight. Curvature is the vehicle's `roadCurvature` (0.01 1/m on a curve).
  - Crests are rectangles: for `occasion_s4` y ∈ [165, 200], which s's body (top edge 1 m before
    the turn, 7, 12, 17, 22 m in its northward phase, 21 m after) comes within 150 m of only from
    T+5; for `occasion_s4_outside` x ∈ [-40, -20] across the road, passed long before the turn.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_407

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def curve : Q := Units.ratio 1 100
def straight : Q := Q.zero
def turnYaw : Q := Units.degrees 20
def followYaw : Q := Units.degrees 3
def step : Q := m 5

/-- Heading at observation `k`: east, then north and west through the turn after `T`. -/
def headingAt (turns : Bool) (T k : Nat) : Vec :=
  if !turns then Build.east
  else if k ≤ T + 2 then Build.east
  else if k ≤ T + 6 then Build.north
  else Build.west

/-- Position at observation `k`, advancing 5 m along the heading per observation. -/
def posAt (x0 : Q) (turns : Bool) (T : Nat) : Nat → Vec
  | 0 => (x0, Q.zero)
  | k + 1 =>
    let p := posAt x0 turns T k
    let h := headingAt turns T (k + 1)
    (Q.add p.1 (Q.mul h.1 step), Q.add p.2 (Q.mul h.2 step))

/-- Yaw rate at observation `k`: 20 deg/s through the turn, `pre k` before it, 0 after. -/
def yawAt (turns : Bool) (T : Nat) (pre : Nat → Q) (k : Nat) : Q :=
  if turns then
    if T + 1 ≤ k ∧ k ≤ T + 9 then turnYaw
    else if k ≤ T then pre k
    else Q.zero
  else pre k

def vehicle (x0 : Q) (turns : Bool) (T : Nat) (pre : Nat → Q) (curv : Nat → Q) (k : Nat) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] (posAt x0 turns T k) (headingAt turns T k)
    (Units.metresPerSecond 5) (m 2, m 1, m 1)
  let u := Build.withKin u fun kn => { kn with yawRate := some (yawAt turns T pre k) }
  { u with roadCurvature := some (curv k) }

def roadway (id : Nat) (sight : Q) : Structure :=
  { Build.rect id .roadway (m (-1000)) (m (-100)) (m 1000) (m 100) with sightDistance := some sight }

def mkTrace (n T : Nat) (x0 : Q) (turns : Bool) (pre : Nat → Q) (curv : Nat → Q)
    (structs : List Structure) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [vehicle x0 turns T pre curv k] structs []

def noYaw : Nat → Q := fun _ => Q.zero

/-- `forbid` (violated): s, a vehicle, turns through 180 deg within 15 s on a roadway whose curvature at s is 0.01 1/m and where st.sight_distance at s is 90 m (below 500 ft) throughout the turn. -/
def forbidTrace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun _ => curve) [roadway 10 (m 90)]

/-- `permit` (compliant): s drives along the same curve with st.sight_distance 90 m and kin.yaw_rate following the road only; no turn to the opposite direction is recognized. -/
def permitTrace : Trace :=
  mkTrace 30 25 Q.zero false (fun _ => followYaw) (fun _ => curve) [roadway 10 (m 90)]

/-- `idle` (not_applicable): s makes the same reversal on a straight roadway (curvature 0) far from any crest, st.sight_distance 400 m. -/
def idleTrace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun _ => straight)
    [roadway 10 (m 400), Build.rect 20 .crest (m (-1000)) (m 600) (m 1000) (m 650)]

/-- `blind` (unknown): s reverses direction on a curve (curvature 0.01 1/m) while st.sight_distance at s is not observed. -/
def blindTrace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun _ => curve) [roadway 10 (m 90)]

/-- `occasion_s3` (violated): st.sight_distance at s is 90 m throughout; the roadway curvature at s exceeds the resolution only during the second half of the turn, the turn having begun on a straight stretch. -/
def occasion_s3Trace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun k => if 30 ≤ k then curve else straight) [roadway 10 (m 90)]

/-- `occasion_s3_outside` (not_applicable): s travels through a curve, leaves it onto a straight stretch far from any crest, and only then makes the turn with st.sight_distance 90 m: the curve held only before the turn began. Curve (yaw following it) at observations 0 … 10, straight from 11, turn after 40; the witness speaks of the turn and after (41 …). -/
def occasion_s3_outsideTrace : Trace :=
  mkTrace 60 40 Q.zero true (fun k => if k ≤ 10 then followYaw else Q.zero)
    (fun k => if k ≤ 10 then curve else straight) [roadway 10 (m 90)]

/-- `occasion_s4` (violated): Straight roadway, st.sight_distance 90 m throughout; s's body comes within the crest reach only during the last part of the turn. -/
def occasion_s4Trace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun _ => straight)
    [roadway 10 (m 90), Build.rect 20 .crest (m (-500)) (m 165) (m 1000) (m 200)]

/-- `occasion_s4_outside` (not_applicable): s passes near a crest, moves beyond the crest reach on a straight stretch, then turns with st.sight_distance 90 m. Starts at x = -100, passes the crest at x ∈ [-40, -20], turns after observation 60 at x = 200. -/
def occasion_s4_outsideTrace : Trace :=
  mkTrace 75 60 (m (-100)) true noYaw (fun _ => straight)
    [roadway 10 (m 90), Build.rect 20 .crest (m (-40)) (m (-10)) (m (-20)) (m 10)]

/-- `occasion_s5` (violated): On a curve throughout the turn; st.sight_distance at s falls below 500 ft only during the middle part of the turn. The short-sight stretch (region 11) covers only the body's northward phase (T+3 … T+6). -/
def occasion_s5Trace : Trace :=
  mkTrace 40 25 Q.zero true noYaw (fun _ => curve)
    [roadway 10 (m 300),
     { Build.rect 11 .roadway (cm 13350) (m 2) (cm 13650) (m 23) with sightDistance := some (m 90) }]

/-- `occasion_s5_outside` (not_applicable): On a curve; st.sight_distance at s was below 500 ft before the turn began and is 300 m at every observation of the turn. Short-sight stretch (region 11) at x ∈ [-10, 50], left at observation 11; turn after 40; the witness speaks of the turn and after (41 …). -/
def occasion_s5_outsideTrace : Trace :=
  mkTrace 60 40 Q.zero true (fun k => if k ≤ 10 then followYaw else Q.zero) (fun _ => curve)
    [roadway 10 (m 300),
     { Build.rect 11 .roadway (m (-10)) (m (-10)) (m 50) (m 10) with sightDistance := some (m 90) }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_407"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 39000))
  , witness "permit" permitTrace .compliant (window := some (0, 29000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 39000))
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"] (window := some (0, 39000))
  , witness "occasion_s3" occasion_s3Trace .violated (window := some (0, 39000))
  , witness "occasion_s3_outside" occasion_s3_outsideTrace .notApplicable (window := some (41000, 59000))
  , witness "occasion_s4" occasion_s4Trace .violated (window := some (0, 39000))
  , witness "occasion_s4_outside" occasion_s4_outsideTrace .notApplicable (window := some (0, 74000))
  , witness "occasion_s5" occasion_s5Trace .violated (window := some (0, 39000))
  , witness "occasion_s5_outside" occasion_s5_outsideTrace .notApplicable (window := some (41000, 59000)) ]

end TrafficSpecWitness.NRS_484B_407
