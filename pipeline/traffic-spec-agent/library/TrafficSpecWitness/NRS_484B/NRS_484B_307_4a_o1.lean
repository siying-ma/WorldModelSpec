/-
  Witnesses for NRS_484B_307_4a_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection 1: the rectangle x ∈ [0, 16], y ∈ [−8, 8];
  - approach lane 2: eastbound, x ∈ [−30, 0], y ∈ [−4, 0], recorded as entering intersection 1
    (in `branch_5` the lane stops at x = −4.4, leaving a 4.4 m strip before the intersection);
  - signal head 10 governs lane 2; its indications vary by witness;
  - car 1 (motor vehicle, half-length 2 m, half-width 1 m) sampled every 50 ms (the acquisition
    step), advancing 0.5 m per scene. It starts at x = −4 on y = −2 heading east; at k = 4
    (x = −2) its front touches the intersection: the entry.
    * straight: it keeps east, yaw rate 0, and leaves the intersection at k = 45 (x = 18.5).
    * turn (σ = +1 left, −1 right): east to x = 0 (k = 8), then 20 scenes on a quarter circle of
      radius 8 m (exact rational points, heading turning monotonically) at yaw rate σ·90°/s, i.e.
      σ·90° in all, then straight north (left) or south (right). It leaves the intersection at
      k = 37 (left, top edge) or k = 29 (right, bottom edge) with a heading change of σ·90°.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The intersection. -/
def junction : Structure := Build.rect 1 .intersection (m 0) (m (-8)) (m 16) (m 8)

/-- The approach lane, ending at `xEnd`, recorded as entering the intersection. -/
def approach (xEnd : Q) : Structure :=
  Build.lane 2 [(m (-30), m (-4)), (xEnd, m (-4)), (xEnd, m 0), (m (-30), m 0)] Build.east
    (enters := some 1)

def map0 : List Structure := [junction, approach (m 0)]
/-- The approach lane stopping 4.4 m before the intersection. -/
def mapGap : List Structure := [junction, approach (Q.mk' (-22) 5)]

def head (shows : List SignalIndication) : Device := Build.signal 10 [2] shows

/-- The car at a position, heading and yaw rate. -/
def car (pos : Vec) (h : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h (Units.metresPerSecond 10) (m 2, m 1, m 1))
    fun k => { k with yawRate := some yaw }

def dt : Q := Units.milliseconds 50

/-- Straight through: x = −4 + k/2 on y = −2, heading east. -/
def straightCar (k : Nat) : RoadUser :=
  car (Q.mk' ((k : Int) - 8) 2, m (-2)) Build.east (Units.degrees 0)

/-- Turning (σ = 1 left, σ = −1 right) as described in the header. -/
def turnCar (σ : Int) (k : Nat) : RoadUser :=
  if k ≤ 8 then
    car (Q.mk' ((k : Int) - 8) 2, m (-2)) Build.east (Units.degrees 0)
  else if k ≤ 28 then
    let j : Int := (k : Int) - 8
    let den : Nat := (400 + j * j).toNat
    let x := Q.mk' (320 * j) den
    let yOff := Q.sub (m 8) (Q.mk' (8 * (400 - j * j)) den)   -- rise of the arc above y = −2
    car (x, Q.add (m (-2)) (Q.mul (Q.ofInt σ) yOff)) (Q.ofInt (400 - j * j), Q.ofInt (σ * 40 * j))
      (Units.degrees (σ * 90))
  else
    let along := Q.mk' ((k : Int) - 28) 2
    car (m 8, Q.add (m (-2)) (Q.mul (Q.ofInt σ) (Q.add (m 8) along))) (Q.zero, Q.ofInt σ)
      (Units.degrees 0)

def straightTrace (structs : List Structure) (shows : List SignalIndication) : Trace :=
  Build.trace 47 0 dt fun k t =>
    Build.scene t (some 1) [straightCar k] structs [head shows]

def turnTrace (σ : Int) (shows : List SignalIndication) : Trace :=
  Build.trace 39 0 dt fun k t =>
    Build.scene t (some 1) [turnCar σ k] map0 [head shows]

/-- `forbid` (violated): The head governing car s's approach lane shows a green left arrow alone as s enters the intersection; s drives straight through and leaves with a heading change near zero. -/
def forbidTrace : Trace := straightTrace map0 [.greenArrow .left]

/-- `permit` (compliant): The same entry on a green left arrow alone; s turns left and leaves with a heading change of about ninety degrees. -/
def permitTrace : Trace := turnTrace 1 [.greenArrow .left]

/-- `idle` (not_applicable): The head governing s's approach shows circular_green alone as s enters; s drives straight through and leaves. -/
def idleTrace : Trace := straightTrace map0 [.circularGreen]

/-- `blind` (unknown): As forbid, but s's yaw rate is unobserved after the entry, so the heading change since the entry is unknown. -/
def blindTrace : Trace := straightTrace map0 [.greenArrow .left]

/-- `branch_1` (violated): a green right arrow alone; s drives straight through. -/
def branch1Trace : Trace := straightTrace map0 [.greenArrow .right]

/-- `branch_2` (compliant): a green right arrow alone; s turns right (−90°). -/
def branch2Trace : Trace := turnTrace (-1) [.greenArrow .right]

/-- `branch_3` (violated): a green U-turn arrow alone; s turns left by only 90°. -/
def branch3Trace : Trace := turnTrace 1 [.greenArrow .uTurn]

/-- `branch_4` (not_applicable): a green left arrow with a circular red: not an arrow alone; s drives straight through. -/
def branch4Trace : Trace := straightTrace map0 [.greenArrow .left, .circularRed]

/-- `branch_5` (violated): a green left arrow alone; the approach lane ends 4.4 m before the
    intersection, so at the entry s's footprint no longer overlaps it but did at the observation
    before; s drives straight through. -/
def branch5Trace : Trace := straightTrace mapGap [.greenArrow .left]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2300
  , witness "permit" permitTrace .compliant 1900
  , witness "idle" idleTrace .notApplicable 2300
  , witness "blind" blindTrace (.unknown []) 2300 ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .violated 2300
  , witness "branch_2" branch2Trace .compliant 1900
  , witness "branch_3" branch3Trace .violated 1900
  , witness "branch_4" branch4Trace .notApplicable 2300
  , witness "branch_5" branch5Trace .violated 2300 ]

end TrafficSpecWitness.NRS_484B_307_4a_o1
