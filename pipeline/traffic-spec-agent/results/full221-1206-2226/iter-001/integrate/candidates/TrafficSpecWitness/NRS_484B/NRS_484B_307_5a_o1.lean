/-
  Witnesses for NRS_484B_307_5a_o1.

  Geometry (the witness's own figures, nowhere in the rule): intersection x (region 10) is the
  square from (-10, -10) to (10, 10) m; approach lane c (region 1) runs north from y = -60 to the
  intersection edge y = -10, between x = 0 and x = 5, and enters x. Signal head 100 governs c.
  The car (track 1, a motor vehicle, half-length 2 m, half-width 1 m) is sampled every 50 ms (the
  run's step bound) and moves 0.5 m per sample.
  - Turning traces (52 scenes, 0 … 2550 ms): northbound at x = 2.5 from y = -20 (scenes 0 … 19, no
    yaw); its front touches x at scene 16 (800 ms: the entry). Scenes 20 … 39 turn through a right
    angle at 90 deg/s (left) or -90 deg/s (right), the heading vector stepping from north to west or
    east; scenes 40 … 51 run straight west (east) and the body clears x at scene 49 (2450 ms: the
    leave), with a heading change of +90 deg (left) or -90 deg (right) since the entry, double the
    45 deg turn bound.
  - Straight trace (72 scenes): northbound at x = 2.5 throughout, no yaw; enters x at scene 16 and
    leaves it at scene 65 (3250 ms) with no heading change.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Approach lane c, northbound, entering intersection 10. -/
def laneC : Structure :=
  Build.lane 1 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-10)), (m 0, m (-10))] Build.north
    (enters := some 10)

/-- Intersection x. -/
def interX : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)

/-- The signal heads governing c. -/
def arrowAlone : Device := Build.signal 100 [1] [.greenArrow .straight]
def ballGreen : Device := Build.signal 100 [1] [.circularGreen]
def arrowAndBall : Device := Build.signal 100 [1] [.greenArrow .straight, .circularGreen]

/-- The car at a pose, with its yaw rate (deg/s). -/
def car (pos heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 10) (m 2, m 1, cm 75))
    fun kn => { kn with yawRate := some yaw }

/-- Pose of scene `k` of a turn: `side` 1 turns left, -1 turns right. -/
def turnPose (side : Int) (k : Nat) : Vec × Vec × Q :=
  let ki : Int := Int.ofNat k
  if k < 20 then ((cm 250, cm (-2000 + 50 * ki)), Build.north, Units.degrees 0)
  else if k < 40 then
    let j := ki - 19
    let dx := if side == 1 then -50 * j else 25 * j
    ((cm (250 + dx), cm (-1000 + 50 * j)), (Q.ofInt (-side * j), Q.ofInt (20 - j)), Units.degrees (90 * side))
  else
    let i := ki - 39
    ((cm (-750 * side - 50 * side * i), Q.zero), (Q.ofInt (-side), Q.zero), Units.degrees 0)

def turnTrace (side : Int) (devs : List Device) : Trace :=
  Build.trace 52 0 (Units.milliseconds 50) fun k t =>
    let p := turnPose side k
    Build.scene t (some 1) [car p.1 p.2.1 p.2.2] [laneC, interX] devs

def straightTrace (devs : List Device) : Trace :=
  Build.trace 72 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [car (cm 250, cm (-2000 + 50 * Int.ofNat k)) Build.north (Units.degrees 0)]
      [laneC, interX] devs

/-- `forbid` (violated): A car on approach lane c enters intersection x while the head governing c displays green_arrow(straight) only; it turns left through a right angle and leaves x: its heading change since entry exceeds p.turn_heading_min to the left. -/
def forbidTrace : Trace := turnTrace 1 [arrowAlone]

/-- `permit` (compliant): The same car enters x under green_arrow(straight) alone and leaves x on the far side with almost no heading change. -/
def permitTrace : Trace := straightTrace [arrowAlone]

/-- `idle` (not_applicable): The car enters x while the head governing c displays circular_green, turns right and leaves x. -/
def idleTrace : Trace := turnTrace (-1) [ballGreen]

/-- `blind` (unknown): The car enters x from c and turns left, but which travel regions the signal head governs is not observed. -/
def blindTrace : Trace := turnTrace 1 [arrowAlone]

/-- `purpose_device_instruction_on` (violated): A car on approach lane c, governed by a head displaying green_arrow(straight) alone at its entry, enters x and turns right through a right angle before leaving x. -/
def purpose_device_instruction_onTrace : Trace := turnTrace (-1) [arrowAlone]

/-- `purpose_device_instruction_off` (not_applicable): The same car makes the same right turn through x from c, but no head governs c (the paired control holds the same scenes with no device at all). -/
def purpose_device_instruction_offTrace : Trace := turnTrace (-1) []

/-- `branch_1` (violated): The car enters x under green_arrow(straight) alone and turns right through a right angle before leaving x. -/
def branch_1Trace : Trace := turnTrace (-1) [arrowAlone]

/-- `branch_2` (not_applicable): the head governing c displays green_arrow(straight) together with
    circular_green, not the arrow alone; the car turns right through x. -/
def branch_2Trace : Trace := turnTrace (-1) [arrowAndBall]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o1"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_5a_o1
