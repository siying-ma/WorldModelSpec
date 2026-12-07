/-
  Witnesses for NRS_484B_307_8a_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - Highway 1 runs east–west (x ∈ [-60, 78], y ∈ [-9, 9]); highway 2 runs north–south
    (x ∈ [0, 18], y ∈ [-60, 60]); intersection 10 is x ∈ [0, 18], y ∈ [-9, 9], on both.
  - West approach of highway 1, eastbound, three lanes entering intersection 10: lane 11
    (y ∈ [-3, 0], ordinal 1), lane 12 (y ∈ [-6, -3], ordinal 2, the middle lane, c of the
    narratives), lane 13 (y ∈ [-9, -6], ordinal 3, rightmost); lane 14 is the westbound lane
    (y ∈ [0, 9]), entering no intersection: highway 1 is two-way.
  - South leg of highway 2: lane 15 southbound (x ∈ [0, 9]) leaving the intersection, lane 16
    northbound (x ∈ [9, 18]) entering it: highway 2 is two-directional with no median.
  - Stop line 20 (x ∈ [-2, -1.5], y ∈ [-9, 0]) marks the entrance of lanes 11, 12 and 13.
  - Head 30 governs lanes 11–13; `purpose_device_instruction_off` holds no device at all (the
    purpose control's pairing), so no head governs c.
  - The car (track 1, motor vehicle, 4.5 m × 1.8 m) halts in lane 12 with its centre at x = -6,
    its front 1.75 m short of the stop line. Main traces: 6 scenes 0.5 s apart (t = 0 … 2500 ms).
  - `branch_1`: the car halts in lane 13 at x = -6, drives east at 5 m/s, enters the intersection,
    turns right on a 3.5 m arc (yaw rate -90 deg/s for 1 s) into lane 15 and leaves the
    intersection southbound; 136 scenes 25 ms apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def sq (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def structures : List Structure :=
  [ Build.rect 1 .highway (m (-60)) (m (-9)) (m 78) (m 9)
  , Build.rect 2 .highway (m 0) (m (-60)) (m 18) (m 60)
  , { Build.rect 10 .intersection (m 0) (m (-9)) (m 18) (m 9) with ways := some [1, 2] }
  , { Build.lane 11 (sq (m (-60)) (m (-3)) (m 0) (m 0)) Build.east (right := some 12)
        (ordinal := some 1) (count := some 3) (enters := some 10) with ways := some [1] }
  , { Build.lane 12 (sq (m (-60)) (m (-6)) (m 0) (m (-3))) Build.east (left := some 11) (right := some 13)
        (ordinal := some 2) (count := some 3) (enters := some 10) with ways := some [1] }
  , { Build.lane 13 (sq (m (-60)) (m (-9)) (m 0) (m (-6))) Build.east (left := some 12)
        (ordinal := some 3) (count := some 3) (enters := some 10) with ways := some [1] }
  , { Build.lane 14 (sq (m (-60)) (m 0) (m 0) (m 9)) Build.west (entersNone := true) with ways := some [1] }
  , { Build.lane 15 (sq (m 0) (m (-60)) (m 9) (m (-9))) Build.south (entersNone := true) with ways := some [2] }
  , { Build.lane 16 (sq (m 9) (m (-60)) (m 18) (m (-9))) Build.north (enters := some 10) with ways := some [2] }
  , { Build.rect 20 .stopLine (m (-2)) (m (-9)) (cm (-150)) (m 0) with
        entranceOf := [11, 12, 13], entranceObserved := true, markedBy := some .pavement } ]

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)

def car (p : Vec) (h : Vec) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] p h v carExt

def red : List SignalIndication := [.circularRed]
def green : List SignalIndication := [.circularGreen]
def yellow : List SignalIndication := [.circularYellow]

/-- The main scenes: the car in lane 12 at `xpos k`, heading east at `spd k`, head 30 showing `ind k`. -/
def mainTrace (xpos spd : Nat → Q) (ind : Nat → List SignalIndication)
    (withDevice : Bool := true) : Trace :=
  Build.trace 6 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (xpos k, cm (-450)) Build.east (spd k) ]
      structures
      (if withDevice then [ Build.signal 30 [11, 12, 13] (ind k) ] else [])

/-- Halt at x = -6 for 1.5 s, then drive off at 2 then 4 m/s (front stays short of the intersection). -/
def driveX (k : Nat) : Q := if k ≤ 3 then m (-6) else if k == 4 then cm (-550) else m (-4)
def driveV (k : Nat) : Q := if k ≤ 3 then Q.zero else if k == 4 then mps 2 else mps 4
/-- The same halt, then creeping at 1 m/s. -/
def creepX (k : Nat) : Q := if k ≤ 3 then m (-6) else if k == 4 then cm (-575) else cm (-525)
def creepV (k : Nat) : Q := if k ≤ 3 then Q.zero else mps 1
def haltX (_k : Nat) : Q := m (-6)
def haltV (_k : Nat) : Q := Q.zero

/-- `forbid` (violated): A car halts within the tolerance short of the stop line of c under circular_red alone, then, the head still displaying circular_red alone, drives off straight toward x; it is on a two-way street's middle lane, so no turn of paragraph (c) is open to it, and it is no motorcycle. -/
def forbidTrace : Trace := mainTrace driveX driveV (fun _ => red)

/-- `permit` (compliant): The car halts at the stop line of c under circular_red alone and stays at rest until the head displays circular_green. -/
def permitTrace : Trace :=
  mainTrace (fun k => if k ≤ 4 then m (-6) else cm (-550))
    (fun k => if k ≤ 4 then Q.zero else mps 2)
    (fun k => if k ≤ 3 then red else green)

