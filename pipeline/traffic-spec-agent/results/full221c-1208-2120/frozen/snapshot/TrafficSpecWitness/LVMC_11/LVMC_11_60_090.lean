/-
  Witnesses for LVMC_11_60_090.

  Geometry (metres, +x east, +y north), every figure the witness's own:
    region 1  curb zone, kind taxicab_stand: x 0..12, y -5..-3 (south curb of the approach);
    region 2  lane L1, eastbound, x 0..30, y -4..0, enters intersection 3;
    region 3  intersection X1: x 30..40, y -10..10;
    region 4  lane L2, eastbound exit of X1, x 40..70, y -4..0, enters no intersection;
    region 5  lane L3, southbound exit of X1 (the right turn), x 30..34, y -25..-10; it enters no
              intersection, except in `branch_1`, where it enters intersection 6;
    region 6  intersection X2 (branch_1 only): x 24..40, y -35..-25.5.
    device 1  regulatory sign right_turn_only governing L1 (in `branch_2`, governing X1 instead);
    device 2  regulatory sign right_turn_only governing L3 (branch_1 only).
  The taxicab (track 1) is 4 m long and 2 m wide, at 10 m/s, sampled every 50 ms (the reading's
  step is 50 ms). It starts at (6.25, -3) in the stand heading east and moves 0.5 m per scene:
    k = 16  its footprint leaves the stand;
    k = 44  it enters X1 (its rear still in L1, the governed lane that enters X1);
  straight on: k = 72 it leaves X1 eastward, its yaw rate zero throughout: heading change 0 deg,
    above -45 deg by 45 deg: violated.
  right turn: at k = 49..56 its heading turns step by step (rational unit vectors) from east to
    south, its yaw rate -225 deg/s there (8 samples of 50 ms: -90 deg), zero elsewhere; then south
    along x = 32.25; it leaves X1 southward at k = 68: heading change -90 deg, below -45 deg by
    45 deg: compliant.
  branch_1: the right turn, then straight south along L3 into X2 (entered at k = 91, left at
    k = 118); the window covers k = 91..127 only, so the judged leaving is that of X2, which is not
    the first intersection after the stand.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_090
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_090

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def stand : Structure :=
  { Build.rect 1 .curbZone (m 0) (m (-5)) (m 12) (m (-3)) with curbKind := some .taxicabStand }
def laneL1 : Structure := Build.lane 2 (box (m 0) (m (-4)) (m 30) (m 0)) Build.east (enters := some 3)
def interX1 : Structure := Build.rect 3 .intersection (m 30) (m (-10)) (m 40) (m 10)
def laneL2 : Structure := Build.lane 4 (box (m 40) (m (-4)) (m 70) (m 0)) Build.east (entersNone := true)
def laneL3 : Structure := Build.lane 5 (box (m 30) (m (-25)) (m 34) (m (-10))) Build.south (entersNone := true)
def laneL3toX2 : Structure := Build.lane 5 (box (m 30) (m (-25)) (m 34) (m (-10))) Build.south (enters := some 6)
def interX2 : Structure := Build.rect 6 .intersection (m 24) (m (-35)) (m 40) (cm (-2550))

def structures : List Structure := [stand, laneL1, interX1, laneL2, laneL3]
def structuresTwo : List Structure := [stand, laneL1, interX1, laneL2, laneL3toX2, interX2]

def rightTurnSign (id : DeviceId) (governs : List RegionId) : Device :=
  { Build.sign id .regulatorySign governs with code := some .rightTurnOnly, conditions := some {} }

def signOnL1 : List Device := [rightTurnSign 1 [2]]
def signOnX1 : List Device := [rightTurnSign 1 [3]]
def signsTwo : List Device := [rightTurnSign 1 [2], rightTurnSign 2 [5]]

def cab (pos : Vec) (heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.taxicab] pos heading (Units.metresPerSecond 10) (m 2, m 1, m 1))
    (fun k => { k with yawRate := some yaw })

