/-
  Witnesses for LVMC_11_30_130_o1.

  Geometry (the witness's own figures, nowhere in the rule): a roadway (region 10) the rectangle
  x ∈ [−10, 100] m, y ∈ [−5, 10] m, with a sidewalk (region 11) above it, y ∈ [10, 13] m. The
  subject (track 1) is a car, half-extent 2 m × 1 m, heading east along y = 0 (or y = 8 in
  branch_3); the pedestrian (track 2) is a person afoot, half-extent 25 cm × 25 cm, standing at
  x = 30 m (or walking in branch_2). Observations every second from t = 0.

  Against the reading (horizon 3 s, clearance 3 m, response deceleration 1.5 m/s², halt tolerance
  0.1 m/s):
  - forbid: the car keeps 8 m/s with zero longitudinal acceleration from x = 4 m; at t = 1 s it is
    18 m short of the pedestrian (time to closest approach 2.25 s, distance 0 m), and at t = 3 s
    (x = 28 m) its front (30 m) overlaps the pedestrian's body (29.75 m) while moving.
  - permit: the same car brakes at −4 m/s² from t = 1 s (conflict onset: 2.25 s, 0 m) and stands
    at x = 20 m (front 22 m) from t = 3 s; no contact.
  - idle: the subject is a bicycle riding at the pedestrian.
  - blind: the car slows from 8 to 4 m/s in conflict (times to closest approach 3 s) without
    stopping and without contact; its acceleration is not recorded.
  - branch_1: the car alone on the roadway.
  - branch_2: the car stands (speed 0) at x = 20 m; a pedestrian walks west at 1 m/s into its
    front: conflict and contact while the car is at rest — compliant.
  - branch_3: the car passes at y = 8 m; the pedestrian stands on the sidewalk at y = 10.5 m, a
    closest centre distance of 2.5 m: no braking, compliant since the pedestrian is not on the
    roadway.
  - branch_4: the car passes at y = 0; the pedestrian stands on the roadway at y = 5 m, a closest
    centre distance of 5 m, beyond the clearance: no braking, compliant.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_130_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_130_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pick (l : List Int) (k : Nat) : Int := l.getD k (l.getLast?.getD 0)

def roadway : Structure := Build.rect 10 .roadway (m (-10)) (m (-5)) (m 100) (m 10)
def sidewalk : Structure := Build.rect 11 .sidewalk (m (-10)) (m 10) (m 100) (m 13)

def carHalf : Q × Q × Q := (m 2, m 1, cm 75)
def pedHalf : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- A car (track 1) heading east at (x, y) cm, speed in cm/s, longitudinal acceleration in cm/s²
    (`none`: not recorded). -/
def car (classes : List RoadUserClass) (x y v : Int) (a : Option Int) : RoadUser :=
  Build.withKin (Build.user 1 classes (cm x, cm y) Build.east (cm v) carHalf)
    (fun kn => { kn with accelLongitudinal := a.map cm })

/-- A pedestrian (track 2) standing at (x, y) cm. -/
def standingPed (x y : Int) : RoadUser :=
  Build.user 2 [.pedestrian] (cm x, cm y) Build.north Q.zero pedHalf

def sceneOf (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users [roadway, sidewalk] []

/-- `forbid` (violated): Vehicle s moves along a roadway; pedestrian p occupies the roadway in its path; prim.closest_approach_within holds with prim.closest_approach_distance below the clearance; s neither halts nor brakes (kin.accel_longitudinal near zero) and rel.contact s p becomes true while s moves. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] (pick [400, 1200, 2000, 2800] k) 0 800 (some 0)
      , standingPed 3000 0 ]

/-- `permit` (compliant): Same scene; as the conflict arises s brakes harder than the response deceleration and comes to rest short of p; rel.contact never holds. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] (pick [400, 1200, 1800, 2000, 2000] k) 0
          (pick [800, 800, 400, 0, 0] k) (some (pick [0, -400, -400, 0, 0] k))
      , standingPed 3000 0 ]

/-- `idle` (not_applicable): The subject is a bicycle (ru.bicycle, a device moved by human power, outside DEF-NRS-484A-320::vehicle) riding toward a pedestrian on the roadway. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ Build.withKin
          (Build.user 1 [.bicycle] (cm (pick [1600, 2000, 2400, 2800] k), Q.zero) Build.east
            (cm 400) (cm 90, cm 30, cm 90))
          (fun kn => { kn with accelLongitudinal := some Q.zero })
      , standingPed 3000 0 ]

/-- `blind` (unknown): Vehicle s moves in conflict with pedestrian p on the roadway and does not come to rest; its longitudinal acceleration is unobserved; no contact occurs. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] (pick [400, 1200, 1800] k) 0 (pick [800, 600, 400] k) none
      , standingPed 3000 0 ]

/-- `branch_1` (compliant): No pedestrian is in the scene; vehicle s drives along the roadway: the duty binds s alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t [ car [.motorVehicle] (pick [400, 1200, 2000, 2800] k) 0 800 (some 0) ]

/-- `branch_2` (compliant): the vehicle stands still; a pedestrian walks into its front on the roadway
    (conflict and contact while it is at rest). -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] 2000 0 0 (some 0)
      , Build.user 2 [.pedestrian] (cm (pick [2500, 2400, 2300, 2220] k), Q.zero) Build.west
          (cm 100) pedHalf ]

/-- `branch_3` (compliant): the vehicle passes, without braking, a pedestrian standing on the
    sidewalk 2.5 m from its path: the pedestrian is not on a roadway. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] (pick [400, 1200, 2000, 2800] k) 800 800 (some 0)
      , standingPed 3000 1050 ]

/-- `branch_4` (compliant): the vehicle passes, without braking, a pedestrian standing on the
    roadway 5 m from its path: the closest approach is beyond the clearance. -/
def branch_4Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ car [.motorVehicle] (pick [400, 1200, 2000, 2800] k) 0 800 (some 0)
      , standingPed 3000 500 ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_130_o1"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.LVMC_11_30_130_o1
