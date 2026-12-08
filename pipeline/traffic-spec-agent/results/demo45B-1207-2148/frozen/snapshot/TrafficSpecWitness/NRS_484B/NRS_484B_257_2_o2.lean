/-
  Witnesses for NRS_484B_257_2_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - intersection i (100): the square x ∈ [-5, 5], y ∈ [-5, 5] m;
  - x's approach cx (101): northbound lane x ∈ [0, 5], y ∈ [-60, -5], entering i;
  - the crossing approach cy (102): westbound lane x ∈ [5, 80], y ∈ [0, 5], entering i;
  - the crossing exit (103): westbound lane x ∈ [-80, -5], y ∈ [0, 5], entering no intersection;
  - a crosswalk (105) on i's north side, y ∈ [5, 9] (branch_3 only).
  - x (track 1): a car (4 m × 2 m) on cx's centre line x = 2.5; stopped with its centre at y = -8
    (wholly in cx), then entering at 3 m/s: centre at y = -5 (body over cx and i, the entry), then
    y = -2 (wholly in i). One observation per second.
  - y (track 2): a car on cy's centre line y = 2.5 heading west; in `forbid` at 10 m/s, 43 m of gap
    to i along cy at x's entry (below 10 · 6.5 = 65 m), its closest approach to x beyond the 3 s
    horizon at every judged instant.
  - devices: stop sign 10 / yield sign 12 on cx, stop sign 11 / yield sign 13 on cy, a police
    officer 20 and a red traffic signal head 21 (operating) on cx or i.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_2_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: x ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def isect : Structure := Build.rect 100 .intersection (m (-5)) (m (-5)) (m 5) (m 5)
def laneX : Structure := Build.lane 101 (box (m 0) (m (-60)) (m 5) (m (-5))) Build.north (enters := some 100)
def laneY : Structure := Build.lane 102 (box (m 5) (m 0) (m 80) (m 5)) Build.west (enters := some 100)
def laneYOut : Structure :=
  Build.lane 103 (box (m (-80)) (m 0) (m (-5)) (m 5)) Build.west (entersNone := true)
def crosswalk : Structure := Build.rect 105 .crosswalk (m (-5)) (m 5) (m 5) (m 9)
def layout : List Structure := [isect, laneX, laneY, laneYOut]

def car : Q × Q × Q := (m 2, m 1, m 1)
def walker : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- x on cx's centre line, heading north. -/
def xAt (posY : Q) (speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (cm 250, posY) Build.north speed car
/-- y on cy's centre line, heading west. -/
def yAt (posX : Q) (speed : Q) : RoadUser := Build.user 2 [.motorVehicle] (posX, cm 250) Build.west speed car

/-- x stopped at y = -8 before observation `e`, entering i at `e` (centre y = -5), 3 m/s on. -/
def xEnters (e : Nat) (k : Nat) : RoadUser :=
  if k < e then xAt (m (-8)) (mps 0)
  else xAt (m (-5 + 3 * ((k : Int) - (e : Int)))) (mps 3)

/-- The unobligated vehicle of `forbid`: 10 m/s west, centre at x = 70 − 10k. -/
def yFast (k : Nat) : RoadUser := yAt (m (70 - 10 * (k : Int))) (mps 10)

def stopX : Device := Build.sign 10 .stopSign [101]
def stopY : Device := Build.sign 11 .stopSign [102]
def yieldX : Device := Build.sign 12 .yieldSign [101]
def yieldY : Device := Build.sign 13 .yieldSign [102]
def police (r : RegionId) : Device :=
  { Build.device 20 .humanDirection [r] with humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalHead (r : RegionId) : Device :=
  { Build.signal 21 [r] [.circularRed] with uncovered := some true, inoperative := some false }

/-- A trace of `n` observations, one per second: x as `xk`, the other users as `others`. -/
def mk (n : Nat) (xk : Nat → RoadUser) (others : Nat → List RoadUser) (structures : List Structure)
    (devices : List Device) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (xk k :: others k) structures devices

/-- `forbid` (violated): Stop sign on x's approach only; the crossing approaches carry none. x stops, then enters while unobligated vehicle y on its approach is outside i with gap below its speed times p.minor_entry_critical_gap. -/
def forbidTrace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX]

/-- `permit` (compliant): Same, but x enters only after y has passed, and no road user is in predicted conflict while x crosses. -/
def permitTrace : Trace :=
  mk 5 (xEnters 3) (fun k => [yAt (m (20 - 10 * (k : Int))) (mps 10)]) layout [stopX]

/-- `idle` (not_applicable): No stop or yield sign governs x's approach; x enters i ahead of y. -/
def idleTrace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout []

/-- `blind` (unknown): As in forbid, but dev.governs is not observed for the crossing approaches: whether y is obligated to stop is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): All-way stop: y on the crossing approach is governed by a stop sign (obligated) and is within the gap at x's entry; no predicted conflict while x crosses: y is not protected by this node. -/
def branch_1Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, stopY]

