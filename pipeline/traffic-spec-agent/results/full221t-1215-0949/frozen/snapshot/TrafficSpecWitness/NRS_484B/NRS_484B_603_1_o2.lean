/-
  Witnesses for NRS_484B_603_1_o2.

  Geometry: one highway region (id 100), an axis-aligned rectangle x ∈ [-100, 200] m,
  y ∈ [-30, 30] m (branch_4 uses a shorter one, x ∈ [-100, 20] m). The subject s (track 1) is a
  motor vehicle 4 m long and 2 m wide, its reference point at the origin, heading east. The other
  road user is track 2 (a pedestrian, 0.5 m × 0.5 m) or track 3 (a motor vehicle, 4 m × 2 m).
  Each trace holds three observations 100 ms apart; every body moves at its own constant velocity
  (the decelerating subject of branch_2 integrates its deceleration). The weather is observed dry
  (no precipitation, no wet road, no ice or snow) unless a branch says otherwise.

  Against the reading (t_r 1.5 s; a 4.5 / 3.4 / 1.5 m/s² dry / wet / ice; horizon 3 s; clearance
  2.5 m; response 1.5 m/s²; halt tolerance 0.1 m/s):
    forbid: 15 m/s, gap 10 m → stopping distance 47.5 m.
    permit: 3 m/s, gap 10 m → 5.5 m; the centres meet only after 3.9 s, beyond the horizon.
    blind: 15 m/s, gap 46 m (47.5 m would break it), no conflict within 3 s; gap and extents masked.
    env branches: 20 m/s (dry 74.4 m, wet 88.8 m, ice 163.3 m), gap 80 m or 120 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_603_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_603_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Seconds since the first observation at observation k (100 ms apart). -/
def secs (k : Nat) : Q := Units.milliseconds (100 * (k : Int))

/-- A coordinate moving at constant rate v from x0. -/
def moving (x0 v : Q) (k : Nat) : Q := Q.add x0 (Q.mul v (secs k))

def dryEnv : Env := { precipitation := some false, wetRoad := some false, iceOrSnow := some false }

def highway : Structure := Build.rect 100 .highway (m (-100)) (m (-30)) (m 200) (m 30)

/-- A motor vehicle heading east or north at constant speed with a stated longitudinal acceleration. -/
def vehicle (track : TrackId) (pos : Vec) (heading : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed (m 2, m 1, m 1))
    fun k => { k with accelLongitudinal := some accel }

/-- The subject heading east from the origin at constant speed v, with acceleration 0. -/
def subjectEast (v : Q) (k : Nat) : RoadUser :=
  vehicle 1 (moving Q.zero v k, Q.zero) Build.east v Q.zero

/-- A pedestrian standing at (x, y). -/
def pedestrian (x y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.east Q.zero (cm 25, cm 25, cm 90)

def traceOf (f : Nat → List RoadUser) (structures : List Structure := [highway]) (env : Env := dryEnv) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) (f k) structures [] (env := env)

/-- `forbid` (violated): s travels at 15 m/s on a dry highway, not decelerating, toward a pedestrian standing on the highway in its path ahead 10 m away: its stopping distance exceeds the gap. -/
def forbidTrace : Trace :=
  traceOf fun k => [subjectEast (Units.metresPerSecond 15) k, pedestrian (cm 1225) Q.zero]

/-- `permit` (compliant): s travels at 3 m/s toward the same pedestrian 10 m ahead: its stopping distance is well within the gap. -/
def permitTrace : Trace :=
  traceOf fun k => [subjectEast (Units.metresPerSecond 3) k, pedestrian (cm 1225) Q.zero]

/-- `idle` (not_applicable): s travels at 15 m/s on a highway with no other road user in the scene. -/
def idleTrace : Trace :=
  traceOf fun k => [subjectEast (Units.metresPerSecond 15) k]

/-- `blind` (unknown): s travels at 15 m/s toward a pedestrian in its path ahead, but the gap between their bodies is not observed. -/
def blindTrace : Trace :=
  traceOf fun k => [subjectEast (Units.metresPerSecond 15) k, pedestrian (cm 4825) Q.zero]

/-- branch_1 (violated): a car crosses from the south, out of s's path ahead, its centre meeting
    s's within 2 s; s keeps 10 m/s without braking. -/
