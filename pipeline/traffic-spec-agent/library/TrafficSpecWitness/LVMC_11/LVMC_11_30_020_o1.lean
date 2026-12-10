/-
  Witnesses for LVMC_11_30_020_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - roadway r (10): x −40..40, y −4..4. Eastbound lane L (11): x −40..18, y −4..0, entering the
    intersection i (13): x 18..26, y −4..4. Marked crosswalk c (12): x 14..18, y −4..4, recorded as
    marking L's entrance. Optional: pedestrian grade separation (14) x 15..17 over c; sidewalk (15)
    y 4..8; shoulder (16) y −7..−4.
  - Vehicle s (track 1, motor vehicle, half-extent 2 × 0.9 × 0.75 m) heading east on y = −2.
  - Pedestrian p (track 2, half-extent 0.3 × 0.3 × 0.9 m) walking north across c at x = 16, at
    0.5 m/s, y = −2.5, −2.0, −1.5 at the three instants (1 s apart).
  - forbid: s at x = 6, 9, 12, 3 m/s, zero acceleration. Closest approach at k=1: t* ≈ 2.3 s,
    distance ≈ 1.15 m; at k=2: t* ≈ 1.3 s, ≈ 1.15 m (horizon 3 s, clearance 3 m): conflict, no yield.
  - permit: s at x = 9 (3 m/s), 11 (1 m/s), 11.5 (at rest), accelerating −2 m/s² while moving:
    the conflict at k=0 (t* ≈ 2.3 s, ≈ 0.66 m) meets −2 ≤ −1.5; at k=1 no approach within 3 s.
  - branch_4: s at rest at x = 11.8 (front 13.8, short of c); p walking north at 1 m/s at x = 14.4:
    approach within the horizon at 2.6 m < 3 m at k=0 and k=1, so at rest decides.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_020_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_020_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The structures. -/
def roadway : Structure := Build.rect 10 .roadway (m (-40)) (m (-4)) (m 40) (m 4)
def laneL : Structure :=
  Build.lane 11 [(m (-40), m (-4)), (m 18, m (-4)), (m 18, m 0), (m (-40), m 0)] Build.east
    (enters := some 13)
def crosswalk : Structure :=
  { Build.rect 12 .crosswalk (m 14) (m (-4)) (m 18) (m 4) with
      marked := some true, entranceOf := [11], entranceObserved := true }
def intersection : Structure := Build.rect 13 .intersection (m 18) (m (-4)) (m 26) (m 4)
def gradeSeparation : Structure := Build.rect 14 .pedestrianGradeSeparation (m 15) (m (-4)) (m 17) (m 4)
def sidewalk : Structure := Build.rect 15 .sidewalk (m (-40)) (m 4) (m 40) (m 8)
def shoulder : Structure := Build.rect 16 .shoulder (m (-40)) (m (-7)) (m 18) (m (-4))

def base : List Structure := [roadway, laneL, crosswalk, intersection]

/-- A signal head, uncovered and operative, governing `governs`, showing `shows`. -/
def head (governs : List RegionId) (shows : List SignalIndication) : Device :=
  { Build.signal 20 governs shows with
      uncovered := some true, inoperative := some false, governsCrossing := some [] }

/-- The vehicle s at (x, y), heading east, speed v, longitudinal acceleration a. -/
def veh (x y v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, y) Build.east v (m 2, cm 90, cm 75))
    (fun k => { k with accelLongitudinal := some a })

/-- A road user of class `cls` (track 2) at (x, y), heading `h`, speed v. -/
def other (cls : RoadUserClass) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user 2 [cls] (x, y) h v (cm 30, cm 30, cm 90)

def halfMps : Q := Units.micrometresPerSecond 500000

/-- forbid's vehicle: x = 6 + 3k, 3 m/s, not decelerating. -/
def vehForbid (k : Nat) : RoadUser :=
  veh (m (6 + 3 * (k : Int))) (m (-2)) (Units.metresPerSecond 3) (Units.metresPerSecondSq 0)

/-- forbid's pedestrian: crossing c northward at x = 16. -/
def pedAt (x : Q) (k : Nat) : RoadUser :=
  other .pedestrian x (cm (-250 + 50 * (k : Int))) Build.north halfMps

def run3 (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): No traffic signal or pedestrian signal head in the scene. Vehicle s travels in a lane of roadway r at a steady speed with zero longitudinal acceleration toward a marked crosswalk c on r, on which pedestrian p walks across s's lane; both occupy r, p occupies c. The centres of s and p approach within the conflict horizon to below the conflict clearance; s is not at rest and not decelerating. -/
def forbidTrace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 16) k] base []

/-- `permit` (compliant): As forbid, but s decelerates more strongly than the conflict-response deceleration at every observation of the conflict until it comes to rest short of c. -/
def vehPermit : Nat → RoadUser
  | 0 => veh (m 9) (m (-2)) (Units.metresPerSecond 3) (Units.metresPerSecondSq (-2))
  | 1 => veh (m 11) (m (-2)) (Units.metresPerSecond 1) (Units.metresPerSecondSq (-2))
  | _ => veh (cm 1150) (m (-2)) (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)

def permitTrace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehPermit k, pedAt (m 16) k] base []

/-- `idle` (not_applicable): Vehicle s travels on roadway r; no pedestrian is in the scene. No other road user is present, and the rule is still decided for s alone. -/
def idleTrace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k] base []

