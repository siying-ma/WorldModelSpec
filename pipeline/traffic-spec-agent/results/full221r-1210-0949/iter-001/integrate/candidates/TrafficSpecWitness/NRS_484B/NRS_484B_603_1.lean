/-
  Witnesses for NRS_484B_603_1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a highway region 100, x ∈ [-300, 300] m, y ∈ [-20, 20] m;
  - an eastbound lane 101, x ∈ [-300, 0] m, y ∈ [0, w] m, its width w recorded (7 m, or 2.8 m in
    the narrow branch); it enters intersection 102 where one is built, and otherwise records that it
    enters none;
  - an intersection 102, x ∈ [0, 20] m, y ∈ [-20, 20] m, where the scene has one;
  - a crest 103, x ∈ [40, 60] m, its reference point (50, 0), in the crest branch;
  - every structure carries a sight distance: 25 m in forbid/permit/blind (the stopped car and the
    approach limit it), 300 m where NRS_484B_600_1a must be complied with (idle, branch_1), and
    10 m in the violated branches, where 600_1a is broken by stopping distance against sight
    distance at 15 m/s.
  - s (track 1) is a car 4.5 m × 1.8 m centred on y = 3.5 m heading east; its road curvature is
    observed (zero but in the curve branch), its path length and longitudinal acceleration are set.
  - track 2 is a stopped car in the lane ahead; track 3 a standing pedestrian.
  Environment: clear (dry, daylight, no precipitation, 1000 m visibility) unless stated.
  forbid/permit/blind/idle/branch_1 run three observations 1 s apart; the other branches one.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_603_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_603_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The subject car: x, speed, path length, longitudinal acceleration, road curvature. -/
def subj (x v path accel curv : Q) : RoadUser :=
  { Build.withKin (Build.user 1 [.motorVehicle] (x, cm 350) Build.east v carExtent (some path))
      (fun k => { k with accelLongitudinal := some accel }) with roadCurvature := some curv }

def stoppedCar (x : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, cm 350) Build.east (Units.metresPerSecond 0) carExtent (some (m 0))

def pedestrian (x y : Q) : RoadUser :=
  Build.user 3 [.pedestrian] (x, y) Build.north (Units.metresPerSecond 0) pedExtent (some (m 0))

def highway (sight : Q) : Structure :=
  { Build.rect 100 .highway (m (-300)) (m (-20)) (m 300) (m 20) with sightDistance := some sight }

def lane (w : Q) (enters : Option RegionId) (sight : Q) : Structure :=
  let l := Build.lane 101 [(m (-300), m 0), (m 0, m 0), (m 0, w), (m (-300), w)] Build.east
    (enters := enters) (entersNone := true)
  { l with lane := l.lane.map (fun li => { li with width := some w }), sightDistance := some sight }

def intersection (sight : Q) : Structure :=
  { Build.rect 102 .intersection (m 0) (m (-20)) (m 20) (m 20) with sightDistance := some sight }

def crest : Structure :=
  { Build.rect 103 .crest (m 40) (m (-20)) (m 60) (m 20) with position := some (m 50, m 0) }

def clear : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false
    iceOrSnow := some false, visibility := some (m 1000) }

def sc (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device := []) (env : Env := clear) : Scene :=
  Build.scene t (some 1) users structures devices (env := env)

def zeroAcc : Q := Units.metresPerSecondSq 0
def straight : Q := Units.perMetre 0

/-- `forbid` (violated): A car approaches an intersection on a lane entering it, on a wet road, with a stopped car ahead in its path closer than it could stop at its speed (NRS_484B_600_1a violated), and it does not slow down. -/
def forbidScene (k : Nat) (t : Timestamp) : Scene :=
  sc t
    [ subj (m (-80 + 20 * (k : Int))) (Units.metresPerSecond 20) (m (20 * (k : Int))) zeroAcc straight
    , stoppedCar (m (-10)) ]
    [ highway (m 25), lane (m 7) (some 102) (m 25), intersection (m 25) ]
    (env := { clear with wetRoad := some true })

def forbidTrace : Trace := Build.trace 3 0 (Units.seconds 1) forbidScene

/-- `permit` (compliant): As forbid, but the car brakes firmly, decreasing its speed. -/
def permitState : Nat → Int × Int × Int
  | 0 => (-80, 20, 0)
  | 1 => (-62, 16, 18)
  | _ => (-48, 12, 32)

def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let (x, v, p) := permitState k
    sc t
      [ subj (m x) (Units.metresPerSecond v) (m p) (Units.metresPerSecondSq (-4)) straight
      , stoppedCar (m (-10)) ]
      [ highway (m 25), lane (m 7) (some 102) (m 25), intersection (m 25) ]
      (env := { clear with wetRoad := some true })