def crossingCar (k : Nat) : RoadUser :=
  vehicle 3 (m 20, moving (m (-20)) (Units.metresPerSecond 10) k) Build.north (Units.metresPerSecond 10) Q.zero

def branch1Trace : Trace :=
  traceOf fun k => [subjectEast (Units.metresPerSecond 10) k, crossingCar k]

/-- branch_2 (compliant): the same crossing car; s brakes at 3 m/s² from 10 m/s. -/
def brakingSubject (k : Nat) : RoadUser :=
  let t := secs k
  let a := Units.metresPerSecondSq (-3)
  let v := Q.add (Units.metresPerSecond 10) (Q.mul a t)
  let x := Q.add (Q.mul (Units.metresPerSecond 10) t) (Q.mul (Q.half a) (Q.mul t t))
  vehicle 1 (x, Q.zero) Build.east v a

def branch2Trace : Trace :=
  traceOf fun k => [brakingSubject k, crossingCar k]

/-- branch_3 (compliant): s stands at the origin while a car from the south heads at it, its
    centre reaching s's within 2 s. -/
def branch3Trace : Trace :=
  traceOf fun k =>
    [ vehicle 1 (Q.zero, Q.zero) Build.east Q.zero Q.zero
    , vehicle 3 (Q.zero, moving (m (-20)) (Units.metresPerSecond 10) k) Build.north (Units.metresPerSecond 10) Q.zero ]

/-- branch_4 (not_applicable): the highway ends 20 m east of s; a pedestrian stands beyond it, off
    every highway, in s's path ahead; s at 15 m/s. -/
def shortHighway : Structure := Build.rect 100 .highway (m (-100)) (m (-30)) (m 20) (m 30)

def branch4Trace : Trace :=
  traceOf (structures := [shortHighway]) fun k =>
    [subjectEast (Units.metresPerSecond 15) k, pedestrian (m 30) Q.zero]

/-- branch_5 (violated): wet road, no precipitation: s at 20 m/s, pedestrian 80 m ahead (dry
    stopping 74.4 m would keep it, wet 88.8 m breaks it). -/
def branch5Trace : Trace :=
  traceOf (env := { dryEnv with wetRoad := some true }) fun k =>
    [subjectEast (Units.metresPerSecond 20) k, pedestrian (cm 8225) Q.zero]

/-- branch_6 (violated): precipitation on a road not observed wet: as branch_5. -/
def branch6Trace : Trace :=
  traceOf (env := { dryEnv with precipitation := some true }) fun k =>
    [subjectEast (Units.metresPerSecond 20) k, pedestrian (cm 8225) Q.zero]

/-- branch_7 (violated): icy road: s at 20 m/s, pedestrian 120 m ahead (wet 88.8 m would keep it,
    ice 163.3 m breaks it). -/
def branch7Trace : Trace :=
  traceOf (env := { dryEnv with iceOrSnow := some true }) fun k =>
    [subjectEast (Units.metresPerSecond 20) k, pedestrian (cm 12225) Q.zero]

/-- branch_8 (compliant): dry road: s at 20 m/s, pedestrian 80 m ahead (dry stopping 74.4 m). -/
def branch8Trace : Trace :=
  traceOf fun k =>
    [subjectEast (Units.metresPerSecond 20) k, pedestrian (cm 8225) Q.zero]

/-- branch_9 (not_applicable): s at 10 m/s passes a car parked 5 m to its left, out of its path
    ahead; their centres come no closer than 5 m. -/
def branch9Trace : Trace :=
  traceOf fun k =>
    [subjectEast (Units.metresPerSecond 10) k, vehicle 3 (m 20, m 5) Build.east Q.zero Q.zero]

/-- branch_10 (compliant): as `permit` (s at 3 m/s, not braking, a pedestrian 10 m ahead on the
    highway), and a car off every highway, 40 m north of s's line, heading south at 20 m/s so that
    its centre would meet s's in 2 s: a road user neither on nor entering a highway raises no duty. -/
def branch10Trace : Trace :=
  traceOf fun k =>
    [ subjectEast (Units.metresPerSecond 3) k, pedestrian (cm 1225) Q.zero
    , vehicle 3 (m 6, moving (m 40) (Units.metresPerSecond (-20)) k) Build.south (Units.metresPerSecond 20) Q.zero ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_603_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .violated
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .notApplicable
  , witness "branch_10" branch10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_603_1_o2
