/-
  Witnesses for NRS_484B_223_4b.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - An eastbound approach of two lanes, x ∈ [-40, 0] m: lane 11 (y ∈ [3.5, 7], ordinal 1 of 2,
    the through lane) and lane 12 (y ∈ [0, 3.5], ordinal 2 of 2, a right turn lane), each recorded
    as entering intersection 20; lane 11's right neighbour is 12, lane 12's left neighbour is 11.
  - Intersection 20: x ∈ [0, 14], y ∈ [-7, 14].
  - Track 1, a motor vehicle, half-length 2 m, half-width 1 m, one scene every 50 ms (the step
    bound is 50 ms), 0.5 m per scene. Straight runs go from x = -10 to x = 22 (65 scenes): the
    footprint touches 20 at x = -2 (scene 16, entry) and clears it at x = 16.5 (scene 53, leaving).
  - The right turn (permit, blind): straight to x = 3 (scene 26), then 20 scenes on a circle of
    radius 5 m centred (3, -3.25) at a yaw rate of -90 deg/s (-4.5° per scene, -90° in all), then
    south along x = 8; the footprint clears 20 through its south edge at y = -9.25 (scene 58).
  The turn bound is 45°: the straight passage keeps 0°, the turn reaches -90°.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_4b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_4b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The lane centre lines of the approach: the through lane and the right turn lane. -/
def yThrough : Q := cm 525
def yTurn : Q := cm 175

def laneBox (y0 y1 : Q) : List Vec := [(m (-40), y0), (m 0, y0), (m 0, y1), (m (-40), y1)]

/-- Lane 11, the left lane of the approach (a through lane unless made a turn lane). -/
def lane11 : Structure :=
  Build.lane 11 (laneBox (cm 350) (m 7)) Build.east (right := some 12) (ordinal := some 1)
    (count := some 2) (enters := some 20)

/-- Lane 12, the right lane of the approach, a turn lane to the given side. -/
def lane12 (side : TurnSide) : Structure :=
  { Build.lane 12 (laneBox (m 0) (cm 350)) Build.east (left := some 11) (ordinal := some 2)
      (count := some 2) (enters := some 20) with kind := .turnLane, turnSide := some side }

def intersection20 : Structure := Build.rect 20 .intersection (m 0) (m (-7)) (m 14) (m 14)

/-- The map with a single right turn lane. -/
def singleMap : List Structure := [lane11, lane12 .right, intersection20]

def car (pos heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 10) (m 2, m 1, m 1))
    fun k => { k with yawRate := some yaw }

/-- A straight eastbound run along `y` through 20, at scene `k`. -/
def straightCar (y : Q) (k : Nat) : RoadUser :=
  car (cm (-1000 + 50 * Int.ofNat k), y) Build.east (Units.degrees 0)

def straightTrace (y : Q) (map : List Structure) : Trace :=
  Build.trace 65 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [straightCar y k] map []

/-- The right turn from lane 12: straight to x = 3, a quarter circle of radius 5 m in 20 scenes
    (rational parametrisation u = j/20 of the half angle), then south along x = 8. -/
def turnCar (k : Nat) : RoadUser :=
  if k ≤ 26 then straightCar yTurn k
  else if k ≤ 46 then
    let j : Int := Int.ofNat (k - 26)
    let d : Nat := (400 + j * j).toNat
    car (Q.add (m 3) (Q.mul (m 5) (Units.ratio (40 * j) d)),
         Q.add (cm (-325)) (Q.mul (m 5) (Units.ratio (400 - j * j) d)))
        (Q.ofInt (400 - j * j), Q.ofInt (-40 * j)) (Units.degrees (-90))
  else
    car (m 8, cm (-325 - 50 * Int.ofNat (k - 46))) Build.south (Units.degrees 0)

def turnTrace : Trace :=
  Build.trace 63 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [turnCar k] singleMap []

/-- `forbid` (violated): s enters intersection x from the single right turn lane l and crosses it straight, leaving x with a heading change near zero. -/
def forbidTrace : Trace := straightTrace yTurn singleMap

/-- `permit` (compliant): s enters x from l and turns right, leaving x with a heading change of about minus ninety degrees. -/
def permitTrace : Trace := turnTrace

/-- `idle` (not_applicable): s enters x from the through lane beside l and crosses straight; it never occupied a right turn lane at its entry. -/
def idleTrace : Trace := straightTrace yThrough singleMap

/-- `blind` (unknown): s enters x from l and leaves it; its yaw rate is missing while it is in x, so the heading change is unknown. -/
def blindTrace : Trace := turnTrace

/-- `branch_1` (not_applicable): two right turn lanes side by side (11 and 12); s enters x from 12,
    whose left neighbour is a right turn lane, and crosses straight: no single right turn lane. -/
def branch1Trace : Trace :=
  straightTrace yTurn [{ lane11 with kind := .turnLane, turnSide := some .right }, lane12 .right, intersection20]

/-- `branch_2` (not_applicable): the same dual right turn lanes; s enters x from 11, whose right
    neighbour is a right turn lane, and crosses straight. -/
def branch2Trace : Trace :=
  straightTrace yThrough [{ lane11 with kind := .turnLane, turnSide := some .right }, lane12 .right, intersection20]

/-- `branch_3` (not_applicable): lane 12 is a left turn lane; s enters x from it and crosses
    straight: no right turn lane. -/
def branch3Trace : Trace := straightTrace yTurn [lane11, lane12 .left, intersection20]

/-- `branch_4` (not_applicable): the right turn lane 12 is recorded as entering no intersection;
    s crosses x straight from it: the lane it was in does not enter x. -/
def branch4Trace : Trace :=
  straightTrace yTurn
    [lane11,
     { Build.lane 12 (laneBox (m 0) (cm 350)) Build.east (left := some 11) (ordinal := some 2)
         (count := some 2) (entersNone := true) with kind := .turnLane, turnSide := some .right },
     intersection20]

/-- `branch_5` (violated): lane 11 beside lane 12 is a left turn lane, so 12 is still the single
    right turn lane; s enters x from 12 and crosses straight. -/
def branch5Trace : Trace :=
  straightTrace yTurn [{ lane11 with kind := .turnLane, turnSide := some .left }, lane12 .right, intersection20]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_4b"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .violated ]

end TrafficSpecWitness.NRS_484B_223_4b
