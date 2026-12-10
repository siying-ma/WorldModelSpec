/-
  Witnesses for NRS_484B_307_9b.

  Geometry (the witness's own figures, none in the rule): an intersection 10, the square
  x 0…20, y −10…10. The subject's approach carrier runs east into it: lane 1 (x −60…0,
  y −4…0), or, in the roadway branch, an approach roadway segment 2 over the same strip with a
  lane 8 on it that enters no intersection. A northbound cross lane 7 (x 10…20, y −60…−10) with
  its own stop line 9 and a westbound lane 5 (x 20…80, y 0…4) whose entrance the far crosswalk 6
  (x 20…24) marks also enter 10. The place of the halt is, by configuration, the stop line 3
  (x −6…−5) marking the approach, the near crosswalk 4 (x −5…0) marking it, or the intersection's
  edge. Head 20 governs the approach (circular_red with a green arrow); head 21 governs lane 7 and
  shows circular_green at observations 4–7, 12–15 and 20–23 (three rises), else circular_red.

  Instants: 56 observations 50 ms apart (0…2750 ms). The subject (track 1, half-extents
  1 m × 0.4 m) is at rest at its halt point, centre y = −2, through observation 27, then moves
  east at 10 m/s (0.5 m per observation); halted 8 m before the intersection's edge (front 1 m
  short of the stop line) it enters the intersection at observation 41 and its centre is 6 m inside
  at observation 55. In the turning branches its yaw rate is ±90 deg/s from the observation after
  its centre crosses the edge (12 observations: 54 deg by the last one), its heading turning with
  it. The judged instant is the last observation (window 2750…2750), at which the subject is wholly
  inside the intersection and off its approach. A pedestrian (track 2) stands in crosswalk 6 at
  (22, −2), a car (track 3) stands in the intersection at (16, −2): each is on the subject's
  path, the closest approach of the centres 0 m within 1.6 s and 1.0 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
/-- Half metres. -/
def half (n : Int) : Q := Units.centimetres (50 * n)

-- Binders ↦ tracks: s ↦ 1

inductive Place
  | stopLine
  | crosswalk
  | edge

structure Cfg where
  cls : RoadUserClass := .motorcycle
  arrow : ArrowDir := .left
  place : Place := .stopLine
  roadway : Bool := false
  greens : Nat := 3
  haltX : Int := -8
  yaw : Int := 0
  sign : Option SignCode := none
  ped : Bool := false
  car : Bool := false
  brake : Bool := false
  ownGreen : Bool := false

def count : Nat := 56
def lastWait : Nat := 27

def carrier (c : Cfg) : Nat := if c.roadway then 2 else 1

def stripBox : List Vec := [(m (-60), m (-4)), (m 0, m (-4)), (m 0, m 0), (m (-60), m 0)]

def structures (c : Cfg) : List Structure :=
  let approach : List Structure :=
    if c.roadway then
      [ { Build.lane 2 stripBox Build.east (enters := some 10) with kind := .roadway }
      , Build.lane 8 stripBox Build.east (entersNone := true) ]
    else [ Build.lane 1 stripBox Build.east (enters := some 10) ]
  let marks : List Structure :=
    match c.place with
    | .stopLine =>
      [ { Build.rect 3 .stopLine (m (-6)) (m (-4)) (m (-5)) (m 0) with
          entranceOf := [carrier c], entranceObserved := true, markedBy := some .pavement } ]
    | .crosswalk =>
      [ { Build.rect 4 .crosswalk (m (-5)) (m (-10)) (m 0) (m 10) with
          entranceOf := [carrier c], entranceObserved := true, marked := some true } ]
    | .edge => []
  approach ++ marks ++
  [ Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10)
  , Build.lane 7 [(m 10, m (-60)), (m 20, m (-60)), (m 20, m (-10)), (m 10, m (-10))] Build.north
      (enters := some 10)
  , Build.lane 5 [(m 20, m 0), (m 80, m 0), (m 80, m 4), (m 20, m 4)] Build.west (enters := some 10)
  , { Build.rect 9 .stopLine (m 10) (m (-12)) (m 20) (m (-11)) with
      entranceOf := [7], entranceObserved := true, markedBy := some .pavement }
  , { Build.rect 6 .crosswalk (m 20) (m (-10)) (m 24) (m 10) with
      entranceOf := [5], entranceObserved := true, marked := some true } ]

def crossGreenAt (c : Cfg) (k : Nat) : Bool :=
  decide (4 ≤ k ∧ k ≤ 7) || decide (12 ≤ k ∧ k ≤ 15) || decide (3 ≤ c.greens ∧ 20 ≤ k ∧ k ≤ 23)

