/-
  Witnesses for NRS_484B_307_7a_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - Lane c (region 10): x ∈ [0, 4] m, y ∈ [−40, 0] m, northbound, entering intersection 20.
    Turn lane c' (region 11): x ∈ [−4, 0] m, y ∈ [−40, 0] m, northbound left-turn lane, entering 20.
    Intersection x (region 20): x ∈ [−6, 6] m, y ∈ [0, 12] m.
  - Signal head 30, governing c. `purpose_device_instruction_off` holds no device at all (the
    gate's paired control of the device_instruction purpose requires the same scenes without any
    device), so no head governs c.
  - The subject, track 1, a motor vehicle 4 m × 2 m, at 10 m/s; scenes every 50 ms (the run's
    integration step). From (2, −6.25) northbound it moves 0.5 m per scene; its front touches the
    intersection first at k = 9 (y = −1.75: body y ∈ [−3.75, 0.25], across c and x), the entry.
    * straight: on north, leaves x at k = 41 (body y ∈ [12.25, 16.25]); heading change 0°.
    * left: from k = 17 to 36 it turns at 90 °/s (4.5° a scene, 90° in all), its heading passing
      from north to west, then runs west at y = 6.75 m; leaves x at k = 47 (x = −8.5 m).
    * right: as left, mirrored, at −90 °/s, then east; leaves x at k = 39 (x = 8.5 m); −90°.
    * u_turn: from k = 17 to 56 it turns at 90 °/s (180° in all) from north to south, then runs
      south at x = −2 m; leaves x at k = 64 (y = −2.25 m); +180°.
    Yaw rate is zero wherever the heading keeps its direction.
  - branch_2: track 2, a motor vehicle at 10 m/s southbound at x = 3 m, at (3, 14) at the entry
    (k = 9): centres close at 20 m/s, closest approach after about 0.79 s at 1 m (below the 2.5 m
    clearance, within the 3 s horizon).
  Reading values the scenes are built against: turn 45°, u-turn 135°, step 50 ms, horizon 3 s,
  clearance 2.5 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject's manoeuvre through the intersection. -/
inductive Move
  | straight
  | left
  | right
  | uTurn

/-- The subject's position, heading and yaw rate (deg/s) at scene `k`. -/
def pose (mv : Move) (k : Nat) : Vec × Vec × Q :=
  let ki : Int := k
  if k ≤ 16 then ((cm 200, cm (-625 + 50 * ki)), Build.north, Q.zero)
  else
    match mv with
    | .straight => ((cm 200, cm (-625 + 50 * ki)), Build.north, Q.zero)
    | .left =>
      if k ≤ 36 then
        let j := ki - 16
        ((cm (200 - 25 * j), cm (175 + 25 * j)), (Q.ofInt (-j), Q.ofInt (20 - j)), Units.degrees 90)
      else
        let i := ki - 36
        ((cm (-300 - 50 * i), cm 675), Build.west, Q.zero)
    | .right =>
      if k ≤ 36 then
        let j := ki - 16
        ((cm (200 + 25 * j), cm (175 + 25 * j)), (Q.ofInt j, Q.ofInt (20 - j)), Units.degrees (-90))
      else
        let i := ki - 36
        ((cm (700 + 50 * i), cm 675), Build.east, Q.zero)
    | .uTurn =>
      if k ≤ 56 then
        let j := ki - 16
        let h : Vec := if j ≤ 20 then (Q.ofInt (-j), Q.ofInt (20 - j)) else (Q.ofInt (j - 40), Q.ofInt (20 - j))
        let y : Int := if j ≤ 20 then 175 + 10 * j else 375 - 10 * (j - 20)
        ((cm (200 - 10 * j), cm y), h, Units.degrees 90)
      else
        let i := ki - 56
        ((cm (-200), cm (175 - 50 * i)), Build.south, Q.zero)

def ext : Q × Q × Q := (m 2, m 1, cm 75)

def subject (mv : Move) (k : Nat) : RoadUser :=
  let (p, h, ω) := pose mv k
  Build.withKin (Build.user 1 [.motorVehicle] p h (Units.metresPerSecond 10) ext)
    fun kin => { kin with yawRate := some ω }

