/-
  Witnesses for NRS_484B_307_6a.

  Geometry (the witness's own figures; none appears in the rule): an eastbound approach lane
  `c` (region 10) from x = −30 m to x = 0 m, y = 0 … 4 m, recorded as entering intersection `i`
  (region 20), the square x = 0 … 12 m, y = −6 … 10 m. Traffic signal head `s` (device 30)
  governs `c`. Road user 1 (a motor vehicle, half-length 2.5 m, half-width 1 m) drives east along
  y = 2 m. Three observations, one second apart: at 0 s its centre is at x = −20 m and at 1 s at
  x = −8 m, both wholly on `c`; at 2 s at x = 2 m, its body across the line x = 0, on `c` and in
  `i`: its occupancy of `i` rises there (the entry). Occupancy is derived from the polygons.
  The head's states per observation are each witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_6a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def laneC : Structure :=
  Build.lane 10 [(m (-30), m 0), (m 0, m 0), (m 0, m 4), (m (-30), m 4)] Build.east
    (enters := some 20)

def interI : Structure := Build.rect 20 .intersection (m 0) (m (-6)) (m 12) (m 10)

/-- The centre's x per observation: approach and entry at 2 s. -/
def entering (k : Nat) : Int := if k == 0 then -20 else if k == 1 then -8 else 2

/-- The centre's x per observation: approach and stop on `c`, short of the intersection. -/
def stopping (k : Nat) : Int := if k == 0 then -20 else if k == 1 then -8 else -6

/-- The centre's x per observation: approach, then wholly inside `i` at 2 s (body 3.5 … 8.5 m),
    off `c` already at the entry observation. -/
def jumping (k : Nat) : Int := if k == 0 then -20 else if k == 1 then -8 else 6

def speedOf (stops : Bool) (k : Nat) : Q :=
  if stops && k == 2 then Q.zero else Units.metresPerSecond 8

/-- The three observations, with the head's states `sig k` (or no head where `head` is false). -/
def build (sig : Nat → List SignalIndication) (stops : Bool := false) (head : Bool := true)
    (jump : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle]
          (m (if stops then stopping k else if jump then jumping k else entering k), m 2)
          Build.east (speedOf stops k)
          (cm 250, m 1, cm 75) ]
      [ laneC, interI ]
      (if head then [ Build.signal 30 [10] (sig k) ] else [])

def yellowThenRed (k : Nat) : List SignalIndication :=
  if k == 2 then [.circularRed] else [.circularYellow]

/-- `forbid` (violated): Head s governs x's lane c; s shows circular_yellow alone while x is on c, then circular_red; x enters i while s shows circular_red. -/
def forbidTrace : Trace := build yellowThenRed

/-- `permit` (compliant): Same; x enters i while s still shows circular_yellow. -/
def permitTrace : Trace := build fun _ => [.circularYellow]

/-- `idle` (not_applicable): s shows circular_green throughout while x approaches and enters i: no steady yellow faced. -/
def idleTrace : Trace := build fun _ => [.circularGreen]

/-- `blind` (unknown): s showed circular_yellow alone while x was on c; at x's entry the state of s is not observed. -/
def blindTrace : Trace := build yellowThenRed

/-- `branch_1` (not_applicable): s shows flashing_yellow, then circular_red, as x enters: no steady yellow alone was faced. -/
def branch_1Trace : Trace :=
  build fun k => if k == 2 then [.circularRed] else [.flashingYellow]

/-- `branch_2` (compliant): s showed circular_yellow alone; x stops on c and does not enter i before the trace ends: no entry, nothing violated (the rule is not engaged at any entry). -/
def branch_2Trace : Trace := build yellowThenRed (stops := true)

/-- `branch_3` (not_applicable): s shows circular_yellow together with a green left arrow, then
    circular_red as x enters: the yellow was not shown alone. -/
def branch_3Trace : Trace :=
  build fun k => if k == 2 then [.circularRed] else [.circularYellow, .greenArrow .left]

/-- `branch_4` (violated): as forbid, but between samples x passes from wholly on c to wholly
    inside i: at the entry it occupies only i (it occupied c at the observation before), and s
    shows circular_red. -/
def branch_4Trace : Trace := build yellowThenRed (jump := true)

/-- `purpose_device_instruction_on` (violated): The forbid scene with head s governing c. -/
def purpose_device_instruction_onTrace : Trace := build yellowThenRed

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with the signal head removed. -/
def purpose_device_instruction_offTrace : Trace := build yellowThenRed (head := false)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_6a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_6a