/-- `branch_2` (compliant): x enters and crosses with no other road user present: decided without a party. -/
def branch_2Trace : Trace := mk 4 (xEnters 2) (fun _ => []) layout [stopX]

/-- `branch_3` (violated): x enters with the approaches clear, then, moving within i, comes into predicted conflict with a pedestrian on the far crosswalk. -/
def branch_3Trace : Trace :=
  mk 4 (xEnters 2)
    (fun k => [Build.user 3 [.pedestrian] (m (7 - (k : Int)), m 6) Build.west (mps 1) walker])
    (layout ++ [crosswalk]) [stopX]

/-- `branch_4` (violated): An unobligated vehicle y, come from the unsigned crossing approach, is within i and in predicted conflict with x at the instant x enters: x has not yielded to it (limb A at the entry). -/
def branch_4Trace : Trace :=
  mk 4 (xEnters 2) (fun k => [yAt (cm (200 - 50 * (k : Int))) (cm 50)]) layout [stopX]

/-- `branch_5` (compliant): An unobligated vehicle y, come from the unsigned crossing approach, is within i at x's entry, but its predicted closest approach to x lies beyond p.conflict_clearance, and no approaching vehicle is within the critical gap. -/
def branch_5Trace : Trace :=
  mk 4 (xEnters 2) (fun k => [yAt (m (7 - 5 * (k : Int))) (mps 5)]) layout [stopX]

/-- `branch_6` (not_applicable): As in forbid, but a police officer directs traffic on x's approach (g1). -/
def branch_6Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, police 101]

/-- `branch_7` (not_applicable): As in forbid, but an operating traffic signal governs x's approach (g2). -/
def branch_7Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, signalHead 101]

/-- `branch_8` (violated): As in forbid, but x's approach carries a yield sign instead of a stop sign. -/
def branch_8Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [yieldX]

/-- `branch_9` (compliant): As in forbid, but y's approach carries a yield sign: y is obligated. -/
def branch_9Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, yieldY]

/-- `branch_10` (not_applicable): As in forbid, but the police officer directs the intersection itself (g1). -/
def branch_10Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, police 100]

/-- `branch_11` (not_applicable): As in forbid, but the operating signal governs the intersection itself (g2). -/
def branch_11Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout [stopX, signalHead 100]

/-- `branch_12` (violated): As in forbid, but x is wholly in i at its first observation there, having occupied cx only at the observation before. -/
def branch_12Trace : Trace :=
  mk 4 (fun k => if k < 2 then xAt (m (-8)) (mps 0)
                 else xAt (cm (-250 + 300 * ((k : Int) - 2))) (mps 3))
    (fun k => [yFast k]) layout [stopX]

/-- `branch_13` (compliant): y, unobligated and slow, straddles cy's entrance and i at x's entry (within i, judged by limb A only), and x, entering slowly, is in no predicted conflict with it. -/
def branch_13Trace : Trace :=
  mk 4 (fun k => if k < 2 then xAt (m (-8)) (mps 0)
                 else xAt (m (-5 + ((k : Int) - 2))) (mps 1))
    (fun k => [yAt (cm (640 - 20 * (k : Int))) (cm 20)]) layout [stopX]

/-- Two overlapping intersection regions over the same junction, each with its own approach
    carrier under x (the exceptions select per carrier and per intersection, rule 3c): i2 (106) with
    approach cx2 (107), both coincident with i and cx; y's approach cy enters i only. -/
def isect2 : Structure := Build.rect 106 .intersection (m (-5)) (m (-5)) (m 5) (m 5)
def laneX2 : Structure := Build.lane 107 (box (m 0) (m (-60)) (m 5) (m (-5))) Build.north (enters := some 106)
def layout2 : List Structure := layout ++ [isect2, laneX2]
def stopBoth : Device := Build.sign 14 .stopSign [101, 107]

/-- `branch_14` (compliant): two intersections; a police officer directs x's approach cx into i, so
    the entry into i is excused; the entry into i2 is selected and no vehicle approaches i2. -/
def branch_14Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout2 [stopBoth, police 101]

/-- `branch_15` (compliant): as branch_14, the officer directing intersection i itself. -/
def branch_15Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout2 [stopBoth, police 100]

/-- `branch_16` (compliant): as branch_14, an operating signal governing cx instead of an officer. -/
def branch_16Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout2 [stopBoth, signalHead 101]

/-- `branch_17` (compliant): as branch_16, the signal governing intersection i itself. -/
def branch_17Trace : Trace := mk 4 (xEnters 2) (fun k => [yFast k]) layout2 [stopBoth, signalHead 100]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Int := 3000) : Scenario :=
  { name := name
    rule := "NRS_484B_257_2_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (last := 4000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .compliant
  , witness "branch_16" branch_16Trace .compliant
  , witness "branch_17" branch_17Trace .compliant ]

end TrafficSpecWitness.NRS_484B_257_2_o2
