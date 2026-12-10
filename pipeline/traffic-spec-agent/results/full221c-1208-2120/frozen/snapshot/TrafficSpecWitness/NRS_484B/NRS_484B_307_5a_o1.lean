/-
  Witnesses for NRS_484B_307_5a_o1.

  Geometry (the witness's own figures, nowhere in the rule):
  - intersection 1: the square x, y ∈ [-15, 15] m;
  - lane 2: the northbound approach x ∈ [2, 8] m, y ∈ [-80, -15] m, entering intersection 1;
  - signal head 1 governs lane 2 (in `branch_2` the intersection only) and shows the states given
    per scene.
  - Car 1 (motor vehicle, 4 m × 2 m) sampled every 50 ms at 10 m/s. It drives north along x = 5 m
    from y = -30 m; its footprint first touches the intersection at k = 26 (y = -17 m), the entry.
    Straight: it keeps north and leaves the intersection at k = 95 (y = 17.5 m), yaw rate zero
    throughout (heading change 0°). Right turn: from (5, -5) at k = 50 it follows a 6 m arc about
    (11, -5) to (11, 1) at k = 70, yaw rate -90 °/s for those twenty samples (heading change about
    -90°, far beyond the 45° turn bound), then drives east and leaves the intersection at k = 83
    (x = 17.5 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

/-- The rational `a / b`. -/
def qd (a b : Int) : Q := Q.div (Q.ofInt a) (Q.ofInt b)

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.rect 1 .intersection (m (-15)) (m (-15)) (m 15) (m 15)
  , Build.lane 2 [(m 2, m (-80)), (m 8, m (-80)), (m 8, m (-15)), (m 2, m (-15))] Build.north
      (enters := some 1) ]

/-- Position, heading and yaw rate of car 1 at sample `k`, turning right or going straight. -/
def pose (turn : Bool) (k : Nat) : Vec × Vec × Q :=
  if !turn || k ≤ 50 then
    ((m 5, Q.add (m (-30)) (qd (Int.ofNat k) 2)), Build.north, Units.degrees 0)
  else if k ≤ 70 then
    let j : Int := Int.ofNat (k - 50)
    let d : Int := 400 + j * j
    ((qd (2000 + 17 * j * j) d, qd (240 * j - 2000 - 5 * j * j) d),
     (qd (40 * j) d, qd (400 - j * j) d), Units.degrees (-90))
  else
    ((Q.add (m 11) (qd (Int.ofNat (k - 70)) 2), m 1), Build.east, Units.degrees 0)

def car (turn : Bool) (k : Nat) : RoadUser :=
  let (p, h, yaw) := pose turn k
  Build.withKin (Build.user 1 [.motorVehicle] p h (Units.metresPerSecond 10) (m 2, m 1, m 1))
    fun kin => { kin with yawRate := some yaw }

def samples (turn : Bool) : Nat := if turn then 91 else 100

def mkTrace (turn : Bool) (governs : List RegionId) (shows : Nat → List SignalIndication) : Trace :=
  Build.trace (samples turn) 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [car turn k] structures [Build.signal 1 governs (shows k)]

def arrowAlone : Nat → List SignalIndication := fun _ => [.greenArrow .straight]

/-- `forbid` (violated): Car s enters the intersection while the head governing its approach shows a green straight-through arrow alone, turns right and leaves with a heading change of about minus ninety degrees. -/
def forbidTrace : Trace := mkTrace true [2] arrowAlone

/-- `permit` (compliant): The same entry; s drives straight through and leaves with a heading change near zero. -/
def permitTrace : Trace := mkTrace false [2] arrowAlone

/-- `idle` (not_applicable): The head governing s's approach shows circular_green alone as s enters; s turns right and leaves. -/
def idleTrace : Trace := mkTrace true [2] fun _ => [.circularGreen]

/-- `blind` (unknown): As forbid, but s's yaw rate is unobserved after the entry. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): the head shows the green straight-through arrow with a circular red
    beside it, not alone; s turns right and leaves. -/
def branch1Trace : Trace := mkTrace true [2] fun _ => [.greenArrow .straight, .circularRed]

/-- `branch_2` (not_applicable): the head shows the arrow alone but governs only the intersection,
    not the lane s approaches in; s turns right and leaves. -/
def branch2Trace : Trace := mkTrace true [1] arrowAlone

/-- `branch_3` (violated): the head shows the arrow alone up to the observation before the entry and
    a circular red from the entry on; s turns right and leaves. -/
def branch3Trace : Trace :=
  mkTrace true [2] fun k => if k ≤ 25 then [.greenArrow .straight] else [.circularRed]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 4950)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_5a_o1
