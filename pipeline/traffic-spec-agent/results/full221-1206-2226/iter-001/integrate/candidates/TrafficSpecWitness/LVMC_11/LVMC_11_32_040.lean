/-
  Witnesses for LVMC_11_32_040.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - highway 100: the rectangle x 0…200 m, y −2…8 m;
  - lane 1 (A): x 0…200 m, y 0…3 m; lane 2 (B): x 0…200 m, y 3…6 m; both eastbound, both on
    highway 100;
  - head 10, a lane control signal governing lane A; head 11, one governing lane B;
  - vehicle 1 (s), a motor vehicle, 4 m × 2 m, heading east; four observations 1 s apart, x
    advancing 10 m per second at 10 m/s (far above the 0.1 m/s standstill tolerance) or standing
    still at 0 m/s.
  In lane A the body (centre y 1.5 m) spans y 0.5…2.5 m and does not touch lane B; centred on
  y 3 m it overlaps both lanes; in lane B (centre y 4.5 m) it spans y 3.5…5.5 m.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_32_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_32_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 100 .highway (m 0) (m (-2)) (m 200) (m 8)
def laneA : Structure := { Build.rect 1 .lane (m 0) (m 0) (m 200) (m 3) with ways := some [100] }
def laneB : Structure := { Build.rect 2 .lane (m 0) (m 3) (m 200) (m 6) with ways := some [100] }
def structs : List Structure := [hwy, laneA, laneB]

def headA (st : LaneControlState) : Device :=
  { Build.device 10 .laneControlSignal [1] with laneControl := some st }
def headB (st : LaneControlState) : Device :=
  { Build.device 11 .laneControlSignal [2] with laneControl := some st }

/-- Head A green, head B red. -/
def heads : List Device := [headA .greenDownArrow, headB .redX]

def car (x y speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east speed (m 2, m 1, cm 75)

def xAt (k : Nat) : Q := m (10 + 10 * (k : Int))
def moving : Q := Units.metresPerSecond 10

/-- Lane change from A into B: in A at 0 and 1 s, across the boundary at 2 s, in B at 3 s. -/
def changeY (k : Nat) : Q :=
  match k with
  | 0 => cm 150
  | 1 => cm 150
  | 2 => cm 300
  | _ => cm 450

def changeTrace (devs : List Device) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (changeY k) moving] structs devs

/-- `forbid` (violated): Vehicle s moves from a lane under green_down_arrow into the neighbouring lane over which a lane control signal shows red_x; drv.position.enters_region s l rises. -/
def forbidTrace : Trace := changeTrace heads

/-- `permit` (compliant): Vehicle s travels in a lane governed by a head showing green_down_arrow and never overlaps the red_x lane beside it. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (cm 150) moving] structs heads

/-- `idle` (not_applicable): No lane control signal head is in the scene; vehicle s travels along a lane. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (cm 150) moving] structs []

/-- `blind` (unknown): Vehicle s travels in a lane under a lane control signal head whose governed lanes are unobserved; the head shows red_x. -/
def blindTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (cm 450) moving] structs [headB .redX]

/-- `branch_1` (compliant): Vehicle s, disabled, stands at rest in a lane whose head turns to red_x and does not move. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ { car (m 30) (cm 450) Q.zero with disabled := some true } ]
      structs
      [headA .greenDownArrow, headB (if k == 0 then .greenDownArrow else .redX)]

/-- `purpose_device_instruction_on` (violated): The forbid scene with the red_x head governing the lane s enters. -/
def purpose_device_instruction_onTrace : Trace := changeTrace heads

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with every lane control signal head removed. -/
def purpose_device_instruction_offTrace : Trace := changeTrace []

/-- `branch_2` (violated): the forbid lane change with s's speed unobserved: the entry alone
    breaks the duty. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withKin (car (xAt k) (changeY k) moving) (fun kn => { kn with speed := none }) ]
      structs heads

/-- `branch_3` (violated): s travels in lane B under red_x from the first observation, never
    entering it: the travel alone breaks the duty. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (cm 450) moving] structs heads

/-- `branch_4` (not_applicable): s drives off the highway (y 20 m), beside the signalled lanes. -/
def branch_4Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (xAt k) (m 20) moving] structs heads

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_32_040"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_32_040