/-- `idle` (not_applicable): The car approaches c under circular_green and has not halted at the stopping place; it passes into x. -/
def idleTrace : Trace :=
  mainTrace (fun k => Q.add (m (-20)) (m (5 * Int.ofNat k))) (fun _ => mps 10) (fun _ => green)

/-- `blind` (unknown): The car halts at the stop line and then moves off under a red head, but which travel regions the head governs is not observed. -/
def blindTrace : Trace := mainTrace driveX driveV (fun _ => red)

/-- `purpose_device_instruction_on` (violated): A car in the middle lane of a two-way street halts at the stop line of c, governed by a head displaying circular_red alone, then drives off straight toward x while the red is still displayed. -/
def purpose_device_instruction_onTrace : Trace := mainTrace driveX driveV (fun _ => red)

/-- `purpose_device_instruction_off` (not_applicable): The same car halts and drives off the same way, but no head governs c: the red head governs only the neighbouring lane. -/
def purpose_device_instruction_offTrace : Trace := mainTrace driveX driveV (fun _ => red) false
-- (The purpose control requires the paired witness to hold no device at all: no head governs c.)

/-- Arc point `j` (1 … 40) of the right turn: centre (2, -11), radius 3.5 m, rational
    parametrisation (cos, sin) = ((1600 - j²), 80 j) / (1600 + j²). -/
def arcPos (j : Nat) : Vec :=
  let jj : Int := Int.ofNat (j * j)
  let d : Nat := 1600 + j * j
  (Q.add (m 2) (Q.mk' (280 * Int.ofNat j) d), Q.add (m (-11)) (Q.mk' (11200 - 7 * jj) (2 * d)))
def arcHeading (j : Nat) : Vec :=
  let jj : Int := Int.ofNat (j * j)
  let d : Nat := 1600 + j * j
  (Q.mk' (1600 - jj) d, Q.mk' (-80 * Int.ofNat j) d)

def mm (n : Int) : Q := Units.millimetres n

/-- Scenes 25 ms apart: at rest (k ≤ 19), straight east at 5 m/s, 125 mm per scene, to x = 2
    (k ≤ 83), the 40-scene arc at -90 deg/s (k ≤ 123), then south out of the intersection. -/
def turnScene (k : Nat) : Vec × Vec × Q × Q :=
  if k ≤ 19 then ((m (-6), cm (-750)), Build.east, Q.zero, Q.zero)
  else if k ≤ 83 then ((Q.add (m (-6)) (mm (125 * (Int.ofNat k - 19))), cm (-750)), Build.east, mps 5, Q.zero)
  else if k ≤ 123 then (arcPos (k - 83), arcHeading (k - 83), mps 5, Units.degrees (-90))
  else ((cm 550, Q.sub (m (-11)) (mm (125 * (Int.ofNat k - 123)))), Build.south, mps 5, Q.zero)

/-- `branch_1` (not_applicable): The car halts at the stop line of the rightmost lane of c under circular_red alone, then turns right onto an undivided two-way street with no pedestrian or other traffic near: the case turn_on_red_after_stop of NRS_484B_307_8c holds. -/
def branch_1Trace : Trace :=
  Build.trace 136 0 (Units.milliseconds 25) fun k t =>
    let (p, h, v, w) := turnScene k
    Build.scene t (some 1)
      [ Build.withKin (car p h v) (fun kn => { kn with yawRate := some w }) ]
      structures
      [ Build.signal 30 [11, 12, 13] red ]

/-- `branch_2` (not_applicable): the same halt and drive-off, but the head shows circular_red with a
    right green arrow: not a steady red signal alone. -/
def branch_2Trace : Trace := mainTrace driveX driveV (fun _ => [.circularRed, .greenArrow .right])

/-- `branch_3` (compliant): the car halts under red alone (compliant), the green is shown while it
    is still at rest, it creeps forward through the green and the yellow and is still moving when
    red alone returns: no halt under the new red, so the remaining-stopped duty is not engaged. -/
def branch_3Trace : Trace :=
  mainTrace (fun k => if k ≤ 1 then m (-6) else if k == 2 then cm (-575) else if k == 3 then cm (-525)
                      else if k == 4 then cm (-475) else cm (-425))
    (fun k => if k ≤ 1 then Q.zero else mps 1)
    (fun k => if k == 0 then red else if k ≤ 2 then green else if k == 3 then yellow else red)

/-- `stop_remain_at_rest_on_red_halt` (compliant): A car in the middle lane of a two-way street has halted within the tolerance short of the stop line of c under circular_red alone; the head still displays circular_red alone and no green has been shown; the car's speed stays within p.halt_speed_tolerance. -/
def stop_remain_at_rest_on_red_haltTrace : Trace := mainTrace haltX haltV (fun _ => red)

/-- `stop_remain_at_rest_on_red_drive` (violated): The same car, in the same situation, drives off from the stop line at ordinary speed toward x while the head still displays circular_red alone. -/
def stop_remain_at_rest_on_red_driveTrace : Trace := mainTrace driveX driveV (fun _ => red)

/-- `stop_remain_at_rest_on_red_creep` (violated): The same car, in the same situation, creeps forward from the stop line at walking pace, its speed above p.halt_speed_tolerance, while the head still displays circular_red alone. -/
def stop_remain_at_rest_on_red_creepTrace : Trace := mainTrace creepX creepV (fun _ => red)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 2500)) : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 3375))
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "stop_remain_at_rest_on_red_halt" stop_remain_at_rest_on_red_haltTrace .compliant
  , witness "stop_remain_at_rest_on_red_drive" stop_remain_at_rest_on_red_driveTrace .violated
  , witness "stop_remain_at_rest_on_red_creep" stop_remain_at_rest_on_red_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_307_8a_o2
