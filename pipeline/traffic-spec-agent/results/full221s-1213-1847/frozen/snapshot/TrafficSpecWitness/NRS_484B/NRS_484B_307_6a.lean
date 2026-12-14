/-
  Witnesses for NRS_484B_307_6a.

  Geometry (the witness's own figures, none of them in the rule):
  - lane 10: x ∈ [0, 50], y ∈ [0, 4], direction east, recorded as entering intersection 20;
  - roadway 11 (branches 2 and 3): x ∈ [0, 50], y ∈ [0, 8], recorded as a directed approach
    segment entering intersection 20;
  - intersection 20: x ∈ [50, 66], y ∈ [−6, 10];
  - head 30 governs lane 10, head 31 governs roadway 11.
  - s (track 1) is a motor vehicle heading east at y = 2, half-length 2 m, half-width 1 m.
  Four observations one second apart (t = 0, 1, 2, 3 s). Footprint overlap is closed: a body whose
  front reaches x = 50 overlaps both the carrier and the intersection.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_6a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneC : Structure :=
  Build.lane 10 [(m 0, m 0), (m 50, m 0), (m 50, m 4), (m 0, m 4)] Build.east (enters := some 20)

def roadwayC : Structure :=
  { Build.rect 11 .roadway (m 0) (m 0) (m 50) (m 8) with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }

def interX : Structure := Build.rect 20 .intersection (m 50) (m (-6)) (m 66) (m 10)

def car (xpos : Int) (speed : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m xpos, m 2) Build.east (Units.metresPerSecond speed) (m 2, m 1, m 1)

/-- A four-observation trace: s's position, the structures and the devices at observation k. -/
def mkTrace (pos : Nat → Int) (speed : Nat → Int) (structs : List Structure)
    (devs : Nat → List Device) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (pos k) (speed k)] structs (devs k)

def yellowThenRed (k : Nat) : List SignalIndication :=
  if k < 2 then [.circularYellow] else [.circularRed]

/-- s enters x at k = 2 (front reaching x = 50). -/
def latePos (k : Nat) : Int := [40, 45, 50, 55].getD k 55
/-- s enters x at k = 1. -/
def earlyPos (k : Nat) : Int := [44, 49, 54, 59].getD k 59
/-- s halts on c before x. -/
def haltPos (k : Nat) : Int := [40, 45, 47, 47].getD k 47

def constSpeed (_k : Nat) : Int := 5
def haltSpeed (k : Nat) : Int := if k < 2 then 5 else 0

/-- `forbid` (violated): s travels on lane c entering x; head g governing c shows circular_yellow alone, then circular_red; s's footprint first overlaps x at an observation at which g shows circular_red -/
def forbidTrace : Trace :=
  mkTrace latePos constSpeed [laneC, interX] fun k => [Build.signal 30 [10] (yellowThenRed k)]

/-- `permit` (compliant): as forbid, but s's footprint first overlaps x while g still shows circular_yellow -/
def permitTrace : Trace :=
  mkTrace earlyPos constSpeed [laneC, interX] fun k => [Build.signal 30 [10] (yellowThenRed k)]

/-- `idle` (not_applicable): g governing c shows circular_green throughout while s travels on c and enters x -/
def idleTrace : Trace :=
  mkTrace latePos constSpeed [laneC, interX] fun _ => [Build.signal 30 [10] [.circularGreen]]

/-- `blind` (unknown): as forbid, but g's state is not observed at the observation of s's entry into x -/
def blindTrace : Trace :=
  mkTrace latePos constSpeed [laneC, interX] fun k => [Build.signal 30 [10] (yellowThenRed k)]

/-- `branch_1` (compliant): g shows circular_yellow alone then circular_red; s halts before x and remains on c -/
def branch_1Trace : Trace :=
  mkTrace haltPos haltSpeed [laneC, interX] fun k => [Build.signal 30 [10] (yellowThenRed k)]

/-- `branch_2` (violated): the approach carrier is a roadway recorded as entering x (no lane);
    head 31 governing it shows yellow alone then red; s enters x on red. -/
def branch_2Trace : Trace :=
  mkTrace latePos constSpeed [roadwayC, interX] fun k => [Build.signal 31 [11] (yellowThenRed k)]

/-- `branch_3` (not_applicable): s is on lane 10 entering x (head 30, green throughout) and on the
    roadway 11 beneath it (head 31, yellow then red); the roadway is no approach carrier where an
    occupied lane enters x, so s entering x on head 31's red raises no duty. -/
def branch_3Trace : Trace :=
  mkTrace latePos constSpeed [laneC, roadwayC, interX] fun k =>
    [Build.signal 30 [10] [.circularGreen], Build.signal 31 [11] (yellowThenRed k)]

/-- `branch_4` (not_applicable): head 30 shows circular_yellow together with a green left arrow,
    then red; the yellow is not alone, and s enters x on red. -/
def branch_4Trace : Trace :=
  mkTrace latePos constSpeed [laneC, interX] fun k =>
    [Build.signal 30 [10] (if k < 2 then [.circularYellow, .greenArrow .left] else [.circularRed])]

/-- `branch_5` (compliant): s is on lane 10 entering x (head 30, yellow alone throughout) and on the
    roadway 11 beneath it (head 31, yellow then red); s enters x while head 30 still shows yellow:
    the duty is owed through the lane alone, so head 31's red is not read. -/
def branch_5Trace : Trace :=
  mkTrace latePos constSpeed [laneC, roadwayC, interX] fun k =>
    [Build.signal 30 [10] [.circularYellow], Build.signal 31 [11] (yellowThenRed k)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_6a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_6a