def devices (c : Cfg) (k : Nat) : List Device :=
  let own := Build.signal 20 [carrier c]
    (if c.ownGreen then [.circularGreen] else [.circularRed, .greenArrow c.arrow])
  let cross := Build.signal 21 [7] (if crossGreenAt c k then [.circularGreen] else [.circularRed])
  let signs : List Device :=
    match c.sign with
    | some code => [{ Build.sign 30 .regulatorySign [carrier c] with code := some code, conditions := some {} }]
    | none => []
  [own, cross] ++ signs

def subjectX (c : Cfg) (k : Nat) : Q :=
  if c.ownGreen then Q.add (m (-20)) (half k)
  else if k ≤ lastWait then m c.haltX
  else Q.add (m c.haltX) (half (k - lastWait : Nat))

def subject (c : Cfg) (k : Nat) : RoadUser :=
  let moving : Bool := c.ownGreen || decide (lastWait < k)
  let kTurn : Nat := lastWait + 2 * c.haltX.natAbs
  let j : Nat := if c.yaw != 0 && !c.ownGreen && decide (kTurn < k) then k - kTurn else 0
  let heading : Vec :=
    if 0 < j then (m 10, m (if 0 < c.yaw then (j : Int) else -(j : Int))) else Build.east
  let u := Build.user 1 [c.cls] (subjectX c k, m (-2)) heading
    (if moving then Units.metresPerSecond 10 else Q.zero) (m 1, cm 40, cm 70)
  Build.withKin u fun kn =>
    { kn with
      yawRate := some (if 0 < j then Units.degrees c.yaw else Q.zero)
      accelLongitudinal := some (if c.brake && k == count - 1 then Units.metresPerSecondSq (-3) else Q.zero) }

def others (c : Cfg) : List RoadUser :=
  (if c.ped then
    [Build.withKin (Build.user 2 [.pedestrian] (m 22, m (-2)) Build.north Q.zero (cm 30, cm 30, cm 90))
      fun kn => { kn with yawRate := some Q.zero }]
   else []) ++
  (if c.car then
    [Build.withKin (Build.user 3 [.motorVehicle] (m 16, m (-2)) Build.east Q.zero (m 2, cm 90, cm 70))
      fun kn => { kn with yawRate := some Q.zero }]
   else [])

def mk (c : Cfg) : Trace :=
  Build.trace count 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) (subject c k :: others c) (structures c) (devices c k)

/-- `permit` (compliant): A motorcycle halts at the stop line of a lane whose head displays circular_red with green_arrow(left); it waits at rest while the cross street's head turns green three times and its own display does not change; it then proceeds straight through with no other road user near. -/
def permitTrace : Trace := mk {}

/-- `idle` (not_applicable): The head displays circular_green only; the motorcycle proceeds without halting. -/
def idleTrace : Trace := mk { ownGreen := true }

/-- `blind` (unknown): As in permit, but the heads' states during the wait are not observed. -/
def blindTrace : Trace := mk {}

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (2750, 2750)) : Scenario :=
  { name := name
    rule := "NRS_484B_307_9b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable (window := some (0, 2750))
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
    -- no stop line marks the approach; the near crosswalk does: halted 1 m before it, proceeds
  , witness "branch_1" (mk { place := .crosswalk, haltX := -7 }) .compliant
    -- neither a stop line nor a crosswalk marks the approach: halted 2 m before the intersection
  , witness "branch_2" (mk { place := .edge, haltX := -3 }) .compliant
    -- the approach is a roadway segment; the lane on it enters no intersection
  , witness "branch_3" (mk { roadway := true }) .compliant
    -- a trimobile, as in permit
  , witness "branch_4" (mk { cls := .trimobile }) .compliant
    -- the cross head turns green only twice during the wait: two cycles are not more than two
  , witness "branch_5" (mk { greens := 2 }) .notApplicable
    -- left arrow; the subject turns right where a no_right_turn sign governs its lane
  , witness "branch_6" (mk { yaw := -90, sign := some .noRightTurn }) .notApplicable
    -- left arrow; the subject turns right, opposite the arrow, with no sign: permitted
  , witness "branch_7" (mk { yaw := -90 }) .compliant
    -- right arrow; the subject turns left where a no_left_turn sign governs its lane
  , witness "branch_8" (mk { arrow := .right, yaw := 90, sign := some .noLeftTurn }) .notApplicable
    -- right arrow; the subject proceeds straight
  , witness "branch_9" (mk { arrow := .right }) .compliant
    -- left arrow; the subject turns left, toward the arrow
  , witness "branch_10" (mk { yaw := 90 }) .notApplicable
    -- a pedestrian in the far crosswalk on the subject's path; the subject does not slow
  , witness "branch_11" (mk { ped := true }) .notApplicable
    -- a car standing in the intersection on the subject's path; the subject does not slow
  , witness "branch_12" (mk { car := true }) .notApplicable
    -- as branch_12, but the subject brakes at 3 m/s²
  , witness "branch_13" (mk { car := true, brake := true }) .compliant
    -- halted 8 m short of the stop line, beyond the stop-point tolerance
  , witness "branch_14" (mk { haltX := -15 }) .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_9b