/-- `idle` (not_applicable): A car drives on a straight, dry, wide road in daylight with good visibility, no intersection, curve or crest near and no other road user. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t
      [ subj (m (-150 + 15 * (k : Int))) (Units.metresPerSecond 15) (m (15 * (k : Int))) zeroAcc straight ]
      [ highway (m 300), lane (m 7) none (m 300) ]

/-- `blind` (unknown): As forbid, but the car's longitudinal acceleration is not observed. -/
def blindTrace : Trace := Build.trace 3 0 (Units.seconds 1) forbidScene

/-- `branch_1` (compliant): A car alone approaches an intersection at a moderate speed that complies with NRS_484B_600_1a and does not slow: decided with s alone. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t
      [ subj (m (-60 + 5 * (k : Int))) (Units.metresPerSecond 5) (m (5 * (k : Int))) zeroAcc straight ]
      [ highway (m 300), lane (m 7) (some 102) (m 300), intersection (m 300) ]

/-- One observation of s at 15 m/s, not slowing, sight distance 10 m on every structure (so
    NRS_484B_600_1a is violated), in exactly one of the listed situations. -/
def single (users : List RoadUser) (structures : List Structure) (devices : List Device := [])
    (env : Env := clear) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _ t => sc t users structures devices env

def v15 : Q := Units.metresPerSecond 15
def sAt (x : Int) : RoadUser := subj (m x) v15 (m 0) zeroAcc straight
def plainRoad : List Structure := [ highway (m 10), lane (m 7) none (m 10) ]

/-- `branch_2` (violated): s inside the intersection (crossing it), not on any lane, not slowing. -/
def branch_2Trace : Trace :=
  single [ sAt 10 ] [ highway (m 10), lane (m 7) (some 102) (m 10), intersection (m 10) ]

/-- `branch_3` (violated): s on a curve (curvature 0.02 1/m), nothing else listed, not slowing. -/
def branch_3Trace : Trace :=
  single [ subj (m (-100)) v15 (m 0) zeroAcc (Units.ratio 1 50) ] plainRoad

/-- `branch_4` (violated): s heads toward a crest about 88 m ahead, not slowing. -/
def branch_4Trace : Trace :=
  single [ sAt (-50) ] (plainRoad ++ [crest])

/-- `branch_5` (violated): s in a 2.8 m lane, not slowing. -/
def branch_5Trace : Trace :=
  single [ sAt (-100) ] [ highway (m 10), lane (cm 280) none (m 10) ]

/-- `branch_6` (violated): a narrow_highway zone sign governs s's (7 m) lane, not slowing. -/
def branch_6Trace : Trace :=
  single [ sAt (-100) ] plainRoad [ Build.zoneSign 200 [101] .narrowHighway false (some {}) ]

/-- `branch_7` (violated): a pedestrian stands 2.6 m beside s's body (centres 3.8 m apart, no
    conflict), not slowing. -/
def branch_7Trace : Trace :=
  single [ sAt (-100), pedestrian (m (-100)) (cm 730) ] plainRoad

/-- `branch_8` (violated): a pedestrian stands 30 m ahead, 2.75 m off s's centreline: closest
    approach 2.75 m in 2 s (below the pedestrian clearance, above the vehicle one), not slowing. -/
def branch_8Trace : Trace :=
  single [ sAt (-100), pedestrian (m (-70)) (cm 625) ] plainRoad

/-- `branch_9` (violated): a stopped car 30 m ahead in s's lane, closest approach 0 m in 2 s, not
    slowing. -/
def branch_9Trace : Trace :=
  single [ sAt (-100), stoppedCar (m (-70)) ] plainRoad

/-- `branch_10` (violated): rain falling, nothing else listed, not slowing. -/
def branch_10Trace : Trace :=
  single [ sAt (-100) ] plainRoad (env := { clear with precipitation := some true })

/-- `branch_11` (violated): wet road, nothing else listed, not slowing. -/
def branch_11Trace : Trace :=
  single [ sAt (-100) ] plainRoad (env := { clear with wetRoad := some true })

/-- `branch_12` (violated): icy road, nothing else listed, not slowing. -/
def branch_12Trace : Trace :=
  single [ sAt (-100) ] plainRoad (env := { clear with iceOrSnow := some true })

/-- `branch_13` (violated): darkness, nothing else listed, not slowing. -/
def branch_13Trace : Trace :=
  single [ sAt (-100) ] plainRoad (env := { clear with darkness := some true })

/-- `branch_14` (violated): fog, visibility 40 m, nothing else listed, not slowing. -/
def branch_14Trace : Trace :=
  single [ sAt (-100) ] plainRoad (env := { clear with visibility := some (m 40) })

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_603_1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.NRS_484B_603_1