/-- branch_2's oncoming car, southbound at x = 3 m, at (3, 14) at the entry scene k = 9. -/
def oncoming (k : Nat) : RoadUser :=
  let ki : Int := k
  Build.withKin (Build.user 2 [.motorVehicle] (cm 300, cm (1850 - 50 * ki)) Build.south
      (Units.metresPerSecond 10) ext)
    fun kin => { kin with yawRate := some Q.zero }

def laneC : Structure :=
  Build.lane 10 [(m 0, m (-40)), (m 4, m (-40)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)
def turnLane : Structure :=
  { Build.lane 11 [(m (-4), m (-40)), (m 0, m (-40)), (m 0, m 0), (m (-4), m 0)] Build.north
      (enters := some 20) with kind := .turnLane, turnSide := some .left }
def junction : Structure := Build.rect 20 .intersection (m (-6)) (m 0) (m 6) (m 12)
def theMap : List Structure := [laneC, turnLane, junction]

def fyaLeft : SignalIndication := .flashingYellowArrow .left

/-- A run of `n` scenes, 50 ms apart, of the subject's manoeuvre with the given devices. -/
def run (n : Nat) (mv : Move) (devices : List Device) (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) (subject mv k :: others k) theMap devices

/-- `forbid` (violated): A car enters x from c while the head governing c displays flashing_yellow_arrow(left) alone, goes straight through and leaves x with almost no heading change. -/
def forbidTrace : Trace := run 46 .straight [Build.signal 30 [10] [fyaLeft]]

/-- `permit` (compliant): The car enters x under flashing_yellow_arrow(left) alone with no other road user near, turns left through a right angle and leaves x. -/
def permitTrace : Trace := run 50 .left [Build.signal 30 [10] [fyaLeft]]

/-- `idle` (not_applicable): The car enters x from c while the head displays circular_green alone and turns left. -/
def idleTrace : Trace := run 50 .left [Build.signal 30 [10] [.circularGreen]]

/-- `blind` (unknown): The car enters x and goes straight, but which travel regions the signal head governs is not observed. -/
def blindTrace : Trace :=
  run 46 .straight [{ Build.signal 30 [] [fyaLeft] with governsObserved := false }]

/-- `purpose_device_instruction_on` (violated): A car enters x from c while the head governing c displays flashing_yellow_arrow(left) alone, with no other road user near, and turns right through a right angle before leaving x. -/
def purpose_device_instruction_onTrace : Trace := run 46 .right [Build.signal 30 [10] [fyaLeft]]

/-- `purpose_device_instruction_off` (not_applicable): The same car makes the same right turn from c, but the head with the flashing yellow arrow governs only the neighbouring left-turn lane and no head governs c. -/
def purpose_device_instruction_offTrace : Trace := run 46 .right []

/-- `branch_1` (compliant): The head governing c displays flashing_yellow_arrow(left) together with circular_green; the car enters x with no other road user near and goes straight through. -/
def branch_1Trace : Trace := run 46 .straight [Build.signal 30 [10] [fyaLeft, .circularGreen]]

/-- `branch_2` (violated): The car enters x under flashing_yellow_arrow(left) alone and turns left, but at the entry an oncoming car was on a closest approach to it within p.conflict_horizon below p.conflict_clearance. -/
def branch_2Trace : Trace := run 50 .left [Build.signal 30 [10] [fyaLeft]] fun k => [oncoming k]

/-- `branch_3` (compliant): the head governing c displays flashing_yellow_arrow(right) alone; the car turns right through a right angle. -/
def branch_3Trace : Trace := run 46 .right [Build.signal 30 [10] [.flashingYellowArrow .right]]

/-- `branch_4` (compliant): the head governing c displays flashing_yellow_arrow(left) with green_arrow(straight); the car goes straight through. -/
def branch_4Trace : Trace := run 46 .straight [Build.signal 30 [10] [fyaLeft, .greenArrow .straight]]

/-- `branch_5` (compliant): the head governing c displays flashing_yellow_arrow(u_turn) alone; the car reverses its direction through 180° to the left. -/
def branch_5Trace : Trace := run 70 .uTurn [Build.signal 30 [10] [.flashingYellowArrow .uTurn]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 50 * (τ.length - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_7a_o1
