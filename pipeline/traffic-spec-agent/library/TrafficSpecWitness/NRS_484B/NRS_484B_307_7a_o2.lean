/-
  Witnesses for NRS_484B_307_7a_o2.

  Geometry (metres, +x east, +y north), one scene per second:
  - intersection 10: the square (-10,-10)–(10,10);
  - lane 20 (c): northbound, x 0..5, y -60..-14, entering 10; lane 21: northbound, x 5..10, entering 10;
  - crosswalk 41: the south leg's crosswalk, x -10..10, y -14..-10, recorded as marking lanes 20, 21;
  - lane 30: eastbound approach of the west leg, x -60..-14, y -10..0, entering 10;
  - crosswalk 40: the west leg's crosswalk, x -14..-10, y -10..10, recorded as marking lane 30's
    entrance (the crosswalk across the exit of a left turn from lane 20);
  - head 101: traffic signal governing lane 20 (lane 21 in `branch_5`; absent with every other
    device in `purpose_device_instruction_off`), showing flashing_yellow_arrow(left) (circular_red
    only in `idle`);
  - head 102: pedestrian signal directing crosswalk 40, walk (dont_walk_steady in `branch_2`).
  Car (track 1, half-extent 2.25 × 0.9 × 0.75), 5 m/s turning left: t0 (2.5,-12) north, over lane
  20, crosswalk 41 and x; t1 (2.5,-5.5) heading (-3/5,4/5); t2 (-0.5,-1.5) heading (-4/5,3/5);
  t3 (-4.5,1.5) west.
  Pedestrian (track 2, half-extent 0.3 × 0.3 × 0.9) walking north at 1 m/s in crosswalk 40 along
  x = -12, y = -3 + k. Closest approaches (constant velocities): t0 14.5 m, t1 7.8 m, t2 4.7 m (no
  conflict), t3 0 m at 1.5 s (conflict: below the 3 m clearance within the 3 s horizon).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def nw1 : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)
def nw2 : Vec := (Units.ratio (-4) 5, Units.ratio 3 5)
def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

def withAccel (u : RoadUser) (a : Q) : RoadUser := Build.withKin u (fun k => { k with accelLongitudinal := some a })

def car (pos : Vec) (h : Vec) (v : Q) (a : Q) : RoadUser :=
  withAccel (Build.user 1 [.motorVehicle] pos h v carExt) a

/-- The turning car of `forbid`; `a3` its longitudinal acceleration at the last instant. -/
def turnCar (a3 : Q) : Nat → RoadUser
  | 0 => car (cm 250, m (-12)) Build.north (Units.metresPerSecond 5) Q.zero
  | 1 => car (cm 250, cm (-550)) nw1 (Units.metresPerSecond 5) Q.zero
  | 2 => car (cm (-50), cm (-150)) nw2 (Units.metresPerSecond 5) Q.zero
  | _ => car (cm (-450), cm 150) Build.west (Units.metresPerSecond 5) a3

/-- The pedestrian crossing crosswalk 40 northward. -/
def crossPed (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (-12), m (-3 + (k : Int))) Build.north (Units.metresPerSecond 1) pedExt

def inter : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneC : Structure :=
  Build.lane 20 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-14)), (m 0, m (-14))] Build.north (enters := some 10)
def laneN : Structure :=
  Build.lane 21 [(m 5, m (-60)), (m 10, m (-60)), (m 10, m (-14)), (m 5, m (-14))] Build.north (enters := some 10)
def crosswalkS : Structure :=
  { Build.rect 41 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with
    entranceOf := [20, 21], entranceObserved := true }
def laneW : Structure :=
  Build.lane 30 [(m (-60), m (-10)), (m (-14), m (-10)), (m (-14), m 0), (m (-60), m 0)] Build.east (enters := some 10)
def crosswalkW : Structure :=
  { Build.rect 40 .crosswalk (m (-14)) (m (-10)) (m (-10)) (m 10) with
    entranceOf := [30], entranceObserved := true }
def structures : List Structure := [inter, laneC, laneN, laneW, crosswalkW, crosswalkS]

def head (gov : List RegionId) (shows : List SignalIndication) : Device := Build.signal 101 gov shows
def pedSignal (st : PedSignalState) : Device :=
  { Build.device 102 .pedestrianSignal [] with pedState := some st, governsCrossing := some [40] }

/-- The rule the `lawful` scope ranges over in these witnesses: a pedestrian in a crosswalk a
    pedestrian signal directs does not cross it against a steady don't-walk. -/
def pedMember : Rule :=
  { id := "witness_pedestrian_signal"
    laws := []
    binders := [ { name := "p", cls := .atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [] } ]
    applicability :=
      .existsDevice (.lit "pedestrian_signal") "d"
        (.existsRegion (.lit "crosswalk") "k"
          (.and (.atom "rel_occupies" [.var "p", .var "k"] []) (.atom "dev_governs_crossing" [.var "d", .var "k"] [])))
    obligation :=
      .forallDevice (.lit "pedestrian_signal") "d"
        (.forallRegion (.lit "crosswalk") "k"
          (.implies (.and (.atom "rel_occupies" [.var "p", .var "k"] []) (.atom "dev_governs_crossing" [.var "d", .var "k"] []))
            (.not (.atom "dev_pedestrian_signal_state" [.var "d", .lit "dont_walk_steady"] []))))
    purposes := [.deviceInstruction] }

