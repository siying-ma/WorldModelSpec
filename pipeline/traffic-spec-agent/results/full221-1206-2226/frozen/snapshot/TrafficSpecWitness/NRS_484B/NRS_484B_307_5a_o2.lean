/-
  Witnesses for NRS_484B_307_5a_o2.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - intersection 10: the rectangle x ∈ [-12, 12], y ∈ [0, 24];
  - lane 11 (`c`): x ∈ [0, 4], y ∈ [-40, 0], northbound, entering 10;
  - lane 12: x ∈ [4, 8], y ∈ [-40, 0], northbound, entering 10 (the neighbouring lane);
  - lane 13: x ∈ [12, 40], y ∈ [8, 12], westbound, entering 10 (the cross street's approach);
  - crosswalk 14: x ∈ [-12, 12], y ∈ [-4, 0], recorded as marking the entrance of lanes 11 and 12.
  - head 20 governs lane 11 (green_arrow(straight) alone, or circular_red in `idle`); head 21 governs
    lane 13 (circular_green); pedestrian signal 22 directs crosswalk 14 (walk).
  Bodies: track 1 the subject car (half-extents 2.00 × 0.90 m) at x = 2 heading north; track 2 a
  pedestrian (half-extents 0.30 m) walking east at 1 m/s in the crosswalk; track 3 a car (same
  extents) westbound at 2 m/s inside the intersection at y = 10. Instants 1 s apart.
  - forbid / blind: the car at y = -14, -9, -4 at 5 m/s; the pedestrian at (0, -1), (1, -1), (2, -1):
    closest approach about 0.6 m within 0.6–2.6 s, below the pedestrian clearance (3.0 m) inside its
    horizon (3.0 s).
  - purpose_device_instruction_on: the car at y = -4, 1, 6 at 5 m/s (on 11, then across, then
    inside 10 only); track 3 at x = 8, 6, 4: closest approach about 0.4 m within 0.8–2.8 s, below the
    vehicle clearance (2.5 m) inside the horizon (3.0 s). `_off` is the same scenes with no device.
  - branch_1: as `_on`, the car decelerating at 3 m/s² (more than 1.5).
  - branch_2: the car at y = -3 then 3 at 6 m/s (on 11, then inside 10 only); track 3 appears at
    (6, 10) at the second instant: closest approach about 1.6 m at 1.25 s — the subject is held to the
    rule only through having entered 10 from 11.
  - branch_3: the car at rest at y = -4 on 11; the pedestrian at (0, -1.5), (1, -1.5), (2, -1.5):
    closest approach 2.5 m within 1–2 s, below 3.0 m — precedence granted by standing.
  The `lawful` set is one small device-instruction rule (`memberSteadyRed`): a road user occupying a
  travel region governed by a traffic signal showing circular_red is to be at rest.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 200, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The subject car at x = 2 heading north. -/
def car (y : Q) (speed : Q) (accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 2, y) Build.north speed carExt)
    fun k => { k with accelLongitudinal := some accel }

/-- The pedestrian walking east at 1 m/s. -/
def ped (x y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.east (Units.metresPerSecond 1) pedExt

/-- The cross-street car inside the intersection, westbound at 2 m/s. -/
def crossCar (x : Q) : RoadUser :=
  Build.withKin (Build.user 3 [.motorVehicle] (x, m 10) Build.west (Units.metresPerSecond 2) carExt)
    fun k => { k with accelLongitudinal := some Q.zero }

def junction : Structure := Build.rect 10 .intersection (m (-12)) (m 0) (m 12) (m 24)
def laneC : Structure :=
  Build.lane 11 [(m 0, m (-40)), (m 4, m (-40)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 10)
def laneN : Structure :=
  Build.lane 12 [(m 4, m (-40)), (m 8, m (-40)), (m 8, m 0), (m 4, m 0)] Build.north (enters := some 10)
def laneE : Structure :=
  Build.lane 13 [(m 12, m 8), (m 40, m 8), (m 40, m 12), (m 12, m 12)] Build.west (enters := some 10)
def crosswalk : Structure :=
  { Build.rect 14 .crosswalk (m (-12)) (m (-4)) (m 12) (m 0) with
    entranceOf := [11, 12], entranceObserved := true, marked := some true }

def structures : List Structure := [junction, laneC, laneN, laneE, crosswalk]

def arrowHead : Device := Build.signal 20 [11] [.greenArrow .straight]
def redHead : Device := Build.signal 20 [11] [.circularRed]
def crossHead : Device := Build.signal 21 [13] [.circularGreen]
def walkHead : Device :=
  { Build.device 22 .pedestrianSignal [] with pedState := some .walk, governsCrossing := some [14] }

/-- The device-instruction rule the `lawful` leaf ranges over in these witnesses: a road user on a
    travel region governed by a traffic signal showing circular_red is to be at rest. -/
def memberSteadyRed : Rule :=
  { id := "witness_member_steady_red"
    laws := []
    binders := [{ name := "u", cls := .tt }]
    applicability :=
      .existsDevice (.lit "traffic_signal") "d"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.atom "rel_occupies" [.var "u", .var "r"] []))))
    obligation := .cmp (.measure "kin_speed" [.var "u"]) .le (.lit Q.zero .metrePerSecond)
    purposes := [.deviceInstruction] }

