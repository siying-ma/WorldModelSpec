/-
  Witnesses for NRS_484B_603_1_o1.

  Geometry (all figures are the witnesses' own): a highway region 100, x from −300 m to 500 m,
  y from −20 m to 20 m, heading east; one eastbound lane 101 along y = 0 (5 m wide, entering no
  intersection, unless a witness states otherwise). s is track 1, a motor vehicle 4.5 m long and
  1.8 m wide, starting at the origin heading east; every trace is three observations 100 ms apart,
  the bodies advancing at their speeds. Unless a witness says otherwise: dry road, daylight, no
  precipitation, visibility 1000 m, highway sight distance 1000 m, curvature 0.

  Stopping distances under the run's reading (T = 1.5 s; a = 4.5 / 3.4 / 1.5 m/s²):
  at 25 m/s 106.9 m dry, 129.4 m wet, 245.8 m icy; at 20 m/s 74.4 m dry; at 15 m/s 47.5 m dry.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_603_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_603_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Daylight, dry, no precipitation, visibility 1000 m. -/
def clearEnv : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false,
    iceOrSnow := some false, visibility := some (m 1000) }

/-- The highway region with a recorded sight distance (m). -/
def highway (sight : Int) : Structure :=
  { Build.rect 100 .highway (m (-300)) (m (-20)) (m 500) (m 20) with sightDistance := some (m sight) }

/-- The eastbound lane along y = 0, `widthCm` wide, from x0 to x1 (m), entering `enters` or none. -/
def laneOf (widthCm : Int) (x0 x1 : Int) (enters : Option RegionId := none) : Structure :=
  let h := widthCm / 2
  let l := Build.lane 101 [(m x0, cm (-h)), (m x1, cm (-h)), (m x1, cm h), (m x0, cm h)] Build.east
    (enters := enters) (entersNone := enters.isNone)
  { l with lane := l.lane.map fun li => { li with width := some (cm widthCm) } }

def wideLane : Structure := laneOf 500 (-300) 500

/-- A body at x0 (cm) + its speed × elapsed time, at y (cm), observation k (100 ms apart). -/
def along (x0 : Int) (v : Int) (k : Nat) : Q := cm (x0 + v * 10 * k)

/-- s at observation k, at speed v (m/s), on a road of curvature `curv` (1/m). -/
def subj (v : Int) (curv : Q) (k : Nat) : RoadUser :=
  { Build.user 1 [.motorVehicle] (along 0 v k, Q.zero) Build.east (Units.metresPerSecond v)
      (cm 225, cm 90, cm 75) with roadCurvature := some curv }

/-- s centred at x (cm) at observation 0. -/
def subjAt (x0 : Int) (v : Int) (curv : Q) (k : Nat) : RoadUser :=
  { Build.user 1 [.motorVehicle] (along x0 v k, Q.zero) Build.east (Units.metresPerSecond v)
      (cm 225, cm 90, cm 75) with roadCurvature := some curv }

def mkTrace (users : Nat → List RoadUser) (structures : List Structure) (env : Env) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) (users k) structures [] (env := env)

def sharpCurve : Q := Units.ratio 1 50      -- 0.02 per metre
def gentleCurve : Q := Units.ratio 1 500    -- 0.002 per metre

/-- `forbid` (violated): s travels at 25 m/s on a dry curve of curvature 0.02 per metre in daylight with good visibility and nothing ahead: v squared times the curvature far exceeds the curve lateral acceleration bound. -/
def forbidTrace : Trace :=
  mkTrace (fun k => [subj 25 sharpCurve k]) [highway 1000, wideLane] clearEnv

/-- `permit` (compliant): s travels around the same curve at 8 m/s, within every bound. -/
def permitTrace : Trace :=
  mkTrace (fun k => [subj 8 sharpCurve k]) [highway 1000, wideLane] clearEnv

/-- `idle` (not_applicable): s travels at 15 m/s on a straight, dry, wide-laned highway in daylight with good visibility, away from any intersection, crest or other road user. -/
def idleTrace : Trace :=
  mkTrace (fun k => [subj 15 Q.zero k]) [highway 1000, wideLane] clearEnv

/-- `blind` (unknown): s travels at 25 m/s on a curve whose curvature the source does not record, on an otherwise straight-looking dry wide road in daylight with nothing else around. -/
def blindTrace : Trace :=
  mkTrace (fun k => [subj 25 sharpCurve k]) [highway 1000, wideLane] clearEnv

/-- A pedestrian standing at x (cm) on the lane, facing west. -/
def pedestrianAt (x : Int) : RoadUser :=
  Build.user 2 [.pedestrian] (cm x, Q.zero) Build.west Q.zero (cm 25, cm 25, cm 85)

