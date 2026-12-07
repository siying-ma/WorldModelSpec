/-
  Witnesses for NRS_484B_283_1d3_o1.

  Geometry (the witness's own figures, nowhere in the rule): a two-lane highway runs east-west,
  its roadway (id 2, highway id 3) between y = 3 and y = 15 m, lane 4 eastbound (y 3..9), lane 5
  westbound (y 9..15). Sidewalk 1 lies south of it (y 0..3), sidewalk 6 north (y 15..18). A
  marked crosswalk c (id 10) spans the roadway at x 3..7. Pedestrian signal head h (device 100)
  directs crossing on c (governsCrossing = [10]). The pedestrian s (track 1) is 0.5 m square.
  Observations every second.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d3_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d3_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalkS : Structure := Build.rect 1 .sidewalk (m (-30)) (m 0) (m 30) (m 3)
def roadway : Structure := { Build.rect 2 .roadway (m (-30)) (m 3) (m 30) (m 15) with ways := some [3] }
def highway : Structure := Build.rect 3 .highway (m (-30)) (m 3) (m 30) (m 15)
def laneE : Structure :=
  { Build.lane 4 [(m (-30), m 3), (m 30, m 3), (m 30, m 9), (m (-30), m 9)] Build.east (entersNone := true)
    with ways := some [3] }
def laneW : Structure :=
  { Build.lane 5 [(m (-30), m 9), (m 30, m 9), (m 30, m 15), (m (-30), m 15)] Build.west (entersNone := true)
    with ways := some [3] }
def sidewalkN : Structure := Build.rect 6 .sidewalk (m (-30)) (m 15) (m 30) (m 18)
def crosswalk : Structure := { Build.rect 10 .crosswalk (m 3) (m 3) (m 7) (m 15) with marked := some true }

def world : List Structure := [sidewalkS, roadway, highway, laneE, laneW, sidewalkN, crosswalk]

/-- Head h directing crossing on c, in a state, with or without its countdown. -/
def head (st : PedSignalState) (cd : Bool) : Device :=
  { Build.device 100 .pedestrianSignal [] (some (m 5, m 0)) with
    governsCrossing := some [10], pedState := some st, countdown := some cd }

def flashing : Device := head .dontWalkFlashing false
def walkH : Device := head .walk false
def steady : Device := head .dontWalkSteady false

/-- The pedestrian s at a point, heading north, at a speed. -/
def ped (x y : Q) (v : Q) : RoadUser :=
  Build.user 1 [.pedestrian] (x, y) Build.north v (cm 25, cm 25, cm 90)

/-- A trace from a list of (users, devices) per second. -/
def seqTrace (steps : List (List RoadUser × List Device)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let st := steps.getD k ([], [])
    Build.scene t (some 1) st.1 world st.2

/-- s on the south sidewalk (y 1, 2), then on c (y 3.5): it steps onto c at the third second. -/
def stepOnto (d : List Device) : List (List RoadUser × List Device) :=
  [ ([ped (m 5) (m 1) (cm 100)], d)
  , ([ped (m 5) (m 2) (cm 150)], d)
  , ([ped (m 5) (cm 350) (cm 150)], d) ]

/-- `forbid` (violated): Head h directs crosswalk c and shows dont_walk_flashing without a countdown; s, on the sidewalk, steps onto c. -/
def forbidTrace : Trace := seqTrace (stepOnto [flashing])

/-- `permit` (compliant): Same head state; s waits on the sidewalk without entering c. -/
def permitTrace : Trace :=
  seqTrace [ ([ped (m 5) (cm 150) Q.zero], [flashing]), ([ped (m 5) (cm 150) Q.zero], [flashing]),
             ([ped (m 5) (cm 150) Q.zero], [flashing]) ]

/-- `idle` (not_applicable): h shows walk; s steps onto c. -/
def idleTrace : Trace := seqTrace (stepOnto [walkH])

/-- `blind` (unknown): As forbid, but h's state is not recorded. -/
def blindTrace : Trace := seqTrace (stepOnto [flashing])

/-- `branch_1` (compliant): s entered c under walk and continues across while h flashes without a countdown; s steps onto no crosswalk while it flashes. -/
def branch_1Trace : Trace :=
  seqTrace [ ([ped (m 5) (m 2) (cm 150)], [walkH]), ([ped (m 5) (m 4) (cm 150)], [walkH]),
             ([ped (m 5) (m 6) (cm 150)], [flashing]), ([ped (m 5) (m 8) (cm 150)], [flashing]) ]

/-- `branch_2` (not_applicable): h flashes with its countdown attribute; s steps onto c. -/
def branch_2Trace : Trace := seqTrace (stepOnto [head .dontWalkFlashing true])

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c, flashes without a countdown, and s steps onto c. -/
def purpose_device_instruction_onTrace : Trace := seqTrace (stepOnto [flashing])

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace := seqTrace (stepOnto [])

/-- The later phase every no_effect witness ends on: h flashes without a countdown and s waits
    on the sidewalk at (x, y), at rest, for two seconds. -/
def waitLate (x y : Q) (others : List RoadUser := []) (devs : List Device := []) :
    List (List RoadUser × List Device) :=
  [ (ped x y Q.zero :: others, flashing :: devs), (ped x y Q.zero :: others, flashing :: devs) ]

def simpleWait : Trace := seqTrace (waitLate (m 5) (cm 150))

def no_effect_1_compliedTrace : Trace := simpleWait
def no_effect_1_brokenTrace : Trace := simpleWait
def no_effect_2_compliedTrace : Trace := simpleWait
def no_effect_2_brokenTrace : Trace := simpleWait
def no_effect_3_compliedTrace : Trace := simpleWait
def no_effect_3_brokenTrace : Trace := simpleWait
def no_effect_4_compliedTrace : Trace := simpleWait
def no_effect_4_brokenTrace : Trace := simpleWait
def no_effect_5_compliedTrace : Trace := simpleWait
def no_effect_5_brokenTrace : Trace := simpleWait
def no_effect_6_compliedTrace : Trace := simpleWait
def no_effect_6_brokenTrace : Trace := simpleWait
def no_effect_7_compliedTrace : Trace := simpleWait
def no_effect_7_brokenTrace : Trace := simpleWait
def no_effect_8_compliedTrace : Trace := simpleWait
def no_effect_8_brokenTrace : Trace := simpleWait
def no_effect_9_compliedTrace : Trace := simpleWait
def no_effect_9_brokenTrace : Trace := simpleWait
def no_effect_10_compliedTrace : Trace := simpleWait
def no_effect_10_brokenTrace : Trace := simpleWait

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d3_o1"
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
  , witness "blind" blindTrace (.unknown []) ["dev.pedestrian_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .compliant
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .compliant
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .compliant
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_283_1d3_o1
