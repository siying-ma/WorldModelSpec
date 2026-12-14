/-
  Witnesses for LVMC_11_60_090.

  Geometry (metres, +x east, +y north). A street runs east: lane 10 (x −20…20, y 0…4), the
  intersection 30 (x 20…30, y −10…10), lane 11 (x 30…60, y 0…4), a second intersection 31
  (x 60…70, y −10…10) and lane 13 (x 70…100, y 0…4). Lane 12 (x −20…20, y 4…8) lies beside lane 10.
  The taxicab stand 20 is a curb zone of kind taxicab_stand (x −10…0, y −2…1). The sign 100 is a
  right_turn_only regulatory sign with an unrestricted legend (`conditions := some {}`), governing
  lane 10 (lane 12 in `idle`, none in `purpose_device_instruction_off`).

  The cab (track 1, half-length 2 m, half-width 1 m) has its centre on y = 1.5 and moves east at
  10 m/s, sampled every 50 ms (the run's step bound): centre x = −4 + 0.5·k at observation k. It
  leaves the stand at k = 13 (on lane 10, under the sign), enters intersection 30 at k = 44 and leaves
  it at k = 73 going straight (k = 71 after the right turn, whose rotated body is shorter along x).
  Its yaw rate is 2 deg/s for k = 48…67 going straight (+2 deg since entry) and −80 deg/s for
  k = 48…69 turning right (−88 deg since entry); zero elsewhere. Its heading is an exact rational
  unit vector that changes at every observation with a non-zero yaw rate (the trace lint requires
  it) and is constant otherwise. Windows judge k = 60…79 (t = 3000…3950 ms).
  `branch_1` drives on to intersection 31 (left at k = 151) straight; judged k = 140…159.
  `branch_2` turns right at 30, drives on to x = 35.5 (k = 79), then heads back west at 10 m/s,
  re-enters 30 at k = 86 and leaves it at k = 115 going straight; judged k = 110…119.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_090
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_090

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneA : Structure := Build.rect 10 .lane (m (-20)) (m 0) (m 20) (m 4)
def laneB : Structure := Build.rect 11 .lane (m 30) (m 0) (m 60) (m 4)
def laneOther : Structure := Build.rect 12 .lane (m (-20)) (m 4) (m 20) (m 8)
def laneC : Structure := Build.rect 13 .lane (m 70) (m 0) (m 100) (m 4)
def stand : Structure :=
  { Build.rect 20 .curbZone (m (-10)) (m (-2)) (m 0) (m 1) with curbKind := some .taxicabStand }
def junction1 : Structure := Build.rect 30 .intersection (m 20) (m (-10)) (m 30) (m 10)
def junction2 : Structure := Build.rect 31 .intersection (m 60) (m (-10)) (m 70) (m 10)

def structures : List Structure := [laneA, laneB, laneOther, laneC, stand, junction1, junction2]

/-- The right_turn_only sign, unrestricted legend, governing `gov`. -/
def turnSign (gov : List RegionId) : Device :=
  { Build.sign 100 .regulatorySign gov with code := some .rightTurnOnly, conditions := some {} }

/-- The cab at centre x `px`, heading `h`, with yaw rate `yaw` (deg/s). -/
def cab (px : Q) (h : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.taxicab] (px, cm 150) h (Units.metresPerSecond 10) (m 2, m 1, cm 75))
    (fun kn => { kn with yawRate := some yaw })

/-- Centre x eastbound: −4 m + 0.5 m per observation. -/
def eastX (k : Nat) : Q := cm (50 * (k : Int) - 400)

def straightYaw (k : Nat) : Q := if 48 ≤ k ∧ k ≤ 67 then Units.degrees 2 else Q.zero
def rightYaw (k : Nat) : Q := if 48 ≤ k ∧ k ≤ 69 then Units.degrees (-80) else Q.zero

/-- The exact rational unit vector at angle 2·atan t from east (left positive). -/
def rot (t : Q) : Vec :=
  let one := Units.ratio 1 1
  let d := Q.add one (Q.mul t t)
  (Q.div (Q.sub one (Q.mul t t)) d, Q.div (Q.add t t) d)

/-- Headings that turn with the yaw rate: a little left while going straight (k = 48…67), and
    right while turning (k = 48…69), constant otherwise. -/
def straightHead (k : Nat) : Vec :=
  if k < 48 then Build.east else rot (Units.ratio (Int.ofNat (min (k - 47) 20)) 1000)
def rightHead (k : Nat) : Vec :=
  if k < 48 then Build.east else rot (Units.ratio (-(Int.ofNat (min (k - 47) 22))) 25)

/-- A trace of `n` observations 50 ms apart. -/
def drive (n : Nat) (px : Nat → Q) (h : Nat → Vec) (yaw : Nat → Q) (devs : List Device) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [cab (px k) (h k) (yaw k)] structures devs
      (assumptions := [("asm.within_city_limits", true)])

/-- `forbid` (violated): A taxicab leaves a taxicab_stand curb zone while a right_turn_only sign governs its lane, drives to the next intersection and goes straight through, leaving it with a heading change of 2 degrees. -/
def forbidTrace : Trace := drive 80 eastX straightHead straightYaw [turnSign [10]]

/-- `permit` (compliant): The same cab turns right at that first intersection, leaving it with a heading change of minus 88 degrees. -/
def permitTrace : Trace := drive 80 eastX rightHead rightYaw [turnSign [10]]

/-- `idle` (not_applicable): The cab leaves the stand where no sign governs any region it occupies, and goes straight at the next intersection. -/
def idleTrace : Trace := drive 80 eastX straightHead straightYaw [turnSign [12]]

/-- `blind` (unknown): The cab leaves the signed stand and passes the first intersection with its yaw rate unrecorded while in it. -/
def blindTrace : Trace := drive 80 eastX straightHead straightYaw [turnSign [10]]

/-- `branch_1` (not_applicable): The cab turns right at the first intersection after the signed stand, then goes straight through a second intersection: the second is not the first. -/
def branch_1Trace : Trace := drive 160 eastX rightHead rightYaw [turnSign [10]]

/-- Centre x for `branch_2`: east to 35.5 m at k = 79, then back west 0.5 m per observation. -/
def returnX (k : Nat) : Q := if k ≤ 79 then eastX k else cm (3550 - 50 * ((k : Int) - 79))

/-- `branch_2` (not_applicable): The cab turns right at the first intersection after the signed
    stand, comes back and re-enters that intersection, and leaves it going straight: its occupancy
    of an intersection has risen twice since it left the stand. -/
def branch_2Trace : Trace :=
  drive 120 returnX (fun k => if k ≤ 79 then rightHead k else Build.west) rightYaw [turnSign [10]]

/-- `purpose_device_instruction_on` (violated): The cab leaves the stand while a right_turn_only sign governs its lane and goes straight through the first intersection. -/
def purpose_device_instruction_onTrace : Trace :=
  drive 80 eastX straightHead straightYaw [turnSign [10]]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the sign: the cab goes straight through the first intersection. -/
def purpose_device_instruction_offTrace : Trace :=
  drive 80 eastX straightHead straightYaw []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (3000, 3950)) : Scenario :=
  { name := name
    rule := "LVMC_11_60_090"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .notApplicable (window := some (7000, 7950))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (5500, 5950))
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_60_090