/-- `blind` (unknown): As forbid, but s's longitudinal acceleration is not observed: s is moving and in conflict with p, and whether it is slowing cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but c marks the entrance of the lane s travels in, which a traffic signal head, uncovered and not inoperative, displaying circular_green governs: a signal is in operation at p's crosswalk. -/
def branch_1Trace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 16) k] base [head [11] [.circularGreen]]

/-- `branch_2` (violated): As branch_1, but the head displays flashing_yellow only: it does not alternately direct traffic to stop or proceed, so the signal is not in operation and the duty applies. -/
def branch_2Trace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 16) k] base [head [11] [.flashingYellow]]

/-- `branch_3` (not_applicable): As forbid, but p crosses r away from any crosswalk, at no pedestrian tunnel or overpass and with no pedestrians_prohibited sign: LVMC_11_30_060_A applies to p, and the vehicle's duty toward p is lifted. -/
def branch_3Trace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 16) k] [roadway, laneL, intersection] []

/-- `branch_4` (compliant): As forbid, but s is at rest short of c while p crosses. -/
def branch_4Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [ veh (cm 1180) (m (-2)) (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
    , other .pedestrian (cm 1440) (cm (-350 + 100 * (k : Int))) Build.north (Units.metresPerSecond 1) ]
    base []

/-- `branch_5` (not_applicable): As forbid, but p crosses at the intersection's edge, occupying c and
    the intersection i, which a signal head showing circular_green governs: a signal operates at an
    intersection p occupies (the intersection limb of t1). -/
def branch_5Trace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 18) k] base [head [13] [.circularGreen]]

/-- `branch_6` (not_applicable): As forbid, but a pedestrian overpass spans the crossing where p
    walks at grade: LVMC_11_30_060_B applies to p, and the duty toward p is lifted. -/
def branch_6Trace : Trace :=
  run3 fun k t => Build.scene t (some 1) [vehForbid k, pedAt (m 16) k] (base ++ [gradeSeparation]) []

/-- `branch_7` (not_applicable): As forbid, but p walks east on the sidewalk beside r, not on r. -/
def branch_7Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [vehForbid k, other .pedestrian (m (16 + (k : Int))) (m 6) Build.east (Units.metresPerSecond 1)]
    (base ++ [sidewalk]) []

/-- `branch_8` (not_applicable): As forbid, but the road user crossing c is a bicyclist, no pedestrian. -/
def branch_8Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [vehForbid k, other .bicycle (m 16) (cm (-250 + 50 * (k : Int))) Build.north halfMps] base []

/-- `branch_9` (not_applicable): As forbid, but s travels on the shoulder, not on roadway r. -/
def branch_9Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [ veh (m (6 + 3 * (k : Int))) (cm (-550)) (Units.metresPerSecond 3) (Units.metresPerSecondSq 0)
    , pedAt (m 16) k ]
    (base ++ [shoulder]) []

/-- `branch_10` (compliant): As forbid, but s has passed c and moves away from p: the centres do not
    approach, and no yield is owed. -/
def branch_10Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [ veh (m (28 + 3 * (k : Int))) (m (-2)) (Units.metresPerSecond 3) (Units.metresPerSecondSq 0)
    , pedAt (m 16) k ]
    base []

/-- `branch_11` (compliant): As forbid, but p crosses in the far half of c, walking away from s's
    lane: the centres approach within the horizon but stay far beyond the clearance. -/
def branch_11Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [vehForbid k, other .pedestrian (m 16) (cm (240 + 50 * (k : Int))) Build.north halfMps] base []

/-- `branch_12` (compliant): s as forbid; pedestrian p1 (track 3) crosses the far half of c, out of
    conflict, so the duty applies; pedestrian p2 (track 2) crosses at the intersection's edge,
    occupying c and i, in conflict with s, but a head showing circular_green governs i: the duty is
    not owed toward p2 (the obligation re-selects pedestrians by the intersection limb of t1). -/
def branch_12Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [ vehForbid k, pedAt (m 18) k
    , Build.user 3 [.pedestrian] (m 16, cm (240 + 50 * (k : Int))) Build.north halfMps (cm 30, cm 30, cm 90) ]
    base [head [13] [.circularGreen]]

/-- A second marked crosswalk c2 (17) behind s, marking no carrier's entrance. -/
def crosswalk2 : Structure :=
  { Build.rect 17 .crosswalk (m (-30)) (m (-4)) (m (-26)) (m 4) with
      marked := some true, entranceOf := [], entranceObserved := true }

/-- `branch_13` (compliant): as branch_1 (a circular_green head governs L, whose entrance c marks),
    with p2 (track 2) crossing c in conflict with s; pedestrian p1 (track 3) crosses c2 behind s, where
    no signal operates, so the duty applies, but it is not owed toward p2 (the crosswalk limb of t1
    in the obligation's re-selection). -/
def branch_13Trace : Trace :=
  run3 fun k t => Build.scene t (some 1)
    [ vehForbid k, pedAt (m 16) k
    , Build.user 3 [.pedestrian] (m (-28), cm (-250 + 50 * (k : Int))) Build.north halfMps (cm 30, cm 30, cm 90) ]
    (base ++ [crosswalk2]) [head [11] [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_020_o1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant ]

end TrafficSpecWitness.LVMC_11_30_020_o1