/-- The turn of `forbid` with the crossing pedestrian, the head governing `gov`, the pedestrian
    signal in state `st`, the car's last acceleration `a3`. -/
def turnTrace (gov : List RegionId) (st : PedSignalState) (a3 : Q) (withPed : Bool := true)
    (withDevices : Bool := true) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (if withPed then [turnCar a3 k, crossPed k] else [turnCar a3 k])
      structures
      (if withDevices then [head gov [.flashingYellowArrow .left], pedSignal st] else [])

/-- `forbid` (violated): A car under flashing_yellow_arrow(left) turns left through x at constant speed while a pedestrian lawfully crossing the crosswalk across its exit, under a walk indication, is on a closest approach to it within the pedestrian horizon below the pedestrian clearance. -/
def forbidTrace : Trace := turnTrace [20] .walk Q.zero

/-- `permit` (compliant): The car turns left under flashing_yellow_arrow(left) with no other road user in the scene. -/
def permitTrace : Trace := turnTrace [20] .walk Q.zero (withPed := false)

/-- `idle` (not_applicable): The head governing c displays circular_red only; the car waits on c. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (cm 250, m (-17)) Build.north Q.zero Q.zero ]
      structures
      [ head [20] [.circularRed], pedSignal .walk ]

/-- `blind` (unknown): The car turns while a pedestrian in the crosswalk is on a conflicting closest approach, but which travel regions the head governs is not observed.
    The car is on lane 20 at 5 m/s about to turn (y = −30, −25, −20) and never yet in x, so no
    unobserved approach record of the intersection itself takes part; the pedestrian walks west at
    1 m/s across crosswalk 41 (y = −12), which marks lane 20's entrance (closest approach 0 m in
    2.6 s at t1, 0.3 m in 1.7 s at t2). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm 250, m (-30 + 5 * (k : Int))) Build.north (Units.metresPerSecond 5) Q.zero
      , Build.user 2 [.pedestrian] (cm (610 - 100 * (k : Int)), m (-12)) Build.west (Units.metresPerSecond 1) pedExt ]
      structures
      [head [20] [.flashingYellowArrow .left], pedSignal .walk]

/-- `purpose_device_instruction_on` (violated): A car on c, governed by a head displaying flashing_yellow_arrow(left), turns left through x at constant speed while a pedestrian crossing an adjacent crosswalk under walk is on a closest approach to it within the pedestrian horizon below the pedestrian clearance. -/
def purpose_device_instruction_onTrace : Trace := turnTrace [20] .walk Q.zero

/-- `purpose_device_instruction_off` (not_applicable): The same car, the same pedestrian and the same closest approach, but no head governs c: the flashing yellow arrow governs only the neighbouring lane.
    Built, as the gate's paired control requires, as the same scenes with no device at all. -/
def purpose_device_instruction_offTrace : Trace := turnTrace [20] .walk Q.zero (withDevices := false)

/-- `branch_5` (not_applicable): the narrative of `purpose_device_instruction_off` itself: the same
    turn and conflict, the flashing yellow arrow governing only the neighbouring lane 21. -/
def branch_5Trace : Trace := turnTrace [21] .walk Q.zero

/-- `branch_1` (compliant): The car halts within x while the pedestrian on the conflicting closest
    approach crosses. The car brakes at t1 (−5 m/s²) and stands at (1,−3.5) from t2; a pedestrian
    crossing x eastward at 2 m/s along y = −3.5 approaches it head-on (closest approach 0 m in 2 s). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let c := match k with
      | 0 => car (cm 250, m (-12)) Build.north (Units.metresPerSecond 5) Q.zero
      | 1 => car (cm 250, cm (-550)) nw1 (Units.metresPerSecond 5) (Units.metresPerSecondSq (-5))
      | _ => car (m 1, cm (-350)) nw1 Q.zero Q.zero
    let p := Build.user 2 [.pedestrian] (m (-7 + 2 * (k : Int)), cm (-350)) Build.east (Units.metresPerSecond 2) pedExt
    Build.scene t (some 1) [c, p] structures [head [20] [.flashingYellowArrow .left], pedSignal .walk]

/-- `branch_2` (compliant): the turn of `forbid`, but the pedestrian crosses against a steady
    don't-walk: not lawfully within the crosswalk, so no right-of-way is owed. -/
def branch_2Trace : Trace := turnTrace [20] .dontWalkSteady Q.zero

/-- `branch_3` (violated): the car is still on lane 20 (not yet in x), driving north at 5 m/s, while
    a pedestrian lawfully within x walks west across its path (closest approach 0.6 m within 2.5 s). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm 250, m (-25 + 5 * (k : Int))) Build.north (Units.metresPerSecond 5) Q.zero
      , Build.user 2 [.pedestrian] (cm (650 - 100 * (k : Int)), m (-8)) Build.west (Units.metresPerSecond 1) pedExt ]
      structures
      [head [20] [.flashingYellowArrow .left], pedSignal .walk]

/-- `branch_4` (compliant): the turn of `forbid`, but at the conflict the car decelerates at 3 m/s². -/
def branch_4Trace : Trace := turnTrace [20] .walk (Units.metresPerSecondSq (-3))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (τ.length - 1) * 1000)
    boundary := boundary
    setMembers := [pedMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_7a_o2
