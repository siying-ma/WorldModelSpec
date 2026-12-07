/-
  Witnesses for NRS_484B_253_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - intersection 10: the square (-10,-10)–(10,10);
  - lane 11: the northbound approach x ∈ [0,4], y ∈ [-60,-10], direction north, entering 10;
  - lane 12: the southbound approach x ∈ [-4,0], y ∈ [10,60], direction south, entering 10.
  Bodies: half-length 2.3 m, half-width 1 m. Five instants 50 ms apart (t = 0 … 200 ms).
  - s (track 1) drives north on lane 11 at 10 m/s: y = -25, -20, -15, -12.5 (lane only) and
    -11.5 at t = 200, where its front reaches y = -9.2 and it enters the intersection.
  - v (track 2) comes south on lane 12 (y = 13 at t = 0, lane only; y = 11 at t = 50, over the
    edge: its entry into the intersection), is within the intersection at t = 100, 150, and at
    t = 200 sits at (0,0) heading (0.6,-0.8) (to the south-east, turning left) at 5 m/s with a
    yaw rate of 10 deg/s. Relative to s its centre closes from (-2, 11.5) at (3,-14) m/s: the
    closest approach is ≈ 0.45 m, ≈ 0.8 s ahead.
  - v's heading change since its entry is about half a degree, so the composed signalling rule is
    not engaged for v (complied with); v's path length grows by 14 m in all.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 230, m 1, cm 75)

def structures : List Structure :=
  [ Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10)
  , Build.lane 12 [(m (-4), m 10), (m 0, m 10), (m 0, m 60), (m (-4), m 60)] Build.south
      (enters := some 10) ]

/-- s's position along lane 11 at instant k. -/
def sY (k : Nat) : Q :=
  match k with
  | 0 => m (-25) | 1 => m (-20) | 2 => m (-15) | 3 => cm (-1250) | _ => cm (-1150)

def subjectAt (k : Nat) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 2, sY k) Build.north (Units.metresPerSecond 10) body)
    fun kn => { kn with yawRate := some Q.zero }

/-- v at instant k, with its turn indicator and arm signal. -/
def turnerAt (k : Nat) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  let u : RoadUser := match k with
    | 0 => Build.user 2 [.motorVehicle] (m (-2), m 13) Build.south (Units.metresPerSecond 5) body (some (m 0))
    | 1 => Build.user 2 [.motorVehicle] (m (-2), m 11) Build.south (Units.metresPerSecond 5) body (some (m 2))
    | 2 => Build.user 2 [.motorVehicle] (m 0, m 2) Build.south (Units.metresPerSecond 5) body (some (m 12))
    | 3 => Build.user 2 [.motorVehicle] (m 0, m 1) Build.south (Units.metresPerSecond 5) body (some (m 13))
    | _ => Build.user 2 [.motorVehicle] (m 0, m 0) (Units.ratio 3 5, Units.ratio (-4) 5)
             (Units.metresPerSecond 5) body (some (m 14))
  let yaw : Q := if k ≥ 4 then Units.degrees 10 else Q.zero
  Build.withSignals (Build.withKin u fun kn => { kn with yawRate := some yaw })
    fun sg => { sg with turnIndicator := some ind, handSignal := some hand }

/-- The turning scene: s enters the intersection at t = 200 while v turns left in it; `ind k` and
    `hand k` are v's signals at instant k. -/
def turnTrace (ind : Nat → TurnIndicatorState) (hand : Nat → HandSignal) : Trace :=
  Build.trace 5 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [subjectAt k, turnerAt k (ind k) (hand k)] structures []

/-- `forbid` (violated): v has waited within intersection x showing its left indicator and now turns left (yaw rate to the left); s approaches from the opposite direction and enters x on a path that brings their centres within the conflict clearance within the conflict horizon. -/
def forbidTrace : Trace :=
  turnTrace (fun k => if k ≥ 2 then .left else .off) (fun _ => .noSignal)

/-- `permit` (compliant): s enters x from its approach; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [subjectAt k] structures []

/-- `idle` (not_applicable): s drives along a road segment and enters no intersection during the recording. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1)
      [ Build.withKin (Build.user 1 [.motorVehicle] (m 2, Q.add (m (-50)) (m (Int.ofNat k)))
          Build.north (Units.metresPerSecond 10) body) fun kn => { kn with yawRate := some Q.zero } ]
      structures []

/-- `blind` (unknown): As in forbid, but v's yaw rate is not observed, so whether it is making its left turn is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): as forbid, but v's left indicator shows only while it is on its approach
    lane, before its entry, and is off within the intersection. -/
def branch1Trace : Trace :=
  turnTrace (fun k => if k == 0 then .left else .off) (fun _ => .noSignal)

/-- `branch_2` (violated): as forbid, with no indicator; v gives a left arm signal on its approach
    lane only. -/
def branch2Trace : Trace :=
  turnTrace (fun _ => .off) (fun k => if k == 0 then .left else .noSignal)

/-- `branch_3` (violated): as forbid, with no indicator; v gives a left arm signal within the
    intersection only. -/
def branch3Trace : Trace :=
  turnTrace (fun _ => .off) (fun k => if k ≥ 2 then .left else .noSignal)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 200)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated ]

end TrafficSpecWitness.NRS_484B_253_o2
