/-
  Witnesses for NRS_484B_307_4a_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - lane 1: an east-bound approach lane, x ∈ [-60, 0], y ∈ [0, 4], recorded as entering
    intersection 2;
  - intersection 2: the square x ∈ [0, 20], y ∈ [-8, 12];
  - head 1: a traffic signal governing lane 1, its display fixed for the whole trace;
  - track 1 (s): a motor vehicle, 4 m × 2 m, 0.5 m per scene; scenes every 50 ms (the run's
    integration step).
  Straight passage (`straightTrace`, 62 scenes): s at x = -6.25 + 0.5k, y = 2; its front reaches
  the intersection at k = 9 (entry, its body over lane 1 and the intersection) and its rear clears
  it at k = 57 (leaving); it yaws at 20 deg/s at k = 20 and 21 (heading turned by about 2 deg),
  so the heading change since entry at the leaving is 2 deg.
  Left turn (`turnTrace N`): as above up to k = 13, then N scenes along a quadratic arc to
  (7.25, 9), heading turning left each scene, at a constant yaw rate; then northward 0.5 m per
  scene, its rear clearing the intersection 11 scenes after the arc (y = 14.5). N = 22 at 80 deg/s
  makes 88 deg; N = 17 at 100 deg/s makes 85 deg. The yaw is non-zero only strictly between the
  entry and the leaving.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 1
def junctionId : RegionId := 2
def headId : DeviceId := 1

def approachLane : Structure :=
  Build.lane laneId [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east
    (enters := some junctionId)
def junction : Structure := Build.rect junctionId .intersection (m 0) (m (-8)) (m 20) (m 12)

def head (shows : List SignalIndication) : Device := Build.signal headId [laneId] shows

def body : Q × Q × Q := (m 2, m 1, cm 75)
def speed : Q := Units.metresPerSecond 10
def dt : Q := Units.milliseconds 50

def car (pos heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos heading speed body) fun k => { k with yawRate := some yaw }

def sceneOf (t : Timestamp) (u : RoadUser) (shows : List SignalIndication) : Scene :=
  Build.scene t (some 1) [u] [approachLane, junction] [head shows]

/-- Straight through, a 2 deg heading change between entry (k = 9) and leaving (k = 57). -/
def straightTrace (shows : List SignalIndication) : Trace :=
  Build.trace 62 0 dt fun k t =>
    let pos : Vec := (cm (-625 + 50 * (k : Int)), m 2)
    let heading : Vec :=
      if k ≤ 19 then Build.east else if k == 20 then (m 1000, m 17) else (m 1000, m 35)
    let yaw : Q := if k == 20 || k == 21 then Units.degrees 20 else Q.zero
    sceneOf t (car pos heading yaw) shows

/-- A left turn: entry at k = 9, `n` scenes of turning at `rate` (k = 14 … 13 + n), leaving at
    k = 24 + n. -/
def turnTrace (n : Nat) (final : Vec) (rate : Q) (shows : List SignalIndication) : Trace :=
  Build.trace (29 + n) 0 dt fun k t =>
    let u : RoadUser :=
      if k ≤ 13 then car (cm (-625 + 50 * (k : Int)), m 2) Build.east Q.zero
      else if k ≤ 13 + n then
        let i : Nat := k - 13
        let τ : Q := Units.ratio (i : Int) n
        let x : Q := Q.add (cm 25) (Q.mul (m 7) (Q.sub (Q.mul (Q.ofInt 2) τ) (Q.mul τ τ)))
        let y : Q := Q.add (m 2) (Q.mul (m 7) (Q.mul τ τ))
        let heading : Vec := if i < n then (m ((n : Int) - (i : Int)), m (i : Int)) else final
        car (x, y) heading rate
      else
        let j : Nat := k - 13 - n
        car (cm 725, Q.add (m 9) (cm (50 * (j : Int)))) final Q.zero
    sceneOf t u shows

def leftAlone : List SignalIndication := [.greenArrow .left]

/-- `forbid` (violated): head g governing s's approach lane displays green_arrow(left) alone at s's entry into x; s goes straight through and leaves x with a heading change of 2 deg since entry -/
def forbidTrace : Trace := straightTrace leftAlone

/-- `permit` (compliant): as forbid, but s turns left and leaves x with a heading change of 88 deg -/
def permitTrace : Trace := turnTrace 22 (m 1, m 28) (Units.degrees 80) leftAlone

/-- `idle` (not_applicable): g displays circular_green alone at s's entry into x; s goes straight through and leaves x -/
def idleTrace : Trace := straightTrace [.circularGreen]

/-- `blind` (unknown): as forbid, but s's kin.yaw_rate is not observed after its entry -/
def blindTrace : Trace := straightTrace leftAlone

/-- `branch_1` (violated): g displays green_arrow(right) alone at s's entry into x; s turns left and leaves x with a heading change of 85 deg -/
def branch_1Trace : Trace := turnTrace 17 (m 1, m 11) (Units.degrees 100) [.greenArrow .right]

/-- `branch_2` (violated): g displays green_arrow(u_turn) alone at s's entry into x; s turns left by
    88 deg, short of a reversal, and leaves x -/
def branch_2Trace : Trace := turnTrace 22 (m 1, m 28) (Units.degrees 80) [.greenArrow .uTurn]

/-- `branch_3` (not_applicable): g displays green_arrow(left) together with circular_green (the
    arrow is not alone) at s's entry into x; s goes straight through and leaves x -/
def branch_3Trace : Trace := straightTrace [.greenArrow .left, .circularGreen]

def lastTs (τ : Trace) : Timestamp := (τ.getLast?.map (·.t)).getD 0

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastTs τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_4a_o1
