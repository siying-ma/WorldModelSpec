/-
  Witnesses for NRS_484B_307_2a.

  Geometry (the witness's own figures, nowhere in the rule): an eastbound approach carrier
  (lane 10, or roadway 11 recorded as an approach segment) occupies x ∈ [-100, 0], y ∈ [-4, 0] and
  enters intersection 20 (x ∈ [0, 30], y ∈ [-10, 10]). Crosswalk 30 lies across the approach at
  x ∈ [-4, 0], y ∈ [-10, 10] and is recorded as marking the carrier's entrance. Signal head 40
  governs the carrier; it shows circular red at the first observation and circular green alone
  from the second on (the rise), except where stated. Observations are 1 s apart.
  s (track 1) is a motor vehicle, half-extent 2.5 m × 1 m, heading east, longitudinal
  acceleration 0 where observed. The other road user (track 2) is a pedestrian (half-extent
  0.3 m) or a motor vehicle.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersectionX : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 30) (m 10)

def approachBox : List Vec := [(m (-100), m (-4)), (m 0, m (-4)), (m 0, m 0), (m (-100), m 0)]

/-- Lane 10, entering intersection 20. -/
def lane10 : Structure := Build.lane 10 approachBox Build.east (enters := some 20)

/-- Lane 12, entering intersection 20 (laid over roadway 11 in branch_6). -/
def lane12 : Structure := Build.lane 12 approachBox Build.east (enters := some 20)

/-- Roadway 11, recorded as a directed approach segment entering intersection 20. -/
def roadway11 : Structure :=
  { Build.region 11 .roadway approachBox with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }

/-- Crosswalk 30, recorded as marking the entrance of the listed carriers. -/
def crosswalk30 (marks : List RegionId) : Structure :=
  { Build.rect 30 .crosswalk (m (-4)) (m (-10)) (m 0) (m 10) with
    entranceOf := marks, entranceObserved := true }

/-- Head 40: red at k = 0, then `later`. -/
def head (governs : List RegionId) (later : List SignalIndication) (k : Nat) : Device :=
  if k == 0 then Build.signal 40 governs [.circularRed] else Build.signal 40 governs later

/-- s, a motor vehicle heading east at `x`, y = -2. -/
def subj (x : Q) (speed : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, m (-2)) Build.east speed (cm 250, m 1, cm 75))
    fun kin => { kin with accelLongitudinal := some Q.zero }

/-- A pedestrian heading north. -/
def ped (x y : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.north speed (cm 30, cm 30, cm 90)

/-- s at 8 m/s from x = -30, pedestrian standing in the crosswalk at (-2, -2). -/
def forbidUsers (k : Nat) : List RoadUser :=
  [ subj (m (-30 + 8 * (k : Int))) (Units.metresPerSecond 8), ped (m (-2)) (m (-2)) Q.zero ]

def standardStructures : List Structure := [intersectionX, lane10, crosswalk30 [10]]

/-- `forbid` (violated): head g governing s's approach lane into intersection x changes from circular_red to circular_green alone while pedestrian o is in a crosswalk marking that lane's entrance; o stays in it; s, at 8 m/s with kin.accel_longitudinal 0, approaches o within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) standardStructures [head [10] [.circularGreen] k]

/-- `permit` (compliant): as forbid, but s halts (kin.speed below p.halt_speed_tolerance) until o leaves the crosswalk.
    s stands at x = -6.2; the pedestrian walks north at 2 m/s along x = -3.5 inside the crosswalk,
    so the centres would come within 2.7 m: only the halt yields. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (cm (-620)) Q.zero, ped (cm (-350)) (m (-9 + 2 * (k : Int))) (Units.metresPerSecond 2) ]
      standardStructures [head [10] [.circularGreen] k]

/-- `idle` (not_applicable): head g governing s's approach lane displays circular_red and s halts before x -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subj (m (-8)) Q.zero, ped (m (-2)) (m (-2)) Q.zero ]
      standardStructures [Build.signal 40 [10] [.circularRed]]

/-- `blind` (unknown): as forbid, but s's kin.accel_longitudinal is not observed -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): g shows circular_green alone and s proceeds through x with no other road user in the scene -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (m (-20 + 8 * (k : Int))) (Units.metresPerSecond 8) ]
      standardStructures [Build.signal 40 [10] [.circularGreen]]

/-- `branch_2` (compliant): as forbid, but pedestrian o stepped into the crosswalk only after g's circular green rose.
    The pedestrian walks north at 2 m/s along x = -2 from y = -14: outside the crosswalk at the
    rise (k = 1), inside it from k = 2. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (m (-38 + 8 * (k : Int))) (Units.metresPerSecond 8)
      , ped (m (-2)) (m (-14 + 2 * (k : Int))) (Units.metresPerSecond 2) ]
      standardStructures [head [10] [.circularGreen] k]

/-- `branch_3` (violated): s entered x under circular green alone and is turning within x; vehicle o was within x when the green rose and still is; s at 6 m/s without deceleration approaches o within p.conflict_horizon to below p.conflict_clearance.
    s at 6 m/s from x = -14: in lane 10 at k = 0, 1; entering x at k = 2 (overlapping lane and x);
    within x only from k = 3. Vehicle o stands in x at (25, -2). The approach comes within the
    horizon only at k = 4, when s is within x only. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (m (-14 + 6 * (k : Int))) (Units.metresPerSecond 6)
      , Build.user 2 [.motorVehicle] (m 25, m (-2)) Build.north Q.zero (cm 250, m 1, cm 75) ]
      standardStructures [head [10] [.circularGreen] k]

/-- `branch_4` (not_applicable): as forbid, but g shows circular green together with a left green arrow: not green alone. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) standardStructures
      [head [10] [.circularGreen, .greenArrow .left] k]

/-- `branch_5` (violated): as forbid, but s's approach carrier is roadway 11, recorded as an approach segment entering x, with no lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) [intersectionX, roadway11, crosswalk30 [11]]
      [head [11] [.circularGreen] k]

/-- `branch_6` (not_applicable): as forbid, but s overlaps lane 12 entering x, which g does not govern, and roadway 11 beneath it, which g governs: the roadway is no approach carrier where s overlaps a lane entering x. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) [intersectionX, roadway11, lane12, crosswalk30 [11, 12]]
      [head [11] [.circularGreen] k]

/-- `branch_7` (compliant): s overlaps lane 12 entering x, governed by head 41 showing circular green alone since before the recording (no onset in it), and roadway 11 beneath it, governed by head 40 that turns from red to green alone while the pedestrian stands in the crosswalk: the roadway is no approach carrier of s, and through head 41 no road user is protected. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) [intersectionX, roadway11, lane12, crosswalk30 [11, 12]]
      [head [11] [.circularGreen] k, Build.signal 41 [12] [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Int)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_2a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 3000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant 4000
  , witness "branch_2" branch_2Trace .compliant 3000
  , witness "branch_3" branch_3Trace .violated 4000
  , witness "branch_4" branch_4Trace .notApplicable 2000
  , witness "branch_5" branch_5Trace .violated 2000
  , witness "branch_6" branch_6Trace .notApplicable 2000
  , witness "branch_7" branch_7Trace .compliant 2000 ]

end TrafficSpecWitness.NRS_484B_307_2a