/-- `branch_1` (violated): s travels at 20 m/s on a straight dry road toward a pedestrian standing in its path ahead 20 m away: its stopping distance exceeds the gap. -/
def branch_1Trace : Trace :=
  mkTrace (fun k => [subj 20 Q.zero k, pedestrianAt 2250]) [highway 1000, wideLane] clearEnv

/-- `branch_2` (violated): s crosses an intersection at 25 m/s where the recorded sight distance is
    80 m: its stopping distance exceeds it. -/
def branch_2Trace : Trace :=
  mkTrace (fun k => [subjAt 1000 25 Q.zero k])
    [highway 80, Build.rect 102 .intersection (m 0) (m (-20)) (m 20) (m 20)] clearEnv

/-- `branch_3` (violated): s approaches, at 25 m/s in a lane entering an intersection 150 m ahead,
    where the recorded sight distance is 80 m. -/
def branch_3Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k])
    [highway 80, laneOf 500 (-300) 150 (some 102),
     Build.rect 102 .intersection (m 150) (m (-20)) (m 170) (m 20)] clearEnv

/-- `branch_4` (violated): s approaches a hill crest about 98 m ahead at 25 m/s where the recorded
    sight distance is 80 m. -/
def branch_4Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k])
    [highway 80, wideLane, Build.rect 103 .crest (m 100) (m (-20)) (m 110) (m 20)] clearEnv

/-- `branch_5` (violated): s travels at 25 m/s in a 2.6 m lane: 0.4 m each side, below the 0.5 m
    lane-keeping deviation at that speed. -/
def branch_5Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 1000, laneOf 260 (-300) 500] clearEnv

/-- `branch_6` (compliant): a motor vehicle converges from the right at 15 m/s, not in s's path
    ahead; both would meet in 2 s; s, at 15 m/s on a straight wide road, keeps every bound. -/
def branch_6Trace : Trace :=
  mkTrace (fun k =>
      [subj 15 Q.zero k,
       Build.user 2 [.motorVehicle] (m 30, along (-3000) 15 k) Build.north (Units.metresPerSecond 15)
         (cm 225, cm 90, cm 75)])
    [highway 1000, wideLane] clearEnv

/-- `branch_7` (violated): s follows a motor vehicle 15 m ahead in its path at 20 m/s (the lead
    pulling away at 22 m/s, so no closest approach): its stopping distance exceeds the gap. -/
def branch_7Trace : Trace :=
  mkTrace (fun k =>
      [subj 20 Q.zero k,
       Build.user 2 [.motorVehicle] (along 1950 22 k, Q.zero) Build.east (Units.metresPerSecond 22)
         (cm 225, cm 90, cm 75)])
    [highway 1000, wideLane] clearEnv

/-- `branch_8` (violated): rain falls on a road not yet wet; s at 25 m/s where the recorded sight
    distance is 120 m: the wet-surface stopping distance (129 m) exceeds it. -/
def branch_8Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 120, wideLane]
    { clearEnv with precipitation := some true }

/-- `branch_9` (violated): a wet road without rain; s at 25 m/s where the sight distance is 120 m. -/
def branch_9Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 120, wideLane]
    { clearEnv with wetRoad := some true }

/-- `branch_10` (violated): an icy road; s at 25 m/s where the sight distance is 200 m: the icy
    stopping distance (246 m) exceeds it. -/
def branch_10Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 200, wideLane]
    { clearEnv with iceOrSnow := some true }

/-- `branch_11` (violated): darkness; s at 25 m/s: its stopping distance (107 m) exceeds the
    low-beam reach. -/
def branch_11Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 1000, wideLane]
    { clearEnv with darkness := some true }

/-- `branch_12` (violated): fog with 80 m visibility; s at 25 m/s (stopping distance 107 m). -/
def branch_12Trace : Trace :=
  mkTrace (fun k => [subj 25 Q.zero k]) [highway 1000, wideLane]
    { clearEnv with visibility := some (m 80) }

/-- A tracked object of no road-user class (a fallen box), standing at x (cm) on the lane. -/
def objectAt (x : Int) : RoadUser :=
  Build.user 2 [] (cm x, Q.zero) Build.west Q.zero (cm 25, cm 25, cm 25)

/-- `branch_13` (not_applicable): s at 20 m/s on a straight road with only an object of no
    road-user class 20 m ahead: no pedestrian or traffic member, no other circumstance. -/
def branch_13Trace : Trace :=
  mkTrace (fun k => [subj 20 Q.zero k, objectAt 2250]) [highway 1000, wideLane] clearEnv

/-- `branch_14` (compliant): the same object ahead, s at 20 m/s on a gentle curve (0.002 per metre)
    within the curve bound: the object is no pedestrian or traffic member, so sets no gap bound. -/
def branch_14Trace : Trace :=
  mkTrace (fun k => [subj 20 gentleCurve k, objectAt 2250]) [highway 1000, wideLane] clearEnv

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_603_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.curvature"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .compliant ]

end TrafficSpecWitness.NRS_484B_603_1_o1