/-- Straight east along y = -3 from x = 6.25, 0.5 m per scene, yaw rate zero. -/
def cabStraight (k : Nat) : RoadUser :=
  cab (cm (625 + 50 * (Int.ofNat k)), m (-3)) Build.east Q.zero

/-- The heading and position at the turning scenes k = 49..56: rational unit headings turning
    right step by step from east to south. -/
def turnStep : Nat → Option (Vec × Vec)
  | 49 => some ((Units.ratio 24 25, Units.ratio (-7) 25), (cm 3075, cm (-300)))
  | 50 => some ((Units.ratio 12 13, Units.ratio (-5) 13), (cm 3125, cm (-325)))
  | 51 => some ((Units.ratio 4 5, Units.ratio (-3) 5), (cm 3175, cm (-375)))
  | 52 => some ((Units.ratio 3 5, Units.ratio (-4) 5), (cm 3200, cm (-425)))
  | 53 => some ((Units.ratio 5 13, Units.ratio (-12) 13), (cm 3225, cm (-475)))
  | 54 => some ((Units.ratio 7 25, Units.ratio (-24) 25), (cm 3225, cm (-525)))
  | 55 => some ((Units.ratio 9 41, Units.ratio (-40) 41), (cm 3225, cm (-575)))
  | 56 => some (Build.south, (cm 3225, cm (-625)))
  | _ => none

/-- East along y = -3 to k = 48, the right turn at k = 49..56 (yaw -225 deg/s, -90 deg in all),
    then south along x = 32.25, 0.5 m per scene. -/
def cabRight (k : Nat) : RoadUser :=
  let yaw : Q := if 49 ≤ k ∧ k ≤ 56 then Units.degrees (-225) else Q.zero
  match turnStep k with
  | some (h, p) => cab p h yaw
  | none =>
    if k ≤ 48 then cab (cm (625 + 50 * (Int.ofNat k)), m (-3)) Build.east yaw
    else cab (cm 3225, cm (-625 - 50 * ((Int.ofNat k) - 56))) Build.south yaw

def city : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def straightTrace (devices : List Device) : Trace :=
  Build.trace 90 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [cabStraight k] structures devices (assumptions := city)

/-- `forbid` (violated): Within a city, a taxicab leaves a taxicab_stand curb zone, drives along a lane that enters intersection x, the lane governed by a right_turn_only regulatory sign, enters x and leaves it heading straight on (heading change near zero). -/
def forbidTrace : Trace := straightTrace signOnL1

/-- `permit` (compliant): The same, and the taxicab turns right through x, its heading changing by minus ninety degrees between entering and leaving x. -/
def permitTrace : Trace :=
  Build.trace 90 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [cabRight k] structures signOnL1 (assumptions := city)

/-- `idle` (not_applicable): The same path straight through x, but no right_turn_only sign governs the lane or x. -/
def idleTrace : Trace := straightTrace []

/-- `blind` (unknown): The same path with the sign, the taxicab's yaw rate unobserved while it is in x. -/
def blindTrace : Trace := straightTrace signOnL1

/-- `branch_1` (not_applicable): The taxicab turns right through the first intersection, then goes straight through a second intersection whose approach is also governed by a right_turn_only sign. -/
def branch_1Trace : Trace :=
  Build.trace 128 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [cabRight k] structuresTwo signsTwo (assumptions := city)

/-- `branch_2` (violated): the straight passage of `forbid`, the right_turn_only sign governing the
    intersection X1 itself rather than the approach lane. -/
def branch_2Trace : Trace := straightTrace signOnX1

/-- `purpose_device_instruction_on` (violated): Within a city, a taxicab leaves a taxicab stand and goes straight through the first intersection, its approach lane governed by a right_turn_only sign. -/
def purpose_device_instruction_onTrace : Trace := straightTrace signOnL1

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the right_turn_only sign removed. -/
def purpose_device_instruction_offTrace : Trace := straightTrace []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_090"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , { witness "branch_1" branch_1Trace .notApplicable with window := some (4550, 6350) }
  , witness "branch_2" branch_2Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_60_090