/-- `forbid` (violated): A car approaching x on c under green_arrow(straight) alone holds its speed while a pedestrian lawfully crossing an adjacent crosswalk of x, under a walk indication, is on a closest approach to it within p.pedestrian_crossing_conflict_horizon below p.pedestrian_crossing_conflict_clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-14 + 5 * (k : Int))) (Units.metresPerSecond 5) Q.zero
      , ped (m (k : Int)) (m (-1)) ]
      structures
      [ arrowHead, walkHead ]

/-- `permit` (compliant): The same car proceeds into x under green_arrow(straight) alone with no other road user in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-4 + 5 * (k : Int))) (Units.metresPerSecond 5) Q.zero ]
      structures
      [ arrowHead, crossHead ]

/-- `idle` (not_applicable): The head governing c displays circular_red; the car waits on c while a pedestrian crosses. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-4)) Q.zero Q.zero
      , ped (m (k : Int)) (m (-1)) ]
      structures
      [ redHead, walkHead ]

/-- `blind` (unknown): The car proceeds while a pedestrian in the crosswalk is on a conflicting closest approach, but which travel regions the signal head governs is not observed. -/
def blindTrace : Trace := forbidTrace

/-- The `_on` scenes, with the given devices. -/
def onTrace (devices : List Device) (accel : Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-4 + 5 * (k : Int))) (Units.metresPerSecond 5) accel
      , crossCar (m (8 - 2 * (k : Int))) ]
      structures
      devices

/-- `purpose_device_instruction_on` (violated): A car on c, governed by a head displaying green_arrow(straight) alone, holds its speed into x while a vehicle lawfully within x, which entered on its own green, is on a closest approach to it within p.conflict_horizon below p.conflict_clearance. -/
def purpose_device_instruction_onTrace : Trace :=
  onTrace [ arrowHead, crossHead ] Q.zero

/-- `purpose_device_instruction_off` (not_applicable): The same car, the same vehicle and the same closest approach, but no head governs c (the purpose control requires the scenes without any device). -/
def purpose_device_instruction_offTrace : Trace :=
  onTrace [] Q.zero

/-- `branch_1` (compliant): A vehicle lawfully within x is on a conflicting closest approach with the car, and the car decelerates at more than p.conflict_response_deceleration. -/
def branch_1Trace : Trace :=
  onTrace [ arrowHead, crossHead ] (Units.metresPerSecondSq (-3))

/-- `branch_2` (violated): the car has entered x from c and is wholly inside x when a vehicle lawfully
    within x comes onto a conflicting closest approach; it holds its speed. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      ([ car (m (-3 + 6 * (k : Int))) (Units.metresPerSecond 6) Q.zero ] ++
        (if k == 0 then [] else [ crossCar (m 6) ]))
      structures
      [ arrowHead, crossHead ]

/-- `branch_3` (compliant): the car stands at rest on c under green_arrow(straight) alone while a
    pedestrian crossing the adjacent crosswalk is on a conflicting closest approach. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (-4)) Q.zero Q.zero
      , ped (m (k : Int)) (cm (-150)) ]
      structures
      [ arrowHead, walkHead ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary
    setMembers := [memberSteadyRed] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_5a_o2
