/-
  Witnesses for NRS_484B_307_4a_o1.

  Geometry (all figures the witness's own; none appears in the rule):
  - intersection 10: the square x, y ∈ [−10, 10] m;
  - lane 20 (northbound, approach to 10): x ∈ [0, 4], y ∈ [−60, −10];
  - signal head 30 governing lane 20, its indications varying by witness;
  - vehicle 1 (motor vehicle, half-extent 2 × 1 × 1 m), 10 m/s, sampled every 50 ms (20 Hz, the
    run's step bound), 100 scenes.
  Motion: northbound in lane 20 from y = −16 (entry into 10 at k = 8, centre y = −12, its footprint
  overlapping lane 20 there). Straight: on to y = 34, leaving 10 at k = 57, heading change 0°.
  Left / right turn: from k = 33 to 50 the heading rotates 90° (yaw rate ±100°/s, 18 samples of
  5°), then the vehicle runs west (left, leaving at k = 61) or east (right, leaving at k = 53):
  heading change ±90°, clear of the 45° bound. U-turn: 36 samples of 5° (180°, clear of the 135°
  bound) from k = 33 to 68, then south at x = −4.12, leaving at k = 93.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xInt : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneC : Structure :=
  Build.lane 20 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north
    (enters := some 10)

def head (shows : List SignalIndication) : Device := Build.signal 30 [20] shows

/-- Position, heading and yaw rate of the vehicle at scene `k`. `turn`: 0 straight, 1 left 90°,
    −1 right 90°, 2 U-turn to the left. -/
def pose (turn : Int) (k : Nat) : Vec × Vec × Q :=
  let ki : Int := k
  if turn == 0 || k ≤ 32 then
    ((m 2, cm (-1600 + 50 * ki)), Build.north, Units.degrees 0)
  else if turn == 2 then
    if k ≤ 68 then
      let j : Int := ki - 32
      if j ≤ 18 then
        ((cm (200 - 17 * j), cm (17 * j)), (Q.ofInt (-j), Q.ofInt (18 - j)), Units.degrees 100)
      else
        let l : Int := j - 18
        ((cm (-106 - 17 * l), cm (306 - 17 * l)), (Q.ofInt (-(18 - l)), Q.ofInt (-l)), Units.degrees 100)
    else
      let i : Int := ki - 68
      ((cm (-412), cm (-50 * i)), Build.south, Units.degrees 0)
  else
    if k ≤ 50 then
      let j : Int := ki - 32
      ((cm (200 - turn * 50 * j), cm (50 * j)), (Q.ofInt (-(turn * j)), Q.ofInt (18 - j)),
        Units.degrees (turn * 100))
    else
      let i : Int := ki - 50
      ((cm (200 - turn * 900 - turn * 50 * i), m 9), (Q.ofInt (-turn), Q.ofInt 0), Units.degrees 0)

def vehicle (turn : Int) (k : Nat) : RoadUser :=
  let (p, h, w) := pose turn k
  Build.withKin (Build.user 1 [.motorVehicle] p h (Units.metresPerSecond 10) (m 2, m 1, m 1))
    (fun kin => { kin with yawRate := some w })

def run (turn : Int) (devs : List Device) : Trace :=
  Build.trace 100 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [vehicle turn k] [xInt, laneC] devs

/-- `forbid` (violated): head g governing left-turn lane c of intersection x shows green_arrow(left) alone; s (vehicle) enters x from c, proceeds straight through and leaves x with a heading change of nearly zero. -/
def forbidTrace : Trace := run 0 [head [.greenArrow .left]]

/-- `permit` (compliant): as in forbid, but s turns left through x and leaves it with a heading change of about a right angle to the left; no other road user is in the scene. -/
def permitTrace : Trace := run 1 [head [.greenArrow .left]]

/-- `idle` (not_applicable): head g governing c shows circular_green (beside a left arrow: not an arrow alone) at s's entry into x; s proceeds straight through x and leaves it. -/
def idleTrace : Trace := run 0 [head [.circularGreen, .greenArrow .left]]

/-- `blind` (unknown): as in forbid, but s's yaw rate is not observed during its passage through x. -/
def blindTrace : Trace := run 0 [head [.greenArrow .left]]

/-- `branch_1` (compliant): head g governing right-turn lane c shows green_arrow(right) alone at s's entry; s turns right and leaves x with a heading change of about a right angle to the right. -/
def branch_1Trace : Trace := run (-1) [head [.greenArrow .right]]

/-- `branch_2` (violated): head g governing lane c shows green_arrow(right) alone at s's entry; s turns left through x and leaves it. -/
def branch_2Trace : Trace := run 1 [head [.greenArrow .right]]

/-- `branch_3` (compliant): head g shows green_arrow(u_turn) alone; s makes a U-turn (180° left) and leaves x. -/
def branch_3Trace : Trace := run 2 [head [.greenArrow .uTurn]]

/-- `branch_4` (compliant): head g shows green_arrow(left) and green_arrow(straight), no circular indication; s proceeds straight through x. -/
def branch_4Trace : Trace := run 0 [head [.greenArrow .left, .greenArrow .straight]]

/-- `purpose_device_instruction_on` (violated): as in forbid: head g showing green_arrow(left) alone governs s's approach lane and s proceeds straight through x. -/
def purpose_device_instruction_onTrace : Trace := run 0 [head [.greenArrow .left]]

/-- `purpose_device_instruction_off` (not_applicable): the same scenes as purpose_device_instruction_on with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace := run 0 []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o1"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_4a_o1
